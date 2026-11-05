import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/presentation/theme/app_colors.dart';

/// Razão de contraste WCAG 2.2 entre duas cores opacas.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  const text = 4.5; // texto normal
  const ui = 3.0; // ícone, borda de campo, texto grande

  for (final (name, s) in [
    ('claro', AppColors.light),
    ('escuro', AppColors.dark),
  ]) {
    group('contraste do tema $name', () {
      final pairs = <(String, Color, Color, double)>[
        ('texto / fundo', s.onSurface, s.surface, text),
        ('texto / painel', s.onSurface, s.surfaceContainerLowest, text),
        ('secundário / fundo', s.onSurfaceVariant, s.surface, text),
        (
          'secundário / painel',
          s.onSurfaceVariant,
          s.surfaceContainerLowest,
          text,
        ),
        ('primária / fundo', s.primary, s.surface, text),
        ('sobre a primária', s.onPrimary, s.primary, text),
        ('container primário', s.onPrimaryContainer, s.primaryContainer, text),
        (
          'indicador da navegação',
          s.onSecondaryContainer,
          s.secondaryContainer,
          text,
        ),
        ('aviso', s.onTertiaryContainer, s.tertiaryContainer, text),
        ('erro / painel', s.error, s.surfaceContainerLowest, text),
        ('sobre o erro', s.onError, s.error, text),
        ('texto / barra inferior', s.onSurface, s.surfaceContainer, text),
        ('borda de campo / painel', s.outline, s.surfaceContainerLowest, ui),
        ('borda de campo / fundo', s.outline, s.surface, ui),
        ('borda de campo / barra inferior', s.outline, s.surfaceContainer, ui),
        ('alerta 80% / trilho', s.tertiary, s.surfaceContainerHighest, ui),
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
