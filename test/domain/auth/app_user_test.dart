import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/domain/auth/app_user.dart';

void main() {
  group('AppUser.primeiroNome', () {
    test('usa o primeiro nome', () {
      expect(
        const AppUser(uid: 'a', nome: '  Ana  Maria ').primeiroNome,
        'Ana',
      );
    });

    test('sem nome, usa o começo do e-mail', () {
      expect(
        const AppUser(uid: 'a', nome: ' ', email: 'beto@x.test').primeiroNome,
        'beto',
      );
    });

    test('sem nome nem e-mail, "você"', () {
      expect(const AppUser(uid: 'a').primeiroNome, 'você');
    });
  });

  test('igualdade por valor', () {
    expect(
      const AppUser(uid: 'a', nome: 'Ana'),
      const AppUser(uid: 'a', nome: 'Ana'),
    );
    expect(
      const AppUser(uid: 'a', nome: 'Ana') == const AppUser(uid: 'b'),
      isFalse,
    );
  });
}
