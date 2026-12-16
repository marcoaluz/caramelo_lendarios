# Etapa A técnica: diagnóstico do mapa em trilha

Data da leitura: 2026-12-15. Base: working tree de `main` (último commit abc95b1, P47). Escopo: somente leitura. Convenção: FATO = verificado no código/dados (evidência `arquivo:linha`); HIPÓTESE = inferência a validar no aparelho.

## 1. Como o mapa e a seleção de fases funcionam hoje

### 1.1 Fluxo e cenas
- FATO: uma só cena, `scenes/main.tscn` (raiz Control com `scripts/main.gd`). Telas criadas em código (`main.gd:187-208`): Início, Capítulos, Fases, Configurações, Jogo, Sobre, Guardiões, mais a camada de fade. Todas existem na árvore desde o `_ready`; só uma fica `visible` (`main.gd:61-73`, `:227-233`).
- FATO: navegação em `main.gd:261-286` (`open_home`, `open_chapters`, `open_levels(book)`, `play_level(i)`). "Voltar" é um `match` fixo em `main.gd:375-394`; Voltar do Android em `:76-78`. Transição = fade preto de 0,2 s (`main.gd:24-25`, `:235-258`).

### 1.2 Tela Capítulos (`scripts/ui/chapters_screen.gd`, 123 linhas)
- Lista vertical de botões em ScrollContainer (`:20-28`), altura 128 px (190 com arte). Treino (book 0) depois dos capítulos (`:70-75`). Sandbox só em debug (`main.gd:119-121`).
- Aberto = `app.is_open(primeira fase)` (`:49`); fechado = `disabled` + "bloqueado" ou "★ X/Y para abrir" (`:57-59`, `:118-123`). O capítulo mais avançado aberto recebe `Kit.PRIMARY` (`:109-114`). Vinheta + barra dourada (`:80-105`; `chapter_art.gd:8-83`).
- Posição inicial: sempre topo. Não há `scroll_vertical` nem `ensure_control_visible` em `scripts/` (grep).

### 1.3 Tela Fases (`scripts/ui/levels_screen.gd`, 121 linhas)
- GridContainer de 4 colunas (3 com arte e ≤12 fases) em ScrollContainer (`:26-31`, `:48-49`); casa 158x128 px (`:55`). Painel-resumo com vinheta só com arte (`:66-92`).
- Concluída: número + 3 estrelas (`:96-108`). **"Atual" não existe**: toda fase aberta com 0 estrelas recebe `Kit.PRIMARY` (`:101-102`); em Teste/Debug `is_open` é verdadeiro para tudo (`main.gd:177-182`). Bloqueada: `disabled` + cadeado (`:111-121`).
- Posição inicial: sempre topo (fase 18 exige rolar). Estrelas: 3 TextureRect de 36 px por casa (`ui_kit.gd:277-291`).

### 1.4 Chefes, especiais, Desafio, Infinito, Treino
- Chefes: não existem. `docs/CHEFES.md` é proposta; P40 bloqueado até OK-E6 (`docs/STATUS.md:157`). A última fase de cada capítulo é "Prova da Mata/do Rio/do Interior" (c1-20, c2-20, c3-20): candidata natural a nó especial.
- Dados já existentes no JSON da fase: `tutorial` (`level_loader.gd:298`), `period` dia/noite (`:262`, `:291`), `meta.teaches/difficulty`. Nenhuma tela usa `tutorial`. Tutoriais: Treino p01-p04, p06; Mata c1-01/04/07/10/13; Rio c2-01/04/08/14; Interior c3-01/05/09/12. Noite: 10 das 20 fases do Cap. 3 (c3-01, 02, 04, 08, 11, 15, 16, 18, 19, 20).
- Desafio do Dia e Infinito: só na Início (`home_screen.gd:77-78`, `main.gd:290-322`). Infinito gasta energia.

## 2. Capítulos e cenários

