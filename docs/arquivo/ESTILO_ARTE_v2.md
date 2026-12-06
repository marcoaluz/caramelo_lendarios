> **ARQUIVADO em 2026-12-05.** Substituído por `docs/ESTILO_ARTE.md` v3.0 (nova direção
> artística, escolha do Marco; ver `docs/DECISOES.md` e `docs/MIGRACAO_ARTE.md`). Os recursos
> aprovados nesta versão (Caramelo base/idle/walk/run, Iara base) continuam válidos até as
> versões v3.0 equivalentes serem aprovadas. Conteúdo abaixo copiado sem alteração.

---

# Guia de estilo de arte — Caramelo e os Lendários

Fonte única da verdade da arte. Todo pedido à Ludo (`art/manifesto.json`) segue este guia.
Quem muda o estilo muda **primeiro aqui**, com registro em `docs/DECISOES.md`.

Versão: 2.0 (2026-12-05) · Ferramenta: Ludo.ai (plano Pro, CLI) · Motor: Godot 4.7, tela 720×1280 em pé.

Mudança da 2.0: estilo da referência do Caramelo escolhida pelo Marco (perfil lateral,
proporção de cartum natural, bandana vermelha). Sai o "chibi" de três-quartos de frente.

---

## 1. Direção de arte em uma frase

**Adesivo de WhatsApp brasileiro**: personagens de cartum com contorno grosso, cores
quentes, formas limpas e expressões claras, desenhados **de perfil**. Engraçado sem ser
bobo, folclórico sem ser assustador, legível num celular básico.

**Imagem de estilo oficial**: `art/referencias/caramelo_ref_idle.png` (quadro 0 da animação
"parado" do Caramelo, 472×406). Toda geração de personagem na Ludo passa essa imagem como
**imagem de estilo** (style image; o nome exato do parâmetro está em `ludo <comando> --help`).
Ela define traço, sombreamento, proporção e enquadramento; o assunto vem do prompt.

Referências de sensação (não de cópia): figurinhas de grupo de família, ilustração de
livro infantil brasileiro, cordel colorido. **Nunca** citar jogo, estúdio, artista ou
personagem existente nos prompts (ver seção 9).

## 2. Regras de forma

| Regra | Valor |
| --- | --- |
| Contorno | Grosso e contínuo, marrom-escuro `#2B1D14` (nunca preto puro), mesma espessura no corpo todo |
| Sombreamento | Cel-shading de 1 tom (luz de cima à esquerda); sem degradê, sem textura |
| Proporção dos personagens | **Cartum natural, não chibi**: cabeça ≈ 25% da altura do personagem; patas/pernas com tamanho real; olhos médios com um ponto de brilho |
| Silhueta | Reconhecível em 64 px preenchida de uma cor só |
| Ponto de vista dos personagens | **Perfil lateral, virado para a direita**, corpo inteiro. Quem tem rosto expressivo (Saci, Curupira, Iara, Mãe-de-Ouro, Batatão, Galafuz, invasores humanos) pode girar só o rosto até ¾ para o jogador; o corpo fica de perfil |
| Linha do chão | Pés (ou base) apoiados numa linha horizontal fixa; seres que flutuam (Galafuz, Batatão, drone) ficam com a base 10% acima dela |
| Espelhamento | Gerar sempre virado para a direita; a esquerda é o mesmo sprite espelhado no Godot (`flip_h`). Nunca gerar versão para a esquerda |
| Ponto de vista do cenário | Tabuleiro e terrenos vistos **de cima** (top-down) |
| Fundo dos sprites | Transparente (PNG com alfa) |
| Texto dentro das imagens | **Proibido**. Todo texto é desenhado pelo Godot |

### 2.1 Direção no tabuleiro (perfil lateral × 4 direções)

Decisão: **um sprite de perfil por personagem + seta na casa**. Sem poses extras de
frente/costas na v1 (custo de crédito ×3 e risco de o personagem mudar entre poses).

| Direção do guardião (RULES 2.5) | Sprite | Indicador |
| --- | --- | --- |
| 1 — direita | normal | seta → |
| 3 — esquerda | espelhado (`flip_h`) | seta ← |
| 0 — cima | normal (virado para a direita) | seta ↑ |
| 2 — baixo | normal (virado para a direita) | seta ↓ |

- A **seta é quem diz a direção**; o sprite só ajuda no eixo horizontal. Ela é desenhada
  pelo Godot (forma simples, amarelo-ipê com contorno marrom-escuro), fica sempre visível
  nos guardiões direcionais (Caramelo, Curupira, Batatão, Mula), no posicionamento e na
  resolução, e não faz parte do sprite.
- Na ação, o efeito (ondas do latido, bola do Batatão, investida da Mula, pegadas) sai na
  direção da seta; o personagem toca a mesma animação de perfil em qualquer direção.
- Guardiões sem direção: sempre virados para a direita.
- **Invasores: sempre virados para a esquerda** (espelhados), o oposto dos guardiões, para
  separar os dois times de longe. Não viram quando empurrados, puxados ou deslizando.
