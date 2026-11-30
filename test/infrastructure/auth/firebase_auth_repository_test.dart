// Os pacotes `*_platform_interface` abaixo já vêm junto com firebase_auth e
// google_sign_in; só os testes os importam, para trocar o lado nativo por
// falsos sem criar dependência nova.
// ignore_for_file: depend_on_referenced_packages

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:lista_da_casa/application/auth/auth_repository.dart';
import 'package:lista_da_casa/domain/auth/auth_failure.dart';
import 'package:lista_da_casa/infrastructure/auth/firebase_auth_repository.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// Lado nativo do Firebase Auth falso: registra chamadas e falha sob demanda.
class _FakeFirebaseAuthPlatform extends FirebaseAuthPlatform
    with MockPlatformInterfaceMixin {
  _FakeFirebaseAuthPlatform() : super();

  Exception? failWith;
  String? lastEmail;
  int credentialCalls = 0;
  int signOutCalls = 0;

  @override
  FirebaseAuthPlatform delegateFor({required FirebaseApp app}) => this;

  @override
  FirebaseAuthPlatform setInitialValues({
    InternalUserDetails? currentUser,
    String? languageCode,
  }) => this;

  @override
  Future<UserCredentialPlatform> signInWithCredential(
    AuthCredential credential,
  ) async {
    credentialCalls++;
    if (failWith != null) throw failWith!;
    return _FakeCredential(this);
  }

  @override
  Future<UserCredentialPlatform> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    lastEmail = email;
    if (failWith != null) throw failWith!;
    return _FakeCredential(this);
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}

class _FakeCredential extends UserCredentialPlatform
    with MockPlatformInterfaceMixin {
  _FakeCredential(FirebaseAuthPlatform auth) : super(auth: auth);
}

