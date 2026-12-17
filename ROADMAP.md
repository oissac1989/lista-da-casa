# ROADMAP — Lista da Casa v1

Fonte: `docs/plano-v1.md`, seção 5 (plano aprovado em 2026-10-31). Cada fase = **uma sessão e um branch** `fase-N-nome` criado a partir da `main`.

**Ao concluir uma fase:** check + testes, QA proporcional (ver `CLAUDE.md`), versão nova no `pubspec.yaml` (minor por fase, patch por correção), marcar `[x]` aqui, anotar pendências e conferir o prompt da próxima fase (ajustar se algo mudou). Merge na `main` só com confirmação.

As fases 7 a 10 podem trocar de ordem entre si. A 3 depende da 2, e a 5 depende da 4.

## Observações da análise (2026-11-04)

Estas observações apontam riscos a resolver nas fases indicadas. Não alteram os ADRs nem antecipam decisões de implementação.

- **Convite e permissões (fase 3):** antes de implementar, definir como uma pessoa entra por código ou link sem poder se adicionar arbitrariamente a outra casa. Especificar quem pode incluir e remover membros, como o convite expira ou é revogado e como `households.membros[]` e `users.casas[]` permanecem consistentes. Testar tentativas de entrada, leitura e escrita por quem está fora da casa.
- **Limites do offline (fases 2, 3 e 6):** documentar por tela o comportamento sem rede, incluindo primeiro acesso sem cache, conta desconectada, convite e escrita local posteriormente recusada pelo servidor. O requisito de abrir sem rede precisa de critérios de aceite para cada um desses estados.
- **Conflitos entre aparelhos (fases 5 e 6):** testar duas pessoas marcando, desmarcando ou editando o mesmo item, inclusive após uma delas ficar offline. Registrar o resultado esperado para cada operação e avaliar se a regra de última escrita vence é suficiente.
- **Quantidades e preços (antes da fase 8):** decidir como representar quantidades fracionárias sem perda de precisão, especialmente g, kg, ml, L e dúzia. Registrar a escolha em ADR novo se ela modificar o ADR 0005; testar arredondamento, zero e unidades incompatíveis.
- **Finalização da compra (fases 8 a 10):** definir uma operação que evite compras duplicadas após toque repetido, reconexão ou nova tentativa. Especificar como `purchases`, `priceHistory` e os totais do orçamento permanecem coerentes se alguma gravação falhar.
- **Validação do uso principal (fases 5, 6 e 12):** experimentar lista e marcação de itens em aparelho real, no mercado, antes do acabamento. O modo mercado está previsto apenas na fase 12; reavaliar sua antecipação se o teste mostrar problemas de toque, legibilidade ou fluxo offline.

---

## [x] Fase 0 — Fundação, no Windows · `fase-0-fundacao`
**Entregas:** CLAUDE.md preenchido, este ROADMAP, ADRs 0001–0005, guia `docs/ambiente-windows.md`. Instalar Flutter SDK, Android Studio (SDK e emulador), JDK 21, Firebase CLI e FlutterFire CLI. Celular por USB é opcional: o emulador basta para desenvolver (ver `docs/ambiente-windows.md`, passo 7).
**Pronto quando:** `flutter doctor` sem erros, um emulador abrindo e reconhecido pelo `flutter devices`.
**Concluída em 2026-11-04:** Flutter 3.47.9 (stable), Android SDK 36 / plataforma 37, emulador "Medium Phone API 37.0" (x86_64, Google Play), JDK 21.0.13 (Temurin), Firebase CLI 15.34.2, FlutterFire CLI 1.4.1. `flutter doctor`: "No issues found!".
**Pendências:**
- (opcional) Levar o kit de projetos do WSL para o Windows.
- A rule `.claude/rules/ui-acessibilidade.md` e a skill `/verify` ainda estão no formato web/npm do kit: adaptar na fase 1.

