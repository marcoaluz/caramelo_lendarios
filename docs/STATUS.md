# Status da fila de prompts

Legenda: `[ ]` pendente · `[x]` concluído · `[!]` bloqueado (ver docs/BLOQUEIOS.md) · `[-]` substituído (não executar).
O orquestrador (`/executar-fila`) pega o primeiro `[ ]` cujas dependências estão `[x]`.
Para pausar a fila automática, crie um arquivo `STOP` na raiz do projeto.

## Fase A — Fundação
- [x] P00 — Preparação do ambiente e linha de base · depende: — — concluído 2026-10-21
- [x] P01 — Suíte de testes completa do protótipo + goldens · depende: P00 — concluído 2026-10-21
- [x] P02 — Motor de regras orientado a dados · depende: P01 — concluído 2026-10-21
- [x] P03 — Fases em JSON + carregador + validador de qualidade · depende: P02 — concluído 2026-10-22
- [x] P04 — Solucionador rápido e determinístico · depende: P03 — concluído 2026-10-22

## Fase B — Capítulo 1 (A Mata)
- [x] P05 — Terreno Trilha + Boitatá · depende: P04 — concluído 2026-10-22
- [x] P06 — Curupira (pegadas) · depende: P04 — concluído 2026-10-22
- [x] P07 — Batatão (bola de fogo com ricochete) · depende: P04 — concluído 2026-10-22
- [x] P08 — 20 fases do Capítulo 1 · depende: P05, P06, P07 — concluído 2026-10-22

## Fase C — Capítulo 2 (O Rio)
- [x] P09 — Galafuz + Garimpeiro de Draga (rio sujo) · depende: P04 — concluído 2026-10-23
- [x] P10 — Boto + Caçador de Drone (voo) · depende: P07, P09 — concluído 2026-11-27
- [x] P11 — Cobra Grande · depende: P09 — concluído 2026-11-27
- [x] P12 — 20 fases do Capítulo 2 · depende: P08, P10, P11 — concluído 2026-12-03
- [x] P12b — Capítulos 1 e 2 jogáveis no jogo · depende: P12 — concluído 2026-12-03

## Fase D — Capítulo 3 (O Interior)
- [x] P13 — Dia e noite + Lobisomem · depende: P04 — concluído 2026-12-03
- [x] P14 — Mula sem Cabeça (fogo) + Influencer (escudo) · depende: P06, P11 — concluído 2026-12-05
- [x] P15 — Mãe-de-Ouro · depende: P14 — concluído 2026-12-05
- [x] P16 — 20 fases do Capítulo 3 · depende: P12, P13, P15 — concluído 2026-12-05

## Fase E — Sistemas
- [x] P17 — Poder por guardião e progressão (sem loja) · depende: P16 — concluído 2026-12-05
- [x] P18 — Desafio do Dia (offline) · depende: P17 — concluído 2026-12-05
  - **P18 — observações para o P19:**
    - (a) Emojis dependem da fonte de fallback de cada plataforma (no Windows aparecem coloridos); conferir no celular.
    - (b) Gerar mais dias antes de 2027-04-01 (`bash tools/godot.sh daily <data> <n>`).
- [x] P19 — Interface funcional completa (sem arte) · depende: P18 — concluído 2026-12-05
  - **P19 — observações para o P20:**
    - (a) ★ ☆ ✓ ↶ dependem da fonte de fallback de cada plataforma; conferir no celular.
    - (b) Pré-visualização de alcance está fraca (tinta 22%); pode reforçar.
    - (c) Caches estáticos em `scripts/rules/actions.gd` não são thread-safe; avisar o solver-engineer.
    - (d) `tests/test_dicas.gd` roda o solucionador nas 70 fases a cada gate; olhar se o gate ficar lento.
    - (e) Comentário em `tests/test_navegacao.gd:378` promete checagem de pegadas que o teste não faz.

## Fase F — Validação
- [x] P20 — Validação final e roteiro de teste humano · depende: P19 — concluído 2026-12-06
  - **P20 — estado:** concluído; playtest 1080x2400 com 89/89 (rc=0). Detalhes em `docs/VALIDACAO.md`; Android e FPS de celular são não bloqueantes (`docs/BLOQUEIOS.md`).
  - **P20 — observações para o P21:**
    - (a) Nas 70 fases da campanha a mão tem exatamente `par` guardiões: só há 3★ em Poder 1; 2★ nunca aparece pela interface (inalterado).
    - (b) Pior solve Nv1: c1-19 com 439 ms (4 guardiões; meta <5 s). Pior de 3 guardiões: c3-08 com 94,9 ms (meta <1 s).
    - (c) FPS no PC (cap1, 720x1280, RX 580, gl_compatibility): 75,0 com V-Sync (teto do monitor de 75 Hz), 860,6 sem V-Sync; pior quadro 28,5 ms. FPS em celular não medido.
    - (d) Teste humano (5 pessoas) ainda não feito: roteiro em `docs/TESTE_HUMANO.md`.
- [x] P21 — Proposta de chefes (só design, sem código) · depende: P20 — concluído 2026-12-06
  - **P21 — estado:** `docs/CHEFES.md` com 3 chefes (Tratorzão, Draga Monstra, Coronel Bigodão); casos ASCII e fase de exemplo conferidos só de cabeça (sem validador). Não aprovado ainda; passar para `docs/RULES.md` só após aprovação do Marco.
  - **P21 — riscos e pendências para a implementação:**
    - (a) Couraça do Tratorzão antes do escudo; Mãe-de-Ouro em Poder ≥2 abre exceção à RULES 4.11.4.
    - (b) Limite de dano único por tipo no solucionador.
    - (c) `_dirt_decides` do gerador não tem tipo equivalente para a Draga.
    - (d) Função única `fence_cells` para a Cerca do Coronel.
    - (e) `margin_cap` próprio para Draga e Coronel.
    - (f) Pendência: contagem de soluções das fases de exemplo ainda não medida.
- [x] P22 — ET de Varginha (mecânica de temporada) · depende: P20 — concluído 2026-12-06
  - **P22 — estado:** concluído; GATE: OK (593 testes, 33 arquivos); revisor APROVADO na 2ª volta; playtest et_1..3 ★★★.
  - **P22 — entregue:**
    - Guardião de temporada `et_varginha` (Mítico, ordem 4), com alvo obrigatório (`target`, RULES 4.13); campo `target` no posicionamento (`"tx"`/`"ty"` nos arquivos).
    - Eventos `abduct` e `drop`; ordem global renumerada: Boto 5 … Mãe-de-Ouro 12.
    - Solucionador com até 24 alvos por casa; interface do alvo (RESOLVER só libera com alvo válido de todo ET).
    - Fases sandbox `et_1`, `et_2`, `et_3` (`data/levels/sandbox/`); RULES v1.11.
    - Testes: 33 novos em `tests/test_et_varginha.gd` e 8 em `tests/test_et_interface.gd`; goldens intocados; hash das 89 fases antigas inalterado (7b8290d2…).
  - **P22 — pendências não bloqueantes do revisor** (detalhes em `docs/BLOQUEIOS.md`):
    - (1) Desempenho: mãos de 4 guardiões com ET passam de 5 s no `bench --p22` (dois ETs sem solução, 48–60 s; ET+Curupira+Cobra+Iara com 6 invasores, 26–39 s). Chamar o solver-engineer antes de qualquer fase de campanha ou Desafio do Dia com ET + 3 guardiões. Ideias: `idle_et_varginha` opcional e poda de classes com o ET fora da 1ª posição.
    - (2) `tools/generate_levels.gd` (linhas ~839 e ~1050) não sorteia nem imprime `target`: ajustar antes de gerar fases com ET.
    - (3) `tests/test_et_interface.gd` ~148–160: o comentário de `test_et_longe_com_outro_guardiao_ainda_pede_alvo` promete um cenário (invasor empurrado para dentro da zona) que o teste não monta. Corrigir o comentário ou montar o cenário.
    - (4) Escolher outro guardião na mão cancela a escolha do alvo (`game_screen.gd` ~492); RULES 4.13.12 não diz. O designer deve registrar uma linha.
    - (5) ET não tem emoji no Desafio do Dia e fica fora de desbloqueios/Progressão (só sandbox).

## Fase G — Plano de melhorias (depende de P22)

Origem: `docs/Caramelo e os Lendários — Plano de Melhorias e Estratégia.md`. Detalhes e convenções da fase em `docs/PROMPTS.md` (Fase G).
**Pré-condição de escopo:** P24, P25 e P29 só rodam depois que o Marco liberar som, monetização sem rede e arte na interface (linha em `docs/DECISOES.md` + escopo do `CLAUDE.md`). Sem isso, marcar `[!]` e seguir.
Dependências "fora da fila" (teste com pessoas, kit de interface do `/gerar-arte`) só contam como cumpridas quando o Marco anotar aqui.
- Kit de interface (ui_*, icone_*, logo_titulo_v3, fundo_menu) aprovado pelo Marco em 2026-12-07 via /gerar-arte aprovar

- [x] P23 — Ritmo casual (arrastar para posicionar, prévia do primeiro golpe, tremor em outros acertos) · depende: P22 — concluído 2026-12-06
- [x] P24 — Espetáculo e som (invasor voa para fora, gerenciador de áudio, volume e mudo) · depende: P23 · pré-condição: escopo de som — concluído 2026-12-06 · pendências: Marco ainda não ouviu uma cadeia nem aprovou os 12 sons (manifesto: gerado); rotação do voo sem teste nem captura
- [x] P25 — Dicas no perfil v3 + AdProvider falso, sem rede ("pular fase" só desenhado) · depende: P22 · pré-condição: escopo de monetização sem rede — concluído 2026-12-07 · pendências: (1) o Voltar do painel "Sem dicas" não tem teste; (2) sem teste da linha "+1 dica" na tela de resultado; (3) a varredura sem rede do teste não olha tools/ nem addons/; (4) painel sem conferência visual (playtest com capturas não rodado); (5) o anúncio falso exige settings.debug e OS.is_debug_build(), então não aparece em APK release
- [x] P-ARTE — Integração da arte no tabuleiro do Capítulo 0 (personagens parados, pisos Mata/Rio/Pedra, fundo, moldura, sombra, efeitos parados, tweens de golpe/derrota/vitória; `data/arte.json` + `art_catalog.gd` + `board_art.gd`; fallback por fase; ajuste `Arte: ligada/desligada`) — concluído 2026-12-07 · pendências: (1) animações de ação e comemoração e efeitos animados (15 itens, 135 créditos) — as 12 animações de ação e reação já estão ligadas no jogo (commit 7d793e1, 2026-12-10); faltam os efeitos animados; (2) memória das texturas (~100 MB: usar VRAM comprimida ou reduzir folhas antes de publicar); (3) uma só variação por piso; (4) estilo de Lenhador/Grileiro/Trator mais liso que o de Caramelo/Iara; (5) Iara com pouco contraste; (6) não conferidos: efeitos afogar e tonto, pulo de vitória, noite, FPS e aparelho real; (7) possível vazamento entre quadros nos mipmaps · botões e painéis ficam para o P29
  - **Arte do elenco no jogo (2026-12-09):** 12 personagens e pisos de trilha, rio sujo, pegada e fogo entram como imagem parada (aprovados pelo Marco); 9 retratos novos; só o ET segue como ficha. Base de ET (v2), Cuca, Caipora, Boi-bumbá e Negrinho do Pastoreio gerada, sem aprovação nem integração. Pendências do revisor: `floor_path` do rio sujo sem arquivo e `has_art` aceitando quadro de altura 0.
