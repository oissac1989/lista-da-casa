# 0004 — Offline primeiro e custo zero

**Status:** aceita (2026-11-01)

## Contexto
O uso principal é dentro do mercado, onde o sinal costuma ser ruim. Se o app travar esperando a rede, a família volta para o papel. Além disso, o app é de uma família e deve caber na cota grátis do Firebase (50 mil leituras e 20 mil escritas por dia no Firestore). Como na Videoteca, esse requisito não funcional vira regra explícita.

## Decisão
- **O app abre e funciona sem rede.** Toda leitura vem do cache local do Firestore; toda escrita vai para o cache e para a fila de pendentes, e sincroniza quando o sinal volta.
- **Conflito:** a última escrita vence. Numa lista de compras isso quase nunca causa problema; o comportamento é conferido na fase 6.
- **Sem jargão para o usuário:** "Aguardando internet", nunca "sincronização pendente".
- **Custo zero na prática:** listeners em tempo real só nas telas abertas, consultas com limite, nada de polling (consultar de tempos em tempos), totais calculados no app quando possível. Toda tela nova considera quantas leituras gera.
- Nada que dependa de rede no caminho de abrir o app: sem tela de "carregando" bloqueando quando há cache.

## Consequências
- As telas mostram primeiro o dado do cache e se atualizam depois; o código trata o estado "ainda não sincronizado".
- O roteiro do modo avião (fase 6) é critério de aceite.
- Funções que precisam do servidor (entrar numa casa por convite, aviso por push) mostram um aviso claro quando estão sem rede.
- Reavaliar se o uso passar de 50% da cota diária no console.
