# 0005 — Dinheiro em centavos inteiros

**Status:** aceita (2026-11-01)

## Contexto
O app soma preços, calcula preço por kg ou litro, compara compras e controla orçamento. Números de ponto flutuante (`double`) erram em contas simples (0,1 + 0,2 = 0,30000000000000004), e o erro aparece na tela ou numa comparação de "mais caro". A seção 3 de `docs/plano-v1.md` define a conversão para a unidade base.

## Decisão
- **Todo valor em dinheiro é um `int` em centavos**, no código e no Firestore, em campos terminados em `Centavos` (por exemplo `precoCentavos`, `totalCentavos`, `orcamentoMensalCentavos`). R$ 10,00 é 1000.
- **Arredondar só na exibição**, com formatação pt-BR (`R$ 10,00`) pelo pacote `intl`.
- **Preço por unidade base** numa função pura do `domain`: `pricePerBaseUnit(priceCents, quantity, unit)`. Unidades: kg (1), g (÷ 1000 → kg), L (1), ml (÷ 1000 → L), un e pacote (1), dúzia (12 un). O resultado é em centavos por kg, L ou un, arredondado para o centavo mais próximo.
- **Unidades incompatíveis não se comparam** (kg contra un): o app mostra "sem comparação".
- Os exemplos da seção 3 do plano viram testes unitários: Arroz 5 kg por R$ 10,00 → R$ 2,00/kg; Café 500 g por R$ 18,00 → R$ 36,00/kg; Leite 1 L por R$ 5,49 → R$ 5,49/L; Detergente 500 ml por R$ 2,50 → R$ 5,00/L; Ovos 1 dúzia por R$ 12,00 → R$ 1,00/un.

## Consequências
- A entrada de preço converte o texto digitado ("10,5") para centavos com cuidado: vírgula decimal e sem `double.parse` no caminho.
- Percentuais (variação de preço, 80% do orçamento) são calculados com inteiros ou arredondados só no fim.
- A quantidade pode ser decimal (0,5 kg). Se isso trouxer erro de arredondamento, guardar a quantidade em gramas ou ml inteiros e registrar num ADR novo.
