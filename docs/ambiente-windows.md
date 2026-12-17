# Ambiente de desenvolvimento no Windows

Passo a passo para preparar um PC com Windows 10/11 para a Lista da Casa (ver ADR 0001). Rode os comandos no **PowerShell** (menu Iniciar → "PowerShell"). Quando o passo disser **(admin)**, abra com botão direito → "Executar como administrador".

Já presentes na máquina em 2026-11-01: Git, Node 24, Python 3.10 e winget.

**Meta (fim da fase 0):** `flutter doctor` sem erros, um emulador abrindo e aparecendo no `flutter devices`. O celular por USB (passo 7) é opcional.

---

## 1. Virtualização (para o emulador Android)

```powershell
(Get-CimInstance Win32_Processor).VirtualizationFirmwareEnabled
```

- `True`: siga em frente.
- `False`: reinicie o PC, entre na BIOS (geralmente tecla Del ou F2 ao ligar) e ative **SVM Mode** (em placas AMD costuma ficar em "Advanced → CPU Configuration"). Salve e reinicie.

Depois, ative a Plataforma do Hipervisor do Windows (WHPX), que o emulador usa em processadores AMD **(admin)**:

```powershell
Enable-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform -All
```

Se ele pedir para reiniciar, reinicie.

## 2. JDK 21 (Java, para o emulador do Firebase)

```powershell
winget install --id EclipseAdoptium.Temurin.21.JDK -e
```

Feche e abra o PowerShell e confira: `java -version` deve mostrar `21`.

## 3. Android Studio (SDK do Android e emulador)

```powershell
winget install --id Google.AndroidStudio -e
```

1. Abra o Android Studio e siga o assistente com a opção **Standard**. Aceite as licenças e espere os downloads (alguns GB).
2. Na tela inicial: **More Actions → SDK Manager → aba SDK Tools**. Marque **Android SDK Command-line Tools (latest)** e confira se **Android SDK Platform-Tools** e **Android Emulator** estão marcados. Clique em **Apply**.
3. **More Actions → Virtual Device Manager**: o assistente Standard já cria um emulador ("Medium Phone", imagem **x86_64** com Google Play). Clique em ▶ e confira se ele liga. Se a lista estiver vazia, crie um com **+**: um Pixel com imagem x86_64 recente "with Google Play" (necessária para login Google e notificações).

## 4. Flutter SDK

Baixe o Flutter (canal stable) numa pasta sem espaços:

```powershell
New-Item -ItemType Directory -Force C:\dev | Out-Null
git clone https://github.com/flutter/flutter.git -b stable C:\dev\flutter
```

Coloque no PATH do usuário o Flutter, o `adb` e as ferramentas instaladas pelo Dart (onde fica o FlutterFire CLI):

```powershell
$novos = @("C:\dev\flutter\bin", "$env:LOCALAPPDATA\Android\Sdk\platform-tools", "$env:LOCALAPPDATA\Pub\Cache\bin")
$atual = [Environment]::GetEnvironmentVariable("Path", "User")
foreach ($p in $novos) { if ($atual -notlike "*$p*") { $atual = "$atual;$p" } }
[Environment]::SetEnvironmentVariable("Path", $atual, "User")
```

**Feche e abra o PowerShell** e rode:

```powershell
flutter --version
flutter config --no-enable-web --no-enable-windows-desktop
flutter doctor --android-licenses
flutter doctor -v
```

- O primeiro `flutter --version` baixa o Dart e demora alguns minutos.
- Em `--android-licenses`, responda `y` a todas.
- O `config` desliga web e Windows desktop (ADR 0002), para o doctor não pedir Chrome nem Visual Studio.

## 5. Firebase CLI

```powershell
npm install -g firebase-tools
firebase --version
```

Login (uma vez por PC, no PowerShell, abre o navegador): `firebase login`. A conta logada é a dona dos projetos `lista-da-casa-dev` e `lista-da-casa-prod`.

## 6. FlutterFire CLI (opcional)

Não é usado: a configuração do Firebase vem do `google-services.json` de cada flavor (ADR 0007). Só volta a ser preciso se o app ganhar iOS ou web.

## 6.1 Firebase no dia a dia (a partir da fase 2)

O app tem dois flavors: `dev` (padrão, instala como "Lista da Casa DEV", projeto `lista-da-casa-dev`) e `prod` ("Lista da Casa", projeto `lista-da-casa-prod`).

```powershell
flutter run                                   # dev, falando com o projeto dev na nuvem
flutter run --flavor prod                     # prod (o login Google só funciona com a SHA-1 da keystore de release)
```

Com o Emulator Suite (Firebase no PC, sem tocar na nuvem):

```powershell
firebase emulators:start --only auth,firestore   # terminal 1; painel em http://127.0.0.1:4000
python tool/seed_emulador.py                     # terminal 2: cria dono, membro, de fora e a casa de teste
flutter run --dart-define=USE_EMULATOR=true      # aparecem os botões dos usuários de teste
```

- No emulador do Android o app chega ao PC por `10.0.2.2` (padrão). Num celular por USB: `adb reverse tcp:9099 tcp:9099` e acrescente `--dart-define=EMULATOR_HOST=127.0.0.1`.
- Portas: Auth 9099, Firestore 8085, painel 4000, todas só em `127.0.0.1`.
- Ao alternar o mesmo app entre emulador e nuvem, toque em "Sair da conta" antes: a sessão guardada de um não vale no outro.