- [x] Curupira pago (compra falsa) · depende: P25 · pré-condição: escopo de monetização sem rede — concluído 2026-12-07 · pendências: (1) tela Guardiões sem conferência visual; (2) caso do build de lançamento sem teste automático; (3) no jogo publicado ninguém compra o Curupira até existir loja real; (4) Cuca precisa de regra, fases e arte original (hoje só registrada como paga)
- [x] P26 — Modo Infinito (300 fases por semente, perfil v4) · depende: P25 — concluído 2026-12-07
  - **P26 — gerador (solver-engineer, 2026-12-07):** `tools/generate_infinite.gd` (`bash tools/godot.sh infinite 1`) gravou `data/infinite/bloco_1.json` (300 fases). **Geração: 1018 s (~17 min)** no PC de desenvolvimento; fase mais demorada inf-0240 (44 s, 12 tentativas). **Pior solve completo: inf-0241, Poder 1 ≈ 2,0 s, Poder 2 ≈ 2,0 s** (mão mula/caramelo/saci/lobisomem). Teto de trabalho `WORK_CAP = 25000` (DECISOES): 1 candidata descartada (faixa 12). **Âncora (INFINITO §3 regra 4) corrigida:** o gerador e o `--check` agora exigem que nenhuma solução de tamanho `par` em Poder 1 deixe o `g1` de fora (antes só conferiam se ele estava na mão); 16 fases violavam e foram regeneradas (inf-0067, 0132, 0133, 0135, 0147, 0148, 0154, 0157, 0251, 0253, 0268, 0270, 0275, 0276, 0291, 0300), as outras 284 ficaram idênticas; `--check` completo: 300 TODAS OK; n = 10 dá as 10 primeiras de n = 300. `bash tools/godot.sh validate` roda `infinite --check` completo (~50–60 s). Pendências: (1) constantes do §1 continuam espelhadas no gerador (podem passar a vir de `scripts/infinite/infinite.gd`); (2) o aperto pode trocar casa de rio/trilha por pedra (11 fases com menos de 3 casas de rio, o sorteio pede 3–6), como no Desafio
  - **P26 — fechamento (2026-12-07):** 300 fases por semente em `data/infinite/bloco_1.json`; perfil v4; botão "Modo Infinito", que abre ao vencer o Capítulo 1 (101+ pede o 2, 201+ pede o 3); 5 moedas por fase nova; alvo de playtest `infinito` (10 fases, 0 falhas). Gate: 754 testes, `GATE: OK` (~5 min; conferência do Infinito ~52 s, teto de 60 s). Revisor `APROVADO`. Comando novo: `bash tools/godot.sh infinite`.
    - Pendências (observações do revisor, não bloqueiam): (1) o teste da âncora confere só a leitura fraca (o `--check` cobre a estrita); (2) `validate` com filtro também roda o `--check` do Infinito; (3) custo do contador `_tick` no solve não medido (falta bench).
    - Uso de modelos: designer-regras Opus; solver-engineer Opus (geração) e Sonnet (correção da âncora, desceu); test-writer Sonnet; dev-gdscript Sonnet; revisor Opus; doc-keeper Haiku.
- [x] P27 — Telemetria local (exportar em texto, sem rede e sem dado pessoal; + 2 campos do acréscimo de 2026-12-09: invasores que sobraram em cada derrota e uso de "Pular animação") · depende: P25 — concluído 2026-12-09
- [x] P28 — Clareza (cartão de uma frase, estrelas como chave com padrão 0, opção `launch_chapters`) · depende: P23, P26 — concluído 2026-12-07 · pendências: (1) `tools/make_hints.gd` não força `launch_override = 0`; (2) caminhos de erro de `data/capitulos.json` no `validate` sem teste; (3) sem teste de perfil com `inf_best > 200` no lançamento; (4) `tests/test_infinito.gd` ainda inclui `*_lancamento.json` no sem-repetição
  - **P28 — fechamento (2026-12-07):** cartão de uma frase para os 13 guardiões; chave de estrelas por capítulo em `data/capitulos.json` (padrão 0 = como antes); opção de lançamento `caramelo/launch_chapters` (sem capítulo 3, 9 guardiões, Desafio próprio em `data/daily/2027_lancamento.json`, Infinito com 200 fases); comando `daily --check --lancamento`. Gate: 772 testes, `GATE: OK`. Playtest `all` com a opção desligada: 92 fases, 0 falhas; ligada: 50 fases, 0 falhas. Revisor `APROVADO`.
    - Uso de modelos: designer-regras Opus; solver-engineer Sonnet (desceu); test-writer Sonnet; dev-gdscript Sonnet; revisor Opus; doc-keeper Haiku.
- [x] P29 — Integração da arte e do som na interface (tela inicial v3, kit `ui_*`/`icone_*`, fallback) · depende: P24, P28, kit de interface aprovado (fora da fila) · pré-condição: escopo de arte — concluído 2026-12-09 · pendências: (1) contraste ≥ 4,5:1 não conferido pelo diretor-arte (só estimado); (2) alocação de StyleBoxFlat por quadro em board.gd e token.gd; (3) falta teste do redemoinho nas casas do evento; (4) art_catalog e board_art assumem AtlasTexture; (5) `_draw_sprite` sem guarda de textura nula
- [-] P30 — Conta de verdade (só design, sem código) · substituído em 2026-12-10 pela Fase M (PLANO_PRODUTO §5) · depende: P25, P27 — concluído 2026-12-09 · observações do revisor para o P30b: (1) ordem das versões do perfil com a Coleção (v5) ambígua e `nivel+`; (2) exceção do nível 30 na frase 'todos os erros a favor do jogador'; (3) dizer se perfil.cfg mantém moedas/dicas/fragmentos/nivel ao lado do livro e quem vale na carga; (4) listar por extenso as chaves do settle (moedas±, dicas±, frag±, nivel+)
- [-] P31 — Rebalancear o Capítulo 1 (c1-01 a c1-15 com mão de 1 ou 2) · substituído em 2026-12-09: absorvido pelo P35 (PLANO_EVOLUCAO D5); texto original guardado em `docs/PROMPTS.md`
- **Fora da fila (sem agente):** anúncios reais, compras, passe de temporada, loja, consulta a advogado, teste com pessoas, vídeos curtos, APK e Google Play.

## Fase H — Evolução do gameplay (PLANO_EVOLUCAO aprovado em 2026-12-09)

Origem: `docs/PLANO_EVOLUCAO.md` (D1–D11 em `docs/DECISOES.md`). Detalhes e convenções em `docs/PROMPTS.md` (Fase H).
**Ordem recomendada (D3):** P27 → P32 → P32b → { R1 ∥ P34 ∥ P33 } → OK-P33 → { P33b ∥ P35 } → P36 → P37 → A1 → P38 → R2 → P39 → OK-P39 → P39b. Etapa 1 em paralelo com o lote A do Cap. 2.
**Paradas do Marco** (R1, OK-P33, A1, R2, OK-P39, OK-E6, OK-E7): fora da fila; o orquestrador nunca as executa nem marca; só o Marco troca `[ ]` por `[x]`. Prompt que depende delas fica parado.
- [x] P32 — Etapa 1: comando `audit` (fora do gate), roteiro do teste com 8 pessoas, fechamento da Etapa 0 · depende: P27 — concluído 2026-12-10
  - Etapa 0 fechada: `GATE: OK` no main com 886 testes antes do P32; efeitos de arte ligados (`art_catalog.gd`, `board_art.gd`); voo do derrotado (`game_screen.gd` `defeat_fly`) e pulo de vitória (`_celebrate`) existem.
  - Depois do P32: `GATE: OK` com 911 testes; gate 365 s; `audit` completo ~8 s, com `--equipes` ~36 s.
  - Resumo do audit: soma sim 15 / parcial 0 / não 35; 13 avisos de soma; 11 de chute; gulosa A 18, B 19 de 52; empurrão muda outro guardião em 24 de 33 fases não tutoriais (72%, meta 75%).
  - Diferenças com o relatório antigo: colunas de soma viram "-" nas 17 fases de mão 1; empurrão necessário vira "-" em 36 fases (17 de mão 1 e 19 sem Caramelo); formato novo (4 casas, sim/não); saem `solucoes_distintas`, `pct_sem_interacao`, `resolve_sem_empurrao`; entram `tipo`, `soma`, `empurrao_muda*`, `ev_gold`, `repete`, `avisos`; `metricas.json`, `fases_fracas.txt`, `quase_iguais.json` e `resumo_equipes.txt` não são mais gerados; as demais colunas e as 47 linhas de equipes são idênticas. Os scripts e saídas antigos em `reports/auditoria/` ficam como histórico.
  - Pendências opcionais do revisor (não bloqueiam): (a) caso 1 do teste devia limpar `a._cache` entre as duas rodadas; (b) falta teste de `--equipes`; (c) `tools/audit_levels.gd:128-134` pode deixar o 1º arquivo gravado se o 2º falhar, contra a §1.
  - Modelos usados: qa-runner Haiku, designer-regras Opus, test-writer Sonnet, dev-gdscript Sonnet, revisor Opus (APROVADO), doc-keeper Haiku; todos padrão.
  - R1 continua `[ ]` (parada do Marco).
- [x] P32b — Protótipo vira "Treino" opcional; jogador novo começa em c1-01 (D4) · depende: P32 — concluído 2026-12-10
  - Feito: jogador novo começa em c1-01; Protótipo vira "Treino" opcional no fim da tela Capítulos, mesmas recompensas; Saci também vem com c1-20 e Iara com c2-20; perfis antigos não perdem nada; modo do P39 passa a se chamar "Monte a equipe".
  - Gate: `GATE: OK` com 940 testes; playtest all 92 fases (launch_chapters desligado) e 50 (ligado), 0 falhas; revisor `APROVADO`.
  - Pendência do Marco: o plano de monetização promete "uso livre no Treino" a quem compra Curupira/Cuca, e o Treino não oferece isso; decidir antes de qualquer ficha de loja.
- [ ] R1 — Rodada 1 do teste humano, 4 pessoas (parada do Marco, fora da fila) · depende: P32, P32b, P69
- [x] P34 — Lote A do Cap. 2: c2-05, c2-10, c2-03, c2-09, c2-18, c2-20 com o Caramelo (D1, D5) · depende: P32 — concluído 2026-12-10
  - Feito: as 6 fases refeitas; Caramelo necessário e empurrão muda o resultado em todas; audit sem soma nas 6; empurrão muda outro guardião em 76% das fases (meta 75%). 3 direções do plano adaptadas por serem impossíveis com as regras atuais (detalhes em `docs/DECISOES.md`, P34).
  - Revisão: 1ª volta REPROVADO (c2-10 travava com Caramelo evoluído; teste do Galafuz sem cobertura); 2ª APROVADO.
  - Gate: `GATE: OK` com 948 testes. Playtest all (92 fases): 0 falhas antes do ajuste da c2-10; cap2 20/20 depois do ajuste.
  - Pendência leve: `reports/auditoria/audit_equipes.csv` está desatualizado; rodar `bash tools/godot.sh audit --equipes`.
  - Uso de modelos: level-designer Sonnet (padrão, 2 chamadas); revisor Opus (padrão, 2); test-writer Sonnet (padrão); doc-keeper Haiku (padrão).
- [x] P33 — Caramelo na mão: especificação, só design (D1, D2, D11; MUDANÇA DE REGRA proposta) · depende: P32 — concluído 2026-12-10
- [x] OK-P33 — Marco aprova o texto exato da RULES do P33 (parada do Marco, fora da fila) · depende: P33 — aprovado pelo Marco em 2026-12-10 (texto da proposta e recomendações Marco-1 a Marco-4)
- [x] P33b — Caramelo na mão: RULES, testes, validador, fases e revalidação das 70 · depende: P33, OK-P33, P34 — concluído 2026-12-11
  - Gate: `GATE: OK` com 978 testes (428 s)
  - Playtest all (92 fases): 0 falhas; launch_chapters ligado não rodado (só liga editando project.godot)
  - Revisor: APROVADO na 1ª volta
  - Pendência não bloqueante (1): 10.7.4 (Caramelo a mais por último) só testada em c2-15 e c2-17; falta teste geral nas 70
  - Pendência não bloqueante (2): `reports/ultimo_gate.md` cortado (sem contagem de testes e playtest)
- [ ] P35 — Lote A do Cap. 1: c1-12, c1-15, c1-17, c1-20 com os dados da R1 (absorve o P31) · depende: P32, R1
- [x] P36 — Etapa 3: clareza da derrota (só interface) · depende: P34 — concluído 2026-12-11
  - Gate `GATE: OK` com 1010 testes; playtest all 92 fases com 0 falhas
  - Capturas em `reports/p36/720x1280` e `reports/p36/1080x2400` sem texto cortado
  - Revisor `APROVADO` na 1ª volta
  - Pendências não bloqueantes: (1) pisca-pisca de 0,8 s conta "Pular animação" como pulo na telemetria (`game_screen.gd:1117`; ligar `_celebrating` ou flag própria) — dev-gdscript, no P37; (2) `_set_turn` não limpa `msg_label` quando os 1ºs eventos são da fase 0 (`:1276`) — dev-gdscript, no P37; (3) faltam capturas do passo a passo aberto, do aviso de Poder e do painel com 4 sobreviventes — qa-runner, no P37; (4) passo a passo não posiciona a bola do Batatão no `ricochet` (cosmético) — P37; (5) dois sobreviventes do mesmo tipo com diagnósticos diferentes ficam ambíguos (agrupar ou indicar a casa) — designer-regras, depois
