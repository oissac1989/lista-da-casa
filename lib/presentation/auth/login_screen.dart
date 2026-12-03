import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_da_casa/application/auth/auth_repository.dart';
import 'package:lista_da_casa/domain/auth/auth_failure.dart';
import 'package:lista_da_casa/presentation/theme/app_theme.dart';

/// Tela 1 do protótipo: boas-vindas e "Entrar com a conta Google".
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<void> Function(AuthRepository repo) action) async {
    if (_busy) return; // toque repetido enquanto já está entrando
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action(ref.read(authRepositoryProvider));
      // Deu certo: o AuthGate troca de tela sozinho.
    } on AuthFailure catch (failure) {
      debugPrint('login: $failure'); // o motivo técnico fica no log
      if (!mounted) return;
      setState(() => _error = _message(failure));
    } on Object catch (e) {
      // Erro que a infraestrutura não previu: mostra a mensagem genérica
      // em vez de deixar a tela muda.
      debugPrint('login falhou com erro inesperado: $e');
      if (!mounted) return;
      setState(() => _error = _message(SignInFailed('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String? _message(AuthFailure failure) => switch (failure) {
    SignInCancelled() => null, // a pessoa desistiu: não é erro
    NoConnection() => 'Sem internet. Para entrar pela primeira vez, conecte-se e tente de novo.',
    SignInMisconfigured() =>
      'O login com Google não está configurado neste aparelho. '
          'Avise quem cuida do app.',
    SignInFailed() => 'Não deu para entrar agora. Tente de novo.',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final repo = ref.watch(authRepositoryProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          children: [
            const SizedBox(height: 32),
            Icon(
              Icons.shopping_basket_rounded,
              size: 56,
              color: scheme.primary,
            ),
            const SizedBox(height: 16),
            Text('Lista da Casa', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'A lista de compras de toda a casa, atualizada na hora para '
              'todo mundo. Funciona até sem sinal no mercado.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            const _Feature(
              icon: Icons.groups_rounded,
              text: 'Todos da casa veem cada mudança na hora',
            ),
            const _Feature(
              icon: Icons.savings_rounded,
              text: 'Preços, orçamento do mês e histórico',
            ),
            const _Feature(
              icon: Icons.cloud_off_rounded,
              text: 'Abre sem internet e sincroniza depois',
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _busy ? null : () => _run((r) => r.signInWithGoogle()),
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.login_rounded),
              label: Text(_busy ? 'Entrando…' : 'Entrar com a conta Google'),
            ),
            const SizedBox(height: 12),
            Text(
              'Sua conta serve só para mostrar quem adicionou cada item.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            Semantics(
              liveRegion: true,
              child: _error == null
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        _error!,
                        key: const Key('login-error'),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheme.error,
                        ),
                      ),
                    ),
            ),
            if (repo.supportsTestUsers) ...[
              const SizedBox(height: 28),
              const Divider(),
              const SizedBox(height: 12),
              Text(
                'Emulador: entrar como usuário de teste',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final user in TestUser.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(AppTheme.minTapTarget),
                    ),
                    onPressed: _busy
                        ? null
                        : () => _run((r) => r.signInAsTestUser(user)),
                    child: Text(user.rotulo),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ExcludeSemantics(child: Icon(icon, color: theme.colorScheme.primary)),
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
