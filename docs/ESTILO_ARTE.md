# Guia de estilo de arte — Caramelo e os Lendários

Fonte única da verdade da arte. Todo pedido à Ludo (`art/manifesto.json`) segue este guia.
Quem muda o estilo muda **primeiro aqui**, com registro em `docs/DECISOES.md`.

Versão: **3.0** (2026-12-05) · Ferramenta: Ludo.ai (plano Pro, CLI) · Motor: Godot 4.7, tela base
720×1280 em pé (testada também em 1080×2400).

Mudança da 3.0: nova direção artística para **todo o jogo**, escolha do Marco. Sai o
"adesivo de cartum" de contorno grosso e cor chapada; entra a **animação 2D tradicional
desenhada à mão**, acolhedora, fantástica e artesanal. A v2.0 está arquivada em
`docs/arquivo/ESTILO_ARTE_v2.md`. O plano de troca dos recursos está em
`docs/MIGRACAO_ARTE.md`. **Migração não destrutiva**: o que foi aprovado na v2.0 fica como
está até a versão v3.0 equivalente ser aprovada (seção 13.4).

**Regra do Marco (vale para toda arte do jogo, acima das demais):** toda arte do jogo
lembra o estilo dos filmes do Studio Ghibli: animação japonesa pintada à mão, cenários em
aquarela com luz suave e quente, personagens expressivos e acolhedores, natureza viva. É
**inspiração de atmosfera e acabamento**; nunca copiar personagem, cena ou design de nenhum
filme. Esta referência vive **só neste guia**: o nome do estúdio e dos filmes **não entra em
nenhum prompt** (seção 9, item 1); nos prompts a atmosfera é descrita por características
(seção 10).

Ficam iguais à v2.0: perfil lateral virado para a direita (2.1), cenário top-down, seta
desenhada pelo Godot, invasores espelhados para a esquerda, sem texto nas imagens,
proibições (seção 9).

---

## 1. Direção de arte em uma frase

**Um filme de animação 2D pintado à mão sobre o folclore brasileiro**: personagens com
traço orgânico e expressões marcantes, cenários de floresta profundos pintados em guache e
aquarela, luz de sol difusa atravessando a mata. Acolhedor, fantástico e artesanal;
folclórico sem ser assustador; legível num celular básico.

Pilares (nesta ordem, quando um brigar com o outro):

1. **Legível no tabuleiro** (a 96 px, num celular de entrada, sob sol).
2. **Identidade original**: nada copiado de obra existente; o Caramelo continua o Caramelo.
3. **Feito à mão**: linha orgânica, textura de tinta, luz atmosférica.
4. **Brasileiro**: mata, rio, roça e vilarejo daqui; lendas com respeito e carinho.

Evitar: cartum genérico, vetor chapado, adesivo, pixel art, 3D ou "cel-shading 3D",
traço infantil simplificado demais, olhos gigantes, brilho plástico, degradê de computador.

**Imagens de estilo** (style image da Ludo; nome do parâmetro em `ludo <comando> --help`):

| Uso | Arquivo | Estado |
| --- | --- | --- |
| Personagens | `art/referencias/estilo_v3_personagem.png` (Caramelo v3 em pose neutra) | **A gerar na onda 0** e aprovar pelo Marco |
| Cenários e tiles | `art/referencias/estilo_v3_cenario.png` (cenário-chave da Mata) | **A gerar na onda 0** |
| Interface | `art/referencias/estilo_v3_ui.png` (tela de jogo de referência) | **A gerar na onda 0** |
| Identidade do Caramelo | `art/referencias/caramelo_ref_idle.png` (arte original do Marco) | Fica: define **quem** é o Caramelo, não mais o traço |

Até a onda 0 ser aprovada, **nenhum recurso v3.0 é gerado além dela**.

## 2. Regras de forma

O jogo tem **duas densidades** de pintura (é a técnica clássica da animação tradicional:
personagem em cel limpo sobre cenário pintado):

| Regra | Personagens, efeitos e ícones (camada "cel") | Cenários, fundos, retratos e telas grandes (camada "pintura") |
| --- | --- | --- |
| Contorno | Orgânico, feito à mão, espessura levemente variável, sépia-escuro `#3A2A20` (nunca preto puro). **Linha externa (silhueta) mais firme que a interna** (seção 13.1) | Sem contorno ou com linha colorida (tom escuro da própria cor), solta |
| Sombreamento | Cel de 2 tons (luz e sombra) com bordas levemente pintadas; sombra fria (puxada para lilás/azul), luz quente | Pintura em camadas, guache e aquarela, gradações suaves |
| Textura | Aquarela **sutil** só dentro das áreas de cor (variação de valor ≤ 10% dentro de uma área) | Aquarela e guache **plenas**: granulação, pinceladas, bordas molhadas |
| Luz | Sol difuso de **cima à esquerda** em todos os sprites (fixo) | Cinematográfica e atmosférica: raios de sol, névoa, reflexos, perspectiva atmosférica; pode variar por horário/clima |
| Detalhe | Detalhe de roupa, pelo, cabelo e acessórios **em massas grandes**; nada menor que ~2 px no tamanho de jogo | Alto, mas com **área calma** onde fica o tabuleiro ou o texto |

| Regra | Valor |
| --- | --- |
| Proporção dos personagens | Anatomia estilizada e harmoniosa, **não chibi**: cabeça ≈ 25–30% da altura nos humanos/lendas, proporção natural nos animais; olhos expressivos de tamanho médio, com brilho, **sem exagero** |
| Expressão | Rosto sempre legível: sobrancelha, olho e boca contam a emoção. Cada personagem tem uma expressão-padrão (seções 5 e 6) |
| Silhueta | Reconhecível a **96 px**, preenchida de uma cor só (teste da seção 13.1) |
| Ponto de vista dos personagens | **Perfil lateral, virado para a direita**, corpo inteiro (decisão mantida, seção 13.3). Personagens de rosto expressivo (Saci, Curupira, Iara, Mãe-de-Ouro, Batatão, Galafuz, invasores humanos) podem girar só o rosto até ¾ para o jogador; o corpo fica de perfil |
| Linha do chão | Pés (ou base) apoiados numa linha horizontal fixa; seres que flutuam (Galafuz, Batatão, drone) ficam com a base 10% acima dela |
| Espelhamento | Gerar sempre virado para a direita; a esquerda é o mesmo sprite espelhado no Godot (`flip_h`). Nunca gerar versão para a esquerda. **Nada assimétrico que denuncie o espelho** (ex.: bandana com nó só de um lado visível no perfil é aceito; texto, número ou logotipo, nunca) |
| Ponto de vista do cenário | Tabuleiro e terrenos vistos **de cima** (top-down). Fundos de tela podem ter perspectiva (vista aérea inclinada ou frontal), desde que a área do tabuleiro fique calma |
| Fundo dos sprites | Transparente (PNG com alfa), **sem halo** branco ou cinza na borda |
| Texto dentro das imagens | **Proibido**. Todo texto é desenhado pelo Godot |

### 2.1 Direção no tabuleiro (perfil lateral × 4 direções)

Mantida da v2.0 sem mudança: **um sprite de perfil por personagem + seta na casa**.

| Direção do guardião (RULES 2.5) | Sprite | Indicador |
| --- | --- | --- |
| 1 — direita | normal | seta → |
| 3 — esquerda | espelhado (`flip_h`) | seta ← |
| 0 — cima | normal (virado para a direita) | seta ↑ |
| 2 — baixo | normal (virado para a direita) | seta ↓ |

- A **seta é quem diz a direção**; o sprite só ajuda no eixo horizontal. Ela é desenhada
  pelo Godot (amarelo-dourado com contorno sépia-escuro), fica sempre visível nos guardiões
  direcionais (Caramelo, Curupira, Batatão, Mula), no posicionamento e na resolução, e não
  faz parte do sprite. Na v3.0 a seta pode ganhar textura de pincel (peça de UI, seção 8),
  mas continua uma forma simples.
- Na ação, o efeito (ondas do latido, bola do Batatão, investida da Mula, pegadas) sai na
  direção da seta; o personagem toca a mesma animação de perfil em qualquer direção.
- Guardiões sem direção: sempre virados para a direita.
- **Invasores: sempre virados para a esquerda** (espelhados). Não viram quando empurrados,
  puxados ou deslizando.
- Regra fixa, sem "lembrar o último lado": mesma direção = mesmo desenho, sempre.
- Se o playtest mostrar que cima/baixo confunde, a primeira tentativa é girar só o efeito
  e a seta, nunca o personagem.

