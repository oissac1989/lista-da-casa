import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_da_casa/application/house/house_repository.dart';
import 'package:lista_da_casa/domain/auth/app_user.dart';
import 'package:lista_da_casa/domain/house/house.dart';
import 'package:lista_da_casa/domain/house/invite_code.dart';
import 'package:lista_da_casa/presentation/house/house_messages.dart';
import 'package:lista_da_casa/presentation/theme/app_colors.dart';
import 'package:lista_da_casa/presentation/theme/app_theme.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Casa e membros (tela 11 do protótipo).
class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({required this.user, super.key});

  final AppUser user;

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  bool _busy = false;

  String get _uid => widget.user.uid;
  HouseRepository get _houses => ref.read(houseRepositoryProvider);

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (e) {
      debugPrint('ação na casa falhou: $e');
      if (mounted) _say(houseMessage(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _share(House house, Invite invite) => _run(
    () => ref
        .read(inviteSharerProvider)
        .share(
          'Entre na casa "${house.nome}": abra o app Lista da Casa e, em '
          '"Entrar numa casa", digite ${InviteCode.format(invite.codigo)}. '
          'Vale até ${_date(invite.expiraEm)}',
        ),
  );

  Future<void> _copy(Invite invite) async {
    await Clipboard.setData(
      ClipboardData(text: InviteCode.format(invite.codigo)),
    );
    if (mounted) _say('Código copiado.');
  }

  Future<bool> _confirm(String title, String text, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(text),
          scrollable: true,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: _destructive(context),
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _revoke(House house) async {
    final ok = await _confirm(
      'Invalidar o convite?',
      'O código deixa de valer, mesmo para quem já recebeu.',
      'Invalidar',
    );
    if (!ok || !mounted) return;
    await _run(() async {
      await _houses.revokeInvite(house.id);
      if (mounted) _say('Convite invalidado.');
    });
  }

  Future<void> _remove(House house, Member member) async {
    final ok = await _confirm(
      'Remover ${member.nome}?',
      'A pessoa deixa de ver as listas da casa. O convite atual também é '
          'cancelado.',
      'Remover',
    );
    if (!ok || !mounted) return;
    await _run(() => _houses.removeMember(houseId: house.id, uid: member.uid));
  }

  Future<void> _leave(House house) async {
    final others = house.others(_uid);
    String? newOwner;
    if (house.isOwner(_uid) && others.isNotEmpty) {
      newOwner = await _chooseNewOwner(others);
      if (newOwner == null) return;
    } else {
      final ok = await _confirm(
        'Sair da casa?',
        others.isEmpty
            ? 'Você é a única pessoa. Ao sair, a casa é apagada.'
            : 'Para voltar, você vai precisar de um convite novo.',
        'Sair',
      );
      if (!ok) return;
    }
    if (!mounted) return;
    await _run(
      () => _houses.leaveHouse(
        houseId: house.id,
        uid: _uid,
        newOwnerUid: newOwner,
        deleteIfAlone: others.isEmpty,
      ),
    );
  }

  Future<String?> _chooseNewOwner(List<Member> others) {
    const padding = EdgeInsets.symmetric(horizontal: 24, vertical: 14);
    return showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Sair: quem fica como dono?'),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text('Você sai da casa assim que escolher.'),
          ),
          for (final member in others)
            Semantics(
              button: true,
              child: SimpleDialogOption(
                padding: padding,
                onPressed: () => Navigator.pop(context, member.uid),
                child: Row(
                  children: [
                    const Icon(Icons.person_rounded),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Passar para ${member.nome} e sair')),
                  ],
                ),
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _date(DateTime date) =>
      MaterialLocalizations.of(context).formatShortMonthDay(date.toLocal());

  static ButtonStyle _destructive(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FilledButton.styleFrom(
      // O tema estica os botões; no diálogo, o destrutivo não pode dominar.
      minimumSize: const Size(96, 48),
      backgroundColor: colors.error,
      foregroundColor: colors.onError,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Saiu ou foi removido com esta tela aberta: volta para o começo.
    ref.listen(myHouseProvider(_uid), (_, next) {
      if (next.value is NoHouse) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    });
    final state = ref.watch(myHouseProvider(_uid)).value;
    if (state is! InHouse) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Carregando…'),
        ),
      );
    }
    final house = state.house;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(house.nome)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_busy)
                const LinearProgressIndicator(semanticsLabel: 'Aguarde…'),
              _invite(house),
              const SizedBox(height: 22),
              Text(
                'Membros (${house.membros.length})',
                style: theme.textTheme.titleLarge,
              ),
              for (final member in house.membros) _member(house, member),
              const SizedBox(height: 22),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                onPressed: _busy ? null : () => _leave(house),
                child: const Text('Sair da casa'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _invite(House house) {
    final theme = Theme.of(context);
    final invite = house.convite;
    final valid = invite != null && invite.validoEm(DateTime.now());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Convidar alguém', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            if (!valid) ...[
              Text(
                invite == null
                    ? 'Gere um código para chamar alguém para a casa.'
                    : 'O último convite venceu.',
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy
                    ? null
                    : () => _run(() => _houses.renewInvite(house.id)),
                child: const Text('Gerar convite'),
              ),
            ] else ...[
              Center(
                child: QrImageView(
                  data: invite.codigo,
                  size: 200,
                  // Margem clara em volta: os leitores precisam dela.
                  padding: const EdgeInsets.all(20),
                  backgroundColor: QrColors.background,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: QrColors.foreground,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: QrColors.foreground,
                  ),
                  semanticsLabel: 'QR code do convite',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                InviteCode.format(invite.codigo),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium,
              ),
              Text(
                'Vale até ${_date(invite.expiraEm)}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _busy ? null : () => _share(house, invite),
                icon: const Icon(Icons.share_rounded),
                label: const Text('Enviar convite'),
              ),
              TextButton(
                onPressed: () => _copy(invite),
                child: const Text('Copiar código'),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                onPressed: _busy ? null : () => _revoke(house),
                child: const Text('Invalidar convite'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _member(House house, Member member) {
    final me = member.uid == _uid;
    final joined = member.entrouEm;
    final String detail;
    if (house.isOwner(member.uid)) {
      detail = 'Dono da casa';
    } else if (joined == null) {
      detail = 'Aguardando internet';
    } else {
      detail = 'Entrou em ${_date(joined)}';
    }

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ExcludeSemantics(
        child: CircleAvatar(child: Text(member.inicial)),
      ),
      title: Text(me ? '${member.nome} (você)' : member.nome),
      subtitle: Text(detail),
      trailing: house.isOwner(_uid) && !me
          ? IconButton(
              icon: const Icon(Icons.person_remove_rounded),
              tooltip: 'Remover ${member.nome}',
              onPressed: _busy ? null : () => _remove(house, member),
            )
          : null,
    );
  }
}
