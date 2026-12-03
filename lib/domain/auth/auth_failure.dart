/// Por que o login não aconteceu. A tela decide o texto; a infraestrutura
/// traduz os erros do Firebase e do Google para um destes casos.
sealed class AuthFailure implements Exception {
  const AuthFailure();
}

/// A pessoa fechou a janela do Google ou voltou sem escolher conta.
final class SignInCancelled extends AuthFailure {
  const SignInCancelled();
}

/// Sem internet: o primeiro login precisa de rede.
final class NoConnection extends AuthFailure {
  const NoConnection();
}

/// Configuração errada do app ou do projeto (SHA-1, provedor desligado).
final class SignInMisconfigured extends AuthFailure {
  const SignInMisconfigured(this.detail);
  final String detail;

  @override
  String toString() => 'SignInMisconfigured: $detail';
}

/// Qualquer outro erro, com o detalhe para o log.
final class SignInFailed extends AuthFailure {
  const SignInFailed(this.detail);
  final String detail;

  @override
  String toString() => 'SignInFailed: $detail';
}
