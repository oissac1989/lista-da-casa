# 0008 — Casa, convite e permissões

**Status:** aceita (2026-12-03)

## Contexto
O plano Spark não tem Cloud Functions (ADR 0003), então quem decide se alguém entra numa casa são as Security Rules. O ROADMAP (observações de 2026-11-04) pedia definir antes de implementar: como se entra, quem convida e remove, como o convite expira e como manter os dados consistentes.

## Decisão
- **Um documento só por casa**, `households/{casaId}`: `nome`, `donoUid`, `membros[]` (uids), `perfis{uid: nome, entrouEm}`, `convite{codigo, expiraEm}` e `criadoEm` — entrar e sair é uma escrita atômica.
- **Sem `users/{uid}.casas[]`** (muda o rascunho do plano): "minha casa" é a consulta `membros array-contains uid` — não há segunda cópia para ficar desatualizada, e o dono não conseguiria gravar no documento de quem removeu. `users` continua bloqueada até a fase 11 (tokens de notificação).
- **Convite:** código de 8 caracteres sem letras parecidas (31⁸ ≈ 8,5×10¹¹) — adivinhar por tentativa não compensa. Um convite ativo por casa, válido por 7 dias (a regra aceita até 8, por causa de relógio adiantado).
- **`invites/{codigo}` só aponta para a casa** (`casaId`): qualquer pessoa logada pode ler um código exato, ninguém pode listar. Quem vale é o `convite` gravado na casa, então trocar ou apagar o campo revoga na hora.
- **Ponteiro nunca é apagado nem reescrito** — um código cancelado que voltasse a ficar livre poderia ser apropriado por outra casa, e quem ainda o tinha entraria na casa errada.
- **A prova de que a pessoa tem o código vai dentro do perfil novo** (`perfis.{uid}.convite`) — um campo solto na casa continuaria preenchido e deixaria o próximo entrar sem saber o código.
- **Todos convidam; só o dono remove** — a família não depende de uma pessoa para chamar alguém, e ninguém expulsa o dono.
- **Remover alguém cancela o convite** (a regra exige) — senão a pessoa removida voltaria com o código que já viu.
- **Dono com outros membros passa a posse ao sair; dono sozinho apaga a casa** — nenhuma casa fica sem responsável.
- **Entrar, sair, remover e convidar usam transação** — transação falha sem internet em vez de ficar na fila e ser aplicada depois que a pessoa já viu o erro. Criar casa funciona offline (ADR 0004).
- Limite de 20 membros por casa — barra abuso com um código vazado.
- **QR code com o próprio código** (`qr_flutter` para mostrar, `mobile_scanner` para ler, pede câmera); **sem link** nesta fase — App Links exigem domínio verificado.

## Offline, por tela
| Tela | Sem internet |
|---|---|
| Abrir o app sem casa no cache (primeira vez, ou quem não tem casa) | Fica em "Procurando sua casa…", avisando que precisa de internet |
| Sem casa, rede cai com a tela "Sua casa" aberta | Continua na tela; entrar mostra "Sem internet…" |
| Casa já aberta antes | Abre do cache, com membros e convite |
| Criar casa (com a tela já aberta) | Funciona e sincroniza depois; se o servidor recusar, a casa some e aparece um aviso |
| Entrar, sair, remover, gerar ou cancelar convite | Mensagem "Sem internet…"; nada fica na fila |

## Consequências
- Subcoleções das próximas fases (listas, itens) conferem a casa com `get()` nas regras, o que conta como uma leitura por requisição.
- Apagar a casa não apaga subcoleções: a partir da fase 4, decidir a limpeza (elas ficam inacessíveis).
- O app mostra uma casa por pessoa; o modelo permite mais de uma.
- Ponteiros de convite antigos ficam no banco para sempre (um documento mínimo por convite gerado).
- Na fase 4, antes de criar subcoleções: o id de uma casa apagada pode ser recriado por quem o conhece, e passaria a ler o que sobrou nela.
