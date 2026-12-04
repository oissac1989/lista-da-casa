---
name: verify
description: Validação média de Lista da Casa — roda formatação, dart analyze e flutter test com saída truncada. Use após mudanças médias (poucos arquivos, sem fluxo/tela/migração nova), quando pedirem "verifica", "roda os testes", "/verify". Mudança grande vai para o agent-qa.
---

# Verify — check + testes (Flutter)

Projeto único na raiz (sem subpastas com pubspec próprio). `$ARGUMENTS` pode limitar os testes a uma pasta ou arquivo de `test/` (ex.: `test/domain`). Sem argumento, roda tudo.

Na raiz do projeto, em sequência:

```bash
dart format --output=none --set-exit-if-changed . 2>&1 | tail -15
dart analyze --fatal-infos 2>&1 | tail -30
flutter test --reporter=failures-only $ARGUMENTS 2>&1 | tail -40
```

- Formatação reprovada: rode `dart format .`, confira o diff e repita.
- Problema do `dart analyze` (inclusive `info`): corrija o código; `// ignore:` só com motivo escrito na mesma linha.
- Teste falhou: rode só ele (`flutter test <arquivo> --plain-name "<nome>"`) e diga se é defeito no código ou teste desatualizado por mudança intencional. Nunca use `skip` para passar.
- Testes das Security Rules (a partir da fase 3) rodam no Emulator Suite; se a mudança tocou `firestore.rules`, rode `npm run emulator` em `firestore-tests/`.

## Relatório
```
VERIFY
format PASS|FAIL · analyze PASS|FAIL (<n> problemas) · testes <n> passaram | <n> falharam (<nomes>)
```
