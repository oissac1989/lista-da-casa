# CLAUDE.md

Orientações para o Claude Code neste projeto. Responda sempre em pt-BR.

## Projeto

**Lista da Casa**: Lista de compras compartilhada da casa, Android, offline

App Android (Flutter + Firebase) para a família montar listas de compras juntas, em tempo real e funcionando sem sinal dentro do mercado, com preço por kg/L, orçamento do mês e histórico de preços. Roda nos celulares da casa; o desenvolvimento é no Windows nativo (sem WSL). **Não é objetivo da v1:** iOS, web, desktop, publicação na Play para o público, servidor próprio.

- Plano aprovado: `docs/plano-v1.md` · fases e prompt da próxima: `ROADMAP.md` · design: `docs/design-system/MASTER.md`.
- Decisões e motivos ficam em `docs/decisions/` (ADRs); quando uma decisão mudar, crie um ADR novo em vez de reescrever o antigo.

## Stack e comandos

- **Flutter** (canal stable, Dart 3) só para Android · **Firebase**: Auth (Google), Cloud Firestore com cache offline, Security Rules, FCM e Cloud Functions (fase 11) · **Emulator Suite** (exige JDK 21) para desenvolver e testar · Windows 10 + Git Bash. Versões fixadas no `pubspec.yaml` a partir da fase 1.
- Ambiente: `docs/ambiente-windows.md`.
- Comandos (valem a partir da fase 1, na raiz do projeto):
  - **check**: `dart format --output=none --set-exit-if-changed . && dart analyze --fatal-infos`
  - **test**: `flutter test` (domínio e widgets) · Security Rules: `npm run emulator` em `firestore-tests/`
  - **build**: `flutter build apk --release --flavor prod` (exige `android/key.properties`; `--flavor dev` usa a chave de debug)
  - **dev**: `flutter run` (flavor dev; celular por USB ou emulador; `flutter devices` lista os dois) · com Emulator Suite: `--dart-define=USE_EMULATOR=true`
- **Fechar o emulador ao terminar o uso** (agente e subagentes), também quando a tarefa falhar, para não deixar memória e portas ocupadas. Vale para o que foi aberto na tarefa; o que o usuário já tinha aberto continua ligado.
  - Android: `adb emu kill` (com mais de um, `adb -s <id> emu kill`, id tirado do `adb devices`).
  - Emulator Suite: parar a tarefa em segundo plano que o iniciou e conferir com `netstat -ano | grep -E ':(9099|8085|4000) .*LISTENING'`; se sobrar processo, `taskkill //PID <pid> //T //F`.
- Camadas em `lib/`: `domain` → `application` → `infrastructure` → `presentation`. O domínio não importa Flutter nem Firebase.

## Princípios

- **Offline primeiro** (ADR 0004): toda tela abre e funciona sem rede; escrita vai para o cache e sincroniza depois. Nada de polling nem leitura desnecessária; caber na cota grátis do Firebase.
- **Dinheiro em centavos inteiros** (ADR 0005): nunca `double` para dinheiro; arredondar só na exibição. Regras de preço/orçamento são funções puras no `domain`, com teste.
- **Dev e prod separados** (ADR 0003): agentes e testes usam o Emulator Suite ou o projeto `lista-da-casa-dev`; o projeto prod só recebe deploy com confirmação do usuário.
- **Usável no mercado com uma mão**: alvos ≥ 48 dp, texto grande, contraste medido nos dois temas, `Semantics`/`tooltip` em ícones; sem jargão ("Aguardando internet"). Padrões em `docs/design-system/MASTER.md`.
- **Segurança**: segredos só em `.env` (negado ao agente em `.claude/settings.json`); toda coleção nova do Firestore ganha regra e teste de regra (membro pode, quem é de fora não pode); o campo `plano` da casa só o servidor grava; nenhuma credencial real em instância de teste. A chave de API do `google-services.json` (ADR 0007) não é segredo: quem protege os dados são as Security Rules.
- **Código de terceiros no agente** (skills, plugins, MCP): só depois da `/vetar-skill` e registrado em `docs/skills-instaladas.md`; política em `docs/politica-skills-de-terceiros.md`.

## Validação, pelo tamanho da mudança

- **Só docs**: nada além de reler.
- **Trivial**: só o lint/formatador.
- **Média** (poucos arquivos, sem fluxo, tela ou migração nova): skill `/verify`.
- **Grande** (domínio, regras do Firestore, telas, modelo de dados): subagente `agent-qa` com um resumo curto (o que mudou e por quê, arquivos, fluxos, riscos); corrija o que ele reportar e rode de novo até APROVADO. Depois, para telas, `agent-ux`.
- `code-reviewer` (somente leitura) antes do commit de mudança relevante; `security-auditor` ao mexer em login, Security Rules, Cloud Functions, upload ou comandos de sistema, e antes de publicar no projeto prod.
- O emulador Android é compartilhado: `agent-qa` e `agent-ux` rodam **um de cada vez**. O `agent-ux` não liga nada: quem o chama deixa emulador, Emulator Suite e app dev rodando e fecha depois.

## Fases

- Cada fase do `ROADMAP.md` = uma sessão e um branch `fase-N-nome`. Ao concluir: check + testes, QA, versão nova no `pubspec.yaml` (minor por fase, patch por correção), marcar `[x]`, anotar pendências e escrever o prompt da próxima fase.

## Git

- Uma funcionalidade = um branch criado a partir da `main`; merge só com confirmação.
- Commits em pt-BR, título no presente ("Adiciona…", "Corrige…"). Nunca `--force` nem `--no-verify`.
- `.env`, keystore (`*.jks`, `key.properties`) e credenciais nunca vão para o git (conferir o `.gitignore`).

## Respostas fáceis de executar

- Tarefa do usuário com mais de um passo: lista numerada, uma ação por passo.
- Trabalho em etapas: diga onde estamos ("passo 3 de 5 pronto; próximo: …").
- Ao concluir, diga o que passou a funcionar e como o usuário testa.
- Se algo depender do usuário, termine com uma única próxima ação, pequena e concreta.
- Após três correções sem sucesso, pare, diga qual suposição pode estar errada e faça uma pergunta de diagnóstico.

## Economia de tokens

- Leia só o trecho necessário (`offset`/`limit`, `grep`) em vez de arquivos inteiros; não releia arquivo que acabou de editar.
- Truncar saídas longas de comando (`| tail -30`); `flutter test` e `dart analyze` com saída resumida.
- Não colar no chat o que já está num arquivo: cite o caminho.
- Subagente só quando a regra de validação pedir ou o usuário pedir; passe um resumo curto, não o histórico.
- Não reabrir decisões registradas em ADR sem motivo novo.
