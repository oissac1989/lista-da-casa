# Mapa do código

Índice curto **funcionalidade → arquivos principais**. Não explica a arquitetura: para isso, veja `CLAUDE.md` (camadas), os ADRs em `docs/decisions/` e `docs/design-system/MASTER.md`. Quem cria, move, renomeia ou apaga um arquivo principal atualiza este mapa no mesmo commit.

Camadas de `lib/`: `domain` (regras puras) → `application` (interfaces e providers Riverpod, ADR 0006) → `infrastructure` (plugins, Firebase) → `presentation` (telas e tema). A ligação entre `application` e `infrastructure` acontece só em `lib/main.dart`.

| Funcionalidade | Arquivos principais | Testes |
|---|---|---|
| Inicialização e ligação das dependências | `lib/main.dart` · Firebase e modo emulador `lib/infrastructure/firebase/firebase_setup.dart` | `test/presentation/app_test.dart` |
| Raiz do app (tema, idioma pt-BR) | `lib/presentation/app.dart` | `test/presentation/app_test.dart` |
| Tema claro/escuro e tokens de cor | `lib/presentation/theme/app_colors.dart`, `lib/presentation/theme/app_theme.dart` | `test/presentation/theme/contrast_test.dart`, `test/presentation/theme/contrast_extra_test.dart` |
| Login com Google, sair e usuários de teste do emulador | domínio `lib/domain/auth/app_user.dart`, `lib/domain/auth/auth_failure.dart` · interface e providers `lib/application/auth/auth_repository.dart` · Firebase `lib/infrastructure/auth/firebase_auth_repository.dart` · telas `lib/presentation/auth/auth_gate.dart`, `lib/presentation/auth/login_screen.dart` | `test/domain/auth/app_user_test.dart`, `test/infrastructure/auth/firebase_auth_repository_test.dart`, `test/presentation/auth/login_test.dart`, `test/presentation/auth/auth_gate_test.dart` (fakes em `test/support/fakes.dart`) |
| Casa: criar, entrar por código ou QR, membros, convite, sair (ADRs 0008 e 0009) | domínio `lib/domain/house/house.dart`, `invite_code.dart`, `house_failure.dart` · interface e providers `lib/application/house/house_repository.dart` · Firestore `lib/infrastructure/house/firestore_house_repository.dart`, `house_mapper.dart`; compartilhar `share_plus_invite_sharer.dart` · telas em `lib/presentation/house/`: `house_gate.dart`, `house_setup_screen.dart`, `qr_scan_screen.dart`, `members_screen.dart`, `account_actions.dart`, `house_messages.dart` | `test/domain/house/house_test.dart`, `test/infrastructure/house/house_mapper_test.dart`, `firestore_house_repository_test.dart`, `firestore_house_actions_test.dart`, `firestore_house_close_test.dart`, `test/presentation/house/house_test.dart`, `house_flows_test.dart`, `house_edge_cases_test.dart` |
| Início (provisório até a fase 4) | `lib/presentation/home/home_screen.dart` | `test/presentation/app_test.dart`, `test/presentation/app_text_scale_test.dart` |
| Versão do app e tela "Sobre" | domínio `lib/domain/app_info/app_version.dart` · interface e providers `lib/application/app_info/app_version_providers.dart` · leitura real `lib/infrastructure/app_info/package_info_app_version_source.dart` · tela `lib/presentation/about/about_screen.dart` | `test/domain/app_info/app_version_test.dart`, `test/presentation/app_test.dart` |
| Regras de dependência entre camadas | — | `test/architecture/camadas_test.dart` |

## Android
| O quê | Arquivo |
|---|---|
| applicationId, namespace, flavors dev/prod, assinatura | `android/app/build.gradle.kts` (chave de release em `android/key.properties`, fora do git) |
| Configuração do Firebase por flavor (ADR 0007) | `android/app/src/dev/google-services.json`, `android/app/src/prod/google-services.json`; plugin em `android/settings.gradle.kts` |
| HTTP liberado só para o emulador, só no devDebug | `android/app/src/devDebug/AndroidManifest.xml`, `android/app/src/devDebug/res/xml/network_security_config.xml` |
| Nome exibido (por flavor) e permissões | `android/app/src/main/AndroidManifest.xml` |

## Ferramentas do projeto
| O quê | Arquivo |
|---|---|
| Dependências e versão (minor por fase) | `pubspec.yaml` |
| Regras do analisador | `analysis_options.yaml` |
| CI (format, analyze, testes e Security Rules) | `.github/workflows/ci.yml` |
| Hook do Claude Code: format + analyze no arquivo editado | `.claude/hooks/dart_lint.py`, ligado em `.claude/settings.json` |
| Subagentes de QA e UX no emulador Android; hook que limita o adb do `agent-ux` | `.claude/agents/agent-qa.md`, `.claude/agents/agent-ux.md`, `.claude/hooks/ux_adb.py` |
| Validação média (`/verify`) | `.claude/skills/verify/SKILL.md` |
| Commit, merge e push com confirmação (`/subir-git`) | `.claude/skills/subir-git/SKILL.md` |
| Regra de UI e acessibilidade | `.claude/rules/ui-acessibilidade.md` |

## Firebase
| O quê | Arquivo |
|---|---|
| Apelidos dos projetos (dev padrão, prod) | `.firebaserc` |
| Emulator Suite (portas), local do Firestore | `firebase.json` |
| Security Rules (casa e convite; o resto bloqueado) | `firestore.rules` |
| Testes das Security Rules (portas próprias, projeto `demo-`) | `firestore-tests/rules.test.js`, `firestore-tests/firebase.json` |
| Índices do Firestore | `firestore.indexes.json` |
| Usuários e casa de teste do emulador (dono, membro, de fora) | `tool/seed_emulador.py` |
