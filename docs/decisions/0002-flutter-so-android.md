# 0002 — Flutter, só Android na v1, arquitetura em camadas

**Status:** aceita (2026-11-01)

## Contexto
O app é para os celulares Android da casa, com tempo real, uso offline e tela pensada para uma mão. No futuro pode virar iOS se o app for aberto a outras famílias (ver `docs/plano-v1.md`, seção 5.2). O Firebase tem SDKs oficiais para Flutter (FlutterFire), com o cache offline do Firestore pronto.

## Decisão
- **Flutter** (canal stable, Dart 3) com **Material 3**, seguindo `docs/design-system/MASTER.md`.
- Na v1, só o alvo **Android**. Web e Windows desktop ficam desativados no `flutter config`, para o `flutter doctor` não pedir Chrome nem Visual Studio.
- Projeto Flutter na raiz do repositório. Código em camadas dentro de `lib/`: `domain` (regras puras, sem Flutter nem Firebase) → `application` (casos de uso) → `infrastructure` (Firestore, Auth) → `presentation` (telas). Trabalhar de dentro para fora.
- Lints oficiais (`flutter_lints`) e `dart format` como padrão.

Alternativas descartadas:
- **Kotlin nativo (Jetpack Compose):** ótimo no Android, mas exigiria reescrever tudo para iOS.
- **React Native:** o ecossistema JavaScript é familiar, mas o Firestore offline e o desempenho de listas são mais simples no FlutterFire.
- **PWA (app web instalável):** notificação push e uso offline no Android são mais frágeis.

## Consequências
- Exige Android Studio (SDK e emulador) e JDK no Windows (ver `docs/ambiente-windows.md`).
- iOS fica possível depois sem reescrever o app, mas exige Mac ou serviço de build na nuvem.
- O gerenciamento de estado (Riverpod, Bloc ou outro) será escolhido na fase 1 e registrado em ADR próprio.
