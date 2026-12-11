import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lista_da_casa/application/house/house_repository.dart';
import 'package:lista_da_casa/domain/auth/app_user.dart';
import 'package:lista_da_casa/domain/house/house.dart';
import 'package:lista_da_casa/domain/house/house_failure.dart';
import 'package:lista_da_casa/domain/house/invite_code.dart';
import 'package:lista_da_casa/infrastructure/house/house_mapper.dart';

/// Casa no Cloud Firestore. O formato dos documentos é o que
/// `firestore.rules` aceita (ADRs 0008 e 0009).
class FirestoreHouseRepository implements HouseRepository {
  FirestoreHouseRepository(this._db, {Random? random})
    : _random = random ?? Random.secure();

  final FirebaseFirestore _db;
  final Random _random;

  static const _timeout = Duration(seconds: 15);
  static const _confirmTimeout = Duration(seconds: 5);

  CollectionReference<Map<String, dynamic>> get _houses =>
      _db.collection('households');

  DocumentReference<Map<String, dynamic>> _invite(String code) =>
      _db.collection('invites').doc(code);

  @override
  Stream<HouseState> watchMyHouse(String uid) {
    // Quando a rede cai, o "vazio" volta marcado como vindo do cache. O que o
    // servidor já respondeu continua valendo, senão a tela de criar casa some.
    var serverSaidEmpty = false;
    return _houses
        .where('membros', arrayContains: uid)
        .limit(1)
        // Para saber quando o "vazio" do cache virou resposta do servidor.
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
          if (snapshot.docs.isNotEmpty) {
            serverSaidEmpty = false;
            final doc = snapshot.docs.first;
            return InHouse(houseFromMap(doc.id, doc.data()));
          }
          serverSaidEmpty = serverSaidEmpty || !snapshot.metadata.isFromCache;
          return serverSaidEmpty ? const NoHouse() : const HouseUnknown();
        });
  }

  @override
  Future<void> createHouse({required String nome, required AppUser owner}) =>
      _houses.doc().set({
        'nome': nome.trim(),
        'donoUid': owner.uid,
        'membros': [owner.uid],
        'perfis': {
          owner.uid: {
            'nome': profileName(owner),
            'entrouEm': FieldValue.serverTimestamp(),
          },
        },
        'criadoEm': FieldValue.serverTimestamp(),
      });

  @override
  Future<void> joinHouse({required String code, required AppUser user}) =>
      // Aqui "negado" quer dizer: convite vencido, cancelado ou casa cheia.
      _online(onDenied: const InvalidInvite(), (tx) async {
        final pointer = await tx.get(_invite(code));
        final houseId = pointer.data()?['casaId'];
        if (houseId is! String) throw const InvalidInvite();
        // Sem ler a casa: quem ainda não é membro não pode.
        tx.update(_houses.doc(houseId), {
          'membros': FieldValue.arrayUnion([user.uid]),
          'perfis.${user.uid}': {
            'nome': profileName(user),
            'entrouEm': FieldValue.serverTimestamp(),
            'convite': code,
          },
        });
      });

  // Ponteiros de convite nunca são apagados: um código já usado continua
  // ocupado e não pode passar a apontar para outra casa (ADR 0008).
  @override
  Future<void> renewInvite(String houseId) => _online((tx) async {
    final code = InviteCode.generate(_random);
    tx
      ..set(_invite(code), {'casaId': houseId})
      ..update(_houses.doc(houseId), {
        'convite': {
          'codigo': code,
          'expiraEm': Timestamp.fromDate(
            DateTime.now().add(InviteCode.validity),
          ),
        },
      });
  });

  @override
  Future<void> revokeInvite(String houseId) => _online((tx) async {
    tx.update(_houses.doc(houseId), {'convite': FieldValue.delete()});
  });

  @override
  Future<void> removeMember({required String houseId, required String uid}) =>
      _online((tx) async {
        tx.update(_houses.doc(houseId), {
          'membros': FieldValue.arrayRemove([uid]),
          'perfis.$uid': FieldValue.delete(),
          'convite': FieldValue.delete(),
        });
      });

  @override
  Future<void> leaveHouse({
    required String houseId,
    required String uid,
    String? newOwnerUid,
    bool deleteIfAlone = false,
  }) async {
    try {
      await _leave(houseId, uid, newOwnerUid, deleteIfAlone: deleteIfAlone);
    } on HouseFailure catch (failure) {
      // A saída pode ter sido gravada e a resposta ter se perdido (negada na
      // repetição, ou sem resposta até o tempo acabar): o servidor diz se a
      // pessoa já não é da casa.
      final maybeSaved =
          failure is HouseActionFailed || failure is HouseOffline;
      if (!maybeSaved || !await _isOutOf(houseId, uid)) rethrow;
    }
  }

  /// Só o servidor responde: sem confirmação, vale a falha original.
  Future<bool> _isOutOf(String houseId, String uid) async {
    try {
      final mine = await _houses
          .where('membros', arrayContains: uid)
          .get(const GetOptions(source: Source.server))
          .timeout(_confirmTimeout);
      return mine.docs.every((doc) => doc.id != houseId);
    } on FirebaseException {
      return false;
    } on TimeoutException {
      return false;
    }
  }

  Future<void> _leave(
    String houseId,
    String uid,
    String? newOwnerUid, {
    required bool deleteIfAlone,
  }) => _online((tx) async {
    final ref = _houses.doc(houseId);
    final data = (await tx.get(ref)).data();
    if (data == null) return;
    final house = houseFromMap(houseId, data);
    if (house.others(uid).isEmpty) {
      // Só fecha a casa se foi isso que a pessoa confirmou na tela.
      if (!deleteIfAlone) throw const HouseChanged();
      // O documento fica, sem ninguém, para o id não ser recriado (ADR 0009).
      tx.update(ref, {
        'membros': <String>[],
        'perfis': <String, dynamic>{},
        'convite': FieldValue.delete(),
      });
      return;
    }
    if (house.isOwner(uid) && newOwnerUid == null) {
      throw const HouseChanged();
    }
    tx.update(ref, {
      'membros': FieldValue.arrayRemove([uid]),
      'perfis.$uid': FieldValue.delete(),
      if (house.isOwner(uid)) 'donoUid': newOwnerUid,
    });
  });

  /// Transação: falha sem internet em vez de ficar na fila de escritas.
  Future<void> _online(
    Future<void> Function(Transaction tx) action, {
    HouseFailure? onDenied,
  }) async {
    try {
      await _db.runTransaction<void>(action, timeout: _timeout, maxAttempts: 3);
    } on HouseFailure {
      rethrow;
    } on TimeoutException {
      throw const HouseOffline();
    } on FirebaseException catch (e) {
      throw houseFailureFor(e.code, e.message, onDenied: onDenied);
    }
  }
}
