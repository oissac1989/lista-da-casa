import 'dart:math';

/// Código de convite de uma casa (ADR 0008). Guardado sem hífen
/// (`KX7M42PQ`) e mostrado em dois blocos (`KX7M-42PQ`).
abstract final class InviteCode {
  static const length = 8;

  /// Sem 0/O, 1/I/L: o código é lido em voz alta e digitado à mão.
  /// A mesma lista está em `firestore.rules`.
  static const alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  static const validity = Duration(days: 7);

  static final _valid = RegExp('^[$alphabet]{$length}\$');

  /// Use `Random.secure()`: um código previsível abriria a casa.
  static String generate(Random random) => List.generate(
    length,
    (_) => alphabet[random.nextInt(alphabet.length)],
  ).join();

  /// Aceita o que a pessoa digitar (minúsculas, espaços, hífen) e devolve o
  /// código normalizado, ou `null` se não for um código.
  static String? tryParse(String input) {
    final code = input.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
    return _valid.hasMatch(code) ? code : null;
  }

  static String format(String code) => code.length == length
      ? '${code.substring(0, 4)}-${code.substring(4)}'
      : code;
}