**Prompt da próxima fase:**
> Fase 1 da Lista da Casa: esqueleto do app. Leia `CLAUDE.md`, `ROADMAP.md` (fase 1), os ADRs em `docs/decisions/` e `docs/design-system/MASTER.md`. Crie a branch `fase-1-esqueleto` a partir da `main`. Antes de começar, confirme comigo o nome do pacote Android (applicationId, que não muda depois de publicado) e proponha o gerenciamento de estado (registrar em ADR 0006). Depois: `flutter create` na raiz só para Android; pastas em camadas em `lib/` (domain, application, infrastructure, presentation); `flutter_lints` com regras mais estritas; `.gitignore` de Flutter mesclado ao atual; hook do Claude Code rodando `dart format` + `dart analyze` no arquivo editado (no lugar do biome do kit, chamado com `python`/`dart` no Windows); adaptar a skill `/verify` e a rule de UI (`.claude/rules/ui-acessibilidade.md`) para Flutter (`lib/**`, `Semantics`, `tooltip`); tema claro/escuro com os tokens do MASTER; tela "Sobre" mostrando a versão do `pubspec.yaml` (0.1.0); CI no GitHub Actions com actions fixadas por SHA, `permissions: read`, `dart format`, `dart analyze` e `flutter test`. Pronto quando o app abrir no emulador (ou no meu celular, se eu ligar) e a CI estiver verde. Valide com o `agent-qa`.

---

## [x] Fase 1 — Esqueleto do app · `fase-1-esqueleto`
**Entregas:** `flutter create` (só Android), pastas em camadas, lints, hook de lint, `/verify` e rule de UI adaptadas, CI, tela "Sobre" com versão e tema claro/escuro. ADR 0006 do gerenciamento de estado.
**Pronto quando:** o app abre no emulador e a CI está verde.
**Concluída em 2026-11-04 (v0.1.0):** applicationId `br.com.oissac.listadacasa`; Riverpod (ADR 0006); app abre no emulador (início e "Sobre" com 0.1.0 (1), tema claro e escuro); 59 testes passando; agent-qa APROVADO; CI verde no GitHub. NDK 28.2 instalado no SDK (o build exige).
**Pendências:**
- Resolvido: hook `dart_lint.py` ligado no `.claude/settings.json`; borda de campo clara escurecida para `#838C7F` (passa 3:1 no fundo, no painel e na barra inferior); `docs/mapa-do-codigo.md` criado; repositório público `oissac1989/lista-da-casa` com CI.
- Release ainda assina com a chave de debug (padrão do template): criar keystore própria (fora do git, com backup) antes de instalar o APK nos celulares da casa. Fazer na fase 2, junto com a SHA-1 do Firebase.

**Prompt da próxima fase:**
> Fase 2 da Lista da Casa: Firebase dev + login. Leia `CLAUDE.md`, `ROADMAP.md` (fase 2) e o ADR 0003. Crie a branch `fase-2-firebase-login`. Me guie no console do Firebase para criar os projetos `lista-da-casa-dev` e `lista-da-casa-prod` (Firestore em `southamerica-east1`, Authentication com Google), sem ativar o plano Blaze. Rode `flutterfire configure` para os dois projetos com seleção por flavor/ambiente (dev por padrão), registrando a SHA-1 da chave de debug. Implemente login com Google e sair, configure o Emulator Suite (Auth + Firestore) com `firebase.json` e crie os usuários de teste do emulador (dono, membro, de fora) por script. Nenhuma credencial real em teste. Pronto quando o login funcionar no emulador e no projeto dev. Valide com o `agent-qa` e o `security-auditor`.

---

## [x] Fase 2 — Firebase dev + login · `fase-2-firebase-login`
**Entregas:** projetos dev/prod no console, `flutterfire configure`, login Google, Emulator Suite e usuários de teste.
**Pronto quando:** o login funciona no emulador e no projeto dev.
**Concluída em 2026-11-30 (v0.2.0):** projetos `lista-da-casa-dev` e `lista-da-casa-prod` (Firestore em `southamerica-east1`, modo produção, plano Spark; Auth só com Google); flavors `dev` (padrão) e `prod`; login Google e "Sair da conta"; Emulator Suite (Auth 9099, Firestore 8085, painel 4000) com `tool/seed_emulador.py`. Testado: usuário de teste no emulador, sair, sessão guardada ao reabrir e login Google real no dev (AVD). 100 testes; agent-qa e security-auditor com achados corrigidos; regras de bloqueio total publicadas no dev.
- Desvio do plano: sem `flutterfire configure`/`firebase_options.dart`; a configuração vem do `google-services.json` de cada flavor (ADR 0007) — uma ferramenta e um arquivo a menos.
- Offline no login: quem já entrou abre o app logado sem rede (sessão guardada no aparelho); o primeiro acesso exige internet e mostra "Sem internet. Para entrar pela primeira vez, conecte-se e tente de novo."