- FATO: `LevelLoader.GAME_CHAPTERS` (`level_loader.gd:24-29`): Treino, A Mata, O Rio, O Interior. Fases em `data/levels/cap{0..3}_*` (10/20/20/20). Lançamento = 3 capítulos (`level_loader.gd:21`, `:37-45`): o mapa deve usar `game_chapters()`, nunca um 4 fixo. Chave de estrelas em `data/capitulos.json` (hoje tudo 0), `main.chapter_key(book)` (`main.gd:151-156`).
- O "tema" por capítulo está espalhado em 6 lugares: `chapter_art.gd:8-14`, `game_screen.gd:49` (`CHAPTER_TILES`) e `:2574-2579`, `data/arte.json:278-281` (fundo), `audio.gd:109` + `game_screen.gd:605-614`, texto de vitória `win` (`game_screen.gd:2061`).
- Documentos de tema: `docs/ESTILO_ARTE.md:265-280` e `docs/capitulos/cap1-3.md`. **Não há documento de narrativa** (só frases soltas).
- Fundo: `data/arte.json:278-281` (`mata_manha_v3.png`; só o Cap. 2 tem `rio_tarde_v3.png`); `ArtCatalog.background_path` (`art_catalog.gd:302-304`); `GameScreen._show_backdrop` faz `load()` a cada fase (`game_screen.gd:632-639`); fase noturna = mesmo fundo com `modulate` azulado. Outras telas usam `fundo_menu.png` (`ui_kit.gd:207-224`).
- Treino e Interior caem no fundo da Mata, e `tests/test_fundo_capitulo.gd:14-18` trava isso (mudar exige registro em DECISOES).
- Manifesto: `fundo_cap1_v3` e `fundo_cap2` aprovados; `fundo_cap3_dia`, `fundo_cap3_noite`, `mapa_capitulos` pendentes, com prompts no estilo antigo ("flat 2D cartoon"), que precisam ser reescritos antes de gerar.
- Evolução dentro do capítulo, intro, texto narrativo, tela de capítulo concluído: não existem. Só o fade genérico e a mensagem de resultado "Capítulo aberto: X!" (`game_screen.gd:2152-2166`).
- Temas (ESTILO_ARTE 7.2): Mata = mata densa de manhã; Rio = rio amazônico ao fim da tarde; Interior = roça/vilarejo (dia) e lua cheia com vaga-lumes (noite); mapa = vista aérea mata → rio → cachoeira → vilarejo → serra.

## 3. Persistência

- `user://perfil.cfg` (ConfigFile), versão 5 (`economy.gd:19`, `profile.gd:260-282`). Seções: perfil, fases (`liberadas`, `estrelas`, `ouro` por id), guardioes, desafio, dicas, infinito, energia. Ajustes em `user://ajustes.cfg`. Tudo chaveado por **id** ("c1-07"): reordenar/acrescentar fases não quebra o save.
- Migração v1→v5 (`profile.gd:319-357`); versão maior que 5 abre `read_only`. Backup só quando o perfil está ilegível (`profile.gd:463-466`; `main.gd:400-419`), um slot.
- `save_to` termina em `cf.save(path)` direto, sem temporário/rename (`profile.gd:282`), e `main.save()` ignora o erro (`main.gd:422-426`). HIPÓTESE: kill durante a gravação pode truncar o perfil. Validar em aparelho.
- A trilha só deve LER: `app.levels`, `chapter_range`, `is_open`, `profile.stars/liberadas/mode`, `chapter_key`, `chapter_info`, `game_chapter_count`, `testing()`. Nunca chamar `record_result`, `ensure_open` ou `open_chapters`.
- "Fase atual" deve ser derivada: primeira fase aberta sem estrela na ordem de `levels` (modo Progressão); se não houver, a última vencida. Em Teste/Debug não pode ser "todas as abertas". O "Continuar" do P51 usa a mesma função.
- Estado só visual (intro vista, posição): preferir `user://mapa.cfg` (como `ajustes.cfg`), sem subir o perfil para v6 (v6 deixaria builds v5 em `read_only`).

## 4. Já planejado × novo

- P52 (`docs/PROMPTS.md:2248-2263`): trilha vertical, nós de 4 estados, portão de estrelas, token do Caramelo, `data/mapa.json` gerado por ferramenta, rolagem até a atual, Treino fora. P51 (`:2221-2245`): Início nova com "Continuar". A4 (`:2181`; `STATUS.md:204`): placas, fundo do mapa, nós, ícones do objetivo (parada do Marco; sem ela P51-P53 usam fallback). A4 ainda não tem itens no manifesto.
- NOVO (não coberto): cenário por faixa de progresso; nós especiais (tutorial, prova, noite); intro/fecho narrativos; fundos do Cap. 3 em estilo v3; Desafio/Infinito no mapa; componentização; orçamento de memória; estado visual persistente.
- `caramelo_walk`/`caramelo_run` aprovados no manifesto, mas fora de `data/arte.json` (não usáveis pelo catálogo ainda).
- Reutilizável já aprovado em `assets/ui/`: estrelas, cadeado, painel 9-slice, botão redondo, slot, badge, moldura, ícones, `fundo_menu`.
- P52 depende de P51 → P48 só por documento; tecnicamente independente.

## 5. Desempenho mobile

FATOS:
- F1: as 152 texturas importam com `compress/mode=0` (lossless) e `vram_texture=false`; `import_etc2_astc=true` sem efeito (`project.godot:45`).
- F2: três fundos de 1168x2032 (~9,5 MB RGBA8 cada); mais dois cenários de cartas do mesmo tamanho.
- F3: 70 PNG de sprites, 68 MB em disco, ~369 MB RGBA8 se tudo carregado; maiores: `iara_comemora_v3` 2992x2160 (25,9 MB). `caramelo_acao_v3.png` tem 5160 px de largura (>4096). Pendência já registrada em `STATUS.md:89`.
- F4: `estrela_cheia/vazia` 768x736 usadas a 36 px; `moeda` 768x768 usada a 40 px (`ui_kit.gd:265`); botões/painéis reduzidos por `Kit.shrink` (CPU, a cada rebuild do tema).
- F5: `ChapterArt.vignette` carrega 4 folhas inteiras (~46 MB, ~61 MB com mipmaps) só para mostrar 1 quadro (`chapter_art.gd:34,40`).
- F6: tudo é `load()` síncrono; nenhum `load_threaded_*`.
- F7: 7 telas construídas de uma vez; no Jogo há 4 camadas de tela cheia sobrepostas.
- F8: 4 `create_tween`; 1 `CPUParticles2D` one-shot de 48; efeitos do tabuleiro desenhados em `_draw`.
- F9: FPS só medido no PC (~74). Celular nunca medido. Não existe `export_presets.cfg`. Renderer `mobile`, retrato 720x1280, stretch `canvas_items`.

