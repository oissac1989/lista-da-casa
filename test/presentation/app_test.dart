import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/domain/app_info/app_version.dart';

import '../support/fakes.dart';

Future<void> _openAbout(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Sobre o app'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('início abre com título, saudação e botões', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();

    expect(find.text('Lista da Casa'), findsOneWidget);
    expect(find.text('Listas'), findsOneWidget);
    expect(find.text('Olá, Maria'), findsOneWidget);
    expect(find.byTooltip('Sobre o app'), findsOneWidget);
    expect(find.byTooltip('Sair da conta'), findsOneWidget);
  });

  testWidgets('Sobre mostra a versão instalada', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await _openAbout(tester);

    expect(find.text('Sobre'), findsOneWidget);
    expect(find.text('Versão 0.1.0 (1)'), findsOneWidget);
  });

  testWidgets('Sobre avisa quando a versão não pode ser lida', (tester) async {
    await tester.pumpWidget(
      testApp(
        version: FakeVersionSource(
          () => Future<AppVersion>.error(StateError('falhou')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _openAbout(tester);

    expect(find.text('Versão indisponível'), findsOneWidget);
  });

  testWidgets('botão de voltar está em português', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await _openAbout(tester);

    expect(find.byTooltip('Voltar'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('acessibilidade no tema ${brightness.name}', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final handle = tester.ensureSemantics();

      // Login (com os botões do emulador, para testar todos).
      await tester.pumpWidget(
        testApp(auth: FakeAuthRepository(supportsTestUsers: true)),
      );
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      // Início e Sobre.
      await tester.pumpWidget(testApp());
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      await _openAbout(tester);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      handle.dispose();
    });
  }
}
