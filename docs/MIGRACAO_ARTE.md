# Migração de arte v2.0 → v3.0

Plano para trocar toda a arte do jogo pela direção v3.0 (`docs/ESTILO_ARTE.md`) **sem
destruir nada**: analisar → documentar → referências → migrar por ondas. Decisão em
`docs/DECISOES.md` (2026-12-05). Guia antigo em `docs/arquivo/ESTILO_ARTE_v2.md`.

Estado em 2026-12-05: saldo da Ludo **939 créditos** (`art/creditos.csv`); ~62,5 créditos já
gastos (26,5 em imagens v1/v2, 18 nas animações aprovadas do Caramelo, 18 em animações da
Iara não aprovadas, uma delas interrompida).

---

## 1. Inventário

### 1.1 O que o jogo usa hoje

- **Nenhum script nem cena carrega arquivo de `assets/`** (busca por `res://assets` e
  `assets/sprites` em `*.gd`, `*.tscn`, `*.tres`, `project.godot`: zero resultados fora dos
  `.tres` das próprias folhas).
- `scripts/board.gd` desenha o tabuleiro com `draw_rect`/`draw_string`: terrenos em cores
  chapadas (`COL_MATA_A`, `COL_RIO`, `COL_PEDRA`, `COL_TRILHA`, `COL_FOGO`…), guardiões e
  invasores como quadrado colorido + letras (`CA`, `BT`, `BO`…), seta como polígono, número
  de ordem em círculo, pré-visualização, alvo do Boto, bola do Batatão, textos flutuantes.
  Casa = `floor(min(size)/6)` px.
- `scripts/ui/event_fx.gd`: texto e cor por evento (`act`, `hit`, `bump`, `tonto`, `burn`,
  `drown`, `splash`, `pull`, `charm`, `gold`, `defeat`, `shield*`, `fire_trail`, `blaze`,
  `ricochet`, `pegadas`, `dirty`, `move`, `firm`). São os ganchos naturais das animações.
- `scripts/ui/ui_kit.gd` e as telas (`home`, `chapters`, `levels`, `settings`, `game`):
  `Button`/`Label` do Godot com cores provisórias (`BG`, `GOLD`, `SOFT`, `WARN`), alvo de
  toque de 72 px.

Conclusão: **trocar a arte não muda nada que o jogador vê hoje**; a arte só aparece quando
o prompt P-ARTE (seção 6) for implementado.

### 1.2 Recursos existentes

| Recurso | Estado atual | Ação |
| --- | --- | --- |
| `art/referencias/caramelo_ref_idle.png` (+ `_frame000`) | Arte original do Marco; imagem de estilo da v2.0 | **Manter**. Vira referência de **identidade** do Caramelo (não de traço). Entrada do `image edit` do Caramelo v3 |
| `assets/sprites/caramelo/caramelo_base.png` (472×406) | Aprovado v2.0; não usado por código | **Manter** até `caramelo_base_v3` aprovado |
| `assets/sprites/caramelo/caramelo_idle/walk/run` (.png + .tres, 448×398, 12 quadros) | Aprovados v2.0; não usados por código | **Manter**. v3 refaz idle (onda 1); walk/run v3 só na onda 7 (uso ainda indefinido) |
| `assets/sprites/iara/iara_base.png` (não versionado no git) | Cópia da Iara base aprovada v2.0 (¾ de frente) | **Manter** e versionar no próximo commit de arte. Entrada do `image edit` da Iara v3 (de perfil) |
| `art/raw/iara_base_v4/editImage-7150d37e-v2.png` | Iara base aprovada v2.0 | **Manter** (fonte) |
| `art/raw/iara_anim/iara_parado/` | Gerado sobre a base v2.0, 9 créditos; **manifesto ainda diz `pendente`** e não registra o gasto | Não aprovar; registrar gasto no manifesto; histórico |
| `iara_acao` (interrompido) | 9 créditos gastos sem arquivo | Registrar no manifesto; nada a aproveitar |
| `art/raw/turista_base/` (4 var.) | Estilo v1 (chibi, ¾) | Histórico; **refazer v3** |
| `art/raw/tile_mata|tile_rio|tile_pedra/` (3 var. cada) | Estilo v1 | Histórico; refazer v3 (teste na onda 0) |
| `art/raw/moldura_tabuleiro/`, `art/raw/fundo_cap1/` | Estilo v1 | Histórico; refazer v3 (fundo na onda 0) |
| `art/raw/fx_latido_base|fx_splash_base|fx_afogar_base/` | Estilo v1 | Histórico; refazer v3 |
| `art/raw/caramelo_base*`, `caramelo_anim/` | Tentativas v1/v2 e fontes das folhas aprovadas | Histórico (não apagar) |
| Pasta `art/A-complete-uncropped-view-…/` (36 quadros originais) | Fonte do Caramelo v2 (não versionada) | **Manter**; sugerir renomear para `art/referencias/caramelo_original_36q/` com `git mv` num commit de arte |
| `art/manifesto.json`: bloco `prefixos` | **Ainda é o da v1** (chibi, ¾), nem estava na v2.0 | Substituir pelos prefixos v3.0 (seção 7) |
| `art/manifesto.json`: ~165 itens `pendente` | Prompts v1 (chibi, ¾ de frente) | Reescrever com os prefixos v3.0 antes de gerar cada onda |
| `art/manifesto.json`: `logo_mascote` | Prompt diz "green bandana" | Corrigir para bandana vermelha (já errado na v2.0) |
| `docs/ARTE_PIPELINE.md` | Estimativa de ~332 créditos baseada em custo por segundo | Desatualizada: animação custa ~9 cada. Atualizar com a seção 3 deste plano (`doc-keeper`) |

