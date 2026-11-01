---
paths:
  - "src/**"
  - "index.html"
---

# UI e acessibilidade (apague este arquivo se o projeto não tem tela)

Confira em toda tela ou componente novo. Padrões, tokens e contrastes medidos: `docs/design-system/MASTER.md`.

- Botão só de ícone com `aria-label`; ícone decorativo com `aria-hidden="true"`.
- Todo campo com `<label>` (ou `aria-label`); `autocomplete` e `type` corretos; nunca bloquear colar.
- `<button>` para ação, `<a>`/`<Link>` para navegação; nunca `div`/`span` com clique.
- Imagem com `alt` (`alt=""` se decorativa) e dimensões (`width`/`height` ou `aspect-*`) para não saltar o layout.
- Contraste: texto ≥ 4,5:1; ícone e borda de campo ≥ 3:1 **nos dois temas**. Estado nunca só pela cor.
- Alvo de toque/clique ≥ 40 px; nada que dependa só de hover.
- Foco visível (`:focus-visible`), nunca `outline: none` sem substituto; sem armadilha de teclado; barras fixas não cobrem o foco.
- Mudança assíncrona em `role="status"`/`role="alert"`; erro inline junto do campo, com o que fazer.
- Ação destrutiva com confirmação inline ou desfazer; nunca imediata.
- Animação só de `transform`/`opacity`, nunca `transition: all`, com `prefers-reduced-motion` respeitado.
- Texto longo com `truncate`/`line-clamp`/`break-words` e `min-w-0` nos filhos de flex; estados vazio, carregando e erro tratados.
- Estado de tela (filtro, página, aba) na URL; lista grande (> 50 itens) paginada ou com `content-visibility: auto`.
- Nunca desligar o zoom (`user-scalable=no`, `maximum-scale=1`).
- Datas e números com `Intl.*` no idioma do usuário; `…` em vez de `...` em textos de carregamento.
