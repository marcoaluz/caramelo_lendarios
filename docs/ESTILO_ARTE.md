# Guia de estilo de arte — Caramelo e os Lendários

Fonte única da verdade da arte. Todo pedido à Ludo (`art/manifesto.json`) segue este guia.
Quem muda o estilo muda **primeiro aqui**, com registro em `docs/DECISOES.md`.

Versão: 1.0 (2026-12-04) · Ferramenta: Ludo.ai (plano Pro, CLI) · Motor: Godot 4.7, tela 720×1280 em pé.

---

## 1. Direção de arte em uma frase

**Adesivo de WhatsApp brasileiro**: personagens de cartum com contorno grosso, cores
vivas, formas simples e expressões exageradas. Engraçado sem ser bobo, folclórico sem
ser assustador, legível num celular básico.

Referências de sensação (não de cópia): figurinhas de grupo de família, ilustração de
livro infantil brasileiro, cordel colorido. **Nunca** citar jogo, estúdio, artista ou
personagem existente nos prompts (ver seção 9).

## 2. Regras de forma

| Regra | Valor |
| --- | --- |
| Contorno | Grosso e contínuo, marrom-escuro `#2B1D14` (nunca preto puro) |
| Sombreamento | Cel-shading de 1 tom (luz de cima à esquerda); sem degradê, sem textura |
| Proporção dos personagens | "Chibi": cabeça ≈ 40% da altura; olhos grandes e expressivos |
| Silhueta | Reconhecível em 64 px preenchida de uma cor só |
| Ponto de vista dos personagens | Três-quartos de frente, levemente de cima (combina com o tabuleiro) |
| Ponto de vista do cenário | Tabuleiro e terrenos vistos **de cima** (top-down) |
| Fundo dos sprites | Transparente (PNG com alfa) |
| Texto dentro das imagens | **Proibido**. Todo texto é desenhado pelo Godot |

## 3. Paleta

| Uso | Cor | Hex |
| --- | --- | --- |
| Caramelo (pelo) | caramelo | `#D9893B` |
| Caramelo (claro / barriga) | creme | `#F6E3C4` |
| Contorno e texto | marrom-escuro | `#2B1D14` |
| Mata (base / destaque) | verde | `#3E9B4F` / `#7CC96A` |
| Rio (base / brilho) | azul | `#2E86C1` / `#8FD3F7` |
| Rio sujo | lama | `#8A6E4B` |
| Pedra | cinza quente | `#8E8A84` / `#B9B4AC` |
| Trilha | terra | `#C9A66B` |
| Fogo | laranja / amarelo | `#FF6B1A` / `#FFC23A` |
| Fogo azul (Galafuz) | ciano | `#4FD8FF` |
| Noite | azul-noite | `#1E2A4A` |
| UI primária (botão principal) | amarelo-ipê | `#FFC83D` |
| UI secundária | verde-folha | `#3E9B4F` |
| UI perigo / derrota | vermelho-urucum | `#E5483B` |
| UI fundo de painel | creme | `#FFF4DE` |

Invasores usam cores "de cidade" que contrastam com a mata: cinza, roxo, rosa-choque,
amarelo-máquina. Guardiões usam cores da natureza e do fogo.

## 4. Tamanhos técnicos

| Tipo | Tamanho do quadro | Observação |
| --- | --- | --- |
| Personagem (guardião, invasor) | 256×256 gerado → exibido a ~100 px | Gerar grande e reduzir no Godot |
| Animação | quadros de 256×256, 8 a 16 quadros | Laços (parado) sem "pulo" entre o último e o primeiro quadro |
| Duração das animações | parado 1–2 s em laço; ação 0,6–1 s; derrota 0,8 s | Cobrança por segundo: manter curto |
| Tile de terreno | 256×256, top-down, **sem bordas desenhadas** | Precisa repetir lado a lado sem emenda |
| Efeito | 256×256, 6 a 12 quadros | Fundo transparente |
| Ícone de UI | 128×128 | Forma simples, contorno grosso |
| Botão | 512×192 (9-slice) | Cantos arredondados; centro liso para esticar |
| Painel / janela | 512×512 (9-slice) | Borda decorada, centro liso |
| Fundo de tela | 1080×1920 em pé | Escala para 720×1280 |

Formato de saída: PNG com transparência (`--image-format png`). Folhas de sprites com
`--engine godot` (gera o `SpriteFrames` do Godot 4).

## 5. Elenco: guardiões

Descrições fixas. O prompt de cada sprite base copia esta descrição.

