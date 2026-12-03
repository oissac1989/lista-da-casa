# 0007 — Configuração do Firebase por flavor com google-services.json

**Status:** aceita (2026-11-30)

## Contexto
O plano (seção 4.2) e o ROADMAP previam `flutterfire configure`, que gera um `firebase_options.dart` por projeto. O app é só Android (ADR 0002) e já tem os flavors `dev` e `prod` (ADR 0003). O FlutterFire CLI não estava instalado; o Firebase CLI já estava logado e faz o mesmo registro (`apps:create`, `apps:android:sha:create`, `apps:sdkconfig`).

## Decisão
- A configuração de cada projeto fica em `android/app/src/<flavor>/google-services.json`, lida pelo plugin Gradle `com.google.gms.google-services` (versão fixada em `android/settings.gradle.kts`): o Gradle escolhe o arquivo do flavor, sem código Dart de seleção.
- Sem `firebase_options.dart`: `Firebase.initializeApp()` sem parâmetros lê a configuração nativa; um arquivo e uma ferramenta a menos para manter.
- O `GoogleSignIn` lê o `default_web_client_id` gerado pelo plugin: o ID do cliente OAuth não aparece no código Dart.
- Registro dos apps e das SHA pelo Firebase CLI; os comandos ficam em `docs/ambiente-windows.md`.
- Modo emulador só com `--dart-define=USE_EMULATOR=true`, no flavor `dev` e em debug (HTTP local liberado só em `src/devDebug`); fora disso o app recusa iniciar: um build de prod ou release nunca mostra usuários de teste.
- Emulador do Firestore na porta 8085: a 8080 costuma estar ocupada por outros servidores locais neste PC.

## Consequências
- Vale o mesmo do ADR 0003 para as chaves: a chave de API do `google-services.json` vai dentro do app e não é segredo; o repositório é público, então ela fica restrita no Google Cloud. A restrição que conta é a lista de APIs (Identity Toolkit, Token Service, Firebase Installations, Cloud Firestore): pacote + SHA-1 são cabeçalhos que qualquer cliente forja, então só reduzem o uso casual.
- Estar logado não é ser da casa: qualquer conta Google consegue sessão no projeto, então toda Security Rule a partir da fase 3 confere se a pessoa é membro.
- Se o app virar iOS ou web, volta a precisar de `firebase_options.dart` (FlutterFire CLI); reavaliar nesse momento.
- O login Google do flavor `prod` depende da SHA-1 da keystore de release, ainda a criar.
