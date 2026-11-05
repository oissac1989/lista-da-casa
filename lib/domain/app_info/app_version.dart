/// Versão instalada do app, como vem do `pubspec.yaml` (`0.1.0+1`).
///
/// Domínio puro: não importa Flutter nem plugins.
class AppVersion {
  const AppVersion({required this.version, required this.buildNumber});

  /// Versão semântica, por exemplo `0.1.0`.
  final String version;

  /// Número do build (versionCode do Android), por exemplo `1`.
  final String buildNumber;

  /// Texto para mostrar na tela: `0.1.0 (1)`, ou só `0.1.0` sem build.
  String get label =>
      buildNumber.trim().isEmpty ? version : '$version ($buildNumber)';

  @override
  bool operator ==(Object other) =>
      other is AppVersion &&
      other.version == version &&
      other.buildNumber == buildNumber;

  @override
  int get hashCode => Object.hash(version, buildNumber);

  @override
  String toString() => 'AppVersion($label)';
}
