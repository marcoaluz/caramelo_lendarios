# C. Proposta da trilha de progressão (mapa de capítulos) — Caramelo e os Lendários

Data: 2026-12-15 · Autor: análise de leitura (nenhum arquivo existente foi alterado; nenhuma arte
gerada; Godot e `tools/*.sh` não foram executados) · Alvo: **P52** (e a parada **A4**), com ganchos no P51.

Fontes internas lidas: `CLAUDE.md`, `docs/ESTILO_ARTE.md` (v3.0), `docs/PLANO_PRODUTO.md`,
`docs/PROMPTS.md` (P51, P52, P53, A4), `docs/PROGRESSAO.md` (§17, §18, §21), `docs/capitulos/cap1–3.md`,
`docs/CHEFES.md`, `art/manifesto.json`, `art/creditos.csv`, `scripts/level_loader.gd`,
`scripts/ui/chapters_screen.gd`, `levels_screen.gd`, `chapter_art.gd`, `scenes/preview/card_preview.tscn`,
`assets/` (fundos, tiles, UI) e `project.godot`.

**Regra de leitura:** em todo o documento, **FATO** = está no repositório ou numa fonte citada;
**OPINIÃO** = recomendação desta análise, a decidir pelo Marco.

---

## 0. Resumo executivo

1. **Uma trilha vertical contínua, de baixo para cima**, com três seções (Mata, Rio, Interior) e dois
   ramais laterais (Treino e Desafio do Dia). Caramelo sobe a trilha; a câmera abre na fase atual.
2. **Cenário por faixas, não por fase:** 3 faixas pintadas por capítulo (início/meio/fim) emendadas por
   névoa desenhada por código, mais um degradê de "hora do dia" aplicado por `modulate`. Um único dia
   atravessa o jogo: **Mata = manhã→tarde; Rio = tarde→crepúsculo; Interior = anoitecer→noite→amanhecer.**
3. **Dados separados da apresentação:** `data/mapa.json` (posições, gerado por ferramenta, como o P52 já
   pede) + `data/trilha_cenario.json` (faixas, tons, adornos). **O perfil não muda** (`liberadas` e
   `stars` já bastam para calcular todos os estados).
4. **Custo de arte:** ≈ 54 créditos Ludo (por tentativa, 3 variações por peça) para o **lançamento**
   (Treino + Mata + Rio) e ≈ 72 com o Interior; ~70 e ~95 com retrabalho. Saldo hoje ≈ 469.
   Reaproveita o que já está aprovado: `mata_manha_v3`, `rio_tarde_v3`, tile de trilha, `caramelo_idle_v3`,
   os 12 guardiões parados, cadeado, estrelas, botão redondo, painel, pegada.
5. **Achado importante:** o **lançamento não tem O Interior** (`LAUNCH_CHAPTERS = 3`: Treino, Mata, Rio).
   A trilha de lançamento termina no Rio; o Interior é prioridade 2 de arte.
6. **Antes de codar o P52**, um protótipo "PROVISÓRIO" (seção 8) para o Marco aprovar a sensação da
   trilha, sem arte final.

---

## 1. Pesquisa de referências de UX

Buscas feitas: 8 (modo standard) + 2 leituras de página. **Limite honesto:** as buscas não trouxeram
material verificável sobre Gardenscapes, Homescapes e Toon Blast, nem sobre animações de transição de
capítulo ou de desbloqueio em nenhum jogo. O que está marcado FATO abaixo vem de fonte citada; o resto é
OPINIÃO ou experiência geral de design.

### 1.1 O que as fontes dizem (FATO)

| # | Fato | Fonte |
| --- | --- | --- |
| F1 | O formato **vertical** é o mais popular em mapas de jogos de celular; combina com telas estreitas; novos níveis entram "por cima"; regiões podem ser feitas de forma independente | https://gamedeveloper.com/production/mobile-game-maps-which-format-is-right-for-you |
| F2 | No vertical não há zoom e o movimento horizontal é travado; o **caminho precisa se emendar suavemente entre regiões**, e a emenda pode ser disfarçada com degradê de cor do chão, névoa ou nuvens | mesma fonte |
| F3 | Mapa "tradicional" (um mundo grande) dá senso de lugar, mas é **caro** (zoom até ~3×3 telas), difícil de estender e ruim em tela pequena; formatos de "ilhas" são mais baratos e fáceis de estender | mesma fonte |
| F4 | Parâmetros de especificação de um mapa: resolução popular **1080×1920**; **largura da estrada determina o tamanho do nó**; "densidade de nós" = nós visíveis por tela; comprimento da zona em alturas de tela (ex. ×1,5 ou ×2; ×1,5 comporta 15–25 fases); comprimento da zona **pesa no orçamento**; o tipo de transição entre zonas muda o planejamento | https://gamedeveloper.com/design/all-the-saga-map-specifications-you-should-know |
| F5 | No Candy Crush Saga, quando o jogador rola muito para cima, **aparece um ícone que o leva de volta à fase atual** (analisado como padrão de sites bem aplicado ao jogo). A mesma análise critica que os critérios de vitória da fase ficam escondidos atrás de um ícone pouco claro | https://thenextweb.com/news/what-designers-can-learn-from-candy-crushs-brilliant-ux |
| F6 | A King relata ter atualizado o mapa em 2022 "para legibilidade e navegação", com recursos que **aparecem no mapa só quando relevantes** (relato de um designer da King, via Game Developer) | https://gamedeveloper.com/business/ux-insights-how-king-com-is-shaping-the-future-of-match-3-part-1- |
| F7 | O mapa em trilha ("saga map") funciona bem quando o jogo tem um laço que **deixa o jogador confortável em esperar quando trava**; rende pior em gêneros de habilidade | https://www.gamedeveloper.com/design/rethinking-progression-in-mobile-puzzle-games |
| F8 | Guia de implementação de mapa de fases: **regras de acesso ficam nos dados; coordenadas e animações decorativas ficam na camada de visão** | https://www.seeles.ai/resources/blogs/how-to-add-a-connected-level-selection-world-to-an-existing-match-3-puzzle-game-with-ai |
| F9 | Relato de desenvolvedor: quando o próximo nível só "ficava habilitado" (cinza para preto), o desbloqueio **não era percebido**; o conserto foi dar pistas claras de meta e de desbloqueio | https://feitizogames.itch.io/geodessey/devlog/56371/designing-a-level-select-interface |
| F10 | Estados de nó comuns em jogos indie: cadeado para bloqueado, estrela para concluído; um mapa em nós "dá ideia de jornada" | mesma fonte (F9) e https://kidscancode.org/godot_recipes/4.x/ui/level_select/index.html |
| F11 | Android: alvo de toque de **no mínimo 48×48 dp**, separados por **8 dp** ou mais; o ícone pode ser menor se o alvo tiver preenchimento | https://support.google.com/accessibility/android/answer/7101858 |
| F12 | Recortes de tela (câmera/notch): não pôr conteúdo importante nem controles de toque fino na área do recorte | https://developer.android.com/develop/ui/views/layout/display-cutout |
| F13 | Godot: `DisplayServer.get_display_safe_area()` devolve o retângulo seguro (Rect2i, em pixels da tela) | https://docs.godotengine.org/en/stable/classes/class_displayserver.html |
| F14 | Godot: GPUs de celular são limitadas por energia e por preenchimento de pixels (*fill rate*); a doc sugere testar com janela pequena para saber se o gargalo é preenchimento; no 2D os itens parecidos são agrupados em lote | https://docs.godotengine.org/en/stable/tutorials/performance/gpu_optimization.html |
| F15 | Relato isolado (exportação web, Android médio): agrupar sprites em atlas (`AtlasTexture`) reduziu chamadas de desenho de 240 para 38 numa cena de batalha. **Anedótico**, não é doc oficial | https://forum.godotengine.org/t/godot-4-web-export-stutters-on-mobile-its-probably-your-art-pipeline-not-your-code-31fps-to-60fps-benchmarks-inside/143268 |
| F16 | Royal Match organiza o progresso em **áreas** do castelo que agrupam fases; o conteúdo "renova" o cenário conforme o jogador avança (resumo secundário, não verificado em detalhe) | https://www.gamigion.com/royal-match-level-design-insights/ |

