---
name: verify
description: Validação média de Lista da Casa — roda lint/tipos e testes nas pastas de código afetadas, com saída truncada. Use após mudanças médias (poucos arquivos, sem fluxo/tela/migração nova), quando pedirem "verifica", "roda os testes", "/verify". Mudança grande vai para o agent-qa.
---

# Verify — check + testes

TODO: ajuste os comandos ao projeto (os de `check` e `test` estão no `CLAUDE.md`).

`$ARGUMENTS` pode limitar a uma pasta. Sem argumento, use as pastas com mudança (`git status --short`).

Para cada pasta afetada, em sequência e num subshell (o `cd` não persiste):

```bash
(cd <pasta> && npm run check 2>&1 | tail -30 && npm test 2>&1 | tail -30)
```

- Erro de formatação em arquivo tocado: corrija a formatação e rode de novo; erro de lint de verdade, corrija o código.
- Teste falhou: rode só ele e diga se é defeito no código ou teste desatualizado por mudança intencional. Nunca use `skip`/`todo` para passar.

## Relatório
```
VERIFY
<pasta>: check PASS|FAIL · testes <n> passaram | <n> falharam (<nomes>)
```