**Pendências:**
- Keystore de release (fora do git, com backup) e registro da SHA-1 dela no `lista-da-casa-prod`; até lá o login Google do prod não funciona e o build `prodRelease` falha de propósito (ver `docs/ambiente-windows.md`, seção 6.1).
- Restringir a chave de API do `google-services.json` nos dois projetos (lista de APIs; no dev também pacote + SHA-1) antes do push, porque o repositório é público.
- Publicar `firestore.rules` no prod (`firebase deploy --only firestore:rules --project prod`) só com confirmação; o banco foi criado em modo produção, que já nega tudo.
- Conferir no console que o Storage não foi ativado (ou está com tudo bloqueado) nos dois projetos.
- Sugestão do security-auditor: negar ao agente a leitura de `key.properties`, `*.jks` e `*.keystore` em `.claude/settings.json` antes de criar a keystore (decisão do usuário).
- Avaliar App Check (Play Integrity) antes da fase 12: barra clientes que não sejam o app oficial.
- Aviso de build: `firebase_auth` e `firebase_core` ainda aplicam o Kotlin Gradle Plugin; versões futuras do Flutter vão exigir atualização desses plugins.

**Prompt da próxima fase:**
> Fase 3 da Lista da Casa: casa e convite. Leia `CLAUDE.md`, `ROADMAP.md` (fase 3), o ADR 0003 e a seção 6 do `docs/plano-v1.md` (modelo de dados). Crie a branch `fase-3-casa-convite`. Implemente criar casa, entrar numa casa por código ou link (e QR code, se couber), ver membros e sair da casa, seguindo as telas 2 e 11 do protótipo. Ligue também o Firestore ao emulador no modo `USE_EMULATOR` (`useFirestoreEmulator`, porta 8085, em `lib/infrastructure/firebase/firebase_setup.dart`). Escreva as Security Rules de `households` e `users` (estar logado não basta: toda regra confere se a pessoa é membro da casa; quem é de fora não lê nem escreve nada; o campo `plano` não pode ser gravado pelo app) e os testes de regra no emulador com `@firebase/rules-unit-testing`, rodando também na CI. Pronto quando dois aparelhos (dois emuladores, ou emulador + celular) estiverem na mesma casa e os testes de regra passarem. Valide com o `agent-qa`, o `security-auditor` e o `agent-ux`.

---

## [x] Fase 3 — Casa e convite · `fase-3-casa-convite`
**Entregas:** criar casa, convidar por link ou código, ver membros. Security Rules e testes de regra.
**Pronto quando:** dois aparelhos (emuladores ou celular) na mesma casa e os testes de regra passando.
**Concluída em 2026-12-03 (v0.3.0), CI verde no GitHub:** criar casa, entrar por código ou QR code, convite de 7 dias, membros, remover (só o dono), sair passando a posse (ADR 0008). Security Rules de casa e convite com 25 testes no emulador, também na CI. 157 testes do app. Dois emuladores na mesma casa conferidos pelo agent-qa (APROVADO); achados de segurança e revisão corrigidos; do agent-ux, corrigidos os médios das telas novas, menos os dois listados abaixo (os ajustes finais de tela passaram nos testes; no emulador só o teclado em "Sua casa" foi reconferido).
- Desvio do plano: sem `users/{uid}.casas[]`; "minha casa" é uma consulta em `households` (ADR 0008). Sem link de convite.

**Pendências:**
- Publicar `firestore.rules` no projeto dev (`firebase deploy --only firestore:rules --project dev`), com confirmação: sem isso, o app dev na nuvem não cria nem lê casa. No prod, só na entrega.
- Não testado: leitura de um QR code real pela câmera e celular físico.
- UX (média): em "Sua casa", quem foi convidado vê "Criar casa" (preenchido) mais forte que "Entrar"; o teclado já não cobre "Entrar", falta resolver a hierarquia.
- UX: "Sair da conta" sai com um toque, ao lado de "Casa e membros"; no Início vazio falta um botão "Convidar alguém".
- UX (baixa): instrução e botão "Digitar o código" no leitor com câmera negada; aviso para QR que não é convite; títulos com `Semantics(header: true)` e código soletrado para leitor de tela; aviso de sucesso ao gerar convite e remover; barra "Aguarde…" fixa no topo; cor do botão "Entrar" conforme o MASTER.
- Sem casa, abrir o app sem rede fica em "Procurando sua casa…"; sessão inválida também (a saída é "Sair da conta").
- Resolvido (v0.3.1, ADR 0009): casa apagada fica fechada, sem membros, e o id não pode ser recriado.
- Antes do prod (fase 12): App Check, tirar `localhost` dos domínios autorizados do Auth e decidir se sair da conta limpa o cache local.
- Seguem abertas as pendências da fase 2 (keystore, restrição da chave de API, Storage). Em 2026-12-04, o bucket padrão do Storage respondeu 404 nos dois projetos (conferir no console é opcional) e as chaves de API aceitaram consulta sem identificação do app (sem restrição por app).
- Resolvido (v0.3.1): ao sair da casa, se a resposta se perder e a transação estourar o tempo, o app confere no servidor (até 5 s) antes de mostrar "Sem internet".
- Fase 11: limpar no servidor as casas fechadas e suas subcoleções (ADR 0009).

