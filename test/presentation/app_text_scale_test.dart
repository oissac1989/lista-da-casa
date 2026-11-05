import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/application/app_info/app_version_providers.dart';
import 'package:lista_da_casa/domain/app_info/app_version.dart';
import 'package:lista_da_casa/presentation/app.dart';

class _Fake implements AppVersionSource {
  @override
  Future<AppVersion> read() async =>
      const AppVersion(version: '0.1.0', buildNumber: '1');
}

void main() {
  testWidgets('início e Sobre cabem com fonte do sistema a 200%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appVersionSourceProvider.overrideWithValue(_Fake())],
        child: const ListaDaCasaApp(),
      ),
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Sobre o app'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Versão 0.1.0 (1)'), findsOneWidget);
  });

  testWidgets('versão aparece como "Carregando" enquanto lê', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appVersionSourceProvider.overrideWithValue(_Slow())],
        child: const ListaDaCasaApp(),
      ),
    );
    await tester.tap(find.byTooltip('Sobre o app'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Carregando versão…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Versão 0.1.0 (1)'), findsOneWidget);
  });
}

class _Slow implements AppVersionSource {
  @override
  Future<AppVersion> read() => Future<AppVersion>.delayed(
    const Duration(seconds: 1),
    () => const AppVersion(version: '0.1.0', buildNumber: '1'),
  );
}
