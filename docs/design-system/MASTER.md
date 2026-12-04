# Design system de Lista da Casa (MASTER)

Fonte única dos padrões visuais. **Descreva o que o código faz**; ao mudar um padrão, atualize aqui no mesmo commit. Modelo: o MASTER da Videoteca (tokens, contraste medido, padrões de componente, dívida conhecida).

> **Estado em 2026-10-31:** ainda não há código. Este arquivo registra o **protótipo aprovado pelo usuário** em 2026-10-31. As telas e as imagens estão em [`docs/design/prototipo/`](../design/prototipo/README.md). Quando o app for implementado (fase 1 em diante), os valores daqui viram o tema do Flutter (`ThemeData`/`ColorScheme`). Se o código precisar divergir, atualize este arquivo no mesmo commit.

> **No código (fase 1, 2026-11-04):** os tokens de cor estão em `lib/presentation/theme/app_colors.dart` (um `ColorScheme` por tema) e o tema em `lib/presentation/theme/app_theme.dart`. O app segue o tema do sistema. Mapeamento: fundo → `surface`; painel → `surfaceContainerLowest`/`Low`; barra inferior → `surfaceContainer`; trilho → `surfaceContainerHighest`; texto secundário → `onSurfaceVariant`; borda de campo → `outline`; borda de painel → `outlineVariant`; indicador da navegação → `secondaryContainer`; aviso → `tertiaryContainer`/`onTertiaryContainer`; marca de 80% → `tertiary`. **Valores novos, que não estavam no protótipo:** `onError` (`#FFFFFF` / `#4A120C`) e `errorContainer` (claro `#FBE3E0`, o container de Carnes; escuro `#4A120C`). O teste `test/presentation/theme/contrast_test.dart` mede as combinações da tabela de contraste nos dois temas; ele falha se um token novo não passar. As cores de categoria entram como `ThemeExtension` na fase 5.

## Princípios
1. **Usável no mercado com uma mão.** As ações principais ficam embaixo, os alvos de toque têm pelo menos 48 dp e o texto é grande.
2. **Leitura rápida.** Cada categoria tem cor própria e um ícone do produto. Item pego fica riscado e vai para o fim. Um avatar mostra quem adicionou.
3. **Sem jargão.** Use frases como "Aguardando internet" e "No carrinho", nunca "sincronização pendente".
4. **Dinheiro sempre visível e comparável.** Mostre o preço do item e, ao lado, o preço por kg, L ou un. Por exemplo: "R$ 32,94 · R$ 5,49/L".
5. **Acessível como desenhado.** Use botões e campos de verdade, `aria-label` em ícones sem texto e contraste medido. No Flutter, isso equivale a `Semantics` e `tooltip`.

## Tokens

### Cor: tema claro e escuro (Material 3, cor semente verde)
| Papel | Claro | Escuro | Onde aparece |
|---|---|---|---|
| Fundo da página | `#F6F7F2` | `#121511` | Fundo de todas as telas |
| Painel/campo | `#FFFFFF` | `#262B25` | Cartões de lista, itens, campos |
| Superfície da barra inferior | `#EDF0E8` | `#1D211C` | Navegação inferior e rodapé fixo |
| Trilho de progresso | `#E3E8DE` | `#343A32` | Barras de orçamento e de progresso |
| Texto | `#1A1C19` | `#E3E5DE` | Texto principal |
| Texto secundário | `#50584F` | `#B4BAB0` | Detalhes, quantidades, datas |
| Texto terciário | `#3F473E` | `#B4BAB0` | Itens riscados e ícones inativos |
| Borda de painel | `#DDE2D8` | `#343A32` | Contorno de cartões |
| Borda de campo/controle | `#838C7F` | `#8C9488` | Campos, chips e círculo de marcar |
| Primária | `#1F6B3A` | `#8ED6A0` | Botão principal, links, valores positivos |
| Primária ao pressionar/hover | `#174F2B` | `#B5E8C1` | Estado ativo |
| Texto sobre a primária | `#FFFFFF` | `#0B3A1C` | Rótulo do botão principal |
| Container primário | `#DCEFD9` | `#1E3B27` | Botão secundário e opção selecionada |
| Indicador da navegação | `#C4E5C3` | `#1E3B27` | Item ativo da barra inferior |
| Aviso (container / texto) | `#FFE9D6` / `#5C2D00` | `#4A2A0F` / `#FFD8B5` | Faixa "Ana vai ao mercado", "Aguardando internet" |
| Marca de alerta de orçamento (80%) | `#8A4300` | `#FFD8B5` | Traço na barra de orçamento |
| Erro/subiu de preço | `#9B2C22` | `#F2A79E` | "▲ 12%" e exclusão |