- [x] P37 — Etapa 4a: animações por código (vídeos para o Marco aprovar) · depende: P36 — concluído 2026-12-11
  - Gate: `GATE: OK` com 1027 testes; playtest all 92 fases com 0 falhas.
  - Tempos: c2-20 (4 guardiões) 4,58 s em 1×, teto 5 s; em 2× é a metade. 2× e Pular cortam tudo.
  - FPS no PC ~74 (cap1, pior quadro 85,6 ms). Celular não medido (sem aparelho); não bloqueante.
  - Vídeos em `reports/p37/videos/` (cap1_mata.avi, cap2_rio.avi, cap3_interior.avi, ~30 s, fora do git). **Vídeos aprovados pelo Marco em 2026-12-11.**
  - Revisor: APROVADO. Ajustes já aplicados: `_flying` zerado em `_begin_anim`, limpeza da telemetria da demo, `override.cfg` e `reports/p36`–`p69` no `.gitignore`, §14.2 Boto `charm.pos`, exceção do `burn` na §14.1.
  - Pendências não bloqueantes: (1) falta teste da bola no ricochet do passo a passo; (2) faltam testes diretos da trava entre assinaturas e do Resultado sem arte com voo no ar (14.7 itens 3 e 6); (3) aproximações visuais (pegadas do Curupira crescem, rastro da Mula aparece de uma vez + clarão, tonto sem giro, BACK ~10%) — dívida para o diretor-arte se o Marco reprovar nos vídeos.
- [x] A1 — Sessão de escuta + sons, música e um ambiente por capítulo gerados na ElevenLabs e aprovados (parada do Marco, fora da fila) · depende: — · andamento (2026-12-11): sons gerados na ElevenLabs (música do menu, uma música por capítulo, ambientes e vozes dos 12 guardiões), música, ambientes e vozes aprovados pelo Marco em 2026-12-11 (escolhas em `art/audio_aprovados.json`: música do menu A, uma música por capítulo, 4 ambientes e as 12 vozes); os efeitos refeitos seguem aguardando a escolha do Marco
- [x] P38 — Etapa 4b: áudio (sons próprios, música, ambiente por capítulo, volumes separados) · depende: P37, A1 — concluído 2026-12-16
  - Entregue: tabela kind→som e voz por guardião (12 vozes aprovadas no A1); música do menu e uma por capítulo (Treino usa a da Mata); ambiente por capítulo (um por vez); música e ambiente abaixam na resolução; volumes separados Música (padrão 70) e Efeitos (migração do `volume` antigo); ícone `icone_musica`; "Pular animação" corta os sons da cadeia; arquivo ausente = silêncio
  - Filtro: só toca o que está aprovado em `data/audio_aprovados.json` (filtro em `Sfx.play`); `leave()` solta o abaixar; música não reinicia ao voltar do mudo; pular no meio da cadeia testado
  - Gate: `GATE: OK` com 1182 testes (rodado antes da última correção; os testes de áudio P38 agora são 31). Playtest `all`: 92 fases, 0 falhas (720x1280), 350 s, sem erro de áudio. Revisor APROVADO na 2ª volta (a 1ª reprovou: efeitos não aprovados tocavam)
  - Pendências: (a) Marco ouviu uma cadeia por capítulo com música e ambiente — AINDA NÃO FEITO, pendente de validação do Marco; (b) os 12 efeitos sonoros foram aprovados pelo Marco em 2026-12-21 (botao A, estrela B, impacto A, splash A, vitoria B, derrota A, abducao A, fogo A; combo e derrota_invasor refeitos, escolha C nos dois), estão em `assets/audio/sfx/` e listados como `sfx` em `data/audio_aprovados.json`; (c) Desafio do Dia e Infinito usam cap1_mata + vento_leve provisoriamente
- [ ] R2 — Rodada 2 do teste humano, 4 pessoas: portão para ampliar escopo (parada do Marco, fora da fila) · depende: P35, P36, P37 (vídeos aprovados), P38
- [ ] P39 — Monte a equipe: especificação e protótipo de papel (Etapa 5, só design) · depende: R2
- [ ] OK-P39 — Marco aprova a especificação do banco e o resultado do papel (parada do Marco, fora da fila) · depende: P39
- [ ] P39b — Monte a equipe: 6 fases-piloto fora da campanha, validador por equipe · depende: P39, OK-P39
- [ ] P40 — Chefes (Etapa 6) — bloqueado até aprovação do Marco após a rodada 2 · depende: R2, OK-E6
- [ ] P41 — Expansão (Etapa 7) — bloqueado até aprovação do Marco após a rodada 2 · depende: R2, OK-E7
- [ ] Cuca (opção A): especificação RULES → testes → código; depende P34 · decidida pelo Marco em 2026-12-09 (`docs/PROPOSTA_CUCA.md`)
- **Arte (fora da fila):** ids `negrinho_pastoreiro` corrigidos para `negrinho_pastoreio` (D9) em 2026-12-10.

## Fase I — Energia, nível do herói e habilidade (P42–P45)

Origem: resposta do Marco ao `docs/PLANO_MONETIZACAO.md` em 2026-12-09. Regras em `docs/PROGRESSAO.md` §19 e §20; detalhes e convenções em `docs/PROMPTS.md` (Fase I).
**Ordem recomendada:** P42 (já pode rodar) → … P37 … → P43 → P43b → P43c → P44 → P45. Sem paradas do Marco pendentes nesta fase.
- [x] P42 — Energia no Modo Infinito (MD6) · depende: P25, P26 (regra já escrita: PROGRESSAO §19) — concluído 2026-12-09 · pendências opcionais do revisor: (a) comentário em `energy_panel.gd` sobre §19.4 passo 2; (b) painel aberto continua com o título "Sem energia" depois de recarregar +1
- [ ] P43 — Coleção e nível do herói: texto das regras (C1) · depende: P37 (M9), OK-P46 (a Fase J pode substituir partes da §20; o P46 diz o quê) · **aguarda revisão do revisor e decisão D1 do Marco (M1)**: textos das tarefas 1–3 escritos pelo designer-regras em 2026-12-18 (PROGRESSAO §2/§3/§6/§8/§10/§12/§20/§20.8, INFINITO §7–§8, DESAFIO §5, RULES 3.3, CARTOES §5.6 e §11, DECISOES); nenhum código ou teste alterado
- [ ] P43b — Coleção e nível do herói: regras, perfil e Ajuda (C2 + C3, sem tela nova) · depende: P43 · bloqueado: decisão do Marco depois da R1 ("Ajuda: Poder 2 que não ajuda")
- [ ] P43c — Calibração do nível e feitos alcançáveis (C4) · depende: P43b
- [ ] P44 — Tela Coleção (C5) · depende: P43b, P37 (golpe base) · o banco (P39b) não é esperado
- [ ] P45 — Provas: a habilidade que sobe (C6, piloto do Caramelo) · depende: P44 (piloto antes do banco, OK-P45 dada em 2026-12-09)

## Fase J — Cartas dos Guardiões (aprovada em 2026-12-10)

Origem: `docs/CARTAS_GUARDIOES.md` e protótipo versão 2. Detalhes em `docs/PROMPTS.md` (Fase J). Entregue como "Fase I, P42–P45" e renumerada (P46–P49, PROGRESSAO §22) para não colidir com a Fase I.
**Decisão do Marco (2026-12-10):** subir estrela gasta fragmentos e isso substitui a PROGRESSAO §20 onde conflitam; o P46 lista o que sai. O P43 da Fase I espera o OK-P46.
**Prioridade:** a Fase H vem antes; a Fase J só anda quando nenhum prompt da Fase H estiver liberado.
**Paradas do Marco** (OK-P46, A2, A3): fora da fila; só o Marco troca `[ ]` por `[x]`.
- [x] P46 — Estrelas do guardião: especificação (só design; reconcilia com a §20) · depende: P28 — concluído 2026-12-11
  - Gate: `GATE: OK` com 1027 testes. Revisor: APROVADO (ajustes menores aplicados). Ferramenta `stars` fora do gate (--selftest 106 ok).
  - Recomendação de custo: 10/30/80/200 (cumpre as 3 metas nos dois builds; Caramelo Ultimate no dia 96). Com 10/25/50/100 ninguém chega a Ultimate antes do dia 90 falha a meta (Caramelo no dia 19).
  - Achado para o level-designer: Boto preso em Prata e Curupira quase sem fragmentos (o exemplo do solucionador quase não usa os dois no Desafio/Infinito).
- [x] OK-P46 — Marco aprova a PROGRESSAO §22, o que sai da §20 e a simulação (parada do Marco, fora da fila) · depende: P46 — aprovado pelo Marco em 2026-12-11
- [x] P46b — Estrelas do guardião: implementação · depende: P46, OK-P46 — concluído 2026-12-11
  - Custos 10/30/80/200 (escolhidos pelo Marco); categorias Bronze a Ultimate; botão "Subir estrela" na tela Guardiões; Desafio do Dia e Modo Infinito dão fragmentos. Revisor: APROVADO. `test_estrelas` 25 ok. Gate completo: resultado a registrar.
  - Pendências não bloqueantes: (1) `tools/simulate_stars.gd` `_can_raise` e `_star_cost` duplicam `raise_star` de propósito, para comparar custos; (2) `infinite.gd` só chama `apply_unlocks` quando há fragmentos, diferente do texto da §22.5; (3) `_star_ready_lines` em `game_screen.gd` usa o perfil do momento em que o painel aparece.
- [x] P47 — Carta animada: componente (protótipo com o Caramelo) · depende: P46b — concluído 2026-12-11
- [x] A2 — Arte da carta do Caramelo e peças comuns pelo /gerar-arte (parada do Marco, fora da fila) · depende: — — concluído 2026-12-11: arte aprovada pelo Marco e carta montada na prévia (`scenes/preview/card_preview.tscn`); bandana retirada do brasão a pedido dele
- [x] P48 — Galeria de Guardiões · depende: P47 — concluído 2026-12-16
  - Grade de miniaturas (3 colunas, ordem fixa, bloqueadas em silhueta + cadeado, Curupira com 'Emprestado'), carta grande com Evoluir e Subir estrela, cerimônia de categoria de 2,30 s com toque para pular (`card_ceremony.gd`, puro), versão de lançamento esconde os 3 do Interior, modo Teste só consulta, mão do tabuleiro intacta
  - Gate: `GATE: OK`; `test_galeria` 16 casos; playtest `all` 92 fases, 0 falhas (720x1280); determinismo OK (hash dos goldens inalterado); capturas em `reports/shots/guardioes_*.png` e `reports/shots_tall/` (1080x2400)
  - Revisor: 1ª volta REPROVADO só por documentação (cores de texto e grade oculta ao abrir a carta), corrigida em CARTOES §8 e DECISOES
  - Pendência não bloqueante: `refresh()` recria as 12 cartas a cada Evoluir/Subir estrela (conferir engasgo no aparelho); validar a cerimônia no celular (Marco)
- [ ] A3 — Arte das cartas do elenco em lotes de 3, Saci e Iara primeiro (parada do Marco, fora da fila) · depende: A2
  - Em andamento: cartas do Saci e da Iara aprovadas pelo Marco e montadas na prévia (2026-12-11). Faltam os outros guardiões, em lotes de 3.
  - Cartas: lote 1 (Cobra Grande, Boto, Galafuz) montado com estilos recomendados (aguardam o Marco conferir); lote 2 (Mula, Lobisomem, Mãe-de-Ouro) com peças-base geradas e recomendadas em `art/STATUS_ARTE.md`, aguardando aprovação do Marco; falta etapa 2 do lote 2 e montagem.
  - 2026-12-17, candidatas aguardando aprovação do Marco (nada aprovado; nada copiado para `assets/` nesta rodada; sem commit): Lobisomem com carta refeita (pose de frente em cinza-ardósia, lote_17 pose v2 v1 e Ultimate v2 v4, refação da base de frente); ornamento épico da Mula (v2 v2, anel redondo) e do Lobisomem (t2 v4, faixa única lilás, anel reescalado a 90%). Créditos: lote_17 35 + refações 11 + ação t2 9 = 55; saldo 238,51 (antes deste pedido 293,51). Backups das peças trocadas em `reports/tmp17/antes/`; `reports/tmp12/` e `reports/tmp17/` são lixo local, não vão a commit. Gate: `GATE: OK`, 1233 testes; revisor APROVADO (Opus). Pontos a avaliar: anel do Lobisomem largo e rosado na Ultimate; pose do Lobisomem usa 80% da janela (`pose_box` 0,80).
- [ ] P49 — Cartas do resto do elenco, por lote · depende: P48, A3