HIPÓTESES (validar no aparelho): H1 memória >300 MB em 3-4 GB de RAM (`adb shell dumpsys meminfo`); H2 VRAM comprimida corta 4-8x (comparar capturas por artefatos na aquarela); H3 larguras >4096 podem falhar em GPUs de entrada; H4 `load()` de fundo PNG pode travar 100-400 ms em CPU fraca; H5 overdraw das 4 camadas; H6 ~350 controles numa trilha de 70 fases (nó leve com `_draw`); H7 `scroll_deadzone` 0 pode disparar `pressed` ao arrastar sobre nós; H8 `rendering_method=mobile` exige Vulkan; H9 fundo único muito alto estoura limite de textura (usar camadas ≤2048 px de lado).

## 6. Arquitetura

- Linhas: `game_screen.gd` 2798; `rules.gd` 1545; `board.gd` 1047; `guardian_card.gd` 767; `profile.gd` 577; `main.gd` 486; `board_art.gd` 457; telas do mapa atual 121-123 (pequenas).
- `game_screen.gd` mistura ~12 responsabilidades; o mapa não deve crescer ali (só contatos: fundo `:632-639` e linhas de capítulo do resultado `:2152-2166`). As telas recebem `app: Control` sem tipo e leem `app.levels/profile/settings` direto; o contrato real é ~10 membros.
- Testes que fixam a apresentação atual: `test_navegacao.gd:63-117`, `test_treino.gd:135-221,441-451`, `test_clareza.gd:369-471`, `test_interface_arte.gd:598-600`, `test_sensacao.gd:568`, `test_fundo_capitulo.gd:14-18`; `tools/playtest.gd:170,330,510`.
- Estrutura proposta (mapa novo ao lado, atrás de chave; telas antigas como reserva):
  1. `data/mapa.json` (format 1, gerado por `tools/generate_map.gd`, validado em `validate`): por capítulo `tema`, `faixas` (de/ate/cenário), `intro`/`fecho`, `nos` (id, x, y, tipo; serpentina determinística; todo id de `load_game()` uma vez).
  2. `scripts/map/trail_data.gd` (carrega/valida; erro → volta ao mapa antigo).
  3. `scripts/map/trail_state.gd` (puro, testável sem cena: estado por nó, atual, portão, "Continuar").
  4. `scripts/ui/trail_node.gd`, `trail_path.gd` (`_draw`/Curve2D), `trail_scenery.gd` (camadas por faixa, 2-3 texturas residentes, crossfade), `chapter_intro.gd`, `trail_screen.gd` (rola até o atual após o primeiro layout).
  5. Integração mínima em `main.gd` (registrar, rotear `open_chapters/open_levels`, caso novo no `go_back`).
  6. Mover o tema por capítulo para um bloco único, aos poucos.
- Decisões: chave por id; capítulo por nome de pasta; leitura leniente; textos em PT-BR.

## 7. Pontos de integração
`main.gd:187-208`, `:270-286`, `:375-394`, `:94-112/145-156/177-182` (sem mudar); `level_loader.gd:24-45,204`; `data/capitulos.json`; `data/arte.json:278-281` + `art_catalog.gd:302-304`; `game_screen.gd:632-639` e `:2152-2190`; `ui_kit.gd:207-256,277-291`; `profile.gd:319-357` (só leitura); `art_catalog.gd:23-33` (`UI_PACK`: usar pacote separado `mapa` com fallback próprio); `audio.gd:109`; `home_screen.gd:77-78`/P51; `tools/playtest.gd`; telemetria opcional.

## 8. Riscos
1. Regressão de testes (manter telas antigas e só rotear; nunca afrouxar teste). 2. "Atual" ambíguo em Teste/Debug. 3. Memória de texturas (3-4 fundos lossless ≈ 30+ MB). 4. Rolagem inicial antes do layout dá zero (esperar um quadro; vale para testes headless). 5. Toque em lista rolável no Android. 6. Perfil v6 deixa builds v5 `read_only`. 7. Gravação não atômica. 8. Prompts dos `fundo_cap3_*`/`mapa_capitulos` no estilo antigo. 9. `test_fundo_capitulo.gd` trava o fallback. 10. Lançamento com 3 capítulos (não assumir 4). 11. Não existe narrativa escrita (parada de conteúdo). 12. Nó de chefe só como `tipo` previsto e desligado (P40 bloqueado). 13. Dependência formal P52←P51←P48.