**Prompt da próxima fase:**
> Fase 4 da Lista da Casa: várias listas. Leia `CLAUDE.md`, `ROADMAP.md` (fase 4) e os ADRs 0003, 0004 e 0009. Crie a branch `fase-4-listas`. Implemente a tela Início (tela 3 do protótipo): criar, renomear, arquivar e excluir listas (Mercado, Farmácia, Churrasco), com ícone, quantidade de itens faltando e tempo real. Exclusão com confirmação do Material 3. Regras e testes de regra para `households/{casaId}/lists` (em `firestore-tests/`). Casa apagada fica fechada, sem membros (ADR 0009): as regras novas liberam acesso só a quem está em `membros`, com teste de que o antigo dono de uma casa fechada não lê nem grava em `lists`. Listeners só na tela aberta (ADR 0004). Pronto quando uma lista criada num aparelho aparecer no outro. Valide com o `agent-qa` e o `agent-ux`.

---

## [ ] Etapa — Migrar para as práticas comuns · `migra-boas-praticas`
Sessão própria, antes da fase 4. Não muda o app: só as instruções, os subagentes, as skills e os hooks do agente. Fonte: repositório privado `dev-best-practices` (`C:\Projetos\dev-best-practices`).

**Entregas:**
- Skills, subagentes e hooks `bp-*` instalados pelo `sync_project.py`, com a versão gravada em `.claude/bp-manifest.json`.
- `hooks` e `env` do modelo no `.claude/settings.json`, somados às permissões atuais. `dart_lint.py` continua.
- Seção "Neste projeto" preenchida em cada `bp-*`: Flutter, Firebase, Emulator Suite, emulador Android e o que o `security-auditor` atual sabe do projeto.
- Itens antigos retirados depois de conferir que nada específico se perdeu: `agent-qa`, `agent-ux`, `code-reviewer`, `security-auditor`, `verify`, `subir-git`, `vetar-skill`, `readonly_git.py` e `ux_adb.py`.
- `CLAUDE.md` (com a seção "Plugins e MCPs"), `docs/mapa-do-codigo.md`, `docs/skills-instaladas.md`, `docs/politica-skills-de-terceiros.md`, `docs/design-system/MASTER.md` e os prompts das próximas fases com os nomes novos. ADRs e plano aprovado não são reescritos.

**Pronto quando:** `sync_project.py` não mostrar diferença; `bp-code-reviewer` e `bp-security-auditor` tiverem `ls` bloqueado e `git status` permitido; check e testes passarem; nenhum nome antigo sobrar fora do histórico.

**Prompt desta etapa:**
> Migre a Lista da Casa para as práticas comuns. Leia `CLAUDE.md`, esta etapa no `ROADMAP.md` e, em `C:\Projetos\dev-best-practices`, o `README.md` e o `docs/project-updates.md`. Crie a branch `migra-boas-praticas`. Rode `python C:/Projetos/dev-best-practices/tools/sync_project.py .`, me mostre o que entra e só aplique com `--apply` depois que eu aprovar. Passe o conteúdo específico dos subagentes e skills antigos para a seção "Neste projeto" dos `bp-*` e me mostre o `settings.json` antes de gravar. Teste o bloqueio pedindo `ls` e `git status` aos dois revisores. Só então retire os itens antigos e troque os nomes nos documentos e nos prompts das próximas fases. Não altere código do app nem regras do Firestore. Merge e push só com a minha confirmação.

---

## [ ] Fase 4 — Várias listas · `fase-4-listas`
**Entregas:** criar, renomear, arquivar e excluir listas com tempo real.
**Pronto quando:** lista criada num aparelho aparece no outro.