### 2.2 Regra do palco

O tabuleiro é o palco; o fundo é a plateia. Do mais chamativo para o mais calmo:
**indicadores do Godot (seta, ordem, alvo, números) > personagens > efeitos > tiles do
tabuleiro > moldura > fundo de tela**. Nenhuma camada de baixo pode ter mais contraste ou
saturação que a de cima no mesmo lugar da tela.

## 3. Paleta

Valores sugeridos (ponto de partida). O `diretor-arte` confere com
`ludo toolbox image palette` nas imagens aprovadas da onda 0 e ajusta aqui sem nova decisão
(ajuste fino da mesma cor).

| Uso | Cor | Hex |
| --- | --- | --- |
| Contorno dos personagens e texto | sépia-escuro | `#3A2A20` |
| Caramelo (pelo / sombra) | caramelo / caramelo-sombra | `#C98A4B` / `#9A6236` |
| Caramelo (focinho, peito, barriga, ponta do rabo) | creme | `#F2D4A8` |
| Caramelo (nariz) | marrom-quase-preto | `#3B2A24` |
| Bandana do Caramelo (base / sombra) | vermelho-bandana | `#C8372D` / `#8E2620` |
| Floresta profunda | verde-floresta | `#2F5D3A` |
| Folhagem viva, cauda da Iara | verde-esmeralda | `#2E9E6B` |
| Folha ao sol, grama clara | verde-broto | `#93C76A` |
| Musgo, sombra quente da mata | verde-musgo | `#5E7F3A` |
| Água rasa, magia da água | azul-turquesa | `#2BB3B1` |
| Rio (base) | azul-rio | `#2F7FA8` |
| Reflexo e espuma de cachoeira | azul-espuma | `#CDEFEA` |
| Luz do sol, ouro, botão principal | amarelo-dourado | `#E8B64A` |
| Luz quente difusa | luz-de-sol | `#FFE3A1` |
| Terra, trilha | terra | `#B5895A` |
| Barro, madeira escura | barro | `#7E5536` |
| Pedra (luz / base / sombra) | cinza quente | `#C2BCB0` / `#8F8A80` / `#5F5A52` |
| Entardecer, brasa calma | laranja-suave | `#F09A5B` |
| Mágico (encanto, Boto, partículas) | rosa-encanto / lilás-mágico | `#F2A7C3` / `#B79BE0` |
| Partícula luminosa | luz-mágica | `#FFF3C4` |
| Rio sujo (lama / óleo) | lama / óleo | `#7A6A45` / `#4D4A3A` |
| Fogo (base / miolo) | laranja-fogo / amarelo-fogo | `#FF7A2E` / `#FFD05A` |
| Fogo azul (Galafuz) | ciano-fogo | `#5FD9F5` |
| Noite (céu / luar) | azul-noite / luar | `#22325A` / `#C9D8F2` |
| Sombra projetada (desenhada pelo Godot) | sombra | `#1E2A1E`, 30% de opacidade |
| UI: papel do painel | papel-artesanal | `#F6EBD3` |
| UI: madeira da moldura (clara / escura) | madeira | `#A8774B` / `#5E3F2A` |
| UI: botão principal | amarelo-dourado | `#E8B64A` |
| UI: botão secundário | verde-esmeralda | `#2E9E6B` |
| UI: perigo / derrota | vermelho-urucum | `#D9533F` |

**Invasores** usam cores "de cidade", artificiais, que cortam a mata: cinza-concreto
`#8A8D91`, amarelo-máquina `#E3B21E`, preto-plástico `#2A2C30`, roxo-neon `#9B4DCA`,
rosa-choque `#E6489B`. **Guardiões** usam cores da natureza, da água e do fogo. Assim os dois
times se separam pela cor antes de pela forma.

**Tiles do tabuleiro** usam as cores de cenário **com saturação ~15% menor e contraste interno
baixo** (regra do palco, 2.2).

## 4. Tamanhos técnicos

| Tipo | Tamanho | Observação |
| --- | --- | --- |
| Base de personagem (folha de modelo) | Maior tamanho que a Ludo der (≥ 512, de preferência 1024), fundo transparente | Fonte de todas as animações e retratos. Guardada em `art/raw/`; a aprovada é copiada para `assets/sprites/<id>/<id>_base_v3.png` |
| Quadro de jogo (guardião, invasor) | **240×208 px, paisagem** (mantido da v2.0) | Personagem centrado, até 95% da largura; linha do chão a 8 px da base; pivô nos pés. Exibido a ~96×83 px lógicos (≈ 150 px físicos em 1080 de largura) |
| Exceção v2.0 | Caramelo idle/walk/run em 448×398 | Ficam como estão; o Godot escala. Não servem de padrão para a v3.0 |
| Retrato (telas Guardiões, resultado, diálogo, loja futura) | 512×512, imagem parada | Camada "pintura" permitida (aquarela mais rica, luz de recorte). Feito por `image edit` sobre a base aprovada |
| Animação | **12 quadros** nos laços; **8 a 12** nas ações; todos no quadro de jogo | A Ludo devolve 36 quadros em 3 s: reduzir com `ludo toolbox sprite frames --drop`. Detalhes na seção 12 |
| Mesma escala | Todas as animações de um personagem passam por `ludo toolbox sprite pack` (mesmo tamanho e linha do chão) | O personagem não pode "pular" ao trocar de animação |
| Tile de terreno | 256×256, top-down, **sem bordas desenhadas**, 3 variações por terreno | Repete sem emenda. Transições pintadas de margem (rio/mata) ficam para depois (MIGRACAO, onda 7) |
| Efeito animado | 256×256, 8 a 12 quadros | Fundo transparente |
| Efeito parado (animado por tween/partículas no Godot) | 256×256, 1 imagem | Estrela, impacto, tontura, ouro, escudo: o Godot anima (seção 12.3) |
| Ícone de UI | Gerar 512, reduzir para **128×128** | Legível a 48 px |
| Botão | 512×192 (9-slice) | Ornamento só nos cantos; bordas retas repetíveis; centro liso |
| Painel / janela | 512×512 (9-slice) | Idem |
| Fundo de tela | **1080×1920** em pé (se a Ludo permitir, 1080×2400) | Conteúdo importante no miolo de 80% da largura e de 1080×1920: telas 20:9 cortam as laterais |
| Camadas de profundidade | Opcional: até 3 PNG (longe / meio / perto) do mesmo fundo | Para parallax suave no menu e no mapa; na v1 do jogo, 1 camada |

Formato de saída: PNG com transparência (`--image-format png`). Folhas de sprites com
`--engine godot` (gera o `SpriteFrames` do Godot 4).

Importação no Godot (recomendação para o prompt de integração): sprites, tiles e UI em
**Lossless** com filtro linear; fundos ≥ 1024 em **VRAM Compressed**; sem mipmaps em UI.

Organização (por personagem / ambiente / categoria; arquivos v3.0 com sufixo `_v3` durante a
migração, para conviver com os da v2.0 sem sobrescrever):

```
assets/sprites/<id>/        <id>_base_v3.png, <id>_<anim>_v3.png + .tres
assets/portraits/<id>/      <id>_retrato_v3.png
assets/tiles/<terreno>/     <terreno>_1_v3.png … _3_v3.png
assets/backgrounds/<lugar>/ <lugar>_<horario>_v3.png (+ _longe/_meio/_perto)
assets/fx/<id>/             <id>_v3.png + .tres
assets/ui/{botoes,paineis,icones,moldura}/
```

## 5. Elenco: guardiões

Descrições fixas. O prompt de cada sprite base copia esta descrição. Todos herdam as
seções 2 e 3 (perfil lateral virado para a direita, camada "cel"). A coluna "secundário"
diz o que balança nas animações (seção 12).

