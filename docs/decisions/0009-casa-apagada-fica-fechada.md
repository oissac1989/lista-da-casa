# 0009 — Casa apagada fica fechada, sem ser removida do banco

**Status:** aceita (2026-12-04). Substitui, no ADR 0008, a parte "dono sozinho apaga a casa".

## Contexto
Apagar um documento no Firestore não apaga as subcoleções dele. Com o documento `households/{casaId}` removido, quem conhecia o id podia criar outra casa com o mesmo id e ler o que tivesse sobrado (listas e itens, a partir da fase 4). Sem Cloud Functions (ADR 0003), a limpeza no servidor não é uma opção agora.

## Decisão
- **O app nunca apaga `households/{casaId}`** (`allow delete: if false`) — o id continua ocupado e não pode ser recriado.
- **Dono sozinho que sai "fecha" a casa:** `membros` e `perfis` ficam vazios e o `convite` é removido — sem membro, ninguém lê nem altera a casa, nem as subcoleções, que conferem a casa pai.
- **Para a pessoa nada muda:** a tela continua dizendo que a casa é apagada, e ela some da consulta "minha casa".

## Consequências
- Um código de convite antigo ainda devolve o id da casa fechada a quem está logado, sem dar acesso a ela.
- Um app anterior à v0.3.1 ainda tenta apagar o documento e recebe erro: atualizar os celulares junto com a publicação das regras.
- O documento fechado (nome, `donoUid` e data de criação) e as subcoleções ficam no banco, inacessíveis pelo app. Uma limpeza de verdade pode ser feita quando houver Cloud Functions (fase 11).
- Regras de subcoleções devem liberar acesso só a quem está em `membros` da casa pai, nunca só pelo `donoUid`, que continua gravado na casa fechada.
