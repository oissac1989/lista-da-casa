> Cópia do plano aprovado em 2026-10-31 (sessão de planejamento no WSL). As seções 0 e 4.1 já foram executadas: protótipo aprovado e projeto criado no Windows. Os padrões visuais valem pelo design system em docs/design-system/MASTER.md.

# Lista da Casa: plano da v1

## Contexto
Projeto novo. A pasta no WSL (`~/projects/lista_da_casa`) está vazia e será abandonada. **Decisão do usuário: o projeto passa a viver no Windows, em `C:\Projetos\lista_da_casa`.** A pasta `C:\Projetos` já existe, e a subpasta ainda não. O objetivo é um app Android de lista de compras compartilhada pela casa, com tempo real, uso offline, preços, orçamento e histórico de preços.
Este plano cobre a tecnologia, o desenho da comunicação, o funcionamento do Firebase, o cálculo de preço por kg ou litro e as boas práticas trazidas da Videoteca. Também divide a v1 em fases, cada uma para uma sessão separada.

**Ordem combinada:** primeiro o design, com um protótipo das telas aprovado pelo usuário. Só depois a mudança para o Windows (seção 4.1) e o desenvolvimento.

---

## 0. Design e protótipo das telas (primeira etapa, antes de qualquer código)

**Ferramenta:** o artefato **Design** do Claude, um canvas com várias telas de celular lado a lado. É privado e fica no claude.ai. A conta não tem design system cadastrado. O protótipo define os tokens (cores, fontes, espaçamentos), que depois vão para o design system do kit (`docs/design-system/MASTER.md`), como na Videoteca.

**Princípios visuais propostos:**
- **Para usar no mercado com uma mão:** alvos de toque de pelo menos 48 dp (unidade de tamanho do Android), letra grande e contraste alto. Ações principais na parte de baixo da tela.
- **Rápido de bater o olho:** categoria com cor e ícone, item comprado riscado e no fim da lista, e quem adicionou com um avatar pequeno.
- **Material 3** (o padrão visual do Android e do Flutter), com cor principal verde, que lembra hortifrúti e "ok, comprado". Tema claro e escuro.
- **Sem jargão:** "Aguardando internet" em vez de "sincronização pendente".

**Telas do protótipo**, cada uma como um quadro de celular de 360 × 800:
1. **Boas-vindas e login** com Google.
2. **Criar casa ou entrar numa** por código ou QR code.
3. **Início — minhas listas** (Mercado, Farmácia, Churrasco), com a quantidade de itens faltando, a faixa de aviso "Ana vai ao mercado sáb 10h" e o gasto do mês.
4. **Lista aberta** com itens agrupados por categoria e riscados no fim, avatar de quem adicionou, observação, preço e total. Um campo de adicionar rápido fica embaixo, e um selo aparece quando o celular está offline.
5. **Adicionar ou editar item:** autocompletar "lei" → "Leite (Laticínios)", frequentes em chips (botões pequenos arredondados), quantidade, unidade, observação e preço. O preço por kg ou L é calculado na hora ("R$ 10,00 · R$ 2,00/kg").
6. **Modo mercado:** letras grandes, um toque marca como pego, total parcial e orçamento restante.
7. **Finalizar compra:** resumo, total, comparação com o orçamento e botão "Repetir esta compra depois".
8. **Histórico de preços de um produto:** últimas 3 ou mais compras, preço por kg ou L e seta "▲ 12% mais caro".
9. **Orçamento do mês:** gasto, quanto resta e gastos por lista.
10. **Avisar ida ao mercado:** dia, hora e quem vai.
11. **Casa e membros:** convite, membros e configurações.
12. **Estados:** lista vazia, offline e tema escuro da tela 4.

**Como aprovar:** o usuário comenta no próprio artefato ou na conversa. Os ajustes são feitos sobre o mesmo artefato até a aprovação. Depois da aprovação, os tokens e padrões são registrados no MASTER.md do projeto, na fase 0.

---

## 1. Desenho: como os celulares conversam com o servidor

Não existe um servidor nosso. Cada celular conversa com o Firebase, que é o servidor hospedado pelo Google. Cada celular tem uma cópia local da lista, o cache.

