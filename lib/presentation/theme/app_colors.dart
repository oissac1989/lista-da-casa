import 'package:flutter/material.dart';

/// Tokens de cor de `docs/design-system/MASTER.md`, um por papel.
/// Ao mudar um valor aqui, atualize o MASTER (e a tabela de contraste).
abstract final class AppColors {
  static const light = ColorScheme(
    brightness: Brightness.light,
    // Primária
    primary: Color(0xFF1F6B3A),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDCEFD9),
    onPrimaryContainer: Color(0xFF174F2B),
    // Secundária: usada pelo indicador da NavigationBar
    secondary: Color(0xFF1F6B3A),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFC4E5C3),
    onSecondaryContainer: Color(0xFF174F2B),
    // Terciária: aviso ("Aguardando internet", alerta de orçamento)
    tertiary: Color(0xFF8A4300),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFE9D6),
    onTertiaryContainer: Color(0xFF5C2D00),
    // Erro / subiu de preço
    error: Color(0xFF9B2C22),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFBE3E0),
    onErrorContainer: Color(0xFF9B2C22),
    // Superfícies
    surface: Color(0xFFF6F7F2), // fundo da página
    onSurface: Color(0xFF1A1C19), // texto
    onSurfaceVariant: Color(0xFF50584F), // texto secundário
    surfaceContainerLowest: Color(0xFFFFFFFF), // painel/campo
    surfaceContainerLow: Color(0xFFFFFFFF),
    surfaceContainer: Color(0xFFEDF0E8), // barra inferior
    surfaceContainerHigh: Color(0xFFEDF0E8),
    surfaceContainerHighest: Color(0xFFE3E8DE), // trilho de progresso
    outline: Color(0xFF838C7F), // borda de campo/controle (≥ 3:1 no fundo)
    outlineVariant: Color(0xFFDDE2D8), // borda de painel
  );

  static const dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF8ED6A0),
    onPrimary: Color(0xFF0B3A1C),
    primaryContainer: Color(0xFF1E3B27),
    onPrimaryContainer: Color(0xFFB5E8C1),
    secondary: Color(0xFF8ED6A0),
    onSecondary: Color(0xFF0B3A1C),
    secondaryContainer: Color(0xFF1E3B27),
    onSecondaryContainer: Color(0xFFB5E8C1),
    tertiary: Color(0xFFFFD8B5),
    onTertiary: Color(0xFF4A2A0F),
    tertiaryContainer: Color(0xFF4A2A0F),
    onTertiaryContainer: Color(0xFFFFD8B5),
    error: Color(0xFFF2A79E),
    onError: Color(0xFF4A120C),
    errorContainer: Color(0xFF4A120C),
    onErrorContainer: Color(0xFFF2A79E),
    surface: Color(0xFF121511),
    onSurface: Color(0xFFE3E5DE),
    onSurfaceVariant: Color(0xFFB4BAB0),
    surfaceContainerLowest: Color(0xFF262B25),
    surfaceContainerLow: Color(0xFF262B25),
    surfaceContainer: Color(0xFF1D211C),
    surfaceContainerHigh: Color(0xFF1D211C),
    surfaceContainerHighest: Color(0xFF343A32),
    outline: Color(0xFF8C9488),
    outlineVariant: Color(0xFF343A32),
  );
}

/// O QR code é sempre escuro sobre claro, nos dois temas: muitos leitores
/// não entendem o código invertido.
abstract final class QrColors {
  static const background = Color(0xFFFFFFFF);
  static const foreground = Color(0xFF1A1C19);
}