**Prompt da próxima fase:**
> Fase 5 da Lista da Casa: itens. Leia `CLAUDE.md`, `ROADMAP.md` (fase 5), o MASTER (linha de item, item pego, adicionar rápido) e as telas 4 e 5 do protótipo. Crie a branch `fase-5-itens`. Implemente itens com nome, categoria, quantidade, unidade (un, kg, g, L, ml, dúzia), observação, quem adicionou (avatar) e marcar comprado (riscado, vai para "No carrinho", mostra quem pegou). Campo de adicionar rápido no rodapé, desfazer e lixeira. Regras e testes de regra para `items`. Pronto quando tudo aparecer em tempo real nos dois aparelhos. Valide com o `agent-qa` e o `agent-ux`.

---

## [ ] Fase 5 — Itens · `fase-5-itens`
**Entregas:** nome, categoria, quantidade, unidade, observação, quem adicionou e marcar comprado. Desfazer e lixeira.
**Pronto quando:** tudo aparece em tempo real nos dois aparelhos.

**Prompt da próxima fase:**
> Fase 6 da Lista da Casa: offline de verdade. Leia `CLAUDE.md`, `ROADMAP.md` (fase 6), o ADR 0004 e o estado "Sem internet" do MASTER. Crie a branch `fase-6-offline`. Escreva o roteiro do modo avião em `docs/roteiro-offline.md` (adicionar e marcar itens sem rede, fechar e reabrir o app, voltar a rede, conferir no outro aparelho, conflito no mesmo item) e implemente a faixa "Aguardando internet" usando os metadados de escrita pendente do Firestore. Decida comigo se haverá indicador por item. Garanta que nenhuma tela bloqueie esperando a rede. Pronto quando eu executar o roteiro e aprovar. Valide com o `agent-qa`.

---

## [ ] Fase 6 — Offline de verdade · `fase-6-offline`
**Entregas:** testes em modo avião, indicador "Aguardando internet" e comportamento em conflito.
**Pronto quando:** roteiro do modo avião aprovado.

**Prompt da próxima fase:**
> Fase 7 da Lista da Casa: catálogo, autocompletar e frequentes. Leia `CLAUDE.md`, `ROADMAP.md` (fase 7) e o MASTER (formulário de item, ícones de produto). Crie a branch `fase-7-catalogo`. Crie o catálogo de produtos da casa (`products`) com uma base inicial de produtos comuns brasileiros e suas categorias, embutida no app. Autocompletar sem acento e sem diferenciar maiúsculas ("lei" → "Leite (Laticínios)"), funcionando offline, e chips "Vocês sempre compram" pelos mais comprados. Desenhe o ícone genérico de cada categoria. Regras e testes de regra para `products`. Pronto quando o autocompletar funcionar em modo avião. Valide com o `agent-qa` e o `agent-ux`.

---

## [ ] Fase 7 — Catálogo, autocompletar e frequentes · `fase-7-catalogo`
**Entregas:** catálogo da casa com base inicial e categorias, autocompletar, sugestões dos mais comprados.
**Pronto quando:** autocompletar funciona offline.

**Prompt da próxima fase:**
> Fase 8 da Lista da Casa: preços e total. Leia `CLAUDE.md`, `ROADMAP.md` (fase 8), o ADR 0005 e a seção 3 do `docs/plano-v1.md`. Crie a branch `fase-8-precos`. Escreva primeiro, no `domain`, `pricePerBaseUnit(priceCents, quantity, unit)` e o parser de preço digitado ("10,5" → 1050) com os testes da tabela da seção 3. Depois: preço por item no formulário com o preço por kg/L/un calculado na hora ("R$ 10,00 · R$ 2,00/kg"), total da lista e "Finalizar compra" (tela 7), que grava o registro em `purchases`. Regras e testes de regra. Pronto quando os testes do cálculo passarem e o total estiver certo na tela. Valide com o `agent-qa` e o `agent-ux`.

---

## [ ] Fase 8 — Preços e total · `fase-8-precos`
**Entregas:** preço por item, preço por kg/L, total da compra e "finalizar compra" gravando o registro.
**Pronto quando:** testes unitários do cálculo passam e o total está certo na tela.

**Prompt da próxima fase:**
> Fase 9 da Lista da Casa: histórico de preços e repetir compra. Leia `CLAUDE.md`, `ROADMAP.md` (fase 9), o ADR 0005 e a tela 8 do protótipo. Crie a branch `fase-9-historico`. Ao finalizar compra, grave `priceHistory/{produtoId}/entries`. Mostre as últimas 3 ou mais compras de cada produto e a variação pelo preço por unidade base ("▲ 12% mais caro", "▼" mais barato, "sem comparação" para unidades incompatíveis), com função pura e testes. "Repetir esta compra" recria a lista com um toque. Regras e testes de regra. Pronto quando a comparação estiver correta nos casos de teste. Valide com o `agent-qa` e o `agent-ux`.