### Cor: categorias (texto/ícone sobre o painel)
| Categoria | Claro | Escuro | Container claro |
|---|---|---|---|
| Hortifrúti | `#1F6B3A` | `#8ED6A0` | `#DCEFD9` |
| Padaria / Mercearia | `#7A5200` (ponto `#B07A10`) | `#E8C26A` | `#F8EBCB` |
| Laticínios | `#24527E` | `#9CC3EC` | `#E1ECF7` |
| Limpeza / Farmácia | `#5B3D8A` | `#C9B3EE` | `#ECE4F7` |
| Carnes | `#9B2C22` | `#F2A79E` | `#FBE3E0` |

As cores dos avatares dos membros reaproveitam esses pares de container e texto. No protótipo, Ana usa o verde, Beto o azul e Cris o laranja. Cada pessoa recebe uma cor fixa.

### Contraste medido (WCAG 2.2: texto normal ≥ 4,5:1; texto grande, ícone e borda de campo ≥ 3:1)
Calculado em 2026-10-31 a partir dos valores finais acima.

| Combinação | Razão | Situação |
|---|---|---|
| Claro: texto `#1A1C19` / fundo `#F6F7F2` | 15,9:1 | passa |
| Claro: texto secundário `#50584F` / fundo `#F6F7F2` | 6,8:1 | passa |
| Claro: texto secundário `#50584F` / painel `#FFFFFF` | 7,4:1 | passa |
| Claro: primária `#1F6B3A` / fundo `#F6F7F2` | 6,1:1 | passa |
| Claro: branco / botão primário `#1F6B3A` | 6,5:1 | passa |
| Claro: `#174F2B` / container primário `#DCEFD9` | 7,9:1 | passa |
| Claro: borda de campo `#838C7F` / painel `#FFFFFF` | 3,5:1 | passa (mín. 3:1) |
| Claro: borda de campo `#838C7F` / fundo `#F6F7F2` | 3,2:1 | passa (mín. 3:1) |
| Claro: borda de campo `#838C7F` / barra inferior `#EDF0E8` | 3,0:1 | passa (mín. 3:1) |
| Claro: aviso `#5C2D00` / `#FFE9D6` | 9,8:1 | passa |
| Claro: marca 80% `#8A4300` / trilho `#E3E8DE` | 5,8:1 | passa (mín. 3:1) |
| Claro: categorias sobre `#FFFFFF` (Hortifrúti, Padaria, Laticínios, Limpeza, Carnes) | 6,5 a 8,5:1 | passa |
| Escuro: texto `#E3E5DE` / fundo `#121511` | 14,5:1 | passa |
| Escuro: texto secundário `#B4BAB0` / painel `#262B25` | 7,3:1 | passa |
| Escuro: primária `#8ED6A0` / fundo `#121511` | 10,8:1 | passa |
| Escuro: `#0B3A1C` / botão primário `#8ED6A0` | 7,5:1 | passa |
| Escuro: aviso `#FFD8B5` / `#4A2A0F` | 9,7:1 | passa |
| Escuro: borda de campo `#8C9488` / painel `#262B25` | 4,6:1 | passa (mín. 3:1) |
| Escuro: categorias sobre `#262B25` | 7,4 a 8,5:1 | passa |

A borda de campo do tema claro era `#8A9386` no protótipo e dava só 2,96:1 sobre o fundo da página. Em 2026-11-04 ela foi escurecida para `#838C7F`, que passa sobre o fundo, o painel e a barra inferior. Ainda está perto do limite: não clareie esse tom.