```
 ┌──────────────── Celular da Ana ────────────────┐         ┌──────────── Google / Firebase ────────────┐
 │                                                │         │                                           │
 │  Telas (Flutter)                               │         │  Firebase Auth   → quem é quem (login)     │
 │     │  lê/escreve                              │         │                                           │
 │     ▼                                          │  HTTPS  │  Cloud Firestore → o banco "oficial"       │
 │  SDK do Firestore ──► Cache local (no celular) │◄──────► │     │  + Security Rules (quem pode o quê)   │
 │     ▲   fila de escritas pendentes             │ conexão │     │                                     │
 │     │                                          │ aberta  │     ▼ gatilho ("novo aviso criado")        │
 │  Receptor de notificações (FCM)  ◄─────────────┼─────────┤  Cloud Function → manda push (FCM)        │
 └────────────────────────────────────────────────┘         │                                           │
                                                            └───────────────────────────────────────────┘
 ┌──────────────── Celular do Beto ───────────────┐                  ▲
 │  (mesma estrutura)                             │◄─────────────────┘ recebe as mudanças na hora
 └────────────────────────────────────────────────┘
```

### Sequência 1: adicionar item com internet
```
Ana            App da Ana / cache          Firestore (nuvem)           App do Beto
 │ digita "leite" │                             │                          │
 │───────────────►│ grava no cache (instantâneo)│                          │
 │  vê na tela ◄──│                             │                          │
 │                │──── envia a escrita ───────►│ confere Security Rules   │
 │                │                             │ (Ana é da casa? ok)      │
 │                │                             │──── empurra a mudança ──►│ listener recebe
 │                │◄─── confirma ───────────────│                          │ tela atualiza sozinha
```

### Sequência 2: dentro do mercado, sem sinal
```
Beto (sem sinal)   App do Beto / cache              Firestore            App da Ana
 │ marca "arroz" ──►│ grava no cache; tela já mostra   │                     │
 │ marca "café"  ──►│ riscado; escritas ficam na FILA  │  (não sabe ainda)   │
 │      ... sinal volta ...                            │                     │
 │                  │──── envia a fila em ordem ──────►│ aplica              │
 │                  │                                  │──── empurra ───────►│ vê arroz e café riscados
```
Se duas pessoas mudarem o mesmo campo, vale a regra "a última escrita vence". Numa lista de compras isso quase nunca causa problema.

### Sequência 3: aviso "vou ao mercado sábado 10h"
```
Ana ──► app grava o documento "trips/{id}" no Firestore
         └─► Cloud Function é disparada por esse documento novo
               └─► busca os tokens de notificação dos outros membros da casa
                     └─► FCM entrega a notificação no celular do Beto, mesmo com o app fechado
```

---

## 2. Firebase explicado: o que é e o que será preciso fazer

**O que é.** O Firebase é um BaaS (Backend as a Service, servidor pronto como serviço) do Google. Em vez de programar e hospedar um servidor, o app usa peças prontas por meio de bibliotecas (SDKs, Software Development Kits, kits de bibliotecas):

| Peça | Para que serve aqui | Plano |
|---|---|---|
| **Authentication** | Login com conta Google e o id de cada pessoa. | Grátis |
| **Cloud Firestore** | Banco de documentos com tempo real e cache offline embutido. | Grátis até 50 mil leituras e 20 mil escritas por dia |
| **Security Rules** | Regras escritas num arquivo, por exemplo "só membros da casa leem a lista dela". É a nossa "API" de segurança. | Grátis |
| **Cloud Messaging (FCM)** | Entrega notificações push. | Grátis |
| **Cloud Functions** | Pequeno código que roda na nuvem quando algo acontece. Aqui, enviar o aviso aos outros. | Exige o plano **Blaze** |
| **Emulator Suite** | Roda Auth, Firestore e Functions no seu PC, para desenvolver e testar sem tocar a nuvem. | Grátis |

**Atenção ao plano Blaze.** Ele pede cartão de crédito, mas mantém a mesma cota gratuita. Uma família não deve passar dela, e um alerta de orçamento no Google Cloud avisa se passar. Só a fase do aviso de ida ao mercado (fase 11) precisa dele. Até lá, tudo roda no plano gratuito Spark.