### 1.3 Elenco e recursos planejados (tudo vira v3.0)

| Categoria | Itens |
| --- | --- |
| Guardiões (13) | Caramelo, Saci, Curupira, Batatão, Boitatá, Iara, Boto, Galafuz, Cobra Grande, Mula, Lobisomem, Mãe-de-Ouro, ET de Varginha (temporada) |
| Invasores (7) | Lenhador, Grileiro, Turista, Tratorzão, Garimpeiro, Drone, Influencer (+ 3 chefes no P21, fora deste plano) |
| Terrenos (8) | Mata, Rio, Rio sujo, Pedra, Trilha, Pegada, Fogo no chão, Moldura |
| Fundos (6 + extras) | Cap. 0/menu, Cap. 1, Cap. 2, Cap. 3 dia, Cap. 3 noite, mapa de capítulos; extras na onda 7 |
| Efeitos (19) | latido, splash, afogar, impacto (Bateu), tonto, redemoinho, bola de fogo, trilha em chamas, golpe genérico, encanto, puxão d'água, fogo azul, sujeira do rio, escudo, escudo quebra, ouro, abdução, estrela ganha, combo |
| UI (28 + 6 refs) | 5 botões, painel, barra da mão, slot de guardião, selo de ordem, 2 estrelas, cadeado, 15 ícones, logo-mascote; 6 telas de referência |
| Novos na v3.0 | Imagens de estilo (onda 0), folha de expressões do Caramelo, retratos 512 (onda 7), camadas de parallax opcionais |

## 2. Ondas de migração

Ordem pensada para o Marco aprovar o **norte visual** com pouco crédito e depois fechar o
jogo **capítulo por capítulo** (a arte entra no jogo por pacote completo, ESTILO 13.4).