## Fase K — Apresentação (PLANO_PRODUTO, 2026-12-10)
Mesma prioridade da Fase J: só anda quando nenhum prompt da Fase H estiver liberado.
- [x] P50 — Tipografia e textos do jogo · depende: P29 — concluído 2026-12-11
  - Tipografia: Baloo 2 (800/700/500) e Nunito (700/400) por FontVariation das versões variáveis (OFL, google/fonts); DejaVu Sans Bold de reserva para ★ ☆ ✓ ↶; estilos nomeados em `scripts/ui/text_styles.gd` (ESTILO_ARTE §15); contorno sépia #3A2A20
  - Título com degradê dourado (shader `title_gradient`) no nome da fase, Vitória/Derrota, título das telas e nome do guardião na carta, só com arte; flutuantes na cor do guardião da vez, tamanho por dano, entrada 0,30 s; plaquinha de madeira com o nome do guardião na mão (com arte). Nenhum texto mudou
  - Gate: `GATE: OK` com 1055 testes (test_tipografia 28)
  - Playtest: all 92 fases com 0 falhas (720x1280); cap1 20 fases com 0 falhas (1080x2400)
  - Capturas antes/depois em `reports/p50/` (fora do git)
  - Revisor APROVADO na 2ª volta (1ª: degradê faltando em 3 lugares, título desalinhado ao trocar de modo, fonte da plaquinha sem cache)
  - Pendências não bloqueantes: (1) "4 ObjectDB instances leaked" ao fim de `test tipografia` (test-writer investigar); (2) "Cadeia!" cobre "Fuuu!" no tabuleiro (já era antes do P50; olhar no P53); (3) flutuante rasteriza vários tamanhos na entrada, conferir engasgo no aparelho
- [ ] A4 — Arte de placas, mapa, nós e ícones do objetivo pelo /gerar-arte (parada do Marco, fora da fila) · depende: —
- [x] P51 — Tela inicial nova · depende: P50, P48 — concluído 2026-12-16
- [x] P52 — Mapa de capítulos em trilha · depende: P51, P32b — implementado 2026-12-16, GATE OK (1233 testes, playtest 92 fases, determinismo OK), revisor APROVADO — concluído 2026-12-17 (commit 8cd023d, sem push)
  - **P52 — estado (2026-12-17):** 7 peças da trilha aprovadas pelo Marco e ligadas no `TrailArt.SLOTS`; revisor APROVADO; ajustes do revisor em `trail_screen.gd` aplicados; `GATE: OK` (1233 testes, test trilha 14 ok). Pendências de arte da trilha em `art/STATUS_ARTE.md`. Concluído em 2026-12-17 com commit 8cd023d (sem push).
  - **P52 — pendências (2026-12-17):** R-A1 (5 divergências de texto em `docs/TESTE_HUMANO.md`, linhas 28–31, 107, 191, 196) aplicada em 2026-12-17. Continua para o Marco: decidir se o P52 entra no build do teste.
- [x] P53 — Tabuleiro com menos texto e resultado animado · depende: P36, P50 — concluído 2026-12-11
  - Gate: `GATE: OK` com 1097 testes (test_tabuleiro_limpo 42); playtest all 92 fases com 0 falhas (720x1280); cap1 em 1080x2400 sem erro; capturas antes/depois em `reports/p53/` (fora do git)
  - Revisor APROVADO na 2ª volta (1ª: toque contado duas vezes no Android fechava o balão do guardião, corrigido com teste de regressão; sons das estrelas ao sair, corrigido)
  - Pendências para o Marco (não bloqueiam): (1) balão do guardião "abaixo da casa" nas linhas 0–2 cobre a linha seguinte com invasores e a prévia; opções: abrir colado na mão ou por cima da faixa do topo (decisão do designer/Marco); (2) aro do objetivo (◯×N) parece moeda dourada; aro só com contorno ou silhueta de guardião (diretor-arte); (3) extrair o resultado animado de `game_screen.gd` (2669 linhas) num prompt de refatoração futuro
- [x] P54 — Sensação: vibração, transições e partículas · depende: P53, P37 — concluído 2026-12-11
  - Gate: `GATE: OK` com 1140 testes (test_sensacao 18)
  - FPS PC: cap1 ~74 média, c1-01 ~68, pior quadro ~90–100 ms (revisor, 2 rodadas; a 1ª medição do dev, 54,8/268 ms, foi cache frio)
  - Revisor APROVADO
  - Pendências não bloqueantes: (1) permissão VIBRATE no preset Android quando ele for criado (`export_presets.cfg` ainda não existe); (2) posição das partículas na 1ª vitória pode usar layout velho, conferir no playtest; (3) Desafio sem teste próprio de vibração/partículas

## Fase L — Monetização e retenção (só depois da R2)
- [ ] P55 — Economia completa: especificação (só design) · depende: R2
- [ ] OK-P55 — Marco aprova a especificação e registra a consulta jurídica (parada do Marco, fora da fila) · depende: P55
- [x] P56 — Recompensas diárias: calendário e missões · depende: P55, OK-P55 — feito no P72 (2026-12-31)
- [x] P57 — Passe da temporada · depende: P56 — feito no P72 (2026-12-31)
- [x] P58 — Loja · depende: P57 — feito no P72 (2026-12-31)
- [ ] P61 — Primeira abertura (idade e termos) · depende: P55, OK-P55
- [ ] L-A — Conta AdMob e blocos de anúncio (parada do Marco, fora da fila) · depende: —
- [ ] P59 — Anúncios de verdade (AdMob) · depende: P58, P61
- [ ] L-B — App, pagamentos e produtos no Play Console (parada do Marco, fora da fila) · depende: —
- [ ] P60 — Compras de verdade (Google Play Billing) · depende: P58, L-B — **encaixe pronto e desligado no P72; falta a conta e o teste com a Google**
- [ ] R3 — Teste fechado na Google Play, 12+ testadores por 14 dias (parada do Marco, fora da fila) · depende: P59, P60

## Fase M — Conta e nuvem (último passo)
- [ ] M0 — Play Games Services configurado no Play Console (parada do Marco, fora da fila) · depende: L-B
- [ ] P62 — Play Games: login automático, conquistas e placar · depende: M0
- [ ] P63 — Progresso salvo na nuvem · depende: P62

## Fase N — Guardiões novos: Cuca, Caipora e Boi-bumbá (sandbox, depois da R2)
- [x] P64 — Cuca: "Vira sapo!" (guardiã paga, sandbox) · depende: R2, OK-E7 — feito no P72 (2026-12-31)
- [x] P65 — Caipora: "Caçador marcado" (temporada, sandbox) · depende: P64 — feito no P72 (2026-12-31)
- [x] P66 — Boi-bumbá: "Chama pra dançar" (temporada, sandbox) · depende: P65 — feito no P72 (2026-12-31)

Aguardando: R2 e OK-E7 (dependência herdada do P41; parada do Marco, ainda sem linha própria nesta lista). **O Marco confirmou em 2026-12-18 que o P64 segue esperando R2 e OK-E7**; as cartas de Cuca, Caipora e Boi-bumbá já estão montadas (arte, só em `card_preview` e na página; não libera os prompts). Regras já escritas na RULES 1.14 (4.14 Cuca, 4.15 Caipora, 4.16 Boi-bumbá com a alternativa B em 4.16.16 se a medição do P66 passar de 5 s, 10.9). Os três só existem em fases sandbox, sem temporada na campanha.

## Fase O — Ajustes de gameplay antes da R1 (P67–P69)
Origem: pedido do Marco de 2026-12-21. Detalhes e convenções em `docs/PROMPTS.md` (Fase O).
**Ordem recomendada:** P67 → P68 → P69 → R1. A R1 passa a depender do P69 (a pessoa testa a versão ajustada).
- [x] P67 — Os primeiros minutos: aprender a jogar e ver a Iara cedo · depende: P53 — concluído 2026-12-22
  - Gate: `GATE: OK`; 1267 ok, 0 falhas, 66 arquivos; `validate` e Desafio 90 dias ok; playtest all (92 fases) 0 falhas. Revisor: APROVADO.
  - Capturas em `reports/shots/fase_o/` (antes, p67), fora do git.
  - Pontos abertos: Iara desbloqueia na c2-03 (aceito pelo Marco em 2026-12-21). Próximo: P68.
- [x] P68 — Tela de jogo sem atrapalhar · depende: P67 — concluído 2026-12-22
  - Gate: `GATE: OK`; 1319 ok, 0 falhas, 67 arquivos; playtest all (92 fases) 0 falhas; Desafio 90 dias ok. Revisor: APROVADO.
  - Capturas em `reports/shots/fase_o/{antes,depois,p68}`, fora do git.
  - Conclusões das tarefas 4, 9 e 10:
    - (4) Confirmada e corrigida: placa escura atrás dos textos flutuantes.
    - (9) Confirmada e corrigida: partículas em bolinha, por código.
    - (10) O "véu bege" na c1-03 ERA BUG real, não a prévia de alcance: `_shrink_ghost` (cópia do balão do objetivo) nascia com 684x1479 e cobria o tabuleiro por ~0,2 s. Corrigido copiando a largura dos Labels. A primeira conclusão ("não é bug"), feita com a c2-02, estava errada para a c1-03. A prévia de alcance também pinta casas em outras fases, mas é outra coisa. A estrela cinza é a estrela ainda no ar ou a vazia do recorde.
  - Pendências do revisor (não bloqueantes, a decidir/tratar depois):
    - (a) RESOLVIDA no P68b (commit 2294bda): `_refresh()` respeita `card_bubble_compact`.
    - (b) RESOLVIDA no P68b (commit 2294bda): 2 testes novos do `_shrink_ghost`, nos dois tamanhos.
    - (c) REDUZIDA no P70b (o vão caiu 80 px, com aprovação do Marco). Vão vazio de ~400 px em 1080x2400 entre a grade e a mensagem sem balão (grade no alto, decisão do designer). **O Marco deve olhar `reports/shots/fase_o/depois/1080` antes da R1.** Saída simples: ancorar o balão logo abaixo da grade em tela alta.
    - (d) Cópia do balão aparece encolhendo na captura "posicionado" (provável só o instante da captura).
    - (e) Settings só esconde, não força valores: aparelho com Debug/Modo Teste salvo continua assim. No roteiro do P69, mandar desinstalar antes de instalar.
    - (f) Posição do balão antes do layout (opcional).
    - (g) Mudança sem efeito em `ui_kit.gd` `stars_text` (opcional desfazer).
    - (h) Opcional (observação do revisor no P68b): o teste (a) força o compacto à mão; falta caso com tela baixa que ligue o compacto sozinho.
    - (i) Opcional (observação do revisor no P68b): a legenda que aparece só via `_refresh` com o balão aberto em modo normal não remede o balão.
  - P68b (commit 2294bda, "modo compacto do balão no _refresh e teste do _shrink_ghost"): gate `GATE: OK`; 1321 ok, 0 falhas, 67 arquivos; playtest all (92 fases) 0 falhas; revisor APROVADO. Pendências (a) e (b) resolvidas; (c) a (g) seguiam abertas; (c) foi tratada no P70b.
  - Uso de modelos: designer-regras Opus alto; test-writer Sonnet médio e baixo; dev-gdscript Sonnet médio, três chamadas; qa-runner Haiku baixo, duas rodadas; revisor Opus médio; doc-keeper Haiku. Motivo: padrão.
