# Cartões de guardião — uma frase por guardião (P28)

Fonte única do texto do cartão. Só o `designer-regras` edita este arquivo; o `dev-gdscript`
copia **exatamente** para `data/cartoes.json`. As regras continuam na `docs/RULES.md` §4 (o
cartão resume; nunca muda regra). Conferido contra a RULES em 2026-12-07.

## 1. Contrato

- Um cartão por guardião de `scripts/data/guardians.gd` (13, inclusive o ET).
- Começa por `<name> + ":"`, com o `name` exato de `guardians.gd` (ex.: `Mula sem Cabeça:`).
- Até **70** caracteres contados por `String.length()` (acentos pré-compostos, NFC; `ª` conta 1).
- Uma frase, termina em `.`, sem emoji. Texto de interface em português do Brasil.

## 2. Os 13 cartões (ordem fixa de PROGRESSAO §5.4; o ET por último)

| id | Cartão | Caracteres |
| --- | --- | --- |
| `caramelo` | Caramelo: late em linha reta; fere e empurra cada invasor 1 casa. | 65 |
| `saci` | Saci: acerta até 2 casas em cada diagonal, inclusive o drone. | 61 |
| `iara` | Iara: afoga quem está no rio limpo e fere quem está colado nela. | 64 |
| `curupira` | Curupira: até 3 pegadas à frente; quem tenta pisar leva 1 e para. | 65 |
| `batatao` | Batatão: bola de fogo fere a linha; na 1ª pedra vira à direita. | 63 |
| `boitata` | Boitatá: queima inteira a trilha colada nele, com dano dobrado. | 63 |
| `cobra` | Cobra Grande: puxa invasores da margem e aperta todos no rio dela. | 66 |
| `boto` | Boto: encanta o invasor mais perto; ele bate em quem está colado. | 65 |
| `galafuz` | Galafuz: fere todo invasor em qualquer rio do mapa, até no sujo. | 64 |
| `mula` | Mula sem Cabeça: investe em linha reta, fere e deixa fogo no chão. | 66 |
| `lobisomem` | Lobisomem: ataca as 8 casas em volta; à noite, dano triplo. | 59 |
| `mae_de_ouro` | Mãe-de-Ouro: até 2 casas em volta, acerta quem tem vida até o Poder. | 68 |
| `et_varginha` | ET de Varginha: pega o invasor mais perto e solta onde você marcar. | 67 |

## 3. O que cada frase deixa de fora (a pré-visualização e a RULES cobrem)

Nenhuma regra muda. Fica de fora do texto, de propósito:

| Guardião | Detalhe omitido (RULES) | Simplificação sugerida para o futuro (não aplicada) |
| --- | --- | --- |
| Caramelo | pedra, guardião e borda param o latido; drone e Tratorzão não andam (4.1, 3.4.1) | — |
| Saci | pedra e borda cortam o raio (4.2) | — |
| Iara | "colado" = ortogonal; rio sujo conta como terra; dano 2× no rio (4.6) | — |
| Curupira | rio não recebe pegada mas conta no limite; pedra, guardião e borda param (4.3) | parar as pegadas no rio, em vez de pular (some a exceção "conta mas não marca") |
| Batatão | só um giro; 2ª pedra, guardião e borda param; fere também o drone (4.4) | tirar a trava de 12 passos da RULES (nunca é atingida, 4.4.3) |
| Boitatá | só trilha **ortogonal** e ligada por trilha; drone não queima (4.5) | — |
| Cobra Grande | Tratorzão não é puxado; destino precisa estar livre; drone fica (4.9) | — |
| Boto | alvo só até 3 casas (Manhattan); empate por leitura; drone nunca (4.7) | mostrar o alvo previsto na pré-visualização (interface, não regra) |
| Galafuz | drone não leva (4.8) | — |
| Mula sem Cabeça | rio não pega fogo; o fogo só fere quem **entra** (1, Queimou) (4.12) | — |
| Lobisomem | drone não leva; "8 casas" é no meio do mapa (borda 5, canto 3) (4.10) | — |
| Mãe-de-Ouro | escudo absorve 1; não olha escudo para decidir; drone não (4.11) | marcar na pré-visualização quem ela finaliza (interface, não regra) |
| ET de Varginha | até 3 casas; Tratorzão fica; Bateu/Tonto/Queimou na soltura (4.13) | — |

## 4. Onde aparece (P28)

- Ao **selecionar** um guardião na mão; ao **tocar** num guardião já posicionado (o toque
  continua fazendo o que faz hoje: girar, reabrir o alvo do ET; casa e direção não mudam por
  causa do cartão); na tela **Guardiões**, uma linha a mais em cada guardião.
- Na tela de jogo o texto vai numa linha própria (`card_label`), sem substituir a linha de
  mensagem: mostra o cartão do último guardião selecionado ou tocado; vazio ao abrir a fase.
- `data/cartoes.json`: `{"format": 1, "cards": {"<id>": "<texto>", ...}}`, as 13 chaves acima.
  Arquivo ausente ou id sem cartão: a interface não mostra nada (sem erro na tela).
