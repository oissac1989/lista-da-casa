import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/domain/auth/app_user.dart';
import 'package:lista_da_casa/domain/house/house.dart';
import 'package:lista_da_casa/domain/house/house_failure.dart';
import 'package:lista_da_casa/infrastructure/house/house_mapper.dart';
import 'package:lista_da_casa/presentation/house/qr_scan_screen.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../support/fakes.dart';

/// Depois do erro, a nova tentativa fica sem resposta.
class _SilentRetry extends FakeHouseRepository {
  int attempts = 0;

  @override
  Stream<HouseState> watchMyHouse(String uid) {
    attempts++;
    return attempts == 1
        ? Stream.error(StateError('negado'))
        : StreamController<HouseState>().stream;
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tentar de novo mostra que está carregando', (tester) async {
    final houses = _SilentRetry();
    await tester.pumpWidget(testApp(houses: houses));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tentar de novo'));
    await tester.pump();
    await tester.pump();

    expect(houses.attempts, 2);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
  });

  testWidgets('só a confirmação de dono sozinho autoriza apagar a casa', (
    tester,
  ) async {
    final houses = FakeHouseRepository(
      InHouse(
        House(
          id: testHouse.id,
          nome: testHouse.nome,
          donoUid: testUser.uid,
          membros: [testHouse.membros.first],
        ),
      ),
    );
    await tester.pumpWidget(testApp(houses: houses));
    await tester.pumpAndSettle();
    await _tap(tester, find.byTooltip('Casa e membros'));
    await _tap(tester, find.text('Sair da casa'));
    await _tap(tester, find.text('Sair'));

    expect(houses.lastDeleteIfAlone, isTrue);
  });

  testWidgets('passar a posse não autoriza apagar; casa mudada avisa', (
    tester,
  ) async {
    final houses = FakeHouseRepository();
    await tester.pumpWidget(testApp(houses: houses));
    await tester.pumpAndSettle();
    houses.failNext = const HouseChanged();
    await _tap(tester, find.byTooltip('Casa e membros'));
    await _tap(tester, find.text('Sair da casa'));
    await _tap(tester, find.text('Passar para Beto e sair'));

    expect(houses.lastDeleteIfAlone, isFalse);
    expect(find.textContaining('A casa mudou agora há pouco'), findsOneWidget);
  });

  testWidgets('leitura que chega com a câmera já fechando é ignorada', (
    tester,
  ) async {
    final houses = FakeHouseRepository(const NoHouse());
    await tester.pumpWidget(testApp(houses: houses));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ler QR code'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ler QR code'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final scanner = tester.widget<MobileScanner>(find.byType(MobileScanner));

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pump();
    scanner.onDetect!(
      const BarcodeCapture(barcodes: [Barcode(rawValue: 'KX7M42PQ')]),
    );
    await tester.pumpAndSettle();

    expect(find.byType(QrScanScreen), findsNothing);
    expect(find.text('Sua casa'), findsOneWidget);
    expect(houses.calls, isEmpty);
  });

  test('inicial e corte do nome não partem um emoji', () {
    const emoji = '\u{1F600}';

    expect(const Member(uid: 'a', nome: '$emoji Ana').inicial, emoji);
    expect(
      profileName(AppUser(uid: 'a', nome: '${'x' * 59}$emoji$emoji')),
      '${'x' * 59}$emoji',
    );
  });
}
