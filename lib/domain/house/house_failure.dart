/// Por que uma ação sobre a casa não aconteceu.
sealed class HouseFailure implements Exception {
  const HouseFailure();
}

final class HouseOffline extends HouseFailure {
  const HouseOffline();
}

/// Código que não existe, venceu, foi cancelado ou casa cheia.
final class InvalidInvite extends HouseFailure {
  const InvalidInvite();
}

/// A casa mudou entre o que a tela mostrava e a ação (alguém saiu ou entrou).
final class HouseChanged extends HouseFailure {
  const HouseChanged();
}

final class HouseActionFailed extends HouseFailure {
  const HouseActionFailed(this.detail);

  /// Só para o log; nunca vai para a tela.
  final String detail;

  @override
  String toString() => 'HouseActionFailed: $detail';
}
