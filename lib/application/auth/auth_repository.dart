import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_da_casa/domain/auth/app_user.dart';

/// Usuários de teste que existem só no Emulator Suite (ADR 0003).
/// Os e-mails usam o domínio reservado `.test`, que não existe de verdade.
enum TestUser {
  dono('dono@lista-da-casa.test', 'Dono da casa'),
  membro('membro@lista-da-casa.test', 'Membro da casa'),
  deFora('de-fora@lista-da-casa.test', 'Pessoa de fora');

  const TestUser(this.email, this.rotulo);
  final String email;
  final String rotulo;
}

/// Login e sessão. A implementação real usa Firebase Auth + Google
/// (infrastructure); os testes usam uma falsa.
abstract interface class AuthRepository {
  /// Usuário atual e cada mudança (entrou, saiu). Funciona sem rede quando
  /// a pessoa já entrou antes: a sessão fica guardada no aparelho.
  Stream<AppUser?> authStateChanges();

  /// Abre a escolha de conta Google. Lança `AuthFailure` se não entrar.
  Future<void> signInWithGoogle();

  /// Só existe ligado ao Emulator Suite.
  bool get supportsTestUsers;

  /// Entra com um usuário de teste do emulador. Lança `AuthFailure`.
  Future<void> signInAsTestUser(TestUser user);

  Future<void> signOut();
}

/// Ligado em `main.dart` (ou no teste) com `overrideWithValue`.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => throw UnimplementedError(
    'authRepositoryProvider não foi ligado: faça o override em main.dart.',
  ),
);

/// Quem está logado agora (`null` = ninguém).
final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);