| Onda | Conteúdo | Por que nesta ordem |
| --- | --- | --- |
| **0 — Norte visual** | (a) Caramelo v3 em pose neutra (`image edit` sobre `caramelo_ref_idle.png`), (b) folha de expressões do Caramelo (neutro, alegre, alerta), (c) cenário-chave: fundo da Mata, (d) trio de tiles Mata/Rio/Pedra, (e) 1 tela de UI de referência (tela de jogo com tabuleiro 6×6). Testes de 96 px e de cinza (sem crédito) | Aprovar traço, paleta, luz e legibilidade antes de gastar com animação. As aprovadas viram as imagens de estilo `estilo_v3_*` |
| **1 — Fatia do Capítulo 0** | Caramelo (parado, latido, comemora, assustado), Saci e Iara v3 (base + parado, ação, comemora), Lenhador, Grileiro, Turista, Tratorzão (base + parado e reação principal: afogando, escorrega, firme), tiles finais Mata/Rio/Pedra, moldura, efeitos latido, splash, redemoinho (animados) e impacto, tonto, afogar (parados + tween) | É o que o jogador vê primeiro (cap. 0 = Caramelo/Saci/Iara contra Lenhador, Grileiro, Turista e Tratorzão) e serve de vídeo de divulgação |
| **2 — UI essencial** | Botões (5), painel, barra da mão, slot, selo de ordem, estrelas, cadeado, 15 ícones, logo-mascote, fundo do menu, 3 telas de referência (início, resultado, capítulos), efeitos estrela/combo parados | Fecha a fatia do cap. 0 com interface: primeiro pacote integrável de verdade |
| **3 — Capítulo 1 (A Mata)** | Curupira, Batatão, Boitatá (base + 3 animações), Trilha, Pegada, efeitos bola de fogo e trilha em chamas (animados), golpe genérico (parado), variação de horário do fundo da Mata | Invasores do cap. 1 já saíram na onda 1 |
| **4 — Capítulo 2 (O Rio)** | Boto, Galafuz, Cobra Grande (base + 3), Garimpeiro e Drone (base + parado), Rio sujo, fundo do Rio, efeitos encanto, puxão d'água, fogo azul (animados), sujeira (parado) | |
| **5 — Capítulo 3 (O Interior)** | Mula, Lobisomem, Mãe-de-Ouro (base + 3), Influencer (base + parado), Fogo no chão, fundos dia e noite, efeitos escudo, escudo quebra, ouro (parados + tween) | |
| **6 — Temporada** | ET de Varginha (base + 3), abdução (animado) | Só quando a temporada for agendada |
| **7 — Extras (opcional)** | Retratos 512 dos 13 guardiões, Caramelo walk/run v3, mapa de capítulos ilustrado, fundos extras (caverna, cachoeira de perto, chuva), transições pintadas de margem rio/mata, camadas de parallax, e (se o Marco quiser o modo completo) golpe/derrotado/tonto animados dos invasores | Polimento; nada aqui bloqueia o jogo |
| Áudio | Fora deste plano (onda 7 do manifesto antigo) | Não depende do estilo |

## 3. Estimativa de créditos

Custos observados (`art/creditos.csv`): imagem ~0,5 por variação (4 variações = 2); edição
~0,5 por variação; `sprite animate` **~9 por animação** (3 s, independente da duração pedida);
`toolbox` (frames, pack, export, paleta) grátis. Hipóteses: bases de personagem com 2 rodadas
de 4 variações (4 cr); tiles 3 variações (1,5 cr); animações com 1,4 tentativa em média.

**Modo enxuto** (recomendado; reações de golpe/derrota/tonto por tween, ESTILO 12.3):

| Onda | Animações | Imagens (cr) | Por tentativa | Com retrabalho |
| --- | --- | --- | --- | --- |
| 0 — Norte visual | 0 | ~20 | **~20** | 20–25 |
| 1 — Fatia do Cap. 0 | 19 personagem + 3 efeito = 22 | ~36 | ~234 | **~310** |
| 2 — UI essencial | 0 | ~50 | ~50 | **~65** |
| 3 — Cap. 1 | 9 + 2 = 11 | ~20 | ~119 | **~160** |
| 4 — Cap. 2 | 11 + 3 = 14 | ~29 | ~155 | **~205** |
| 5 — Cap. 3 | 10 | ~29 | ~119 | **~155** |
| 6 — Temporada | 3 + 1 = 4 | ~5 | ~41 | **~55** |
| **Total 0–6** | **61** | **~189** | **~738** | **~975** |
| 7 — Extras (sem animação de invasor) | 2 | ~45 | ~63 | ~80 |
| 7 — Modo completo (golpe/derrotado/tonto dos 7 invasores, ~19 animações) | 19 | 0 | ~171 | ~240 |

Leitura: com o saldo de 939, as ondas 0 a 4 cabem (~765); as ondas 5 e 6 entram no mês
seguinte do plano Pro. O modo completo soma ~240 créditos. Recomendação: gastar a onda 0
(~20), parar, e só seguir depois da aprovação do norte visual.

## 4. Critérios de aceite

Comuns a tudo: segue `docs/ESTILO_ARTE.md` v3.0; nada da seção 9; PNG com alfa limpo (sem
halo); sem texto; aprovação do Marco.

