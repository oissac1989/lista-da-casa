import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/application/app_info/app_version_providers.dart';
import 'package:lista_da_casa/domain/app_info/app_version.dart';
import 'package:lista_da_casa/presentation/app.dart';

class _FakeVersionSource implements AppVersionSource {
  _FakeVersionSource(this._result);

  final Future<AppVersion> Function() _result;

  @override
  Future<AppVersion> read() => _result();
}

Widget _app(AppVersionSource source) => ProviderScope(
  overrides: [appVersionSourceProvider.overrideWithValue(source)],
  child: const ListaDaCasaApp(),
);

Future<void> _openAbout(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Sobre o app'));
  await tester.pumpAndSettle();
}

void main() {
  final ok = _FakeVersionSource(
    () async => const AppVersion(version: '0.1.0', buildNumber: '1'),
  );

  testWidgets('início abre com título e botão Sobre', (tester) async {
    await tester.pumpWidget(_app(ok));

    expect(find.text('Lista da Casa'), findsOneWidget);
    expect(find.text('Listas'), findsOneWidget);
    expect(find.byTooltip('Sobre o app'), findsOneWidget);
  });

  testWidgets('Sobre mostra a versão instalada', (tester) async {
    await tester.pumpWidget(_app(ok));
    await _openAbout(tester);

    expect(find.text('Sobre'), findsOneWidget);
    expect(find.text('Versão 0.1.0 (1)'), findsOneWidget);
  });

  testWidgets('Sobre avisa quando a versão não pode ser lida', (tester) async {
    await tester.pumpWidget(
      _app(_FakeVersionSource(() async => throw StateError('falhou'))),
    );
    await _openAbout(tester);

    expect(find.text('Versão indisponível'), findsOneWidget);
  });

  testWidgets('botão de voltar está em português', (tester) async {
    await tester.pumpWidget(_app(ok));
    await _openAbout(tester);

    expect(find.byTooltip('Voltar'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('acessibilidade no tema ${brightness.name}', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(_app(ok));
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