/// Lado nativo do Google Sign-In falso.
class _FakeGooglePlatform extends GoogleSignInPlatform
    with MockPlatformInterfaceMixin {
  Exception? authenticateError;
  String? idToken = 'id-token-falso';
  Exception? signOutError;
  int signOutCalls = 0;

  @override
  Future<void> init(InitParameters params) async {}

  @override
  Future<AuthenticationResults?>? attemptLightweightAuthentication(
    AttemptLightweightAuthenticationParameters params,
  ) => null;

  @override
  bool supportsAuthenticate() => true;

  @override
  Future<AuthenticationResults> authenticate(
    AuthenticateParameters params,
  ) async {
    if (authenticateError != null) throw authenticateError!;
    return AuthenticationResults(
      user: const GoogleSignInUserData(email: 'a@exemplo.test', id: '1'),
      authenticationTokens: AuthenticationTokenData(idToken: idToken),
    );
  }

  @override
  bool authorizationRequiresUserInteraction() => false;

  @override
  Future<ClientAuthorizationTokenData?> clientAuthorizationTokensForScopes(
    ClientAuthorizationTokensForScopesParameters params,
  ) async => null;

  @override
  Future<ServerAuthorizationTokenData?> serverAuthorizationTokensForScopes(
    ServerAuthorizationTokensForScopesParameters params,
  ) async => null;

  @override
  Future<void> signOut(SignOutParams params) async {
    signOutCalls++;
    if (signOutError != null) throw signOutError!;
  }

  @override
  Future<void> disconnect(DisconnectParams params) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // O FirebaseAuth guarda o primeiro lado nativo que recebe: um só falso,
  // com o estado zerado a cada teste.
  final firebase = _FakeFirebaseAuthPlatform();
  late _FakeGooglePlatform google;

  setUpAll(() async {
    FirebaseAuthPlatform.instance = firebase;
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
    GoogleSignInPlatform.instance = _FakeGooglePlatform();
    await GoogleSignIn.instance.initialize();
  });

  setUp(() {
    firebase
      ..failWith = null
      ..lastEmail = null
      ..credentialCalls = 0
      ..signOutCalls = 0;
    google = _FakeGooglePlatform();
    GoogleSignInPlatform.instance = google;
  });

  FirebaseAuthRepository repo({bool emulator = false}) =>
      FirebaseAuthRepository(
        auth: FirebaseAuth.instance,
        google: GoogleSignIn.instance,
        usingEmulator: emulator,
      );

  Future<AuthFailure> failureOf(Future<void> Function() action) async {
    try {
      await action();
    } on AuthFailure catch (f) {
      return f;
    }
    fail('Era para lançar AuthFailure');
  }

  group('signInWithGoogle', () {
    test('troca o idToken do Google pela sessão do Firebase', () async {
      await repo().signInWithGoogle();
      expect(firebase.credentialCalls, 1);
    });

    for (final (code, esperado) in <(GoogleSignInExceptionCode, Matcher)>[
      (GoogleSignInExceptionCode.canceled, isA<SignInCancelled>()),
      (GoogleSignInExceptionCode.interrupted, isA<SignInCancelled>()),
      (
        GoogleSignInExceptionCode.clientConfigurationError,
        isA<SignInMisconfigured>(),
      ),
      (
        GoogleSignInExceptionCode.providerConfigurationError,
        isA<SignInMisconfigured>(),
      ),
      (GoogleSignInExceptionCode.uiUnavailable, isA<SignInFailed>()),
      (GoogleSignInExceptionCode.unknownError, isA<SignInFailed>()),
    ]) {
      test('erro do Google ${code.name} vira o AuthFailure certo', () async {
        google.authenticateError = GoogleSignInException(code: code);
        final failure = await failureOf(repo().signInWithGoogle);
        expect(failure, esperado);
        expect(firebase.credentialCalls, 0, reason: 'nem chega ao Firebase');
      });
    }

    test('Google sem idToken é configuração errada', () async {
      google.idToken = null;
      final failure = await failureOf(repo().signInWithGoogle);
      expect(failure, isA<SignInMisconfigured>());
      expect(firebase.credentialCalls, 0);
    });

    for (final (code, esperado) in <(String, Matcher)>[
      ('network-request-failed', isA<NoConnection>()),
      ('operation-not-allowed', isA<SignInMisconfigured>()),
      ('invalid-api-key', isA<SignInMisconfigured>()),
      ('app-not-authorized', isA<SignInMisconfigured>()),
      ('user-disabled', isA<SignInFailed>()),
      ('invalid-credential', isA<SignInFailed>()),
    ]) {
      test('erro do Firebase $code vira o AuthFailure certo', () async {
        firebase.failWith = FirebaseAuthException(code: code);
        final failure = await failureOf(repo().signInWithGoogle);
        expect(failure, esperado);
      });
    }
  });

  group('usuário de teste', () {
    test('fora do emulador é recusado antes de falar com o Firebase', () async {
      final r = repo();
      expect(r.supportsTestUsers, isFalse);
      final failure = await failureOf(() => r.signInAsTestUser(TestUser.dono));
      expect(failure, isA<SignInMisconfigured>());
      expect(firebase.lastEmail, isNull);
    });

    test('no emulador entra com o e-mail do usuário', () async {
      final r = repo(emulator: true);
      expect(r.supportsTestUsers, isTrue);
      await r.signInAsTestUser(TestUser.membro);
      expect(firebase.lastEmail, 'membro@lista-da-casa.test');
    });

    test('no emulador, erro do Firebase vira AuthFailure', () async {
      firebase.failWith = FirebaseAuthException(code: 'user-not-found');
      final failure = await failureOf(
        () => repo(emulator: true).signInAsTestUser(TestUser.dono),
      );
      expect(failure, isA<SignInFailed>());
    });
  });

  group('signOut', () {
    test('sai do Google e do Firebase', () async {
      await repo().signOut();
      expect(google.signOutCalls, 1);
      expect(firebase.signOutCalls, 1);
    });

    test('se o Google falhar, ainda sai do Firebase', () async {
      google.signOutError = Exception('sem Google Play');
      await repo().signOut();
      expect(firebase.signOutCalls, 1);
    });
  });
}
