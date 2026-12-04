import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:lista_da_casa/infrastructure/auth/firebase_auth_repository.dart';
import 'package:lista_da_casa/infrastructure/house/firestore_house_repository.dart';

/// `--dart-define=USE_EMULATOR=true` liga o app ao Emulator Suite do PC.
const _useEmulator = bool.fromEnvironment('USE_EMULATOR');

/// Endereço do PC visto pelo aparelho: 10.0.2.2 no emulador do Android;
/// 127.0.0.1 num celular por USB com `adb reverse tcp:9099 tcp:9099`.
const _emulatorHost = String.fromEnvironment(
  'EMULATOR_HOST',
  defaultValue: '10.0.2.2',
);

/// Inicia o Firebase e devolve o login e a casa prontos para uso.
///
/// A configuração do projeto vem do `google-services.json` do flavor
/// (dev → lista-da-casa-dev, prod → lista-da-casa-prod), lido pelo Gradle.
Future<({FirebaseAuthRepository auth, FirestoreHouseRepository houses})>
startFirebase() async {
  await Firebase.initializeApp();

  if (_useEmulator) {
    // Emulador só no dev em debug: um build de prod, profile ou release nunca
    // pode mostrar os usuários de teste nem falar com o PC.
    if (appFlavor != 'dev' || !kDebugMode) {
      throw StateError('USE_EMULATOR só vale no flavor dev em modo debug.');
    }
    await FirebaseAuth.instance.useAuthEmulator(_emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(_emulatorHost, 8085);
  }

  // Sem serverClientId: o plugin lê o `default_web_client_id` gerado a
  // partir do google-services.json.
  await GoogleSignIn.instance.initialize();

  return (
    auth: FirebaseAuthRepository(
      auth: FirebaseAuth.instance,
      google: GoogleSignIn.instance,
      usingEmulator: _useEmulator,
    ),
    houses: FirestoreHouseRepository(FirebaseFirestore.instance),
  );
}
