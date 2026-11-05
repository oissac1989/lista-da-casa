import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/domain/app_info/app_version.dart';

void main() {
  group('AppVersion.label', () {
    test('mostra versão e build', () {
      const v = AppVersion(version: '0.1.0', buildNumber: '1');
      expect(v.label, '0.1.0 (1)');
    });

    test('sem build mostra só a versão', () {
      const v = AppVersion(version: '0.1.0', buildNumber: '  ');
      expect(v.label, '0.1.0');
    });
  });

  test('igualdade por valor', () {
    expect(
      const AppVersion(version: '1.0.0', buildNumber: '2'),
      const AppVersion(version: '1.0.0', buildNumber: '2'),
    );
  });
}
