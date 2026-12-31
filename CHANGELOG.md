# Changelog

## P73 — Passe melhor (2026-12-31)
**Novo (só no jogo completo; a demo não muda)**
- Oito visuais do Caramelo, que aparecem no tabuleiro, na Início, na trilha, nos retratos e na carta; quatro com luz e faíscas
- Quatro bordas para as cartas, animadas na carta grande
- Curingas: viram fragmento de qualquer carta do jogador, com um toque na página dela
- Passe premium: 2 visuais, 1 borda, 110 curingas e fragmentos em dobro nas vitórias; vitrine no alto da tela; prêmios extras depois do nível 30
- Trilha grátis ganha 6 curingas; Caramelo cinzento e Corda de sisal saem por moedas; Caramelo Apoiador ganha o visual dourado
**Regras:** nenhuma mudança; estrela de carta continua sem dar Poder; curinga não é vendido avulso
**Perfil:** segue v6, com dois campos novos
**Validação:** ver `docs/STATUS.md` (P73). **Nunca rodou num celular.**

## P72 — Jogo completo (2026-12-31)
**Novo (só no jogo completo; a demo continua grátis, sem loja e sem compra)**
- 16 guardiões: entram Cuca, Caipora e Boi-bumbá; o ET ganha retrato, carta na Galeria e estrelas
- Fases dos Convidados: 20 fases novas (ET, Caipora, Boi-bumbá e Cuca), todas com solução em Poder 1
- Presente do dia, três missões por dia e Passe da temporada com 30 níveis, trilha grátis e premium, três temporadas até 13/06/2027
- Loja com guardiões, dicas, pacotes e enfeites; lenço do Caramelo, moldura, festa da vitória e fundo da Início
- Porta dos responsáveis antes de toda compra; **compra só de teste, avisada na tela, nada é cobrado**
- Provedor da Google Play preparado e desligado; nunca testado com a Google
- Preset de exportação `Completo`; os da demo deixam de levar os arquivos do jogo completo
**Regras:** RULES 1.15 (Boi-bumbá pela "Roda do boi"); nenhuma fase antiga muda, goldens iguais
**Perfil:** formato v6, lê os anteriores
**Validação:** ver `docs/STATUS.md` (P72). **Nunca rodou num celular.**

## P71 — Versão da loja (2026-12-31)
**Corrigido**
- Progresso: a gravação não passa mais por cima do único arquivo bom; se ele estragar, o jogo recupera a última cópia (PROGRESSAO §9.4)
- Memória de imagem com tudo carregado: 383 → 148 MB; Início abre mais rápido e a Galeria caiu de 1532 para 48 ms no PC
- Topo da tela não fica mais atrás da câmera do celular
- Emendas retas entre os fundos da trilha; textos `Trilha em chamas!` um por cima do outro
- Desafio do Dia ia parar em 31/03/2027; agora vai até 31/12/2027
- Marcas de teste (dados do teste, energia sem anúncio, "compra de teste") fora da versão da loja
**Novo**
- Botão `Compartilhar` no Desafio do Dia (Android); Privacidade e Licenças em Sobre o jogo; arrastar ligado de fábrica
- Pacote da Play Store: preset `Play Store`, `tools/aab.sh`, ícones, tela de abertura, textos, imagens e passo a passo em `docs/loja/`
- Ganchos para a compra real (restaurar, preço da loja); nenhuma cobrança nesta versão
- 21 testes novos (`test_perfil_seguro.gd`, `test_versao_loja.gd`); regras, fases e goldens sem mudança
**Validação:** `GATE: OK`, 1349 testes, 0 falhas. Pacote exportado aberto e jogado no PC. **Nunca rodou num celular.**

## P70b — Tabuleiro mais baixo em tela alta (2026-12-27)
- Em tela mais alta que 720x1280, a faixa do objetivo e a grade descem 25% da sobra de altura (80 px em 1080x2400); casas do mesmo tamanho, 720x1280 igual
- P68-09 ajustado com aprovação do Marco: a altura do tabuleiro desconta exatamente essa descida, e o teste passa a conferir a posição da faixa
- Validação: as 5 etapas do gate passaram (1328 testes, 0 falhas); playtest all (92 fases) em 720x1280 e caps. 1 a 3 (60 fases) em 1080x2400, 0 falhas; revisor APROVADO

## P70 — Toque para girar, Voltar do Android e ícone do objetivo (2026-12-27)
- Voltar do Android não fecha mais o jogo no meio da fase (`quit_on_go_back=false`); volta uma tela por vez e, na tela inicial, sai
- Com 2 ou mais guardiões na mão, "Toque nele para girar" agora gira o recém-posicionado (antes ele voltava para a mão)
- Depois de `Dica: tire o X do tabuleiro.`, tocar em X sempre tira
- Ícone de guardião da faixa do objetivo: patinha verde no lugar do aro que parecia moeda
- 7 testes novos (`tests/test_toque_e_voltar.gd`); regras, fases e goldens sem mudança
- O APK `export/caramelo_r1.apk` é anterior a isto: regenerar antes da R1
- Gate: `GATE: OK` com 1328 testes, 0 falhas; playtest all (92 fases) 0 falhas; revisor APROVADO na 2ª volta

## P68b — modo compacto do balão e teste do _shrink_ghost; APK da R1 regenerado (2026-12-22)
- `_refresh` do balão respeita `card_bubble_compact` (commit 2294bda)
- 2 testes novos do `_shrink_ghost`, nos dois tamanhos de tela
- APK `export/caramelo_r1.apk` regenerado do commit 2294bda: 209.053.902 bytes, SHA-256 `bdcb942be4198830e4c4c7d29949415f83e25c498c49f05af93510d09bfdbe9f`; ainda não testado em celular
- Decisão do Marco 2026-12-22: sem compressão de textura no APK da R1 (só instalação manual)
- Gate: `GATE: OK` com 1321 testes, 0 falhas, 67 arquivos; playtest all (92 fases) 0 falhas; revisor APROVADO

## P69 — Build de teste para Android e preparação da R1 (2026-12-22)
- Preset Android versionado (`export_presets.cfg`, sem segredos): arm64-v8a, pacote `com.caramelo.lendarios.teste`, `0.1.0-r1`, debug, sem permissão de internet, vibração ligada; tags `lancamento,teste_humano`
- APK `export/caramelo_r1.apk` gerado (209.053.902 bytes, ~199 MiB, acima do teto de 150 MB da Play Store); ainda não testado em celular
- Roteiro da R1 e diagnóstico de tamanho em `docs/TESTE_HUMANO.md` e `docs/STATUS.md`; propostas de compressão não aplicadas
- Métrica "Repete por vontade" trocada: alguma fase com `após vencer` ≥ 1; coluna nova na Tabela C
- BLOQUEIOS: "APK debug não gerado" marcado como RESOLVIDO
- Gate: `GATE: OK` com 1319 testes, 0 falhas; revisor REPROVADO só por docs, corrigido

## P68 — Tela de jogo sem atrapalhar (2026-12-22)
- Balões do objetivo e da carta na faixa entre o tabuleiro e a mão (`BalloonLayout`), na largura toda, sem cobrir casa, mão, mensagem ou ações
- `evo_row` escondida com todos os guardiões em Nível 1; prévia com texto novo; plurais por função única (`count_text`)
- Opções de desenvolvimento escondidas em `teste_humano`/`lancamento`; `Sair` escondido no Android; `Próxima fase` como botão principal na vitória
- Placa atrás dos textos flutuantes e partículas em bolinha; correção do `_shrink_ghost` (véu bege na c1-03, cópia do balão nascia grande demais)
- 52 testes novos; Gate: `GATE: OK` com 1319 testes, 0 falhas

## P67 — Os primeiros minutos: aprender a jogar e ver a Iara cedo (2026-12-22)
- Guia da primeira partida, só na `c1-01`; a estrela do Treino não conta como campanha e, no Modo Teste, o guia não liga
- Nova `c1-03` "Todo mundo pra água!": Caramelo + Iara emprestada, par 2; o latido joga os grileiros no rio e a Iara afoga quem caiu
- Dica da `c1-01` trocada (igual à da `p01`)
- 30 testes novos (`tests/test_guia_primeira_partida.gd` e ajustes); hashes esperados atualizados só por causa de `c1-01` e `c1-03`, com prova fase a fase em `tests/fixtures/levels_sha_p67.json`
- Iara desbloqueia na `c2-03` (aceito pelo Marco em 2026-12-21), e não na `c2-05`
- Gate: `GATE: OK` com 1267 ok, 0 falhas, 66 arquivos; `validate` e Desafio 90 dias ok; playtest all (92 fases) 0 falhas; revisor APROVADO

## Cartas V1 (Ultimate de Cuca e Boi-bumbá, ajustes de pose, nomes corretos) e teste de guarda da TABLE de poses (2026-12-21)
- Marco aprovou a V1 das cartas: Ultimate de Cuca e Boi-bumbá na mesma altura de corpo da carta comum (chaves `pose_box_ultimate` e `pose_margin_ultimate`)
- Ajustes de pose na Ultimate de Saci, Batatão, Mula e Lobisomem (chaves `_ultimate`); Caipora ajustada só na carta comum
- Nomes exibidos corrigidos para Cuca, Boi-bumbá e Caipora, sem mudar os ids; nenhuma regra muda
- Novo `tests/test_carta_pose_table.gd`, teste de guarda da TABLE de poses
- Gate: `GATE: OK` com 1242 testes; revisor APROVADO