| Tipo | Aceita quando |
| --- | --- |
| **Imagem de estilo (onda 0)** | O Marco reconhece o Caramelo dele; traço, luz e paleta batem com a seção 1–3; o trio de tiles passa no teste de cinza; o Caramelo v3 passa no teste de 96 px sobre os tiles; a tela de referência deixa o tabuleiro mais legível que o fundo (regra do palco) |
| **Base de personagem** | Descrição fixa da seção 5/6 inteira presente (Caramelo: 2 orelhas caídas, focinho/peito/barriga/ponta do rabo creme, bandana vermelha com ponta no peito, rabo em curva, sem língua); perfil para a direita, pés na linha do chão; linha externa ≥ 4 px no quadro 240×208; teste de 96 px (silhueta, cinza, expressão) passa; mesma família visual do Caramelo v3 lado a lado |
| **Animação** | 8–12 quadros escolhidos; antecipação e conclusão visíveis nas ações; movimento secundário presente; cores, partes e linha iguais em todos os quadros; linha do chão ±2 px; laço sem pulo (`loop_score` ≥ 0,8); sem "fervura" de textura a 1×; `sprite pack` com as outras animações do personagem; legível a 96 px |
| **Tile** | Emenda sem costura num bloco 3×3; 3 variações sem padrão repetido evidente num 6×6; centro calmo; distinguível dos outros terrenos em cinza; um personagem v3 de teste se destaca sobre ele |
| **Fundo** | Camadas de profundidade claras; área calma onde fica o tabuleiro; luz coerente; conteúdo importante no miolo de 80% da largura (telas 20:9); sem personagens nem texto |
| **Peça de UI** | 9-slice estica sem deformar ornamento (ornamento só nos cantos); centro liso; texto do Godot por cima com contraste ≥ 4,5:1; estados normal/pressionado/desativado distinguíveis; alvo de toque ≥ 72 px lógicos |
| **Ícone** | Uma ideia, legível a 48 px, mesma linha dos personagens |
| **Efeito** | Lê a direção da ação; não cobre o rosto do personagem mais que ~0,3 s; sem rosto e sem letras; fundo transparente; 8–12 quadros (ou parado + tween) |
| **Retrato** | Mesmo personagem da base (identidade), aquarela rica permitida, 512×512 |

## 5. Como a arte entra no Godot sem quebrar o gameplay

- **Regras intocadas**: nada em `scripts/rules*.gd`, `scripts/data/*`, testes de regra ou
  goldens muda. A arte é só interface.
- **Catálogo de arte** (`data/arte.json`): id → caminho, tamanho do quadro, fps, pivô, laço,
  estilo (`v2`/`v3`) e **pacote** (capítulo). Trocar v2 → v3 é editar o catálogo, sem mexer
  em código.
- **Fallback obrigatório**: sem entrada no catálogo (ou arquivo ausente) o tabuleiro desenha
  exatamente o que desenha hoje (formas e letras). O playtest atual continua passando.
- ~~**Pacote por capítulo**: nunca mistura estilos no mesmo tabuleiro.~~ **Substituído em
  2026-12-07 (Marco)**: com a arte ligada, **toda fase** usa piso, fundo e moldura pintados;
  personagem com arte aprovada aparece desenhado; sem arte, vira uma ficha no estilo do kit.
  Com a arte desligada, ou sem o piso/moldura, vale o desenho provisório de antes.
- **Indicadores por cima**: seta, ordem, alvo, pré-visualização, erro e textos flutuantes
  continuam desenhados pelo `board.gd` depois dos sprites.
- **Espelho**: guardião direção 3 = `flip_h`; invasor sempre `flip_h`; nada de rotação.
- **Eventos → animação**: `act` toca a ação do guardião; `move`/`pull` deslizam o sprite;
  `splash`/`drown` tocam o efeito e "afogando"; `hit`/`bump`/`tonto`/`burn` tocam tween de
  golpe (+ efeito parado); `defeat` toca tween de derrota; vitória toca "comemora".
- **Velocidade 2× e "pular animação"** valem também para os sprites.

### 5.1 Texto proposto para a fila (não editado em `docs/PROMPTS.md`)

