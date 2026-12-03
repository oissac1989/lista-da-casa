import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:lista_da_casa/application/auth/auth_repository.dart';
import 'package:lista_da_casa/domain/auth/app_user.dart';
import 'package:lista_da_casa/domain/auth/auth_failure.dart';

/// Login com Google pelo Firebase Auth.
///
/// O Google entrega um `idToken`; o Firebase troca esse token pela sessão,
/// que fica guardada no aparelho (por isso o app abre logado sem rede).
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required this._auth,
    required this._google,
    required this.usingEmulator,
  });

  final FirebaseAuth _auth;
  final GoogleSignIn _google;

  /// Ligado ao Emulator Suite: libera os usuários de teste.
  final bool usingEmulator;

  /// Senha dos usuários de teste. Só vale no emulador, que roda no PC e
  /// não guarda nada real; os mesmos dados estão em `tool/seed_emulador.py`.
  static const testPassword = 'senha-de-teste-do-emulador';

  @override
  Stream<AppUser?> authStateChanges() => _auth.authStateChanges().map(
    (u) => u == null
        ? null
        : AppUser(
            uid: u.uid,
            nome: u.displayName,
            email: u.email,
            fotoUrl: u.photoURL,
          ),
  );

  @override
  bool get supportsTestUsers => usingEmulator;

  @override
  Future<void> signInWithGoogle() async {
    final GoogleSignInAccount account;
    try {
      account = await _google.authenticate();
    } on GoogleSignInException catch (e) {
      throw _fromGoogle(e);
    }

    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const SignInMisconfigured('Google não devolveu idToken');
    }

    try {
      await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
    } on FirebaseAuthException catch (e) {
      throw _fromFirebase(e);
    }
  }

  @override
  Future<void> signInAsTestUser(TestUser user) async {
    if (!usingEmulator) {
      // Nunca em projeto de verdade: o provedor de senha nem está ligado lá.
      throw const SignInMisconfigured('usuário de teste fora do emulador');
    }
    try {
      await _auth.signInWithEmailAndPassword(
        email: user.email,
        password: testPassword,
      );
    } on FirebaseAuthException catch (e) {
      throw _fromFirebase(e);
    }
  }

  @override
  Future<void> signOut() async {
    // Sai do Google também, para a próxima entrada perguntar a conta.
    try {
      await _google.signOut();
    } on Object catch (e) {
      debugPrint('signOut do Google falhou (segue com o Firebase): $e');
    }
    await _auth.signOut();
  }

  static AuthFailure _fromGoogle(GoogleSignInException e) => switch (e.code) {
    GoogleSignInExceptionCode.canceled ||
    GoogleSignInExceptionCode.interrupted => const SignInCancelled(),
    GoogleSignInExceptionCode.clientConfigurationError ||
    GoogleSignInExceptionCode.providerConfigurationError => SignInMisconfigured(
      '${e.code.name}: ${e.description}',
    ),
    _ => SignInFailed('${e.code.name}: ${e.description}'),
  };

  static AuthFailure _fromFirebase(FirebaseAuthException e) => switch (e.code) {
    'network-request-failed' => const NoConnection(),
    'operation-not-allowed' ||
    'invalid-api-key' ||
    'app-not-authorized' => SignInMisconfigured(e.code),
    _ => SignInFailed('${e.code}: ${e.message}'),
  };
}