**O que será preciso fazer, passo a passo:**
1. Entrar no console do Firebase com uma conta Google e criar **dois projetos**: `lista-da-casa-dev`, para testes, e `lista-da-casa-prod`, para a família. É o mesmo princípio da instância dev isolada da Videoteca.
2. Em cada projeto, criar o Firestore na região `southamerica-east1` (São Paulo), para ter menos atraso.
3. Ativar o Authentication com o provedor Google.
4. No PC, instalar a Firebase CLI (`npm i -g firebase-tools`) e o FlutterFire CLI (`dart pub global activate flutterfire_cli`).
5. Rodar `flutterfire configure` no projeto Flutter. Ele registra o app Android, com o nome do pacote e a impressão digital SHA-1 da chave de assinatura, e gera os arquivos de configuração.
6. Escrever as Security Rules e testá-las no emulador antes de publicar.
7. Na fase 11, ativar o plano Blaze no projeto prod, com alerta de orçamento, e publicar a Cloud Function do aviso.

**Segurança.** As chaves do arquivo de configuração do Firebase não são segredo, porque ficam dentro do app. Quem protege os dados são as **Security Rules**. Por isso elas terão testes automáticos, no mesmo espírito da linha obrigatória em `tests/access.test.ts` da Videoteca.

---

## 3. Cálculo do preço por kg ou litro

**Regra.** Converter a quantidade para a unidade base e dividir o preço por ela.

| Unidade digitada | Unidade base | Fator |
|---|---|---|
| kg | kg | 1 |
| g | kg | ÷ 1000 |
| L | L | 1 |
| ml | L | ÷ 1000 |
| un, pacote, dúzia | por unidade | 1 (dúzia = 12 un) |

**Exemplos**, que viram casos de teste:

| Compra | Cálculo | Resultado |
|---|---|---|
| Arroz 5 kg por R$ 10,00 | 10,00 ÷ 5 | **R$ 2,00/kg** |
| Café 500 g por R$ 18,00 | 18,00 ÷ 0,5 | **R$ 36,00/kg** |
| Leite 1 L por R$ 5,49 | 5,49 ÷ 1 | **R$ 5,49/L** |
| Detergente 500 ml por R$ 2,50 | 2,50 ÷ 0,5 | **R$ 5,00/L** |
| Ovos 1 dúzia por R$ 12,00 | 12,00 ÷ 12 | **R$ 1,00/un** |

**Detalhes de implementação:**
- **Dinheiro em centavos inteiros.** R$ 10,00 vira 1000. Isso evita erros de arredondamento do ponto flutuante, como 0,1 + 0,2 = 0,30000000000000004. Arredondar só na exibição.
- **Função pura no domínio, com testes unitários dos exemplos acima.** O nome sugerido é `pricePerBaseUnit(priceCents, quantity, unit)`.
- **Onde aparece:**
  - Ao lado do preço do item: "R$ 10,00 · R$ 2,00/kg".
  - No histórico, onde a comparação é feita **pelo preço por kg ou L**. Assim, "5 kg por R$ 25" e "1 kg por R$ 6" podem ser comparados.
  - Na seta "▲ 12% mais caro que a última compra".
- **Unidades incompatíveis não se comparam.** Se uma compra foi registrada em "un" e a outra em "kg", o app mostra "sem comparação".

---

## 4. Boas práticas trazidas da Videoteca

Analisei as instruções do projeto, o roadmap, os ADRs, a CI (Continuous Integration, verificação automática a cada push) e os subagentes da Videoteca. O que se aplica aqui:

