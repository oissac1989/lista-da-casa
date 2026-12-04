import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/domain/house/house.dart';
import 'package:lista_da_casa/domain/house/house_failure.dart';
import 'package:lista_da_casa/presentation/house/qr_scan_screen.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../support/fakes.dart';

Future<FakeHouseRepository> _open(
  WidgetTester tester, {
  HouseState? state,
}) async {
  final houses = FakeHouseRepository(state);
  await tester.pumpWidget(testApp(houses: houses));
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

/// Abre a tela da câmera. Sem `pumpAndSettle`: no teste a câmera não existe.
Future<MobileScanner> _openScanner(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Ler QR code'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Ler QR code'));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  return tester.widget<MobileScanner>(find.byType(MobileScanner));
}

House _alone({Invite? convite}) => House(
  id: testHouse.id,
  nome: testHouse.nome,
  donoUid: testUser.uid,
  membros: [testHouse.membros.first],
  convite: convite,
);

void main() {
  testWidgets('criar casa recusado avisa e libera o botão', (tester) async {
    final houses = await _open(tester, state: const NoHouse());
    houses.failNext = const HouseActionFailed('negado');

    await _tap(tester, find.text('Criar casa'));

    expect(find.textContaining('Não deu para criar a casa'), findsOneWidget);
    await _tap(tester, find.text('Criar casa'));
    expect(houses.calls, hasLength(2));
  });

  testWidgets('enquanto entra mostra andamento e não repete', (tester) async {
    final houses = await _open(tester, state: const NoHouse());
    houses.hold = Completer<void>();

    await tester.enterText(find.byKey(const Key('invite-code')), 'KX7M42PQ');
    await tester.ensureVisible(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(CircularProgressIndicator));
    await tester.tap(find.text('Criar casa'), warnIfMissed: false);
    await tester.pump();
    expect(houses.calls, ['join KX7M42PQ u1']);

    houses.hold!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Entrar'), findsOneWidget);
  });

  testWidgets('QR code lido entra na casa; outro conteúdo é ignorado', (
    tester,
  ) async {
    final houses = await _open(tester, state: const NoHouse());
    final scanner = await _openScanner(tester);

    scanner.onDetect!(
      const BarcodeCapture(barcodes: [Barcode(rawValue: 'https://x.test')]),
    );
    await tester.pump();
    expect(find.byType(QrScanScreen), findsOneWidget);

    const valid = BarcodeCapture(barcodes: [Barcode(rawValue: 'KX7M42PQ')]);
    scanner.onDetect!(valid);
    // A câmera entrega o mesmo código várias vezes seguidas.
    scanner.onDetect!(valid);
    await tester.pumpAndSettle();

    expect(find.byType(QrScanScreen), findsNothing);
    expect(houses.calls, ['join KX7M42PQ u1']);
    expect(find.text('KX7M-42PQ'), findsOneWidget);
  });

  for (final (code, message) in <(MobileScannerErrorCode, String)>[
    (MobileScannerErrorCode.permissionDenied, 'não pode usar a câmera'),
    (MobileScannerErrorCode.genericError, 'A câmera não abriu'),
  ]) {
    testWidgets('câmera com erro ${code.name} diz o que fazer', (tester) async {
      await _open(tester, state: const NoHouse());
      final scanner = await _openScanner(tester);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => scanner.errorBuilder!(
              context,
              MobileScannerException(errorCode: code),
            ),
          ),
        ),
      );

      expect(find.textContaining(message), findsOneWidget);
    });
  }

  testWidgets('copiar código leva o código formatado e avisa', (tester) async {
    final copied = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text']);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _open(
      tester,
      state: InHouse(
        _alone(
          convite: Invite(
            codigo: 'KX7M42PQ',
            expiraEm: DateTime.now().add(const Duration(days: 3)),
          ),
        ),
      ),
    );
    await _openMembers(tester);

    await _tap(tester, find.text('Copiar código'));

    expect(copied, ['KX7M-42PQ']);
    expect(find.text('Código copiado.'), findsOneWidget);
  });

  testWidgets('dono sozinho é avisado de que a casa será apagada', (
    tester,
  ) async {
    final houses = await _open(tester, state: InHouse(_alone()));
    await _openMembers(tester);

    await _tap(tester, find.text('Sair da casa'));
    expect(find.textContaining('a casa é apagada'), findsOneWidget);
    await _tap(tester, find.text('Cancelar'));
    expect(houses.calls, isEmpty);

    await _tap(tester, find.text('Sair da casa'));
    await _tap(tester, find.text('Sair'));
    expect(houses.calls, ['leave u1 null']);
  });

  testWidgets('dono desiste de passar a posse e continua na casa', (
    tester,
  ) async {
    final houses = await _open(tester);
    await _openMembers(tester);

    await _tap(tester, find.text('Sair da casa'));
    await _tap(tester, find.text('Cancelar'));

    expect(houses.calls, isEmpty);
  });

  testWidgets('entrada ainda não confirmada aparece sem data', (tester) async {
    await _open(
      tester,
      state: InHouse(
        House(
          id: testHouse.id,
          nome: testHouse.nome,
          donoUid: testHouse.donoUid,
          membros: [
            testHouse.membros.first,
            const Member(uid: 'u3', nome: 'Caio'),
          ],
        ),
      ),
    );
    await _openMembers(tester);

    expect(find.text('Aguardando internet'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('acessibilidade de diálogos, espera, erro e câmera, '
        '${brightness.name}', (tester) async {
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

      // Escolha do novo dono e confirmação de remover.
      await _open(tester);
      await check();
      await _openMembers(tester);
      await _tap(tester, find.text('Sair da casa'));
      await check();
      await _tap(tester, find.text('Cancelar'));
      await _tap(tester, find.byTooltip('Remover Beto'));
      await check();

      // Erro ao ler a casa.
      await tester.pumpWidget(const SizedBox());
      final failing = FakeHouseRepository()..watchError = StateError('negado');
      await tester.pumpWidget(testApp(houses: failing));
      await tester.pumpAndSettle();
      await check();

      // Procurando a casa.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        testApp(houses: FakeHouseRepository(const HouseUnknown())),
      );
      await tester.pump();
      await tester.pump();
      await check();

      // Tela da câmera.
      await tester.pumpWidget(const SizedBox());
      await _open(tester, state: const NoHouse());
      await _openScanner(tester);
      await check();

      handle.dispose();
    });
  }
}
