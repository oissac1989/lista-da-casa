import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/domain/app_info/app_version.dart';

import '../support/fakes.dart';

void main() {
  void bigText(WidgetTester tester) {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  testWidgets('login cabe com fonte do sistema a 200%', (tester) async {
    bigText(tester);
    await tester.pumpWidget(
      testApp(auth: FakeAuthRepository(supportsTestUsers: true)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // Com letra grande o botão fica abaixo da dobra: a tela rola até ele.
    await tester.scrollUntilVisible(
      find.text('Entrar com a conta Google'),
      200,
    );
    await tester.scrollUntilVisible(find.text('Pessoa de fora'), 200);
    expect(tester.takeException(), isNull);
  });

  testWidgets('início e Sobre cabem com fonte do sistema a 200%', (
    tester,
  ) async {
    bigText(tester);
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Sobre o app'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Versão 0.1.0 (1)'), findsOneWidget);
  });

  testWidgets('versão aparece como "Carregando" enquanto lê', (tester) async {
    await tester.pumpWidget(
      testApp(
        version: FakeVersionSource(
          () => Future<AppVersion>.delayed(
            const Duration(seconds: 1),
            () => const AppVersion(version: '0.1.0', buildNumber: '1'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sobre o app'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Carregando versão…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Versão 0.1.0 (1)'), findsOneWidget);
  });
}