| Id | Guardião | Descrição visual fixa |
| --- | --- | --- |
| `caramelo` | Caramelo | Vira-lata caramelo de porte médio, orelha esquerda em pé e direita dobrada, rabo enrolado, barriga e focinho creme, bandana verde no pescoço, sorriso de língua de fora. O herói: corajoso, leal, meio atrapalhado |
| `saci` | Saci | Menino negro de uma perna só, gorro vermelho pontudo, bermuda, sorriso travesso, envolto num redemoinho de folhas. Sem cachimbo (público infantil) |
| `curupira` | Curupira | Menino da mata de cabelo vermelho flamejante, pés virados para trás bem visíveis, pele morena, tanga de folhas, olhar esperto |
| `batatao` | Batatão | Bola de fogo em forma de batata, rosto risonho, chamas laranja e amarelas em volta, pequenas brasas saltando |
| `boitata` | Boitatá | Cobra de fogo com olhos enormes e brilhantes, corpo de chamas em espiral, expressão protetora |
| `iara` | Iara | Sereia indígena de cabelos pretos longos com flores, cauda verde-esmeralda, colar de sementes; doce e firme. Visual infantil, sem sensualização |
| `boto` | Boto | Boto-cor-de-rosa sorridente com chapéu branco de aba, charmoso e brincalhão |
| `galafuz` | Galafuz | Chama azul-ciano flutuante sobre a água, olhos de luz, forma de gota que dança |
| `cobra_grande` | Cobra Grande | Sucuri enorme verde-escura com manchas, olhos amarelos, parte do corpo saindo da água em espiral |
| `mula` | Mula sem Cabeça | Mula marrom de galope com uma chama no lugar da cabeça, ferraduras faiscando. Cartum, nunca macabro |
| `lobisomem` | Lobisomem | Lobo peludo cinza-azulado em pé, orelhas grandes, olhar mais desajeitado que assustador, calça rasgada |
| `mae_de_ouro` | Mãe-de-Ouro | Mulher de luz dourada com cabelo de fogo dourado, vestido brilhante, cercada de pepitas flutuando |
| `et_varginha` | ET de Varginha | Criaturinha de pele marrom-oleosa, olhos vermelhos enormes, três calombos na cabeça, curiosa e fofa (temporada) |

## 6. Elenco: invasores

| Id | Invasor | Descrição visual fixa |
| --- | --- | --- |
| `lenhador` | Lenhador Lenhoso | Homem barbudo de camisa xadrez vermelha, boné, motosserra de brinquedo exagerada, cara de "foi mal" |
| `grileiro` | Grileiro de Terno | Homem de terno cinza apertado, bigode fino, pasta de documentos, mapa enrolado debaixo do braço, sorriso falso |
| `turista` | Turista do Pau de Selfie | Turista de camisa florida, pochete, protetor solar branco no nariz, chinelo, pau de selfie sempre erguido |
| `trator` | Tratorzão do Desmate | Trator amarelo-máquina com faróis de olhos bravos e grade de dentes, fumaça preta |
| `garimpeiro` | Garimpeiro de Draga | Homem de capacete amarelo e macacão enlameado, montado numa mini-draga barulhenta que solta lama |
| `drone` | Caçador de Drone | Drone preto de quatro hélices com câmera-olho vermelha e expressão maligna, sempre voando |
| `influencer` | Influencer do Mato | Jovem de óculos escuros, roupa neon, ring light nas costas, celular na mão gravando, pose de selfie |

Chefes (P21, mais tarde): Tratorzão Rei do Desmate, Draga Monstra, Coronel Bigodão da Cerca.

## 7. Cenário

| Elemento | Direção |
| --- | --- |
| Mata | Grama densa com folhinhas e florzinhas, 3 variações para não repetir |
| Rio | Água azul com ondinhas brancas, 3 variações |
| Rio sujo | Mesma água em tom de lama, com manchas de óleo e bolhas |
| Pedra | Rocha arredondada e fofinha, ocupa a casa inteira, 3 variações |
| Trilha | Terra batida com marcas de pé e gravetos |
| Moldura do tabuleiro | Cerca de madeira e cipós com folhas, cantos com flores |
| Fundo Capítulo 1 (A Mata) | Floresta densa vista de cima, raios de sol |
| Fundo Capítulo 2 (O Rio) | Margem de rio amazônico, vitórias-régias |
| Fundo Capítulo 3 (O Interior) | Roça com cerca, ipês amarelos; versão dia e versão noite com lua cheia |

## 8. Interface (UI)

- **Botões**: "massinha" arredondada, borda marrom-escura grossa, sombra sólida embaixo
  (sem desfoque), estado pressionado = sombra some e o botão desce 4 px.
- **Painéis**: papel creme com borda de madeira clara e cantos com folhinhas.
- **Ícones**: mesma linguagem dos personagens, contorno grosso, 1 cor principal.
- **Telas**: montadas no Godot a partir das peças. Imagens de "tela inteira" geradas na
  Ludo servem **só como referência visual** (pasta `art/referencia/`), nunca vão para o jogo.
- **Fonte** (escolha fora da Ludo): arredondada e gorda, livre para uso comercial
  (sugestões: Baloo 2, Fredoka). Sempre com contorno marrom-escuro nos títulos.

## 9. Proibido nos prompts

1. "No estilo de" qualquer jogo, estúdio, artista, marca ou personagem existente.
2. Nomes de marcas reais (celulares, tratores, redes sociais), logotipos e bandeiras.
3. Pessoas reais ou parecidas com pessoas reais.
4. Texto, letras ou números dentro da imagem.
5. Sangue, violência gráfica, armas reais, cigarro, bebida ou qualquer conteúdo adulto.
6. Estereótipos ofensivos: Saci, Iara, Curupira e demais lendas são retratados com
   respeito e carinho, como heróis.

## 10. Prefixo de estilo dos prompts

A Ludo entende melhor inglês. Todo prompt começa com o **prefixo de estilo** abaixo e
depois descreve o assunto:

```
flat 2D cartoon sticker style, thick continuous dark brown outline, one-tone cel shading,
vibrant warm Brazilian colors, simple rounded shapes, cute chibi proportions, expressive
big eyes, clean transparent background, no text, game asset
```

Para tiles de terreno, o prefixo troca o final por:

```
..., top-down view, seamless tileable texture, fills the whole square, no border, no text
```

## 11. Aprovação

Nenhum sprite entra em `assets/` sem aprovação do Marco. O agente `diretor-arte` filtra
o que está claramente errado; a decisão final de "ficou bom" é humana.
