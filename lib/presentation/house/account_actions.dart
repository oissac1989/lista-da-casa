import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_da_casa/application/auth/auth_repository.dart';
import 'package:lista_da_casa/presentation/about/about_screen.dart';

/// "Sobre" e "Sair da conta", na barra das telas principais.
List<Widget> accountActions(BuildContext context, WidgetRef ref) => [
  IconButton(
    icon: const Icon(Icons.info_outline_rounded),
    tooltip: 'Sobre o app',
    onPressed: () =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => const AboutScreen())),
  ),
  IconButton(
    icon: const Icon(Icons.logout_rounded),
    tooltip: 'Sair da conta',
    onPressed: () async {
      try {
        await ref.read(authRepositoryProvider).signOut();
      } on Object catch (e) {
        debugPrint('sair falhou: $e');
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não deu para sair agora. Tente de novo.'),
          ),
        );
      }
    },
  ),
];
