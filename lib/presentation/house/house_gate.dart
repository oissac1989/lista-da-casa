import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_da_casa/application/house/house_repository.dart';
import 'package:lista_da_casa/domain/auth/app_user.dart';
import 'package:lista_da_casa/domain/house/house.dart';
import 'package:lista_da_casa/presentation/home/home_screen.dart';
import 'package:lista_da_casa/presentation/house/account_actions.dart';
import 'package:lista_da_casa/presentation/house/house_setup_screen.dart';
import 'package:lista_da_casa/presentation/theme/app_theme.dart';

/// Depois do login: início para quem tem casa, criar/entrar para quem não tem.
class HouseGate extends ConsumerWidget {
  const HouseGate({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final house = ref.watch(myHouseProvider(user.uid));

    return house.when(
      // "Tentar de novo" precisa mostrar que está tentando.
      skipLoadingOnRefresh: false,
      data: (state) => switch (state) {
        InHouse(:final house) => HomeScreen(user: user, house: house),
        NoHouse() => HouseSetupScreen(user: user),
        HouseUnknown() => const _Waiting(),
      },
      error: (error, _) {
        debugPrint('não deu para ler a casa: $error');
        return _Waiting(onRetry: () => ref.invalidate(myHouseProvider));
      },
      loading: () => const _Waiting(),
    );
  }
}

class _Waiting extends ConsumerWidget {
  const _Waiting({this.onRetry});

  /// Presente quando a leitura falhou.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failed = onRetry != null;

    return Scaffold(
      appBar: AppBar(actions: accountActions(context, ref)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.pagePadding),
            child: Column(
              children: [
                if (!failed) ...[
                  const CircularProgressIndicator(
                    semanticsLabel: 'Carregando…',
                  ),
                  const SizedBox(height: 22),
                ],
                Semantics(
                  liveRegion: true,
                  child: Text(
                    failed
                        ? 'Não deu para abrir sua casa.'
                        : 'Procurando sua casa… Na primeira vez neste '
                              'aparelho é preciso estar com internet. Se você '
                              'está com internet e nada acontece, saia da '
                              'conta e entre de novo.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                if (failed) ...[
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: onRetry,
                    child: const Text('Tentar de novo'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