> **P-ARTE — Integração da arte com fallback** · depende: onda 1 + onda 2 aprovadas
> (pacote do Capítulo 0) · agentes: `designer-regras` (só se faltar decisão de interface) →
> `test-writer` → `dev-gdscript` → `/gate-validacao` → `qa-runner` (playtest com capturas)
> → `revisor` → `doc-keeper` · commit `P-ARTE: integração da arte (cap. 0)`.
>
> 1. Criar `data/arte.json` (catálogo: `id`, `arquivo`, `spriteframes`, `quadro`, `fps`,
>    `laco`, `pivo`, `estilo`, `pacote`) e `scripts/ui/art_catalog.gd` (carrega, valida e
>    responde "tem arte para X?"). Arquivo ausente ou pacote incompleto = sem arte.
> 2. `scripts/board.gd`: quando houver arte, desenhar tiles (variação escolhida por
>    `(x + 3*y) % 3`, determinística), moldura, sombra oval e personagens (`AnimatedSprite2D`
>    filhos do tabuleiro ou `draw_texture_rect` do quadro atual), com `flip_h` pela
>    ESTILO 2.1; seta, ordem, alvo, pré-visualização e textos continuam por cima. Sem arte:
>    desenho atual, byte a byte igual nas capturas.
> 3. `scripts/ui/game_screen.gd`: eventos tocam animações e tweens conforme
>    `docs/MIGRACAO_ARTE.md` §5; respeitar velocidade 2× e "pular animação"; a duração da
>    animação nunca altera o resultado (`Rules.resolve` roda antes, como hoje).
> 4. Telas (`ui_kit.gd`): `StyleBoxTexture` 9-slice para botões e painéis quando houver
>    arte; fonte escolhida pelo Marco; alvo de toque continua ≥ 72 px.
> 5. Ajuste "Arte: ligada/desligada" na tela de Ajustes (padrão ligada quando houver pacote),
>    para comparar e para o playtest rodar nos dois modos.
> 6. Testes: catálogo válido (todo arquivo existe, quadro e fps conferem, ids batem com
>    `guardians.gd`/`enemies.gd`/`terrain.gd`); sem catálogo = mesmo comportamento de hoje;
>    `flip_h` correto nas 4 direções e nos invasores; nenhum teste de regra ou golden muda.
> 7. Pronto quando: `GATE: OK`; `playtest all` com capturas em 720×1280 e 1080×2400 nos dois
>    modos (arte ligada/desligada); revisor `APROVADO`; STATUS/CHANGELOG atualizados.

## 6. Mudanças propostas para `art/manifesto.json` (aplicadas em 2026-12-05)

Aplicadas pelo `diretor-arte` em 2026-12-05 (itens 1–5 e 7–11; o item 6, renomear os ids
pendentes para `_v3`, é feito onda a onda, na preparação de cada lote):

1. `versao` → `"2.0"`; `guia` → `"docs/ESTILO_ARTE.md (v3.0)"`.
2. `prefixos` → trocar pelos 7 prefixos da seção 10 do guia: `personagem`, `retrato`,
   `fundo`, `tile`, `ui`, `icone`, `efeito`, mais `sufixo_motion` e `sufixo_laco`.
3. `ondas` → as 8 ondas da seção 2 (0 a 7) e `resumo_por_onda` recalculado com a seção 3
   (animação = 9 créditos).
4. Campo novo `estilo` em todo item: `"v2"` nos aprovados (`caramelo_base`, `caramelo_idle`,
   `caramelo_walk`, `caramelo_run`, `iara_base`), que **continuam `aprovado`**; `"v3"` nos
   novos.
5. Itens novos da onda 0: `estilo_v3_caramelo` (`image edit` sobre
   `art/referencias/caramelo_ref_idle.png`, n=4, destino
   `art/referencias/estilo_v3_personagem.png`), `estilo_v3_caramelo_expressoes` (n=4),
   `estilo_v3_cenario_mata` (fundo 1080×1920, n=4, destino
   `art/referencias/estilo_v3_cenario.png`), `estilo_v3_tiles` (Mata/Rio/Pedra, n=3 cada),
   `estilo_v3_tela_jogo` (referência, n=4, destino `art/referencias/estilo_v3_ui.png`).
