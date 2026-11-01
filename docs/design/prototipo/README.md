# Protótipo das telas (aprovado em 2026-10-31)

Cópia de referência do protótipo feito no canvas de design do Claude. Os padrões que valem para o código estão no design system, em [`docs/design-system/MASTER.md`](../../design-system/MASTER.md).

- **Versão viva, para ver e comentar:** https://claude.ai/artifact/6dvR4vTEmJGG49Sc5BCr24 (privada, da conta do dono do projeto).
- **Versão copiada:** 1793495842-c9d9.

## Como usar esta pasta
- Os arquivos `.dc.html` são o **código-fonte das telas no formato do canvas**. Dependem do `support.js` do editor, que não vem junto. Por isso, abertos direto no navegador, não renderizam igual ao canvas. Leia-os como especificação: textos, cores, tamanhos e ordem dos elementos.
- Para **ver** as telas, use o link acima.
- As imagens que estavam hospedadas no claude.ai foram baixadas para `imagens/`. As telas apontam para elas por caminho relativo.
- `telas/canvas.json` guarda a posição de cada tela no canvas e as notas.

## Telas
| Arquivo | Tela | Interativa no canvas |
|---|---|---|
| `Main.dc.html` | 1. Boas-vindas e login com Google | |
| `Casa.dc.html` | 2. Criar ou entrar numa casa (código ou QR) | |
| `Inicio.dc.html` | 3. Início: listas, faixa de aviso e gasto do mês | |
| `Lista.dc.html` | 4. Lista aberta, por categoria, com preço por kg/L | |
| `Item.dc.html` | 5. Adicionar item com autocompletar e preço por unidade ao vivo | sim |
| `ModoMercado.dc.html` | 6. Modo mercado: marcar, total do carrinho e orçamento restante | sim |
| `Finalizar.dc.html` | 7. Finalizar compra | |
| `Historico.dc.html` | 8. Histórico de preços de um produto | |
| `Orcamento.dc.html` | 9. Orçamento do mês | |
| `Aviso.dc.html` | 10. Avisar ida ao mercado | |
| `Membros.dc.html` | 11. Casa e membros | |
| `Vazia.dc.html` | 12a. Lista vazia | |
| `Escuro.dc.html` | 12b. Tema escuro e sem internet | |
| `AquarelaLista.dc.html` | A1. Lista aberta, tema aquarela (futuro) | |
| `AquarelaItem.dc.html` | A2. Adicionar item, tema aquarela (futuro) | sim |
| `AquarelaMercado.dc.html` | A3. Modo mercado, tema aquarela (futuro) | sim |

## Imagens
- `imagens/icones/`: ícones de produto do tema principal, em SVG. São arroz, café, carne moída, detergente, leite, leite condensado, leite em pó, ovos, pão de forma, queijo e tomate.
- `imagens/aquarela/`: pinturas do tema aquarela, guardado para depois da v1, em PNG. São alho, arroz, azeite, banana, batata, cebola roxa, cenoura, leite, mel, ovos, queijo e tomate.