- [x] P69 — Build de teste para Android e preparação da R1 · depende: P68 — concluído 2026-12-22 (parcial: APK gerado; teste no celular pendente)
  - Gate: `GATE: OK`; 1319 ok, 0 falhas. Revisor: REPROVADO só por docs (Tabela C sem a coluna de `após vencer` e T1 com a métrica antiga); corrigido em `docs/TESTE_HUMANO.md`. Não houve mudança de código nem novo APK por causa disso.
  - Preset Android: `export_presets.cfg` versionado, sem segredos. arm64-v8a; pacote `com.caramelo.lendarios.teste`; versão `0.1.0-r1`; debug; VIBRATE sim; INTERNET não; tags `lancamento,teste_humano`.
  - Tag `lancamento` carrega só Treino, A Mata e O Rio (cap3 fora).
  - APK: `export/caramelo_r1.apk` (fora do git), 209.053.902 bytes (~199 MiB), acima do teto de 150 MB da Play Store. Gerado a partir do commit 2c861b4 + docs, em 2026-12-22.
  - **APK novo (regenerado):** `export/caramelo_r1.apk` (fora do git), gerado do commit 2294bda em 2026-12-22, 209.053.902 bytes, SHA-256 `bdcb942be4198830e4c4c7d29949415f83e25c498c49f05af93510d09bfdbe9f`; log `reports/export_android_r1_rerun.log`.
  - **NÃO testado em celular** (nenhum aparelho conectado; `adb devices` vazio).
  - **R1 liberada para o Marco:** APK gerado. A R1 continua `[ ]`; só o Marco marca.
  - Diagnóstico do tamanho: 281 texturas `.ctex` em Lossless (163 MiB, igual aos PNG de origem); `assets/ui/cartas` 97 MB (cerca de 15 `cenario.png` 1080x1879 de ~3,2 MB cada); backgrounds 22 MB; `libgodot_android.so` 76 MB.
  - Decisão do Marco 2026-12-22: sem compressão; o APK da R1 fica do tamanho atual, só para instalação manual. Propostas abaixo mantidas como histórico (não aplicadas):
    - Lossy WebP ~0.8 em `cenario.png` e backgrounds: seguro, corta ~60 MB, fica abaixo de 150 MB; não economiza VRAM.
    - VRAM Compressed: economiza memória, com risco de bandas em gradientes (conferir capturas).
    - Excluir cap3 NÃO é seguro: as cartas de guardião do cap3 e a tela de Guardiões dependem dele.
  - O limite de 150 MB vale só para a Play Store. Instalação manual custa só transferência e ~300 MB livres. Medir FPS e memória no aparelho antes de culpar o APK.
  - Roteiro no celular (~10 min; adb em `D:\DEV\android-tools\sdk\platform-tools`):
    1. Desinstalar o app antigo, depois `adb install -r export\caramelo_r1.apk`.
    2. Conferir c1-01 com a dica e o guia.
    3. Jogar c1-01 a c1-05 (vencer e perder).
    4. Confirmar que Modo de jogo, Arte, Debug e Sair não aparecem.
    5. Exportar a telemetria em Dados do teste.
    6. `adb shell dumpsys gfxinfo com.caramelo.lendarios.teste` e `adb shell dumpsys meminfo`.
    7. Sem permissão de internet, conferir que a vibração funciona.
  - Uso de modelos: qa-runner Haiku baixo, duas rodadas; dev-gdscript Sonnet médio; doc-keeper Haiku, duas chamadas; revisor Opus médio, REPROVADO só por docs; o resto no padrão.
  - Uso de modelos (pedido de 2026-12-22, P68b e APK): gerente Opus; dev-gdscript Sonnet médio; qa-runner Haiku baixo, duas rodadas; revisor Opus médio; doc-keeper Haiku baixo; todos padrão.
- [x] P70 — Toque para girar, Voltar do Android e ícone do objetivo · depende: P69 — concluído 2026-12-27
  - Origem: pedido do Marco de 2026-12-27 (analisar o jogo e ajustar). Detalhes em `docs/DECISOES.md` e `CHANGELOG.md`.
  - Gate: `GATE: OK`; 1328 ok, 0 falhas, 68 arquivos; playtest all (92 fases) 0 falhas. Revisor: 1ª volta REPROVADO (a Dica mandava tirar e o toque girava), corrigido; 2ª APROVADO.
  - **Antes da R1: regenerar o APK.** O atual tem o defeito do Voltar (fecha o jogo) e o do toque para girar.
  - Não testado em celular; o Voltar foi conferido só pela configuração e por testes.
  - P70b (2026-12-27): com aprovação do Marco, faixa e grade descem 80 px em 1080x2400 (CARTOES §7.7.1) e o P68-09 desconta essa descida. Reduz o vão da pendência (c) do P68.
- [x] P71 — Versão da loja: revisão completa e preparo para a Google Play · depende: P70 — concluído 2026-12-31 (falta o celular)
  - Origem: pedido do Marco de 2026-12-31. Escolhas e testes alterados em `docs/DECISOES.md` (2026-12-31); lista no `CHANGELOG.md`.
  - Branch `claude/caramelo-play-store`; a `main` não foi mexida.
  - **Falta antes de publicar:** jogar num celular real (`docs/BLOQUEIOS.md`) e os passos do Marco em `docs/loja/PUBLICAR.md` (chave, conta, declarações, teste fechado).
  - A R1 usa o APK deste prompt (`caramelo_teste.apk`), que substitui o `caramelo_r1.apk` e já traz o P70.
  - Gerar o Desafio do Dia de 2028 antes de 31/12/2027.
- [x] P72 — Jogo completo com loja, passe, missões e convidados · depende: P71 — concluído 2026-12-31 (falta o celular)
  - Origem: pedido do Marco de 2026-12-31. Escolhas, testes alterados e o que ficou de fora em `docs/DECISOES.md` (fim do arquivo); monetização em `docs/MONETIZACAO.md`.
  - Branch `claude/caramelo-completo`, saída de `claude/caramelo-play-store`.
  - Pacote: preset `Completo` → `export/caramelo_completo.apk` (`com.gamedevm.caramelo.completo`, instala ao lado da demo). Comando: `bash tools/godot.sh raw --headless --export-debug "Completo" export/caramelo_completo.apk`.
  - Gate: `GATE: OK`; 1430 testes, 0 falhas, 73 arquivos; `validate` e os 365 dias do Desafio de 2027 ok. Playtest pela interface em 720x1280: Treino, capítulos 1 a 3 (70 fases) e as 20 dos convidados, todas vencidas; passeio pelas telas novas em 720x1280 e 1080x2400. O pacote exportado da demo foi aberto no PC: 9 guardiões, sem loja, passe nem convidados. **Nunca rodou num celular.**
  - **Falta do Marco:** jogar num celular, preço do passe, Play Console e produtos, chave, advogado (MONETIZACAO §6).
  - **Falta no jogo:** arte e voz próprias dos convidados e premium mais rica (créditos); temporada nova antes de 13/06/2027.
- [x] P73 — Passe melhor: curingas, bordas de carta e visuais do Caramelo · depende: P72 — concluído 2026-12-31 (falta o celular)
  - Origem: pedido do Marco de 2026-12-31. Escolhas em `docs/DECISOES.md` (P73); conteúdo em `docs/MONETIZACAO.md` §3 e §4 e `docs/PROGRESSAO.md` §26.
  - Branch `claude/caramelo-passe`, saída da `main`. Mesmo pacote do P72 (preset `Completo`).
  - Arte: 28 folhas geradas por `tools/make_pelo.py` a partir da arte aprovada; nenhum crédito gasto.
  - Gate: `GATE: OK`; 1436 testes, 0 falhas, 73 arquivos. Playtest pela interface: capítulo 1 e as 20 fases dos convidados; passeio pelas telas em 720x1280 e 1080x2400. Pacote completo (versão 1.1.0, código 2) e o da demo abertos no PC: a demo segue com 9 guardiões, sem loja nem passe, e sem nenhuma folha nova. **Nunca rodou num celular.**
  - **Falta do Marco:** o mesmo do P72, com o preço do passe em aberto.
- **Decisões do Marco 2026-12-21 (avaliação, 8 itens):**
  - Chefes guardião: (a) + (b) só no papel, depois do P69 (`docs/FICHA_CHEFES.md`; sem RULES, sem código, sem arte). (c) fica como está. **OK-E6 e OK-E7 NÃO foram dados**; P40 e P41 seguem paradas.
  - 1. Versão enxuta para a R1: autorizada (P68 e P69). 2. Balão e véu bege: autorizado (P68). 8. Português e feedback: autorizado (P68).
  - 3. Ajuda: Poder 2 que não ajuda: **P43b BLOQUEADO** até o Marco decidir, depois da R1. Não implementar.
  - 4. Moeda sem destino: **pergunta aberta**, o Marco decide depois da R1.
  - 5. Monetização em conflito: os dois planos se contradizem; **nenhum preço vale até o P55**. Ver `docs/DECISOES.md` (2026-12-21). Nenhuma escolha feita.
  - 6. "Repete por vontade": métrica trocada no P69 (tarefa 5), sem código: alguma fase com `após vencer` ≥ 1; meta continua 3 de 8.
  - 7. Curva dos capítulos: fica no P35 com os dados da R1. Exceção: a `c1-03` do P67.
  - R1 continua `[ ]` (parada do Marco).
  - **Aceitação do Marco (2026-12-21):** a Iara passa a ser desbloqueada na `c2-03` (não mais na `c2-05`) por causa da `c1-03` nova. Escolhas do guia da primeira partida: (a) a estrela do Treino não conta como "campanha"; (b) no Modo Teste o guia não liga.
  - **Pendência da economia (antes do P55):** o teste de metas do simulador (`bash tools/godot.sh stars`, Meta 3) falha em duas tabelas de custo, `10-25-50-100`, nos builds normal e lançamento. Meta 3 = "ninguém Ultimate antes do dia 90 e Caramelo Ultimate até o 365 (B)". Normal: Caramelo Ultimate no dia 19 (71 dias antes do dia 90), Saci 51, Iara 50, Cobra Grande 63, Lobisomem 71. Lançamento: Caramelo no dia 24 (66 dias antes), Saci 70, Iara 55, Cobra Grande 84. A tabela `10-30-80-200` passa nos dois builds (Caramelo Ultimate no dia 96, ninguém antes do 90). Anterior ao P67 (mesmo resultado com as fases originais), não corrigido agora. A decisão (mudar preços ou a meta) é do Marco.
  - Ideia para depois da R1: arte dos invasores (ajuste de cor por shader primeiro, sem créditos), em `docs/IDEIAS.md`. Ficha dos chefes escrita, só papel: `docs/FICHA_CHEFES.md` (3 lutas, 14 perguntas abertas; OK-E6/OK-E7 não dados; P40 parado; revisor APROVADO após esta correção). Pontos para o P40: texto da regra futura 5.6 (`R_D` dentro de `S0` x alcance da Iara) e Ato 2 da Draga sem fase de exemplo.

## Notas e pendências

- 2026-12-17, ET de Varginha vermelho (arte e cor; decisão em `docs/DECISOES.md`, seção de 2026-12-17): base v3 aprovada pelo Marco (`editImage-272ba477-v1`), copiada para `assets/sprites/et_varginha/et_varginha_base_v3.png`. Cor de jogo `#CC2E5C` no código e golden de `test_tipografia` atualizado. Animações: parado candidata; comemora t2 candidata; ação reprovada duas vezes (sem nova tentativa agora; o jogo só usa a base estática do ET). Nenhuma animação do ET foi copiada para `assets/`. Pendência do Marco: decidir se quer outra tentativa da ação (9 créditos).

- **(a) Casos inalcançáveis hoje (P01):** dois casos de teste não são alcançáveis com as regras atuais: o turista batendo em outro invasor com ambos vivos, e o "Bateu em Poder ≥2". Refazer esses testes quando surgir outro jeito de mover invasor (previsto no Boto, P10, e no puxão da Cobra Grande, P11).
- **(b) Início do P02:** fazer `test_golden` ler os placements gravados no JSON e só chamar `Rules.resolve`, para o golden não depender da ordem de busca do solucionador. Sem isso, o P04 exigiria regenerar o golden, o que precisaria de registro em `docs/DECISOES.md`.
- **(c) Desempenho do validate (P02):** `validate` ficou ~1,4–1,8x mais lento nas fases 8–10 (583→1027 ms na fase 8). O solver-engineer deve tratar isso no P04.
- **(d) Pendências não bloqueantes do revisor (P02):**
  - Ordem da fase 0 em `rules.gd` (`_run_phase0`) deve ser por tipo: rio sujo antes de escudos (RULES 3.1). Adicionar teste com Influencer id<Garimpeiro. Resolver antes do P10. — RESOLVIDA (ver "P09 — pendências resolvidas" abaixo)
  - Teste do solucionador direcional em `tests/test_dados.gd` está fraco: pôr L na última linha, afirmar par==1 e dir!=0, e remover asserts textuais.
  - `main.gd` `_animate` não trata eventos tonto/burn/dirty/shield_block. Tratar até P06/P09/P14. — RESOLVIDA (ver abaixo)
  - Adicionar `dirties_river` a `E_FIELDS` em `tests/test_dados.gd`.
- **P09 — pendências resolvidas (no P10):**
  - Ordem da fase 0 por tipo (P02 (d), P06 (b), P08 (f)): RESOLVIDA. Rio sujo antes de escudos, como pede a RULES 3.1.
  - `main.gd::_animate` já trata tonto, burn, dirty e shield_block (item de P02 (d)): RESOLVIDO.
- **P10 — pendências do revisor:**
  - (1) Com drone e Influencer já dá para testar "Turista batendo em outro invasor com os dois vivos" (pendência (a) do P01). Teste não escrito.
  - (2) Cabeçalhos TODO desatualizados: `tests/test_boitata.gd:6` (T16 drone, coberto por D14) e `tests/test_curupira.gd:8` (T18, coberto por D20/D15).
  - (3) RULES 4.7.3 (encanto dura só a ação) sem teste.
  - (4) `tests/test_solver.gd` ~505-510: `test_touch_cobre_tudo_que_a_acao_altera` pode sortear dois invasores na mesma casa. Marcar as posições originais antes.
