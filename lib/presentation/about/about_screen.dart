import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lista_da_casa/application/app_info/app_version_providers.dart';
import 'package:lista_da_casa/presentation/theme/app_theme.dart';

/// Tela "Sobre": nome do app e versão instalada.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final version = ref.watch(appVersionProvider);

    final versionText = version.when(
      data: (v) => 'Versão ${v.label}',
      loading: () => 'Carregando versão…',
      error: (_, _) => 'Versão indisponível',
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Sobre')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          children: [
            Text('Lista da Casa', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                versionText,
                key: const Key('about-version'),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Lista de compras compartilhada da casa. Funciona sem '
              'internet dentro do mercado e mostra o preço por kg ou litro.',
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