### 1.2 Princípios extraídos (sem copiar layout nem identidade)

| # | Princípio | Tipo | Base |
| --- | --- | --- | --- |
| P1 | **Rolagem vertical, retrato, sem zoom.** Nosso jogo já é 720×1280 em pé e travado em retrato | FATO (F1) + OPINIÃO | F1, `project.godot` (`handheld/orientation=1`) |
| P2 | **A fase atual é o centro da tela ao abrir**, com folga para ver o que vem adiante; quem rolou longe tem um botão de retorno que aparece só quando precisa | FATO (F5) + OPINIÃO (posição 62%) | F5 |
| P3 | **Três estados bem distintos de nó e um quarto (especial)**, nunca só por cor: forma, ícone e brilho também mudam (daltonismo já é regra no `ESTILO_ARTE` §7.1) | OPINIÃO | F9, F10, `ESTILO_ARTE` |
| P4 | **Desbloqueio é um evento visível**, não uma troca silenciosa de cor | FATO (F9) | F9 |
| P5 | **Emenda entre regiões é planejada**: ponto de entrada e de saída da trilha fixos por capítulo; névoa/degradê cobre a costura | FATO (F2, F4) | F2, F4 |
| P6 | **Arte por faixa/zona, não por fase**: o custo cresce com o comprimento da trilha, então é preciso segurar o número de faixas | FATO (F4) + OPINIÃO | F3, F4 |
| P7 | **Dados do jogo e dados da apresentação separados**: mapa muda sem tocar em regra ou perfil | FATO (F8) | F8 |
| P8 | **A trilha precisa de "o que fazer quando trava"** (Treino, Desafio do Dia, Infinito): o mapa sozinho não segura quem empaca | FATO (F7) + OPINIÃO | F7 |
| P9 | **Recursos aparecem quando relevantes** (botão de retorno, balão da fase, faixa de novidades): menos ruído permanente | FATO (F6) | F6 |
| P10 | **Alvos ≥ 48 dp, respiro ≥ 8 dp, nada de toque fino no recorte** | FATO (F11, F12) | F11, F12 |
| P11 | **Custo de GPU vem de preenchimento**: poucas camadas grandes e translúcidas; atlas para adornos; animar poucos itens | FATO (F14) + OPINIÃO | F14, F15 |
| P12 | **Atenção ao critério da fase na trilha**: não esconder o objetivo atrás de ícone obscuro (já resolvido no P53 com a faixa de ícones; reaproveitar no balão do nó) | FATO (F5, crítica) | F5 |

**Não encontrado nas fontes (portanto OPINIÃO nossa, a testar no protótipo):** posição ideal do nó atual
na tela (62% da altura), duração das animações de desbloqueio e de transição de capítulo, espaçamento
vertical de 144 px entre nós, uso de cameos de personagens na trilha.

---

## 2. Proposta visual para o Caramelo e os Lendários

### 2.1 Conceito: "A trilha dos Lendários"

**Uma trilha de terra batida que sobe pela mata, pelo rio e pelo interior**, pintada à mão (aquarela e
guache, luz suave e quente, regras do `ESTILO_ARTE` §1 e §7.2). Os nós são **pedras de rio lisas**
assentadas na trilha (mesma família das "pedra de rio lisa" dos botões, `ESTILO_ARTE` §8). O Caramelo
senta sobre a pedra atual. Conforme o jogador vence, **a mata "se cura" atrás dele** (toco vira broto,
cerca vira flor): é a mesma narrativa que o jogo já conta (os invasores abrem clareiras e levam a cidade
para dentro da mata; os guardiões do folclore devolvem; o texto de vitória já é "A mata está a salvo!").

**Rolagem vertical, de baixo para cima** (OPINIÃO, apoiada em F1). Justificativa:

- O jogo é retrato travado e 720×1280; a tela estreita pede trilha em coluna (F1).
- Subir a trilha casa com "adentrar a mata" e com o genérico do gênero (novas fases entram por cima, F1);
  dá para adicionar um capítulo novo sem mexer nos anteriores (F1, F3).
- O polegar rola para cima (gesto natural) para ver o que vem pela frente; o passado fica embaixo.
- Rolagem horizontal obrigaria a trilha a "andar de lado" numa tela de 720 de largura: só 5 a 6 nós por
  tela, e o gesto conflita com o recuo de tela do Android (gesto de voltar nas bordas).
- **Contra** (para registrar): a ordem de leitura de textos fica de cima para baixo enquanto a trilha sobe;
  resolvido deixando os nomes nos balões (que se leem normalmente) e nos adornos.

### 2.2 Geometria e conexão visual

- **Coluna da trilha: 720 de largura**, centrada, `x ∈ [150, 570]` para os centros dos nós (margem lateral
  de 150 para os adornos e para a mão do jogador não cobrir o nó ao rolar).
- **Serpentina:** os centros seguem `x(i) = 360 + A·sin(2π·i/T + φ)`, com `A ≈ 170` e `T ≈ 7` nós, `φ`
  diferente por capítulo, mais um desvio determinístico pequeno (±16 px, semente fixa) para parecer feito
  à mão. A ferramenta que gera `data/mapa.json` garante: distância entre centros ≥ 144 px, nenhum cruzamento
  e nenhum nó a menos de 150 px do eixo lateral.
- **Espaçamento vertical médio: 144 px** entre nós consecutivos (comprimento real da curva ≈ 180 px).
  Isto dá **≈ 7 nós por tela de 1280** (a literatura dá 15–25 fases em 1,5 telas, F4, mas com nós menores;
  nossos nós grandes de 104 px pedem folga). Capítulo de 20 fases ≈ 3.300 px ≈ **2,6 telas**.
- **Caminho:** uma `Curve2D` por capítulo passando pelos centros (tangentes de Catmull-Rom calculadas por
  código), desenhada com duas `Line2D`:
  - **trecho percorrido** (do início até o nó atual): textura contínua de terra batida, reaproveitando
    `assets/tiles/trilha/trilha_1_v3.png` (256×256, aprovado, sem emenda) em `texture_mode = TILE`,
    largura 56 px, com um contorno sépia (`#3A2A20`, 35%) 8 px mais largo por baixo;
  - **trecho à frente:** **pontinhos de pedrinha/pegada** desenhados à mão por código (círculos de 10 px,
    espaçados 28 px, cor terra `#B5895A` a 70%), como o `ESTILO_ARTE` §7.2 pede ("trilha pontilhada").
    Um único `_draw` (≈ 300 círculos), redesenhado só quando o estado muda.
- **Portão de estrelas e portal** ficam nas pontas do capítulo (seção 4.3).

### 2.3 Tipos de nó

Todos os nós são o mesmo componente (`trail_node`), com `kind` vindo de `data/mapa.json`.

| Tipo | Quando | Visual (aquarela) | Tamanho do toque |
| --- | --- | --- | --- |
| **comum** | toda fase de campanha | pedra lisa 104 px com o número em Baloo 2 (estilo P50); 1–3 estrelas penduradas embaixo (as mesmas `ui_estrela_cheia/vazia`) | 104×104 |
| **marco** (nó-estrela) | fases 5, 10 e 15 de cada capítulo (3 por capítulo) | a mesma fase, mas com uma **placa-poste** ao lado mostrando "N/15★" (soma de estrelas do capítulo até ali, `Economy.chapter_stars`). **Não é mecânica nova:** só mostra dado que já existe | 104×104 (+ poste ignora toque) |
| **prova / chefe** | última fase do capítulo (c1-20, c2-20, c3-20) | pedra grande 144 px com arco de raízes/cipó e a silhueta do invasor mais forte do capítulo atrás. **Hoje é "prova final"** (o chefe real é o P40, ainda bloqueado e sem aprovação do Marco): em `mapa.json` o campo `kind` é `"prova"` e vira `"chefe"` por dado quando o P40 sair | 144×144 |
| **treino** | as 10 fases do Treino (`cap0_prototipo`) | **clareira lateral** no começo da trilha, à esquerda da primeira fase da Mata: uma plaquinha "Treino" e uma pedra pequena que abre a lista do Treino. Fora da trilha principal, como o P52 manda | 104×104 |
| **desafio** | Desafio do Dia | **lanterna/fogueirinha** no ramal à direita do nó atual, com "!" quando há desafio novo e "★★☆" quando feito (lê o estado que o P51 já mostra). Não é fase da trilha; aparece junto da seção que o jogador está vendo | 104×104 |

