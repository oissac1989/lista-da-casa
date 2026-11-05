import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/presentation/theme/app_colors.dart';

import 'contrast_test.dart' show contrast;

/// Pares de cor do tema que o contrast_test.dart não cobre.
void main() {
  for (final (name, s) in [
    ('claro', AppColors.light),
    ('escuro', AppColors.dark),
  ]) {
    group('contraste extra do tema $name', () {
      final pairs = <(String, Color, Color, double)>[
        (
          'sobre o container de erro',
          s.onErrorContainer,
          s.errorContainer,
          4.5,
        ),
        ('sobre a secundária', s.onSecondary, s.secondary, 4.5),
        ('sobre a terciária', s.onTertiary, s.tertiary, 4.5),
        ('primária / painel', s.primary, s.surfaceContainerLowest, 4.5),
        ('erro / fundo', s.error, s.surface, 4.5),
        ('texto / trilho', s.onSurface, s.surfaceContainerHighest, 4.5),
      ];

      for (final (label, fg, bg, min) in pairs) {
        test('$label ≥ $min:1', () {
          final r = contrast(fg, bg);
          expect(r, greaterThanOrEqualTo(min), reason: '$label deu $r:1');
        });
      }
    });
  }
}