| Id | Guardião | Descrição visual fixa | Secundário |
| --- | --- | --- | --- |
| `caramelo` | Caramelo | **Preservar a arte original do Marco** (`art/referencias/caramelo_ref_idle.png`). Vira-lata caramelo de porte médio, robusto, pernas um pouco curtas, de perfil virado para a direita. **As duas orelhas caídas e macias**, que **levantam em alerta** (ação, susto). Focinho, peito, barriga e ponta do rabo creme; manchas um pouco mais escuras no dorso; nariz marrom-quase-preto. **Bandana vermelha** amarrada no pescoço, ponta caindo sobre o peito. Rabo levantado numa curva suave (não enrolado). Olhos castanhos com brilho, sorriso de boca fechada; **sem língua de fora** (nem na comemoração). Pelo pintado em mechas grandes, sem fio a fio. O herói: corajoso, leal, meio atrapalhado | Orelhas, ponta da bandana, rabo, mecha do peito |
| `saci` | Saci | Menino negro de uma perna só, magro e ágil, de perfil pulando para a direita; gorro vermelho pontudo de tecido com a ponta caída; bermuda de algodão cru remendada; sorriso travesso e olhar esperto (rosto pode girar ¾); redemoinho de folhas e poeira dourada em volta da perna. Sem cachimbo | Ponta do gorro, folhas do redemoinho, bermuda |
| `curupira` | Curupira | Menino da mata de pele morena, cabelo vermelho-alaranjado longo e volumoso que se mexe como chama, **pés virados para trás bem visíveis** (dedos apontando para a esquerda), tanga e braceletes de folhas e fibra, pinturas discretas de urucum no rosto; olhar esperto e protetor | Cabelo (como fogo), folhas da tanga |
| `batatao` | Batatão | Bola de fogo em forma de batata, flutuando, rosto risonho voltado para a direita, miolo amarelo e chamas laranja puxadas para trás (esquerda) como em movimento, brasas saltando | Chamas, brasas |
| `boitata` | Boitatá | Cobra de fogo de perfil, cabeça erguida à direita, olhos grandes e luminosos, corpo de chamas em ondas atrás, escamas de brasa, expressão protetora e antiga | Ondas de chama do corpo, faíscas |
| `iara` | Iara | **Preservar a Iara aprovada** (`art/raw/iara_base_v4/editImage-7150d37e-v2.png`), agora **de perfil virada para a direita** com o rosto em ¾: menina indígena sentada sobre a cauda, pele morena, cabelos pretos longos e lisos com uma flor vermelha, colar de sementes vermelhas, top de folhas verdes, cauda verde-esmeralda com barbatanas claras e escamas pintadas suavemente; doce e firme. Visual juvenil, sem sensualização | Cabelo, barbatana da cauda, flor, gotas d'água |
| `boto` | Boto | Boto-cor-de-rosa de perfil, saltando para a direita, sorridente, chapéu branco de aba com fita, pele rosada com reflexos de água; charmoso e brincalhão | Fita do chapéu, respingos |
| `galafuz` | Galafuz | Chama azul-ciano em forma de gota, flutuando sobre a água, olhos de luz voltados para a direita, ponta da chama puxada para trás, reflexo azul na água abaixo | Ponta da chama, reflexo |
| `cobra_grande` | Cobra Grande | Sucuri enorme verde-floresta com manchas escuras, de perfil, cabeça à direita com olhos amarelos calmos, parte do corpo saindo da água em ondas, escamas brilhando molhadas; grandiosa, não ameaçadora | Ondulação do corpo, água escorrendo |
| `mula` | Mula sem Cabeça | Mula marrom de perfil em galope para a direita, chama no lugar da cabeça, crina de fogo, ferraduras faiscando, sela simples de couro. Nunca macabra | Chama da cabeça, crina, cauda |
| `lobisomem` | Lobisomem | Lobo peludo cinza-azulado em pé, de perfil virado para a direita, orelhas grandes, pelo em mechas grossas, calça rasgada de algodão; olhar mais desajeitado que assustador | Pelo, orelhas, barra da calça |
| `mae_de_ouro` | Mãe-de-Ouro | Mulher de luz dourada de perfil virada para a direita (rosto pode girar ¾), cabelo de fogo dourado esvoaçando para trás, vestido longo brilhante, cercada de pepitas flutuando e partículas de luz; serena | Cabelo, barra do vestido, pepitas |
| `et_varginha` | ET de Varginha | Alienígena simpático de perfil virado para a direita: cabeça oval grande e lisa com **três calombos arredondados** em fileira no topo (não são orelhas), sem orelhas, sem focinho e sem pelo, olhos vermelhos grandes e doces, boca minúscula, pescoço fino, braços e pernas finos, mãos de três dedos longos, pele lisa marrom-oliva com leve brilho úmido, **poncho verde** de tecido trançado; curioso e simpático (temporada). Não pode parecer ursinho nem alienígena cinza genérico | Cabeça inclinando, barra do poncho, brilho da pele |
| `cuca` | Cuca | **Desenho original** de bruxa-jacaré do pântano (**não é a versão da televisão**: sem cabelo loiro, sem o vestido e a postura de lá). Velha sábia, baixa e curvada, escamas verde-musgo escuro, focinho longo e arredondado de jacaré com sorriso de boca fechada e esperto, olhos âmbar, sem cabelo, **capuz/xale azul-anil** de retalhos cobrindo cabeça e ombros, vestido marrom-terra de mangas longas, colar de sementes e cabacinhas, apoiada num **cajado** de raiz retorcida com uma **lamparina** de cabaça brilhando na ponta, cauda grossa atrás; travessa mas gentil, nunca assustadora, sem presas à mostra | Barra do xale, luz da lamparina, cauda |
| `caipora` | Caipora | Menina da mata de pele morena, proporção de mascote, cabelo escuro e grosso preso com folhas e uma folha em forma de pena, **roupa inteira de folhas verdes** (túnica e calça, tronco coberto), **montada num porco-do-mato** robusto e simpático de pelo cinza-amarronado e coleira clara (quatro patas no chão); uma mão no pescoço do bicho e a outra segurando um galho com folhas; sorriso confiante e atento. Sem arma e sem cachimbo; difere do Curupira pelo cabelo escuro (não ruivo), pés normais e a montaria | Folhas da roupa, cerdas do porco, galho |
| `boi_bumba` | Boi-bumbá | Boi de festa artesanal, preto, com corpo de veludo **bordado com flores, folhas e lantejoulas coloridas**, chifres curvos de marfim enrolados em fitas, rosto bondoso com focinho claro, **fitas compridas vermelha, amarela, verde e azul** esvoaçando para trás (esquerda), saia de tecido franzido até o chão, pose de dança com a cabeça um pouco baixa. **Sem estrela nem coração na testa** (símbolos de grupos reais da festa), sem pessoas aparecendo, sem bandeira, nunca um touro bravo | Fitas, saia de tecido, borlas |
| `negrinho_pastoreio` | Negrinho do Pastoreio | Menino pastor negro **montado num cavalo baio** (crina e cauda pretas), sentado ereto e à vontade em sela simples com rédeas macias, camisa de manga longa **creme**, **lenço vermelho** no pescoço, calça marrom, botas e **chapéu** de aba larga; sorriso sereno e confiante, cavalo caminhando com calma, cavalo com quatro patas e sem chicote. **Retratar sempre com dignidade e afeto: sem caricatura nos traços, sem roupa rasgada, sem pés descalços, sem corrente, ferimento, tristeza ou violência.** O nome correto é **Pastoreio** (o id antigo com erro de grafia já foi corrigido; usar "Pastoreio" em textos de jogo e no id final) | Crina e cauda do cavalo, lenço, aba do chapéu |

**Os cinco novos (ET de Varginha, Cuca, Caipora, Boi-bumbá, Negrinho do Pastoreio)** já têm
a base aprovada (onda 6), mas **ainda não são jogáveis**: não têm animações, regras, fase
nem integração no jogo. Entram em `assets/` e no tabuleiro só em tarefa própria, depois do
designer-regras definir o papel de cada um.

## 6. Elenco: invasores

Gerados virados para a direita como todos; no tabuleiro aparecem **espelhados, virados
para a esquerda** (seção 2.1). Cômicos, nunca odiosos: o jogador ri deles, não os teme.

| Id | Invasor | Descrição visual fixa | Secundário |
| --- | --- | --- | --- |
| `lenhador` | Lenhador Lenhoso | Homem barbudo e corpulento de perfil, camisa xadrez vermelha, boné surrado, motosserra de brinquedo exagerada à frente, cara de "foi mal" (rosto pode girar ¾) | Barba, aba do boné |
| `grileiro` | Grileiro de Terno | Homem magro de perfil, terno cinza-concreto apertado, bigode fino, pasta de documentos, mapa enrolado debaixo do braço, sorriso falso | Gravata, ponta do mapa |
| `turista` | Turista do Pau de Selfie | Turista de perfil, camisa florida berrante, pochete, protetor solar branco no nariz, chinelo, pau de selfie erguido à frente | Camisa, pau de selfie |
| `trator` | Tratorzão do Desmate | Trator amarelo-máquina visto de lado, farol dianteiro de olho bravo, grade de dentes na frente, lama nas esteiras, fumaça preta saindo do escapamento | Fumaça, vibração do motor |
| `garimpeiro` | Garimpeiro de Draga | Homem de capacete amarelo e macacão enlameado, de perfil, montado numa mini-draga barulhenta que solta lama | Lama, fumaça |
| `drone` | Caçador de Drone | Drone preto-plástico de quatro hélices visto de lado, voando, câmera-olho vermelha na frente, expressão maligna | Hélices (borrão), luz da câmera |
| `influencer` | Influencer do Mato | Jovem de perfil, óculos escuros, roupa roxo-neon e rosa-choque, ring light nas costas, celular na mão gravando, pose de selfie (rosto pode girar ¾) | Cabelo, brilho da ring light |

