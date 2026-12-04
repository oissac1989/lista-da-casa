import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Garante a regra de camadas do CLAUDE.md:
/// domain -> application -> infrastructure -> presentation.
List<String> _imports(String folder) {
  final result = <String>[];
  for (final entity in Directory(folder).listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    for (final line in entity.readAsLinesSync()) {
      final t = line.trim();
      if (t.startsWith('import ') || t.startsWith('export ')) {
        result.add('${entity.path}: $t');
      }
    }
  }
  return result;
}

void main() {
  test('domain não importa Flutter, Firebase, Riverpod nem outras camadas', () {
    final proibidos = RegExp(
      r'package:(flutter|firebase|cloud_firestore|flutter_riverpod|package_info_plus|google_sign_in|mobile_scanner|qr_flutter|share_plus)'
      r'|lista_da_casa/(application|infrastructure|presentation)',
    );
    final ruins = _imports('lib/domain').where(proibidos.hasMatch).toList();
    expect(ruins, isEmpty, reason: ruins.join('\n'));
  });

  test('application não importa infrastructure, presentation nem plugins', () {
    final proibidos = RegExp(
      r'lista_da_casa/(infrastructure|presentation)'
      r'|package:(firebase|cloud_firestore|google_sign_in|package_info_plus|mobile_scanner|qr_flutter|share_plus)',
    );
    final ruins = _imports('lib/application').where(proibidos.hasMatch);
    expect(ruins, isEmpty, reason: ruins.join('\n'));
  });

  test('infrastructure não importa presentation', () {
    final ruins = _imports('lib/infrastructure')
        .where((l) => l.contains('lista_da_casa/presentation'));
    expect(ruins, isEmpty, reason: ruins.join('\n'));
  });

  test('presentation não importa infrastructure (só main.dart liga)', () {
    final ruins = _imports('lib/presentation')
        .where((l) => l.contains('lista_da_casa/infrastructure'));
    expect(ruins, isEmpty, reason: ruins.join('\n'));
  });
}
