import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_da_casa/application/app_info/app_version_providers.dart';
import 'package:lista_da_casa/application/auth/auth_repository.dart';
import 'package:lista_da_casa/application/house/house_repository.dart';
import 'package:lista_da_casa/domain/app_info/app_version.dart';
import 'package:lista_da_casa/domain/auth/app_user.dart';
import 'package:lista_da_casa/domain/auth/auth_failure.dart';
import 'package:lista_da_casa/domain/house/house.dart';
import 'package:lista_da_casa/domain/house/house_failure.dart';
import 'package:lista_da_casa/presentation/app.dart';

const testUser = AppUser(
  uid: 'u1',
  nome: 'Maria Teste',
  email: 'maria@exemplo.test',
);

final testHouse = House(
  id: 'casa',
  nome: 'Nossa casa',
  donoUid: testUser.uid,
  membros: [
    Member(uid: testUser.uid, nome: 'Maria Teste', entrouEm: DateTime(2026)),
    Member(uid: 'u2', nome: 'Beto', entrouEm: DateTime(2026, 10, 12)),
  ],
);

/// Casa falsa, em memória. Registra as chamadas; `failNext` faz a próxima
/// ação falhar.
class FakeHouseRepository implements HouseRepository {
  FakeHouseRepository([HouseState? initial])
    : _state = initial ?? InHouse(testHouse);

  HouseState _state;
  final _changes = StreamController<HouseState>.broadcast();
  final calls = <String>[];
  HouseFailure? failNext;
  Completer<void>? hold;

  /// Erro ao escutar a casa (ex.: leitura negada).
  Error? watchError;

  void emit(HouseState state) {
    _state = state;
    _changes.add(state);
  }

  @override
  Stream<HouseState> watchMyHouse(String uid) async* {
    final error = watchError;
    if (error != null) throw error;
    yield _state;
    yield* _changes.stream;
  }

  Future<void> _act(String call) async {
    calls.add(call);
    if (hold != null) await hold!.future;
    final failure = failNext;
    if (failure != null) {
      failNext = null;
      throw failure;
    }
  }

  @override
  Future<void> createHouse({required String nome, required AppUser owner}) =>
      _act('create $nome ${owner.uid}');

  @override
  Future<void> joinHouse({required String code, required AppUser user}) =>
      _act('join $code ${user.uid}');

  @override
  Future<void> renewInvite(String houseId) => _act('renew $houseId');

  @override
  Future<void> revokeInvite(String houseId) => _act('revoke $houseId');

  @override
  Future<void> removeMember({required String houseId, required String uid}) =>
      _act('remove $uid');

  @override
  Future<void> leaveHouse({
    required String houseId,
    required String uid,
    String? newOwnerUid,
    bool deleteIfAlone = false,
  }) {
    lastDeleteIfAlone = deleteIfAlone;
    return _act('leave $uid $newOwnerUid');
  }

  bool? lastDeleteIfAlone;
}

class FakeInviteSharer implements InviteSharer {
  final shared = <String>[];

  @override
  Future<void> share(String text) async => shared.add(text);
}

class FakeVersionSource implements AppVersionSource {
  FakeVersionSource([Future<AppVersion> Function()? result])
    : _result =
          result ??
          (() async => const AppVersion(version: '0.1.0', buildNumber: '1'));

  final Future<AppVersion> Function() _result;

  @override
  Future<AppVersion> read() => _result();
}

/// Login falso, em memória. `failNext` faz a próxima entrada falhar.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? signedIn, this.supportsTestUsers = false})
    : _current = signedIn;

  AppUser? _current;
  final _changes = StreamController<AppUser?>.broadcast();

  @override
  final bool supportsTestUsers;

  AuthFailure? failNext;

  /// Erro que a infraestrutura não previu (não é `AuthFailure`).
  Error? crashNext;
  Error? signOutError;
  Completer<void>? holdSignIn;
  int googleCalls = 0;
  TestUser? lastTestUser;
  int signOutCalls = 0;

  AppUser? get current => _current;

  void _set(AppUser? user) {
    _current = user;
    _changes.add(user);
  }

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _current;
    yield* _changes.stream;
  }

  Future<void> _attempt(AppUser user) async {
    if (holdSignIn != null) await holdSignIn!.future;
    final crash = crashNext;
    if (crash != null) {
      crashNext = null;
      throw crash;
    }
    final failure = failNext;
    if (failure != null) {
      failNext = null;
      throw failure;
    }
    _set(user);
  }

  @override
  Future<void> signInWithGoogle() {
    googleCalls++;
    return _attempt(testUser);
  }

  @override
  Future<void> signInAsTestUser(TestUser user) {
    lastTestUser = user;
    return _attempt(
      AppUser(uid: user.name, nome: user.rotulo, email: user.email),
    );
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    final error = signOutError;
    if (error != null) throw error;
    _set(null);
  }

  Future<void> dispose() => _changes.close();
}

/// O app inteiro com as dependências falsas.
Widget testApp({
  AuthRepository? auth,
  AppVersionSource? version,
  HouseRepository? houses,
  InviteSharer? sharer,
}) => ProviderScope(
  overrides: [
    authRepositoryProvider.overrideWithValue(
      auth ?? FakeAuthRepository(signedIn: testUser),
    ),
    houseRepositoryProvider.overrideWithValue(houses ?? FakeHouseRepository()),
    inviteSharerProvider.overrideWithValue(sharer ?? FakeInviteSharer()),
    appVersionSourceProvider.overrideWithValue(version ?? FakeVersionSource()),
  ],
  child: const ListaDaCasaApp(),
);