Chefes (P21, mais tarde): Tratorzão Rei do Desmate, Draga Monstra, Coronel Bigodão da Cerca.

## 7. Cenários

### 7.1 Tabuleiro (top-down, camada "cel" com textura leve)

| Elemento | Direção |
| --- | --- |
| Mata | Chão de floresta: grama, folhas caídas, pequenas plantas e flores em massas; verde médio; 3 variações. Centro da casa calmo |
| Rio | Água turquesa-azul com reflexo de céu e ondinhas pintadas; **mais clara que a Mata** (valor) e com textura de onda (não só cor, por daltonismo); 3 variações |
| Rio sujo | A mesma água em lama marrom-oliva, manchas de óleo iridescentes discretas e bolhas |
| Pedra | Rocha arredondada com musgo, volume claro e **sombra própria marcada**; ocupa a casa inteira; 3 variações |
| Trilha | Terra batida clara com marcas de pé, gravetos e pedrinhas; o valor mais claro do tabuleiro |
| Pegada (sobreposição) | Pegadas de pé virado, verde-brilhante sobre a casa, transparente |
| Fogo no chão (sobreposição) | Brasas e chamas baixas pintadas, transparente |
| Moldura do tabuleiro | Tronco e raízes entrelaçados com cipós, folhas e flores pequenas; ornamento nos cantos |

Teste obrigatório dos 5 terrenos em **escala de cinza**: Trilha (mais claro) > Rio > Mata >
Pedra (sombra) > Rio sujo devem ser distinguíveis só pelo valor e pela textura.

### 7.2 Fundos de tela (camada "pintura")

Floresta tropical brasileira detalhada, árvores orgânicas, raízes, rios com reflexo,
cachoeiras, pedras, trilhas, vilarejos estilizados, cavernas, montanhas e lugares mágicos,
**sempre com camadas de profundidade** (primeiro plano escuro e recortado, meio detalhado,
fundo em névoa) e **área calma** atrás do tabuleiro. Nada genérico ou repetido: cada
capítulo tem lugar, horário e clima próprios.

| Fundo | Lugar, horário e luz |
| --- | --- |
| Capítulo 0 (Protótipo) e menu | Clareira na mata ao amanhecer, névoa baixa, raios de sol dourados entre os troncos |
| Capítulo 1 (A Mata) | Mata densa ao meio da manhã, raízes enormes, trilha sumindo entre samambaias, luz salpicada no chão |
| Capítulo 2 (O Rio) | Rio amazônico ao fim da tarde, vitórias-régias, cachoeira ao fundo, reflexos dourados na água |
| Capítulo 3 (O Interior), dia | Roça e vilarejo estilizado: casinhas de taipa, cerca, ipês amarelos, montanhas azuladas ao longe |
| Capítulo 3 (O Interior), noite | O mesmo lugar sob lua cheia, luar azul, vaga-lumes (partículas discretas), janelas com luz quente |
| Mapa de capítulos | Vista aérea ilustrada ligando mata → rio → cachoeira → vilarejo → serra, trilha pontilhada desenhada à mão |
| Extras (onda 7) | Caverna com cristais suaves, cachoeira vista de perto, chuva na mata, lugar mágico da Mãe-de-Ouro |

Personagens de perfil ficam "em pé" sobre a casa top-down, com a linha do chão perto da base
dela; a sombra oval no chão é desenhada pelo Godot.

## 8. Interface (UI)

Ilustrada à mão, de materiais naturais, integrada às cores do cenário. Nada de UI genérica de
celular (sem pílula lisa de cor chapada, sem sombra de desfoque padrão, sem gradiente de
computador).

- **Botões**: placa de madeira clara pintada ou pedra de rio lisa, borda orgânica com linha
  sépia-escuro, textura leve de veio/grão; principal em amarelo-dourado, secundário em
  verde-esmeralda, perigo em vermelho-urucum. Estado pressionado = afunda 4 px e a sombra
  pintada some; desativado = dessaturado 60%.
- **Painéis**: papel artesanal `#F6EBD3` com fibras visíveis, moldura de madeira e cipó,
  folhinhas **só nos cantos** (para o 9-slice esticar as bordas sem deformar o ornamento).
- **Ícones**: desenhados para o jogo (folha, semente, pena, pegada, concha…), mesma linha
  dos personagens, uma ideia por ícone, legíveis a 48 px. Nada de ícone de sistema genérico.
- **Indicadores de jogo** (seta, número de ordem, alvo, pré-visualização de alcance, textos
  flutuantes): continuam desenhados pelo Godot, por cima de tudo, com contorno; podem usar
  peças de UI com textura, mas a forma continua simples e de alto contraste.
- **Telas**: montadas no Godot a partir das peças. Imagens de "tela inteira" geradas na Ludo
  servem **só como referência visual** (`art/referencias/`), nunca vão para o jogo.
- **Fonte** (escolha fora da Ludo, livre para uso comercial): corpo e números em fonte
  arredondada muito legível (Baloo 2 ou Nunito); títulos podem usar uma fonte com cara de
  letra pintada, desde que legível a 32 px. Títulos com contorno sépia-escuro. Decisão
  final do Marco (MIGRACAO, perguntas).
- **Logotipo**: o nome do jogo é letreiro desenhado/montado fora da IA (nunca gerar texto).

## 9. Proibido nos prompts

1. "No estilo de" qualquer jogo, filme, série, estúdio, diretor, artista, marca ou
   personagem existente. **Nenhum nome próprio de obra ou pessoa**, nem como "inspirado em".
2. Nomes de marcas reais (celulares, tratores, redes sociais), logotipos e bandeiras.
3. Pessoas reais ou parecidas com pessoas reais.
4. Texto, letras ou números dentro da imagem.
5. Sangue, violência gráfica, armas reais, cigarro, bebida ou qualquer conteúdo adulto.
6. Estereótipos ofensivos: Saci, Iara, Curupira e demais lendas são retratados com
   respeito e carinho, como heróis.
7. **Palavras que puxam uma estética pronta** em vez de descrever a nossa: "anime",
   "manga", "chibi", "kawaii", "sticker", "vector", "flat", "pixel art", "3D render",
   "Unreal", "octane". O estilo é sempre descrito **por características** (seção 10).
   Motivo: essas palavras trazem olhos gigantes, rostos genéricos ou o visual de obras
   conhecidas, contra os pilares da seção 1.
8. Sensualização de qualquer personagem (Iara, Mãe-de-Ouro, Influencer): visual juvenil
   e modesto.

## 10. Prompts-base

A Ludo entende melhor inglês. Todo prompt = **prefixo do tipo** + **descrição fixa** (seções
5 a 8) + **pose/assunto**.

**Regras de atmosfera (regra do Marco, seção de abertura):** todo prompt inclui a descrição
de **pintura à mão em aquarela com luz suave e quente** (ex.: `hand-painted watercolor
look, soft warm light`) e **evita acabamento 3D, plástico ou de vetor brilhante** (ex.:
`matte painted finish, no glossy plastic look, no 3D render look, no shiny vector look`).
Nunca citar o estúdio nem filmes: descrever só as características. Personagens levam também a imagem de estilo de personagem
(seção 1); tiles e fundos, a de cenário; UI, a de interface. Para personagens já aprovados
em outra versão (Caramelo, Iara), **preferir `image edit` sobre a imagem aprovada** (na v2.0
foi o que deu melhor fidelidade de traço e olhos).

**Personagem** (guardião, invasor, chefe; quadro de jogo):

```
hand-painted 2D animation character art, traditional cel animation look, organic
hand-inked dark sepia outline with gentle line weight variation, bolder clean outer
silhouette line, two-tone cel shading with softly painted edges, subtle watercolor
texture inside the color fills, natural vibrant colors, soft diffused sunlight from the
upper left with cool soft shadows, stylized harmonious anatomy, expressive face with
clear readable eyes of moderate size, large readable shapes, full body in side profile
view facing right, feet on a flat ground line, transparent background, no text, game sprite
```