---

## [ ] Fase 9 — Histórico de preços e repetir compra · `fase-9-historico`
**Entregas:** últimas 3+ compras de cada produto, seta de variação pelo preço por kg/L, "Repetir compra".
**Pronto quando:** comparação correta nos casos de teste.

**Prompt da próxima fase:**
> Fase 10 da Lista da Casa: orçamento mensal. Leia `CLAUDE.md`, `ROADMAP.md` (fase 10), o ADR 0005 e a tela 9 do protótipo. Crie a branch `fase-10-orcamento`. Implemente definir o orçamento mensal da casa (`orcamentoMensalCentavos`), gasto do mês e quanto resta (a partir de `purchases` finalizadas), gastos por lista, barra com a marca de 80% e alerta ao passar dela. Cálculos no `domain` com testes (incluindo virada de mês e fuso). Pronto quando os números baterem com as compras finalizadas. Valide com o `agent-qa` e o `agent-ux`.

---

## [ ] Fase 10 — Orçamento mensal · `fase-10-orcamento`
**Entregas:** orçamento da casa, gasto no mês, quanto resta e alerta ao passar de 80%.
**Pronto quando:** números batem com as compras finalizadas.

**Prompt da próxima fase:**
> Fase 11 da Lista da Casa: aviso de ida ao mercado. Leia `CLAUDE.md`, `ROADMAP.md` (fase 11), o ADR 0003, a sequência 3 da seção 1 do `docs/plano-v1.md` e a tela 10 do protótipo. Crie a branch `fase-11-aviso`. Me guie para ativar o plano Blaze só no prod, com alerta de orçamento no Google Cloud (não faça isso sem minha confirmação). Implemente o aviso (`trips`) com dia, hora e quem vai, a faixa no Início, o registro dos tokens FCM em `users` e a Cloud Function que notifica os outros membros, testada no emulador; opção de silenciar. Avalie incluir "alguém adicionou item". Limpe no servidor as casas fechadas e suas subcoleções (ADR 0009). Pronto quando o outro aparelho receber a notificação com o app fechado. Valide com o `agent-qa` e o `security-auditor`.

---

## [ ] Fase 11 — Aviso de ida ao mercado · `fase-11-aviso`
**Entregas:** plano Blaze com alerta, Cloud Function e FCM; aviso com dia e hora e opção de silenciar.
**Pronto quando:** o outro aparelho recebe a notificação com o app fechado.

**Prompt da próxima fase:**
> Fase 12 da Lista da Casa: acabamento e entrega. Leia `CLAUDE.md`, `ROADMAP.md` (fase 12), o MASTER (modo mercado, dívida conhecida) e a tela 6 do protótipo. Crie a branch `fase-12-entrega`. Implemente o modo mercado (letras grandes, um toque marca, total parcial e orçamento restante), ordem das categorias igual aos corredores, compartilhar lista no WhatsApp, revisão de acessibilidade nos dois temas, estados de carregando/erro e confirmação destrutiva, ícone do app e build assinado (keystore fora do git). Me guie para publicar regras e functions no prod e instalar nos celulares da casa (APK ou teste interno da Play). Pronto quando a família estiver usando no prod. Valide com o `agent-qa`, o `agent-ux` e o `security-auditor`.

---

## [ ] Fase 12 — Acabamento e entrega · `fase-12-entrega`
**Entregas:** modo mercado, ordem das categorias, compartilhar no WhatsApp, acessibilidade, ícone, build assinado, projeto prod e instalação nos celulares da casa.
**Pronto quando:** a família está usando no prod.

**Prompt da próxima etapa (depois da v1):**
> Lista da Casa pós-v1. Leia `CLAUDE.md`, `ROADMAP.md` e as seções "Futuras" e 5.1/5.2 do `docs/plano-v1.md`. Com base no uso real da família, me ajude a priorizar as próximas funções (notificações extras, receitas, voz, QR code da NFC-e, código de barras, preço por loja, despensa, widget, gastos por categoria, dividir gastos) e decidir se vale preparar o beta fechado (v1.5). Proponha as fases seguintes neste ROADMAP, no mesmo formato.