| Prática na Videoteca | Como fica na Lista da Casa |
|---|---|
| CLAUDE.md curto na raiz, com o detalhe em `.claude/rules/` por área | Igual. Por exemplo, uma rule `firestore.md` que só carrega ao mexer em regras e repositórios. |
| **ROADMAP.md com fases.** Cada fase tem uma sessão e uma branch `fase-N-nome`. Ao concluir, marca `[x]`, anota pendências e escreve o **prompt pronto da próxima fase**. | Igual. É a base da seção 5 abaixo. |
| **ADRs** numerados em `docs/decisions/`. Decisão que muda gera ADR novo, sem reescrever o antigo. | ADRs iniciais: Flutter, Firebase, offline-first, dinheiro em centavos, dev/prod separados. |
| **Requisito não funcional virou ADR**, como a leveza no ADR 0004. | ADR de offline-first e de custo zero. Exemplos: o app abre sem rede, sem leituras desnecessárias e sem polling. |
| Arquitetura em camadas (`domain` → `application` → `infrastructure` → `presentation`), trabalhando de dentro para fora. | Igual no Flutter. As regras, como preço por kg e orçamento, ficam em `domain` sem depender do Firebase, o que facilita testar. |
| **Instância dev isolada.** Agentes e testes nunca tocam a produção. | Projeto Firebase dev mais Emulator Suite. O prod só recebe deploy com confirmação. |
| Contas de teste para subagentes (`agente-qa`, `agente-editor`, `agente-viewer`), com credenciais negadas para leitura. | Usuários de teste no emulador: um dono da casa, um membro e um de fora da casa. |
| Toda rota declara permissão e ganha uma linha em `tests/access.test.ts`. | Toda coleção nova ganha regra e teste de regra: membro pode, quem é de fora não pode. |
| **Validação proporcional** à mudança: só docs, trivial com lint, média com `/verify`, grande com `agent-qa`. | Igual: `dart analyze` + `flutter test` + testes das regras. |
| `agent-qa` até APROVADO, depois `agent-ux`, um de cada vez. `code-reviewer` e `security-auditor` em paralelo. | Igual. O kit já traz esses subagentes. |
| Hook de lint após cada edição (`biome_check.mjs`) | Hook rodando `dart format` + `dart analyze` no arquivo editado. |
| Versão SemVer visível no app (rodapé) e atualizada a cada mudança | Versão na tela "Sobre" (`pubspec.yaml`): minor por fase, patch por correção. |
| CI no GitHub Actions com actions fixadas por SHA (o hash exato do commit), `permissions: read` e resumo de cobertura | Igual, com Flutter e emulador do Firestore na CI. |
| Commits em pt-BR, merge, push e deploy só com confirmação; `.env` negado | Igual. O kit já traz as permissões. |
| Seção "Economia de tokens" | Copiar, porque vale para qualquer projeto. |

**Diferença em relação à Videoteca: desenvolvimento direto no Windows.** A Videoteca é desenvolvida no WSL. Aqui, Flutter, Android Studio, o emulador, o celular por USB e o Claude Code rodam nativos no Windows. Os comandos do Claude Code passam pelo Git Bash. Isso vira o ADR 0001.

---

## 4.1. Mudança para o Windows (primeira ação após a aprovação)

Situação atual no Windows: Git, Node e Python 3.10/3.11 instalados. Flutter e Java ainda não estão instalados.

1. **Criar o projeto a partir do kit**, rodando o script uma única vez pelo WSL, com destino no disco C:
   ```bash
   ~/projects/kit-projeto/novo-projeto.sh /mnt/c/Projetos/lista_da_casa "Lista da Casa" "Lista de compras compartilhada da casa, Android, offline"
   ```
   O script só copia o modelo, troca o nome e faz `git init`. Não acessa a rede.
2. **Ajustes de compatibilidade com o Windows**, no projeto criado:
   - `.gitattributes` com `* text=auto eol=lf`, para não ter briga de fim de linha (CRLF do Windows contra LF do Linux).
   - `git config core.filemode false`, porque o NTFS (sistema de arquivos do Windows) não guarda a permissão de execução e o Git mostraria mudanças falsas.
   - **Hooks:** o hook `readonly_git.py` é chamado direto e depende da linha `#!/usr/bin/env python3`. No Windows, `python3` costuma cair no atalho da Microsoft Store e falhar. Trocar o comando nos agentes `code-reviewer` e `agent-ux` para `python "$CLAUDE_PROJECT_DIR/.claude/hooks/readonly_git.py"` e testar o hook.
3. **Remover a pasta vazia do WSL** (`~/projects/lista_da_casa`). Antes, conferir de novo que ela continua vazia.
4. **Daqui em diante, usar o projeto pelo Windows:** abrir `C:\Projetos\lista_da_casa` no VS Code do Windows, sem o modo WSL, e iniciar o Claude Code ali. Esta sessão atual roda no WSL, então a fase 0 começa numa sessão nova no Windows.
5. **Opcional:** levar o kit para o Windows também, para que os próximos projetos não dependam do WSL. Isso fica como pendência, sem ação agora.