- Regra fixa, sem "lembrar o último lado": mesma direção = mesmo desenho, sempre.
- Se o playtest mostrar que cima/baixo confunde, a primeira tentativa é girar só o efeito
  e a seta, nunca o personagem (cachorro girado 90° não se lê).

## 3. Paleta

| Uso | Cor | Hex |
| --- | --- | --- |
| Caramelo (pelo) | caramelo | `#D4914E` |
| Caramelo (sombra do pelo) | caramelo-escuro | `#B06F3A` |
| Caramelo (focinho, peito, barriga, ponta do rabo) | creme | `#F3D2A2` |
| Bandana do Caramelo (base / sombra) | vermelho-bandana | `#D9342B` / `#A3241F` |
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

As cores do Caramelo foram lidas a olho na referência; o `diretor-arte` confere com
`ludo toolbox image palette art/referencias/caramelo_ref_idle.png` e, se diferirem,
corrige aqui (sem nova decisão: é ajuste fino da mesma cor).

Invasores usam cores "de cidade" que contrastam com a mata: cinza, roxo, rosa-choque,
amarelo-máquina. Guardiões usam cores da natureza e do fogo.

## 4. Tamanhos técnicos

| Tipo | Tamanho do quadro | Observação |
| --- | --- | --- |
| Personagem (guardião, invasor) | Gerar no tamanho da Ludo (≥ 256, de preferência 512) → **quadro final 240×208 px, paisagem** (≈ proporção 472×406 da referência) | Personagem centrado na horizontal, ocupando até 95% da largura; linha do chão a 8 px da base; pivô nos pés. Exibido a ~96×83 px na casa de ~100 px do tabuleiro 6×6 |
| Animação | **8 a 12 quadros** por animação (nunca 36), todos 240×208 | Laços (parado) voltam à pose do 1º quadro sem "pulo". Referências com mais quadros são reduzidas com `ludo toolbox sprite frames --drop` |
| Quadros e duração | parado 12 quadros a 8 fps (1,5 s, laço); ação 8 a 12 fps (0,7 s); comemoração 10 a 10 fps (1 s); assustado/derrota 8 a 10 fps (0,8 s) | Cobrança por segundo: manter curto |
| Mesma escala | Todas as animações de um personagem passam por `ludo toolbox sprite pack` (mesmo tamanho e linha do chão) | O personagem não pode "pular" ao trocar de animação |
| Tile de terreno | 256×256, top-down, **sem bordas desenhadas** | Precisa repetir lado a lado sem emenda |
| Efeito | 256×256, 6 a 12 quadros | Fundo transparente |
| Ícone de UI | 128×128 | Forma simples, contorno grosso |
| Botão | 512×192 (9-slice) | Cantos arredondados; centro liso para esticar |
| Painel / janela | 512×512 (9-slice) | Borda decorada, centro liso |
| Fundo de tela | 1080×1920 em pé | Escala para 720×1280 |

Formato de saída: PNG com transparência (`--image-format png`). Folhas de sprites com
`--engine godot` (gera o `SpriteFrames` do Godot 4).

## 5. Elenco: guardiões

Descrições fixas. O prompt de cada sprite base copia esta descrição. Todos herdam o estilo
da seção 2 (perfil lateral virado para a direita, cartum natural, não chibi).

| Id | Guardião | Descrição visual fixa |
| --- | --- | --- |
| `caramelo` | Caramelo | Vira-lata caramelo de porte médio, de perfil virado para a direita. **As duas orelhas caídas e macias**, que **levantam em alerta** (ação, susto). Focinho, peito, barriga e ponta do rabo creme; focinho preto-amarronzado. **Bandana vermelha** amarrada no pescoço, com a ponta caindo sobre o peito. Rabo levantado numa curva suave (não enrolado). Boca fechada num sorriso; **sem língua de fora** (nem na comemoração). Idle: pisca e balança as orelhas. O herói: corajoso, leal, meio atrapalhado |
| `saci` | Saci | Menino negro de uma perna só, de perfil pulando para a direita, gorro vermelho pontudo, bermuda, sorriso travesso (rosto pode girar ¾), envolto num redemoinho de folhas. Sem cachimbo (público infantil) |
| `curupira` | Curupira | Menino da mata de cabelo vermelho flamejante, de perfil virado para a direita, **pés virados para trás bem visíveis** (o perfil favorece: dedos apontando para a esquerda), pele morena, tanga de folhas, olhar esperto |
| `batatao` | Batatão | Bola de fogo em forma de batata, flutuando, rosto risonho voltado para a direita, chamas laranja e amarelas puxadas para trás (esquerda) como em movimento, pequenas brasas saltando |
| `boitata` | Boitatá | Cobra de fogo de perfil, cabeça erguida à direita, olhos enormes e brilhantes, corpo de chamas em ondas atrás dela, expressão protetora |
| `iara` | Iara | Sereia indígena sentada de perfil virada para a direita, cabelos pretos longos com flores, cauda verde-esmeralda, colar de sementes; doce e firme (rosto pode girar ¾). Visual infantil, sem sensualização |
| `boto` | Boto | Boto-cor-de-rosa de perfil, saltando para a direita, sorridente, com chapéu branco de aba; charmoso e brincalhão |
| `galafuz` | Galafuz | Chama azul-ciano em forma de gota, flutuando sobre a água, olhos de luz voltados para a direita, ponta da chama puxada para trás |
| `cobra_grande` | Cobra Grande | Sucuri enorme verde-escura com manchas, de perfil, cabeça à direita com olhos amarelos, parte do corpo saindo da água em ondas |
| `mula` | Mula sem Cabeça | Mula marrom de perfil em galope para a direita, chama no lugar da cabeça, ferraduras faiscando. Cartum, nunca macabro |
| `lobisomem` | Lobisomem | Lobo peludo cinza-azulado em pé, de perfil virado para a direita, orelhas grandes, olhar mais desajeitado que assustador, calça rasgada |
| `mae_de_ouro` | Mãe-de-Ouro | Mulher de luz dourada de perfil virada para a direita (rosto pode girar ¾), cabelo de fogo dourado esvoaçando para trás, vestido brilhante, cercada de pepitas flutuando |
| `et_varginha` | ET de Varginha | Criaturinha de perfil virada para a direita, pele marrom-oleosa, olhos vermelhos grandes, três calombos na cabeça, curiosa e simpática (temporada) |