## Efeitos sonoros aprovados e estudo de evolução (2026-12-21)
- Marco aprovou os 12 efeitos sonoros (botao, estrela, impacto, splash, vitoria, derrota, abducao, fogo, combo, derrota_invasor, latido, redemoinho), em `assets/audio/sfx/` e listados como `sfx` em `data/audio_aprovados.json`; combo e derrota_invasor foram refeitos e a escolha foi a candidata C nos dois
- Fecha a pendência (b) do P38: os efeitos passam a tocar no jogo, junto com voz, música e ambiente
- Pendência (a) do P38 (ouvir uma cadeia por capítulo com música e ambiente) segue aberta
- Criado `docs/ESTUDO_EVOLUCAO.md` (estudo; aguarda decisões do Marco)
- Gate: `GATE: OK` com 1233 testes; revisor APROVADO. Nenhum arquivo de arte foi apagado

## Cartas de Cuca, Caipora e Boi-bumbá, ET remontado, RULES 1.14 e site — commits Fase N / cartas (2026-12-18)
- Lotes 20 a 23 aprovados pelo Marco (28 itens; 48 créditos gerados; saldo 173,01). ET t3c aplicado (escala ≤ 1,05) e carta do ET remontada com as peças aprovadas
- Cartas de Cuca, Caipora e Boi-bumbá montadas com 9 camadas cada, só em `card_preview` e na página de cartas; fora de `GUARDIAN_ORDER`, Galeria e `guardians.gd` até P64–P66 (ajuste de `flora_clear` do Boi no P66)
- Borda de metal comum em todas as cartas (`COMMON_BORDER`)
- RULES 1.13, 1.14 e 1.14.1: Cuca, Caipora e Boi-bumbá, regra 10.9 e cores de jogo aprovadas (#5A4DBF, #73B326, #E040A0); alternativa B "Roda do boi" condicional ao P66. P43 escrito, aguarda revisão e a decisão D1 do Marco
- Preço do Curupira alinhado a R$ 4,90; proposta de chefes e modo em `docs/PROPOSTA_CHEFES_E_MODO.md` (aguarda o Marco)
- Site local (`tools/gerar_site.py`, `site/` ignorado); cópia do site preparada em repositório separado, sem commit nem deploy; Vercel é do Marco. Gate: `GATE: OK` com 1233 testes

## Habilidades aprovadas, RULES v1.13, carta do ET e site — commits Fase N / cartas (2026-12-18)
- Marco aprovou as habilidades recomendadas: Cuca "Vira sapo!", Caipora "Caçador marcado", Boi-bumbá "Chama pra dançar" e ET (raio trator mantido). RULES v1.13 escrita (4.14, 4.15, 4.16, 10.9; ET vermelho e círculo do alvo branco; ordem global renumerada sem mudar resoluções antigas)
- P64, P65 e P66 criados em `docs/PROMPTS.md` (Fase N), todos aguardando (dependem de R2 e OK-E7)
- Carta do ET montada com 9 camadas (7 peças aprovadas no lote 18); Ultimate v1 e ornamento t2 v2 seguem candidatos aguardando o Marco; 24 estilos das 6 cartas e ornamento do Lobisomem aprovados
- Ferramentas novas: `tools/normalizar_carta_et.py`, `tools/shot_card_et.gd`, `tools/gerar_site.py` (+ `tools/site/`); site gerado localmente em `site/` (98 MB), não publicado
- Lotes 18 e 19 de arte; saldo 221,01 créditos
- Gate: `GATE: OK` com 1233 testes; revisor APROVADO

## Lote 18 e propostas de habilidades: aprovações do Marco (2026-12-18) — sem Pxx, aguardando o Marco
- Aprovados na conversa: ornamento épico da Mula (v2), ornamento épico do Lobisomem (v2, montado em `assets/ui/cartas/lobisomem/` como oval alto ~89% da largura) e Lobisomem de frente (pose v1, Ultimate v4)
- ET de Varginha: animações parado e comemora aprovadas, mas não copiadas para `assets/` (VRAM ~41 MB); ação encerrada sem refazer. O jogo segue com a base estática
- Lote 18 (cartas do ET, 7 peças, 11,5 créditos; saldo 238,51 para 227,01) gerado e aguardando o Marco. Ultimate e ornamento épico do ET esperam a habilidade escolhida
- Novo `docs/PROPOSTA_HABILIDADES.md` (Cuca, Caipora, Boi-bumbá e ET): Cuca opção 1 "Vira sapo!" recomendada; P64 proposto (sem entrar na fila); regra 10.9 proposta; correção de texto pendente na RULES 4.13.12 (ET verde-limão para vermelho)
- Estilos das 6 cartas (Cobra, Boto, Galafuz, Mula, Lobisomem, Mãe-de-Ouro) seguem aguardando o Marco
- Gate: `GATE: OK` com 1233 testes em 2026-12-18

## Lote 17: candidatas do Lobisomem, Mula e ET vermelho (2026-12-17) — sem Pxx, aguardando aprovação do Marco
- Carta do Lobisomem refeita: poses de frente em cinza-ardósia (lote_17 pose v2 v1 e Ultimate v2 v4) e refação da base de frente; ornamento épico da Mula (v2 v2, anel redondo) e do Lobisomem (t2 v4, faixa lilás, anel a 90%). Nada aprovado nem copiado para `assets/` nesta rodada
- ET de Varginha vermelho: base v3 aprovada pelo Marco; cor de jogo `#CC2E5C` no código e golden de `test_tipografia` atualizado (registrado em `docs/DECISOES.md`)
- Animações do ET: parado candidata e comemora t2 candidata; ação reprovada duas vezes (sem nova tentativa agora; o jogo usa só a base estática)
- Créditos Ludo: 55 gastos (lote_17 35, refações 11, ação t2 9); saldo 238,51
- Gate: `GATE: OK` com 1233 testes; revisor APROVADO (Opus)

## Trilha: portais, cipó e ícones ligados (2026-12-17)
- Portais de rio e de mata, cipó fechado e ícones de pegada atual e lanterna do desafio ligados na trilha (`TrailArt.SLOTS`)
- Arte aprovada da trilha entra no build de teste apenas com a decisão do Marco sobre o P52
- Pendências técnicas do revisor registradas em `docs/STATUS.md` (cobertura do teste de arquivos, cipó sem teste de ligação, escala do portal do rio)

## Cartas do lote 1: Cobra Grande, Boto e Galafuz (2026-12-17)
- Cartas do lote 1 montadas com os estilos recomendados (Épico, Prata, Ouro e Platina)
- Refação da Platina da Cobra Grande (2ª refação) incluída no lote 12
- Estilos aguardam conferência do Marco no teste; nada aprovado ainda por este registro
- Lote 2 (Mula, Lobisomem, Mãe-de-Ouro) com peças-base geradas, aguardando aprovação

## Arte da trilha e cartas (2026-12-17) — sem Pxx
- Sete peças da trilha aprovadas pelo Marco e ligadas em `TrailArt.SLOTS` (rio_f1, rio_f3, mata_f2 com tom verde, no_pedra, no_musgo com miolo limpo por `tools/clear_center.gd`, no_prova, marco)
- Ajustes do revisor em `trail_screen.gd`: textura da prova lida uma vez, "20" da prova bloqueada sobe 8 px, cadeado com radius+30
- Gerado e aguardando o Marco, ainda não ligado: lote 10 da trilha (portal_mata, portal_rio, cipo_fechado, ícones de pegada e lanterna; 7,5 créditos)
- Cartas dos 6 guardiões que faltam: 54 itens `carta_*` criados no manifesto (pendentes); etapa 1 (Cobra Grande, Boto, Galafuz) com 15 peças-base recomendadas, aguardando o Marco; etapa 2 e lote 2 não iniciados
- Gate: `GATE: OK` com 1233 testes; test trilha 14 ok; revisor APROVADO; créditos gastos na sessão 34,5 (saldo 375,01)

## P52 — Mapa de capítulos em trilha (2026-12-16) — não publicado, aguardando commit
- Trilha única de baixo para cima (A Mata, O Rio, O Interior oculto no lançamento) substitui a tela Capítulos; a lista de fases fica só no Treino (botão no pé da trilha) e no Sandbox (Debug)
- Estados (bloqueada, atual, aberta, vencida 1–3★) derivados só do perfil salvo; nenhum campo novo, `FORMAT_VERSION` igual
- Token anda só após vitória nova, marcado no main (`trail_walk_from`) e consumido na primeira abertura da trilha; rejogar nunca anda
- `data/mapa.json` gerado por ferramenta (`bash tools/godot.sh mapa`); o validate reprova arquivo ausente ou desatualizado
- Arte só aprovada, com formas de reserva em `TrailArt.SLOTS`; textos novos em `docs/CARTOES.md` §10; `chapters_screen.gd` removido; testes antigos reescritos mecanicamente
- Gate: `GATE: OK` com 1233 testes; playtest 92 fases e determinismo OK; revisor APROVADO

## P51 — Tela inicial nova (2026-12-16)
- Nova `home_screen` com `continue_target` (calculado em `scripts/map/trail_state.gd`), que leva o jogador direto à próxima fase pendente
- `card_tile.gd` extraído da Galeria e reutilizado na tela inicial
- Desvios da spec registrados em `docs/DECISOES.md`
- Testes em `tests/test_tela_inicial.gd`
- Gate: `GATE: OK` com 1219 testes; playtest e determinismo OK
- Revisor reprovou só por documentação; corrigido e revisão refeita

## P48 — Galeria de Guardiões (2026-12-16)
- Galeria em grade de 3 colunas com miniaturas da carta P47; bloqueado em silhueta com cadeado, pago como prévia com etiqueta `Emprestado`
- Carta grande como página por cima da grade, com botões e mensagens de hoje; bloqueado vira linha de texto `Bloqueado` (sem botão desativado)
- Cerimônia de `Subir estrela` (2,30 s, toque pula, sem Tween); `tests/test_estrelas.gd`, `test_guardiao_pago`, `test_clareza` e `test_p29_ajustes` reescritos só no caminho até o nó
- Ajustes do revisor: cores claras forçadas nos textos da tela e rolagem oculta com a carta aberta
- Gate e playtest ainda não fechados: P48 fica `[ ]` até o orquestrador concluir

## P38 — Etapa 4b: áudio (2026-12-16)
- Tabela kind→som e voz por guardião (12 vozes aprovadas no A1); música do menu e uma por capítulo (Treino usa a da Mata); ambiente por capítulo, um por vez; música e ambiente abaixam na resolução
- Volumes separados Música (padrão 70) e Efeitos, com migração do `volume` antigo; ícone `icone_musica`; "Pular animação" corta os sons da cadeia; arquivo ausente = silêncio
- Efeitos só tocam se aprovados em `data/audio_aprovados.json` (filtro em `Sfx.play`); os 10 efeitos refeitos seguem pendentes, então nenhum efeito sonoro toca hoje
- Gate: `GATE: OK` com 1182 testes; testes de áudio P38 com 31. Playtest `all`: 92 fases, 0 falhas (720x1280), 350 s, sem erro de áudio
- Revisor APROVADO na 2ª volta (a 1ª reprovou os efeitos não aprovados que tocavam)

## P47 — Carta animada: componente (2026-12-11)
- Carta animada como componente em `scenes/ui/guardian_card.tscn`, com dados em `data/cartas.json`
- Arte própria para Caramelo, Saci e Iara; os outros 9 guardiões usam fallback
- Mini grade de alcance; inclinação 2.5D com luz por categoria; miniatura sem shader
- Gate: `GATE: OK`; `test_carta_animada` 16 ok. Revisor APROVADO
- FPS no PC ~74 (pior quadro 40–75 ms); celular não medido (registrado em BLOQUEIOS, não bloqueante). Vídeo em `reports/p47/carta_5_categorias.avi`
- Pendências para o P48: `_fit` só recalcula densidade em RESIZED; SubViewport nasce UPDATE_ALWAYS; `entry_of` relê JSON inválido sem aviso; teste do alcance sem forma esperada para Cobra, Batatão e Boitatá; mini grade pequena na miniatura

## P54 — Sensação: vibração, transições e partículas (2026-12-11)
- Vibração curta: 30 ms no Bateu, 45 ms na derrota de invasor, 100 ms na vitória; nunca com Pular/instant nem na derrota do jogador. Ajuste "Vibração: ligada/desligada" nos Ajustes, ligada por padrão
- Transição de 0,2 s entre telas (fade só visual; a troca é imediata)
- Partículas de vitória (CPUParticles2D, 48, uma vez) com a cor do capítulo: verde na Mata/Treino, azul no Rio, terra no Interior, dourado no Infinito/Desafio. Só com arte ligada
- Gate: `GATE: OK` com 1140 testes (test_sensacao 18). FPS PC cap1 ~74 média, pior quadro ~90–100 ms. Revisor APROVADO (2 rodadas)
- Modelos: test-writer Sonnet (padrão); dev-gdscript Sonnet (padrão); revisor Opus (padrão; APROVADO); doc-keeper Haiku (desceu: mecânico). Sem designer (contrato no cabeçalho do teste)

## P53 — Tabuleiro com menos texto e resultado animado (2026-12-11)
- Faixa do objetivo em ícones; texto completo no balão do objetivo, que abre sozinho ao entrar na fase e encolhe até a faixa. Dica e "Sozinho, faria isto." e cartão de regra num balão do guardião ao tocar
- Tabuleiro maior: casa 90→109 px com arte, 104→114 sem arte, em 720×1280
- RESOLVER segue o único botão principal; painel de derrota do P36 intacto
- Resultado animado depois que o painel abre: estrelas caem uma a uma, moedas voam até o contador, fragmentos até a miniatura do guardião; até 2,43 s em 1×, metade em 2×, tocar pula. Nenhum texto mudou de palavra; sem arte nova
- Gate: `GATE: OK` com 1097 testes (test_tabuleiro_limpo 42); playtest all 92 fases com 0 falhas (720x1280); cap1 em 1080x2400 sem erro; capturas em `reports/p53/` (fora do git). Revisor APROVADO na 2ª volta (toque duplo no Android e sons das estrelas corrigidos)
- Modelos: designer-regras Opus (padrão); test-writer Sonnet (padrão; 3 chamadas: testes, 3 correções do próprio teste, 2 testes de regressão); dev-gdscript Sonnet (padrão; 2 chamadas); qa-runner Haiku (padrão); revisor Opus (padrão; 2 voltas: REPROVADO e APROVADO); doc-keeper Haiku (desceu: mecânico)

## P46b — Estrelas do guardião: implementação (2026-12-11)
- Subir estrela gasta fragmentos com custos 10/30/80/200 (escolhidos pelo Marco), categorias Bronze a Ultimate, conforme PROGRESSAO §22
- Botão "Subir estrela" na tela Guardiões; Desafio do Dia e Modo Infinito dão fragmentos
- Testes: `test_estrelas` 25 ok
- Gate: `GATE: OK` com 1080 testes (55 arquivos)
- Revisor APROVADO
- Pendências: (1) `tools/simulate_stars.gd` `_can_raise` e `_star_cost` duplicam `raise_star` de propósito, para comparar custos; (2) `infinite.gd` só chama `apply_unlocks` quando há fragmentos, diferente do texto da §22.5; (3) `_star_ready_lines` em `game_screen.gd` usa o perfil do momento em que o painel aparece

## P50 — Tipografia e textos do jogo (2026-12-11)
- Fontes: Baloo 2 (800/700/500) e Nunito (700/400) por FontVariation das versões variáveis (OFL); DejaVu Sans Bold de reserva para ★ ☆ ✓ ↶; estilos nomeados em `scripts/ui/text_styles.gd` (ESTILO_ARTE §15); contorno sépia #3A2A20
- Título com degradê dourado (shader `title_gradient`) no nome da fase, Vitória/Derrota, títulos das telas e nome do guardião na carta, só com arte; flutuantes na cor do guardião da vez, tamanho por dano, entrada 0,30 s; plaquinha de madeira com o nome do guardião na mão (com arte). Nenhum texto mudou
- Gate: `GATE: OK` com 1055 testes (test_tipografia 28); playtest all 92 fases com 0 falhas (720x1280) e cap1 20 fases com 0 falhas (1080x2400); capturas antes/depois em `reports/p50/` (fora do git)
- Revisor APROVADO na 2ª volta (1ª: degradê faltando em 3 lugares, título desalinhado ao trocar de modo, fonte da plaquinha sem cache)
- Pendências: "4 ObjectDB instances leaked" em `test tipografia`; "Cadeia!" cobre "Fuuu!" no tabuleiro (já era antes; olhar no P53); flutuante rasteriza vários tamanhos na entrada (conferir no aparelho)
- Modelos: diretor-arte Sonnet (padrão; baixou fontes com curl e aplicou correção de 1 linha em sync_gradient, orquestrador); test-writer Sonnet (padrão; 3 chamadas: testes, correção de 2 testes, testes da revisão); dev-gdscript Sonnet (padrão; 2 chamadas: código e correções); qa-runner Haiku (padrão); revisor Opus (padrão; 2 voltas: REPROVADO e APROVADO); doc-keeper Haiku (desceu: mecânico)

## P46 — Estrelas do guardião: especificação (2026-12-11)
- PROGRESSAO §22 (só design, não está em vigor): subir estrela gasta fragmentos e substitui a §20 onde conflita; fragmentos também no Desafio e no Infinito; reconciliação em 22.10; efeito nos P43–P45 em 22.11; 18 casos de teste para o P46b
- CARTOES §6: textos das estrelas
- Ferramenta nova: `bash tools/godot.sh stars` (simulação determinística, fora do gate; `--selftest` 106 ok)
- Simulação: 10/25/50/100 falha a meta "ninguém Ultimate antes do dia 90" (Caramelo no dia 19); 10/30/80/200 cumpre as 3 metas nos dois builds (Caramelo Ultimate no dia 96). Recomendação: 10/30/80/200
- Achado: Boto preso em Prata e Curupira quase sem fragmentos (conteúdo: o exemplo do solucionador quase não usa os dois no Desafio/Infinito). Para o level-designer
- Gate: `GATE: OK` com 1027 testes. Revisor APROVADO (ajustes menores aplicados). Parada OK-P46 aberta para o Marco (D1–D6)
- Modelos: designer-regras Opus (padrão, especificação) + Sonnet (desceu, ajustes de texto); solver-engineer Sonnet (desceu: ferramenta de simulação com spec pronta); revisor Opus (padrão, APROVADO); doc-keeper Haiku (desceu)

## P37 — Animações por código (2026-12-11)
- Assinatura por guardião (12 animações, até 0,6 s, dentro dos `punches` do board_art); reações do invasor (pisca branco, firme, escudo, afunda, tonto, fumaça); pausa de impacto de 0,07 s só no Bateu
- Ritmo novo: STEP 0,32→0,15 s; voo da derrota em paralelo; vitória ≤ 1,2 s (CHEER_TIME 1,0); derrota ≤ 1,0 s. Fase de 4 guardiões c2-20 de 10,58 s para 4,58 s
- 2× e "Pular" cortam todas as animações; pendências do P36 resolvidas: pulo no pisca-pisca fora da telemetria, mensagem limpa na fase 0 e bola do Batatão no passo a passo
- Ferramenta nova: `bash tools/godot.sh video <cap> <arquivo.avi> [quadros]`; vídeos de cap1 (mata), cap2 (rio) e cap3 (interior) em `reports/p37/videos/`, fora do git
- Gate: `GATE: OK` com 1027 testes; playtest all 92 fases com 0 falhas; FPS no PC ~74 (pior quadro 85,6 ms); celular não medido. Aprovação dos vídeos pelo Marco pendente (bloqueia a R2)
- Pendências não bloqueantes: falta teste da bola no ricochet; faltam testes diretos da trava entre assinaturas e do Resultado sem arte com voo no ar (14.7 itens 3 e 6); aproximações visuais (pegadas do Curupira, rastro da Mula, tonto sem giro, BACK ~10%) — diretor-arte, se o Marco reprovar
- Modelos: diretor-arte Sonnet (padrão; 2 chamadas: tabela e ritmo); test-writer Sonnet (padrão); dev-gdscript Sonnet (padrão; 2 chamadas: código e ferramenta de vídeo); qa-runner Haiku (padrão); revisor Opus (padrão, APROVADO); doc-keeper Haiku (desceu: mecânico)

## P36 — Clareza da derrota (2026-12-11)
- Painel de derrota mostra "Faltou derrubar: <invasor> (N de vida)" e "Faltou T de vida no total."
- Diagnóstico por sobrevivente (ninguém acertou / o escudo segurou / levou D de V); sobreviventes piscam 0,8 s
- "Ver passo a passo" reproduz os mesmos eventos, um por toque, com seta; guardião da vez mostra "Agora: n · Nome"
- "COMBO xN" vira "Cadeia!" (Combo: N golpes, mesmo som); aviso de Poder antes do RESOLVER; Infinito e Desafio mantêm o painel antigo. Nenhuma regra mudou
- Gate: `GATE: OK` com 1010 testes; playtest all 92 fases com 0 falhas; capturas em `reports/p36/720x1280` e `reports/p36/1080x2400` sem texto cortado; revisor `APROVADO` na 1ª volta
- Pendências não bloqueantes: pisca-pisca conta "Pular animação" na telemetria (`game_screen.gd:1117`); `_set_turn` não limpa `msg_label` (`:1276`) — dev-gdscript, P37; faltam capturas do passo a passo aberto, do aviso de Poder e do painel com 4 sobreviventes — qa-runner, P37; passo a passo não posiciona a bola do Batatão no `ricochet` — P37; sobreviventes do mesmo tipo com diagnósticos diferentes ficam ambíguos — designer-regras, depois
- Modelos: designer-regras Opus (padrão); designer-regras Sonnet (desceu: ajustes já especificados nas tabelas e na assinatura de step_text); test-writer Sonnet (padrão); dev-gdscript Sonnet (padrão); qa-runner Haiku (padrão); revisor Opus (padrão, APROVADO); doc-keeper Haiku (desceu: mecânico)

## P33b — Caramelo na mão em vigor (2026-12-11)
- RULES 1.12 em vigor; validador 10.7/10.8 (level_tags, caramelo_tags, âncora, 11 tutoriais adiados); carregador aceita `lesson`
- Tela de resultado ganha ★★ com a frase "Solução pura. Dá para vencer com N guardiões."
- c2-15 e c2-17 ganham Caramelo a mais (lesson cobra, par 3); hash do determinism novo registrado em `docs/DECISOES.md`; teste do audit ajustado (soluções de tamanho par)
- Audit: empurrão muda outro guardião em 73% das fases (Rio 68%); aviso de soma sobe de 8 para 9
- Gate: `GATE: OK` com 978 testes (428 s); playtest all 92 fases com 0 falhas; revisor `APROVADO` na 1ª volta (interrompido pelo limite de uso e retomado)
- Modelos: designer-regras Opus (padrão); test-writer Sonnet (padrão; 2 chamadas: testes C1–C12 e ajuste do test_audit); solver-engineer Opus (padrão, validador); dev-gdscript Sonnet (padrão); level-designer Sonnet (padrão); qa-runner Haiku (padrão, gate e playtest); revisor Opus (padrão, APROVADO; interrompido pelo limite de uso e retomado); doc-keeper Haiku (desceu: mecânico)
- Pendências não bloqueantes: 10.7.4 só testada em c2-15 e c2-17 (falta teste geral nas 70); `reports/ultimo_gate.md` cortado

## P33 — Caramelo na mão: especificação (2026-12-10)
- Proposta em `docs/PROPOSTA_CARAMELO_NA_MAO.md` com o texto exato da mudança de regra RULES 1.11→1.12 (2.4, 2.8, 7.5–7.6, 9, 10.2–10.8), exceção D2 para 11 tutoriais solo, âncora, ★★ do D11 e tabela das 70 fases
- Medições: c2-15 e c2-17 entram (pior solve 253 ms); c2-08 adiada pela âncora
- "Empurrão muda" cairia de 76% para 73% (Rio 78% → 68%); decisão do Marco pendente
- Nenhuma mudança em RULES, código ou fases; OK-P33 segue `[ ]`, aguardando aprovação do Marco
- Modelos: designer-regras Opus (padrão; caiu no limite de uso depois de escrever a proposta); solver-engineer Opus (padrão); revisor Opus (padrão, REPROVADO com 6 pontos de texto); designer-regras Sonnet (desceu: correções já especificadas, teto de 3 Opus); revisor Sonnet (desceu: conferência de checklist; REPROVADO por 1 contagem, corrigida pelo orquestrador conforme prescrito); doc-keeper Haiku (desceu: mecânico)
- Gate: `GATE: OK` com 948 testes (rodado pelo solver-engineer; nenhum código mudou)

## P34 — Lote A do Cap. 2 com o Caramelo (2026-12-10)
- Refeitas c2-03, c2-05, c2-09, c2-10, c2-18 e c2-20 com o Caramelo: ele é necessário e o empurrão muda o resultado em todas
- Audit: as 6 fases saem sem soma; empurrão muda outro guardião em 76% das fases (meta 75%)
- 3 direções do plano foram adaptadas por serem impossíveis com as regras atuais (detalhes em `docs/DECISOES.md`, P34)
- Revisão: 1ª volta REPROVADO (c2-10 travava com Caramelo evoluído; teste do Galafuz sem cobertura); 2ª APROVADO
- Gate: `GATE: OK` com 948 testes; playtest all (92 fases) com 0 falhas antes do ajuste da c2-10, cap2 20/20 depois

## Arte: animações de ação e reação no jogo (2026-12-10)
- Ação (Caramelo, Saci, Iara), comemoração na vitória, susto do Caramelo na derrota (espera de 0,5 s antes do Resultado) e reações de turista, lenhador, grileiro e trator
- Tocar em "Pular" durante a comemoração ou o susto não conta mais como "pulou a animação" na telemetria
- Gate: `GATE: OK`; revisor `APROVADO`
- Pendências opcionais do revisor: teste do fluxo de tela ao pular; `.tres` corrompido em `_anim_sheet` deveria cair no parado

## P32b — Protótipo vira "Treino" opcional (2026-12-10)
- Jogador novo começa em c1-01; o antigo Protótipo aparece como "Treino" opcional no fim da tela Capítulos, com as mesmas recompensas (estrelas, moedas, fragmentos e dica)
- Saci passa a vir com c1-20 e Iara com c2-20
- Perfis antigos não perdem nada: quem venceu ou está no meio do Protótipo mantém estrelas, moedas e desbloqueios
- Modo do P39 renomeado para "Monte a equipe", para não se confundir com o "Treino"
- Gate: `GATE: OK` com 940 testes; playtest all 92 fases (launch_chapters desligado) e 50 (ligado), 0 falhas; revisor `APROVADO`
- Pendência do Marco: "uso livre no Treino" prometido a quem compra Curupira/Cuca não existe no Treino; decidir antes de qualquer ficha de loja

## P32 — Etapa 1: comando audit e fechamento da Etapa 0 (2026-12-10)
- Novo `bash tools/godot.sh audit [filtro] [--equipes]` (fora do gate) em `tools/audit_levels.gd`, com testes em `tests/test_audit.gd`; gera `reports/auditoria/` (audit.csv, audit_equipes.csv, audit_resumo.txt)
- Relatório com formato novo: colunas de soma e empurrão viram "-" quando não se aplicam; saem `solucoes_distintas`, `pct_sem_interacao`, `resolve_sem_empurrao`; entram `tipo`, `soma`, `empurrao_muda*`, `ev_gold`, `repete`, `avisos`
- Resumo: soma sim 15 / não 35; 13 avisos de soma; 11 de chute; gulosa A 18, B 19 de 52; empurrão muda outro guardião em 24 de 33 fases não tutoriais (72%, meta 75%)
- Roteiro do teste com 8 pessoas (`docs/TESTE_HUMANO.md`) e fechamento da Etapa 0: efeitos de arte ligados, voo do derrotado e pulo de vitória presentes
- Gate: `GATE: OK` com 911 testes (antes, 886); gate 365 s; audit completo ~8 s, com `--equipes` ~36 s; revisor `APROVADO`
- Pendências opcionais do revisor: limpar cache entre rodadas do teste, teste de `--equipes`, e gravação parcial se o 2º arquivo falhar em `tools/audit_levels.gd`

## P42 — Energia no Modo Infinito (2026-12-09)
- Energia só no Modo Infinito: 1 por entrada (a sessão vale até voltar à Início ou fechar o app); máximo 5, +1 a cada 30 min pelo relógio do aparelho, com a regra pura por parâmetro e sem `Time` em `scripts/rules*.gd`
- Anúncio com recompensa dá +1, até 2 por data, só pelo `FakeAdProvider`; painel de energia em `scripts/ui/energy_panel.gd` e lógica em `scripts/progress/energy.gd`
- Perfil v5 com seção `[energia]` e migração silenciosa (cheia); testes de versão 4→5 reescritos em `test_perfil`, `test_dicas_perfil`, `test_infinito` e `test_guardiao_pago`, e dois testes do Infinito passam a tirar o retrato do perfil depois da entrada
- Campanha, Treino, Provas, Desafio e sandbox não gastam energia; fases e goldens não mudam
- Gate: `GATE: OK` com 886 testes; playtest completo, 92 fases, 0 falhas em 1080x2400; revisor `APROVADO`

## Docs — Energia, nível do herói e monetização (2026-12-09)
- Especificação de energia (PROGRESSAO §19), nível do herói, ★ de carta e habilidade (§20), sobre a proposta de Coleção aprovada
- Decisões de monetização MD6 e MD9 registradas em `docs/DECISOES.md` e `docs/PLANO_MONETIZACAO.md`
- Fila da Fase I (P42–P45, com P43b e P43c) em `docs/PROMPTS.md` e `docs/STATUS.md`
- Só documentos: nenhum código, arte ou teste alterado, portanto sem gate

## P30 — Conta de verdade (design) (2026-12-09)
- Só design: `docs/CONTA.md` com provedor (Supabase novo em São Paulo, por escolha do Marco), conta opcional só para adulto, perfil local como fonte da verdade e livro de saldos por aparelho com etapa `settle`
- Id do aparelho em `aparelho.cfg`; merge de dois perfis, sincronização offline-first e proposta de banco em SQL (só texto, não executado)
- LGPD e ECA Digital com confirmação do advogado; 11 perguntas ao Marco e 12 ao advogado registradas em `docs/BLOQUEIOS.md`
- Plano de 8 casos e 20 testes para o P30b (merge puro, sem rede); P30b/P30c ficam fora de `docs/PROMPTS.md` até ordem do Marco
- Nenhum código alterado, portanto sem gate; revisor `APROVADO` na 2ª rodada. A conta de verdade não foi implementada (projeto Supabase ainda não existe)

## P27 — Telemetria local (2026-12-09)
- Telemetria em `scripts/ui/telemetry.gd`, gravada em `user://telemetria.cfg` (separada do perfil): sessões, tempo até o 1º RESOLVER, e por fase tentativas, derrotas, vitória, estrelas, segundos, dicas e pulos de animação, além de repetição por estrelas
- Cada derrota guarda os invasores que sobraram (tirados do estado final de `Rules.resolve`); ganchos em `main.gd`, `game_screen.gd` e `daily.gd` (`make_result` passa a devolver `enemies`, texto de compartilhamento igual)
- Ajustes ganham Registrar, Exportar e Apagar dados do teste (padrão ligado; nada sai do aparelho; sem nome, e-mail, ID ou modelo do aparelho); formato em `docs/TESTE_HUMANO.md` (T1–T9)
- Desafio e Infinito gravam com ids próprios, mesmo com Modo Teste; Apagar só regrava no próximo gancho
- 27 testes novos em `tests/test_telemetria.gd`; `GATE: OK` com 841 testes e 0 falhas; revisor `APROVADO` na 2ª rodada (a 1ª reprovou por falta de teste de tela dos casos 6 e 19)

## Arte do elenco no jogo (2026-12-09)
- 12 personagens entram como imagem parada: Curupira, Batatão, Boitatá, Boto, Galafuz, Cobra Grande, Mula, Lobisomem, Mãe-de-Ouro, Garimpeiro, Drone e Influencer; 9 retratos novos; só o ET segue como ficha
- Pisos de trilha, rio sujo, pegada e fogo no chão, aprovados pelo Marco
- Base gerada, ainda sem aprovação nem integração: ET (v2), Cuca, Caipora, Boi-bumbá e Negrinho do Pastoreio (este sem regras, fora do jogo)
- Gate com `GATE: OK`; playtest `all` com 92 fases e 0 falhas; revisor `APROVADO`
- `reports/.gdignore` criado: o import do Godot deixou de varrer as capturas
- Pendências do revisor: rio sujo sem arquivo deixa a casa sem piso (`floor_path`); `is_still` com quadros 0 conta como imagem parada (`has_art` deveria exigir altura do quadro > 0)

## P29 — Interface com arte (2026-12-09)
- Tela inicial nova (logo, 7 botões e controle de som), além de Configurações, Sobre o jogo e Sair
- Kit de interface aplicado em todas as telas, com volta à interface antiga quando faltar arte
- Retratos de Caramelo, Saci e Iara; tabuleiro pintado em todas as fases (peça sem arte vira ficha)
- Efeitos animados de latido, splash e redemoinho (ataque do Saci); textos da interface mais claros
- Gate com 807 testes e `GATE: OK`; playtest `all` nas 4 configurações (arte/sem arte, 720x1280 e 1080x2400) com 92 fases e 0 falhas
- Revisor `APROVADO`; visual aprovado pelo Marco; contraste ≥ 4,5:1 ainda não conferido (pendência em docs/STATUS.md)

## P28 — Clareza (2026-12-07)
- Cartão de uma frase para os 13 guardiões (`scripts/ui/cards.gd`, `docs/CARTOES.md`)
- Chave de estrelas por capítulo em `data/capitulos.json`; padrão 0 mantém o comportamento anterior
- Opção de lançamento `caramelo/launch_chapters`: sem capítulo 3, 9 guardiões, Desafio próprio em `data/daily/2027_lancamento.json` e Infinito com 200 fases; comando `daily --check --lancamento`
- Gate com 772 testes e `GATE: OK`; playtest `all` com a opção desligada (92 fases) e ligada (50 fases), 0 falhas
- Revisor `APROVADO`; pendências em docs/STATUS.md

## P26 — Modo Infinito (2026-12-07)
- 300 fases por semente em `data/infinite/bloco_1.json`, geradas por `tools/generate_infinite.gd` (`bash tools/godot.sh infinite`), com solução conferida e âncora da regra 4 do INFINITO §3
- Perfil v4 com migração; botão "Modo Infinito" abre ao vencer o Capítulo 1 (101+ pede o 2, 201+ pede o 3)
- 5 moedas por fase nova vencida
- Alvo de playtest `infinito` (10 fases, 0 falhas)
- Gate com 754 testes e `GATE: OK` (conferência do Infinito ~52 s, teto de 60 s); revisor `APROVADO`
- Pendências em docs/STATUS.md: teste da âncora confere só a leitura fraca, `validate` com filtro roda o `--check` do Infinito, custo do `_tick` no solve sem bench

## Curupira pago — compra falsa (2026-12-07)
- Curupira sai do desbloqueio do Capítulo 1; nas fases que o têm, entra emprestado em Poder 1, e nenhuma fase exige pagamento
- Comprar o Curupira o torna seu (coleção e evolução); a compra é falsa (`PurchaseProvider` e `FakePurchaseProvider` em `scripts/purchases/`), só em debug, sem dinheiro e sem rede
- Preço de exibição R$ 4,90, a confirmar
- Cuca só registrada como paga; ainda não existe no jogo
- Gate com `GATE: OK`; revisor `APROVADO`
- Pendências em docs/STATUS.md: tela Guardiões sem conferência visual, build de lançamento sem teste automático, e loja real para o Curupira ser comprado no jogo publicado

## P-ARTE — Integração da arte no Capítulo 0 (2026-12-07)
- Arte no tabuleiro do Capítulo 0: personagens parados, pisos Mata/Rio/Pedra, fundo, moldura, sombra e efeitos parados
- Tweens de golpe, derrota e vitória (só visual)
- `data/arte.json` lido por `scripts/ui/art_catalog.gd` e aplicado por `scripts/ui/board_art.gd`; fallback por fase quando falta arte
- Ajuste `Arte: ligada/desligada`
- Gate com `GATE: OK`; revisor `APROVADO`
- Pendências em docs/STATUS.md: animações de ação e comemoração, memória das texturas (~100 MB), uma só variação por piso, conferências visuais e de desempenho

## P25 — Dicas no perfil v3 + AdProvider falso, sem rede (2026-12-07)
- Saldo de dicas no perfil (perfil v3 com migração): começa com 3, teto 99; +1 ao vencer pela primeira vez a última fase de cada capítulo; +1 por anúncio falso, até 3 por dia; compra por 60 moedas
- `AdProvider` e `FakeAdProvider` em `scripts/ads/`, sem rede e sem anúncio real
- Botão "Dica (N)" na fase e painel "Sem dicas" quando o saldo zera
- "Pular fase" só desenhado, conforme PROGRESSAO §13.7
- Gate com 660 testes e `GATE: OK`; revisor `APROVADO`
- Pendências: sem conferência visual do painel (playtest com capturas não rodado); anúncio falso não aparece em APK release (exige debug)

## P24 — Espetáculo e som (2026-12-06)
- Autoload `Sfx` com pool de 6 vozes, mudo e volume; id de som ausente vira silêncio
- Tabela de som por evento e por guardião em `scripts/ui/event_fx.gd` (Curupira, Lobisomem e Mãe-de-Ouro sem som no ato: o barulho vem dos eventos)
- Invasor derrotado voa para fora do tabuleiro (só visual)
- Ajustes `Volume` (passos de 10, padrão 80) e `Som: ligado/mudo`; botão toca `botao`; resultado toca vitória/derrota e estrelas
- Gate com 631 testes; playtest das 92 fases em 1080x2400 sem falhas nem erro de áudio; revisor `APROVADO` com ressalvas aplicadas
- Pendências: sons gerados sem aprovação do Marco (manifesto: gerado); rotação do voo sem teste nem captura

## P23 — Ritmo casual (2026-12-06)
- Ajustes novos: `Arrastar para posicionar` (padrão desligado) e `Tremor da tela` (padrão ligado); arrastar guardião da mão e posicionamento já feito seguem o mesmo caminho do toque-toque
- Prévia "Sozinho, faria isto." do primeiro golpe, calculada com `Rules.resolve` numa cópia do estado e com cache
- Tremor por tipo de evento (acerto 0,4 · tonto/queimadura 0,5 · derrota 0,6 · afogamento 0,7 · batida 1,0), zerado quando "Pular animação" está ligado
- Gate com 611 testes; playtest das 92 fases em 1080x2400 sem falhas; revisor `APROVADO` com ressalvas aplicadas
- Pendências visuais (não bloqueantes): playtest em 720x1280 e captura da prévia e do arrasto em ação ainda não conferidos; sem teste de mouse sintético no tabuleiro

## P22 — ET de Varginha (mecânica de temporada) (2026-12-06)
- Guardião de temporada `et_varginha` (Mítico, ordem 4) com alvo obrigatório: campo `target` no posicionamento (`"tx"`/`"ty"` nos arquivos); a ordem global foi renumerada (Boto 5 … Mãe-de-Ouro 12)
- Eventos novos `abduct` e `drop` (EventFx com texto e cor); solucionador com até 24 alvos por casa; interface do alvo (RESOLVER só libera com alvo válido de todo ET)
- Fases sandbox `et_1`, `et_2` e `et_3` em `data/levels/sandbox/`; hash das 89 fases antigas inalterado (7b8290d2…) e goldens intocados
- RULES v1.11 (seção 4.13); testes: 33 novos em `tests/test_et_varginha.gd` e 8 em `tests/test_et_interface.gd`
- Gate `tools/check_all.sh` com `GATE: OK` (593 testes, 33 arquivos); playtest et_1..3 ★★★; revisor `APROVADO` na 2ª volta
- Pendências não bloqueantes (desempenho com ET + 3 guardiões, gerador sem `target`, comentário de teste, regra do cancelamento de alvo, ET fora do Desafio) em `docs/BLOQUEIOS.md`

## P21 — Proposta de chefes (só design, sem código) (2026-12-06)
- `docs/CHEFES.md` escrito pelo designer-regras: Tratorzão (Rei do Desmate, com Couraça), Draga Monstra (suja o rio ligado) e Coronel Bigodão (com Cerca de posicionamento)
- Casos de teste em ASCII e fase de exemplo para cada chefe, conferidos só de cabeça (sem validador)
- Riscos registrados: couraça antes do escudo; Mãe-de-Ouro em Poder ≥2 abre exceção à RULES 4.11.4; limite de dano único por tipo no solucionador; `_dirt_decides` sem equivalente para a Draga; função única `fence_cells`; `margin_cap` próprio para Draga e Coronel
- Pendência: contagem de soluções das fases de exemplo ainda não medida
- Gate não executado (nenhum código alterado); `docs/RULES.md` não alterado, aguardando aprovação do Marco

## P20 — Validação final e roteiro de teste humano (2026-12-06)
- Ferramentas de medição: `tools/determinism_check.gd` (`bash tools/godot.sh determinism`, 0 diferenças em 534 resolves), `tools/perf_report.gd` (`perf`) e `tools/fps_playtest.gd` (`fps cap1`); comandos novos em `tools/godot.sh`
- Teste novo `tests/test_salvar_carregar.gd` (5 fases com 3★ e reabertura, derrota sem gravar, replay sem pagar, evoluir 150 → 125 moedas, p06 depois de reabrir)
- `docs/VALIDACAO.md` com gate, validate, desempenho, determinismo e FPS (PC: 75,0 com V-Sync, 860,6 sem); `docs/TESTE_HUMANO.md` com o roteiro para 5 pessoas
- Playtest `all` 1080x2400: 89 fases, 0 falhas, rc=0, 275 capturas (com `GT=5400`); 720x1280 também 89/89
- Pendências não bloqueantes: APK Android não gerado (passo a passo em `docs/BLOQUEIOS.md`) e FPS em celular não medido
- Gate `tools/check_all.sh` com `GATE: OK` (551 testes, 0 falhas)

## P19 — Interface funcional completa (sem arte) (2026-12-05)
- Telas em `scripts/ui/`: Início, Capítulos (sandbox só no modo debug), Fases com estrelas, Jogo + Resultado, Guardiões e Ajustes (salvos em `user://ajustes.cfg`); `scripts/main.gd` passa a cuidar só da navegação
- Mão com rolagem e fichas em duas linhas com nome curto; badges de ordem; Curupira com "P"; faixa Dia/Noite
- Pré-visualização de alcance de todos os guardiões, incluindo o alvo provável do Boto (calculado por `Rules`)
- Dica: uma por sessão na Progressão, grátis no Teste; lida de `data/hint_examples.json`, gerado por `bash tools/godot.sh hints` (`tests/test_dicas.gd` falha o gate se estiver desatualizado)
- EventFx com texto e cor para os 21 tipos de evento; velocidade 1×/2× e "Pular animação"; modo debug não grava progresso de fase bloqueada
- Playtest com `all-chapters` e tamanho LxA (`tools/ui_driver.gd` compartilhado); 70/70 em 720x1280 e 1080x2400 (`reports/p19_*`); gate `tools/check_all.sh` com `GATE: OK` (550 testes); revisor `APROVADO` na 2ª volta

## P18 — Desafio do Dia (offline) (2026-12-05)
- Uma fase por dia, igual para todos, gerada a partir da seed da data: `data/daily/2027.json` (90 dias a partir de 2027-01-01); especificação em `docs/DESAFIO.md`
- Gerador `tools/generate_daily.gd` (`bash tools/godot.sh daily 2027-01-01 90`, conferência com `daily --check`): mão de 3 entre os 12 guardiões, 1 a 3 soluções em Poder 1, dificuldade por dia da semana, nenhum mapa+mão repetido em 30 dias; determinístico (mesmo sha256 em duas rodadas)
- `scripts/daily/calendar.gd` e `scripts/daily/daily.gd`: level_for, make_result, share_text, streak, record_attempt (10 moedas por estrela, uma vez por data)
- Perfil v2 com seção `[desafio]` (daily, streak, best_streak, daily_last); migração v1 → v2 silenciosa; MUDANÇA DE REGRA registrada em `docs/DECISOES.md`; `Rules.solutions(level, power, limit)` com limite opcional
- Interface: botão "Desafio do Dia" (vale uma tentativa), "Copiar resultado", painel "já jogado hoje"; fonte da barra do topo de 22 para 19
- Testes: `tests/test_desafio.gd` (28 testes, incluindo determinismo do gerador); `tools/check_all.sh` ganha passo "desafio"; `tools/playtest.gd` ganha `daily <data>`
- Gate `tools/check_all.sh` com `GATE: OK` (536 testes); validate TODAS OK; DESAFIO 90 dias TODOS OK; playtest all 89/89; revisor `APROVADO` (3 achados corrigidos depois)

## P17 — Poder por guardião e progressão (sem loja) (2026-12-05)
- `docs/PROGRESSAO.md` novo: curva Nv1–30 (Poder 1 em 1–9, 2 em 10–19, 3 em 20–30), custo 25×n, recompensa só pelo que é novo (10 moedas por estrela nova, 1 fragmento por estrela nova por tipo usado, 5 moedas por gold acima do recorde), desbloqueio por capítulo e por 10 fragmentos; guardião bloqueado entra emprestado em Poder 1; botão Evolução (desligado por padrão); modo Teste (Nv fixo, só consulta na tela Guardiões)
- RULES v1.10: `meta.recommended_power` redefinido (menor Poder com vitória) e `boost_power` (definição antiga, só informa); §10.6 jogador sem gastar, que hoje é redundante com 10.1/10.2 e passa a valer quando uma fase puder exigir Poder > 1
- Código: `scripts/progress/economy.gd` (Economy, puro), `scripts/progress/profile.gd` (Profile, `user://perfil.cfg` v1, migração do `progresso.cfg` v0, backup), `scripts/guardians_screen.gd` (tela Guardiões), `scripts/main.gd` (modos, recompensas, evolução); `tools/validate_levels.gd` imprime "Jogador sem gastar" e "Poder que facilita"; meta regravado (`boost_power`) nas 89 fases
- `tools/playtest.gd`: `all` = 89 fases no modo Progressão com perfil isolado; `tools/check_all.sh` filtro mostra PODER/SEM 3
- Testes: `tests/test_economia.gd`, `tests/test_perfil.gd`, `tests/test_perfil_backup.gd`; total de 503 testes verdes
- Gate `tools/check_all.sh` com `GATE: OK`; playtest all 89/89; revisor `APROVADO` (9 pontos não bloqueantes corrigidos depois)
- Pendente de confirmação pelo Marco: a decisão sobre `recommended_power` (torna a 10.6 redundante hoje)

## P16 — 20 fases do Capítulo 3 (O Interior) (2026-12-05)
- 20 fases em `data/levels/cap3_interior/` (c3-01 a c3-20), com plano e tabela em `docs/capitulos/cap3.md`; os 12 guardiões aparecem, Influencer em 6 fases, 10 fases noturnas
- Requisitos: queimou decisivo em 5 fases, escudo em 6 e Mãe-de-Ouro finalizando em 6; curva do par de 1,6 a 3,4 por bloco; prova final c3-20 "Prova do Interior"
- Capítulo jogável como `cap3_interior` em `LevelLoader.GAME_CHAPTERS` ("O Interior"); `tests/test_capitulos.gd` passa de 50 para 70 fases
- Gerador: chaves `period`, `plan` (posicionamento fixo) e checagem `gold_finish`; rio não escreve em casas do `plan`; `plan` com tipos diferentes da `hand` é recusado
- `tools/check_all.sh` não corta mais a saída do validate/margem (o `head -60` escondia fases após a 60ª)
- Gate `tools/check_all.sh` com `GATE: OK` (422 testes); `validate` com todas as 89 fases OK; playtest cap3 20/20 com ★★★; revisor `APROVADO`

## P15 — Mãe-de-Ouro (2026-12-05)
- Mãe-de-Ouro habilitada (terrestre, não direcional, ordem 11): área Chebyshev ≤ 2 sem bloqueio, em ordem de leitura; acerta só invasor terrestre vivo com vida atual ≤ P (escudo não entra na condição) e leva `P`
- Evento `gold` na derrota dela, depois de `defeat`/`shield_lost`; letra MO, cor dourada, "Brilha!" e "+ouro" na interface
- Solucionador com contratos opcionais `max_target_hp_<id>` e `targets_only_<id>`; poda por vida (`_floor_after`); otimizações 11 (nó sem saída) e 12 (folhas não perguntadas do último guardião); cache `_map_slot` (Cobra + área da Mãe)
- Desempenho: bench `p15_b` Nv2 caiu de 12,5 s para 4,98 s; `p15_d` de 5,4 s para 2,3 s; gerador ≤ 1,3 s
- Testes: `tests/test_mae_de_ouro.gd` (27) e 6 novos em `tests/test_solver.gd` (equivalência com a Mãe, `max_target_hp`, `targets_only` e 3 testes que pegam mutações das otimizações); total de 422 testes verdes
- Fases sandbox `mae_de_ouro_1` (Garimpo de resto) e `mae_de_ouro_2` (Live cancelada); 69 fases validadas
- Gate `tools/check_all.sh` com `GATE: OK`; revisor reprovou a 1ª volta (testes não pegavam mutações, meta desatualizado) e aprovou na 2ª

## P14 — Mula sem Cabeça (fogo) + Influencer (escudo) (2026-12-05)
- Mula sem Cabeça habilitada (terrestre, direcional, ordem 1): investe em linha, dá golpe `P` de perto a longe em todo invasor terrestre (drone não) e deixa fogo em Mata e Trilha da linha (evento `fire_trail`); quem entra no fogo leva Queimou 1
- Solucionador com `reach_mula` (linha do latido) e `max_dmg_mula` = P; sem `idle_mula`
- Influencer (escudo): regras de escudo detalhadas em `docs/RULES.md` 5.2, com os escudos somindo quando o Influencer é derrotado; código já existia, agora coberto por testes
- Interface: fogo pintado nas casas, "Fogo!" e "Queimou! -1", pré-visualização da linha da Mula com chama, e mensagem "Toque nela" para guardião feminino
- Testes novos: `tests/test_mula.gd` (31) e `tests/test_influencer.gd`, mais a comparação rápido×direto com Mula em `tests/test_solver.gd`; total de 389 testes
- Fases sandbox `mula_1` (Rastro quente), `mula_2` (Selfie na brasa) e `influencer_1` (Desliga a live); 67 fases validadas; ferramentas mostram a seta de todo guardião direcional
- Gate `tools/check_all.sh` com `GATE: OK`; revisor `APROVADO`

## P13 — Dia e noite + Lobisomem (2026-12-03)
- Período do dia por fase (campo `period` opcional; ausente = "dia"; aceita só "dia" ou "noite"), com faixa "☀ Dia" / "☾ Noite" na interface e terreno mais escuro à noite; regra em `docs/RULES.md` v1.7 e decisão em `docs/DECISOES.md`
- Lobisomem (terrestre, não direcional, ordem 10) acerta as 8 casas vizinhas em ordem de leitura: dano `P` de dia e `3×P` à noite; não acerta drone nem guardião e só fica em Mata
- Solucionador com `reach_lobisomem` e `max_dmg_lobisomem` = 3P; bench `--p13` com pior caso de mão de 4 em 2,0 s
- Testes novos em `tests/test_lobisomem.gd` (20), +3 em `tests/test_loader.gd` e contratos do Lobisomem de dia e de noite em `tests/test_solver.gd`
- Fases sandbox `lobisomem_1` (dia) e `lobisomem_2` (noite)
- Gate `tools/check_all.sh` com `GATE: OK` (350 testes, 0 falhas); `validate` com todas as fases OK; playtest all 22/22 e as duas sandbox vencem; revisor `APROVADO`

## P12b — Capítulos 1 e 2 jogáveis no jogo (2026-12-03)
- O jogo normal carrega 50 fases: protótipo (cap0, fases 1–10), A Mata (cap1, fases 11–30) e O Rio (cap2, fases 31–50), pela lista única `LevelLoader.GAME_CHAPTERS` e `LevelLoader.load_game()`
- Progresso salvo continua valendo (cap0 nos índices 0–9)
- Título em duas linhas ("O Rio · Fase 20" / nome da fase); vitória por capítulo ("O rio está a salvo!"); "Fim dos capítulos disponíveis. Obrigado por testar!" só na última fase
- `tools/playtest.gd` não duplica fases: acrescenta só o sandbox e calcula as faixas cap0/cap1/cap2 pela lista; novo teste `tests/test_capitulos.gd`
- Gate `tools/check_all.sh` com `GATE: OK` (330 testes); playtest cap0 10/10, cap1 20/20, cap2 20/20 e all 22/22; revisor `APROVADO`

## P12 — 20 fases do Capítulo 2 (O Rio) (2026-12-03)
- 20 fases do Rio em `data/levels/cap2_rio/c2-01..c2-20.json`, com o plano e a tabela final em `docs/capitulos/cap2.md`; ideias adiadas em `docs/IDEIAS.md`
- Requisitos do capítulo: rio sujo decisivo em 7 fases, drone em 5 e puxão da Cobra Grande em 6; rio de 3 a 8 casas; par de 1 a 2 nas fases 1 a 5 e de 3 a 4 nas fases 15 a 20
- Gerador `tools/generate_levels.gd` com specs do cap2, exigências novas (`pull_hit`, `charm_hit`, `push_drown`, `dirty_hit`, `src_<guardião>`, `dirt_decides` via gêmeo de rio limpo), chaves `water`, `water_blobs` e `enemies_on_river`, e modo `--audit`
- Playtest com alvo `cap2`: 20/20 vitórias
- Gate `tools/check_all.sh` com `GATE: OK` (322 testes, 0 falhas; todas as fases [OK] no validate); auditoria das 20 fases com 0 falhas; revisor `APROVADO`

## P11 — Cobra Grande (2026-11-27)
- Cobra Grande (aquática, não direcional, ordem 3) detalhada na RULES 4.9: puxa para o rio da sua região os invasores terrestres da margem que têm casa livre nele e depois aperta com `P` todo invasor terrestre da região, com eventos `pull` ("Puxou!"), `act` e `hit`
- Pré-visualização de alcance distingue rio (aperto) e margem (puxão)
- Solucionador muito mais rápido com contratos `touch_cobra`, `max_dmg_<id>`, `act_class_<id>` e memória de geometria por casa (`docs/DECISOES.md`, P11): pior caso de mão de 4 em rio grande de 272,7 s para 2,7 s, com resultados idênticos
- Fases sandbox `cobra_1` e `cobra_2`; novo `tests/test_cobra.gd` (25 testes)
- Suíte com 322 testes e 42 fases; gate `tools/check_all.sh` com `GATE: OK`; `playtest` das 2 fases da Cobra com vitória; revisor `APROVADO` na 1ª revisão

## P10 — Boto + Caçador de Drone (voo) (2026-11-27)
- Boto (terrestre, não direcional, ordem 4) detalhado na RULES 4.7: encanta o invasor terrestre mais próximo até distância Manhattan 3 e, no golpe, fere os vizinhos ortogonais; o encanto dura só a ação, com eventos `charm` e textos "Encantado!" e "Ninguém perto!"
- Caçador de Drone (voa, vida 1) detalhado na RULES 5.3: só Saci e Batatão o acertam, nunca se move nem entra no rio, e bloqueia a casa; o latido do Caramelo não fere nem empurra drone
- Solucionador com contratos novos (`phase0_enemy`, `touch_<id>`, `never_clears_<id>`), registrados em `docs/DECISOES.md`
- Fases sandbox `boto_1` e `drone_1`; novos `tests/test_boto.gd` (11 testes) e `tests/test_drone.gd` (15 testes)
- Suíte com 294 testes e 40 fases; gate `tools/check_all.sh` com `GATE: OK`; `playtest all` com 20/20 (inclui o sandbox); revisor `APROVADO` na 1ª revisão

## P09 — Galafuz + Garimpeiro de Draga (rio sujo) (2026-10-23)
- Galafuz (aquático, não direcional, ordem 8) detalhado na RULES 4.8: acerta todo invasor terrestre em qualquer casa de rio, suja ou não, com evento `galafuz`
- Garimpeiro de Draga e rio sujo (RULES 5.1, evento `dirty`): suja os rios colados ao Garimpeiro na fase 0; a Iara não afoga em rio sujo, que conta como terra para ela
- Influencer do Mato implementado de forma mínima antecipadamente (RULES 5.2, escudos na fase 0); o restante (Mula e demais casos) segue no P14
- Fases sandbox `galafuz_1` e `garimpeiro_1`; novos `tests/test_galafuz.gd`, `tests/test_garimpeiro.gd` e `tests/test_influencer.gd`
- Suíte com 263 testes; gate `tools/check_all.sh` com `GATE: OK`

## P08 — 20 fases do Capítulo 1 (2026-10-22)
- 20 fases da Mata em `data/levels/cap1_mata/c1-01..20.json`, com as specs em `docs/capitulos/cap1.md`; todas passam no solucionador
- Gerador `tools/generate_levels.gd` ampliado: specs do cap1.md, modo construtivo, gravação incremental e opções `--tries`, `--seconds`, `--only`, `--keep` e `--seed`
- Solucionador muito mais rápido com equivalência provada: Curupira na busca incremental e otimizações f/g/h/i em `scripts/rules.gd`; contratos em `scripts/rules/actions.gd`
- Playtest do cap1 com 20/20 fases vencidas (~87 s); `playtest all` continua sem o cap1
- Interface com layout 2×2 para a mão de 4 guardiões em `main.gd`
- Suíte com 213 testes; gate `tools/check_all.sh` com `GATE: OK`; revisor `APROVADO` após 2 voltas de correção de textos

## P07 — Batatão (bola de fogo com ricochete) (2026-10-22)
- Batatão (guardião terrestre, não direcional) detalhado na RULES 4.4 (v1.3), com `_batatao_walk`, `reach_batatao`, `act_batatao`, `idle_batatao` e evento `ricochet` no solucionador
- Regra: a bola gira 90° no sentido horário só na 1ª pedra e para na 2ª; guardião e borda encerram o caminho; dano `P` em cada casa de passagem, em ordem
- Interface com caminho tracejado laranja, bola que percorre o caminho, rótulos "Bum!" e "Ricochete!"
- Casos 7 ('mesma casa duas vezes') e 8 ('limite de 12') do prompt eram impossíveis com 1 giro (caminho reto ou em L, no máximo 9 casas); viraram testes de propriedade (sem repetição; tamanho ≤ 9), registrado em `docs/DECISOES.md`
- Novo `tests/test_batatao.gd` (30 testes); `test_solver` com `with_batatao`; fases sandbox `batatao_1` e `batatao_2`
- Suíte com 210 testes; gate `tools/check_all.sh` com `GATE: OK`; revisor `APROVADO` na 1ª revisão

## P06 — Curupira (pegadas) (2026-10-22)
- Curupira (guardião terrestre e direcional, passivo) detalhado na RULES 4.3 (v1.2), com evento `pegadas` e `reach_curupira` no solucionador
- Pegadas são muro invisível só para invasores: quem tenta entrar leva 1 de dano (Tonto), ou Bateu se houver invasor vivo na casa
- Interface com botão "P", setas ↶ para a direção, rótulos "Pegadas!" e "Tonto! -1"; `HAND_TYPES` do solucionador inclui o Curupira
- Novo `tests/test_curupira.gd`; fases sandbox `curupira_1` e `curupira_2`
- Suíte com 180 testes; gate `tools/check_all.sh` com `GATE: OK`; revisor `APROVADO` na 1ª revisão

## P05 — Terreno Trilha + Boitatá (2026-10-22)
- Terreno Trilha (`=`) e guardião Boitatá, detalhados na RULES 4.5 (v1.1), com evento `blaze` e `reach_boitata`/`act_boitata` no solucionador
- Interface com trilha marrom, rótulo "Fogo!" nas casas incendiadas e "Sem trilha!" quando o Boitatá não tem brasa
- Novo `tests/test_boitata.gd`; fases sandbox `boitata_1` e `boitata_2`; `playtest all` agora cobre o sandbox (12 fases)
- Suíte com 153 testes; gate `tools/check_all.sh` com `GATE: OK`; revisor `APROVADO` na 3ª revisão

## P04 — Solucionador rápido e determinístico (2026-10-22)
- `Rules.solve` otimizado: casas válidas pré-calculadas, estado reaproveitado, busca incremental, poda de direções do Caramelo e dedupe de subconjuntos
- Nova assinatura `solve(level, power, max_size, limit)` e nova função `Rules.solutions`
- Nova ferramenta `tools/bench_solver.gd` e subcomando `bench` em `tools/godot.sh`; relatórios em `reports/bench_antes.md` e `reports/bench_depois.md`
- Fase de 3 guardiões: 60–130 ms (antes ~1 s); pior caso sintético: 311 ms
- Golden idêntico; suíte com 129 testes; gate `tools/check_all.sh` com `GATE: OK`; revisor `APROVADO`

## P03 — Fases em JSON, carregador e validador de qualidade (2026-10-22)
- As 10 fases saíram de `scripts/levels.gd` e viraram arquivos em `data/levels/cap0_prototipo/p01..p10`, lidos por `scripts/level_loader.gd` (`scripts/levels.gd` removido)
- `tools/validate_levels.gd` aplica as regras 1–4 da seção 10 de `docs/RULES.md` e aceita `--write-meta` para gravar os metadados; `tools/` aceita id da fase ou caminho do arquivo
- Fase 9 redesenhada: o turista fica sempre afogado ou em splash; golden regenerado só para proto-09, registrado em `docs/DECISOES.md`
- Novo `tests/test_loader.gd`; suíte com 117 testes
- Gate `tools/check_all.sh` com `GATE: OK`; revisor `APROVADO` na 2ª volta

## P02 — Motor de regras orientado a dados (2026-10-21)
- Tabelas de dados em `scripts/data/` (`guardians.gd`, `enemies.gd`, `terrain.gd`) e regras separadas em `scripts/rules/` (`grid.gd`, `state.gd`, `actions.gd`)
- `scripts/rules.gd` virou fachada sobre os módulos novos; `Poder` aceita `int` ou `Dictionary`
- Interface (`main.gd`, `board.gd`) passou a ler guardiões, invasores e terrenos das tabelas
- Documentação da arquitetura em `docs/ARQUITETURA.md`
- Gate `tools/check_all.sh` com `GATE: OK`, 100 testes, goldens idênticos; revisor `APROVADO` na 2ª volta

## P01 — Suíte de testes completa do protótipo + goldens (2026-10-21)
- 83 testes no total (65 novos) distribuídos em 7 arquivos de teste, cobrindo as regras do protótipo
- Teste `test_golden` compara os resultados das 10 fases com `tests/golden/prototipo.json`
- Nova ferramenta `tools/make_golden.gd` e subcomando `golden` em `tools/godot.sh` para regenerar o golden
- Gate `tools/check_all.sh` com `GATE: OK`; revisor `APROVADO`

## P00 — Preparação do ambiente e linha de base (2026-10-21)
- Import do projeto sem erros no Godot 4.7.2 console, configurado em `.claude/settings.local.json`
- Repositório git criado com commit inicial `fedeb08`
- Gate `tools/check_all.sh` com `GATE: OK` e 16 testes passando
- Playtest das 10 fases pela interface: 0 falhas; derrota da fase 4 verificada
- Linha de base registrada em `reports/linha_de_base.md`

## Infraestrutura de agentes (2026-10-21)
- Time de 8 agentes em `.claude/agents/` (Haiku, Sonnet e Opus; Fable bloqueado)
- 7 skills do projeto em `.claude/skills/`
- Especificação de regras v1 em `docs/RULES.md` (12 guardiões, 7 invasores)
- Runner de testes (`tools/run_tests.gd`) com 16 testes do protótipo
- Gate `tools/check_all.sh`, wrapper `tools/godot.sh`, fila autônoma `tools/run_queue.*`
- Gate: OK

## Protótipo v0.1 (2026-10-16)
- Grid 6×6, Caramelo, Saci e Iara, 4 invasores, 10 fases validadas por solucionador