### Tipografia
- **Família:** Roboto, a fonte padrão do Android, nos pesos 400, 500 e 700. No app, use a fonte do sistema e não baixe fonte.
- **Escala usada no protótipo (px = sp no Android):**

| Uso | Tamanho / peso |
|---|---|
| Título de seção principal ("Listas", "Orçamento") | 28 / 700 |
| Valor em destaque (gasto do mês, total) | 34 / 700 |
| Título de tela secundária ("Mercado", "Novo item") | 22 / 500 |
| Nome do item no modo mercado | 20 / 500 |
| Nome da lista no início | 18 / 500 |
| Nome do item na lista, texto de campo | 16–17 / 400–500 |
| Texto secundário (quantidade, observação) | 14 / 400 |
| Rótulos pequenos (preço por kg/L, "faltando") | 12–13 / 400 |
| Cabeçalho de categoria | 13 / 700, em maiúsculas, com espaçamento de 0,4 entre letras |

### Espaçamento, raio e alvos
- **Margem lateral das telas:** 20. Use 16 nas listas densas.
- **Espaço entre cartões:** 12. Entre seções, use 14 a 22.
- **Raios:**
  - Cartão de lista: 16.
  - Seção ou painel grande: 20.
  - Botão principal com 56 de altura: 28, em formato de pílula.
  - Campo de adicionar rápido com 52 de altura: 26, em pílula.
  - Campo de formulário: 12.
  - Chip: 10.
  - Ícone de produto: 10.
  - Ícone de lista: 14.
  - Botão flutuante "Nova lista": 18.
- **Alvo de toque mínimo:** 48 × 48. Botões só de ícone podem ter 44 × 44 visíveis, com área de toque de 48. No modo mercado, cada linha tem pelo menos 76 de altura.
- **Anel de foco:** use o padrão do Material 3 do Flutter. Não remova.

### Ícones e ilustrações
- **Ícones de interface:** traço de 2 px e cantos arredondados, no estilo do Material Symbols Rounded. No Flutter, use os `Icons.*_rounded` ou o pacote oficial `material_symbols_icons`.
- **Ícone do produto:** ilustração plana pequena em SVG, numa caixa de 40 × 40 com fundo de painel e borda de painel. Nos itens do carrinho, a caixa tem 28 × 28 e opacidade de 0,7. Os desenhos de referência estão em [`docs/design/prototipo/imagens/icones/`](../design/prototipo/imagens/icones/). Produto sem ícone usa o ícone genérico da sua categoria. Esse ícone genérico ainda precisa ser desenhado.
- **Proibido emoji como ícone.**

### Movimento
Animar só a transformação e a opacidade. No Flutter, use `AnimatedOpacity` ou `SlideTransition`. Respeitar a preferência do sistema de reduzir animações, lida em `MediaQuery.disableAnimations`.

## Padrões de componente (do protótipo)
- **Botão principal:** pílula de 56 de altura, fundo primário e texto branco de 17/500. Fica no rodapé da tela, como "Finalizar compra", "Avisar a casa" ou "Salvar item".
- **Botão secundário:** container primário com texto primário escuro. Exemplo: "Repetir os 3 itens".
- **Botão flutuante:** "Nova lista", com 56 de altura e raio 18. Fica acima da navegação inferior.
- **Navegação inferior:** três destinos, Listas, Orçamento e Casa. O ativo tem indicador em pílula de 64 × 32, segundo o padrão `NavigationBar` do Material 3.
- **Linha de item:**
  - À esquerda, o círculo de marcar, com 24 visível e área de toque de 48.
  - Depois, o ícone do produto.
  - No meio, o nome e, embaixo, a quantidade e a observação.
  - À direita, o preço e, embaixo, o preço por kg/L/un.
  - No fim, o avatar de quem adicionou, com 26 de diâmetro e a inicial.
