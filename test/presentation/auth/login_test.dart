import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/application/auth/auth_repository.dart';
import 'package:lista_da_casa/domain/auth/auth_failure.dart';

import '../../support/fakes.dart';

const _googleButton = 'Entrar com a conta Google';

void main() {
  testWidgets('sem sessão abre a tela de boas-vindas', (tester) async {
    await tester.pumpWidget(testApp(auth: FakeAuthRepository()));
    await tester.pumpAndSettle();

    expect(find.text(_googleButton), findsOneWidget);
    expect(find.text('Abre sem internet e sincroniza depois'), findsOneWidget);
    // Fora do emulador, nada de usuário de teste.
    expect(find.text('Dono da casa'), findsNothing);
  });

  testWidgets('com sessão guardada abre direto no início', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();

    expect(find.text(_googleButton), findsNothing);
    expect(find.text('Listas'), findsOneWidget);
  });

  testWidgets('entrar com Google leva ao início', (tester) async {
    final auth = FakeAuthRepository();
    await tester.pumpWidget(testApp(auth: auth));
    await tester.pumpAndSettle();

    await tester.tap(find.text(_googleButton));
    await tester.pumpAndSettle();

    expect(auth.googleCalls, 1);
    expect(find.text('Olá, Maria'), findsOneWidget);
  });

  testWidgets('enquanto entra, o botão mostra "Entrando…" e trava', (
    tester,
  ) async {
    final auth = FakeAuthRepository()..holdSignIn = Completer<void>();
    await tester.pumpWidget(testApp(auth: auth));
    await tester.pumpAndSettle();

    await tester.tap(find.text(_googleButton));
    await tester.pump();

    expect(find.text('Entrando…'), findsOneWidget);
    await tester.tap(find.text('Entrando…'));
    expect(auth.googleCalls, 1, reason: 'toque repetido não dispara de novo');

    auth.holdSignIn!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Listas'), findsOneWidget);
  });

  final cases = <(String, AuthFailure, String?)>[
    ('sem internet', const NoConnection(), 'Sem internet.'),
    (
      'configuração errada',
      const SignInMisconfigured('sha1'),
      'não está configurado',
    ),
    ('erro qualquer', const SignInFailed('x'), 'Não deu para entrar agora.'),
    ('cancelado', const SignInCancelled(), null),
  ];
  for (final (name, failure, message) in cases) {
    testWidgets('falha "$name" fica no login com a mensagem certa', (
      tester,
    ) async {
      final auth = FakeAuthRepository()..failNext = failure;
      await tester.pumpWidget(testApp(auth: auth));
      await tester.pumpAndSettle();

      await tester.tap(find.text(_googleButton));
      await tester.pumpAndSettle();

      expect(find.text(_googleButton), findsOneWidget);
      if (message == null) {
        expect(find.byKey(const Key('login-error')), findsNothing);
      } else {
        expect(find.textContaining(message), findsOneWidget);
      }
    });
  }

  testWidgets('erro inesperado mostra a mensagem genérica', (tester) async {
    final auth = FakeAuthRepository()..crashNext = StateError('boom');
    await tester.pumpWidget(testApp(auth: auth));
    await tester.pumpAndSettle();

    await tester.tap(find.text(_googleButton));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Não deu para entrar agora.'), findsOneWidget);
    expect(find.text(_googleButton), findsOneWidget);
  });

  testWidgets('falha ao sair avisa e continua no início', (tester) async {
    final auth = FakeAuthRepository(signedIn: testUser)
      ..signOutError = StateError('sem sessão');
    await tester.pumpWidget(testApp(auth: auth));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Sair da conta'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      find.text('Não deu para sair agora. Tente de novo.'),
      findsOneWidget,
    );
    expect(find.text('Olá, Maria'), findsOneWidget);
  });

  testWidgets('no emulador, entra como usuário de teste', (tester) async {
    final auth = FakeAuthRepository(supportsTestUsers: true);
    await tester.pumpWidget(testApp(auth: auth));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Pessoa de fora'), 200);
    await tester.tap(find.text('Pessoa de fora'));
    await tester.pumpAndSettle();

    expect(auth.lastTestUser, TestUser.deFora);
    expect(find.text('Olá, Pessoa'), findsOneWidget);
  });

  testWidgets('sair volta para a tela de boas-vindas', (tester) async {
    final auth = FakeAuthRepository(signedIn: testUser);
    await tester.pumpWidget(testApp(auth: auth));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Sair da conta'));
    await tester.pumpAndSettle();

    expect(auth.signOutCalls, 1);
    expect(find.text(_googleButton), findsOneWidget);
  });
}
