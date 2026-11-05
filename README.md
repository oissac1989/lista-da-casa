# Lista da Casa

[![CI](https://github.com/oissac1989/lista-da-casa/actions/workflows/ci.yml/badge.svg)](https://github.com/oissac1989/lista-da-casa/actions/workflows/ci.yml)

App Android para a família montar as listas de compras juntas: em tempo real, **funcionando sem sinal dentro do mercado**, com preço por kg/L, orçamento do mês e histórico de preços.

Feito em **Flutter** com **Firebase** (Auth com Google, Cloud Firestore com cache offline, Security Rules). É um projeto pessoal e de estudo, usado nos celulares de uma casa: não é publicado na Play Store.

> **Estado atual: fase 1 de 12 concluída (v0.1.0).** O app abre, tem tema claro e escuro e a tela "Sobre". As listas, o login e a sincronização chegam nas próximas fases ([ROADMAP](ROADMAP.md)).

## O que o app vai fazer (v1)
- Várias listas compartilhadas por uma "casa" (família), atualizadas ao vivo em todos os celulares.
- Uso offline de verdade: abrir, marcar e adicionar itens sem internet; sincroniza quando o sinal volta.
- Preço por unidade base (R$/kg, R$/L, R$/un) para comparar embalagens, total da compra e orçamento mensal.
- Histórico de preços e "repetir a última compra".
- Usável com uma mão: botões grandes (≥ 48 dp), texto grande, contraste medido nos dois temas.

**Fora da v1:** iOS, web, desktop, publicação para o público e servidor próprio.

## Fase 1: o esqueleto do app
O que esta fase entregou, e por quê:

| Entrega | Para quê |
|---|---|
| Projeto Flutter só para Android (`br.com.oissac.listadacasa`) | Base do app; o identificador é fixo para sempre (Firebase e instalação dependem dele). |
| Pastas em camadas em `lib/`: `domain` → `application` → `infrastructure` → `presentation` | Regras de negócio sem Flutter nem Firebase, fáceis de testar; um teste garante que as camadas não se misturam. |
| Riverpod para o estado ([ADR 0006](docs/decisions/0006-gerenciamento-de-estado-com-riverpod.md)) | Dados que mudam sozinhos (Firestore) chegam às telas, e os testes trocam a infraestrutura por versões falsas. |
| Tema claro e escuro com os tokens do [design system](docs/design-system/MASTER.md) | Cores e tamanhos vêm de um lugar só; o contraste de cada par de cores é medido em teste. |
| Tela "Sobre" com a versão instalada | Primeiro fluxo completo pelas quatro camadas. |
| Lints estritos, CI no GitHub Actions e hook de lint no Claude Code | Erro de formatação ou de análise aparece na hora, não depois. |

Testes: 59 testes de domínio, tema (contraste WCAG nos dois temas), widgets (alvos de toque, rótulos, fonte a 200%) e arquitetura.

## Como rodar
Pré-requisitos e instalação no Windows: [docs/ambiente-windows.md](docs/ambiente-windows.md) (Flutter stable, Android SDK + NDK, JDK 21).

```bash
flutter pub get
flutter run                     # emulador ou celular por USB (flutter devices lista)
flutter test                    # testes
dart format --output=none --set-exit-if-changed . && dart analyze --fatal-infos   # check
flutter build apk --release     # APK
```

## Princípios do projeto
- **Offline primeiro** e dentro da cota grátis do Firebase ([ADR 0004](docs/decisions/0004-offline-primeiro-e-custo-zero.md)).
- **Dinheiro em centavos inteiros**, nunca `double` ([ADR 0005](docs/decisions/0005-dinheiro-em-centavos-inteiros.md)).
- **Dev e prod separados**: testes usam o Emulator Suite ou o projeto de desenvolvimento ([ADR 0003](docs/decisions/0003-firebase-com-projetos-dev-e-prod.md)).
- **Segurança**: nenhum segredo no repositório; quem protege os dados são as Security Rules do Firestore, cada coleção com teste de regra.

## Onde está cada coisa
- Mapa funcionalidade → arquivos: [docs/mapa-do-codigo.md](docs/mapa-do-codigo.md)
- Fases e próximos passos: [ROADMAP.md](ROADMAP.md) · plano da v1: [docs/plano-v1.md](docs/plano-v1.md)
- Decisões (ADRs): [docs/decisions/](docs/decisions/) · design: [docs/design-system/MASTER.md](docs/design-system/MASTER.md) e [protótipo](docs/design/prototipo/README.md)
- Orientações para o agente (Claude Code): [CLAUDE.md](CLAUDE.md)
