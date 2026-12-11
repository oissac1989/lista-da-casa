// Fechar a casa (ADR 0009): o que é gravado e o que acontece quando a
// transação é repetida depois de a resposta se perder.
// ignore_for_file: subtype_of_sealed_class

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/domain/house/house_failure.dart';
import 'package:lista_da_casa/infrastructure/house/firestore_house_repository.dart';

typedef _Json = Map<String, dynamic>;

final _denied = FirebaseException(
  plugin: 'cloud_firestore',
  code: 'permission-denied',
);

class _Doc implements DocumentReference<_Json> {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Snapshot implements DocumentSnapshot<_Json> {
  @override
  _Json data() => {
    'nome': 'Nossa casa',
    'donoUid': 'dono',
    'membros': ['dono'],
    'perfis': {
      'dono': {'nome': 'Dono'},
    },
  };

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
  _QueryResult(this.docs);

  @override
  final List<QueryDocumentSnapshot<_Json>> docs;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Tx implements Transaction {
  _Tx(this.server);

  final _Server server;

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
    DocumentReference<T> documentReference,
  ) async {
    server.reads++;
    if (server.closed) throw _denied;
    return _Snapshot() as DocumentSnapshot<T>;
  }

  @override
  Transaction update(
    DocumentReference<Object?> documentReference,
    Map<Object, Object?> data,
  ) {
    server.writes.add(data);
    return this;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Servidor em memória: depois de fechada, a casa não pode mais ser lida
/// pelo antigo dono, como nas Security Rules.
class _Server implements FirebaseFirestore {
  _Server({
    this.loseFirstAnswer = false,
    this.offlineQuery = false,
    this.timeoutAfterCommit = false,
  });

  final bool loseFirstAnswer;
  final bool timeoutAfterCommit;
  final bool offlineQuery;
  bool closed = false;
  int reads = 0;
  final writes = <Map<Object, Object?>>[];
  GetOptions? queryOptions;

  @override
  CollectionReference<_Json> collection(String collectionPath) =>
      _Collection(this);

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    final result = await transactionHandler(_Tx(this));
    closed = true;
    // O commit valeu, mas a resposta nunca chegou: a transação estoura o tempo.
    if (timeoutAfterCommit) throw TimeoutException('sem resposta');
    // O commit valeu, a resposta se perdeu e o SDK repete a transação.
    if (loseFirstAnswer) return transactionHandler(_Tx(this));
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Collection implements CollectionReference<_Json> {
  _Collection(this.server);

  final _Server server;

  @override
  DocumentReference<_Json> doc([String? path]) => _Doc();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      switch (invocation.memberName) {
        #where => this,
        #get => _answer(
          invocation.positionalArguments.firstOrNull as GetOptions?,
        ),
        _ => super.noSuchMethod(invocation),
      };

  Future<QuerySnapshot<_Json>> _answer(GetOptions? options) async {
    server.queryOptions = options;
    if (server.offlineQuery) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    return _QueryResult([if (!server.closed) _QueryDoc('c')]);
  }
}

Future<void> _leaveAlone(_Server server) =>
    FirestoreHouseRepository(server)
        .leaveHouse(houseId: 'c', uid: 'dono', deleteIfAlone: true);

void main() {
  test('fechar grava a casa sem membros, sem perfis e sem convite', () async {
    final server = _Server();

    await _leaveAlone(server);

    expect(server.writes, [
      {
        'membros': <String>[],
        'perfis': <String, dynamic>{},
        'convite': FieldValue.delete(),
      },
    ]);
  });

  test('resposta perdida: a repetição é negada e não vira erro', () async {
    final server = _Server(loseFirstAnswer: true);

    await _leaveAlone(server);

    expect(server.reads, 2);
    expect(server.writes, hasLength(1));
    // Só o servidor pode confirmar que a pessoa saiu.
    expect(server.queryOptions?.source, Source.server);
  });

  test('resposta perdida e sem confirmação do servidor: é falha', () async {
    final server = _Server(loseFirstAnswer: true, offlineQuery: true);

    await expectLater(_leaveAlone(server), throwsA(isA<HouseActionFailed>()));
  });

  test(
    'tempo esgotado depois de gravar: o servidor confirma, não é erro',
    () async {
      final server = _Server(timeoutAfterCommit: true);

      await _leaveAlone(server);

      expect(server.writes, hasLength(1));
      expect(server.queryOptions?.source, Source.server);
    },
  );

  test(
    'tempo esgotado e servidor sem resposta: continua "sem internet"',
    () async {
      final server = _Server(timeoutAfterCommit: true, offlineQuery: true);

      await expectLater(_leaveAlone(server), throwsA(isA<HouseOffline>()));
    },
  );
}
