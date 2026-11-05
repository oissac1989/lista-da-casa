import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lista_da_casa/domain/app_info/app_version.dart';

/// De onde vem a versão instalada. A implementação real fica na
/// `infrastructure`; os testes usam uma versão falsa (ADR 0006).
abstract interface class AppVersionSource {
  Future<AppVersion> read();
}

/// Precisa ser ligado em `main.dart` (ou no teste) com `overrideWithValue`.
final appVersionSourceProvider = Provider<AppVersionSource>(
  (ref) => throw UnimplementedError(
    'appVersionSourceProvider não foi ligado: faça o override em main.dart.',
  ),
);

/// Versão do app, lida uma vez e guardada enquanto o app estiver aberto.
final appVersionProvider = FutureProvider<AppVersion>(
  (ref) => ref.watch(appVersionSourceProvider).read(),
);
