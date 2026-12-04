// Fakes mínimos do Firestore: só o que `watchMyHouse` usa.
// ignore_for_file: subtype_of_sealed_class, close_sinks

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/domain/house/house.dart';
import 'package:lista_da_casa/infrastructure/house/firestore_house_repository.dart';

typedef _Json = Map<String, dynamic>;

class _Metadata implements SnapshotMetadata {
  _Metadata({required this.isFromCache});

  @override
  final bool isFromCache;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptySnapshot implements QuerySnapshot<_Json> {
  _EmptySnapshot({required bool fromCache})
    : metadata = _Metadata(isFromCache: fromCache);

  @override
  final SnapshotMetadata metadata;

  @override
  List<QueryDocumentSnapshot<_Json>> get docs => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Query implements CollectionReference<_Json> {
  final events = StreamController<QuerySnapshot<_Json>>();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      switch (invocation.memberName) {
        #where || #limit => this,
        #snapshots => events.stream,
        _ => super.noSuchMethod(invocation),
      };
}

class _Db implements FirebaseFirestore {
  final query = _Query();

  @override
  CollectionReference<_Json> collection(String collectionPath) => query;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<List<HouseState>> _states(List<bool> fromCache) {
  final db = _Db();
  final states = FirestoreHouseRepository(db).watchMyHouse('u1').toList();
  for (final value in fromCache) {
    db.query.events.add(_EmptySnapshot(fromCache: value));
  }
  unawaited(db.query.events.close());
  return states;
}

void main() {
  test('cache vazio não afirma nada até o servidor responder', () async {
    final states = await _states([true, false]);

    expect(states.first, isA<HouseUnknown>());
    expect(states.last, isA<NoHouse>());
  });

  test(
    'só cache vazio, sem resposta do servidor, continua sem saber',
    () async {
      final states = await _states([true, true]);

      expect(states, everyElement(isA<HouseUnknown>()));
    },
  );

  // ADR 0008, "Offline, por tela": criar casa funciona sem internet e entrar
  // mostra "Sem internet". As duas coisas dependem de a tela de criar/entrar
  // continuar aberta quando a rede cai.
  test('rede cai depois de o servidor dizer que não há casa: continua '
      'sem casa', () async {
    final states = await _states([false, true]);

    expect(states.last, isA<NoHouse>());
  });
}