- **P05 — pendências (a)–(d):**
  - (a) `tests/test_boitata.gd` tem T15 (Influencer) e T16 (Drone/Garimpeiro) como TODO. Criar os testes em P14 (Influencer), P09/P10 (Garimpeiro e Drone). Também falta teste do ramo `flying` e da remoção de escudos ao morrer o Influencer na trilha.
  - (b) Menores do revisor: (1) `docs/DECISOES.md` dizia "A 20261025 tinha 0 vitórias" mas a seed antiga era 20261022 (corrigido no texto); (2) contagem `boitata_wins` em `tests/test_solver.gd` soma vitórias que não usam o Boitatá: tornar mais forte contando só soluções que o posicionam; (3) `tools/playtest.gd:25` define `main.unlocked` antes do append do sandbox: mover para depois.
  - (c) `boitata_2` exige o Boitatá só em Poder 1 (ver `docs/DECISOES.md`).
  - (d) CRLF/LF: `--write-meta` regrava o JSON das fases com LF.
- **P08 — pendências:**
  - (a) c1-17 tem ricochete decorativo: a bola ricocheteia, mas o ricochete não conta para o requisito da fase.
  - (b) `tools/_rev_tmp` é script temporário do revisor: apagar manualmente. NÃO incluir no commit.
  - (c) Os contadores dos testes DEAD_END_HANDS medem vitórias, não passagens por `_dead_end`. Opcional: contador de diagnóstico separado.
  - (d) `playtest all` não inclui o cap1: rodar `bash tools/godot.sh playtest cap1`. Considerar incluí-lo no gate noturno.
  - (e) c1-19 leva ~42 s na busca direta; o teste do solucionador leva ~31 s.
  - (f) A fase 0 por tipo/etapa (pendência (b) do P06) segue pendente para P09/P10/P14. — RESOLVIDA (ver abaixo)
  - (g) `.claude/skills/nova-fase/SKILL.md` ainda cita `playtest <id` (válido).
- **(e) Pendências para P09–P11:** ver a seção "Pendências para P09–P11" em `docs/ARQUITETURA.md`.
- **P11 — pendências:**
  - (1) Limite do solucionador: em mapa de muito rio, algumas mãos cobra+3 em contagem completa ainda levam 5 a 8 s (50 a 75 mil soluções). Fases assim não passam na regra 10 (o gerador as descarta).
  - (2) Para o P14: revisar `max_dmg_cobra`; sortear `st.fogo` em Mata/Trilha no `test_max_dmg`; declarar `max_dmg_mula`; pôr a Mula em `P11_HANDS`; testar que `fire_trail` nunca inclui Rio.
  - (3) Falta contador que prove que a otimização 10 (memória por classe) dispara nos testes.
  - (4) O comentário de `HAND_TYPES` em `tests/test_solver.gd:25` pode enganar: a cobra no fim não entra no sorteio.
  - (5) `test_touch_cobre_tudo_que_a_acao_altera` agora divide a amostra entre Boto e Cobra: conferir a folga.
  - (6) Caso 8 do P14 cobre o puxão saindo do fogo.
- **tools/_rev_tmp/ (P08 (b), P10):** a pasta entrou no commit 40a889f e continua no repositório. A remoção depende de confirmação do Marco.
- **P04 — pendências (a)–(e):**
  - (a) Mão de 4 guardiões com 2 direcionais leva ~12 s (sint_d: 67,9 s antes → 12,0 s depois). Tratar antes da primeira fase de capítulo com 4 guardiões. Ideias: podar também o 2º Caramelo; poda sem exigir agir primeiro. — RESOLVIDA no P11 (sint_d mede 0,8 s antes e 0,6 s depois, ver docs/DECISOES.md P11)
  - (b) Bench: as sintéticas não têm vitória. Considerar uma 4ª sintética com vitórias.
  - (c) `complete=false` também quando limit == total (comentário em `solve`).
  - (d) Ao habilitar Curupira/Garimpeiro (P06/P09), incluir esses tipos em ENEMY_TYPES/HAND_TYPES dos testes de comparação rápida vs direta em `tests/test_solver.gd`.
  - (e) Atualizar `.claude/skills/caramelo-regras/SKILL.md` para a assinatura `solve(..., limit)` e `Rules.solutions`.
- **(f) Pendências não bloqueantes do revisor (P03):**
  - `generate` muito lento: as candidatas só são gravadas ao fim do laço. Sugestão: salvar após cada `kept.append` e aceitar `--tries N`. `_all_turista_splash` duplica a busca do solve; reaproveitar as soluções no P04.
  - `_slot_of` em `tools/generate_levels.gd` junta todos os dígitos do nome (`cand_p09_1` vira slot 91). Pegar só o primeiro grupo de dígitos ou avisar.
  - Comentário "splash/drown" em `tools/generate_levels.gd` (linhas 196–197) diverge do código, que só trata splash.
  - Nenhum teste cobre as marcações do validador (`[PAR ERRADO]`, `[MUITAS SOLUCOES]`, `[MARGEM]` e a isenção de tutorial).
- **P06 — pendências do revisor:**
  - (a) `tests/test_solver.gd`: a mão fixa com Curupira substitui a mão sorteada em 14 de 40 fases (4 de 12 no FORCE_REPLAY), e a comparação rápida×direta é tautológica para subconjuntos com Curupira (ambos usam a busca direta). Melhorar: acrescentar o Curupira à mão sorteada ou criar fases extras.
  - (b) `scripts/rules.gd:237-240` (`_run_phase0`) roda por invasor, mas a RULES 3.1 pede todos os `dirty` e depois todos os `shield`. Ajustar por tipo/etapa em P09/P10/P14, com teste (T17–T19 como TODO em `tests/test_curupira.gd`). — RESOLVIDA (ver abaixo)
  - (c) `tools/playtest.gd:62` captura "resolvendo" em 1,3 s, depois de "Pegadas!" (que some em ~1,1 s). Considerar uma captura extra ~0,15 s após `_on_resolve`.
  - (d) `--write-meta` regrava `boitata_*.json` só com mudança de fim de linha (LF/CRLF). Considerar `.gitattributes` ou normalizar.
  - (e) O texto de status continua "Caramelo posicionado..." durante a resolução, e "Fim do protótipo" aparece na última fase da lista do playtest (comportamento herdado).
- **P07 — pendências do revisor:**
  - (a) `board.gd:179-185`: a bola é desenhada antes de `beam_cells` e dos invasores, então some ou tem contraste baixo sobre invasor. Desenhar depois, com contorno escuro.
  - (b) `main.gd:460-461,527`: a bola anda 0,07 s por casa e termina antes dos '-P' e de 'Ricochete!'. Usar 0,12–0,15 s por casa ou sincronizar por evento.
  - (c) 'Bum!' aparece (~1,1 s) mas some antes da captura do playtest (`playtest.gd:62`, em 1,3 s). Adicionar captura extra de ~0,3 s.
  - (d) `tests/test_batatao.gd:521`: `idle_batatao` só é testado sozinho. Adicionar teste de propriedade com 1–3 guardiões aleatórios (reach é prefixo do caminho sem eles).
  - (e) `tests/test_solver.gd` com `with_batatao` nunca põe o Caramelo antes do Batatão. Alternar a mão `["caramelo","batatao","boitata"]` em parte dos k.
  - (f) Repassar explicitamente: T20 (escudo do Influencer; `ResolveState.damage` hoje não remove escudos quando o Influencer morre) fica para P14; Garimpeiro com o Batatão fica para P09.
  - (g) Fases sandbox `batatao_1` e `batatao_2` têm mão só `['batatao']`, então a exigência 'só com o Batatão' é vacuosa. Aceitável em sandbox.
  - (h) `curupira_1.json` e `curupira_2.json` aparecem modificados só por fim de linha (LF/CRLF).
- **P12 — pendências do revisor:**
  - (1) `tools/generate_levels.gd` `_dirt_decides`: a garantia "toda vitória real vence no gêmeo de rio limpo" só vale enquanto a Iara for a última a agir e nenhum guardião diferenciar Garimpeiro de Grileiro. Rever no cap3 (Lobisomem ordem 10, Mãe-de-Ouro ordem 11); dizer isso no comentário ou conferir cada solução real no gêmeo.
  - (2) Duplicação no gerador: `_audit` repete o cálculo de eventos comuns de `_evaluate`, e `_wins` repete o laço `wins2`. Extrair `_common_features(lv, sols)` e usar `_wins(r2)`.
  - (3) `docs/capitulos/cap2.md`: a c2-11 diz "bump (no drone)", mas a auditoria só confere `bump:grileiro`. Ajustar o texto ou criar exigência de bump no drone.
  - (4) `to_river` não passa por `_enemy_ok`: o validador, não o gerador, barra tipos inválidos em `river_types`.
  - (5) Achado do orquestrador: o jogo normal (`scripts/main.gd:40`) só carrega `cap0_prototipo`; cap1 e cap2 só aparecem no playtest. Resolver no P19 ou antes, para permitir teste humano. — RESOLVIDO no P12b.
  - (6) Achado do orquestrador: a mensagem de vitória diz "A mata está a salvo!" também nas fases do rio. — RESOLVIDO no P12b (frase por capítulo).
- **P12b — pendências do revisor:**
  - (1) `tools/playtest.gd:37`: o sandbox recebe `book = 0`, então mostra título "Protótipo · Fase N" e vitória da mata no playtest. Só afeta o playtest.
  - (2) As capturas `faseNN` usam o índice global, que mudou: cap1 agora é fase11–30 (antes 12–31), cap2 fase31–50, sandbox fase51+. Relatórios antigos que citem números ficam desatualizados.
  - (3) `tests/test_capitulos.gd:24`: `number` só é conferido na última fase; conferir 1..n em cada capítulo e `book` contra `GAME_CHAPTERS`.
  - (4) Quem abre o jogo passa pelas 10 fases do protótipo antes do Capítulo 1 (decisão pendente com o Marco).
- **P13 — pendências do revisor:**
  - (1) `scripts/main.gd:244` e `scripts/board.gd:142` repetem `level.get("period", "dia") == "noite"`; se um terceiro lugar precisar, criar `Rules.is_night(level)`.
  - (2) De dia o teto 3P deixa a poda mais frouxa; bench `--p13` com pior caso 2,0 s. Medir de novo com fases reais de dia com Lobisomem no cap3 (P16).
  - (3) `--write-meta` geral preenche o `meta` vazio de `sandbox/boto_1.json` e `drone_1.json` (vazios desde o P10); não foi gravado no P13 para não misturar. Gravar num commit à parte.
  - (4) Fases sandbox aparecem com título "Protótipo · Fase N" no playtest (pendência (1) do P12b).
  - (5) Gerador (`_dirt_decides`): o designer confirmou que o Lobisomem não quebra a garantia; rever no P15 (Mãe-de-Ouro).
- **P14 — observação de desempenho:** bench `p14_a` (Mula + 2 Caramelos + Saci, busca completa sem vitória) leva 3,1 s no Nv1 e 4,6–4,85 s no Nv2, perto do limite de 5 s. Se no P16 passar de 5 s, chamar o solver-engineer.
- **P15 — observação de desempenho:** bench `p15_b` (curupira, caramelo, mae_de_ouro ×2; 75 mil vitórias) leva 4,98 s no Nv2, colado na meta de 5 s; só na contagem completa (validate/margin), mesma classe aceita no P11. `p14_a` soma 7,4 s se rodar todos os passos do gerador sem vitória (descartado no passo 3 na prática). Se no P16 passar de 5 s, chamar o solver-engineer.

- **P16 — observações para o P17:**
  - (a) `recommended_power` = 2 em 15 de 20 fases do cap3 (10/20 no cap1, 6/20 no cap2). O P17 vai reprovar fase cujo Poder recomendado passe do Poder de quem não gasta; o cap3 pode precisar de ajuste de margem.
  - (b) No gerador, mãos de 4 com Mula + Caramelo/Saci + Lobisomem + Mãe-de-Ouro em mapa aberto tiveram avaliações isoladas de 36–51 s (nenhuma fase salva usa essas mãos).
  - (c) Meta do cap3 sem `wins_nv2`, `par_nv2` e `events` (cap1/cap2 têm; mínimo da RULES §9 atendido; dados em `docs/capitulos/cap3.md`).
  - (d) Gerador sem testes para `plan`, `gold_finish` e `period`.

## Arte e propostas — 2026-12-18 (sem Pxx)

Sem linha `[ ]` nova: nada aqui foi colocado na fila. Detalhes da arte em `art/STATUS_ARTE.md`.