**Retrato** (512×512, telas grandes): o prefixo de personagem trocando
`two-tone cel shading … inside the color fills` por
`rich gouache and watercolor rendering, soft warm rim light`; enquadramento livre
(busto ou corpo inteiro, ¾ permitido).

**Fundo de tela** (camada "pintura"):

```
hand-painted 2D animation background art, gouache and watercolor painting, lush and
detailed Brazilian tropical landscape, organic trees and roots, layered depth with
dark framing foreground, detailed midground and misty background, cinematic soft
diffused light, gentle reflections, natural vibrant palette of forest green, emerald,
turquoise and golden yellow, cozy and magical mood, portrait 9:16 mobile game
background, calm low-detail area in the center, no characters, no text
```

**Tile de terreno**:

```
hand-painted 2D game terrain tile, top-down view, gouache texture kept subtle and low
contrast, soft even light, calm center with only small details, natural slightly muted
colors, seamless tileable texture, fills the whole square, no border, no text
```

**Peça de UI** (botão, painel, moldura):

```
hand-painted 2D game interface element, handcrafted natural materials, organic frame of
light carved wood, vines and small leaves only at the corners, natural paper or wood
grain texture, softly painted shading, hand-inked dark sepia outline, warm natural colors
matching a Brazilian forest, plain empty center, transparent background, no text,
no letters, no numbers
```

**Ícone**: o prefixo de UI trocando `organic frame … plain empty center` por
`single simple symbol, bold readable shape at small size`.

**Efeito**:

```
hand-drawn 2D animation effect, traditional cel animation effect design, clean organic
flowing shapes, two-tone cel shading with a soft highlight, a few small glowing
particles, transparent background, abstract effect with no face and no eyes, no text,
no letters
```

**Sufixo do `motion_prompt`** (`sprite animate`), sempre no fim:

```
smooth hand-drawn animation with clear anticipation and follow-through, secondary motion
on <partes da coluna "secundário">, same character design, colors and line thickness in
every frame, side view facing right, feet stay on the same ground line
```

Nos laços, acrescentar `, seamless loop back to the first pose`.

## 11. Aprovação

Nenhum recurso entra em `assets/` sem aprovação do Marco. O agente `diretor-arte` filtra o
que está claramente errado contra este guia e os critérios de `docs/MIGRACAO_ARTE.md`; a
decisão final de "ficou bom" é humana. A **onda 0** (norte visual) precisa ser aprovada antes
de qualquer outra geração v3.0.

## 12. Animação

### 12.1 Princípios

- **Antecipação → ação → conclusão** em toda ação (o latido recua antes de avançar; o
  golpe termina assentando).
- **Movimento secundário** em toda animação: as partes da coluna "secundário" (seções 5 e 6)
  atrasam e assentam depois do corpo.
- **Idle com personalidade**, nunca só "respirar": o Caramelo respira, pisca, mexe uma
  orelha e olha de lado; o Saci quica impaciente; a Iara brinca com o cabelo.
- **Interação com o ambiente** nos efeitos: água espirra e escorre, folhas voam com o vento,
  poeira levanta no chão.
- **Consistência rigorosa entre quadros**: mesma cor, mesma espessura de linha, mesmas partes
  do corpo, mesma linha do chão. Textura de aquarela que "ferve" entre quadros é defeito
  (seção 13.2).
- Ritmo de animação tradicional "em dois": **12 desenhos por segundo** no máximo; menos
  quadros bem escolhidos valem mais que muitos parecidos.

### 12.2 Quadros e duração

| Animação | Quadros | fps | Duração | Observação |
| --- | --- | --- | --- | --- |
| Parado (laço) | 12 | 8 | 1,5 s | Volta ao 1º quadro sem pulo |
| Ação do guardião | 10 | 12 | ~0,8 s | ~2 de antecipação, ~4 de ação, ~4 de conclusão |
| Comemoração | 12 | 12 | 1 s | |
| Reação (assustado, firme) | 8 | 10 | 0,8 s | |
| Escorrega / afogando | 10–12 | 12 | ~1 s | |
| Efeito animado | 8–12 | 12 | 0,7–1 s | |

A Ludo cobra por animação (~9 créditos por 3 s observados em `art/creditos.csv`) e devolve
36 quadros: pedir o movimento inteiro no começo e escolher os quadros com
`sprite frames --drop`.

### 12.3 O que o Godot anima (sem crédito)

Para economizar e manter consistência, estas reações são **tween/partículas no Godot** sobre
o sprite parado ou o idle, e não animações geradas (decisão final do Marco, MIGRACAO):
golpe (tremor + clarão 0,15 s), derrotado (salto girando + some), tonto (estrelinhas
girando sobre a cabeça, imagem parada), escudo e escudo quebrando, ouro, estrela ganha,
partículas luminosas do mágico.

## 13. Riscos e regras de legibilidade

### 13.1 Legibilidade no tabuleiro 6×6 (~100 px por casa)

Aquarela e detalhe fino viram ruído a 96 px. Regras:

1. **Duas densidades** (seção 2): personagens em cel limpo com textura sutil; aquarela
   plena só em fundos, retratos e telas grandes.
2. **Linha externa firme**: no quadro final 240×208 a silhueta tem **≥ 4 px** (≈ 1,6 px a
   96 px) e as linhas internas ≥ 2 px. É mais firme que o "delicado" puro, de propósito; o
   traço delicado aparece nos retratos e nas telas grandes.
3. **Detalhe em massas**: nada essencial menor que ~5 px no quadro final (≈ 2 px na tela).
   Olhos com pelo menos 2 px de altura a 96 px.
4. **Teste de silhueta a 96 px** (obrigatório para toda base e para o 1º quadro de cada
   animação; feito pelo `diretor-arte`, sem crédito):
   a. reduzir para 96 px de largura e preencher de uma cor só: o personagem é reconhecido
      entre os 13 guardiões e 7 invasores;
   b. em escala de cinza, sobre os tiles de Mata, Rio e Trilha: o personagem se destaca do
      chão pelo valor;
   c. a expressão (olho e boca) ainda se lê.
5. **Tiles calmos**: contraste interno baixo, centro da casa sem detalhe forte, terrenos
   diferentes pelo valor e pela textura (teste em cinza da seção 7.1).
6. **Indicadores sempre por cima**: seta, ordem, alvo, pré-visualização e números são do
   Godot e nunca dependem da arte.

### 13.2 Consistência entre quadros gerados por IA

1. Toda animação parte **só da base aprovada** (nunca de outra animação nem de variação não
   escolhida).
2. `motion_prompt` curto + sufixo fixo (seção 10); uma ação por animação.
3. Reprovar quando: a cor muda (bandana, pelo, cauda); some ou aparece membro/acessório; a
   orelha ou a bandana troca de lado; a espessura da linha oscila; a textura "ferve"
   visivelmente a 1×; a linha do chão varia mais de 2 px; o laço dá pulo
   (`loop_score` da Ludo < 0,8).
4. Depois de `sprite pack`, conferir em laço por 10 s a 1× e a 96 px.
5. **Três tentativas reprovadas** na mesma animação: parar, registrar em
   `docs/BLOQUEIOS.md` e trocar de estratégia (menos quadros, movimento menor, ou tween no
   Godot sobre a base).
6. Entre personagens: toda base nova usa a imagem de estilo da onda 0; o `diretor-arte`
   compara lado a lado com o Caramelo v3 antes de mostrar ao Marco.

### 13.3 Ponto de vista: perfil lateral mantido

Decisão: **manter o perfil lateral virado para a direita** (2.1). Motivos:

- O Caramelo aprovado (idle/walk/run) já é de perfil, e a arte original do Marco também.
- A geração de animação da Ludo foi mais estável de perfil (walk e run aprovados de
  primeira; perfil não esconde patas nem gira o corpo).
- Um sprite + espelho + seta custa 1/3 de poses frente/costas e não troca o personagem entre
  direções (o maior risco de consistência da IA).
- Na animação tradicional o perfil é a vista de silhueta mais clara: orelhas, bandana, pés
  virados do Curupira e cauda da Iara se leem melhor.
- Personagem de pé sobre tabuleiro visto de cima é convenção de palco já aceita; a sombra
  oval do Godot "assenta" o personagem na casa.

Considerado e rejeitado: ¾ de frente (exigiria versão de costas para ler "cima", ×2 de
custo e risco de o personagem mudar).