---

## 5. A v1 dividida em fases (uma sessão e uma branch cada)

Cada fase termina com check + testes, QA, versão nova, roadmap atualizado e o prompt da próxima fase, como na Videoteca.

| Fase | Nome | Entregas | Pronto quando |
|---|---|---|---|
| **0** | Fundação, no Windows | Já com o kit aplicado (seção 4.1): preencher CLAUDE.md, ROADMAP.md e ADRs 0001–0005 (Windows nativo, Flutter, Firebase, offline-first, centavos, dev/prod). Instalar Flutter SDK, Android Studio (SDK e emulador), Java/JDK 21 (para o emulador do Firebase), Firebase CLI e FlutterFire CLI. Ativar a depuração USB no celular. | `flutter doctor` sem erros, um emulador abrindo e o celular reconhecido pelo `adb devices`. |
| **1** | Esqueleto do app | `flutter create`, pastas em camadas, lints, hook de lint, CI, tela "Sobre" com versão e tema claro/escuro. | O app abre no celular e a CI está verde. |
| **2** | Firebase dev + login | Projetos dev/prod no console, `flutterfire configure`, login Google, Emulator Suite e usuários de teste. | Login funciona no emulador e no projeto dev. |
| **3** | Casa e convite | Criar casa, convidar por link ou código, ver membros. **Security Rules** e testes de regra (quem é de fora não lê nada). | Dois celulares na mesma casa e os testes de regra passando. |
| **4** | Várias listas | Criar, renomear, arquivar e excluir listas (Mercado, Farmácia, Churrasco) com tempo real. | Lista criada num celular aparece no outro. |
| **5** | Itens | Nome, categoria, quantidade, unidade (un, kg, g, L, ml), observação, **quem adicionou** e **marcar comprado** (riscado, vai para o fim, mostra quem pegou). Desfazer e lixeira. | Tudo aparece em tempo real nos dois celulares. |
| **6** | Offline de verdade | Testes em modo avião, indicador "aguardando sincronizar" e comportamento em conflito. | Roteiro do modo avião aprovado (ver Verificação). |
| **7** | Catálogo, autocompletar e frequentes | Catálogo de produtos da casa com uma base inicial de produtos comuns e categorias. "lei" sugere "leite" já em Laticínios. Sugestões dos mais comprados. | Autocompletar funciona offline. |
| **8** | Preços e total | Preço por item, **preço por kg/L** (seção 3), total da compra e "finalizar compra", que grava o registro da compra. | Testes unitários do cálculo e total certo na tela. |
| **9** | Histórico de preços e repetir compra | Guardar as últimas 3 ou mais compras de cada produto. Seta de mais caro ou mais barato pelo preço por kg/L. "Repetir compra" recria a lista com um toque. | Comparação correta nos casos de teste. |
| **10** | Orçamento mensal | Definir orçamento da casa e ver gasto no mês e quanto resta, com alerta ao passar de 80%. | Números batem com as compras finalizadas. |
| **11** | Aviso de ida ao mercado | Plano Blaze com alerta, Cloud Function e FCM. Aviso com dia e hora e opção de silenciar. Pode incluir "alguém adicionou item", que usa a mesma peça. | O outro celular recebe a notificação com o app fechado. |
| **12** | Acabamento e entrega | Modo mercado, ordem das categorias igual aos corredores, compartilhar lista no WhatsApp, acessibilidade, ícone, build assinado, projeto prod e instalação nos celulares da casa (APK ou teste interno da Play Store). | A família usando no prod. |

As fases 7 a 10 podem trocar de ordem entre si. A 3 depende da 2, e a 5 depende da 4.

**Futuras, depois da v1:**
- Notificações extras.
- Receitas, de preferência receitas próprias da família.
- Adicionar por voz.
- Ler o QR code da NFC-e (Nota Fiscal de Consumidor Eletrônica) para preencher preços sozinho.
- Código de barras.
- Preço por loja.
- Despensa e validade.
- Widget na tela inicial.
- Gastos por categoria.
- Dividir gastos entre moradores.

