import 'package:lista_da_casa/application/app_info/app_version_providers.dart';
import 'package:lista_da_casa/domain/app_info/app_version.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Lê a versão do APK instalado (vem do `pubspec.yaml` no build).
class PackageInfoAppVersionSource implements AppVersionSource {
  const PackageInfoAppVersionSource();

  @override
  Future<AppVersion> read() async {
    final info = await PackageInfo.fromPlatform();
    return AppVersion(version: info.version, buildNumber: info.buildNumber);
  }
}