## 6. Elenco: invasores

Gerados virados para a direita como todos; no tabuleiro aparecem **espelhados, virados
para a esquerda** (seção 2.1).

| Id | Invasor | Descrição visual fixa |
| --- | --- | --- |
| `lenhador` | Lenhador Lenhoso | Homem barbudo de perfil, camisa xadrez vermelha, boné, motosserra de brinquedo exagerada à frente, cara de "foi mal" (rosto pode girar ¾) |
| `grileiro` | Grileiro de Terno | Homem de perfil, terno cinza apertado, bigode fino, pasta de documentos, mapa enrolado debaixo do braço, sorriso falso |
| `turista` | Turista do Pau de Selfie | Turista de perfil, camisa florida, pochete, protetor solar branco no nariz, chinelo, pau de selfie erguido à frente |
| `trator` | Tratorzão do Desmate | Trator amarelo-máquina visto de lado, farol dianteiro de olho bravo, grade de dentes na frente, fumaça preta saindo do escapamento |
| `garimpeiro` | Garimpeiro de Draga | Homem de capacete amarelo e macacão enlameado, de perfil, montado numa mini-draga barulhenta que solta lama |
| `drone` | Caçador de Drone | Drone preto de quatro hélices visto de lado, voando, câmera-olho vermelha na frente, expressão maligna |
| `influencer` | Influencer do Mato | Jovem de perfil, óculos escuros, roupa neon, ring light nas costas, celular na mão gravando, pose de selfie (rosto pode girar ¾) |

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

O cenário continua top-down; os personagens de perfil ficam "em pé" sobre a casa, com a
linha do chão perto da base dela (a sombra oval no chão, se houver, é desenhada pelo Godot).

## 8. Interface (UI)

- **Botões**: "massinha" arredondada, borda marrom-escura grossa, sombra sólida embaixo
  (sem desfoque), estado pressionado = sombra some e o botão desce 4 px.
- **Painéis**: papel creme com borda de madeira clara e cantos com folhinhas.
- **Ícones**: mesma linguagem dos personagens, contorno grosso, 1 cor principal.
- **Telas**: montadas no Godot a partir das peças. Imagens de "tela inteira" geradas na
  Ludo servem **só como referência visual** (pasta `art/referencias/`), nunca vão para o jogo.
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

A Ludo entende melhor inglês. Todo prompt começa com um prefixo de estilo e depois
descreve o assunto. Personagens também levam a imagem de estilo da seção 1.

**Personagens** (guardiões, invasores, chefes):

```
flat 2D cartoon sticker style, thick continuous dark brown outline, one-tone cel shading,
warm natural colors, clean simple shapes, natural cartoon proportions with head about one
quarter of body height (not chibi), friendly expressive eyes with a small highlight,
full body in side profile view facing right, feet on a flat ground line,
clean transparent background, no text, game asset
```

**Tiles de terreno** (sem a parte de personagem):

```
flat 2D cartoon sticker style, thick continuous dark brown outline, one-tone cel shading,
warm natural colors, clean simple shapes, top-down view, seamless tileable texture,
fills the whole square, no border, no text, game asset
```

**Efeitos, ícones e peças de UI**: o começo comum (até `clean simple shapes`) seguido de
`clean transparent background, no text, game asset`.

Animações (`sprite animate`): o `motion_prompt` termina com
`side view facing right, feet stay on the same ground line` e, nos laços,
`seamless loop back to the first pose`.

## 11. Aprovação

Nenhum sprite entra em `assets/` sem aprovação do Marco. O agente `diretor-arte` filtra
o que está claramente errado; a decisão final de "ficou bom" é humana.
