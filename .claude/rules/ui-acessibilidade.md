---
paths:
  - "lib/presentation/**"
---

# UI e acessibilidade (Flutter)

Confira em toda tela ou widget novo. Padrões, tokens e contrastes medidos: `docs/design-system/MASTER.md`.

- `IconButton` sempre com `tooltip` (vira o rótulo do leitor de tela); ícone decorativo sem rótulo ou dentro de `ExcludeSemantics`; widget clicável customizado com `Semantics(button: true, label: …)`.
- Campo com `labelText` (ou `Semantics(label:)`), `keyboardType` e `textInputAction` corretos; preço com teclado numérico e vírgula decimal; nunca bloquear colar.
- Ação em botão de verdade (`FilledButton`, `TextButton`, `IconButton`, `InkWell` com `Semantics`); nunca `GestureDetector` sem semântica.
- Imagem com `semanticLabel` (ou `excludeFromSemantics: true` se decorativa) e tamanho fixo, para não saltar o layout.
- Cores só do tema (`Theme.of(context).colorScheme`), nunca `Color(0x…)` solto na tela. Contraste: texto ≥ 4,5:1; ícone e borda de campo ≥ 3:1 **nos dois temas** (teste em `test/presentation/theme/contrast_test.dart`). Estado nunca só pela cor (riscado, ícone, texto).
- Alvo de toque ≥ 48 × 48 dp; nada que dependa de toque longo sem alternativa.
- Teste de widget de tela nova passa em `androidTapTargetGuideline`, `labeledTapTargetGuideline` e `textContrastGuideline`, no tema claro e no escuro.
- Texto que cresce: funcionar com fonte do sistema em 200% (`textScaler`), sem corte; textos longos com `overflow: TextOverflow.ellipsis` + `maxLines`, ou quebra.
- Mudança assíncrona anunciada (`Semantics(liveRegion: true)` ou `SnackBar`); erro junto do campo (`errorText`), dizendo o que fazer.
- Ação destrutiva com diálogo de confirmação ou "Desfazer" no `SnackBar`; nunca imediata.
- Animação só de transformação/opacidade (`AnimatedOpacity`, `SlideTransition`), respeitando `MediaQuery.disableAnimationsOf(context)`.
- Estados vazio, carregando e erro tratados (`AsyncValue.when`); lista grande com `ListView.builder`.
- Toda tela abre sem rede (ADR 0004): nunca esperar a rede para desenhar.
- Datas e números com `intl` em pt-BR; dinheiro em centavos, formatado só na exibição (ADR 0005); `…` em vez de `...` em textos de carregamento.
- Sem jargão: "Aguardando internet", não "sincronização pendente".