- **Item pego:** vai para "No carrinho (n)" no fim da lista. Fica riscado, em texto terciário, e mostra "Beto pegou · R$ 10,00".
- **Cabeçalho de categoria:** um ponto colorido, o nome em maiúsculas e a cor da categoria.
- **Adicionar rápido:** campo em pílula fixo no rodapé da lista, com o botão "+" ao lado, que abre o formulário completo.
- **Formulário de item:**
  - Autocompletar em lista com o ícone do produto e a categoria.
  - "Vocês sempre compram" em chips.
  - Quantidade com os botões − e +.
  - Unidade como grupo de botões alternáveis: un, kg, g, L, ml e dúzia.
  - Campo de preço total, com o preço por unidade base calculado na hora.
- **Seleção única** (quem vai, dia, unidade): botões alternáveis com `aria-pressed`. O botão selecionado tem borda primária de 2 e fundo de container primário.
- **Faixa de aviso:** container de aviso com ícone de carrinho. Fica no topo do Início. Exemplo: "Ana vai ao mercado amanhã, 10h".
- **Barra de orçamento:** trilho com preenchimento primário. A marca vertical de 80% fica na cor de alerta.
- **Variação de preço:** "▲ 6,5%" em cor de erro quando o preço sobe, e "▼" em primária quando desce. Unidades incompatíveis mostram "sem comparação".
- **Estados:**
  - **Vazio:** ícone de check grande, a frase "Tudo comprado", o cartão "Repetir a última compra" e sugestões em chips.
  - **Sem internet:** faixa de aviso "Aguardando internet" com o texto "Pode continuar usando. O que você mudar fica salvo aqui e vai para a casa quando o sinal voltar." O protótipo não tem indicador por item. Decidir isso na fase 6.
  - **Carregando e erro:** ainda não desenhados. Ver a dívida conhecida.
- **Confirmação destrutiva**, como excluir uma lista ou sair da casa: diálogo do Material 3 com o botão destrutivo em cor de erro. Ainda não desenhada.

## Casa e convite (fase 3, no código)
- **Início:** o ícone "Casa e membros" na barra leva à tela 11. A navegação inferior do protótipo chega com o orçamento (fase 10).
- **Tela 11:** só convite, membros e "Sair da casa"; as configurações chegam com as fases delas.
- **QR code:** sempre escuro sobre branco, nos dois temas (`QrColors`), para ser lido.
- **Confirmação destrutiva:** `AlertDialog` com "Cancelar" e um `FilledButton` em `error`/`onError`, lado a lado (`minimumSize` 96 × 48, porque o tema estica os botões).
- **Espera pela casa:** indicador e "Procurando sua casa…", avisando que a primeira vez no aparelho precisa de internet.

## Tema futuro: aquarela (guardado, fora da v1)
Decisão do usuário: oferecer depois como tema opcional em Configurações, ao lado do claro e do escuro. O protótipo está nas telas A1 a A3 de [`docs/design/prototipo/`](../design/prototipo/README.md), com as pinturas em `imagens/aquarela/`.
- **Cores:**
  - Papel `#FBF7EE`.
  - Papel claro `#FFFDF8`.
  - Tinta `#3A2E24`.
  - Texto secundário `#6E6255`.
  - Borda `#E6DCCB`.
  - Terracota `#B4472F`, a primária.
  - Sálvia `#4C6A3A`.
  - Mel `#855A0C`.
  - Azul `#2F4E6B`.
- **Contraste:** todas as combinações de texto passam. Tinta sobre papel dá 12,3:1, texto secundário 5,5:1, branco sobre terracota 5,4:1, sálvia 5,7:1 e mel 5,7:1.
- **Fontes:** Fraunces nos títulos e Nunito Sans no texto. Precisariam ir junto no app, como assets, por licença OFL.
- **Para lançar:**
  - Ilustrar todo o catálogo no mesmo traço.
  - Criar a versão escura.
  - Estender o tema às outras telas.

## Dívida conhecida (levantamento de 2026-10-31)
- **Faltam estados no protótipo:** os estados de carregando e de erro e o diálogo de confirmação destrutiva não foram desenhados. Seguir o padrão do Material 3 e registrar aqui ao implementar.
- **Ícones de produto:** só 11 foram desenhados. Faltam o catálogo inicial (fase 7) e um ícone genérico por categoria.
- **Tema escuro:** foi desenhado só para a lista aberta. As outras telas seguem os tokens da tabela e devem ser conferidas pelo `agent-ux` quando forem implementadas.