### 13.4 Migração não destrutiva

1. **Ficam no jogo como estão**, até a v3.0 equivalente ser aprovada: Caramelo v2.0
   (`assets/sprites/caramelo/`: base, idle, walk, run) e Iara base v2.0
   (`art/raw/iara_base_v4/editImage-7150d37e-v2.png`, cópia em `assets/sprites/iara/`).
2. Arquivos v3.0 usam o sufixo `_v3` nas mesmas pastas; nada da v2.0 é sobrescrito,
   renomeado ou apagado.
3. A arte entra no jogo **por pacote de capítulo** (ex.: todo o Capítulo 0 junto), para nunca
   misturar v2.0 e v3.0 no mesmo tabuleiro. Sem pacote completo, o jogo continua com as
   formas e letras de hoje.
4. Hoje **nenhum script nem cena carrega arquivos de `assets/`** (o tabuleiro desenha formas
   e letras): a integração é tarefa de código separada (prompt P-ARTE em
   `docs/MIGRACAO_ARTE.md`).

### 13.5 Custo

Animação é o item caro (~9 créditos cada). A migração completa passa de um mês de créditos
do plano Pro; o plano por ondas e o modo "enxuto" (12.3) estão em `docs/MIGRACAO_ARTE.md`.

## 14. Assinaturas por código (P37)

Tabela fechada para o `test-writer` e o `dev-gdscript` (PLANO_EVOLUCAO §6, Etapa 4, itens 1
a 3). Tudo é **animação por código sobre o que já existe**: o sprite de `acao`/`comemora`/
`assustado` (data/arte.json, commit 7d793e1) continua tocando; a assinatura é a
**transformação** (posição, escala, rotação, modulate) por cima dele, mais o "rastro" nas
casas do evento. Nenhuma arte nova, nenhum som (P38), nenhuma regra muda.

**Restrição de implementação (P37, 2026-12-11)**: "tween" nas tabelas abaixo quer dizer a
**curva** (duração + easing), não um nó `Tween` do Godot. A assinatura do guardião e a reação
do invasor (inclusive o **pisca branco** do `hit`) são feitas **dentro do mecanismo de
`punches` de `board_art.gd`**: `punch(key, kind, ...)` continua gravando
`punches[key] = {"kind": "act" | "hit" | ..., "t": 0.0, ...}`, o tempo avança só por
`advance(dt)` e a pose é calculada no desenho a partir de `t` (easing por fórmula ou
`Tween.interpolate_value`, que é função estática, sem criar tween). O `kind` do guardião da
vez continua `"act"` e o do invasor golpeado continua `"hit"` (tests/test_arte.gd 769–781
exige isso; os dados da assinatura/reação vão em campos extras do mesmo dicionário, ex.
`gid`, `sig`). Rastros entram em `effects` (também avançam por `advance(dt)`). `art_clear()`
continua zerando `punches` e `effects`. Os únicos tweens de nó que ficam são os que já
existem em `game_screen.gd` (`_slide`, `defeat_fly`, `_roll_ball`).

### 14.1 Regras gerais

- **Substitui o golpe genérico, não soma**: a assinatura toma o lugar do `punch("act")`
  de `board_art.gd` (avanço 0,14 casa + salto 0,10 em 0,35 s) para o guardião da vez; a
  reação 14.3 toma o lugar do `punch("hit")` (tremor + avermelhar, 0,3 s). Sem arte
  (tokens), a mesma transformação vale para a peça desenhada.
- **Unidades**: deslocamento em **fração da casa** (`cs`); rotação em graus; "frente" = a
  seta (`Rules.DIRS[dir]`) dos direcionais, e +x (direita) para os demais.
- **Easing** (Godot `Tween.TransitionType` / `EaseType`): só `SINE`, `QUAD`, `CUBIC` e
  `BACK` com **overshoot ≤ 10 %**. Proibido `ELASTIC` e `BOUNCE` (molejo de borracha não é
  o nosso traço). Antecipação → ação → assentar (12.1) em toda assinatura.
- **Sem câmera**: nenhum zoom, nenhum movimento do tabuleiro além do tremor que já existe
  (P23, `shake_for`, respeita o ajuste "tremor"). Nenhuma assinatura cria tremor novo.
- **Luz sem piscar**: nenhuma variação de brilho acima de 3 Hz; o modulate fica entre
  0,7 e 1,4 por canal (exceto o clarão branco do `hit`, 1 vez, e o escurecido da fumaça do `burn` na §14.3, 0,75/0,65/0,6).
- **Duração total em 1× ≤ 0,6 s** (corpo + rastro). A cadeia espera só `ACT_WAIT` = 0,24 s
  depois do `act` (14.7): a **antecipação e o golpe** do corpo cabem nesses 0,24 s; o
  assentar e o rastro continuam **em paralelo** com as consequências (dano, empurrão,
  derrota), sem `await` próprio. A única espera extra é a trava 14.7 item 3 (duas
  assinaturas nunca se sobrepõem).
- **Rastro**: desenhado pelo Godot (círculos, arcos, retângulos com alfa, cores da seção 3)
  ou com o efeito que já existe em `EFFECT_LOOK` (latido, redemoinho, splash, afogar,
  impacto, tonto). "Escalonado" = cada casa começa `stagger` segundos depois da anterior,
  na ordem de `ev["cells"]`; com muitas casas, `stagger = min(stagger, (tempo − vida) / n)`
  para caber no total.

### 14.2 Guardiões da campanha (12; ET de Varginha fica de fora, é de temporada)

| gid | Corpo (tween) | Rastro | Easing | 1× | O que distingue |
| --- | --- | --- | --- | --- | --- |
| `caramelo` | recua 0,04 (0,08 s) → **peito à frente**: posição +0,14 na frente e escala (1,10; 0,95) (0,14 s) → assenta (0,16 s) | o `latido` anda **casa a casa pela linha** da seta, stagger 0,05, vida 0,25 | QUAD out / BACK out 8 % | 0,50 | único que estufa o peito para a frente; onda reta na direção da seta |
| `saci` | salto 0,12 para cima + **rotação 360°** no lugar (0,36 s) → assenta | `redemoinho` em cada casa das **diagonais**, stagger 0,05, vida 0,25 | SINE in_out | 0,55 | giro completo; rastro em X |
| `iara` | **ondula**: rotação ±6° em 2 meias-ondas + sobe 0,04 (0,40 s) | "água sobe" nas casas de rio de `cells`: retângulo turquesa `#2BB3B1` com alfa 0→0,35→0 e escala y 0,6→1, stagger 0,06, vida 0,3 | SINE in_out | 0,55 | onda lenta do corpo; água sobe **uma casa de cada vez** |
| `galafuz` | **pulsa** 1 vez: escala 1→1,10→1 e modulate (1,2; 1,3; 1,4) → branco (0,35 s); flutua 0,03 | **todas as casas de rio do mapa** brilham juntas em ciano-fogo `#5FD9F5`, alfa 0→0,3→0 (0,4 s, sem stagger) | SINE in_out | 0,50 | brilho azul **simultâneo** no rio todo (a Iara é escalonada e turquesa) |
| `cobra` | inclina para trás: rotação −8° e posição −0,06 (0,15 s) → volta com BACK 8 % (0,2 s) | o `pull` do invasor faz **curva**: o `_slide` de 0,14 s ganha desvio perpendicular de 0,2 casa em arco (`sin(πt)`), mesmo tempo | QUAD out / BACK out | 0,45 | puxão em curva, não em linha |
| `boto` | **salto em arco**: sobe 0,15 com rotação +10° → desce −10° → assenta (0,40 s) | 3 corações rosa-encanto `#F2A7C3` (forma do Godot, 0,12 casa) saem da casa do Boto até a casa encantada (`charm.pos`; `charm.cell` é a casa do Boto), stagger 0,08, viagem 0,3. Sem `charm`: nenhum coração | SINE in_out | 0,60 | corações viajando até o encantado |
| `batatao` | **rola e quica**: amassa (1,12; 0,88) 0,06 s → rotação +360° no sentido da seta (0,3 s) → assenta (0,08 s) | a bola de `_roll_ball` (0,07 s/casa, já existe) mais **estouro de faíscas** na casa de `ricochet`: 5 pontos amarelo-fogo `#FFD05A` saindo em raio 0,3, vida 0,2 | QUAD out / BACK out 10 % | 0,45 (+ bola, que já existe) | fogo **redondo e elástico**: gira, quica e solta faísca só no ricochete |
| `boitata` | **serpenteia**: posição y = 0,05·sin, 2 ondas, sem rotação nem escala (0,40 s); modulate quente (1,2; 1,1; 0,9) | **fogo corre a trilha** (`blaze.cells`): chama Godot laranja-fogo `#FF7A2E` com miolo `#FFD05A` acende casa a casa, stagger 0,04, vida 0,25 (não fica no chão) | SINE in_out | 0,55 | fogo **contínuo e ondulado**, correndo como cobra pelas casas; some depois |
| `mula` | **investida reta**: recua 0,08 (0,08 s) → dispara +0,22 na frente (0,12 s) → volta (0,2 s); 2 batidas de casco: y −0,04 em 0,05 s cada | **rastro de fogo** varre as casas de `fire_trail` atrás dela de uma vez (alfa 0→1 em 0,15 s, sem stagger) e **fica no chão** (`fire_cells`, RULES 4.12 item 13) | CUBIC out | 0,45 | fogo **reto, rápido e que fica**; sem rotação |
| `lobisomem` | ergue o focinho: rotação −8° (0,12 s) → segura (0,1 s) → volta (0,18 s) | **tela escurece**: camada azul-noite `#22325A` alfa 0→0,25 (0,05 s), **segura 100 ms**, volta (0,15 s). Uma vez, sem piscar | SINE out | 0,45 | único que mexe na luz da tela inteira (o uivo é som, P38) |
| `mae_de_ouro` | flutua 0,06 para cima com modulate dourado (1,3; 1,2; 0,9) (0,3 s) → desce (0,2 s) | **no evento `gold`**: 3 moedas amarelo-dourado `#E8B64A` (círculo 0,08 casa) saem do derrotado em arco para cima (0,3 casa), stagger 0,06, vida 0,35 | SINE in_out | 0,50 (moedas: 0,47) | moedas saindo do derrotado |
| `curupira` | passo **para trás** (pés virados): posição −0,06 na frente e volta, rotação ±4° (0,3 s) | **pegadas uma a uma** (`pegadas.cells`): marca `pegada` (ou forma Godot) com alfa 0→1 e escala 0,6→1, stagger 0,06, vida 0,15, ficam | QUAD out | 0,50 | pegadas aparecendo em sequência; recua em vez de avançar |

