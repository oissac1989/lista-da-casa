// Fakes mínimos de transação: guardam o que o repositório leu e escreveu.
// ignore_for_file: subtype_of_sealed_class

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/domain/house/house_failure.dart';
import 'package:lista_da_casa/infrastructure/house/firestore_house_repository.dart';

typedef _Json = Map<String, dynamic>;

class _Doc implements DocumentReference<_Json> {
  _Doc(this.path);

  @override
  final String path;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _QueryDoc implements QueryDocumentSnapshot<_Json> {
  _QueryDoc(this.id);

  @override
  final String id;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _QueryResult implements QuerySnapshot<_Json> {
  _QueryResult(List<String> ids) : docs = [for (final id in ids) _QueryDoc(id)];

  @override
  final List<QueryDocumentSnapshot<_Json>> docs;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Consulta "minhas casas" respondida pelo servidor.
class _Query implements Query<_Json> {
  _Query(this.ids);

  final List<String> ids;

  @override
  Future<QuerySnapshot<_Json>> get([GetOptions? options]) async =>
      _QueryResult(ids);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Collection implements CollectionReference<_Json> {
  _Collection(this.name, this.myHouses);

  final String name;
  final List<String> myHouses;

  @override
  Query<_Json> where(
    Object field, {
    Object? isEqualTo,
    Object? isNotEqualTo,
    Object? isLessThan,
    Object? isLessThanOrEqualTo,
    Object? isGreaterThan,
    Object? isGreaterThanOrEqualTo,
    Object? arrayContains,
    Iterable<Object?>? arrayContainsAny,
    Iterable<Object?>? whereIn,
    Iterable<Object?>? whereNotIn,
    bool? isNull,
  }) => _Query(myHouses);

  @override
  DocumentReference<_Json> doc([String? path]) => _Doc('$name/$path');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Snapshot implements DocumentSnapshot<_Json> {
  _Snapshot(this._data);

  final _Json? _data;

  @override
  _Json? data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Tx implements Transaction {
  _Tx(this.house);

  final _Json? house;
  final log = <String>[];

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
    DocumentReference<T> documentReference,
  ) async {
    log.add('get ${documentReference.path}');
    return _Snapshot(house) as DocumentSnapshot<T>;
  }

  @override
  Transaction set<T>(
    DocumentReference<T> documentReference,
    T data, [
    SetOptions? options,
  ]) {
    log.add('set ${documentReference.path}');
    return this;
  }

  @override
  Transaction update(
    DocumentReference<Object?> documentReference,
    Map<Object, Object?> data,
  ) {
    log.add('update ${documentReference.path} ${data.keys.join(',')}');
    return this;
  }

  @override
  Transaction delete(DocumentReference<Object?> documentReference) {
    log.add('delete ${documentReference.path}');
    return this;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Db implements FirebaseFirestore {
  _Db([_Json? house, this.failure, this.myHouses = const []]) : tx = _Tx(house);

  final _Tx tx;

  /// Erro devolvido pela transação, no lugar de executá-la.
  final FirebaseException? failure;
  final List<String> myHouses;

  @override
  CollectionReference<_Json> collection(String collectionPath) =>
      _Collection(collectionPath, myHouses);

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) {
    final error = failure;
    return error == null ? transactionHandler(tx) : Future<T>.error(error);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

_Json _house(List<String> members) => {
  'nome': 'Nossa casa',
  'donoUid': 'dono',
  'membros': members,
  'perfis': <String, dynamic>{},
  'convite': {'codigo': 'KX7M42PQ', 'expiraEm': Timestamp.now()},
};

void main() {
  test('dono sozinho que confirmou fecha a casa sem apagar nada', () async {
    final db = _Db(_house(['dono']));

    await FirestoreHouseRepository(db)
        .leaveHouse(houseId: 'c', uid: 'dono', deleteIfAlone: true);

    expect(db.tx.log, [
      'get households/c',
      'update households/c membros,perfis,convite',
    ]);
  });

  test('ficou sozinho sem ter confirmado apagar: nada é escrito', () async {
    final db = _Db(_house(['dono']));

    await expectLater(
      FirestoreHouseRepository(db).leaveHouse(houseId: 'c', uid: 'dono'),
      throwsA(isA<HouseChanged>()),
    );
    expect(db.tx.log, ['get households/c']);
  });

  test('alguém entrou depois da confirmação: não apaga a casa', () async {
    final db = _Db(_house(['dono', 'novo']));

    await expectLater(
      FirestoreHouseRepository(db)
          .leaveHouse(houseId: 'c', uid: 'dono', deleteIfAlone: true),
      throwsA(isA<HouseChanged>()),
    );
    expect(db.tx.log, ['get households/c']);
  });

  final denied = FirebaseException(
    plugin: 'cloud_firestore',
    code: 'permission-denied',
  );

  test('saída negada, mas o servidor confirma que saiu: não é falha', () async {
    await FirestoreHouseRepository(_Db(null, denied))
        .leaveHouse(houseId: 'c', uid: 'dono');
  });

  test('saída negada e a pessoa continua na casa: falha', () async {
    await expectLater(
      FirestoreHouseRepository(_Db(null, denied, ['c']))
          .leaveHouse(houseId: 'c', uid: 'dono'),
      throwsA(isA<HouseActionFailed>()),
    );
  });

  test(
    'gerar, cancelar e remover não leem a casa nem apagam ponteiro',
    () async {
      final renew = _Db();
      final revoke = _Db();
      final remove = _Db();

      await FirestoreHouseRepository(renew).renewInvite('c');
      await FirestoreHouseRepository(revoke).revokeInvite('c');
      await FirestoreHouseRepository(remove)
          .removeMember(houseId: 'c', uid: 'u');

      expect(renew.tx.log, [
        matches(r'^set invites/[A-HJKMNP-Z2-9]{8}$'),
        'update households/c convite',
      ]);
      expect(revoke.tx.log, ['update households/c convite']);
      expect(remove.tx.log, ['update households/c membros,perfis.u,convite']);
    },
  );
}