- Lote 18 (cartas do ET de Varginha, 7 peças, 11,5 créditos) gerado; as recomendadas aguardam o Marco. Pose Ultimate e ornamento épico do ET ficam `aguardando` até a habilidade do ET ser escolhida.
- Aprovações do Marco na conversa (17–18/12): ornamento épico da Mula (`editImage-76b49331-v2`); ornamento épico do Lobisomem (`editImage-744d5bb5-v2`), montado em `assets/ui/cartas/lobisomem/ornamento_epico.png` como oval alto, ~89% da largura, limitado pela altura; pose v1 e Ultimate v4 do Lobisomem de frente.
- ET de Varginha: animações parado e comemora aprovadas, mas NÃO copiadas para `assets/` por peso de VRAM (~41 MB); o jogo segue com a base estática. Ação encerrada sem refazer. Marco: "o ET ficou top".
- Estilos das 6 cartas (Cobra, Boto, Galafuz, Mula, Lobisomem, Mãe-de-Ouro) continuam `recomendada (aguarda Marco)`.
- `docs/PROPOSTA_HABILIDADES.md` criado, aguardando a escolha do Marco: Cuca opção 1 "Vira sapo!" recomendada (já decidida em 2026-12-09); Caipora, Boi-bumbá e ET com opções. P64 (Cuca, sandbox) proposto, sem entrar em `docs/PROMPTS.md` nem na fila. Regra nova 10.9 proposta. Correção pendente na RULES 4.13.12 (ET verde-limão para vermelho): só o designer edita.
- Créditos Ludo: saldo 238,51 para 227,01 (lote 18).
- Gate: `GATE: OK` com 1233 testes em 2026-12-18.
- Pendências do Marco: (1) escolher as habilidades, Cuca primeiro; (2) aprovar as candidatas das cartas do ET; (3) aprovar os estilos das 6 cartas; (4) R1, P35 e R2 (paradas do Marco, seguem `[ ]`).

## Aprovações, RULES 1.13 e site — 2026-12-18 (sem Pxx)

Sem linha `[x]` nova. Detalhes da arte em `art/STATUS_ARTE.md`; CHANGELOG com a entrada do dia.

- Marco aprovou as habilidades recomendadas: Cuca "Vira sapo!" (4.14), Caipora "Caçador marcado" (4.15), Boi-bumbá "Chama pra dançar" (4.16) e ET (raio trator mantido, opção 1 de `docs/PROPOSTA_HABILIDADES.md`).
- RULES v1.13 escrita pelo designer-regras: 4.14 Cuca vira sapo; 4.15 Caipora caçador marcado; 4.16 Boi chama pra dançar; 10.9 Cuca outra rota; ET vermelho e círculo do alvo branco. A ordem global foi renumerada sem mudar nenhuma resolução antiga.
- P64, P65 e P66 criados em `docs/PROMPTS.md` (Fase N) e listados acima; todos aguardando (P64 depende de R2 e OK-E7; P65 e P66 seguem o P64).
- Medição do solucionador do Boi (A3 do plano) ficou para o P66, por limite de chamadas Opus.
- Carta do ET montada com 9 camadas (`assets/ui/cartas/et_varginha/`). Ultimate v1 e ornamento t2 v2 seguem candidatos aguardando o Marco. O ET segue fora de `GUARDIAN_ORDER`, da Galeria e de `LAUNCH_HIDDEN`; aparece só na prévia e na página de cartas, como 13º.
- Aprovações do Marco de estilos: 24 estilos das 6 cartas (Cobra, Boto, Galafuz, Mula, Lobisomem, Mãe-de-Ouro) e ornamento épico do Lobisomem.
- Ferramentas novas: `tools/normalizar_carta_et.py`, `tools/shot_card_et.gd`, `tools/gerar_site.py` (+ `tools/site/`). A pasta `site/` gerada localmente (98 MB) não é publicada.
- Lotes de arte: lote 18 (11,5 créditos) e lote 19 (4 créditos, mais 2 do ornamento t2); saldo 221,01.
- Gate: `GATE: OK` com 1233 testes. Revisor ainda a rodar antes do commit; o Marco não autorizou commit neste pedido.
- Perguntas em aberto para o Marco:
  1. P64 segue preso a R2 e OK-E7?
  2. Caipora e Boi-bumbá só em sandbox, sem temporada?
  3. Raridades provisórias (Cuca Mítico, Caipora Épico, Boi Épico) e letras CC/CP/BB.
  4. Divergência de preço do Curupira: R$ 4,90 no código, R$ 9,90 no MD4.
  5. Se a medição do Boi passar de 5 s, limitar a mão com Boi a 3 cartas ou trocar a opção.
  6. Emoji de sapo para a Cuca no Desafio.

## Registro 2026-12-18, 3ª parte (cartas, RULES 1.14, P43, site) — sem Pxx, sem commit

Sem linha `[x]` nova e nenhum `[ ]` mudou. R1, P35, R2, OK-E7 e OK-P39 seguem `[ ]` (só o Marco marca). Este registro substitui, para o estado atual, as pendências de 2026-12-18 das seções anteriores desta página (habilidades já aprovadas; ET com cartas montadas).