**Decisão de sincronização:** foi estudada a alternativa sem servidor externo (dados no celular + PC de casa via Tailscale, ~80–150 MB de RAM). Ela foi **descartada**. O Firebase continua, porque viabiliza abrir o app para outras famílias no futuro. Registrar no ADR do Firebase como "alternativa considerada".

> **Adiado por decisão do usuário (2026-10-31):** a publicação para o público fica para depois da v1 e não entra no foco agora. As seções 5.1 e 5.2 ficam só como referência. Da 5.1, entram na v1 apenas os itens sem custo: cada casa isolada nas regras e o campo `plano` gravado só pelo servidor.

## 5.1. Decisões da v1 que preparam o lançamento público (referência)
- **Cada casa já é um "inquilino" separado** (`households/{casaId}`) e as Security Rules isolam uma casa da outra. Isso é multi-tenant (vários clientes no mesmo sistema), e permite abrir o app para outras famílias sem refazer o banco.
- **Campo `plano` na casa** (`free`/`premium`). Só o servidor (Cloud Function) pode gravá-lo, e as Security Rules bloqueiam a escrita pelo app. Um cliente nunca pode se dar premium.
- **Excluir conta e dados** dentro do app, com uma Cloud Function apagando tudo em cascata. A Google Play e a LGPD (Lei Geral de Proteção de Dados) exigem isso.
- **Textos do app num arquivo de traduções (i18n)**, mesmo que só em pt-BR, para não ter textos espalhados pelo código.
- **Crashlytics** (relatório de travamentos) e **Analytics** (uso do app, com consentimento) a partir da fase 12.
- **App Check** (garante que só o app verdadeiro acessa o Firebase) e alerta de orçamento no projeto prod.

## 5.2. Roadmap depois da v1: abrir para outros usuários (rascunho, detalhar depois)
| Etapa | O que entra |
|---|---|
| **v1.5 Beta fechado** | Conta de desenvolvedor na Play (taxa única de US$ 25). Teste fechado com pelo menos 12 testadores por 14 dias seguidos, exigido para contas pessoais novas. Família e amigos servem para isso. Política de privacidade e termos de uso publicados. Formulário de segurança de dados da Play. |
| **v2 Lançamento grátis** | Produção na Play com liberação gradual (5%, 20%, 100%). Onboarding (primeiras telas que explicam o app), suporte por e-mail e formulário de feedback no app. Painel admin com papel de admin via custom claims (marcação de permissão especial na conta do Firebase). |
| **v2.x Premium** | Assinatura por casa, mensal ou anual, pela Google Play Billing. RevenueCat ou validação própria via Cloud Function. Flags remotas para liberar funções premium. |
| **Depois** | iOS (conta Apple US$ 99/ano; o Flutter já cobre). Formalização como empresa (CNPJ) com um contador. |

## 6. Modelo de dados (rascunho)
```
households/{casaId}                 nome, membros[], orçamentoMensalCentavos, plano (só o servidor grava)
  lists/{listaId}                   nome, ícone, arquivada, ordemCategorias[]
    items/{itemId}                  produtoId, nome, categoria, quantidade, unidade, observação,
                                    comprado, compradoPor, adicionadoPor, criadoEm, preçoCentavos
  products/{produtoId}              nomeNormalizado, categoria, unidadePadrão, vezesComprado
  purchases/{compraId}              data, listaId, loja, totalCentavos, itens[] (cópia com preço)
  priceHistory/{produtoId}/entries  data, preçoCentavos, quantidade, unidade, preçoPorBaseCentavos, loja
  trips/{avisoId}                   quando, quemVai, criadoPor
users/{uid}                         nome, foto, casas[], tokensFCM[]
```

## Verificação
- **Tempo real:** dois celulares, ou um celular e o emulador, na mesma casa. Um item adicionado num aparece no outro em poucos segundos.
- **Offline:** ativar o modo avião, adicionar e marcar itens e fechar e reabrir o app. A lista continua lá. Ao voltar a rede, o outro aparelho recebe tudo.
- **Segurança:** testes das Security Rules no Emulator Suite. Um usuário de fora da casa não lê nem escreve nada.
- **Preço por kg/L:** testes unitários com a tabela da seção 3.
- **CI verde** em todo push.
