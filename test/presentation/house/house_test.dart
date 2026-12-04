import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/domain/house/house.dart';
import 'package:lista_da_casa/domain/house/house_failure.dart';

import '../../support/fakes.dart';

Future<FakeHouseRepository> _open(
  WidgetTester tester, {
  HouseState? state,
  FakeInviteSharer? sharer,
}) async {
  final houses = FakeHouseRepository(state);
  await tester.pumpWidget(testApp(houses: houses, sharer: sharer));
  await tester.pumpAndSettle();
  return houses;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openMembers(WidgetTester tester) =>
    _tap(tester, find.byTooltip('Casa e membros'));

House _withInvite({required Duration expiresIn}) => House(
  id: testHouse.id,
  nome: testHouse.nome,
  donoUid: testHouse.donoUid,
  membros: testHouse.membros,
  convite: Invite(codigo: 'KX7M42PQ', expiraEm: DateTime.now().add(expiresIn)),
);

House _asGuest() => House(
  id: testHouse.id,
  nome: testHouse.nome,
  donoUid: 'u2',
  membros: testHouse.membros,
);

void main() {
  group('sem casa', () {
    testWidgets('cria a casa com o nome sugerido, uma vez só', (tester) async {
      final houses = await _open(tester, state: const NoHouse());

      expect(find.text('Sua casa'), findsOneWidget);
      await _tap(tester, find.text('Criar casa'));
      await tester.tap(find.text('Criar casa'));

      expect(houses.calls, ['create Nossa casa u1']);
    });

    testWidgets('nome vazio mostra erro e não grava', (tester) async {
      final houses = await _open(tester, state: const NoHouse());

      await tester.enterText(find.byKey(const Key('house-name')), '   ');
      await _tap(tester, find.text('Criar casa'));

      expect(find.text('Dê um nome para a casa.'), findsOneWidget);
      expect(houses.calls, isEmpty);
    });

    testWidgets('entra com o código digitado de qualquer jeito', (
      tester,
    ) async {
      final houses = await _open(tester, state: const NoHouse());

      await tester.enterText(find.byKey(const Key('invite-code')), 'kx7m-42pq');
      await _tap(tester, find.text('Entrar'));
      houses.emit(InHouse(testHouse));
      await tester.pumpAndSettle();

      expect(houses.calls, ['join KX7M42PQ u1']);
      expect(find.text('Listas'), findsOneWidget);
    });

    testWidgets('código incompleto não chama o servidor', (tester) async {
      final houses = await _open(tester, state: const NoHouse());

      await tester.enterText(find.byKey(const Key('invite-code')), 'KX7');
      await _tap(tester, find.text('Entrar'));

      expect(find.textContaining('8 letras e números'), findsOneWidget);
      expect(houses.calls, isEmpty);
    });

    for (final (failure, message) in <(HouseFailure, String)>[
      (const HouseOffline(), 'Sem internet.'),
      (const InvalidInvite(), 'Esse convite não vale.'),
      (const HouseActionFailed('x'), 'Não deu certo agora.'),
    ]) {
      testWidgets('falha ao entrar: $message', (tester) async {
        final houses = await _open(tester, state: const NoHouse());
        houses.failNext = failure;

        await tester.enterText(
          find.byKey(const Key('invite-code')),
          'KX7M42PQ',
        );
        await _tap(tester, find.text('Entrar'));

        expect(find.textContaining(message), findsOneWidget);
      });
    }
  });

  testWidgets('cache vazio avisa que precisa de internet', (tester) async {
    final houses = FakeHouseRepository(const HouseUnknown());
    await tester.pumpWidget(testApp(houses: houses));
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('Procurando sua casa'), findsOneWidget);
    expect(find.text('Criar casa'), findsNothing);
    expect(find.byTooltip('Sair da conta'), findsOneWidget);
  });

  testWidgets('erro ao ler a casa oferece tentar de novo', (tester) async {
    final houses = FakeHouseRepository()..watchError = StateError('negado');
    await tester.pumpWidget(testApp(houses: houses));
    await tester.pumpAndSettle();

    expect(find.text('Não deu para abrir sua casa.'), findsOneWidget);
    houses.watchError = null;
    await _tap(tester, find.text('Tentar de novo'));
    expect(find.text('Listas'), findsOneWidget);
  });

  group('casa e membros', () {
    testWidgets('lista os membros e gera convite', (tester) async {
      final houses = await _open(tester);
      await _openMembers(tester);

      expect(find.text('Membros (2)'), findsOneWidget);
      expect(find.text('Maria Teste (você)'), findsOneWidget);
      expect(find.text('Dono da casa'), findsOneWidget);
      expect(find.textContaining('Entrou em'), findsOneWidget);

      await _tap(tester, find.text('Gerar convite'));
      expect(houses.calls, ['renew casa']);
    });

    testWidgets('com convite válido mostra código, envia e cancela', (
      tester,
    ) async {
      final sharer = FakeInviteSharer();
      final houses = await _open(
        tester,
        state: InHouse(_withInvite(expiresIn: const Duration(days: 3))),
        sharer: sharer,
      );
      await _openMembers(tester);

      expect(find.text('KX7M-42PQ'), findsOneWidget);
      await _tap(tester, find.text('Enviar convite'));
      expect(sharer.shared.single, contains('KX7M-42PQ'));
      await _tap(tester, find.text('Invalidar convite'));
      expect(houses.calls, isEmpty);
      await _tap(tester, find.text('Invalidar'));
      expect(houses.calls, ['revoke casa']);
    });

    testWidgets('convite vencido não mostra o código', (tester) async {
      await _open(
        tester,
        state: InHouse(_withInvite(expiresIn: const Duration(days: -1))),
      );
      await _openMembers(tester);

      expect(find.text('KX7M-42PQ'), findsNothing);
      expect(find.text('O último convite venceu.'), findsOneWidget);
    });

    testWidgets('dono remove só depois de confirmar', (tester) async {
      final houses = await _open(tester);
      await _openMembers(tester);

      await _tap(tester, find.byTooltip('Remover Beto'));
      await _tap(tester, find.text('Cancelar'));
      expect(houses.calls, isEmpty);

      await _tap(tester, find.byTooltip('Remover Beto'));
      await _tap(tester, find.text('Remover'));
      expect(houses.calls, ['remove u2']);
    });

    testWidgets('dono sai passando a posse', (tester) async {
      final houses = await _open(tester);
      await _openMembers(tester);

      await _tap(tester, find.text('Sair da casa'));
      await _tap(tester, find.text('Passar para Beto e sair'));

      expect(houses.calls, ['leave u1 u2']);
    });

    testWidgets('quem não é dono não remove e confirma a saída', (
      tester,
    ) async {
      final houses = await _open(tester, state: InHouse(_asGuest()));
      await _openMembers(tester);

      expect(find.byIcon(Icons.person_remove_rounded), findsNothing);
      await _tap(tester, find.text('Sair da casa'));
      await _tap(tester, find.text('Sair'));
      expect(houses.calls, ['leave u1 null']);
    });

    testWidgets('perdeu a casa com a tela aberta: volta para o começo', (
      tester,
    ) async {
      final houses = await _open(tester);
      await _openMembers(tester);

      houses.emit(const NoHouse());
      await tester.pumpAndSettle();

      expect(find.text('Sua casa'), findsOneWidget);
    });

    testWidgets('sem internet avisa', (tester) async {
      final houses = await _open(tester);
      houses.failNext = const HouseOffline();
      await _openMembers(tester);

      await _tap(tester, find.text('Gerar convite'));

      expect(find.textContaining('Sem internet.'), findsOneWidget);
    });
  });

  for (final brightness in Brightness.values) {
    testWidgets('acessibilidade das telas da casa, ${brightness.name}', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final handle = tester.ensureSemantics();

      Future<void> check() async {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      await _open(tester, state: const NoHouse());
      await check();

      await tester.pumpWidget(const SizedBox());
      await _open(
        tester,
        state: InHouse(_withInvite(expiresIn: const Duration(days: 3))),
      );
      await _openMembers(tester);
      await check();

      handle.dispose();
    });
  }

  testWidgets('telas da casa cabem com fonte a 200%', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _open(tester, state: const NoHouse());
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await _open(
      tester,
      state: InHouse(_withInvite(expiresIn: const Duration(days: 3))),
    );
    await _openMembers(tester);
    await _tap(tester, find.text('Sair da casa'));
    expect(tester.takeException(), isNull);
  });
}