- **Arte:** lotes 20 a 23 aprovados pelo Marco (28 itens; 48 créditos gerados; saldo 173,01). Cartas de Cuca, Caipora e Boi-bumbá montadas com 9 camadas cada, e carta do ET remontada com as peças aprovadas. Tudo só em `card_preview` e na página de cartas, fora de `GUARDIAN_ORDER`, da Galeria e de `guardians.gd` até P64–P66. Borda de metal comum em todas as cartas (`COMMON_BORDER`). Ajuste de `flora_clear` do Boi fica no P66. O manifesto ainda marca 7 itens do Lobisomem como `gerado`. Detalhes em `art/STATUS_ARTE.md`.
- **RULES:** 1.13, 1.14 e 1.14.1 (Cuca, Caipora, Boi-bumbá, regra 10.9; cores de jogo aprovadas #5A4DBF, #73B326 e #E040A0). Alternativa B do Boi, "Roda do boi", fica condicional ao P66.
- **P43:** texto escrito; aguarda revisão do revisor e a decisão D1 do Marco (M1). P43b ainda não começou.
- **Preço:** documentos de preço do Curupira alinhados a R$ 4,90.
- **Proposta de chefes e modo:** `docs/PROPOSTA_CHEFES_E_MODO.md`, aguarda decisão do Marco (16 perguntas).
- **SFX:** página `reports/escuta_sfx.html` com os 10 efeitos do P38b; escolha A/B do Marco pendente.
- **Site:** gerador local `tools/gerar_site.py` (`site/` ignorado pelo git) e cópia para `D:\DEV\site_gdv`, sem commit e sem push (Vercel é do Marco). `.gitignore` alterado só local.
- **Gate:** `GATE: OK` com 1233 testes. Revisor reprovou a 1ª volta (cores na RULES e acento); a volta seguinte não consta neste registro.

Pendências do Marco (não marcadas pelo doc-keeper):
1. Escolha dos SFX A/B (`reports/escuta_sfx.html`).
2. Lista de exclusões de arte: não aprovada; nada foi apagado.
3. Decisões D1 e M1 e as 7 perguntas do P43.
4. As 16 perguntas da proposta de chefes e modo.
5. Cores já aprovadas, mas guardiões seguem fora do jogo até P64–P66.
6. Vercel e commit do `site_gdv`.
7. Memória de textura/VRAM antes do APK.
8. R1, P35 e R2: só o Marco (não marcar).

## Registro 2026-12-21 (SFX e estudo de evolução) — sem Pxx, sem commit

Sem linha `[x]` nova e nenhum `[ ]` mudou.

- **SFX (P38, pendência b):** o Marco escolheu os efeitos sonoros: botao A, estrela B, impacto A, splash A, vitoria B, derrota A, abducao A, fogo A; combo e derrota_invasor foram refeitos (candidatas C e D) e o Marco escolheu C nos dois. Os 12 efeitos estão aprovados e em `assets/audio/sfx/`. A ElevenLabs gerou 4 candidatas (saldo informado 43684 de 49967 caracteres; o custo exato não apareceu na API).
- **Gate:** `GATE: OK` com 1233 testes. Revisor APROVADO.
- **Estudo:** criado `docs/ESTUDO_EVOLUCAO.md` (estudo; aguarda decisões do Marco).
- **Arte:** nenhum arquivo de arte foi apagado.
- Pendência (a) do P38 (ouvir uma cadeia por capítulo com música e ambiente) segue aberta.

## Registro 2026-12-21 (cartas V1, M1, chefes e avaliação) — sem Pxx, sem commit

Sem linha `[x]` nova e nenhum `[ ]` mudou.

- **Cartas V1 aprovadas pelo Marco (só arte e interface; RULES intocada):** Ultimate na mesma altura de corpo da carta comum; chaves `_ultimate` em saci, batatao, mula, lobisomem, cuca e boi_bumba; Caipora só na carta comum; nomes exibidos Cuca, Boi-bumbá e Caipora (ids não mudam). Comparação em `reports/shots/cartas_tamanho/comparacao.png` (arquivo local, fora do git).
- **Teste de guarda:** `tests/test_carta_pose_table.gd` cobre a TABLE de poses. Gate: `GATE: OK` com 1242 testes. Revisor APROVADO.
- **M1 confirmado pelo Marco:** continua valendo; o D1 de PROGRESSAO §22.12 não será adotado. P43 aguarda revisor; P43b não iniciado.
- **Chefes, Arena e sequência (DECISOES, 2026-12-21):** recomendações de chefes aceitas, com os itens "depois da R2" para depois do piloto e da R2; a Arena só terá protótipo manual com cartas, e a implementação não está aprovada; sequência de referência R1 → P35 → R2. **OK-E6 e OK-E7 não foram dados**; cada um é parada separada do Marco.
- **Pergunta aberta ao Marco sobre "chefes guardião":** (a) vilões da proposta; (b) Ecos; (c) Cuca, Caipora e Boi-bumbá jogáveis; e se antecipa OK-E6 e OK-E7.
- **Avaliação do jogo por Opus em andamento** (só leitura).
- **Abertas e dependentes do Marco:** arte nova do anel da Ultimate de Cuca e Boi-bumbá; protótipo de cartas de papel; inventário de artes (`reports/inventario_artes_nao_usadas.md`, nada apagado).

## Uso de modelos

| Agente | Modelo | Motivo |
| --- | --- | --- |
| dev-gdscript (Mula) | Sonnet | padrão |
| level-designer (sandbox) | Sonnet | padrão |
| qa-runner/gate (2x) | Haiku | padrão |
| revisor | Opus | padrão |
| test-writer (equivalência) | Sonnet | padrão |
| dev-gdscript (setas nas ferramentas) | Haiku | desceu: mecânico |
| designer-regras | Opus | padrão |
| test-writer (testes M1–M11) | Sonnet | padrão |
| dev-gdscript (Mãe-de-Ouro) | Sonnet | padrão |
| solver-engineer (desempenho p15_b 11,6 s) | Opus | padrão |
| level-designer (sandbox) | Sonnet | padrão |
| qa-runner/gate (2x) | Haiku | padrão |
| revisor (2 voltas, mesma instância) | Opus | padrão |
| test-writer (testes de mutação) | Sonnet | padrão |
| dev-gdscript (_mae_eligible + meta) | Haiku | desceu: mecânico |
| level-designer (20 fases do cap3; interrompido por limite de uso e retomado) | Sonnet | padrão |
| qa-runner/gate (com playtest) | Haiku | padrão |
| revisor | Opus | padrão |
| dev-gdscript (correções nas ferramentas) | Haiku | desceu: mecânico |
| designer-regras (spec + 2 retomadas na mesma instância) | Opus | padrão |
| test-writer (2 rodadas, mesma instância) | Sonnet | padrão |
| dev-gdscript (motor, interface, correções — mesma instância) | Sonnet | padrão |
| solver-engineer | — | não chamado: recommended_power novo reaproveita o Poder 1 do validador |
| qa-runner/gate (2x, com playtest) | Haiku | padrão |
| revisor | Opus | padrão |
| solver-engineer (gerador diário) | Opus | padrão |
| designer-regras (compartilhar/streak/perfil v2) | Opus | padrão |
| test-writer (18 casos) | Sonnet | padrão |
| dev-gdscript (daily.gd, perfil v2, interface) | Sonnet | padrão |
| revisor | Opus | padrão |
| dev-gdscript (desafio no gate + playtest) | Haiku | desceu: mecânico |
| test-writer (determinismo do gerador) | Sonnet | padrão |
| designer-regras (P27 telemetria: campos e formato em docs/TESTE_HUMANO.md) | Opus | padrão |
| test-writer (P27, 27 testes em tests/test_telemetria.gd) | Sonnet | padrão |
| dev-gdscript (P27 telemetria, ganchos e Ajustes) | Sonnet | padrão |
| revisor (P27, 2 chamadas: 1ª reprovou, 2ª APROVADO) | Opus | padrão |
| doc-keeper (P27) | Haiku | padrão |

(designer-regras e test-writer iniciais foram feitos em sessão anterior, commit "as".)

### P25 — uso de modelos

| Agente | Modelo | Motivo |
| --- | --- | --- |
| designer-regras | Opus | padrão |
| test-writer | Sonnet | padrão |
| dev-gdscript | Sonnet | padrão |
| revisor | Opus | padrão |
| doc-keeper | Haiku | padrão |

Gate: 249 s.

### P34 — uso de modelos

| Agente | Modelo | Motivo |
| --- | --- | --- |
| level-designer | Sonnet | padrão (2 chamadas) |
| revisor | Opus | padrão (2 chamadas: 1ª REPROVADO, 2ª APROVADO) |
| test-writer | Sonnet | padrão |
| doc-keeper | Haiku | padrão |

### P-ARTE — uso de modelos

| Agente | Modelo | Motivo |
| --- | --- | --- |
| test-writer | Sonnet | padrão |
| dev-gdscript | Sonnet | padrão |
| revisor | Opus | padrão |
| doc-keeper | Haiku | padrão |

### Curupira pago (compra falsa) — uso de modelos

| Agente | Modelo | Motivo |
| --- | --- | --- |
| designer-regras | Opus | padrão |
| test-writer | Sonnet | padrão |
| dev-gdscript | Sonnet | padrão |
| revisor | Opus | padrão |
| doc-keeper | Haiku | padrão |

### P38 — uso de modelos

| Agente | Modelo | Motivo |
| --- | --- | --- |
| test-writer | Sonnet | padrão |
| dev-gdscript | Sonnet | padrão (3 chamadas) |
| revisor | Opus | padrão (2 voltas: 1ª REPROVADO, 2ª APROVADO) |
| qa-runner | Haiku | padrão; gate 1 estourou o tempo (código 124) por contenção de processos Godot, não por falha de teste |

### P52 — uso de modelos

| Agente | Modelo | Motivo |
| --- | --- | --- |
| gerente (/tarefa, planejamento) | Opus | padrão |
| designer-regras (spec P52 e esclarecimento; 2 chamadas) | Opus | padrão |
| test-writer | Sonnet | padrão |
| dev-gdscript (3 chamadas) | Sonnet | padrão |
| revisor | Opus | padrão |
| qa-runner/gate (com playtest) | Haiku | padrão |
| doc-keeper | Haiku | padrão |
| doc-keeper (comparar fontes e sintetizar decisões, A9 e A11) | Sonnet | subiu: síntese de fontes |
| diretor-arte | Sonnet | padrão |

Opus: 4 chamadas (gerente 1, designer-regras 2, revisor 1). O limite de 3 por pedido foi excedido em 1 chamada.

### Pedido 2026-12-17 — uso de modelos

Estado ao fim do pedido: P52 segue `[ ]` (aguarda autorização de commit do Marco). R1, R2, P35, OK-P39, OK-E6 e OK-E7 seguem `[ ]`: só o Marco marca. Arte da trilha, cartas e créditos em `art/STATUS_ARTE.md`.

| Agente | Modelo | Motivo |
| --- | --- | --- |
| gerente (planejamento: aprovação e cartas; R2; próxima atividade; 3 chamadas) | Opus | padrão |
| revisor (trilha; APROVADO, 1 chamada) | Opus | padrão |
| dev-gdscript (A2 ligar peças; R-A1 conferência do roteiro; correção de 2 nits) | Sonnet | padrão |
| arte-runner (A1 limpeza e aprovação) | Sonnet | subiu de Haiku pelo script de imagem |
| arte-runner (A4 lote 10; A7a lote 11; A7c lote 11b) | Haiku | padrão |
| diretor-arte (A3 preparar; A5 revisar; A6 criar 54 itens; A7b e A7d revisar) | Sonnet | padrão |
| qa-runner (A8 gate) | Haiku | padrão |

Opus: 4 chamadas (gerente 3, revisor 1). O limite de 3 por pedido do roteador foi excedido em 1 chamada. Motivo: planos separados de 3 pedidos do Marco no mesmo turno.

### Pedido 2026-12-17, 2ª parte — uso de modelos

Créditos Ludo gastos em 2026-12-17: lote 10 7,5; lote 11 18; lote 11b 9; lote 12 18 + refações 3 + 1,5 (Platina da Cobra, 2ª refação) = 22,5; lote 13 27. Total 84. Saldo atual 325,51.

Pendências do Marco (não marcadas pelo doc-keeper):
- conferir os 12 estilos do lote 1 no teste (recomendados, não aprovados);
- aprovar as 15 peças-base do lote 2 (folhas `reports/cartas_lote13_poses.png` e `reports/cartas_lote13_ultimates.png`);
- decidir o P52 no build de teste;
- R1, P35 e R2 (não marcados);
- escolher os 10 efeitos sonoros;
- ouvir uma corrente por capítulo (P38).

Nits do revisor, registrados como pendência técnica (não bloqueante):
- `tests/test_trilha.gd:1101` não cobre os 5 arquivos novos aprovados no laço "arquivo existe";
- o cipó não tem teste de ligação;
- `scripts/ui/trail_screen.gd:623` e `:669`: portal fechado sem arte de cipó faz o cipó sumir no código;
- `portal_rio_v3` com escala não uniforme de cerca de 10%.

| Agente | Modelo | Motivo |
| --- | --- | --- |
| gerente (planejamento do pedido; 1 chamada) | Opus | padrão |
| revisor (trilha; APROVADO; 1 chamada) | Opus | padrão |
| qa-runner (gate e playtest) | Haiku | padrão |
| doc-keeper (README e trocas de texto) | Haiku | padrão |
| doc-keeper (folha de campo) | Sonnet | subiu: síntese de várias fontes |
| diretor-arte (lotes 12 e 13 e revisões) | Sonnet | padrão |
| arte-runner (lote 12 e refações) | Haiku | padrão |
| arte-runner (limpezas por script e lote 13) | Sonnet | subiu pelo script de imagem |
| dev-gdscript (ligar 5 peças da trilha; montar lote 1 das cartas) | Sonnet | padrão |

Opus: 2 chamadas (gerente 1, revisor 1), dentro do limite de 3 por pedido.

### Pedido 2026-12-17, 3ª parte — lote 17 (cartas do Lobisomem e Mula, ET vermelho) — uso de modelos

| Agente | Modelo | Motivo |
| --- | --- | --- |
| gerente (planejamento do pedido) | Opus | padrão |
| arte-runner (A1 base ET; geração lote_17; refação; ação t2) | Haiku | padrão |
| diretor-arte (preparar, revisar, revisar t2) | Sonnet | padrão |
| dev-gdscript (cor ET) | Haiku | desceu: troca mecânica |
| dev-gdscript (montagem das candidatas) | Sonnet | padrão |
| qa-runner (gate) | Haiku | padrão |
| revisor (APROVADO) | Opus | padrão |
| doc-keeper (STATUS, CHANGELOG, STATUS_ARTE) | Haiku | padrão |

Opus: 2 chamadas (gerente 1, revisor 1), teto 3 por pedido.

### Pedido 2026-12-18 — uso de modelos

Estado ao fim do pedido: R1, P35 e R2 seguem `[ ]` (só o Marco marca). Arte (lote 18, aprovações, ET vermelho) em `art/STATUS_ARTE.md`; propostas de habilidades em `docs/PROPOSTA_HABILIDADES.md`.

| Agente | Modelo | Motivo |
| --- | --- | --- |
| gerente (planejamento do pedido) | Opus | padrão |
| designer-regras (proposta de habilidades, `docs/PROPOSTA_HABILIDADES.md`) | Opus | padrão |
| arte-runner (aprovações; geração do lote 18; prancha) | Haiku | padrão |
| dev-gdscript (ornamento épico v2 do Lobisomem) | Sonnet | padrão |
| diretor-arte (preparar e revisar o lote 18) | Sonnet | padrão |
| qa-runner (gate) | Haiku | padrão |
| revisor (a rodar antes do commit) | Opus | padrão |
| doc-keeper (STATUS, CHANGELOG, STATUS_ARTE) | Haiku | padrão |

Opus: 3 chamadas (gerente 1, designer-regras 1, revisor 1), dentro do teto de 3 por pedido.

### Pedido 2026-12-18, 2ª parte (aprovações, RULES 1.13, P64–P66, site) — uso de modelos

| Agente | Modelo | Motivo |
| --- | --- | --- |
| gerente (planejamento) | Opus | padrão |
| designer-regras (RULES 1.13, cartões, Fase N do PROMPTS) | Opus | padrão |
| arte-runner (aprovações; lote 19; ornamento t2) | Haiku | padrão |
| diretor-arte (preparar e revisar o lote 19) | Sonnet | padrão |
| dev-gdscript (carta do ET) | Sonnet | padrão |
| qa-runner (gate) | Haiku | padrão |
| doc-keeper (STATUS, CHANGELOG, STATUS_ARTE, passos.json) | Haiku | padrão |
| revisor (a rodar antes do commit) | Opus | pendente |

Pedido do site: gerente 1 Opus; doc-keeper Haiku (passos.json); dev-gdscript Sonnet (gerador); qa-runner Haiku (verificação).

Opus no pedido principal: 3 (gerente, designer-regras, revisor pendente). Opus no pedido do site: 1 (gerente).

### Pedido 2026-12-18, 3ª parte (cartas, RULES 1.14, P43, site) — uso de modelos

| Agente | Modelo | Motivo |
| --- | --- | --- |
| gerente | Opus | padrão |
| designer-regras (RULES 1.13/1.14/1.14.1, P43) | Opus | padrão |
| revisor (reprovou 1ª volta: cores na RULES e acento) | Opus | padrão |
| diretor-arte (preparar e revisar lotes 20 a 23) | Sonnet | padrão |
| dev-gdscript (montagem das cartas e ET) | Sonnet | padrão |
| dev-gdscript (gitignore) | Haiku | desceu: mecânico |
| test-writer | Sonnet | padrão |
| arte-runner (aprovações; geração; ornamento t2) | Haiku | padrão |
| qa-runner (gate) | Haiku | padrão |
| doc-keeper (STATUS, CHANGELOG, STATUS_ARTE) | Haiku | padrão |

Opus neste pedido: 3 (gerente, designer-regras, revisor).

### Pedido 2026-12-21 — uso de modelos

| Agente | Modelo | Motivo |
| --- | --- | --- |
| **Pedido do estudo (`docs/ESTUDO_EVOLUCAO.md`)** | | |
| gerente | Opus | padrão |
| dev-gdscript | Sonnet | padrão |
| designer-regras | Opus | padrão |
| qa-runner | Haiku | padrão |
| **Pedido dos sons (SFX)** | | |
| gerente | Opus | padrão |
| arte-runner (3 chamadas) | Haiku | padrão |
| diretor-arte | Sonnet | padrão |
| qa-runner (2 chamadas) | Haiku | padrão |
| revisor | Opus | padrão |
| doc-keeper | Haiku | padrão |

Opus neste pedido: 2 chamadas de modelo Opus por pedido (estudo: gerente, designer-regras; sons: gerente, revisor). Demais: padrão.

### Pedido 2026-12-21 (cartas V1, registro de decisões, avaliação) — uso de modelos

| Agente | Modelo | Motivo |
| --- | --- | --- |
| gerente | Opus | padrão |
| designer-regras (M1/D1; avaliação em Opus alto) | Opus | padrão |
| diretor-arte (inventário e parecer) | Sonnet | padrão |
| diretor-arte (avaliação do jogo) | Opus | subiu: pedido do Marco ("Opus 5.6"); usado o Opus mais recente do ambiente |
| dev-gdscript (comparação de cartas) | Sonnet | subiu: de Haiku para Sonnet |
| test-writer | Sonnet | padrão |
| revisor | Opus | padrão |
| doc-keeper (STATUS, CHANGELOG, DECISOES) | Haiku | padrão |
| qa-runner (gate) | Haiku | padrão |
| arte-runner | Haiku | padrão |
| designer-regras (P67) | Opus (esforço alto) | padrão |
| level-designer (P67, c1-01 e c1-03) | Sonnet (esforço médio) | padrão |
| test-writer (P67) | Sonnet (esforço médio) | padrão |
| dev-gdscript (P67) | Sonnet (esforço médio) | padrão |
| qa-runner (P67, gate e playtest; retomado após limite de uso) | Haiku (esforço baixo) | padrão |
| revisor (P67) | Opus (esforço médio) | padrão |
| doc-keeper (P67) | Haiku | padrão |
| gerente (P67) | Opus | padrão |

Opus neste pedido: 4 (gerente, designer-regras, diretor-arte na avaliação, revisor).