6. Itens v3 de personagem com id `<id>_base_v3`, `<id>_<anim>_v3` e destino com sufixo
   `_v3` (ESTILO 4); Caramelo e Iara com `comando: "image edit"` sobre a imagem aprovada.
7. Status `gerado` → `"obsoleto_v1"` (com `arquivos` mantidos): `turista_base`,
   `tile_mata`, `tile_rio`, `tile_pedra`, `moldura_tabuleiro`, `fundo_cap1`,
   `fx_latido_base`, `fx_splash_base`, `fx_afogar_base`.
8. `iara_parado`: `credito_gasto: 9`, `arquivos: ["art/raw/iara_anim/iara_parado/animateSprite-8c96a50c-1.png"]`,
   status `"obsoleto_v2"`, nota "gerado sobre a base v2, não aprovado". `iara_acao`:
   `credito_gasto: 9`, nota "interrompido, sem arquivo".
9. Animações de invasor `*_golpe`, `*_derrotado`, `*_tonto` e `influencer_perde_escudo`:
   `opcional: true`, onda 7 (tween no modo enxuto). `fx_impacto_bateu`, `fx_tonto`,
   `fx_golpe_generico`, `fx_escudo*`, `fx_ouro`, `fx_estrela_ganha`, `fx_combo_explosao`:
   só a imagem `_base` (parada); a animação vira `opcional`.
10. `credito_estimado` de todo `sprite animate` → `9`.
11. `logo_mascote`: "green bandana" → "red bandana", e prompt reescrito com o prefixo v3.

## 7. Perguntas para o Marco

Respostas do Marco em **2026-12-05** (as respondidas estão marcadas com **[respondida]**):

| Resposta | Pergunta | Decisão |
| --- | --- | --- |
| (1) | 10 — Orçamento | **Pode gerar a Onda 0** (lote `art/lotes/lote_onda0_v3_20261205.json`); o resto decide depois da aprovação do norte visual |
| (2) | 1 — Perfil lateral | **Perfil lateral** (espelho + seta), como recomendado |
| (3) | 2 — Modo | **Enxuto**: golpe/derrota/tonto dos invasores por tween no Godot; as animações ficam `opcional` na onda 7 |
| (4) | 4 — Contorno | **Aceita** a linha externa mais firme nos sprites do tabuleiro |

1. **[respondida 2026-12-05: perfil lateral, espelho + seta]** **Perfil lateral**: confirma
   manter (recomendado, ESTILO 13.3)?
2. **[respondida 2026-12-05: modo enxuto]** **Modo enxuto ou completo**: golpe/derrota/tonto
   dos invasores por tween no Godot (economiza ~240 créditos) ou animados?
3. **Caramelo v3**: redesenhar na nova linguagem por `image edit` da sua arte original
   (recomendado), ou você prefere retocar/desenhar à mão a base v3 (também ajuda na proteção
   de direito autoral, ARTE_PIPELINE)? (A Onda 0 autorizada usa `image edit`; retoque à mão
   continua possível depois.)
4. **[respondida 2026-12-05: aceita]** **Contorno**: aceita a linha externa um pouco mais
   firme que "delicada" nos sprites do tabuleiro, deixando o traço delicado para retratos e
   telas grandes?
5. **Iara v3 de perfil** (a aprovada é ¾ de frente): ok? (Segue da resposta 1, "personagens
   de perfil"; confirmar quando a Iara v3 for gerada na onda 1.)
6. **Ordem**: UI essencial (onda 2) antes do Capítulo 1, para fechar o Cap. 0 completo?
7. **Fonte**: Baloo 2/Nunito no corpo e uma fonte de letra pintada nos títulos, ou outra?
8. **Lugares novos** (vilarejo, caverna, cachoeira, montanha): como variações de fundo dentro
   dos 3 capítulos atuais (recomendado, sem mudar regra) ou como capítulos futuros?
9. **Caramelo walk/run**: onde vão aparecer (menu, mapa, transição)? Define se entram na
   onda 1 ou ficam na 7.
10. **[respondida 2026-12-05: pode gerar a Onda 0]** **Orçamento**: ~975 créditos no modo
    enxuto (≈ 1 mês do Pro): ok gastar a onda 0 já e decidir o resto depois da aprovação?
