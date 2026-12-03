import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/application/auth/auth_repository.dart';
import 'package:lista_da_casa/domain/auth/app_user.dart';
import 'package:lista_da_casa/domain/auth/auth_failure.dart';

import '../../support/fakes.dart';

/// Login cujo fluxo de sessão o teste controla (erro, atraso).
class _ControlledAuth extends FakeAuthRepository {
  _ControlledAuth(this.stream);

  final Stream<AppUser?> stream;

  @override
  Stream<AppUser?> authStateChanges() => stream;
}

void main() {
  testWidgets('enquanto lê a sessão mostra "Carregando…" e não o login', (
    tester,
  ) async {
    final controller = StreamController<AppUser?>();
    addTearDown(controller.close);
    await tester.pumpWidget(testApp(auth: _ControlledAuth(controller.stream)));
    await tester.pump();

    expect(find.bySemanticsLabel('Carregando…'), findsOneWidget);
    expect(find.text('Entrar com a conta Google'), findsNothing);

    controller.add(testUser);
    await tester.pumpAndSettle();
    expect(find.text('Listas'), findsOneWidget);
  });

  testWidgets('erro ao ler a sessão cai no login, sem travar', (tester) async {
    await tester.pumpWidget(
      testApp(
        auth: _ControlledAuth(Stream<AppUser?>.error(StateError('sessão'))),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Entrar com a conta Google'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('depois de uma falha dá para tentar de novo e entrar', (
    tester,
  ) async {
    final auth = FakeAuthRepository()..failNext = const SignInFailed('x');
    await tester.pumpWidget(testApp(auth: auth));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Entrar com a conta Google'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-error')), findsOneWidget);

    await tester.tap(find.text('Entrar com a conta Google'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-error')), findsNothing);
    expect(find.text('Listas'), findsOneWidget);
  });

  testWidgets('a mensagem de erro some ao tentar de novo', (tester) async {
    final auth = FakeAuthRepository()..failNext = const NoConnection();
    await tester.pumpWidget(testApp(auth: auth));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar com a conta Google'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sem internet.'), findsOneWidget);

    auth.holdSignIn = Completer<void>();
    await tester.tap(find.text('Entrar com a conta Google'));
    await tester.pump();
    expect(find.textContaining('Sem internet.'), findsNothing);
    auth.holdSignIn!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('no emulador, os botões de teste também travam enquanto entra', (
    tester,
  ) async {
    final auth = FakeAuthRepository(supportsTestUsers: true)
      ..holdSignIn = Completer<void>();
    await tester.pumpWidget(testApp(auth: auth));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Dono da casa'), 200);
    await tester.tap(find.text('Dono da casa'));
    await tester.pump();
    await tester.tap(find.text('Membro da casa'), warnIfMissed: false);
    await tester.tap(find.text('Entrando…'), warnIfMissed: false);

    expect(auth.lastTestUser, TestUser.dono);
    expect(auth.googleCalls, 0);
    auth.holdSignIn!.complete();
    await tester.pumpAndSettle();
  });
}