Testes das Security Rules (precisam de Node e JDK 21; usam a porta 8095, então rodam mesmo com o emulador do dia a dia ligado):

```powershell
cd firestore-tests
npm ci --ignore-scripts  # só na primeira vez ou quando o package-lock.json mudar
npm run emulator
```

O bloco `overrides` de `firestore-tests/package.json` força versões corrigidas de dependências indiretas do `firebase-tools` e do `firebase` (alertas de 2026-12-04). Ao atualizar um dos dois, tente remover o bloco; `npm audit` e `npm run emulator` mostram se ainda é preciso. Com essas versões forçadas, só o emulador do Firestore foi testado nesta cópia: faça deploy com o `firebase` global, nunca a partir de `firestore-tests/`.

Versão fixada em `overrides` não recebe correção sozinha: a cada alerta novo, troque o número ali. Em 2026-12-16 o `minimatch` usado pelo `glob` passou de 11.0.9 para 11.0.10 por causa do CVE-2026-141514 (gravidade baixa: um cache compartilhado podia alterar o resultado de comparações de nomes de arquivo). O app não era afetado, porque o pacote só existe nos testes.

Dois aparelhos com um AVD só: abra duas vezes com `emulator -avd Medium_Phone_API_37.0 -read-only`.

Registrar a impressão digital de uma chave nova (ex.: keystore de release) no Firebase:

```powershell
keytool -list -v -keystore <arquivo.jks> -alias <alias>        # mostra SHA1 e SHA256
firebase apps:list ANDROID --project lista-da-casa-prod        # pega o App ID
firebase apps:android:sha:create <App ID> <SHA1 sem os dois-pontos> --project lista-da-casa-prod
firebase apps:sdkconfig ANDROID <App ID> --project lista-da-casa-prod -o android/app/src/prod/google-services.json
```

## 7. Celular por USB (opcional)

O emulador basta para desenvolver: login Google, push e modo avião funcionam nele, e dois emuladores simulam dois aparelhos. O celular de verdade ajuda a partir da fase 3 (dois aparelhos na mesma casa) e é necessário na fase 12 (instalar na família).

**Sem cabo (Android 11 ou mais novo):** em Opções do desenvolvedor, ative **Depuração por Wi-Fi** → "Parear o dispositivo com um código" e rode `adb pair <ip>:<porta>` com o código mostrado; depois `adb connect <ip>:<porta>` (a porta da tela principal da Depuração por Wi-Fi). PC e celular precisam estar na mesma rede.

**Com cabo:**

1. No celular: **Configurações → Sobre o telefone** e toque **7 vezes** em "Número da versão". Na Samsung fica em "Informações do software"; na Xiaomi, em "Versão do HyperOS/MIUI".
2. Volte e abra **Opções do desenvolvedor → Depuração USB**: ative.
3. Ligue o celular no PC com um cabo **de dados**. Na pergunta "Permitir depuração USB?", marque "Sempre permitir deste computador" e toque em **Permitir**.
4. No PowerShell:
   ```powershell
   adb devices
   ```
   Deve aparecer uma linha terminando em `device`.

## 8. VS Code

- Extensão do Flutter (traz a do Dart junto): `code --install-extension Dart-Code.flutter`
- **Reinicie o Windows** e depois abra o VS Code, para o Claude Code enxergar o PATH novo. Só fechar e abrir o VS Code não bastou em 2026-11-02: ele continuou com o PATH antigo.

---

## Conferência final

```powershell
flutter doctor
flutter emulators
adb devices
java -version
firebase --version
firebase login:list
```

## Problemas comuns

| Sintoma | O que fazer |
|---|---|
| `flutter` ou `adb` "não é reconhecido" | Feche e abra o terminal. Se for no VS Code/Claude Code, reinicie o Windows. Se continuar, confira o passo 4 do PATH. |
| `flutter doctor --android-licenses` diz que "--licenses option is no longer needed" | Não é erro: as licenças já foram aceitas pelo assistente do Android Studio. Confira com `flutter doctor -v` ("All Android licenses accepted"). |
| `firebase : ... a execução de scripts foi desabilitada neste sistema` | `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` e abra o terminal de novo. |
| Doctor: "cmdline-tools component is missing" | Passo 3, item 2 (Android SDK Command-line Tools). |
| Doctor: "Android license status unknown" | `flutter doctor --android-licenses` e responda `y`. |
| Emulador não liga ou reclama de aceleração | Passo 1: SVM na BIOS e WHPX ativados, depois reinicie. |
| `adb devices` mostra `unauthorized` | Desbloqueie o celular e aceite a pergunta de depuração. Se não aparecer, em Opções do desenvolvedor use "Revogar autorizações de depuração USB" e reconecte. |
| `adb devices` não mostra nada | Troque o cabo (alguns só carregam) ou a porta USB. Celular Samsung pode precisar do "Samsung USB Driver"; Pixel, do "Google USB Driver" (SDK Manager → SDK Tools). |
| `firebase projects:create` falha com 403 "caller does not have permission" | A conta ainda não aceitou os termos do Firebase: abra console.firebase.google.com, aceite e use "Add Firebase to Google Cloud project". |
| `firebase emulators:start`: "Could not start ... port taken" | Outro programa usa a porta. `netstat -ano \| findstr :8085` mostra o PID; feche esse programa ou troque a porta no `firebase.json`. |
| Login: "O login com Google não está configurado neste aparelho" | A SHA-1 da chave que assinou o APK não está no projeto do flavor. Registre-a (seção 6.1) e baixe o `google-services.json` de novo. |