**Os três de fogo** (Batatão, Boitatá, Mula) se separam por **forma de movimento** e por
**destino do fogo**, não só pela cor:

| | Batatão | Boitatá | Mula |
| --- | --- | --- | --- |
| Corpo | gira 360° e quica (rotação + escala) | ondula em S (só posição y), sem girar | investida reta (só posição na frente) |
| Fogo | faíscas pontuais, só no ricochete | chama que **corre** casa a casa e **some** | rastro que aparece de uma vez e **fica** |
| Ritmo | elástico (BACK) | contínuo (SINE) | seco e rápido (CUBIC out) |

### 14.3 Reações do invasor (por evento de `scripts/rules*`)

| Evento | Reação (tween) | 1× | Observação |
| --- | --- | --- | --- |
| `hit` | **pisca branco** 1 vez (modulate 1,8 → 1 em 0,06 s) e **recua** +0,08 casa para a direita (para trás; invasor olha para a esquerda) em 0,12 s, volta em 0,12 s | 0,30 | substitui o avermelhar do `punch("hit")` |
| `firm` | **treme** no lugar: x ±0,03 casa, 4 oscilações, amplitude caindo a zero; sem sair da casa | 0,30 | Tratorzão |
| `shield` | anel do escudo (Godot) nasce: escala 0→1, BACK out 8 % | 0,25 | ganhou escudo |
| `shield_block` | anel pulsa: escala 1→1,1→1, alfa 1→0,6→1 | 0,20 | segurou 1 |
| `shield_lost` | **escudo estoura**: anel escala 1→1,35 e alfa 1→0, QUAD out, + 4 lascas em raio 0,25 | 0,25 | |
| `drown` | **afunda**: posição y +0,20 e alfa 1→0,6 (0,25 s, QUAD in) → volta (0,15 s, QUAD out) | 0,40 | se morrer, a reação é cortada e o voo do `defeat` começa da posição atual (14.7 item 5) |
| `tonto` | efeito `tonto` girando 1 volta sobre a cabeça (raio 0,2) + corpo balança ±6° | 0,50 | pegada do Curupira |
| `burn` | **fumaça**: 3 baforadas cinza `#8F8A80` alfa 0,5→0, sobem 0,3 casa, escala 0,6→1,2, stagger 0,08; corpo escurece (0,75; 0,65; 0,6) e volta | 0,50 | fogo no chão |
| `bump` | **pausa de impacto** `IMPACT_PAUSE` = 0,07 s (peça congelada) e depois a reação `hit` | 0,07 + 0,30 | **único** evento com pausa |
| `defeat` | voo de `defeat_fly` (0,5 s, sem mudança no desenho) | 0,50 | P24; a cadeia só espera `DEFEAT_WAIT` 0,08 s, o voo segue em paralelo (14.7) |

As reações rodam **em paralelo** com a cadeia: a espera do evento é a de 14.7 (`STEP` etc.),
não a duração da reação; a reação continua até o fim (ou é cortada pelo voo do `defeat`).

### 14.4 Tetos e velocidade

| Momento | Teto em 1× | Como medir |
| --- | --- | --- |
| Uma assinatura (14.2) | 0,6 s | `Signatures.duration(gid, 1)` |
| Vitória | **1,2 s** | do fim de `_animate` até `_show_result` (`CHEER_WAIT` 0,45 s) e o pulo `CHEER_TIME` (1,0 s) |
| Derrota | **1,0 s** | do fim de `_animate` até `_show_result` (susto 0,5 s **junto** com o piscar 0,8 s = 0,8 s) |
| Fase com 4 guardiões | **5,0 s** | do RESOLVER até `_show_result`, em 1× |

- **2×** divide todos os tempos por 2. Atenção: `_begin_anim` já põe
  `Engine.time_scale = speed`, e os timers, tweens e o `delta` que chega a `advance(dt)`
  seguem a escala. Então o código **usa a duração de 1×**; `duration(gid, speed)` só informa
  o tempo real (para teste e relatório). Dividir no código **e** usar a escala daria 4×.
- **"Pular animação"** (`skipping`) e o modo `instant`: **nenhum `punch`, efeito ou tween é
  criado**; quem já estava rodando morre em `art_clear()` (voos em andamento somem na hora,
  como hoje) e o estado visual vai direto ao final (igual a `Rules.resolve`).

### 14.5 Nomes fixos para o código

`scripts/ui/signatures.gd` (`extends RefCounted`, só dados e funções puras, sem nó):

```gdscript
const SIGNATURE_MAX := 0.6
const VICTORY_MAX := 1.2
const DEFEAT_MAX := 1.0
const PHASE4_MAX := 5.0
const IMPACT_PAUSE := 0.07
const IMPACT_KINDS := ["bump"]
## Ritmo da resolução (14.7), em segundos de 1x. `game_screen.gd` usa estes valores.
const STEP := 0.15          # dano (hit, drown, bump, tonto, burn), pegadas, abduct, ricochet, fire_trail, blaze, e o "_" com fator 1,0
const ACT_WAIT := 0.24      # espera da cadeia depois do `act`
const DEFEAT_WAIT := 0.08   # espera da cadeia no `defeat`; o voo (0,5 s) segue em paralelo
const END_WAIT := 0.15      # fim de `_animate` (era 0,3)
const CHEER_WAIT := 0.45    # `_celebrate` na vitória (era 0,7)
## gid -> {"time": float (1x), "body": {...}, "trail": {...}, "trans": int, "ease": int}
const SIGNATURES := {"caramelo": {...}, ...}   # as 12 linhas de 14.2
## kind -> {"time": float (1x), ...}
const REACTIONS := {"hit": {...}, "firm": {...}, "shield": {...}, "shield_block": {...},
	"shield_lost": {...}, "drown": {...}, "tonto": {...}, "burn": {...}, "bump": {...}}
static func duration(gid: String, speed: int) -> float        # SIGNATURES[gid].time / speed
static func reaction_duration(kind: String, speed: int) -> float  # inclui IMPACT_PAUSE no bump
static func impact_pause(kind: String, speed: int) -> float   # IMPACT_PAUSE / speed só no bump; 0 nos demais
static func should_animate(skipping: bool, instant: bool) -> bool
```

Os números de `SIGNATURES` e `REACTIONS` são os das tabelas 14.2 e 14.3; mudou a tabela,
muda aqui primeiro.