Dúvida registrada: "Infinito" também poderia ter um ramal (placa de madeira "Infinito" depois de vencer A
Mata), mas não faz parte do pedido; ficaria para o P52b.

### 2.4 Estados

Calculados por uma **função pura** a partir do perfil (nada novo gravado):
`state(id) = bloqueada | atual | disponivel | vencida(n★)`, onde `atual` = primeira fase em `liberadas`
sem vitória (no capítulo mais avançado aberto); `disponivel` = liberada, sem vitória, que não é a atual
(raro: modo Teste/debug, migração v0); `vencida` = `stars[id] ≥ 1`.

| Estado | Pedra | Adorno | Outros sinais (não só cor) |
| --- | --- | --- | --- |
| **bloqueada** | pedra acinzentada, 60% dessaturada (`ESTILO_ARTE` §8 "desativado") coberta de folhas; `ui_cadeado` pequeno | "ferida" do capítulo visível (toco, cerca de grileiro, placa de invasor) | sem número em destaque; toque faz a pedra tremer e mostra "Vença a fase N" (reaproveita `_locked_line` do `chapters_screen`) |
| **atual** | pedra colorida com **anel dourado** (`#E8B64A`) suave e o Caramelo (`caramelo_idle_v3`) sentado em cima | adorno ainda "ferido" | **destaque discreto**: o anel respira (escala 1,00→1,05 em 1,6 s) e há brilho quente; **só este nó anima** |
| **disponivel** | colorida, sem anel e sem Caramelo | ferido | número e contorno normais |
| **vencida** | pedra com **musgo e florzinhas** por cima; 1–3 estrelas douradas | adorno **curado** (broto, flor, cogumelos) | estrelas cheias/vazias contam a nota; a estrela "vazia" convida a rejogar sem apitar |
| **especial** (prova/chefe, marco) | maior ou com poste/arco | silhueta do invasor ou placa | prova: coroa/chifre de raiz acima da pedra, mesmo quando bloqueada |

Teste em escala de cinza (regra do `ESTILO_ARTE` §7.1): bloqueada < disponível < atual (com anel claro) <
vencida (estrelas claras) devem se distinguir **só por valor e forma**.

### 2.5 Elementos decorativos do folclore por capítulo

Todos usam **só o que já existe na narrativa e no elenco** (guardiões, invasores, terrenos), sem lendas novas.
Cada capítulo traz um **cameo do guardião novo** ao lado da fase em que ele estreia (dado em
`mapa.json`: `cameo`), usando as imagens paradas já aprovadas em `assets/sprites/<id>/`; fica **silhueta
escura** até a fase ser vencida e depois ganha cor (efeito por `modulate`, custo zero de arte).

| Capítulo | Adornos de ambiente (ferido → curado) | Cameos de guardião (fase em que estreia) |
| --- | --- | --- |
| **A Mata** | toco de árvore cortada → broto; cerca de grileiro com faixa → cerca coberta de flores; placa de "proibido" → cogumelos; trator parado (silhueta, fases 12–20) → clareira com borboletas; riacho com pontezinha de pedra (as duas fases com rio, c1-06 e c1-18); pegadas viradas (`pegada_v3`, já aprovada) perto da c1-07; brasa suave junto à trilha a partir da c1-13 (Boitatá) | Caramelo (01, ele mesmo), Saci (04, redemoinho de folhas), Curupira (07, pegadas), Batatão (10), Boitatá (13, brilho de brasa) |
| **O Rio** | vitórias-régias, cachoeira ao fundo (já no `rio_tarde_v3`); manchas de lama e óleo no trecho do garimpo (c2-05 a c2-07, 13, 17, 19, 20: as fases de "rio sujo decisivo") → água limpa depois; balsa de garimpeiro → vitória-régia; drone cruzando o céu (c2-11 a 13); luzinhas rosa-lilás do Boto | Iara (01), Galafuz (04, luzinha ciano nas poças), Boto (08), Cobra Grande (14, ondulação) |
| **O Interior** | casa de taipa, cerca, ipê amarelo, montanhas azuladas, lua cheia, vaga-lumes, janelas com luz quente; fogueira/brasa da Mula (05–08, 18); luz fria artificial do Influencer (09–11, sem marca nem tela com texto); bolinhas douradas da Mãe-de-Ouro (12–14) | Lobisomem (01, silhueta com lua), Mula sem Cabeça (05), Mãe-de-Ouro (12) |

Adornos de cena ("ferido"/"curado") vêm de **uma folha de adornos por capítulo** (seção 6). O gatilho
é o estado do nó mais próximo (vencida → curado), então não precisa de dado novo.

### 2.6 Animações leves (poucas e baratas)

Regra: **no máximo 3 animações simultâneas na tela** e **nada rodando fora da tela**.

| # | Animação | Como | Custo |
| --- | --- | --- | --- |
| A1 | Caramelo respirando no nó atual | `caramelo_idle_v3` (12 quadros, 8 fps, já aprovado) em `AnimatedSprite2D`; pausa quando o nó sai da tela | 1 sprite |
| A2 | Anel do nó atual respira | `Tween` em loop (escala 1,00→1,05→1,00, 1,6 s), só no nó atual | 1 tween |
| A3 | **Caramelo anda até o próximo nó** (depois de vitória nova) | desloca-se ao longo da `Curve2D` em 0,8–1,2 s com 3 pulinhos (squash and stretch por código), pegadinhas pontilhadas que viram "caminho pisado" | 1 tween + 1 sprite |
| A4 | **Conclusão do nó** | pedra "pega" musgo/flor (escala 0→1 com retorno, 0,35 s) e as estrelas caem (mesmo gesto do P53, ≤ 0,6 s) | 3–4 sprites, 1 vez |
| A5 | **Desbloqueio do próximo nó** | cadeado encolhe e some, a pedra "dá um pop" (1,0→1,12→1,0 em 0,3 s), 8 folhas em `CPUParticles2D` por 0,6 s | 1 emissor, 1 vez |
| A6 | Partículas de ambiente | `CPUParticles2D`, **≤ 12 partículas**, **um** emissor por faixa **visível** (pólen/folhas, vaga-lumes, brasas, gotas); parados fora da tela | ≤ 2 emissores |
| A7 | Cameo vivo (opcional) | o drone cruza o céu do Rio num laço de 14 s; o Saci gira folhas na c1-04 | ≤ 1 sprite por vez |

Fora do escopo: parallax de múltiplas camadas, shaders de água e animação de chuva em tela inteira. Se o
Marco pedir parallax depois, usar **uma** camada de primeiro plano (borda de folhagem lateral) com fator
1,06 (custa um sprite e é a camada translúcida mais barata).
Opção de acessibilidade: criar `reduzir_animacao` em `Settings` (o arquivo de ajustes já existe e é
separado do perfil); com ela ligada, A2, A5, A6 e A7 ficam desligadas e A3 vira "teleporte com fade".

---

## 3. Evolução do cenário dentro do capítulo

### 3.1 Técnica: faixas contínuas, hora do dia por código

**Faixas.** Cada capítulo usa **3 faixas** (mínimo; 4 a 5 só se o Marco quiser mais variedade), cada uma
no formato que a Ludo já entrega para fundo (**1168×2032**, vertical, opaca). Exibidas em 720 de largura,
cada faixa tem **≈ 1.253 px lógicos** de altura; três faixas com 200 px de emenda cobrem **3.359 px**,
que é o capítulo inteiro (3.276 px, seção 5.3). Em tablet (viewport 960 de largura) a faixa é escalada
até cobrir a largura (fator 0,82 sobre o original, ainda é redução).

