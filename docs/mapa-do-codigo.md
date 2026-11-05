# Mapa do código

Índice curto **funcionalidade → arquivos principais**. Não explica a arquitetura: para isso, veja `CLAUDE.md` (camadas), os ADRs em `docs/decisions/` e `docs/design-system/MASTER.md`. Quem cria, move, renomeia ou apaga um arquivo principal atualiza este mapa no mesmo commit.

Camadas de `lib/`: `domain` (regras puras) → `application` (interfaces e providers Riverpod, ADR 0006) → `infrastructure` (plugins, Firebase) → `presentation` (telas e tema). A ligação entre `application` e `infrastructure` acontece só em `lib/main.dart`.

| Funcionalidade | Arquivos principais | Testes |
|---|---|---|
| Inicialização e ligação das dependências | `lib/main.dart` | `test/presentation/app_test.dart` |
| Raiz do app (tema, idioma pt-BR) | `lib/presentation/app.dart` | `test/presentation/app_test.dart` |
| Tema claro/escuro e tokens de cor | `lib/presentation/theme/app_colors.dart`, `lib/presentation/theme/app_theme.dart` | `test/presentation/theme/contrast_test.dart`, `test/presentation/theme/contrast_extra_test.dart` |
| Início (provisório até a fase 4) | `lib/presentation/home/home_screen.dart` | `test/presentation/app_test.dart`, `test/presentation/app_text_scale_test.dart` |
| Versão do app e tela "Sobre" | domínio `lib/domain/app_info/app_version.dart` · interface e providers `lib/application/app_info/app_version_providers.dart` · leitura real `lib/infrastructure/app_info/package_info_app_version_source.dart` · tela `lib/presentation/about/about_screen.dart` | `test/domain/app_info/app_version_test.dart`, `test/presentation/app_test.dart` |
| Regras de dependência entre camadas | — | `test/architecture/camadas_test.dart` |

## Android
| O quê | Arquivo |
|---|---|
| applicationId, namespace, assinatura | `android/app/build.gradle.kts` |
| Nome exibido e permissões | `android/app/src/main/AndroidManifest.xml` |

## Ferramentas do projeto
| O quê | Arquivo |
|---|---|
| Dependências e versão (minor por fase) | `pubspec.yaml` |
| Regras do analisador | `analysis_options.yaml` |
| CI (format, analyze, testes) | `.github/workflows/ci.yml` |
| Hook do Claude Code: format + analyze no arquivo editado | `.claude/hooks/dart_lint.py`, ligado em `.claude/settings.json` |
| Validação média (`/verify`) | `.claude/skills/verify/SKILL.md` |
| Regra de UI e acessibilidade | `.claude/rules/ui-acessibilidade.md` |
