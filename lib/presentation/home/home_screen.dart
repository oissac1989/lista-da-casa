import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_da_casa/domain/auth/app_user.dart';
import 'package:lista_da_casa/domain/house/house.dart';
import 'package:lista_da_casa/presentation/house/account_actions.dart';
import 'package:lista_da_casa/presentation/house/members_screen.dart';
import 'package:lista_da_casa/presentation/theme/app_theme.dart';

/// Início provisório. As listas de verdade chegam na fase 4.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({required this.user, required this.house, super.key});

  final AppUser user;
  final House house;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista da Casa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.group_rounded),
            tooltip: 'Casa e membros',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => MembersScreen(user: user),
              ),
            ),
          ),
          ...accountActions(context, ref),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          children: [
            Text(
              'Olá, ${user.primeiroNome}',
              key: const Key('home-greeting'),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text('Listas', style: theme.textTheme.headlineMedium),
            Text(house.nome, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 22),
            Icon(
              Icons.shopping_basket_rounded,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 14),
            Text(
              'Nenhuma lista ainda',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Em breve você vai criar aqui as listas de compras da casa.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