**Emenda.** Cada faixa nasce com o **terço de cima e o de baixo em névoa pálida** e centro calmo (mesma
"área calma" que o tabuleiro já exige, `ESTILO_ARTE` §7.2). Em cima da emenda de 200 px entra uma **faixa
de névoa por código** (um `GradientTexture2D` de 1×64 px esticado, branco-azulado `#CDEFEA` com alfa 0→0,85→0),
sem imagem nenhuma. É o recurso que F2 descreve (névoa/degradê na costura).

**Hora do dia por código.** Um `Gradient` (por capítulo, em `trilha_cenario.json`) mapeia `t ∈ [0,1]`
(posição da câmera dentro do capítulo, ou progresso de fases) para uma cor aplicada ao `modulate` do nó
que contém as faixas, e a **mesma cor suavizada** a um `ColorRect` de luz por cima (opcional, 12% de alfa).
- **Contínuo:** a cor final de um capítulo é idêntica à inicial do seguinte (testável, ΔRGB ≤ 0,02).
- **Limite honesto (OPINIÃO):** `modulate` sozinho muda a luz em até ~25%; **não transforma manhã em
  noite** sem ficar "sujo". Por isso as **pontas do espectro são pintadas** (faixa de tarde dourada, faixa
  de noite), e o degradê só faz a transição entre elas. Uma opção sem crédito de arte, a validar no
  protótipo: um *shader* de 10 linhas (`mix` para `azul-noite #22325A` + dessaturação) no mesmo nó.
- Custo por quadro: zero de CPU relevante (uma cor por mudança de scroll) e nenhuma camada translúcida
  extra além da névoa (F14: preenchimento é o gargalo).

**Carga.** Só as faixas do capítulo visível e do vizinho ficam em memória (`ResourceLoader.load_threaded_request`
ao chegar a 1,5 tela de distância). Limite de **4 faixas carregadas** ao mesmo tempo.

### 3.2 A Mata (Capítulo 1), 20 fases, exemplo concreto

Posição `t = (n−1)/19`. Dia da Mata: **manhã → meio-dia → fim de tarde**.

| Trecho | Fases (conteúdo de `cap1.md`) | Hora e luz | Vegetação e terreno | Elementos narrativos | Partículas e clima |
| --- | --- | --- | --- | --- | --- |
| **Início** `t 0–0,30` | 01–06: Caramelo, Saci (04), turista e primeiro rio (06) | **Manhã** (a faixa `mata_manha_v3` que já existe): raios de sol dourados, névoa baixa, `modulate` (1,00 1,00 1,00) | borda da mata; clareiras abertas pelo lenhador; terra exposta; samambaias novas | tocos, cerca de grileiro, placa de proibido (feridos); redemoinho de folhas do Saci (04); riacho com pontezinha (06) | névoa baixa fixa; **pólen** (A6) |
| **Meio** `t 0,30–0,65` | 07–13: Curupira (07), Batatão (10), trator (12), Boitatá (13) | **Meio-dia e começo da tarde**: luz alta salpicada, verde mais saturado (`modulate` 1,03 1,03 0,96) | mata fechada, raízes enormes, trilha sumindo entre samambaias | **pegadas viradas** (Curupira); marcas de bola de fogo no chão (10); silhueta do trator parado (12); primeira **brasa** junto à trilha (13) | **folhas** caindo; brilho de brasa discreto (aditivo, 1 sprite) a partir da 13 |
| **Fim** `t 0,65–1,00` | 14–20: Boitatá e combos, Prova da Mata | **Fim de tarde**: luz laranja-suave `#F09A5B`, sombras longas, céu quente (`modulate` 1,00 0,86 0,70) | coração da mata, clareira final aberta para a Prova | mata "curada" atrás do jogador (flores nos adornos das fases vencidas); **vapor sobre o riacho** na 18 ("Beira do rio em fogo"); clareira com trator e faixa amarela na 20 | **brasas** em baixa quantidade; **pétalas** (40, 1,5 s) ao concluir o capítulo (seção 4) |

