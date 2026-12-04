import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_da_casa/application/house/house_repository.dart';
import 'package:lista_da_casa/domain/auth/app_user.dart';
import 'package:lista_da_casa/domain/house/house.dart';
import 'package:lista_da_casa/domain/house/invite_code.dart';
import 'package:lista_da_casa/presentation/house/account_actions.dart';
import 'package:lista_da_casa/presentation/house/house_messages.dart';
import 'package:lista_da_casa/presentation/house/qr_scan_screen.dart';
import 'package:lista_da_casa/presentation/theme/app_theme.dart';

/// Criar uma casa ou entrar numa (tela 2 do protótipo).
class HouseSetupScreen extends ConsumerStatefulWidget {
  const HouseSetupScreen({required this.user, super.key});

  final AppUser user;

  @override
  ConsumerState<HouseSetupScreen> createState() => _HouseSetupScreenState();
}

class _HouseSetupScreenState extends ConsumerState<HouseSetupScreen> {
  final _name = TextEditingController(text: 'Nossa casa');
  final _code = TextEditingController();
  String? _nameError;
  String? _codeError;
  bool _creating = false;
  bool _joining = false;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  void _create() {
    if (_creating || _joining) return;
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Dê um nome para a casa.');
      return;
    }
    setState(() {
      _nameError = null;
      _creating = true;
    });
    // A tela troca assim que a casa aparece no aparelho, então o aviso de
    // recusa precisa do messenger do app, que continua existindo.
    final messenger = ScaffoldMessenger.of(context);
    unawaited(
      ref
          .read(houseRepositoryProvider)
          .createHouse(nome: name, owner: widget.user)
          .catchError((Object e) {
            debugPrint('criar casa falhou: $e');
            if (mounted) setState(() => _creating = false);
            messenger.showSnackBar(
              const SnackBar(
                content: Text('Não deu para criar a casa. Tente de novo.'),
              ),
            );
          }),
    );
  }

  Future<void> _join() async {
    if (_creating || _joining) return;
    final code = InviteCode.tryParse(_code.text);
    if (code == null) {
      setState(
        () => _codeError = 'O código tem 8 letras e números, como KX7M-42PQ.',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _codeError = null;
      _joining = true;
    });
    String? error;
    try {
      await ref
          .read(houseRepositoryProvider)
          .joinHouse(code: code, user: widget.user);
    } on Object catch (e) {
      debugPrint('entrar na casa falhou: $e');
      error = houseMessage(e);
    }
    if (!mounted) return;
    setState(() {
      _codeError = error;
      _joining = false;
    });
  }

  Future<void> _scan() async {
    // Sem isso o teclado reabre ao voltar e cobre o resultado.
    FocusScope.of(context).unfocus();
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const QrScanScreen()),
    );
    if (code == null || !mounted) return;
    _code.text = InviteCode.format(code);
    await _join();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = _creating || _joining;

    return Scaffold(
      appBar: AppBar(actions: accountActions(context, ref)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Olá, ${widget.user.primeiroNome}',
                key: const Key('setup-greeting'),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text('Sua casa', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text(
                'Cada casa tem suas listas, seu orçamento e seus membros. '
                'Crie uma nova ou entre na casa de quem te convidou.',
              ),
              const SizedBox(height: 22),
              Text('Criar uma casa', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                key: const Key('house-name'),
                controller: _name,
                maxLength: House.maxNameLength,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _create(),
                decoration: InputDecoration(
                  labelText: 'Nome da casa',
                  errorText: _nameError,
                  errorMaxLines: 3,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: busy ? null : _create,
                child: const Text('Criar casa'),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 22),
                child: Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('ou'),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
              ),
              Text('Entrar numa casa', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                key: const Key('invite-code'),
                controller: _code,
                autocorrect: false,
                enableSuggestions: false,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.go,
                onSubmitted: (_) => _join(),
                // Sobra para o erro e o "Entrar" ficarem acima do teclado.
                scrollPadding: const EdgeInsets.only(bottom: 180),
                onChanged: (_) {
                  if (_codeError != null) setState(() => _codeError = null);
                },
                decoration: InputDecoration(
                  labelText: 'Código do convite',
                  hintText: 'Ex.: KX7M-42PQ',
                  errorText: _codeError,
                  errorMaxLines: 4,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: busy ? null : _join,
                child: _joining
                    ? const SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(
                          semanticsLabel: 'Entrando…',
                        ),
                      )
                    : const Text('Entrar'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: busy ? null : _scan,
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: const Text('Ler QR code'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
