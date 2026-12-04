import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lista_da_casa/application/app_info/app_version_providers.dart';
import 'package:lista_da_casa/application/auth/auth_repository.dart';
import 'package:lista_da_casa/application/house/house_repository.dart';
import 'package:lista_da_casa/infrastructure/app_info/package_info_app_version_source.dart';
import 'package:lista_da_casa/infrastructure/firebase/firebase_setup.dart';
import 'package:lista_da_casa/infrastructure/house/share_plus_invite_sharer.dart';
import 'package:lista_da_casa/presentation/app.dart';

/// Ponto de composição: liga as implementações da `infrastructure` aos
/// providers da `application` (ADR 0006).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebase = await startFirebase();

  runApp(
    ProviderScope(
      overrides: [
        appVersionSourceProvider.overrideWithValue(
          const PackageInfoAppVersionSource(),
        ),
        authRepositoryProvider.overrideWithValue(firebase.auth),
        houseRepositoryProvider.overrideWithValue(firebase.houses),
        inviteSharerProvider.overrideWithValue(const SharePlusInviteSharer()),
      ],
      child: const ListaDaCasaApp(),
    ),
  );
}
