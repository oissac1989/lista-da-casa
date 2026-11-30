import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_da_casa/application/auth/auth_repository.dart';
import 'package:lista_da_casa/presentation/auth/login_screen.dart';
import 'package:lista_da_casa/presentation/home/home_screen.dart';

/// Decide a primeira tela: login para quem não entrou, início para quem já
/// entrou. A sessão fica no aparelho, então abre sem internet (ADR 0004).
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);

    return auth.when(
      data: (user) =>
          user == null ? const LoginScreen() : HomeScreen(user: user),
      // Erro ao ler a sessão: mostrar o login é o caminho seguro.
      error: (error, _) {
        debugPrint('sessão ilegível, voltando ao login: $error');
        return const LoginScreen();
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(semanticsLabel: 'Carregando…'),
        ),
      ),
    );
  }
}