### 14.6 Conflitos com o código de hoje (resolver no P37)

1. **Derrota passa do teto**: `_celebrate` (susto `SCARE_TIME` 0,5 s) e depois
   `_blink_survivors` (`BLINK_TIME` 0,8 s) em sequência = 1,3 s. **Decidido**: o susto e o
   piscar começam **juntos** no fim de `_animate`; a espera é uma só, `BLINK_TIME` 0,8 s
   (o susto de 0,5 s cabe dentro). `SCARE_TIME` e `BLINK_TIME` não mudam (CARTOES §5.1).
   Derrota = 0,8 s ≤ 1,0 s. Sem arte (sem susto): só o piscar, 0,8 s, como hoje.
2. **Pulo da vitória**: **decidido** `CHEER_TIME` = **1,0 s** (era 1,6) em `board_art.gd`,
   e a espera de `_celebrate` na vitória = `CHEER_WAIT` **0,45 s** (era 0,7). O pulo começa
   no fim de `_animate`, o Resultado entra aos 0,45 s e o pulo termina aos 1,0 s por baixo
   dele: vitória ≤ 1,2 s.
3. **`punch("hit")` avermelha**; o PLANO pede pisca **branco** (14.3). A reação nova
   substitui o avermelhar, **dentro de `punches`** (kind continua `"hit"`; ver o início
   da seção 14).
4. **Fase de 4 guardiões em 5 s**: medido no P37 (test-writer, relógio simulado em 1×,
   tests/test_assinaturas.gd): c1-19 7,22 s; c1-20 8,16; c2-18 9,30; c2-19 7,92;
   **c2-20 10,58**; c3-19 9,08; c3-20 7,98. Todas passam do teto. **Resolvido em 14.7**
   (ritmo novo); nenhuma assinatura foi cortada.
5. **`id` da Cobra Grande é `cobra`** em `guardians.gd` (o `cobra_grande` é só da arte).

### 14.7 Ritmo da resolução (P37, 2026-12-11)

Valores exatos em 1× (2× = metade pela `Engine.time_scale`, 14.4). "Espera" = o que a
cadeia de `_animate` aguarda antes do próximo evento; o resto da animação daquele evento
continua **em paralelo**, sem `await`.

| Evento | Espera antes (hoje) | Espera nova | O que continua em paralelo |
| --- | --- | --- | --- |
| `act` | `STEP*1.4` = 0,448 | `ACT_WAIT` **0,24** (+ trava do item 3) | assentar do corpo e rastro da assinatura (até 0,6 s no total) |
| `act` do Batatão com caminho | 0,448 + bola 0,07/casa | 0,24 + bola **0,07/casa** (sem mudança) | a bola é esperada (é o golpe dele) |
| dano: `hit`, `drown`, `tonto`, `burn` | `STEP` 0,32 | `STEP` **0,15** | reação 14.3 (0,30–0,50 s), flutuante |
| `bump` | 0,32 | `IMPACT_PAUSE` 0,07 + `STEP` 0,15 = **0,22** | reação `hit` depois da pausa |
| `defeat` | voo 0,5 (esperado) | `DEFEAT_WAIT` **0,08** | o voo inteiro (0,5 s) |
| `move`, `drop` | `_slide` 0,14 (+0,6·STEP no `drop`) | `_slide` **0,14** (+0,6·STEP = **0,09** no `drop`) | — |
| `pull` | `_slide` 0,14 + 0,6·STEP = 0,332 | `_slide` 0,14 + **0,09** = **0,23** (curva da Cobra no mesmo 0,14) | — |
| `splash`, `gold`, `dirty` | 0,6·STEP = 0,192 | 0,6·STEP = **0,09** | efeito, moedas |
| `shield*` | 0,4·STEP = 0,128 | 0,4·STEP = **0,06** | anel |
| demais (`charm`, `firm`, `pegadas`, `abduct`, `ricochet`, `fire_trail`, `blaze`...) | `STEP` 0,32 | `STEP` **0,15** | efeito, rastro |
| fim de `_animate` | 0,3 | `END_WAIT` **0,15** | voos que ainda estão no ar |
| vitória (`_celebrate`) | 0,7 | `CHEER_WAIT` **0,45**; `CHEER_TIME` **1,0** | pulo até 1,0 s, por baixo do Resultado |
| derrota | susto 0,5 **e depois** piscar 0,8 | susto **junto** com piscar: **0,8** | — |

Regras de paralelismo (a ordem dos eventos de RULES 3.2 e seção 8 continua legível: cada
evento **começa** na ordem da lista, um depois do outro; só os **finais** se sobrepõem):

1. **Podem correr em paralelo**: o assentar e o rastro da assinatura com as consequências
   desse mesmo guardião; a reação de um invasor (14.3) com os eventos seguintes; o voo do
   `defeat` com os eventos seguintes, com o fim de `_animate` e com a vitória/derrota;
   flutuantes (já são independentes); o pulo da vitória com o Resultado; o susto com o piscar.
2. **Nunca em paralelo** (sempre esperados, em ordem): o **início** de cada evento (nenhum
   evento começa antes da espera do anterior); `_slide` de `move`/`pull`/`drop` (a casa de
   destino tem de estar ocupada antes do próximo evento, ex.: `splash` na casa nova, Bateu de
   quem vem atrás); a bola do Batatão (`ricochet` e danos dela vêm depois); a pausa de
   impacto do `bump`.
3. **Duas assinaturas nunca se sobrepõem**: antes de cada `act`, a cadeia espera o que
   falta da assinatura anterior (`max(0, fim_da_anterior − agora)`). Como `ACT_WAIT` é 0,24
   e a assinatura vai até 0,6, a trava custa no máximo 0,36 s, e só quando o guardião
   anterior teve poucas consequências. É também o que mantém o "Agora: n · Guardião"
   (CARTOES §5.4) casado com quem está se mexendo.
4. **Reação e evento do mesmo invasor**: um evento novo no mesmo invasor reinicia o
   `punch` dele (comportamento atual de `punch()`): o último evento manda.
5. **`defeat` corta a reação**: o voo começa da posição atual (`e["vis"]`), e o `punch` do
   invasor é apagado. O derrotado não volta para a casa antes de voar.
6. **Nenhum Resultado com voo no ar**: antes de `_show_result`, se ainda há voo em andamento
   (sem arte, `_celebrate` não espera), a cadeia espera o que falta. Com arte não acontece:
   `END_WAIT` + `CHEER_WAIT` = 0,60 s ≥ 0,5 − 0,08 = 0,42 s (o que sobra do último voo), e
   na derrota 0,15 + 0,8.
7. **Pular** (`skipping`) e `instant`: nenhuma espera desta tabela (como hoje).

**Conta da c2-20** (pior fase medida, 10,58 s). Exemplo da Dica: Caramelo (5,5) ←, Cobra
(2,4), Saci (1,2), Iara (4,0); 6 invasores, vitória. Eventos: `dirty` (fase 0); Caramelo:
`act`, `hit` Turista, `move` p/ rio, `splash`, `hit` Garimpeiro, `move`; Cobra: `act`,
`pull` Grileiro, `splash`, `pull` Garimpeiro, `dirty`, `splash`, `hit` Grileiro, `hit` +
`defeat` Garimpeiro; Saci: `act`, 3 × (`hit` + `defeat`) (Lenhador, Drone, Grileiro); Iara:
`act`, `drown` + `defeat` Turista, `hit` + `defeat` Lenhador. Total: 4 `act`, 9 danos,
6 `defeat`, 2 `move`, 2 `pull`, 3 `splash`, 2 `dirty`.

| Parcela | Hoje | Novo |
| --- | --- | --- |
| 4 `act` | 1,792 | 0,96 (trava do item 3 = 0: cada guardião tem ≥ 0,64 s de consequências) |
| 9 danos | 2,88 | 1,35 |
| 6 `defeat` | 3,00 | 0,48 |
| 2 `move` | 0,28 | 0,28 |
| 2 `pull` | 0,664 | 0,46 |
| 3 `splash` + 2 `dirty` | 0,96 | 0,45 |
| fim de `_animate` | 0,30 | 0,15 |
| vitória | 0,70 | 0,45 |
| **Total** | **10,58** (bate com a medida) | **≈ 4,58 s** (teto 5,0) |

As outras fases de 4 caem na mesma proporção (~43 %); o test-writer remede todas depois do
P37. Se alguma passar de 5,0 s, a alavanca seguinte é `STEP` (0,15 → 0,13), nunca cortar
assinatura nem encurtar `_slide`.