**Clima em momentos especiais (poucos):** (1) fase 01, "bom dia": raio de luz mais forte e névoa; (2) fase
18, vapor; (3) conclusão do capítulo, pétalas e céu se abrindo. Sem chuva (o `ESTILO_ARTE` guarda "chuva
na mata" para a onda 7).

### 3.3 O Rio (Cap. 2) e O Interior (Cap. 3): tabelas curtas

Continuidade do dia: a Mata termina no **fim de tarde**; o Rio começa na **tarde dourada**; o Rio termina
em **crepúsculo**; o Interior começa em **anoitecer**, atravessa a noite de lua cheia e termina em
**amanhecer**. (Decisão a registrar: o `ESTILO_ARTE` §7.2 hoje diz "Cap. 3 dia e noite"; esta proposta
transforma "dia" em "anoitecer de roça" e fecha com amanhecer. Ver seção 9, risco R6.)

| Capítulo | Trecho (fases) | Hora e luz | Cenário | Elementos narrativos | Partículas/clima |
| --- | --- | --- | --- | --- | --- |
| **O Rio** | 01–07 Iara, Galafuz, rio sujo | tarde dourada | margem com vitórias-régias e água turquesa; do 05 ao 07 o garimpo suja a água (manchas de lama e óleo `#7A6A45`/`#4D4A3A`) | balsa de garimpeiro; Iara (01); luzinha ciano do Galafuz (04) | reflexos dourados; **bolhas** |
| | 08–15 Boto, drone, Cobra Grande | fim de tarde laranja → rosa | `rio_tarde_v3` (cachoeira ao fundo); água de novo limpa depois do garimpo | drone cruza o céu (11–13); ondulação da Cobra Grande (14–15); luzinhas rosa-lilás do Boto (08–10) | **bruma** da cachoeira |
| | 16–20 combinações e Prova | crepúsculo azul-lilás; lua nascendo na 20 | rio calmo e espelhado; margem escura | silhueta do invasor mais forte do capítulo na Prova | **vaga-lumes** (12) |
| **O Interior** | 01–08 Lobisomem, Mula, fogo | anoitecer → noite de lua cheia | roça, casas de taipa, cerca, ipês amarelos, montanhas azuladas; janelas com luz quente | Lobisomem (01, silhueta com lua); fogueira/brasa da Mula (05–08) | **vaga-lumes**, brasas |
| | 09–14 Influencer, Mãe-de-Ouro | noite funda | vilarejo dormindo, estrada de terra | luz fria artificial do Influencer (09–11, sem marca); bolinhas douradas (12–14) | brilho dourado pequeno |
| | 15–20 combinações e Prova | madrugada fria → **amanhecer** na 20 | serra ao fundo clareando | "O interior está a salvo!" com sol nascendo (conclusão do último capítulo) | névoa fria; **pétalas/centelhas** na conclusão |

**Fases noturnas dentro da trilha:** o cenário é clima, não promessa de período. O **período da fase**
(dia/noite, `meta.period`, 10 das 20 fases do Interior) aparece no nó e no balão como ícone de sol ou lua
(o `GoalStrip` já tem o item `period`; reaproveitar o mesmo ícone), então não há contradição quando uma fase
diurna aparece na parte noturna da trilha.

---

## 4. Transição entre capítulos

### 4.1 Identidade de cada travessia

Cada fim de capítulo tem um **portal** (um marco desenhado que a trilha atravessa) que também serve de
**portão de estrelas** (P28: `min_stars`; hoje todos os mínimos são 0, então o portão aparece **aberto**).

| Travessia | Nome na interface | Portal | Entrada na nova trilha |
| --- | --- | --- | --- |
| Treino → A Mata | "A Mata" | clareira que se fecha em mata densa (arco de raízes) | primeiro nó (`c1-01`), manhã |
| A Mata → O Rio | "O Rio" | arco de raízes e cipós com **a margem do rio** ao fundo; ponte de pedra | primeiro nó (`c2-01`), tarde dourada |
| O Rio → O Interior | "O Interior" | ponte de madeira sobre a cachoeira; do outro lado, a estrada de terra para o vilarejo | primeiro nó (`c3-01`), anoitecer |
| O Interior → fim | (conclusão) | porteira de roça abrindo ao amanhecer | sem capítulo novo: tela de conclusão do jogo |

Nomes e vitórias já existem em `LevelLoader.GAME_CHAPTERS` (`A Mata`, `O Rio`, `O Interior` e
`A mata está a salvo!`, `O rio está a salvo!`, `O interior está a salvo!`).

### 4.2 Mini-introdução (só com o que já existe)

Ao entrar num capítulo novo aparece **uma placa de madeira** (A4) com:

1. "Capítulo N" e o **nome** (`GAME_CHAPTERS[b].name`);
2. **medalhas dos guardiões que o capítulo libera** (`Economy.CHAPTER_UNLOCKS`: A Mata → Batatão e
   Boitatá; O Rio → Iara, Cobra Grande, Boto, Galafuz) com `Token.medal`, que já existe;
3. **uma frase curta** derivada do texto de vitória que já existe ("A mata está a salvo!" →
   "Defenda a mata."). **Texto novo mínimo, a aprovar pelo designer-regras** e a guardar em
   `data/trilha_cenario.json` (campo `intro`), não em código.

Nada de lenda nova, de personagem novo ou de enredo novo. Os chefes de `docs/CHEFES.md` **não entram**
(proposta não aprovada; P40 bloqueado).

### 4.3 Animação e fluxo

1. **Vitória da última fase** → tela de resultado (P53) com a linha já existente `Capítulo aberto: <nome>!`
   e botão **"Seguir viagem"** (texto a confirmar).
2. A trilha abre com a câmera no **portal**; o portal "abre" (cipós se afastam, 0,6 s).
3. O Caramelo **atravessa** o portal (A3, ≤ 1,2 s) e a câmera o segue num único movimento contínuo
   (0,9 s, ease-out) até o primeiro nó do capítulo novo; a **névoa de emenda** passa pela tela (0,5 s) e
   o degradê de hora do dia termina de virar.
4. A placa do capítulo **cai** (0,5 s, mola curta) com as medalhas; **toque em qualquer lugar fecha**;
   fecha sozinha em 2,5 s. Total ≤ 3,5 s.
5. O nó novo recebe o anel de "atual" (A2) e o desbloqueio (A5) toca uma vez.

**Quando tocar:** só na sessão em que o capítulo abriu (variável em memória de `Main`, igual ao que o
`open_due_chapters` já devolve). Se o jogador fechar o app antes, perde só o enfeite, nunca progresso.
Alternativa (se o Marco quiser "visto" persistente): gravar `intro_visto` em `Settings` (arquivo de ajustes
separado), **nunca no perfil**.

### 4.4 Conclusão do capítulo

- Pétalas/centelhas (40 partículas, 1,5 s), o adorno final "cura" (a clareira da Prova se enche de flores),
  o nó de prova ganha **coroa** de estrelas somadas (`Economy.chapter_stars` / máximo).
- Capítulo concluído com 3★ em tudo ganha um **selo** discreto no portal (OPINIÃO, opcional; só dado derivado).

### 4.5 Lançamento sem O Interior

Com `launch_chapters` (`LAUNCH_CHAPTERS = 3`) a trilha tem **Treino + Mata + Rio**. O topo do Rio mostra um
**portal fechado e sombreado** com a lua e a placa "Em breve" (texto novo, a aprovar), não clicável,
sem promessa de data. Não gerar arte do Interior para esse build (prioridade 2, seção 6).

---

## 5. Navegação no celular

### 5.1 Câmera, retorno e inércia

- **Abre na fase atual**, com o nó atual a **62% da altura** da tela contando do topo (ou seja, mais
  espaço acima, onde está o que vem pela frente). Se `atual` não existe (tudo vencido), abre no portal final.
- **"Voltar à fase atual":** botão redondo (`ui_botao_redondo`, 96×96), canto inferior direito acima da
  safe area; **fade-in 0,2 s** quando o centro do nó atual está a mais de **0,6 × altura da tela** do
  centro da vista; toque rola em 0,5–0,8 s (duração proporcional à distância, ease-out). Ícone novo de
  pegada (seção 6).
- **Chips de capítulo** no topo, discretos: `Mata · Rio · (Interior)`. Toque rola até a seção (mesma animação).
  Evita rolar 3.300 px × 3 à mão (60 fases).
- **Inércia:** primeira escolha, `ScrollContainer` do Godot, que já trata arrasto por toque e tem zona
  morta (`scroll_deadzone`). **A validar no protótipo** (não confirmei na documentação se a inércia do 4.7
  é suficiente): se a sensação for ruim, câmera própria (`Node2D` + `Camera2D`) com velocidade amortecida
  (`v *= pow(0.04, dt)`, corte abaixo de 8 px/s) e limites nas pontas.
- **Arrasto vs toque:** deslocamento > 10 px antes de soltar cancela o toque no nó. O nó reage ao **soltar**.
- **Toque no nó:** `atual` → inicia a fase direto (um toque); `vencida`/`disponível` → balão da fase
  ancorado ao nó (nome, melhor ★, faixa de objetivo do P53, botão "Jogar"); `bloqueada` → tremida e dica.
  (OPINIÃO: evita rejogar sem querer e põe o objetivo à vista, crítica F5.)

### 5.2 Áreas de toque e densidade

- **Nó comum 104×104 px lógicos; prova 144.** Em 720 de base uma tela de 360 dp tem 2,0 px lógicos por dp
  e uma de 412 dp tem 1,75; então 48 dp = **84 a 96 px lógicos**. Regra: **alvo ≥ 96×96** (F11) e
  **espaço ≥ 16 px (8 dp)** entre áreas de toque. Com espaçamento de 144 px e nó de 104, o respiro é 40 px.
- Adornos e cameos têm `mouse_filter = IGNORE`: **nunca roubam toque**.
- Botões de HUD (voltar, chips, "voltar à fase atual"): ≥ 96 px.

### 5.3 Proporções, tablets, safe area, orientação

- `project.godot`: base 720×1280, `stretch/mode = canvas_items`, `aspect = expand`, retrato. Com `expand`
  o viewport lógico varia de **960×1280 (3:4, tablet)** a **720×1680 (9:21)**; 9:16 = 720×1280;
  9:19,5 ≈ 720×1560.
- **Mundo da trilha: coluna fixa de 720, centrada**; nada ancorado a "1280" de altura. HUD ancora em cima e
  embaixo. Em tablet (viewport 960) a coluna fica no centro e as faixas de fundo cobrem a largura
  (`KEEP_ASPECT_COVERED` na horizontal), com borda de folhagem nas laterais.
- **Safe area:** `DisplayServer.get_display_safe_area()` (F13), convertido de pixels da tela para o espaço
  lógico (proporção `tela_física / viewport_lógico`); margem superior mínima 24 px e a mesma dos botões de
  HUD (F12: sem toque fino no recorte). Criar um único `SafeArea.margins()` e reaproveitar nas outras telas.
- **Orientação:** retrato travado (já está). Paisagem fora do escopo; tablet em paisagem mostra a coluna
  centrada se o sistema girar (aceito).
- **Capítulo medido em telas:** 20 fases ≈ 3.276 px ≈ **2,6 telas em 9:16** e 1,95 em 9:21.

---

## 6. Especificação de assets (NÃO gerar)

Todos em aquarela/guache (`ESTILO_ARTE` v3.0), sem texto nas imagens, sem nomes de obra/estúdio nos
prompts (`ESTILO_ARTE` §9). Tamanhos em múltiplos de 2. Estimativa de créditos: imagem ≈ **0,5–1,5 por
variação**; adotei **3 variações por peça**; faixas grandes ≈ 1,2/variação, peças pequenas ≈ 0,8.
Gerar só pela skill `/gerar-arte` depois da parada **A4** (aprovação do Marco).

### 6.1 Já existe e será reaproveitado (0 crédito)

| Recurso | Arquivo | Uso na trilha |
| --- | --- | --- |
| Faixa A Mata (manhã) | `assets/backgrounds/mata/mata_manha_v3.png` (1168×2032, aprovada) | **faixa 1 da Mata** |
| Faixa O Rio (tarde, cachoeira) | `assets/backgrounds/rio/rio_tarde_v3.png` (1168×2032, aprovada) | **faixa 2 do Rio** |
| Terra batida (tile) | `assets/tiles/trilha/trilha_1_v3.png` (256×256, aprovado) | textura da `Line2D` percorrida |
| Pegada | `assets/tiles/overlay/pegada_v3.png` | adorno da c1-07 |
| Caramelo parado | `assets/sprites/caramelo/caramelo_idle_v3.png`+`.tres` (12 quadros) | token sobre o nó atual |
| 12 guardiões parados | `assets/sprites/<id>/…_parado_v3` (via `ArtCatalog`) | cameos (silhueta → cor) |
| Cadeado, estrelas, botão redondo, painel, ícones | `assets/ui/` | nó bloqueado, estrelas, botão de retorno, balão |
| Moldura de madeira/papel e fontes | `assets/ui/painel.png`, Baloo 2, Nunito | balão da fase e placa |

Não reaproveitar: `fundo_menu` e fundos v1 (obsoletos) nem `fundo_cap3_dia/noite` pendentes do manifesto,
que foram escritos no estilo antigo (v1/v2): **refazer em v3** (a trilha as substitui).

### 6.2 Relação com o manifesto atual

- **A4** (placas de madeira, fundo do mapa por capítulo, nós da trilha, ícones do objetivo) continua a parada
  certa; esta proposta **detalha o "fundo do mapa por capítulo" como 3 faixas** em vez de 1 imagem.
- `mapa_capitulos` (onda 7, pendente, 1080×1920, "vista aérea") **não comporta 60 nós**; sugestão:
  marcá-la **"substituída por `trilha_*`"** ao aprovar o protótipo (decisão do Marco; o doc-keeper registra).
- `fundo_cap3_dia`/`fundo_cap3_noite` (pendentes, v1) viram `trilha_interior_f1..f3` (abaixo).

### 6.3 Peças novas (prioridade 1 = lançamento; 2 = Interior e extras)

| id sugerido | Dimensão (px) | Composição | Finalidade | Transp. | Tileável | Prio. | Créditos (3 var.) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `trilha_mata_f2` | 1168×2032 | mata fechada, meio-dia, raízes, samambaias; **terços de cima e de baixo em névoa pálida**, centro calmo | faixa 2 da Mata | não | não | 1 | 3,6 |
| `trilha_mata_f3` | 1168×2032 | fim de tarde laranja `#F09A5B`, clareira final aberta, sombras longas | faixa 3 da Mata | não | não | 1 | 3,6 |
| `trilha_rio_f1` | 1168×2032 | margem, tarde dourada, vitórias-régias, água turquesa | faixa 1 do Rio | não | não | 1 | 3,6 |
| `trilha_rio_f3` | 1168×2032 | crepúsculo azul-lilás, rio espelhado, lua nascendo | faixa 3 do Rio | não | não | 1 | 3,6 |
| `trilha_interior_f1` | 1168×2032 | roça ao anoitecer: casas de taipa, cerca, ipês, montanhas azuladas | faixa 1 do Interior | não | não | 2 | 3,6 |
| `trilha_interior_f2` | 1168×2032 | noite de lua cheia, vilarejo, janelas quentes, vaga-lumes | faixa 2 | não | não | 2 | 3,6 |
| `trilha_interior_f3` | 1168×2032 | madrugada fria, serra clareando, primeira luz | faixa 3 | não | não | 2 | 3,6 |
| `trilha_no_pedra` | 256×256 (3 pedras em 1 pedido) | pedra de rio lisa, vista levemente de cima, sombra própria, **sem número** | base de todo nó | sim | não | 1 | 2,4 |
| `trilha_no_musgo` | 256×256 (3 var.) | musgo, florzinhas e trevos para sobrepor à pedra | estado "vencida" | sim | não | 1 | 2,4 |
| `trilha_no_prova` | 384×384 | pedra grande com arco de raízes e cipó; sem silhueta (silhueta vem do cameo) | nó de prova/chefe | sim | não | 1 | 3,6 |
| `trilha_marco` | 256×320 | poste de madeira com plaquinha em branco | nó-estrela (marco) | sim | não | 1 | 2,4 |
| `trilha_portal_mata` | 768×512 | arco de raízes e cipó, margem do rio ao fundo | portal A Mata→O Rio | sim | não | 1 | 3,6 |
| `trilha_portal_rio` | 768×512 | ponte de madeira sobre cachoeira | portal O Rio→O Interior (e "Em breve" no lançamento) | sim | não | 1 | 3,6 |
| `trilha_portal_interior` | 768×512 | porteira de roça ao amanhecer | fim do jogo | sim | não | 2 | 3,6 |
| `trilha_cipo_fechado` | 768×512 | cortina de cipós e folhas para sobrepor ao portal | portão **fechado** (`min_stars`) e "Em breve" | sim | não | 1 | 2,4 |
| `trilha_adornos_mata` | 1024×1024 (grade 4×4 de 256) | **pares ferido/curado**: toco/broto, cerca/flores, placa/cogumelos, trator parado/borboletas; riacho com ponte de pedra; brasa | adornos da Mata | sim | não | 1 | 4,5 |
| `trilha_adornos_rio` | 1024×1024 | balsa/vitória-régia, mancha de lama/óleo, poça com luz ciano, bolhas, ondulação | adornos do Rio | sim | não | 1 | 4,5 |
| `trilha_adornos_interior` | 1024×1024 | casa de taipa/lanterna, fogueira/brasa, luz fria, bolas douradas, ipê | adornos do Interior | sim | não | 2 | 4,5 |
| `trilha_particulas` | 256×256 (4 sprites de 128) | folha, pétala, centelha/brasa, gota | partículas A5/A6 e conclusão | sim | não | 1 | 2,4 |
| `icone_pegada_atual` | 128×128 (gerar 512) | pegada de pata em ouro, uma ideia só | botão "voltar à fase atual" | sim | não | 1 | 1,5 |
| `icone_lanterna_desafio` | 128×128 (gerar 512) | lanterninha de papel acesa | ramal do Desafio do Dia | sim | não | 1 | 1,5 |

Faixas, portais e adornos usam o `ludo` com `image create` e imagem de estilo
`art/referencias/estilo_v3_cenario.png` (cenário), peças pequenas com `estilo_v3_ui.png`. Para as costuras,
gerar cada faixa nova por `image edit` a partir da vizinha (mesma paleta e névoa nas bordas).
Fatiar as folhas de adornos e partículas com as ferramentas gratuitas `ludo toolbox` (o projeto já faz
isso em `folha_icones_*`). **Não gerar:** anel do nó atual, névoa de emenda, pontinhos do caminho, brilho
de brasa e brilho de vaga-lume (todos por código).

### 6.4 Resumo de custo

| Pacote | Peças novas | Créditos por tentativa | Com retrabalho (~×1,3) |
| --- | --- | --- | --- |
| **Lançamento** (Treino + Mata + Rio, prioridade 1) | 4 faixas + 4 de nó + 2 portais + cipó + 2 folhas de adornos + partículas + 2 ícones = 15 peças | **≈ 54** | **≈ 70** |
| Interior (prioridade 2) | 3 faixas + portal + folha de adornos = 5 peças | ≈ 18 | ≈ 24 |
| **Total** | 20 peças | **≈ 72** | **≈ 94** |

Saldo em 2026-12-15: ≈ 469 créditos (última linha de `art/creditos.csv`, 2026-12-15). Pacote de lançamento
= ~15% do saldo. Opção de **mais barato** (OPINIÃO): gerar só as 4 faixas e os 4 nós (≈ 27 créditos) e
fazer o resto com formas e código no primeiro lançamento.

---

## 7. Arquitetura proposta

### 7.1 Princípios

- **Sem mudar o formato do perfil.** Todo estado de nó vem de `Profile.liberadas`, `Profile.stars` e de
  `Economy.chapter_stars/chapter_key_ok` (hoje já usados). Nada novo em `user://perfil.cfg`.
- **Sem tocar em regras:** nada em `scripts/rules*`, nenhum teste de regra, golden ou hash muda.
- **Dados em JSON, apresentação em cenas/scripts** (F8).
- Sem arte: tudo cai num **fallback** de formas (como o P51 e `Kit.art_on()` já fazem).

### 7.2 Dados

| Arquivo | Quem escreve | Conteúdo |
| --- | --- | --- |
| `data/mapa.json` (P52, item 3) | **ferramenta** `tools/gen_mapa.gd` (determinística, com semente) | `format`, por capítulo: `dir`, `height`, lista de nós `{id, x, y, kind, marco, cameo}`; ramais (`treino`, `desafio`); pontos de portal. Cobre **todas** as fases de `LevelLoader.load_game()` |
| `data/trilha_cenario.json` (novo) | mão (designer/level-designer) | por capítulo: `bands` (ids de arte e `y`), `tint_stops` (t → cor), `fog`, `props` (id, âncora no nó, estado), `weather` (fase inicial/final, tipo), `portal`, `intro` (texto) |

Ambos com `format: 1`, leitura **leniente** como `load_min_stars` (arquivo ruim = trilha cai no
fallback e o jogo nunca trava). Posição vertical em "unidades de trilha" com origem na base do capítulo;
o capítulo seguinte é empilhado por `y_offset` calculado no carregamento.

### 7.3 Componentes reutilizáveis (`scripts/ui/trail/`, nomes sugeridos)

| Componente | Responsabilidade | Observação |
| --- | --- | --- |
| `trail_state.gd` (`RefCounted`, função pura) | `compute(chapters, liberadas, stars, ids) -> Dictionary` id→estado; `atual_id()`; portão por `chapter_key_ok` | totalmente testável sem cena |
| `trail_node.tscn/.gd` | pedra + número + estrelas + overlays por estado; emite `pressed(id)` | um só componente para todos os `kind`; `mouse_filter` dos adornos = IGNORE |
| `trail_path.gd` | `Curve2D` + duas `Line2D` (percorrida) + pontinhos (à frente); `set_walked_until(i)` | redesenha só ao mudar de estado |
| `trail_scenery.gd` | faixas por capítulo, névoa de emenda, `modulate` por `Gradient`, adornos por nó, partículas da faixa visível, **carga/descarga** de texturas | depende de `trilha_cenario.json` |
| `trail_camera.gd` | `focus(id, animado)`, `scroll_progress`, sinal `far_from_current(bool)`, inércia (se não usar `ScrollContainer`) | desacoplado da cena |
| `trail_token.gd` | Caramelo (`caramelo_idle_v3`); `walk(curve, de, para)` | usa `ArtCatalog` |
| `chapter_banner.gd` | placa de capítulo (nome, medalhas, frase) | reaproveita `ChapterArt.vignette` e `Token.medal` |
| `safe_area.gd` | `margins()` único | usado também por Home e jogo |
| `trail_screen.gd` | composição; substitui `chapters_screen.gd` + `levels_screen.gd` (que ficam até o P52 ser aprovado) | usa `Main.chapter_info/chapter_range/open_due_chapters` que já existem |

### 7.4 Ligação com P51 e P52 (e o que muda no texto do P52)

- **P51** ("Continuar: Mata · Fase 7"): passa a abrir a trilha **com foco** na fase atual
  (`trail_screen.show_current()`); a função `atual_id()` serve aos dois. Nenhuma outra mudança no P51.
- **P52, texto atual** (tarefas 1–4: trilha vertical por capítulo, token no nó atual que anda ao vencer,
  `data/mapa.json` por ferramenta, rolagem até a atual com Treino fora da trilha). **Alterações sugeridas**
  (somente descrição aqui; o P52 não foi editado):
  1. Tarefa 1: "trilha vertical **contínua**, de baixo para cima, com seções por capítulo, portais e
     ramais (Treino, Desafio)"; estados `bloqueada/atual/disponível/vencida(0–3★)` mais tipos
     `comum/marco/prova`; cenário por **faixas + hora do dia por código**.
  2. Tarefa 3: acrescentar `data/trilha_cenario.json` e a regra "posições determinísticas com semente".
  3. Tarefa 4: acrescentar **botão "voltar à fase atual"**, inércia, chips de capítulo, safe area,
     alvos ≥ 96 px, 9:16–9:21 e tablet 3:4.
  4. Nova tarefa 5: **transição de capítulo** (portal, placa, ≤ 3,5 s, toque pula) e conclusão.
  5. Nova tarefa 6: **animações** A1–A7 e `reduzir_animacao` em `Settings`.
  6. "Depende de": acrescentar **A4 parcial** (com fallback de formas, como o P51 já aceita) e a
     **aprovação do protótipo** (seção 8).
  7. Testes exigidos: de **≥ 8** para **≥ 14** (seção 9.2).
  8. Pontos de atenção: `docs/PROGRESSAO.md` §21.7 diz que o Treino tem **50 fases**, mas
     `data/levels/cap0_prototipo/` tem **10** (p01–p10); conferir qual vale antes do teste "cobre todas
     as fases de `load_game()`".
- **A4:** trocar "fundo do mapa por capítulo" por "3 faixas por capítulo" e acrescentar a lista da
  seção 6.3 (decisão do Marco).
- **Fora de escopo e inalterado:** Desafio do Dia, Infinito, Teste e telemetria só ganham pontos de
  entrada visuais; modo Infinito **não** entra na trilha.

---

## 8. Protótipo de prévia (descrição; não criar agora)

**Cena:** `scenes/preview/trilha_preview.tscn` + `scripts/ui/trilha_preview.gd`, no padrão de
`scenes/preview/card_preview.tscn` (um `Control` raiz com script, cabeçalho de botões, dica na base,
fora das telas do jogo, sem escrever no perfil nem em `Settings`).

**Visual (sem arte final):**
- Faixas = `ColorRect`s com degradê por capítulo (verde, azul-turquesa, azul-noite), rótulo grande
  **"PROVISÓRIO — faixa Mata 1/3"** em cada uma; névoa de emenda por `GradientTexture2D` (essa **é** a
  versão final, já que é por código).
- Nós = círculos desenhados por `_draw` (cores por estado + ícone de cadeado/estrela por forma),
  com o número; prova maior; marco com um retângulo-poste; portais = dois retângulos com o rótulo
  **"PROVISÓRIO — portal"**; cameos = círculo com a inicial do guardião (não usar a arte aprovada).
- Caramelo = círculo âmbar com "C"; opcionalmente o `caramelo_idle_v3` aprovado, que é arte de verdade e
  não precisa de rótulo.
- Tudo com o aviso **"PROVISÓRIO: não é arte aprovada"** no canto e nenhuma gravação em `assets/` ou
  `art/`; nenhuma entrada no manifesto.

**Dados:** usa o **gerador real** de `mapa.json` e a mesma função `trail_state.compute` (assim o Marco
avalia a geometria verdadeira); os estados vêm de perfis de exemplo em memória.

**Controles (barra superior):**
1. Perfil de exemplo: *novo · meio da Mata (fase 7) · fim da Mata · Rio fase 12 · tudo vencido · lançamento (sem Interior)*.
2. Proporção do viewport (via `SubViewportContainer`): *9:16 · 9:19,5 · 9:21 · 3:4*.
3. **Simular vitória** (Caramelo anda, A3/A4/A5) e **Simular capítulo novo** (transição 4.3).
4. **Hora do dia** (slider 0–1) e botão **Ir para a atual**.
5. Alternar **mostrar áreas de toque** (retângulos vermelhos de 96 px), **reduzir animação** e **simular recorte** (margem superior de 48 px).
6. Painel de medição: FPS, `RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, memória de textura e número de faixas carregadas.

**Critérios de aceite do protótipo (o Marco decide "seguir / ajustar / refazer"):**
- [ ] Abre na fase atual em todas as proporções e perfis; o botão de retorno aparece e some como na seção 5.1.
- [ ] A serpentina parece natural e **nenhum nó fica escondido pelo polegar** ao rolar (teste no celular real).
- [ ] Dá para distinguir os 4 estados em escala de cinza (capturar e testar).
- [ ] A transição de capítulo agrada em ≤ 3,5 s e **pular com um toque** funciona.
- [ ] A hora do dia muda de forma contínua sem "salto" nas emendas (slider e rolagem).
- [ ] FPS ≥ 55 e ≤ 80 chamadas de desenho num celular de entrada do Marco durante rolagem forte.
- [ ] Decisão sobre `ScrollContainer` vs câmera própria registrada (qual inércia agradou).
- [ ] Texto de introdução e "Em breve" aprovados.
- [ ] Lista final de peças de arte (6.3) confirmada ou cortada.

Entrega do protótipo só **depois** da aprovação desta proposta; a cena não vai para o gate de
lançamento (ficar fora do `launch_chapters` build), e o rótulo "PROVISÓRIO" nunca é removido para virar
arte final.

---

## 9. Critérios de aceite e riscos

### 9.1 Critérios de aceite mensuráveis (para o P52 implementado)

| # | Critério | Como medir |
| --- | --- | --- |
| C1 | Câmera abre com o nó atual a **62% ± 24 px** da altura em 720×1280, 720×1560, 720×1680 e 960×1280 | teste de cena em tamanhos simulados |
| C2 | Todo nó interativo tem área de toque **≥ 96×96 px** lógicos e **≥ 16 px** entre áreas; nenhuma serpentina cruza outra | teste geométrico sobre `mapa.json` (todas as fases) |
| C3 | `mapa.json` cobre **100%** dos ids de `load_game()` (e só eles, mais ramais declarados); o Treino fica fora da trilha principal | teste do P52 |
| C4 | `trail_state.compute` devolve o estado certo em **≥ 8 perfis** (novo, meio da Mata, fim da Mata, Rio aberto, portão fechado por `min_stars`, tudo vencido, v0 migrado, lançamento) | teste puro |
| C5 | Token só anda **depois de vitória nova**; reabrir a tela não repete a animação | teste |
| C6 | "Voltar à atual": aparece iff distância > 0,6 × altura; após o toque, em ≤ 0,8 s a distância é ≤ 24 px | teste de cena |
| C7 | Degradê de hora do dia: cor final do capítulo *b* = cor inicial do *b+1* (ΔRGB ≤ 0,02) e `t` monótono | teste de dados |
| C8 | **No máx. 4 faixas carregadas** e memória de textura da trilha ≤ **40 MB** | `RenderingServer.get_rendering_info` |
| C9 | **≥ 55 fps médios** e frame p95 ≤ 22 ms em 10 s de rolagem forte; **≤ 80** chamadas de desenho | celular de entrada de referência do Marco |
| C10 | ≤ 3 animações simultâneas; ≤ 2 emissores com ≤ 16 partículas; walk ≤ 1,2 s; desbloqueio ≤ 0,9 s; transição de capítulo ≤ 3,5 s e pulável | teste + captura |
| C11 | Com `launch_chapters`: **sem Interior**; portal "Em breve" não clicável | teste |
| C12 | **Perfil inalterado:** `to_dict()` de um perfil de teste idêntico antes/depois; nenhum campo novo; golden de perfil passa sem edição | teste existente |
| C13 | **Regras inalteradas:** `Rules.resolve`, goldens e hash passam sem edição; `GATE: OK` | `bash tools/check_all.sh` |
| C14 | Sem arte: a trilha funciona com o fallback de formas (`Kit.art_on()` falso) | teste/captura |
| C15 | Textos em português do Brasil; estados distinguíveis em cinza; contraste do número no nó ≥ 4,5:1 | revisão + teste de captura |
| C16 | Protótipo aprovado pelo Marco **antes** do código do P52 | registro em `docs/DECISOES.md` |

### 9.2 Testes novos sugeridos para o P52 (de ≥ 8 para ≥ 14)

estados (C4), cobertura do mapa (C3), foco inicial (C1), toque mínimo (C2), retorno à atual (C6), token
(C5), degradê (C7), memória de faixas (C8), lançamento (C11), perfil (C12), fallback (C14), `reduzir_animacao`
(A2/A5/A6/A7 desligadas), arrasto > 10 px não abre fase, portão por `min_stars`.

### 9.3 Riscos

| # | Risco | Efeito | Mitigação |
| --- | --- | --- | --- |
| R1 | Costura entre faixas geradas separadamente fica visível (cores, horizonte) | trilha com cara de remendo | `image edit` a partir da vizinha, névoa de emenda por código, tolerância de ΔRGB; plano B: 4ª faixa de transição |
| R2 | Faixas 1168×2032 pesam em Android de entrada (≈ 1,2 MB cada, ETC2, sem alfa; mais ~33% com mipmaps) | estouro de memória, engasgos | máx. 4 carregadas, `load_threaded_request`, medir no celular (C8, C9) |
| R3 | Inércia do `ScrollContainer` não agrada ou conflita com toque em nó | rolagem "dura" | decidir no protótipo; câmera própria como plano B |
| R4 | Serpentina estreita demais cria nós difíceis de tocar durante rolagem | erros de toque | regra C2 + teste em celular real |
| R5 | `modulate` não sustenta manhã→noite | cenas "sujas" | pontas pintadas, `modulate` só entre elas, opção de shader curto |
| R6 | **Contradição com `ESTILO_ARTE` §7.2** (Cap. 3 "dia e noite"; Cap. 1 "meio da manhã") e com os fundos pendentes do manifesto | arte refeita ou doc incoerente | decisão do Marco; registrar em `DECISOES.md`; `diretor-arte` atualiza o guia **antes** de gerar |
| R7 | Interior fora do lançamento: trabalho de arte sem uso imediato | crédito/tempo parado | prioridade 2; só depois do teste fechado |
| R8 | Chefes não aprovados (P40 bloqueado) | nó de "chefe" prometido sem jogo | nó é "prova" por dado; troca para "chefe" só quando o P40 sair |
| R9 | Texto novo (frases de capítulo, "Em breve") não aprovado | trava a transição | campos de dados, fallback para o nome do capítulo |
| R10 | "Visto" persistente tentar entrar no perfil | quebra o formato | só memória ou `Settings`; teste C12 |
| R11 | Doc diz Treino com 50 fases, o repositório tem 10 | teste "cobre todas as fases" confuso | conferir antes do P52 |
| R12 | Trilha longa (60 fases) cansa a rolagem | abandono | chips de capítulo, botão de retorno, marcos a cada 5 fases |
| R13 | Estourar o orçamento de animação | quedas de FPS | regra "≤ 3 simultâneas", pausa fora da tela, medição C9 |
| R14 | Estimativa de créditos errada (custo por tamanho da Ludo não é fixo) | gasto além do previsto | gerar **1 faixa** primeiro, medir o gasto real em `creditos.csv`, recalcular |

### 9.4 Decisões que ficam com o Marco

1. Sentido da rolagem: **de baixo para cima** (recomendado) ou de cima para baixo.
2. Interior: transformar "dia" em "anoitecer/noite/amanhecer" (R6) e cancelar `mapa_capitulos` (6.2)?
3. Quantas faixas por capítulo: **3** (recomendado) ou 4–5.
4. Ramal do Desafio do Dia na trilha (sim/não) e do Infinito (adiar).
5. Textos novos: frase de cada capítulo e "Em breve".
6. Prova do capítulo hoje como "prova" (sem chefe) até o P40.
7. Autorizar o protótipo (seção 8) e, depois dele, a parada A4 do pacote de lançamento (≈ 54 créditos).
