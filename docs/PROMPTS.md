# Fila de prompts — Caramelo e os Lendários (fase de mecânica)

Cada seção `## Pxx` é um prompt completo. O orquestrador (`/executar-fila`) lê só a seção
da vez. Também dá para colar uma seção à mão numa sessão do Claude Code.

Convenções em todas as seções:
- **Agentes** lista quem faz cada etapa, em ordem. Modelos: Haiku, Sonnet, Opus. Fable não é usado.
- **Pronto quando** é obrigatório. Sem todos os itens, o prompt não está concluído.
- Todo prompt termina com: `/gate-validacao` → `revisor` → `doc-keeper` → commit `Pxx: <título>`.
- Arte, som, loja e monetização estão fora do escopo.

---

## P00 — Preparação do ambiente e linha de base

**Agentes:** orquestrador (comandos git) → `qa-runner` (Haiku) → `doc-keeper` (Haiku)
**Depende de:** —

### Objetivo
Garantir que o projeto roda nesta máquina, criar o repositório git e registrar a linha de
base (o que funciona hoje e quanto tempo leva) para comparar tudo o que vier depois.

### Tarefas
1. Confirmar que `bash tools/godot.sh import` roda sem `SCRIPT ERROR`. Se o Godot não for
   encontrado, PARE e escreva em `docs/BLOQUEIOS.md`: "Defina GODOT com o caminho do
   Godot 4.7 console". Não tente instalar nada.
2. Se não houver repositório: `git init -b main`, `git add -A`,
   `git commit -m "P00: protótipo v0.1 + infraestrutura de agentes"`.
3. `qa-runner`: rodar `/gate-validacao playtest`.
4. `qa-runner`: rodar `bash tools/godot.sh playtest 4 reports/shots falha` (tela de derrota).
5. `qa-runner`: criar `reports/linha_de_base.md` com:
   - versão do Godot (`bash tools/godot.sh raw --version`);
   - nº de testes e resultado;
   - tabela por fase: id, nome, par, nº de soluções em Poder 1, tempo do solucionador (ms),
     vitórias em Poder 1/2/3 (copiar do `margin`);
   - resultado do playtest (10 vitórias esperadas, 1 derrota esperada na fase 4 com `falha`).

### Testes exigidos
- Gate: `GATE: OK` com 16 testes verdes.
- Playtest: `PLAYTEST: 10 fases, 0 falhas`.
- Playtest com `falha` na fase 4 mostra "Invadiram a vila!".

### Pronto quando
- [ ] `reports/linha_de_base.md` existe com todas as tabelas
- [ ] repositório git com commit inicial
- [ ] STATUS e CHANGELOG atualizados

---

## P01 — Suíte de testes completa do protótipo + goldens

**Agentes:** `test-writer` (Sonnet) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P00

### Objetivo
Cobrir com testes **todas** as regras que já existem (RULES seções 2, 3.3, 3.4, 4.1, 4.2,
4.6, 5 para lenhador/grileiro/turista/trator, e 7) e congelar o comportamento atual em
snapshots ("goldens"), para que a refatoração do P02 não mude nada sem querer.

### Tarefas
1. Ler `docs/RULES.md`, `scripts/rules.gd`, `tests/base_test.gd` e `tests/test_prototipo.gd`.
2. Criar os arquivos abaixo, com no mínimo os casos listados (nomes sugeridos):
   - `tests/test_posicionamento.gd` (≥ 10): linha repetida; coluna repetida; mesma casa;
     pedra; casa de início de invasor; Iara em mata; Caramelo em rio; fora do grid;
     reposicionar o mesmo guardião (parâmetro `ignore_index`) não conflita consigo;
     três guardiões válidos em diagonal.
   - `tests/test_caramelo.gd` (≥ 12): uma direção de cada (4 testes); para em pedra; para em
     guardião; invasores não param a linha (dois invasores na linha, ambos levam dano);
     processa do mais distante para o mais próximo (dois grileiros colados na linha: o de
     trás não bate no da frente); empurrão contra invasor vivo = Bateu; empurrão contra
     guardião = Bateu; empurrão para o rio = splash; lenhador derrotado não é empurrado.
   - `tests/test_movimento.gd` (≥ 8): turista desliza várias casas; turista para no rio;
     turista bate em pedra; turista bate em outro invasor (ambos vivos, só o turista leva 1);
     turista derrotado no Bateu para; trator `firm` sem dano; invasor derrotado libera a casa
     (outro invasor pode ser empurrado para ela na mesma resolução); Bateu sempre 1 mesmo em Poder 3.
   - `tests/test_saci.gd` (≥ 6): 4 diagonais; alcance 2 e não 3; pedra na 1ª casa bloqueia a 2ª;
     guardião na diagonal não bloqueia; borda; Poder 2.
   - `tests/test_iara.gd` (≥ 6): afoga em qualquer rio do mapa (não só vizinho); 2×Poder;
     acerta colado em terra com Poder; um invasor não recebe os dois efeitos; invasor empurrado
     para o rio pelo Caramelo antes é afogado depois (ordem); Poder 2 = 4 no rio.
   - `tests/test_resolucao.gd` (≥ 6): ordem global independe da lista; vitória só com todos
     derrotados; lista de eventos começa com `act` do primeiro guardião; `combo` conta
     golpes; determinismo em 3 fases; estrelas (todas as combinações da seção 7).
   - `tests/test_solver.gd` (≥ 5): `solve` encontra o par de cada uma das 10 fases;
     contagens iguais às da linha de base; `max_size` limita; Poder 2 nunca tem menos
     vitórias que Poder 1; o exemplo devolvido realmente vence.
3. Criar `tools/make_golden.gd` (`extends SceneTree`): para cada fase do protótipo, pega o
   exemplo do solucionador e salva em `tests/golden/prototipo.json`:
   `{id, placements, power, win, kinds, final: [{type, pos, hp, alive}]}` para Poder 1 e 2.
4. Criar `tests/test_golden.gd` que recalcula e compara campo a campo, mostrando a primeira
   diferença de forma legível.
5. Adicionar ao `tools/godot.sh` o subcomando `golden` (roda `make_golden.gd`).
6. Rodar tudo. **Se algum teste mostrar que o código diverge de `docs/RULES.md`, NÃO mude
   o teste nem o código**: devolva ao orquestrador, que aciona o `designer-regras` para
   decidir qual lado está certo e registrar em `docs/DECISOES.md`.

### Testes exigidos
≥ 55 testes no total, todos verdes; `test_golden.gd` verde.

### Pronto quando
- [ ] ≥ 55 testes, 0 falhas
- [ ] `tests/golden/prototipo.json` gerado e commitado
- [ ] nenhuma divergência RULES × código sem decisão registrada
- [ ] `GATE: OK`, revisor `APROVADO`

---

## P02 — Motor de regras orientado a dados

**Agentes:** `solver-engineer` (Opus, só desenha a arquitetura) → `dev-gdscript` (Sonnet,
implementa) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P01

### Objetivo
Preparar o motor para 12+ guardiões sem `match` espalhado, **sem mudar nenhum resultado**
(goldens idênticos).

### Arquitetura alvo (o `solver-engineer` detalha numa nota em `docs/ARQUITETURA.md` antes do código)
- `scripts/data/guardians.gd`: tabela `GUARDIANS = { id: {name, order, aquatic, directional,
  passive, letter, color} }` com os 12 guardiões de lançamento já cadastrados (os ainda não
  implementados ficam com `enabled: false`).
- `scripts/data/enemies.gd`: `{ id: {name, hp, slides, immovable, flying, letter, color} }`
  com os 7 invasores (não implementados `enabled: false`).
- `scripts/data/terrain.gd`: símbolos, quem pode ficar, cor provisória.
- `scripts/rules/state.gd` (`class_name ResolveState`, RefCounted): mapa, invasores,
  ocupação, conjuntos `pegadas`, `fogo`, `sujo`, `escudos`, período, Poder por guardião,
  lista de eventos e `combo`. Métodos: `damage(e, dmg, kind, source)` (aplica escudo e
  derrota), `move(e, dir, kind)` (implementa a RULES 3.4 completa: muro, pegada, fogo, rio,
  deslize, voo, imóvel), `emit(kind, dados)`.
- `scripts/rules/actions.gd`: uma função por guardião, `static func act_<id>(st, p)`,
  despachada por tabela. Passivos em `phase0_<id>`.
- `scripts/rules.gd` vira fachada: `placement_error`, `reach_cells`, `resolve`, `solve`,
  `stars` com as mesmas assinaturas de hoje. `power` aceita `int` **ou** `Dictionary`
  `{guardian_id: poder}` (int vale para todos).
- Interface (`board.gd`, `main.gd`) lê nomes, cores e letras das tabelas. Número de ordem
  exibido = posição relativa entre os guardiões da fase (RULES 3.2); Curupira mostra "P".

### Tarefas
1. `solver-engineer`: escrever `docs/ARQUITETURA.md` (≤ 120 linhas) com o desenho acima,
   assinaturas e o caminho de migração em passos pequenos, cada passo mantendo o gate verde.
2. `dev-gdscript`: migrar passo a passo, rodando `bash tools/godot.sh test` a cada passo.
3. Adicionar `tests/test_dados.gd` (≥ 6): toda entrada das tabelas tem os campos obrigatórios;
   ordens únicas; letras únicas; cada guardião `enabled` tem ação ou passivo; `power` como
   Dictionary dá o mesmo resultado que int quando todos iguais; Dictionary com um guardião
   em Poder 2 muda só o dano dele.

### Testes exigidos
Todos os testes do P01 verdes **sem alteração**; goldens idênticos; testes novos verdes.

### Pronto quando
- [ ] nenhum `match gtype` nas regras; dados nas tabelas
- [ ] `docs/ARQUITETURA.md` escrito
- [ ] goldens idênticos (diff vazio)
- [ ] `GATE: OK`, revisor `APROVADO`

---

## P03 — Fases em JSON + carregador + validador de qualidade

**Agentes:** `dev-gdscript` (Sonnet) → `level-designer` (Sonnet, só a fase p09) →
`test-writer` (Sonnet) → `qa-runner` (Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P02

### Objetivo
Tirar as fases do código, no formato da RULES seção 9, e fazer o validador aplicar as
regras de qualidade da seção 10.

### Tarefas
1. Criar `data/levels/cap0_prototipo/p01.json` … `p10.json` a partir de `scripts/levels.gd`
   (mesmos mapas, invasores, mãos, par, dicas). Fases 1, 2, 3, 4 e 6 com `"tutorial": true`.
2. `scripts/level_loader.gd` (`class_name LevelLoader`):
   - `load_file(path) -> Dictionary` com validação de esquema e mensagens claras em
     português: chaves obrigatórias, mapa 6×6, símbolos válidos (`. ~ # =`), invasor em casa
     permitida para ele, tipos conhecidos e `enabled`, `par` entre 1 e o tamanho da mão,
     `period` ∈ {dia, noite}, ids únicos;
   - `load_chapter(dir) -> Array` ordenado por `id`;
   - `chapters() -> Array` lista as pastas de `data/levels/` (ignora as que começam com `_`).
3. `main.gd` e todas as ferramentas usam o carregador. `scripts/levels.gd` é apagado.
4. `tools/validate_levels.gd`:
   - valida todas as fases de todos os capítulos (incluindo `sandbox/`);
   - regras 1 a 4 da RULES seção 10 (fases `tutorial` isentas das regras 3 e 4);
   - imprime uma linha por fase com `[OK]` ou o motivo (`[SEM SOLUCAO]`, `[PAR ERRADO]`,
     `[MUITAS SOLUCOES]`, `[MARGEM]`) e termina com `RESULTADO: TODAS OK` ou `HA PROBLEMAS`;
   - com `-- --write-meta`, grava `meta.solutions_nv1` e `meta.recommended_power`
     (menor Poder em que as vitórias são ≥ 5× as de Poder 1; se nenhum, 1).
5. `tools/check_level.gd`, `margin_report.gd`, `playtest.gd` e `generate_levels.gd` aceitam
   id (`p05`) ou caminho; `generate` grava candidatas em `data/levels/_candidatas/`.
6. Atualizar `tools/godot.sh`, `tests/test_golden.gd` e a skill `godot-headless` se algum
   comando mudar.
7. **Problema conhecido**: a fase `p09` ("Turista no rio") viola o teto de margem — em
   Poder 2 ela vence com 1 guardião só (502 vitórias contra 6 em Poder 1). Acione o
   `level-designer` (Sonnet) para ajustar o mapa e os invasores até passar na regra 4,
   mantendo a ideia "turista escorrega até a água". Regenere o golden só dessa fase e
   registre em `docs/DECISOES.md`.
8. `test-writer`: `tests/test_loader.gd` (≥ 10): arquivo válido; cada erro de esquema gera a
   mensagem certa (mapa 5×6, símbolo `X`, invasor na pedra, tipo desconhecido, par 0, par
   maior que a mão, período inválido, id duplicado num capítulo); `chapters()` ignora `_`.

### Testes exigidos
Goldens idênticos (agora lidos do JSON); `test_loader.gd` verde; playtest `all` 10/10.

### Pronto quando
- [ ] 10 JSON, `levels.gd` removido
- [ ] validador aplica a seção 10 e `--write-meta` funciona
- [ ] playtest 10/10 pela interface
- [ ] `GATE: OK`, revisor `APROVADO`

---

## P04 — Solucionador rápido e determinístico

**Agentes:** `solver-engineer` (Opus) → `qa-runner` (Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P03

### Objetivo
Fases dos capítulos terão 3 a 4 guardiões e 4 deles são direcionais. O solucionador
precisa ser rápido o bastante para gerar e validar centenas de fases.

### Tarefas
1. Criar `tools/bench_solver.gd`: mede cada fase real e 3 fases sintéticas de pior caso
   (mapa aberto, 6 invasores, mão `caramelo, saci, iara`). Saída em tabela com tempo e nº de
   soluções. Salvar o resultado de antes em `reports/bench_antes.md`.
2. Otimizar `Rules.solve` sem duplicar regras. Ideias (cada uma com comentário provando que
   não perde solução): pré-calcular casas válidas por guardião; podar direções do Caramelo
   cuja linha não toca nenhuma casa por onde um invasor possa estar; ordenar a busca por
   guardiões mais restritos primeiro; reaproveitar `ResolveState` sem realocar; parar cedo
   quando só se quer saber "existe solução" (`limit`).
3. Nova assinatura: `solve(level, power := 1, max_size := 99, limit := 0) -> {par, count,
   example, by_size, complete}` (`limit` > 0 para ao achar N soluções e marca `complete=false`).
4. O exemplo devolvido deve ser **o mesmo de antes** (mesma ordem de busca) ou, se a ordem
   mudar, os goldens são regenerados com registro em `docs/DECISOES.md`.
5. `reports/bench_depois.md` com a mesma tabela.

### Testes exigidos
- `tests/test_solver.gd` ganha: contagem idêntica à linha de base em todas as fases;
  `limit=1` devolve `complete=false` e um exemplo vencedor; fase sem solução devolve `par=-1`.
- Metas: fase de 3 guardiões < 1 s; pior caso sintético < 5 s.

### Pronto quando
- [ ] contagens idênticas, metas de tempo atingidas (ou motivo registrado em BLOQUEIOS)
- [ ] relatórios antes/depois
- [ ] `GATE: OK`, revisor `APROVADO`

---

## P05 — Terreno Trilha + Boitatá

**Agentes:** skill `/nova-mecanica trilha-boitata` (designer-regras → test-writer →
dev-gdscript → level-designer → qa-runner → revisor → doc-keeper)
**Depende de:** P04

### Regra de partida
RULES 1 (Trilha `=`) e 4.5 (Boitatá). O `designer-regras` confirma ou detalha antes dos testes.

### Casos de teste mínimos (`tests/test_boitata.gd`, ≥ 10)
1. Boitatá vizinho (ortogonal) a uma trilha em L: todos os invasores da trilha levam 2.
2. Duas trilhas separadas: só a conectada à vizinha do Boitatá pega fogo.
3. Trilha só na diagonal do Boitatá: nada acontece (sem `act` de dano).
4. Invasor em mata ao lado da trilha não é afetado.
5. Tratorzão na trilha leva 2 (fica com 1).
6. Ordem: Caramelo (2) empurra um lenhador da mata para a trilha antes do Boitatá (7) → queima.
7. Poder 2: dano 4.
8. Ninguém posiciona guardião em trilha (`placement_error`).
9. Invasor pode começar na trilha (carregador aceita).
10. `reach_cells` do Boitatá devolve exatamente as casas incendiáveis.
11. Turista empurrado desliza **por cima** da trilha (trilha não para deslize).

### Interface (sem arte)
Trilha em marrom claro; Boitatá cor laranja-escuro, letra "Bt"; evento de fogo na trilha
mostra "Fogo!" em cada casa atingida.

### Fases sandbox
`data/levels/sandbox/boitata_1.json` e `_2.json`, que só se resolvem usando o Boitatá.

### Pronto quando
Checklist da skill `nova-mecanica` completo.

---

## P06 — Curupira (pegadas)

**Agentes:** `/nova-mecanica curupira`
**Depende de:** P04

### Regra de partida
RULES 4.3 e 3.4 (passo 3). Curupira é passivo e direcional; não age na ordem.

### Casos de teste mínimos (`tests/test_curupira.gd`, ≥ 12)
1. Marca 3 casas à frente na direção dele.
2. Para antes da pedra (2 casas marcadas se a pedra está na 3ª).
3. Para antes de outro guardião.
4. Borda: marca só o que cabe.
5. Rio na linha conta para o limite e não recebe pegada.
6. Caramelo empurra lenhador (2 de vida, grileiro) para casa com pegada: não entra, leva 1 Tonto.
7. Turista deslizando para numa pegada com Tonto, antes de chegar ao rio.
8. Tratorzão: pegada irrelevante (`firm`).
9. Invasor que **começa** em casa de pegada não leva nada.
10. Evento `pegadas` aparece antes de qualquer `act`.
11. Tonto vale 1 mesmo em Poder 3.
12. Solucionador testa as 4 direções do Curupira; ele conta para a regra de linha/coluna.
13. Curupira mostra "P" na interface e não tem badge numérico.

### Interface
Pegadas desenhadas como pequenos pés virados (pode ser "↶" em texto) nas casas marcadas,
visíveis já no posicionamento (pré-visualização).

### Fases sandbox
2 fases em que a pegada é o "muro" que gera o Bateu decisivo.

---

## P07 — Batatão (bola de fogo com ricochete)

**Agentes:** `/nova-mecanica batatao`
**Depende de:** P04

### Regra de partida
RULES 4.4. Direcional, ordem 6, atravessa invasores, gira 90° no sentido horário na
primeira pedra, termina na segunda pedra, guardião, borda ou após 12 casas.

### Casos de teste mínimos (`tests/test_batatao.gd`, ≥ 12)
1. Linha reta acerta 3 invasores (atravessa).
2. Ricochete: indo para cima, encontra pedra → passa a ir para a direita.
3. Ricochete nas 4 direções (cima→direita, direita→baixo, baixo→esquerda, esquerda→cima).
4. Segunda pedra encerra.
5. Guardião encerra (não acerta guardião).
6. Borda encerra sem ricochete.
7. Mesma casa atravessada duas vezes acerta duas vezes (monte um caso em que o caminho volta).
8. Limite de 12 casas.
9. Pedra colada na saída (casa vizinha é pedra): ricocheteia imediatamente da própria casa do Batatão.
10. Poder 2.
11. Evento `ricochet` com `cell` e `dir` corretos.
12. `reach_cells` devolve o caminho exato (com repetição tratada para pré-visualização).

### Interface
Caminho pré-visualizado como linha tracejada laranja; durante a resolução, um círculo
laranja percorre o caminho (tween simples).

---

## P08 — 20 fases do Capítulo 1 (A Mata)

**Agentes:** `level-designer` (Sonnet) com a skill `/nova-fase cap1` → `solver-engineer`
(Opus, só se o gerador precisar de nova capacidade) → `qa-runner` (Haiku) → `revisor` (Opus)
**Depende de:** P05, P06, P07

### Escopo do capítulo
Guardiões: Caramelo, Saci, Curupira, Batatão, Boitatá. Invasores: lenhador, grileiro,
turista, trator. Terrenos: mata, pedra, trilha (rio raro, sem Iara).

### Tarefas
1. Planejar em `docs/capitulos/cap1.md` (tabela da skill `nova-fase`). Ordem sugerida de
   introdução: Caramelo (1–3), Saci (4–6), Curupira (7–9), Batatão (10–12), Boitatá e trilha
   (13–15), combinações (16–19), prova final (20).
2. Ampliar `tools/generate_levels.gd` com specs por fase (mão, invasores, densidade de pedra,
   trilha, exigências de evento como `tonto`, `ricochet`, `bump`).
3. Gerar, escolher, polir e salvar em `data/levels/cap1_mata/c1-01.json` … `c1-20.json`.
4. `bash tools/godot.sh validate -- --write-meta`.
5. Playtest de todas as fases do capítulo; olhar as capturas do meio da resolução das
   fases 5, 10, 15 e 20.

### Testes exigidos
- 20 fases validadas: solução com `par`, nenhuma menor, 1–6 soluções Nv1 (fora tutorial), margem ok.
- Curva: média de `par` sobe ao longo do capítulo (1–5: 1–2; 15–20: 3–4).
- Pelo menos 4 fases exigem `tonto`, 3 exigem `ricochet`, 3 usam trilha.
- Playtest: 20/20 vitórias.

### Pronto quando
- [ ] `docs/capitulos/cap1.md` com a tabela final (inclui soluções Nv1 e margem Nv2)
- [ ] 20 JSON validados com `meta` preenchido
- [ ] `GATE: OK`, revisor `APROVADO`

---

## P09 — Galafuz + Garimpeiro de Draga (rio sujo)

**Agentes:** `/nova-mecanica galafuz-garimpeiro`
**Depende de:** P04

### Regras de partida
RULES 4.8 (Galafuz, aquático, ordem 8), 5 (Garimpeiro, rio sujo) e 4.6 (Iara não afoga em rio sujo).

### Casos de teste mínimos (≥ 14, em `tests/test_galafuz.gd` e `tests/test_garimpeiro.gd`)
Galafuz:
1. Só fica no rio. 2. Acerta todo invasor em qualquer rio do mapa com `P`. 3. Acerta em rio
sujo também. 4. Não acerta invasor em terra colado nele. 5. Ordem: Galafuz (8) antes da Iara (9):
grileiro no rio leva 1 do Galafuz e 2 da Iara. 6. Poder 2.
Garimpeiro:
7. Fase 0 suja as casas de rio vizinhas ao início dele (evento `dirty`). 8. Iara não afoga
invasor em rio sujo. 9. Iara ainda acerta, com `P`, invasor em rio sujo colado nela (regra
do "colado" vale para quem está fora do rio? decidir no designer e testar). 10. Garimpeiro
empurrado para o rio suja aquela casa na hora; Iara não o afoga. 11. Rio sujo não afeta
Galafuz. 12. Garimpeiro com 2 de vida. 13. Dois garimpeiros sujam a união. 14. Goldens do
protótipo intactos.

### Interface
Rio sujo em azul acinzentado; Galafuz azul com letra "Gz"; Garimpeiro letra "Dr".

---

## P10 — Boto + Caçador de Drone (voo)

**Agentes:** `/nova-mecanica boto-drone`
**Depende de:** P07, P09

### Regras de partida
RULES 4.7 (Boto) e 5 (Drone voa: só Saci e Batatão o acertam; nunca se move; bloqueia).

### Casos de teste mínimos (≥ 18)
Boto (`tests/test_boto.gd`):
1. Encanta o mais próximo por Manhattan ≤ 3. 2. Empate por ordem de leitura. 3. Nenhum a ≤ 3:
nada. 4. Encantado acerta os 4 vizinhos ortogonais com `P`. 5. Encantado não leva dano.
6. Não encanta drone (pula para o próximo terrestre). 7. Ordem 4: depois do empurrão do
Caramelo (posição nova conta). 8. Poder 2.
Drone (`tests/test_drone.gd`), um teste por guardião existente:
9. Caramelo: latido passa sem dano e sem empurrão. 10. Saci acerta. 11. Batatão acerta.
12. Iara não acerta. 13. Galafuz não acerta. 14. Boitatá não acerta. 15. Pegadas: irrelevante.
16. Invasor empurrado contra o drone leva Bateu; drone intacto. 17. Drone nunca entra no
rio. 18. Encantado do Boto ao lado do drone não o acerta.

---

## P11 — Cobra Grande

**Agentes:** `/nova-mecanica cobra-grande`
**Depende de:** P09

### Regra de partida
RULES 4.9 (aquática, ordem 3: puxão da margem, depois aperto em toda a região conectada).

### Casos de teste mínimos (`tests/test_cobra.gd`, ≥ 12)
1. Puxa invasor da margem para a casa de rio vizinha. 2. Preferência cima, direita, baixo,
esquerda. 3. Casa de rio ocupada: tenta a próxima; nenhuma livre: não puxa. 4. Ordem de
leitura entre vários invasores na margem (o primeiro pode ocupar a casa que o segundo
queria). 5. Tratorzão: `firm`. 6. Drone: ignorado. 7. Aperto acerta todos na região
conectada, inclusive os recém-puxados. 8. Outra região de rio (não conectada) não é afetada.
9. Rio sujo não muda nada para a Cobra. 10. Combo: Cobra (3) puxa, Galafuz (8) e Iara (9)
acertam depois. 11. Puxão gera `pull` + `splash`. 12. Poder 2.

---

## P12 — 20 fases do Capítulo 2 (O Rio)

**Agentes:** `level-designer` (Sonnet) com `/nova-fase cap2` → `qa-runner` (Haiku) → `revisor` (Opus)
**Depende de:** P08, P10, P11

### Escopo
Guardiões disponíveis: todos do capítulo 1 + Iara, Boto, Galafuz, Cobra Grande.
Invasores novos: garimpeiro, drone. Muito rio (2 a 10 casas por fase).

### Tarefas e testes
Iguais ao P08, com: ordem de introdução Iara (1–3, revisão rápida), Galafuz e rio sujo
(4–7), Boto (8–10), drone (11–13), Cobra Grande (14–16), combinações (17–19), prova final (20).
Exigências: ≥ 4 fases usam rio sujo de forma decisiva, ≥ 3 têm drone, ≥ 3 exigem puxão da Cobra.
Arquivos em `data/levels/cap2_rio/c2-01.json` … `c2-20.json`; tabela em `docs/capitulos/cap2.md`.

---

## P12b — Capítulos 1 e 2 jogáveis no jogo

**Agentes:** `dev-gdscript` (Sonnet) → `/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P12

### Objetivo
Hoje `scripts/main.gd` só carrega `cap0_prototipo`; as 40 fases dos capítulos 1 e 2 só aparecem
no playtest automático. Tornar os capítulos jogáveis para permitir teste com pessoas antes do P19.
Sem arte e sem menu de capítulos (isso é do P19).

### Tarefas
1. `main.gd`: lista constante de capítulos (pasta, nome, frase de vitória) no lugar do carregamento
   fixo; o jogo carrega, em ordem, `cap0_prototipo`, `cap1_mata`, `cap2_rio`. Sandbox fica fora.
2. Progresso salvo (`liberada`) continua valendo: as fases do cap0 mantêm os mesmos índices.
3. Título da fase mostra o capítulo (ex.: "Cap. 2 · Fase 20 · Prova do Rio").
4. Frase de vitória por capítulo ("A mata está a salvo!" / "O rio está a salvo!" etc.);
   "Fim do protótipo" só na última fase do último capítulo.
5. `tools/playtest.gd`: não duplicar fases que o jogo já carrega; alvos `cap0`, `cap1`, `cap2`,
   `all` e id continuam funcionando.

### Testes exigidos
- Teste novo: a lista de capítulos do jogo carrega todas as fases válidas, na ordem dos capítulos,
  sem ids repetidos, e o cap0 continua nos índices 0–9.
- Playtest `cap1` e `cap2`: 20/20 cada.

### Pronto quando
- [ ] `GATE: OK`, playtest cap1 e cap2 20/20, revisor `APROVADO`

---

## P13 — Dia e noite + Lobisomem

**Agentes:** `/nova-mecanica lobisomem-noite`
**Depende de:** P04

### Regras de partida
RULES 6 (período) e 4.10 (Lobisomem: 8 vizinhas, `P` de dia, `3×P` à noite, não acerta drone).

### Casos de teste mínimos (`tests/test_lobisomem.gd`, ≥ 9)
1. Dia: 8 vizinhas com 1. 2. Noite: 3. 3. Canto do grid (3 vizinhas). 4. Não acerta drone.
5. Não acerta guardião. 6. Ordem 10: depois da Iara. 7. Noite e Poder 2 = 6. 8. Carregador
rejeita `period` inválido e usa `dia` por padrão. 9. Período não muda nenhum outro guardião
(goldens intactos com `period` explícito `dia`).

### Interface
Faixa no topo: "☀ Dia" ou "☾ Noite"; à noite, grid um pouco mais escuro (modulate).

---

## P14 — Mula sem Cabeça (fogo) + Influencer (escudo)

**Agentes:** `/nova-mecanica mula-influencer`
**Depende de:** P06, P11

### Regras de partida
RULES 4.12 (Mula, ordem 1, rastro de fogo; entrar no fogo = Queimou 1 e continua) e
5 (Influencer: escudo 1 nos vizinhos; some quando ele cai) e 3.3 (escudo absorve 1 de qualquer dano).

### Casos de teste mínimos (≥ 18)
Mula (`tests/test_mula.gd`):
1. Atravessa e acerta todos na linha. 2. Para antes da pedra/guardião/borda. 3. Fogo só em
mata e trilha (não em rio). 4. Ordem 1: Caramelo (2) empurra invasor para o fogo → Queimou 1.
5. Turista desliza por 2 casas de fogo → 2 Queimou. 6. Invasor parado no fogo não queima.
7. Queimou sempre 1 em Poder 3. 8. Cobra puxa da margem: o puxão vai para rio, nunca para
fogo (sem Queimou). 9. Não acerta drone. 10. Evento `fire_trail` com as casas.
Influencer (`tests/test_influencer.gd`):
11. Fase 0 dá escudo aos vizinhos ortogonais (eventos `shield`). 12. Escudo absorve 1 de
um golpe de 1 (sem dano). 13. Golpe de 2 com escudo tira 1. 14. Escudo absorve Bateu.
15. Escudo absorve Queimou. 16. Influencer derrotado → `shield_lost` nos escudos restantes.
17. Escudo não passa para quem chega perto depois. 18. Influencer com 1 de vida.

---

## P15 — Mãe-de-Ouro

**Agentes:** `/nova-mecanica mae-de-ouro`
**Depende de:** P14

### Regra de partida
RULES 4.11 (ordem 11, Chebyshev ≤ 2, só acerta quem tem vida ≤ P, evento `gold` por derrota).

### Casos de teste mínimos (`tests/test_mae_de_ouro.gd`, ≥ 10)
1. Finaliza invasor com 1 de vida a 2 casas (diagonal conta). 2. Não acerta quem tem 2 de
vida em Poder 1. 3. Em Poder 2, acerta quem tem 2. 4. Distância 3: nada. 5. Drone: nada.
6. Escudo absorve e o invasor sobrevive (condição usa vida, não escudo). 7. Evento `gold`
para cada derrota dela. 8. Ordem 11: é a última; combo com Lobisomem (10) que deixou
invasores com 1. 9. Não conta derrotas causadas por outros. 10. Interface mostra "+ouro".

---

## P16 — 20 fases do Capítulo 3 (O Interior)

**Agentes:** `level-designer` (Sonnet) com `/nova-fase cap3` → `qa-runner` (Haiku) → `revisor` (Opus)
**Depende de:** P12, P13, P15

### Escopo
Todos os 12 guardiões. Invasores novos: influencer. Fases noturnas (≥ 6 de 20).
Ordem: noite e Lobisomem (1–4), Mula e fogo (5–8), Influencer (9–11), Mãe-de-Ouro (12–14),
combinações de capítulos anteriores (15–19), prova final (20).
Exigências: ≥ 4 fases dependem de Queimou, ≥ 3 de escudo, ≥ 3 da Mãe-de-Ouro finalizando.
Arquivos em `data/levels/cap3_interior/`; tabela em `docs/capitulos/cap3.md`.
Testes e "pronto quando" iguais ao P08.

---

## P17 — Poder por guardião e progressão (sem loja)

**Agentes:** `designer-regras` (Opus) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) →
`solver-engineer` (Opus, Poder recomendado) → `qa-runner` → `revisor` → `doc-keeper`
**Depende de:** P16

### Objetivo
Implementar a progressão que dá sentido ao gasto (sem loja, sem dinheiro real): níveis,
Poder por guardião, recompensas e desbloqueios — o "motor" que a loja vai usar no futuro.

### Decisões que o designer fecha primeiro (em `docs/PROGRESSAO.md`)
- Curva padrão sugerida: níveis 1–30; **Poder 1 nos níveis 1–9, 2 nos 10–19, 3 nos 20–30**
  (a medição do protótipo mostrou que +1 de Poder é um salto grande; o GDD dizia +1 a cada 5
  níveis — o designer decide e registra em DECISOES).
- Custo em moedas por nível; recompensa por fase (moedas por estrela, fragmentos do
  guardião usado); desbloqueio de guardião por capítulo e por fragmentos.
- Estrelas de guardião (1–5★): só o modelo de dados agora; efeitos especiais ficam para depois.

### Tarefas
1. `scripts/progress/profile.gd` (`class_name Profile`): guardiões (desbloqueado, nível,
   fragmentos), moedas, estrelas por fase, fases liberadas; `save(path)`/`load(path)` em
   `user://perfil.cfg` com versão de formato.
2. `scripts/progress/economy.gd`: funções puras `power_for_level`, `level_cost`,
   `rewards_for(level_result)`, `unlocks_after(chapter)`. Tudo determinístico.
3. `Rules.resolve` recebe Poder por guardião (Dictionary) a partir do perfil.
4. Estrelas: qualquer guardião com Poder > 1 na solução → no máximo ★.
5. Validador usa `meta.recommended_power` e reprova fase cujo Poder recomendado ultrapasse o
   Poder que um jogador "sem gastar" teria naquele ponto (simulação da curva de recompensas).
6. Interface (sem arte): tela "Guardiões" com lista (nome, nível, Poder, fragmentos) e botão
   "Evoluir" que gasta moedas; seletor de modo "Progressão" × "Teste (Nv fixo)".

### Casos de teste mínimos (≥ 15)
Curva de Poder nos limites (9→1, 10→2, 19→2, 20→3, 30→3); custo cresce; recompensas por
estrela; salvar → carregar → igual; perfil de versão antiga migra ou falha com mensagem;
Poder por guardião muda só o dano dele; estrelas com Poder > 1; desbloqueio por capítulo;
simulação "jogador sem gastar" consegue 3★ em todas as fases com Poder 1 (garantia do GDD).

---

## P18 — Desafio do Dia (offline)

**Agentes:** `solver-engineer` (Opus) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) →
`qa-runner` → `revisor` → `doc-keeper`
**Depende de:** P17

### Objetivo
Uma fase por dia, igual para todos, gerada por seed da data, com poder igualado e resultado
compartilhável em emojis.

### Tarefas
1. `tools/generate_daily.gd -- <AAAA-MM-DD> <dias>`: gera `data/daily/<AAAA>.json` com uma
   fase por dia. Seed = AAAAMMDD. Mão de 3 guardiões sorteada (pela seed) entre os 12;
   1 a 3 soluções em Poder 1; dificuldade por dia da semana (segunda fácil → domingo difícil,
   medida por `par` e nº de invasores); não repetir mapa+mão dos 30 dias anteriores (hash).
   Gerar primeiro 90 dias e anotar o tempo gasto.
2. `scripts/daily/daily.gd`: `level_for(date_str)`, `share_text(result, date_str)`,
   `update_streak(profile, date_str, won)`. **Sem `Time` dentro dessas funções** — a data
   entra como parâmetro (a interface lê a data local e passa).
3. Formato do compartilhamento (GDD):
   ```
   Caramelo #<n>  ★★★  <k> guardiões
   <emojis dos guardiões usados na ordem>
   <linha 6 emojis: 🟩 casa sem invasor no fim, ⬛ pedra, 🟦 rio>
   Combo x<c> · jogue em caramelo.app
   ```
   `<n>` = dias desde 2027-01-01 + 1.
4. Interface: botão "Desafio do Dia" na tela inicial; uma tentativa vale; botão
   "Copiar resultado" (`DisplayServer.clipboard_set`).

### Casos de teste mínimos (≥ 12)
Mesma data → mesma fase (rodar 2×); datas diferentes → fases diferentes; todas as fases
geradas passam no validador; poder igualado ignora o perfil; texto de compartilhamento exato
para um resultado conhecido (snapshot); número do desafio; streak: dias seguidos, pulo de
um dia zera, mesmo dia não conta duas vezes, virada de ano; segunda mais fácil que domingo
(média de `par` em 8 semanas).

---

## P19 — Interface funcional completa (sem arte)

**Agentes:** `dev-gdscript` (Sonnet) → `qa-runner` (Haiku, playtest com capturas) →
`revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P18

### Objetivo
Tudo jogável de ponta a ponta com formas e letras: menu → capítulos → fases → resolução →
recompensa → guardiões → desafio do dia.

### Tarefas
1. Telas: Início (Jogar, Desafio do Dia, Guardiões, Ajustes), Capítulos (3 + sandbox
   escondido em modo debug), Lista de fases com estrelas, Jogo, Resultado, Guardiões, Ajustes.
2. Jogo: mão com N guardiões (rolagem horizontal se não couber); badges de ordem relativa;
   Curupira "P"; pré-visualização de alcance de **todos** os guardiões (linha, diagonal,
   caminho do Batatão, trilha do Boitatá, pegadas, região da Cobra, raio da Mãe-de-Ouro,
   alvo provável do Boto); faixa de período; botão de dica (mostra a casa de 1 guardião da
   solução, consome 1 dica — dicas grátis no modo teste).
3. Resolução: cada `kind` da RULES seção 8 tem texto flutuante e cor próprios; velocidade
   1× / 2× e botão "Pular animação".
4. Ajustes: velocidade padrão, mostrar alcance, modo debug (libera todas as fases e o sandbox).
5. Alvos de toque ≥ 72 px; nada de texto cortado em 720×1280 e 1080×2400.
6. `tools/playtest.gd` ganha `-- all-chapters` e `-- tamanho 1080x2400`.

### Testes exigidos
- Playtest de todas as fases de todos os capítulos: 60/60 + 10 do protótipo.
- `qa-runner` abre as capturas de 10 fases sorteadas por nome (fixas: c1-05, c1-20, c2-04,
  c2-14, c2-20, c3-02, c3-09, c3-13, c3-20, p10) nos dois tamanhos e lista problemas visuais
  objetivos: texto cortado, sobreposição, elemento fora da tela.
- Teste de fumaça de navegação: script que abre cada tela e volta, sem erro.

---

## P20 — Validação final e roteiro de teste humano

**Agentes:** `qa-runner` (Haiku) → `solver-engineer` (Opus, só a seção de desempenho) →
`revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P19

### Tarefas
1. `bash tools/check_all.sh` e playtest de tudo nos dois tamanhos.
2. Determinismo: resolver todas as soluções-exemplo duas vezes e comparar eventos (0 diferenças).
3. Desempenho: tempo de `solve` por fase, tempo médio de `resolve`, FPS médio do playtest.
4. Salvar/carregar: jogar 5 fases, fechar, abrir, conferir estrelas e moedas.
5. Android (opcional): se houver `export_presets.cfg` e modelos de exportação, gerar APK de
   debug em `export/`. Se faltar algo, registrar o passo a passo em `docs/BLOQUEIOS.md`
   **sem** reprovar o gate.
6. Escrever `docs/VALIDACAO.md`: resumo (uma linha: pronto ou não para teste humano),
   tabelas por capítulo (fases, par médio, soluções Nv1, margem Nv2, tempo do solver),
   resultados de determinismo, desempenho, salvar/carregar e Android, e a lista de
   pendências conhecidas.
7. Escrever `docs/TESTE_HUMANO.md`: roteiro para 5 pessoas (do GDD): sem explicação, anotar
   tempo até o primeiro Resolver, onde travou, quais fases repetiu, se pediu mais fases;
   critério: 4 de 5 querem mais, 3 de 5 voltam por 3★.

### Pronto quando
- [ ] `docs/VALIDACAO.md` diz "pronto para teste humano" ou lista exatamente o que falta
- [ ] `GATE: OK`, revisor `APROVADO`

---

## P21 — Proposta de chefes (só design, sem código)

**Agentes:** `designer-regras` (Opus)
**Depende de:** P20

Propor em `docs/CHEFES.md` a mecânica dos 3 chefes do lançamento (Tratorzão Rei do
Desmate, Draga Monstra, Coronel Bigodão da Cerca) **compatível com uma única resolução por
fase** (sem turnos múltiplos), usando só regras já existentes ou uma regra nova por chefe.
Para cada chefe: regra exata no estilo do RULES.md, 3 casos de teste em ASCII, uma fase de
exemplo e o risco de implementação. Não alterar `docs/RULES.md` nem código.

---

## P22 — ET de Varginha (mecânica de temporada)

**Agentes:** `/nova-mecanica et-varginha`
**Depende de:** P20

### Ideia (o designer fecha a regra)
Mítico, terrestre. "Raio trator": abduz um invasor e o solta noutra casa. Isso exige uma
**entrada nova do jogador**: depois de posicionar o ET, ele toca uma casa-alvo de soltura.
O designer decide: qual invasor é abduzido (proposta: o primeiro da coluna do ET, de cima
para baixo, ignorando drone? ou incluindo drone, já que o ET é o único que pega voadores no
GDD), em que ordem global ele age (proposta: entre Cobra e Boto, ordem 3,5 → renumerar),
se soltar em rio conta como `splash`, e o que acontece se a casa-alvo estiver ocupada.

### Tarefas extras além da `nova-mecanica`
- Posicionamento ganha campo `target: Vector2i` (só para o ET); `placement_error` valida;
  o solucionador itera as casas-alvo (podar alvos que não mudam nada).
- Interface: segundo toque define o alvo, mostrado com um círculo pontilhado verde.
- ≥ 12 testes, incluindo combos com Iara (soltar no rio) e Boitatá (soltar na trilha).
- 3 fases sandbox `data/levels/sandbox/et_*.json`.

---

# Fase G — Plano de melhorias (P23–P31)

Origem: `docs/Caramelo e os Lendários — Plano de Melhorias e Estratégia.md` (04/12/2026).
Os nomes P12.1–P12.7 do plano viraram P23–P31 (P13–P22 já estão concluídos).

**Já existe e não se refaz:** menu de capítulos e fases (cap0–cap3); "Tentar de novo"
mantendo os guardiões (`retry`, `scripts/ui/game_screen.gd`); velocidade 2×; dica de 1
guardião a partir de `data/hint_examples.json`, 3 por sessão só em memória; combo crescente
e tremor (só em `bump`); prévia de alcance; Desafio do Dia com texto em emojis copiado.

Convenções extras da fase G:
- Nada de som, relógio, anúncio, telemetria ou rede em `scripts/rules*.gd`, `scripts/rules/`,
  `scripts/data/`, `scripts/progress/economy.gd` e `scripts/daily/daily.gd`. Data e tempo
  entram por parâmetro, como no P18.
- Mudança só visual ou sonora não altera `Rules.resolve`, goldens nem o hash das fases.
- `docs/RULES.md` não muda nesta fase. Se um prompt precisar de regra nova, o `designer-regras`
  decide antes, como no fluxo `nova-mecanica`.
- **Escopo:** o `CLAUDE.md` e a convenção do topo deste arquivo dizem que arte, som, loja e
  monetização estão fora do escopo "até ordem contrária". P24 (som), P25 (dicas e anúncio
  falso, sem rede) e P29 (arte na interface) só rodam com a pré-condição **escopo liberado**:
  uma linha do Marco em `docs/DECISOES.md` e a linha de escopo do `CLAUDE.md` ajustada. Sem
  isso, o orquestrador marca `[!]` e segue a fila.
- **Fora da fila (sem agente):** anúncios reais, compras, passe de temporada, loja, consulta a
  advogado, teste com pessoas, vídeos curtos, APK e cadastro na Google Play.

---

## P23 — Ritmo casual

**Agentes:** `designer-regras` (Opus, só a nota de interface em `docs/DECISOES.md`) →
`test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` → `qa-runner` (Haiku,
playtest com capturas) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P22

### Objetivo
Trocar "pensar muito antes" por "experimentar rápido": arrastar o guardião, ver o que ele
faria sozinho e sentir cada acerto. Nenhuma regra muda.

### Tarefas
1. **Arrastar para posicionar.** Ajuste novo `Arrastar para posicionar: ligado/desligado`
   (chave `arrastar` em `user://ajustes.cfg`, padrão **desligado**, para comparar as duas
   formas no teste com pessoas). Ligado:
   - pressionar um guardião da mão e soltar numa casa segue o mesmo caminho do toque-toque
     (mesmo `placement_error`, mesmas mensagens);
   - soltar fora do tabuleiro ou em casa inválida cancela sem mudar nada (a mensagem de erro
     é a mesma do toque);
   - arrastar um guardião já posicionado move ele; se a casa nova for inválida, ele volta
     para a casa antiga;
   - direcional solto fica com a direção padrão de hoje, e o toque nele continua girando a seta;
   - o ET, depois de solto, pede o alvo como hoje (P22);
   - o toque-toque continua funcionando com o ajuste ligado.
2. **Prévia do primeiro golpe.** Com um guardião selecionado sobre uma casa válida (por toque
   ou arrasto), desenhar em tinta fraca o que ele faria **sozinho**: `Rules.resolve` numa cópia
   da fase só com esse posicionamento (Poder em uso do perfil). Mostrar as casas atingidas,
   setas de `move`/`pull`/`drop`, o `-N` previsto e um ✕ em quem cairia. A prévia não tem
   animação, som nem combo. Texto fixo pequeno: `Sozinho, faria isto.` Cache por
   `(tipo, casa, dir, alvo)`; recalcular só quando algum deles muda. O Curupira mostra as
   pegadas; o ET sem alvo mostra só a zona. O ajuste `Mostrar alcance` desliga o alcance e
   a prévia.
   - **Nota para o designer:** a prévia mostra "o que faria sozinho", não a resolução de verdade
     (os outros guardiões mudam o resultado). Registrar em `docs/DECISOES.md`. Não é regra
     nova e a RULES não muda.
3. **Tremor em outros acertos.** Hoje só o `bump` treme. Passar a tremer também em `hit`,
   `drown`, `tonto`, `burn` e `defeat`, com intensidade fixa por `kind` numa tabela em
   `scripts/ui/event_fx.gd` (proposta: `hit` 0,4 · `tonto`/`burn` 0,5 · `defeat` 0,6 ·
   `drown` 0,7 · `bump` 1,0). Com "Pular animação", nada treme. Ajuste novo
   `Tremor da tela: ligado/desligado` (chave `tremor`, padrão ligado, por acessibilidade).
4. Alvos de toque ≥ 72 px e nada de texto cortado em 720×1280 e 1080×2400.

### Testes exigidos (≥ 11)
- Com o ajuste desligado, arrastar não posiciona; ligado, posiciona igual ao toque-toque
  (mesmo `board.placements`).
- Soltar em Pedra, em Rio (guardião terrestre) e em casa ocupada: mesma mensagem do toque e
  nada muda.
- Soltar fora do tabuleiro: nada muda.
- Arrastar um guardião posicionado para casa inválida: ele fica na casa antiga.
- Arrastar o ET: RESOLVER só libera depois do alvo válido (P22).
- Prévia do Caramelo empurrando um turista para o rio: seta de `move` e `splash`, iguais aos
  eventos de `Rules.resolve` só com esse guardião.
- A prévia não muda `board.placements`, as estrelas nem o resultado da fase.
- Determinismo: a mesma casa duas vezes dá os mesmos dados de prévia.
- A tabela de tremor tem entrada para cada `kind` que treme; com "Pular animação",
  `board.shake` fica 0.
- `arrastar` e `tremor` salvam e carregam; arquivo antigo sem essas chaves usa os padrões.
- Playtest `all` continua passando; `cap0` também com o ajuste de arrastar ligado.

### Pronto quando
- [ ] `GATE: OK`; playtest `all` sem regressão; capturas do arrasto e da prévia em 720×1280 e 1080×2400
- [ ] Goldens e hash das fases inalterados; revisor `APROVADO`

---

## P24 — Espetáculo e som

**Agentes:** `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` →
`qa-runner` (Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P23 · **Pré-condição:** escopo de som liberado pelo Marco

### Objetivo
A reação em cadeia vira espetáculo: o invasor derrotado voa para fora do tabuleiro e cada
acerto tem som. Usar os 12 efeitos já gerados em `assets/audio/sfx/*.mp3`.

### Tarefas
1. **Voo do derrotado.** No `defeat`, trocar o `_fade` por um tween: o invasor sobe, gira e sai
   pela borda mais próxima (empate: cima, direita, baixo, esquerda), ~0,5 s em 1×. Respeita
   2× e "Pular animação" (pulado = some na hora). Só visual: o estado final continua o de
   `Rules.resolve`.
2. **Gerenciador de áudio** `scripts/ui/audio.gd` (autoload `Sfx` em `project.godot`): pool
   de `AudioStreamPlayer` (proposta: 6 vozes), `play(id)`, volume e mudo. Os ids são os nomes
   dos arquivos: `latido`, `redemoinho`, `fogo`, `splash`, `impacto`, `derrota_invasor`,
   `vitoria`, `derrota`, `botao`, `estrela`, `combo`, `abducao`. Arquivo ausente = silêncio
   sem erro (um aviso no log). O mesmo id duas vezes no mesmo quadro toca uma vez só.
3. **Ganchos por evento** numa tabela `kind → som` em `scripts/ui/event_fx.gd`, lida pelo
   `_animate` (nunca em `guardians.gd`, que é dado de regra):
   - `act` por guardião: `latido` (Caramelo); `redemoinho` (Saci, Iara, Galafuz, Cobra, Boto);
     `fogo` (Batatão, Boitatá, Mula); `abducao` (ET). Curupira (`pegadas`), Lobisomem e
     Mãe-de-Ouro: `impacto` ou nenhum, escrito explicitamente na tabela (o dev propõe, o revisor confere);
   - `hit`, `bump`, `tonto` → `impacto`; `burn`, `fire_trail`, `blaze` → `fogo`;
     `splash`, `drown`, `pull` → `splash`; `abduct` → `abducao`; `defeat` → `derrota_invasor`;
   - combo ≥ 2 → `combo`, uma vez por valor novo; vitória → `vitoria`; derrota → `derrota`;
     cada estrela do resultado → `estrela`; todo `Kit.button` → `botao`;
   - "Pular animação" corta os sons da cadeia e toca só o do resultado.
4. **Ajustes:** `Volume` de 0 a 100% em passos de 10 (chave `volume`, padrão 80) e
   `Som: ligado/mudo` (chave `mudo`, padrão ligado). Mudar o volume toca `botao` como amostra.
5. Testes, playtest e modo headless rodam sem erro de áudio.

### Testes exigidos (≥ 11)
- A tabela `kind → som` cobre todo `kind` da RULES §8 que faz barulho e só cita ids que
  existem em `assets/audio/sfx/`.
- A tabela de `act` cobre os 13 guardiões de `guardians.gd` (som ou "nenhum" explícito).
- Uma resolução conhecida (ex.: `proto-09`) gera a sequência esperada de ids, na ordem dos
  eventos (espião no lugar do `Sfx`).
- Combo x2 e x3: `combo` toca uma vez por valor novo.
- Mudo, ou volume 0: nenhuma chamada chega ao player.
- Arquivo ausente: `play` não dá erro.
- "Pular animação": só o som do resultado; o invasor derrotado some sem tween.
- Sem pular: o tween do `defeat` termina fora do tabuleiro.
- Varredura: nenhum `AudioStream`, `AudioStreamPlayer` ou `Sfx` nos arquivos de regra listados nas convenções da fase G.
- `volume` e `mudo` salvam e carregam; arquivo antigo usa os padrões.
- Goldens e hash das fases inalterados.

### Pronto quando
- [ ] `GATE: OK`; playtest `all` sem erro de áudio; revisor `APROVADO`
- [ ] Anotar em STATUS se o Marco já ouviu uma cadeia no PC (não bloqueia o gate)

---

## P25 — Dicas no perfil e ponto de anúncio (sem rede)

**Agentes:** `designer-regras` (Opus, seção nova em `docs/PROGRESSAO.md`) → `test-writer`
(Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P22 · **Pré-condição:** escopo de monetização liberado pelo Marco (só o ponto de
entrada; sem rede, sem compra, sem dinheiro real)

### Objetivo
A dica vira a peça central: saldo gravado no perfil, preço claro e um ponto de entrada para
anúncio com recompensa, sem nenhuma rede de anúncio, SDK ou dado enviado.

### Decisões que o designer fecha primeiro (`docs/PROGRESSAO.md`, seção "Dicas")
- Saldo inicial (proposta: 3) e teto (proposta: 99, satura).
- Como ganhar dica (propostas): +1 ao vencer pela primeira vez a última fase de cada
  capítulo; +1 por "anúncio" visto, com limite por dia (data recebida por parâmetro);
  comprar com moedas (proposta: 1 dica = 60 moedas, conferida contra a curva do P17 para não
  travar a evolução de quem não paga).
- O que a dica gasta: a dica atual (casa e direção de 1 guardião). Modo Teste: grátis.
  Desafio do Dia: sem dica (como hoje). A dica que só pede para tirar um guardião não gasta
  (como hoje).
- **Pular fase: só desenho, não implementar.** Custo, se libera a próxima, o que acontece com
  estrelas, recompensas e desbloqueio de capítulo e de guardião, e como a fase pulada aparece
  na lista. Marcar como "desenhado, não implementado".
- Perfil v2 → **v3** com a seção `[dicas]` (`saldo`, `usadas`, `anuncio_data`, `anuncio_qtd`);
  migração silenciosa, e o v2 recebe o saldo inicial. `HINTS_PER_SESSION` sai do `main.gd`.
- **MUDANÇA DE REGRA (interface):** "3 dicas por sessão em memória" vira saldo do perfil.
  Afeta `tests/test_navegacao.gd` (~140–150 e ~280–298) e os testes de versão do perfil
  (`versao` 2 → 3; "versão mais nova" 3 → 4). Registrar em `docs/DECISOES.md`.

### Tarefas
1. `scripts/progress/economy.gd`: funções puras para o custo em moedas, a dica de fim de
   capítulo e `can_watch_ad(profile, date_str)`. Data por parâmetro, sem `Time`.
2. `Profile`: saldo e dicas usadas, `FORMAT_VERSION = 3`, migração v2 → v3.
3. `scripts/ads/ad_provider.gd` (`class_name AdProvider`): `is_available() -> bool` e
   `show_rewarded(on_done: Callable)`. `scripts/ads/fake_ad_provider.gd`: sem rede, sem SDK,
   sem plugin, sem permissão nova no Android; `is_available()` é falso fora do modo debug; no
   debug chama `on_done(true)` na hora.
4. Interface: botão `Dica (N)`. Sem saldo, abre o painel `Sem dicas` com
   `Comprar 1 dica (60 moedas)`, `Ver anúncio: +1 dica` (só se `is_available()`) e `Voltar`.
5. Varredura: nenhum `HTTPRequest`, `HTTPClient`, `StreamPeerTCP`, `JavaClassWrapper` nem
   singleton de anúncio no projeto.

### Testes exigidos (≥ 14)
saldo inicial; gastar dica tira 1 e grava; sem saldo a casa não aparece; Teste não gasta;
Desafio do Dia sem botão de dica; dica que só pede para tirar guardião não gasta; comprar com
moedas suficientes e insuficientes; anúncio falso no debug soma 1; limite diário (mesma data e
data seguinte, por parâmetro); fora do debug o botão de anúncio não aparece; capítulo vencido
dá +1 uma vez só; teto satura; salvar → carregar → igual; migração v2 → v3 (só o saldo muda);
perfil v4 fica somente leitura; varredura sem rede.

### Pronto quando
- [ ] `docs/PROGRESSAO.md` com a seção de dicas e o desenho de "pular fase"; `docs/DECISOES.md` com a MUDANÇA DE REGRA
- [ ] `GATE: OK`; revisor `APROVADO`; nenhuma dependência de rede no projeto

---

## P26 — Modo Infinito

**Agentes:** `solver-engineer` (Opus, gerador e desempenho) → `designer-regras` (Opus, curva e
recompensa em `docs/INFINITO.md`) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet, tela e
perfil) → `/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P25 (perfil v3 → v4)

### Objetivo
Conteúdo que não acaba: 300 fases geradas no computador por semente, com a dificuldade
subindo aos poucos, jogadas em sequência no celular sem gerar nada no aparelho.

### Tarefas
1. `tools/generate_infinite.gd -- <semente> <n>` grava `data/infinite/bloco_<semente>.json`
   no formato das fases do `level_loader` (ids `inf-0001`…). A mesma semente dá o arquivo
   idêntico byte a byte. Reaproveitar o gerador do P18 e o validador.
2. Curva (fixada em `docs/INFINITO.md`): a cada faixa de 25 fases sobe uma coisa: invasores
   (2 → 6), mão (1 → 4), menos folga de `par`, terrenos e invasores especiais na ordem dos
   capítulos (Mata → Rio → Interior). Sempre de 1 a 3 soluções em Poder 1 (regra 10). Mão de
   4 só depois da fase 150. **Sem ET** (pendências 1 e 2 do P22) e sem chefes.
3. **Desempenho.** Mãos de 4 com Mãe-de-Ouro, Mula, Cobra ou Lobisomem já tiveram casos de
   5 a 50 s (STATUS P11, P15, P16 (b)). O solver-engineer mede o tempo de cada fase, descarta
   mãos acima de 5 s no `solve` completo (com a contagem no relatório), registra o teto em
   `docs/DECISOES.md` e anota no STATUS o tempo total de geração. Gera no PC, nunca no celular.
4. Sem repetir mapa + mão dentro do bloco, nem fases da campanha ou do Desafio do Dia (hash).
5. Perfil **v4**: seção `[infinito]` (`semente`, `atual`, `melhor`, estrelas por id),
   migração v3 → v4 silenciosa.
6. Tela `Modo Infinito` (botão na tela inicial): "Infinito · Fase N", jogar a próxima,
   voltar; depois de perder, "Tentar de novo". Dica como na campanha. Recompensa e liberação:
   o designer decide (propostas: 5 moedas por fase nova vencida, sem fragmentos; abre depois
   de vencer o Capítulo 1).
7. `bash tools/godot.sh validate` cobre `data/infinite/`. Se o gate ficar mais de 60 s mais
   lento, criar subcomando próprio e registrar.

### Testes exigidos (≥ 13)
mesma semente 2× = mesmo arquivo; sementes diferentes = blocos diferentes; 300 fases com ids
em sequência; toda fase passa no validador (1 a 3 soluções em Poder 1); curva sem queda (média
de invasores e de mão por faixa de 25); mão de 4 só depois da 150; nenhum ET; sem repetição
no bloco nem com campanha e desafio; `solve` ≤ 5 s numa amostra fixa de 20 fases do bloco;
migração v3 → v4; vencer grava `atual`; fechar e abrir volta na mesma fase; a tela abre e
volta sem erro.

### Pronto quando
- [ ] `data/infinite/` com o bloco de 300; tempo de geração e pior `solve` anotados no STATUS
- [ ] `GATE: OK` (tempo do gate anotado); playtest de 10 fases do bloco; revisor `APROVADO`

---

## P27 — Telemetria local

**Agentes:** `designer-regras` (Opus, lista exata de campos e formato em `docs/TESTE_HUMANO.md`)
→ `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` → `revisor` (Opus) →
`doc-keeper` (Haiku)
**Depende de:** P25

### Objetivo
Medir no aparelho o que o teste com pessoas precisa e exportar em texto. Sem rede e sem
dado pessoal.

### Tarefas
1. `scripts/ui/telemetry.gd` (interface, não regra) grava em `user://telemetria.cfg`, arquivo
   separado do perfil (apagar a telemetria não mexe no progresso). Campos: número da sessão
   e data (AAAA-MM-DD); segundos até o primeiro RESOLVER da sessão; por fase: id, tentativas,
   derrotas, vitória, melhores estrelas, segundos na fase, dicas usadas; se voltou a uma fase
   vencida e subiu estrelas; total de dicas. Tempo pelo relógio só na interface, com relógio
   injetável para teste.
2. Ganchos: abrir fase, RESOLVER, resultado, dica (P25), "Tentar de novo", sair da fase.
   Desafio do Dia e Modo Infinito entram com o id próprio (`2027-…`, `inf-…`).
3. Ajustes: `Registrar dados do teste: ligado/desligado` (padrão ligado; nada sai do
   aparelho), `Exportar dados do teste` (copia o texto com `DisplayServer.clipboard_set` e
   mostra na tela) e `Apagar dados do teste` (com confirmação).
4. Formato do texto exportado fixo (o designer define), cobrindo a tabela "O que anotar de
   cada pessoa" do plano: tempo até o primeiro Resolver, onde travou (fase com mais derrotas),
   fases jogadas, repetiu por estrelas, dicas usadas.
5. Proibido: nome, e-mail, `OS.get_unique_id`, modelo do aparelho, localização e qualquer rede.

### Testes exigidos (≥ 11)
tempo até o primeiro RESOLVER gravado uma vez por sessão (relógio falso); derrotas somam por
fase; vitória e estrelas; repetição por estrelas detectada; dica soma; desligado não grava;
apagar zera e não mexe no perfil; texto exportado exato (snapshot com relógio falso); arquivo
corrompido recomeça sem travar; Desafio e Infinito com ids próprios; varredura sem
`OS.get_unique_id` e sem rede.

### Acréscimo 2026-12-09 (PLANO_EVOLUCAO, Etapa 1; entra na Fase H)
O P27 é o item 1 da Etapa 1 do `docs/PLANO_EVOLUCAO.md`. Além dos campos acima:
1. **Invasores que sobraram em cada derrota**: por tentativa perdida, a lista de invasores de
   pé ao fim da resolução (tipo e vida que sobrou), em ordem de leitura (y, depois x), tirada
   do estado final de `Rules.resolve` (não de animação).
2. **"Pular animação"**: por fase, quantas resoluções foram feitas com "Pular animação" ligado.
3. O texto exportado cobre a tabela de medidas da Etapa 1 do plano (tempo até o 1º RESOLVER,
   onde travou, repetiu por estrelas, dicas) e os dois campos novos. "A tabela do plano" no
   Pronto quando passa a ser essa.
4. Testes: mais 2 (sobreviventes de uma derrota conhecida, na ordem certa; contagem de "Pular
   animação"), total ≥ 13.
5. Se travar 2 vezes no mesmo erro: `docs/BLOQUEIOS.md`, `[!]`, e a rodada 1 acontece com
   gravação de tela (o P32 não espera).

### Pronto quando
- [x] Texto exportado cobre a tabela do plano; `docs/TESTE_HUMANO.md` explica como exportar
- [x] Os 2 campos do acréscimo de 2026-12-09 gravados, exportados e testados
- [x] `GATE: OK`; revisor `APROVADO`

---

## P28 — Clareza

**Agentes:** `designer-regras` (Opus, cartões e regra da chave de estrelas) → `solver-engineer`
(Opus, só o pool de 9 guardiões do Desafio e do Infinito) → `test-writer` (Sonnet) →
`dev-gdscript` (Sonnet) → `/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) →
`doc-keeper` (Haiku)
**Depende de:** P23, P26

### Objetivo
Cada guardião se explica numa frase; estrelas podem virar chave de capítulo; dá para gerar
uma versão de lançamento com 2 capítulos e 9 guardiões.

### Tarefas
1. **Cartão de uma frase.** O designer escreve em `docs/CARTOES.md` uma frase por guardião
   (13; até 70 caracteres; começa pelo nome; ex.: "Caramelo: late em linha reta e empurra
   todo mundo 1 casa."), conferida contra a RULES. Se a regra não cabe numa frase, ele
   anota a simplificação sugerida, sem mudar regra agora. O dev copia para
   `data/cartoes.json` (texto de interface, fora de `scripts/data/`). O cartão aparece ao
   selecionar o guardião na mão, ao tocar num guardião posicionado (sem mudar o que o toque
   já faz) e na tela Guardiões.
2. **Estrelas como chave.** Número mínimo de estrelas do capítulo anterior para abrir cada
   capítulo, configurável em dados (ex.: `data/capitulos.json`). **Padrão 0 = progressão de
   hoje**, até decisão do Marco depois do teste com pessoas. O designer escreve a regra em
   `docs/PROGRESSAO.md`: o capítulo abre ao vencer a última fase do anterior **e** ter o
   mínimo de estrelas; capítulo já aberto no perfil nunca tranca de novo; a tela de
   capítulos mostra `★ 12/40 para abrir`.
3. **Opção de build `launch_chapters`.** Configuração `caramelo/launch_chapters` (bool,
   padrão falso) em `project.godot`, ligada também pela feature tag `lancamento` da
   exportação, lida num lugar só. Ligada:
   - cap3 e o ET somem dos capítulos, da lista de fases e do playtest `all`; o sandbox
     continua só no debug;
   - Mula, Lobisomem e Mãe-de-Ouro somem da tela Guardiões, dos desbloqueios e das mensagens
     de recompensa (vencer o cap2 não promete nada do Interior);
   - Desafio do Dia e Modo Infinito usam só os 9 guardiões (Caramelo, Saci, Iara, Curupira,
     Batatão, Boitatá, Cobra, Boto, Galafuz) e os terrenos e invasores dos caps. 0–2. Hoje a
     mão do Desafio é sorteada entre os 12, então o solver-engineer gera um arquivo à parte
     com esse grupo (ex.: `data/daily/<ano>_lancamento.json` e
     `data/infinite/bloco_<semente>_lancamento.json`). O build normal não muda.

### Testes exigidos (≥ 13)
13 cartões, todos até 70 caracteres e começando pelo nome; selecionar na mão mostra o cartão;
tocar num guardião posicionado mostra o cartão sem mudar casa nem direção; mínimo 0 dá a
mesma sequência liberada de hoje (regressão); com mínimo 10, vencer a última fase sem 10★ não
abre e com 10★ abre; capítulo já aberto continua aberto se o mínimo subir; `launch_chapters`
falso = tudo igual; ligado: cap3 e ET somem de capítulos, Guardiões, desbloqueios e playtest;
Desafio e Infinito do lançamento só com os 9 guardiões; arquivos do lançamento passam no
validador; vencer o cap2 com a opção ligada não anuncia guardião do Interior.

### Pronto quando
- [ ] `docs/CARTOES.md` e a regra da chave em `docs/PROGRESSAO.md` escritos pelo designer
- [ ] `GATE: OK`; playtest `all` com `launch_chapters` desligado e ligado; revisor `APROVADO`

---

## P29 — Integração da arte e do som na interface

**Agentes:** `diretor-arte` (Sonnet, confere o kit e as capturas) → `test-writer` (Sonnet) →
`dev-gdscript` (Sonnet) → `/gate-validacao` → `qa-runner` (Haiku, capturas nos dois modos) →
`revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P24, P28 · kit de interface gerado e aprovado pelo `/gerar-arte` (onda 2 do
`docs/MIGRACAO_ARTE.md`, fora da fila) · **Pré-condição:** escopo de arte na interface liberado

### Objetivo
Tela inicial e interface no estilo v3, sem tocar no tabuleiro, com volta automática para a
interface atual se faltar arte.

### Tarefas
1. **Tela inicial nova**, usando `art/referencias/Menu inicial de login.png` **só como
   layout** (sem campos de login: não há conta, ver P30): logo, `Jogar`, `Desafio do Dia`,
   `Modo Infinito`, `Guardiões`, `Configurações`, `Sobre o jogo`, `Sair`.
   - `Configurações` abre a tela hoje chamada Ajustes. Um nome só no jogo (proposta:
     "Configurações" no botão e no título); atualizar o teste de navegação sem afrouxar.
   - `Sobre o jogo`: nome, versão (de `project.godot`), créditos provisórios.
   - `Sair`: fecha o jogo; escondido em iOS e web (`OS.has_feature`).
2. **Catálogo de arte** `data/arte.json` + `scripts/ui/art_catalog.gd`, como o P-ARTE de
   `docs/MIGRACAO_ARTE.md` §5.1, mas só com o pacote `ui`: itens `ui_*` e `icone_*` do
   `art/manifesto.json`, o fundo do menu e a moldura. **Pacote inteiro ou nada:** se faltar
   um arquivo do pacote, a interface inteira volta à atual (MIGRACAO §5: nunca misturar estilos).
3. `scripts/ui/ui_kit.gd`: `StyleBoxTexture` 9-slice para botões (primário, pressionado,
   secundário, perigo, redondo), painel, barra da mão, slot, selo de ordem, estrelas e
   cadeado; ícones nos botões (dica, configurações, som, música, voltar, fechar,
   compartilhar, calendário, check, tentar de novo, velocidade). `icone_video_anuncio` só
   aparece se o P25 mostrar o botão de anúncio; `icone_loja` não é usado (loja fora do escopo).
   O ícone de som da tela inicial liga e desliga o mudo do P24.
4. Ícone do app: `icone_app_v3` (variação escolhida pelo Marco) em `project.godot`
   (`application/config/icon`). Sem escolha registrada, fica o ícone atual.
5. Ajuste `Arte: ligada/desligada` (padrão ligada quando o pacote está completo).
6. Tabuleiro (tiles, personagens, efeitos) fica **fora** deste prompt: entra pelo P-ARTE,
   capítulo a capítulo.

### Testes exigidos (≥ 11)
catálogo válido (todo arquivo existe; ids batem com o manifesto); um arquivo do pacote
faltando = interface atual inteira; arte desligada = mesmas telas de hoje; tela inicial com os
8 botões na ordem; `Sair` escondido com feature iOS ou web; `Sobre o jogo` mostra a versão;
navegação abre e volta de cada tela nos dois modos; botões com textura com alvo ≥ 72 px;
ícone do app definido e o arquivo existe; `icone_loja` não referenciado; ícone de som alterna o mudo.

### Pronto quando
- [ ] `GATE: OK`; playtest `all` em 720×1280 e 1080×2400 com arte ligada e desligada
- [ ] `diretor-arte` aprova as capturas (contraste do texto ≥ 4,5:1); revisor `APROVADO`

---

## P30 — Conta de verdade (só design, sem código)

**Agentes:** `designer-regras` (Opus) → `revisor` (Opus, leitura) → `doc-keeper` (Haiku)
**Depende de:** P25, P27

### Objetivo
Decidir como seria uma conta com progresso na nuvem, antes de qualquer código. Não implementar.

### Tarefas
1. Escrever `docs/CONTA.md`:
   - provedores (comparar ao menos 3, como Firebase Auth, Supabase Auth e Google Play Games /
     Game Center): custo, suporte no Godot 4.7, funcionamento offline, dados que coletam;
   - e-mail e senha × login social × jogar sem conta (padrão);
   - nuvem do progresso: o que sobe (perfil sem a telemetria), como resolver conflito entre
     dois aparelhos (nunca perder estrela, moeda ou desbloqueio), migração do perfil local;
   - **offline-first:** o jogo funciona 100% sem rede e sincroniza quando houver;
   - LGPD e ECA Digital: idade, consentimento dos responsáveis, mínimo de dados, apagar
     conta e dados, publicidade para menores (ligação com o `AdProvider` do P25);
   - recomendação em uma linha.
2. Perguntas em aberto para o Marco e para o advogado em `docs/BLOQUEIOS.md`, numa seção
   "Conta — perguntas em aberto" (NÃO bloqueante do gate). Decisões provisórias em `docs/DECISOES.md`.
3. Nada de SDK, chave, conta criada em serviço externo ou arquivo fora de `docs/`.

### Casos que o desenho precisa responder (≥ 8)
30 dias sem rede; troca de celular; dois aparelhos com progresso diferente; jogador menor de
16 anos; pedido para apagar a conta; perfil antigo sem conta; primeiro uso sem rede; provedor
fora do ar.

### Pronto quando
- [ ] `docs/CONTA.md` com recomendação e plano offline-first; perguntas em `docs/BLOQUEIOS.md`
- [ ] Nenhum arquivo fora de `docs/` alterado; revisor `APROVADO`

---

## P31 — Rebalancear o Capítulo 1 → absorvido pelo P35 (não executar)

**Situação (2026-12-09):** substituído. O `docs/PLANO_EVOLUCAO.md` (D5; Etapa 0, item 5) junta
este prompt ao lote A do Capítulo 1, no **P35**, para não haver dois planos para c1-12 e c1-15.
O STATUS marca `[-]` e o orquestrador não o executa. O texto original fica abaixo como histórico.

O que passou para o P35:
- "mão de 1 ou 2 em c1-01 a c1-15" e "menos de 60 s por fase" viram **hipóteses a conferir com
  os dados da rodada 1**, não exigência automática: com mão ≤ 2 e só Caramelo, Saci, Batatão e
  Curupira, o Tratorzão (vida 3, firme) não cai (PLANO §5.2, c1-12);
- c1-09 (mão 3 na fase 9) fica em observação e só muda se a rodada 1 mostrar trava em 2+ pessoas;
- continuam valendo: ids e nomes mantidos; no máximo uma ideia nova a cada 5 fases, sempre numa
  fase-tutorial; capítulo com 20 fases; `cap1.md`, `meta`, `hint_examples` e DECISOES; o que os
  dados pedirem em outros capítulos só é anotado no STATUS.

### Histórico — texto original (2026-12-06, não executar)

**Agentes:** `level-designer` (Sonnet) → `solver-engineer` (Opus, só se o gerador ou a margem
travar) → `/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P27 · teste com pessoas feito (fora da fila), com os dados exportados

#### Objetivo
Fases curtas no começo: meta de menos de 60 s por fase e mão de 1 ou 2 guardiões nas
primeiras 15 fases do Capítulo 1 (c1-01 a c1-15). Hoje c1-09, c1-12 e c1-15 têm mão de 3.

#### Tarefas
1. Refazer c1-09, c1-12 e c1-15 com mão de 1 ou 2, e as fases que a telemetria do teste
   apontar (mais derrotas ou mais de 60 s), mantendo ids e nomes.
2. Manter a ordem das ideias do capítulo: no máximo uma ideia nova a cada 5 fases, sempre
   numa fase-tutorial só com aquele guardião. Os desafios de mão 3 que saírem vão para c1-16
   a c1-20; o capítulo continua com 20 fases.
3. Atualizar `docs/capitulos/cap1.md`, regenerar `meta` e `data/hint_examples.json`, e
   registrar em `docs/DECISOES.md` as fases trocadas e o hash novo (estrelas já gravadas no
   perfil continuam, porque os ids não mudam).
4. Se os dados do teste pedirem o mesmo nos caps. 0 e 2, só anotar no STATUS (prompt à parte).

#### Testes exigidos
- `bash tools/godot.sh validate`: todas as fases passam (1 a 3 soluções em Poder 1, margem, regra 10.6).
- Teste novo: c1-01 a c1-15 com mão ≤ 2 e `par` ≤ mão.
- Requisitos de cada fase-tutorial do `cap1.md` continuam valendo.
- `data/hint_examples.json` cobre todas as fases.
- Playtest `cap1` 20/20; goldens do cap0 inalterados.

#### Pronto quando (histórico)
- `GATE: OK`; playtest `cap1` 20/20; DECISOES com as fases trocadas; revisor `APROVADO`

---

# Fase H — Evolução do gameplay (P32–P41)

Origem: `docs/PLANO_EVOLUCAO.md`, **aprovado pelo Marco em 2026-12-09** com D1–D11 da §11
(registro em `docs/DECISOES.md`). Norte: jogo divertido e desafiador, Caramelo protagonista.

**Ordem recomendada (D3):**
P27 → P32 → P32b → { R1 ∥ P34 ∥ P33 } → OK-P33 → { P33b ∥ P35 } → P36 → P37 → A1 → P38 → R2
→ P39 → OK-P39 → P39b → (P40, P41 bloqueados).
Leitura: a Etapa 1 (telemetria, `audit`, rodada 1) corre em paralelo com o lote A do Cap. 2; o
lote do Cap. 1 espera os dados da rodada 1.

**Paradas do Marco (fora da fila).** O orquestrador nunca executa nem marca estas linhas; só o
Marco troca `[ ]` por `[x]` no STATUS. Prompt que depende delas fica parado.

| Id | O que o Marco faz | Libera |
| --- | --- | --- |
| R1 | Rodada 1 do teste humano: 4 pessoas, roteiro do P32, telemetria exportada, relatório | P35 |
| OK-P33 | Aprova (ou corrige) o **texto exato** da RULES do Caramelo na mão (MUDANÇA DE REGRA) | P33b |
| A1 | Sessão de escuta dos 12 sons; sons novos, música e ambientes gerados na ElevenLabs e aprovados | P38 |
| R2 | Rodada 2 do teste (portão para ampliar escopo) | P39, P40, P41 |
| OK-P39 | Aprova a especificação do banco e o resultado do protótipo de papel | P39b |
| OK-E6 | Aprova os chefes (CHEFES.md + D6) | P40 |
| OK-E7 | Dá a ordem de expansão | P41 |

Convenções da Fase H:
- Valem as da Fase G (nada de som, relógio, telemetria ou rede nos arquivos de regra; mudança só
  visual ou sonora não altera `Rules.resolve`, goldens nem hash das fases).
- `docs/RULES.md` só muda no P33b (texto do OK-P33) e no P39b (texto do OK-P39). Nenhum outro
  prompt desta fase muda regra.
- Fases refeitas mantêm `id` e nome quando der; cada troca vai para DECISOES com o hash novo.
  Fases marcadas "manter" na PLANO §5.1 não mudam.
- Arte e som **nunca** são gerados pela fila (`executar-fila`): arte só pelo `/gerar-arte`, no
  estilo da regra Ghibli do `docs/ESTILO_ARTE.md`; som só pela ElevenLabs, na parada A1.
- Fora do escopo desta fase: personagem novo jogável (ET na campanha, Cuca, Caipora, Boi-bumbá,
  Negrinho do Pastoreio), mudança de habilidade (R5, R6), ordem de ação escolhida (D10), novo
  deslocador (D8), monetização nova. A proposta da Cuca (`docs/PROPOSTA_CUCA.md`) segue por fora
  e só vira prompt dentro do P41.
- Lote B (p08, p10, c2-07, c3-03) não está na fila: entra depois da R2, se os dados pedirem.

---

## P32 — Etapa 1: comando `audit` e roteiro do teste humano

**Agentes:** `qa-runner` (Haiku, fecha a Etapa 0) → `designer-regras` (Opus, definições das
métricas e roteiro) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet, comando `audit`) →
`/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P27

### Objetivo
Medir as fases com uma ferramenta reproduzível e preparar o teste com 8 pessoas em duas
rodadas. Nenhuma regra, fase ou tela de jogo muda.

### Tarefas
1. **Fechar a Etapa 0** (`qa-runner`): com o trabalho de arte em andamento (branch
   `arte-elenco2`) já integrado no `main` ou guardado, rodar `bash tools/check_all.sh` no `main`
   (`GATE: OK`, nº de testes no STATUS) e conferir no código a PLANO §1.1, item "efeitos de arte"
   (ligados ou "aguardando aprovação"; voo do derrotado; pulo de vitória). Só anotar no STATUS.
2. **Definições** (`designer-regras`, arquivo novo `docs/AUDITORIA.md`): definição exata e
   determinística de cada métrica do `audit` (posicionamentos, soluções, chute, gulosa, "soma" =
   nenhuma ação muda o que a outra faz) e da coluna nova **"o empurrão do Caramelo muda o
   resultado de outro guardião"** (como comparar, com quais eventos, empate por ordem de
   leitura). Avisos, nunca reprovação, com os limites do plano (soma fora de rápida declarada;
   chute ≥ 1 %).
3. **Comando `audit`** (`dev-gdscript`): portar `reports/auditoria/metricas.gd` e `equipes.gd`
   para `tools/audit_levels.gd`; `bash tools/godot.sh audit [filtro]`; saída em
   `reports/auditoria/` (CSV + resumo); mesma entrada = mesmo arquivo byte a byte; sai com 0
   salvo erro de leitura. **Fora do gate.** Criar `reports/.gdignore` (hoje o Godot importa os
   CSV de `reports/auditoria/` como tradução) e apagar os `*.translation` e `*.csv.import`
   gerados ali.
4. **Roteiro novo** (`designer-regras`) em `docs/TESTE_HUMANO.md`, com o roteiro de 5 pessoas
   movido para "Histórico": texto da PLANO §6, Etapa 1, item 3 (8 pessoas em 2 rodadas de 4,
   perfis, preparação com perfil zerado começando em c1-01 depois do P32b, fala única,
   intervenção, "pode parar" aos 15 min, perguntas finais, tabela de metas), tabela de anotação
   (pessoa, rodada, perfil, intervenções, respostas) e como exportar a telemetria (P27).
5. `reports/auditoria/` regenerado pelo comando novo; diferenças com o relatório de hoje
   explicadas no STATUS.

### Testes exigidos (≥ 8)
`audit` 2× = saída idêntica; c1-12 sai como "soma" e p09 e c1-14 não; coluna do empurrão: p07 =
sim e c1-12 = não; contagem de soluções do `audit` = `meta.solutions_nv1` nas 70 fases;
`tools/check_all.sh` não chama o `audit`; `reports/.gdignore` existe; goldens e hash das fases
inalterados; filtro por capítulo só lista as fases dele.

### Não fazer
- Não mexer em fase, RULES, solucionador, validador nem telas.
- O `audit` não reprova nada e não entra no gate.
- Não marcar R1: quem anota a rodada é o Marco.

### Pronto quando
- [ ] `bash tools/godot.sh audit` reproduz `reports/auditoria` (diferenças explicadas)
- [ ] `docs/AUDITORIA.md` e `docs/TESTE_HUMANO.md` (8 pessoas, metas, exportação) escritos
- [ ] Etapa 0 anotada no STATUS (gate do `main`, nº de testes, efeitos)
- [ ] `GATE: OK`; revisor `APROVADO`

---

## P32b — Protótipo vira "Treino" (D4)

**Agentes:** `designer-regras` (Opus, seção "Treino" em `docs/PROGRESSAO.md`) → `test-writer`
(Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` → `qa-runner` (Haiku, playtest com
capturas) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P32

### Objetivo
Quem abre o jogo começa em c1-01. As 10 fases do Protótipo ficam iguais, num "Treino"
opcional fora do caminho principal. Nenhuma regra de resolução muda.

### Decisões que o designer fecha primeiro (`docs/PROGRESSAO.md`, seção "Treino")
- Onde fica o botão e se o Treino começa aberto (proposta: aberto, na tela de capítulos, depois
  dos capítulos).
- O que o Treino dá: estrelas, moedas, fragmentos e a dica de última fase (hoje o Protótipo
  conta como capítulo, PROGRESSAO §"Dicas"); quem ensina e desbloqueia **Saci e Iara**, que hoje
  vêm do Protótipo (PROGRESSAO, tabela de desbloqueio, capítulo 0).
- Cap. 1 aberto num perfil novo; Desafio do Dia, Infinito e chave de estrelas sem mudança de
  efeito.
- Perfis antigos: quem venceu ou está no meio do Protótipo não perde estrela, moeda nem
  desbloqueio; migração silenciosa se precisar.
- Build de lançamento (`launch_chapters`): o Treino entra ou não.
- Nome: "Treino" (Protótipo) e "Monte a equipe" (P39) não podem se confundir; fixar os dois
  nomes agora.
- **MUDANÇA DE REGRA (progressão/interface)** em DECISOES, com os testes afetados
  (`test_capitulos`, `test_navegacao`, progressão, playtest `all`).

### Tarefas
1. Menu e carregador: perfil novo começa em c1-01; Protótipo aparece como Treino.
2. Desbloqueios e recompensas conforme a seção nova; migração do perfil, se houver.
3. `docs/TESTE_HUMANO.md`: preparação começa em c1-01.

### Testes exigidos (≥ 8)
perfil novo oferece c1-01 primeiro; Treino abre e joga p01–p10; perfil antigo com o Protótipo
vencido mantém tudo; perfil antigo no meio do Protótipo mantém tudo; Saci e Iara desbloqueados
como a seção nova manda; Desafio do Dia e Infinito abrem como antes; `launch_chapters` ligado e
desligado; goldens e hash do cap0 inalterados.

### Não fazer
Não alterar nem apagar fase do Protótipo; não refazer p08/p10 (lote B); não mexer em
`scripts/rules*.gd`; não criar o "Monte a equipe" (P39).

### Pronto quando
- [ ] Seção "Treino" em `docs/PROGRESSAO.md`; MUDANÇA DE REGRA em `docs/DECISOES.md`
- [ ] `GATE: OK`; playtest `all` com `launch_chapters` desligado e ligado, 0 falhas; capturas da tela de capítulos; revisor `APROVADO`

---

## P33 — Caramelo na mão: especificação (D1, D2, D11; só design, sem código)

**Agentes:** `designer-regras` (Opus) → `solver-engineer` (Opus, medições em cópias) →
`revisor` (Opus, leitura) → `doc-keeper` (Haiku)
**Depende de:** P32 · **Parada depois:** OK-P33 (o Marco aprova o texto exato antes do P33b)

### Objetivo
Escrever o texto exato que vai para a RULES para "Caramelo sempre na equipe da campanha,
posicionar opcional", com a exceção dos tutoriais solo e as estrelas do D11, e medir o impacto
antes de qualquer código.

### Tarefas
1. `docs/PROPOSTA_CARAMELO_NA_MAO.md`, com "MUDANÇA DE REGRA:" no topo (testes e fases afetados):
   - texto exato das seções da RULES que mudam (2, 7, 9, 10), com a versão nova; sem trava no
     RESOLVER;
   - como a fase declara isso (se `hand` sempre inclui `caramelo`; se o JSON ganha campo; `par` =
     menor equipe vencedora, que pode não usar o Caramelo);
   - exceção D2: tutoriais solo (mão de 1, Caramelo só na arte), com a lista de fases;
   - **âncora** para tutoriais em dupla e fases com guardião da lição: nenhuma solução de tamanho
     `par` em Poder 1 vence sem o guardião da lição (leitura estrita do Infinito, DECISOES
     2026-12-07);
   - 10.2, 10.3 e 10.4 com o Caramelo a mais (o que fazer se a contagem passar de 6);
   - D11: usar o Caramelo sem precisar dá ★★; texto da tela de resultado;
   - Treino (Protótipo), Desafio do Dia, Infinito e sandbox: dentro ou fora, com motivo;
   - **tabela das 70 fases**, uma linha cada: tutorial solo / Caramelo já necessário / lote A
     (P34, P35) / ganha Caramelo a mais agora / adiada, com motivo. Para as 11 sem Caramelo fora
     do lote A (c2-15, c2-17, c3-03, c3-04, c3-11, c3-13, c3-14, c3-16, c3-17, c3-19, c3-20),
     seguir a PLANO §1.5: não pôr nas 11 de uma vez sem medição;
   - ≥ 8 casos de teste em ASCII (formato do designer).
2. `solver-engineer`: em cópias fora de `data/levels/`, medir nas fases que ganham Caramelo a
   mais: soluções em Poder 1 e 2, `par`, âncora e pior tempo de `solve` (mão 4 → 5, meta < 5 s).
   Resultado na proposta.
3. Resumo para o Marco no relatório do prompt: o texto a aprovar, as fases que mudam e onde ★★
   passa a aparecer. STATUS: OK-P33 pendente.

### Não fazer
Não mudar `docs/RULES.md`, código, testes nem fases; não tocar em `docs/PROPOSTA_CUCA.md`; não
propor trava no RESOLVER nem mudança de habilidade.

### Pronto quando
- [ ] Proposta com texto exato, tabela das 70, casos de teste e medições
- [ ] Revisor `APROVADO` (leitura); STATUS com OK-P33 pendente

---

## P33b — Caramelo na mão: implementação

**Agentes:** `designer-regras` (Opus, copia para a RULES o texto aprovado) → `test-writer`
(Sonnet) → `solver-engineer` (Opus, validador: âncora e regras 10) → `dev-gdscript` (Sonnet,
carregador e tela de resultado, se a proposta pedir) → `level-designer` (Sonnet, mãos e `par`
das fases da tabela) → `/gate-validacao` → `qa-runner` (Haiku, playtest) → `revisor` (Opus) →
`doc-keeper` (Haiku)
**Depende de:** P33, OK-P33, P34

### Objetivo
Pôr em vigor a regra aprovada no OK-P33 e revalidar as 70 fases.

### Tarefas
1. RULES com o texto **idêntico** ao aprovado (qualquer diferença volta ao Marco) e versão nova.
2. Testes a partir dos casos da proposta.
3. Validador: âncora dos tutoriais e regras 10 como na RULES nova.
4. Fases: só as que a tabela manda; ids e nomes mantidos; `meta`, `hint_examples`,
   `docs/capitulos/*.md`; DECISOES com as fases e o hash novo.
5. Revalidar as 70 com `validate` completo (inclui o `infinite --check`) e `audit` sem regressão
   na coluna do empurrão.
6. Interface: ★★ e "Dá para vencer com N guardiões" quando o Caramelo foi usado sem precisar.

### Testes exigidos (≥ 10)
os casos da proposta; tutorial solo continua com mão de 1; âncora reprova uma fase falsa em que o
Caramelo vence no lugar do guardião da lição; ★★ ao usar o Caramelo a mais e ★★★ sem ele;
goldens do cap0 iguais (ou mudança registrada em DECISOES).

### Não fazer
Nada de trava no RESOLVER; não pôr o Caramelo nas fases que a tabela adiou; não mudar Desafio
do Dia nem Infinito além do que a proposta aprovada diz; não mudar habilidade.

### Pronto quando
- [ ] RULES = texto aprovado; `validate` completo e playtest `all` com 0 falhas
- [ ] DECISOES com as fases mudadas; `GATE: OK`; revisor `APROVADO`

---

## P34 — Lote A do Capítulo 2 (c2-05, c2-10, c2-03, c2-09, c2-18, c2-20)

**Agentes:** `level-designer` (Sonnet) → `solver-engineer` (Opus, só se gerador, margem ou tempo
travar) → `/gate-validacao` → `qa-runner` (Haiku, playtest `cap2` com capturas) → `revisor`
(Opus) → `doc-keeper` (Haiku)
**Depende de:** P32 (comando `audit`)

### Objetivo
As 6 fases fracas do Rio ganham o Caramelo como peça que muda o resultado de outro guardião
(D1, D5). Direções na PLANO §5.2.

### Tarefas
1. Refazer nesta ordem, seguindo a PLANO §5.2: c2-05 (latido joga o Garimpeiro no rio limpo e ele
   suja a casa), c2-10 (o empurrão escolhe quem o Boto encanta), c2-03 (o jogador escolhe quem o
   latido joga na lagoa), c2-09 (isca isolada tirada pelo latido), c2-18 (o puxão põe alguém
   colado no encantado; baixar `margin_cap`), c2-20 (prova final do lançamento: Caramelo + 3, duas
   cadeias, empurra→rio→afoga e puxa→Galafuz).
2. Cada fase: Caramelo na mão e necessário (`par` = mão, regra de hoje); sem "soma" no `audit`;
   coluna do empurrão = sim; chute < 1 %; 1 a 6 soluções em Poder 1 (10.3); margem 10.4; dica
   que diz a verdade.
3. Ids e nomes mantidos quando der (nome trocado só se mentir sobre a fase, registrado);
   `docs/capitulos/cap2.md`, `meta`, `hint_examples`, DECISOES (fase, o que mudou, hash novo).
4. `validate` completo (inclui o `infinite --check`, que compara com a campanha).

### Testes exigidos
`validate` em todas; `audit` sem soma nas 6 e empurrão = sim; requisitos das fases-tutorial do
`cap2.md` intactos; `hint_examples` cobre todas; playtest `cap2` 20/20 e `all` com
`launch_chapters` ligado, 0 falhas; goldens do cap0 inalterados.

### Não fazer
Não mexer nas fases "manter" nem em c2-07 (lote B); não usar a regra do P33 (Caramelo a mais,
★★): aqui ele é necessário; sem Draga (chefes bloqueados); nada em RULES nem em código de regra.

### Pronto quando
- [ ] 6 fases com `validate` e `audit` ok; `cap2.md` e DECISOES atualizados
- [ ] `GATE: OK`; playtest sem falhas; revisor `APROVADO`

---

## P35 — Lote A do Capítulo 1 (c1-12, c1-15, c1-17, c1-20), com os dados da rodada 1

**Agentes:** `level-designer` (Sonnet) → `solver-engineer` (Opus, só se travar) →
`/gate-validacao` → `qa-runner` (Haiku, playtest `cap1`) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P32, R1 · **Absorve:** P31

### Objetivo
As 4 fases fracas da Mata viram cadeias em que o empurrão muda o resultado de outro, na ordem
que os dados da rodada 1 indicarem.

### Tarefas
1. Ler o relatório da R1 (problemas em 2+ pessoas e telemetria): ordenar o lote; fase em que 2+
   pessoas travaram entra no lote (registrar em DECISOES).
2. c1-12: Tratorzão como **parede** (empurrar outro contra ele, Bateu). Fazer a conta da PLANO
   §5.2 e escolher: trator só depois do Boitatá (c1-13) ou c1-12 sem trator; registrar.
3. c1-15 (um latido fere o trator e joga o grileiro contra ele; o Boitatá fecha), c1-17 (o
   empurrão põe alguém no caminho da bola depois do ricochete; senão renomear), c1-20 (duas
   cadeias que se cruzam).
4. Herdado do P31: mão ≤ 2 em c1-01–c1-15 e < 60 s por fase só onde a R1 mostrar trava ou
   tempo alto; c1-09 só muda com trava em 2+ pessoas; no máximo uma ideia nova a cada 5 fases,
   sempre em tutorial; capítulo com 20 fases.
5. Mesmos critérios do P34 (sem soma, empurrão = sim, chute < 1 %, 10.3, 10.4, dica verdadeira),
   ids e nomes, `cap1.md`, `meta`, `hint_examples`, DECISOES. O que os dados pedirem fora do
   Cap. 1 só vai para o STATUS.

### Testes exigidos
`validate` completo; `audit` sem soma nas fases do lote; requisitos das fases-tutorial do
`cap1.md` intactos; `hint_examples` cobre todas; playtest `cap1` 20/20 e `all` 0 falhas; goldens
do cap0 inalterados.

### Não fazer
Não mexer em fase "manter" sem dado da R1; não refazer p08/p10; sem Rei (chefes bloqueados);
nada em RULES nem em código de regra.

### Pronto quando
- [ ] Fases do lote com `validate` e `audit` ok; `cap1.md` e DECISOES atualizados
- [ ] `GATE: OK`; playtest sem falhas; revisor `APROVADO`

---

## P36 — Etapa 3: clareza da derrota (só interface)

**Agentes:** `designer-regras` (Opus, textos exatos e definição de "Cadeia!" em
`docs/CARTOES.md`, seção nova) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) →
`/gate-validacao` → `qa-runner` (Haiku, capturas) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P34

### Objetivo
Quem perde entende quem sobrou, quanto faltou e o que pode mudar. Nenhuma regra muda.

### Tarefas
1. Derrota: sobreviventes piscam com a vida que sobrou; título "Faltou derrubar: <invasor> (N de
   vida)"; linha "Faltou N de vida no total"; texto sem "ordem do combo" ("Mude onde os
   guardiões ficam").
2. Diagnóstico por sobrevivente, tirado dos eventos: "ninguém acertou" ou "levou 1 de 2".
3. Botão "Ver passo a passo": a mesma lista de eventos, um por toque, com a seta do movimento.
4. Guardião da vez destacado durante a resolução (1-2-3).
5. COMBO honesto: "Cadeia!" só para dano em invasor já movido, puxado ou solto nesta resolução,
   ou dano de ambiente; o "Combo: N golpes" do resultado não muda (o Desafio do Dia usa).
6. Poder: aviso **antes** do RESOLVER quando algum posicionado está evoluído ("vale no máximo ★").
7. Textos cabem em 720×1280 e 1080×2400 sem corte.

### Testes exigidos (≥ 12)
título e "faltou" numa derrota conhecida; ordem dos sobreviventes (y, depois x); diagnóstico
"ninguém acertou" e "levou 1 de 2"; passo a passo percorre todos os eventos na ordem e não muda
o estado final; "Cadeia!" sim e não em casos conhecidos; "Combo: N golpes" igual ao de antes;
aviso de Poder aparece e some; guardião da vez segue a ordem 3.2; nada do texto antigo "ordem do
combo"; goldens e hash inalterados.

### Não fazer
Não mudar `Rules.resolve`, goldens nem hash; não mostrar a cadeia inteira na prévia (decisão do
P23); sem animação nova (P37) nem som novo (P38).

### Pronto quando
- [ ] Textos em `docs/CARTOES.md`; `GATE: OK`; playtest `all` com capturas em 720×1280 e 1080×2400
- [ ] Revisor `APROVADO`

---

## P37 — Etapa 4a: animações por código

**Agentes:** `diretor-arte` (Sonnet, confere a lista de assinaturas contra o estilo) →
`test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` → `qa-runner` (Haiku,
tempos, capturas e vídeos) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P36

### Objetivo
Cada guardião tem uma assinatura visual feita só com tween, sem perder ritmo.

### Tarefas
1. Assinaturas da PLANO §6, Etapa 4, item 1 (Caramelo avança o peito e a onda segue a linha;
   Saci; Iara; Galafuz; Cobra; Boto; Batatão; Boitatá; Mula; Lobisomem; Mãe-de-Ouro; Curupira),
   ≤ 0,6 s cada em 1×. Os três de fogo ficam distintos entre si.
2. Reação do invasor (item 2): pisca e recua; `firm` treme; escudo estoura; afundar; tonto;
   fumaça; pausa de impacto 60–80 ms só no Bateu.
3. Tetos: vitória ≤ 1,2 s; derrota ≤ 1 s; fase de 4 guardiões ≤ 5 s em 1×; 2× e "Pular
   animação" cortam tudo.
4. FPS medido em celular (sem aparelho: `docs/BLOQUEIOS.md`, não bloqueante).
5. Um vídeo de 30 s por capítulo (Movie Maker do Godot, `--write-movie`) em `reports/p37/` para
   o Marco.

### Testes exigidos (≥ 10)
tabela de assinatura cobre os 12 guardiões da campanha; cada tween ≤ 0,6 s em 1×; tetos de
vitória, derrota e fase de 4; 2× divide os tempos; "Pular" não cria tween; pausa de impacto só
no `bump`; estado final igual ao de `Rules.resolve`; goldens e hash inalterados.

### Não fazer
Nenhuma animação gerada nem arte nova pela fila (modo enxuto, DECISOES 2026-12-06); sem zoom de
câmera; nada de som (P38); não mudar regra.

### Pronto quando
- [ ] Tempos medidos no STATUS; vídeos entregues; `GATE: OK`; revisor `APROVADO`
- [ ] Aprovação dos vídeos pelo Marco anotada no STATUS (não bloqueia o gate; bloqueia a R2)

---

## A1 — Sessão de escuta e geração de som (parada do Marco, fora da fila)

Não é prompt de código. Sessão principal com o Marco, nunca pela fila:
1. Ouvir os 12 sons de `assets/audio/sfx/` em cadeias reais; cada um é aprovado ou trocado.
2. Gerar **só na ElevenLabs**: água (Iara, Galafuz, Cobra), Boto, uivo, moedas, Curupira,
   galope/relincho da Mula, brasa do Boitatá, bola rolando, Bateu, Tonto, escudo, `firm`.
3. Música: 1 tema de menu + 1 loop de jogo. Ambiente (D7): **um loop por capítulo** (Mata,
   Rio, Interior; o Treino usa o da Mata). OGG, loop de 60–90 s.
4. Manifesto com estado "aprovado" e licença de cada faixa em `art/creditos.csv`.

---

## P38 — Etapa 4b: áudio

**Agentes:** `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` →
`qa-runner` (Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P37, A1

### Objetivo
Cada ação tem som próprio, com música e um ambiente por capítulo, sem cansar.

### Tarefas
1. Tabela `kind → som` e `act` por guardião com os sons aprovados no A1 (nada de três guardiões
   no mesmo som de fogo ou de vento).
2. Música no menu, **uma música por capítulo** (Marco, 2026-12-11; Treino usa a da Mata) e ambiente contínuo do capítulo, mais baixos durante a resolução.
3. Volumes separados Música e Efeitos (o `volume` antigo vira Efeitos; arquivo antigo usa os
   padrões); ícone `icone_musica`.
4. "Pular animação" corta os sons da cadeia; arquivo ausente = silêncio sem erro.

### Testes exigidos (≥ 11)
tabela cobre todo `kind` sonoro e os 12 guardiões da campanha só com ids aprovados no manifesto;
sequência de ids numa resolução conhecida; ambiente certo por capítulo (Treino = Mata); um
ambiente por vez; abaixa na resolução e volta; Música 0 não cala Efeitos e vice-versa; migração
do `volume`; mudo cala tudo; arquivo ausente sem erro; varredura sem áudio nos arquivos de regra.

### Não fazer
Não gerar nem baixar som pela fila; não tocar som com estado diferente de "aprovado"; nada de
som em `scripts/rules*.gd`.

### Pronto quando
- [ ] `GATE: OK`; playtest `all` sem erro de áudio; revisor `APROVADO`
- [ ] Marco ouviu uma cadeia por capítulo com música e ambiente (anotado no STATUS)

---

## R2 — Rodada 2 do teste humano (parada do Marco, fora da fila)

Não é prompt de código. 4 pessoas novas, mesmo roteiro do P32, segunda sessão no Cap. 2 (perfil
pronto em c2-01). Relatório contra as metas da Etapa 1. Sem bater as metas, registrar em
DECISOES o plano de correção (voltar às Etapas 2–4) antes de banco e chefes.
**Depende de:** P35, P36, P37 (vídeos aprovados), P38

---

## P39 — Monte a equipe: especificação e protótipo de papel (Etapa 5, só design)

**Agentes:** `designer-regras` (Opus) → `solver-engineer` (Opus, custo do validador por equipe)
→ `revisor` (Opus, leitura) → `doc-keeper` (Haiku)
**Depende de:** R2 · **Parada depois:** OK-P39

### Tarefas
1. `docs/PROPOSTA_BANCO.md` (com "MUDANÇA DE REGRA:" se tocar RULES 2.4, 9, 10): `bank`,
   `picks`; equipe = Caramelo + escolhidos; posicionar o Caramelo opcional (D1); `par` = menor
   equipe vencedora; regras de qualidade da PLANO §6, Etapa 5, item 1; nenhum pago no banco.
2. As 6 fases-piloto descritas (2 da Mata, 3 do Rio, 1 prova), só com o elenco do lançamento.
3. Roteiro do protótipo de papel com 4 pessoas (o Marco conduz) e o resultado dele na proposta.
4. Nome do modo coerente com o "Treino" do P32b.

### Não fazer
Nada de código; banco fora da campanha, do Desafio e do Infinito.

### Pronto quando
- [ ] Proposta com texto exato, 6 fases descritas, custo medido e resultado do papel
- [ ] Revisor `APROVADO`; STATUS com OK-P39 pendente

---

## P39b — Monte a equipe: piloto jogável

**Agentes:** `designer-regras` (Opus, copia o texto aprovado) → `test-writer` (Sonnet) →
`solver-engineer` (Opus, validador por equipe) → `dev-gdscript` (Sonnet, tela de escolha e dica
por equipe) → `level-designer` (Sonnet, 6 fases em `data/levels/piloto_banco/`) →
`/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P39, OK-P39

### Tarefas
PLANO §6, Etapa 5, itens 2–4 e 6: fases-piloto fora da campanha, validador por equipe (cópia da
fase com `hand` = equipe; `rules.gd` não muda), dica por equipe, relatório de equipes vencedoras
e de eventos-chave por equipe. Relatório ao Marco **antes** de qualquer fase da campanha ganhar
banco.

### Não fazer
Banco em fase da campanha, no Desafio ou no Infinito; guardião pago no banco; mudar `rules.gd`.

### Pronto quando
- [ ] 6 fases-piloto com as regras de qualidade; relatório de equipes entregue ao Marco
- [ ] `GATE: OK`; revisor `APROVADO`

---

## P40 — Chefes (Etapa 6) — bloqueado

Bloqueado até aprovação do Marco depois da rodada 2 (OK-E6). Seção a escrever pelo
`designer-regras` quando liberado. Base: `docs/CHEFES.md` e PLANO §6, Etapa 6 (Rei com a
"couraça que quebra", D6; Draga com a condição A4; Coronel junto com o Cap. 3).
**Depende de:** R2, OK-E6

---

## P41 — Expansão (Etapa 7) — bloqueado

Bloqueado até ordem do Marco depois da rodada 2 (OK-E7). Base: PLANO §6, Etapa 7 (Cap. 3 no
lançamento ou atualização; Coronel; modo de escolha livre, com o Caramelo como "essência" e não
obrigatório; coleção de soluções; personagens novos da PLANO §1.8: Cuca paga, a partir de
`docs/PROPOSTA_CUCA.md`; Negrinho do Pastoreio só com as condições do D9; monetização só depois).
**Depende de:** R2, OK-E7
A Cuca (e, depois dela, Caipora e Boi-bumbá) ganhou prompt próprio em 2026-12-18: P64–P66
(Fase N), com a mesma dependência de R2 e OK-E7.

---

# Fase I — Energia, nível do herói e habilidade (P42–P45)

Origem: resposta do Marco ao `docs/PLANO_MONETIZACAO.md` em 2026-12-09 ("implementar energia de
um forma correta e ter nivel que hero vai ganhando e tal, upar habilidade tbm"; DECISOES
2026-12-09: MD6, MD9, nível do herói). Regras em `docs/PROGRESSAO.md` §19 (energia) e §20 (nível,
★ da carta, habilidade), sobre a `docs/PROPOSTA_EVOLUCAO_COLECAO.md` aprovada (etapas C1–C6, que
até hoje não estavam na fila: entram aqui).

**Ordem recomendada:**
P42 (já pode rodar) → … P37 … → P43 → P43b → P43c → P44 → P45.
Leitura: a energia não depende de nada pendente (Infinito, perfil v4 e `AdProvider` falso já
existem). O nível do herói segue o M9 aprovado, confirmado pelo Marco em 2026-12-09: depois da
Etapa 4 (P37), sem passar na frente das fases, da clareza nem do teste humano. O P44 usa o mesmo
componente de carta do banco (P39b), mas não espera por ele. O piloto das Provas do Caramelo
(P45) vem **logo depois da Coleção, sem esperar o banco** (Marco, 2026-12-09); as Provas dos
outros guardiões esperam o relatório do piloto e o banco (M5).

**Paradas do Marco:** nenhuma pendente nesta fase. A OK-P45 (piloto antes do banco) foi dada em
2026-12-09 (DECISOES); o Desafio sem energia também foi confirmado.

Convenções da Fase I:
- Valem as da Fase H. Nada de energia, nível, ★ de carta ou habilidade em `scripts/rules*.gd`,
  `level_loader.gd`, solucionador, gerador ou validador de fases; goldens, as 70 fases e o hash
  delas não mudam.
- Tempo e data só por parâmetro (`now`, `date_str`); só a interface lê `Time`.
- Dinheiro, gemas, moedas, anúncio, passe e sorteio nunca dão energia, fragmento, nível, ★ de
  carta nem habilidade. Loja, anúncio real e compra com dinheiro continuam fora do escopo.
- Perfil: cada prompt que muda o formato usa **a próxima versão livre** do `FORMAT_VERSION`, com
  migração silenciosa em cadeia, e registra em DECISOES a "MUDANÇA DE REGRA (perfil)" com os
  testes de versão afetados.

---

## P42 — Energia no Modo Infinito (MD6)

**Agentes:** `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` →
`qa-runner` (Haiku, playtest `infinito` e capturas da Início e do painel) → `revisor` (Opus) →
`doc-keeper` (Haiku)
**Depende de:** — (P25 e P26 prontos) · regra já escrita: PROGRESSAO §19

### Objetivo
Energia "de forma correta": só a **entrada** no Modo Infinito gasta 1; campanha, Treino,
Monte a equipe, Provas e Desafio do Dia nunca gastam. Máx. 5, +1 a cada 30 min, anúncio falso
+1 (2 por data). Nenhuma regra de tabuleiro muda.

### Tarefas
1. `scripts/progress/energy.gd` (`class_name Energy`, puro): constantes do §19.2, `refresh`,
   `seconds_to_next`, `can_watch_ad` (§19.4, §19.6). Sem `Time`, sem `randi`, sem rede.
2. `profile.gd`: campos do §19.3, `energy_now`, `spend_energy`, `reward_energy_ad` (§19.5–§19.6);
   seção `[energia]` na próxima versão livre, migração silenciosa, validação na carga, `to_dict()`
   (§19.10). Registrar a MUDANÇA DE REGRA (perfil) em DECISOES com os testes de versão reescritos
   (lista na linha MD6 de DECISOES), sem apagar caso.
3. Tela Início: linha `Energia N/5 · +1 em M min` (some com o Infinito trancado; `Timer` de 30 s
   só na interface); gasto entre os passos 2 e 3 do §16.1; sessão do Infinito (§19.7); painel
   `Sem energia` com os textos exatos e o botão de anúncio pelo `ad_provider` já injetado.
4. Desafio do Dia: `ENERGY_COST_DAILY = 0` (confirmado pelo Marco em 2026-12-09); a variante do
   §19.8 **não** é implementada.
5. Playtest `infinito`: entra uma vez e joga as 10 fases na mesma sessão; se a ferramenta
   precisar de mais entradas, enche a energia direto no perfil de teste (nunca por código de
   regra nem por botão escondido no jogo).

### Testes exigidos (≥ 19)
Os 19 casos do PROGRESSAO §19.13, mais: testes de tela que entram no Infinito pela Início
continuam passando (ajustados só onde entram mais de 5 vezes no mesmo perfil, com registro);
playtest `infinito` 10/10.

### Não fazer
Energia na campanha, no Treino, no Desafio ou em qualquer
`rules*.gd`; compra de energia com moedas, gemas ou R$; notificação, selo vermelho, som,
contagem em segundos; entrar sozinho no Infinito depois do anúncio; sincronizar `[energia]`.

### Pronto quando
- [ ] `GATE: OK`; playtest `infinito` e `all` com 0 falhas; capturas da Início (cheia e 3/5) e do painel
- [ ] DECISOES com a versão do perfil e os testes de versão; revisor `APROVADO`

---

## P43 — Coleção e nível do herói: texto das regras (C1)

**Agentes:** `designer-regras` (Opus) → `revisor` (Opus, leitura) → `doc-keeper` (Haiku)
**Depende de:** P37 (M9), OK-P46 · base: PROPOSTA_EVOLUCAO_COLECAO §4 e §6, PROGRESSAO §20

### Objetivo
Pôr em texto de regra o que foi aprovado (M1, M4, M6–M8, M10) com o nível do herói e a
habilidade (§20), para o P43b implementar sem perguntas.

### Tarefas
1. PROGRESSAO: MUDANÇA DE REGRA nos §2, §3, §6, §8, §10, §12 (nível comprado e `Evoluir` saem;
   `Ajuda: Poder 2` depois de 2 derrotas na sessão, no máximo ★, nunca no Desafio); §20 passa de
   "especificado" a regra em vigor no P43b; lista exata dos feitos (PROPOSTA §4.3) com ids.
2. INFINITO §7 (1 fragmento por tipo posicionado em fase nova) e §8 (Ajuda); DESAFIO §5 (feito
   novo dá fragmentos; estrelas do Desafio continuam sem fragmento); RULES 3.3 **só** o texto da
   origem do Poder (sem mudar a resolução); CARTOES: verso da carta com a frase da habilidade de
   cada guardião (Curupira, ET e Cuca: "a mesma em todo nível").
3. DECISOES: MUDANÇA DE REGRA com os testes afetados (PROPOSTA, quadro do topo: `test_economia`,
   `test_perfil`, `test_guardiao_pago`, `test_infinito`, `test_desafio`, `test_salvar_carregar`).

### Não fazer
Código, testes, fases; mudar a resolução; habilidade valendo fora das Provas.

### Pronto quando
- [ ] Textos escritos, casos de teste do §20.7 e da PROPOSTA §6 conferidos; revisor `APROVADO`

---

## P43b — Coleção e nível do herói: regras, perfil e Ajuda (C2 + C3, sem tela nova)

**Agentes:** `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` → `revisor`
(Opus) → `doc-keeper` (Haiku)
**Depende de:** P43

### Objetivo
O herói sobe de nível jogando, a carta ganha ★, a habilidade é calculada, e o Poder sai das
moedas. Resolução, goldens e as 70 fases iguais.

### Tarefas
1. `scripts/progress/feats.gd` (puro): feitos de (`level`, `placements`, `events`), só em vitória,
   trecho de cada guardião (PROPOSTA §4.3); parcerias do Álbum.
2. `economy.gd`: `hero_level`, `fragments_for_level`, `card_stars`, `ability_level`,
   `COINS_PER_HERO_LEVEL`, `level_ups` em toda soma de fragmentos (§20.2–§20.5); saem
   `level_cost`/`evolve` do uso (as funções podem ficar só para o reembolso).
3. `profile.gd`: próxima versão livre depois da energia; reembolso exato do `nivel` (M6), `feitos`,
   `estrelas` recalculadas, `evolucao` descartada (§20.6).
4. Tela de jogo: `Evolução: ligada/desligada` vira `Ajuda: Poder 2` (2 derrotas na sessão; no
   máximo ★; nunca no Desafio; desliga ao trocar de fase). Tela Guardiões (até o P44): linha
   `Nv N · F/G · ★S · Habilidade H`, sem `Evoluir`. Resultado: linhas do §20.3.
5. Reescrever os 6 arquivos de teste da MUDANÇA **sem apagar caso**: cada teste de
   `evolve`/`power_for_level` vira o equivalente da Ajuda, do nível ou da migração.

### Testes exigidos (≥ 24)
Os 12 casos da PROPOSTA §6 e os 12 do PROGRESSAO §20.7 (os casos 8 e 9 com os mapas ASCII de lá;
o 9 só com `Rules.resolve` e Poder em Dictionary, sem fase nova); varredura: `economy.gd`,
`feats.gd` e `profile.gd` sem `Time`/`randi`; nenhum arquivo de compra, anúncio ou loja escreve
fragmentos ou feitos; `validate` com as mesmas contagens nas 70 fases.

### Não fazer
Tela Coleção (P44), enfeites, Provas (P45), fragmento no Desafio por estrela, energia por nível,
nível ou habilidade mudando o Poder fora da Ajuda.

### Pronto quando
- [ ] `GATE: OK`; `validate` sem mudança de contagem; playtest `all` 0 falhas
- [ ] DECISOES com a versão do perfil e os testes reescritos; revisor `APROVADO`

---

## P43c — Calibração do nível e feitos alcançáveis (C4)

**Agentes:** `solver-engineer` (Opus) → `/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P43b

### Objetivo
Garantir com números que **todo guardião chega ao Nv 30 e à ★5 sem pagar** e que todo feito é
alcançável em Poder 1.

### Tarefas
1. `tools/`: simulação de quem não gasta com fragmentos de estrela, de Infinito (fases na ordem,
   com o `meta.example`), de feitos e de parcerias, por guardião; relatório por guardião (Nv final,
   ★ final, fase em que chega a cada ★), no build completo e no de lançamento.
2. Ajustar a tabela do §20.2 se algum guardião não chegar ao Nv 30 (ou chegar antes da metade do
   Infinito); mudança registrada em DECISOES e no §20.2 pelo `designer-regras`.
3. `validate`: todo feito é alcançável em alguma solução Poder 1 de uma fase do jogo (no
   lançamento, só caps. 0–2 e Infinito 1–200); feito impossível é trocado, nunca deixado.

### Testes exigidos (≥ 6)
Simulação determinística (2× = mesmo relatório); feito falso impossível reprova no validador;
todo guardião visível chega ao Nv 30 nos dois builds; Curupira emprestado incluído; tempo do
`validate` registrado (teto do P26: 60 s a mais).

### Pronto quando
- [ ] Relatório no STATUS; `GATE: OK`; revisor `APROVADO`

---

## P44 — Tela Coleção (C5)

**Agentes:** `diretor-arte` (Sonnet, frente e verso, molduras, enfeites contra o estilo) →
`test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` → `qa-runner` (Haiku,
capturas e vídeo) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P43b, P37 (golpe base) · o banco (P39b) reaproveita o componente de carta, mas o P44 não espera por ele

### Objetivo
A carta de cada guardião mostra Nv, ★, habilidade, feitos e o Álbum; subir de nível e ganhar ★
têm festa curta. Substitui a tela Guardiões (M10).

### Tarefas
1. Tela `Coleção`: frente (arte, nome, raridade, ★, moldura) e verso (cartão de uma frase,
   habilidade, 3 feitos, carreira; Álbum só no Caramelo); `Sua`/`Emprestada`.
2. Enfeites por ★ (por código, ≤ 0,6 s por ação, cortados em 2× e em "Pular", desligáveis em
   `Enfeites`); estilos de cor com moedas (M2).
3. Festa de nível (tween ≤ 0,8 s na tela de resultado, sem som novo fora do A1).
4. Curupira: texto de venda só no build de debug com o provedor falso (§15); no lançamento, só
   `Emprestada`.

### Testes exigidos (≥ 12)
Carta mostra os valores do perfil; ★ e habilidade batem com o §20.4–§20.5; Álbum só no Caramelo;
emprestada joga igual; enfeite desligado não cria tween; tempos ≤ 0,6 s; nenhum preço no build de
lançamento; textos cabem em 720×1280 e 1080×2400; goldens e hash iguais.

### Pronto quando
- [ ] `GATE: OK`; vídeo para o Marco; revisor `APROVADO`

---

## P45 — Provas: a habilidade que sobe (C6, piloto do Caramelo)

**Agentes:** `designer-regras` (Opus, RULES 7 e formato da Prova, com "MUDANÇA DE REGRA") →
`solver-engineer` (Opus, validador com Poder da fase) → `test-writer` (Sonnet) →
`level-designer` (Sonnet, 3 Provas em `data/levels/provas/caramelo/`) → `dev-gdscript` (Sonnet,
botão `Provas` na carta) → `/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) →
`doc-keeper` (Haiku)
**Depende de:** P44 (piloto antes do banco autorizado pelo Marco em 2026-12-09; as Provas dos outros guardiões seguem o M5)

### Objetivo
"Agora ele bate 2": a Habilidade 2 e a 3 do Caramelo valem de verdade em 3 fases feitas para
elas, com o Poder fixado pela fase, igual para todos que entram.

### Tarefas
1. RULES 7: estrelas comparam com o Poder **da fase** (`"power"` no JSON); RULES 9: campo
   `power` da Prova; RULES 10: solução com o Poder da fase, nenhuma solução com Poder 1 (senão a
   Prova não ensina a habilidade).
2. 3 Provas do Caramelo: 2 com `{"caramelo": 2}` (abrem na Habilidade 2), 1 com `{"caramelo": 3}`
   (Habilidade 3); fora da campanha, do Infinito, do Desafio e do banco; sem energia; recompensa
   só de estrela nova (moedas e fragmentos da §4).
3. Relatório ao Marco antes de Provas de outros guardiões.

### Testes exigidos (≥ 10)
O caso 9 do PROGRESSAO §20.7 numa Prova real; Prova fechada com Habilidade 1; ★★★ com o Poder da
fase; nenhuma solução em Poder 1 nas 3; `validate` com as Provas; campanha, Infinito e Desafio
continuam em Poder 1; goldens e hash das 70 iguais.

### Não fazer
Prova que só quem paga joga; Prova na campanha; Provas de outros guardiões antes do relatório.

### Pronto quando
- [ ] `GATE: OK`; playtest das 3 Provas; revisor `APROVADO`; relatório entregue ao Marco

---

# Fase J — Cartas dos Guardiões (P46–P49)

Origem: protótipo "Carta do Caramelo, versão 2" e `docs/CARTAS_GUARDIOES.md`, **aprovados pelo
Marco em 2026-12-10**. Norte: a tela Guardiões vira uma coleção de cartas animadas em 2.5D
(Bronze, Prata, Ouro, Platina, Ultimate), com moldura e cenário próprios de cada guardião.
(Entregue pelo Marco como "Fase I, P42–P45"; renumerada para não colidir com a Fase I
existente, que já tem P42–P45, nem com a PROGRESSAO §19–§21.)

**Decisão do Marco (2026-12-10):** a categoria da carta sobe **gastando fragmentos** (esta
fase), e isso **substitui a PROGRESSAO §20** (nível calculado dos fragmentos, fragmentos nunca
gastos, ★ da carta da §20.4) nos pontos em que as duas conflitam. O P46 diz exatamente o quê.

**Prioridade:** a Fase H vem antes. A Fase J só anda quando nenhum prompt da Fase H estiver
liberado (por exemplo, enquanto a fila espera a R1). Nenhum prompt desta fase muda regra do
puzzle.

**Ordem:** P46 → OK-P46 → P46b → P47 → (A2) → P48 → P49 → (A3, em lotes).

**Paradas do Marco (fora da fila).** O orquestrador nunca executa nem marca estas linhas.

| Id | O que o Marco faz | Libera |
| --- | --- | --- |
| OK-P46 | Aprova o texto da PROGRESSAO §22 (estrelas do guardião), o que sai da §20 e os números da simulação | P46b, P43 |
| A2 | Gera e aprova pelo `/gerar-arte` as peças da carta do Caramelo e as peças comuns (`docs/CARTAS_GUARDIOES.md` §3) | P48 (com arte final) |
| A3 | Gera e aprova as peças do resto do elenco, em lotes de 3 (Saci e Iara primeiro) | arte final de cada carta |

Convenções da Fase J:
- Valem as da Fase G e da Fase H. `scripts/rules*.gd`, `docs/RULES.md`, goldens e hash das fases
  **não mudam**.
- Arte **nunca** é gerada pela fila: só pelo `/gerar-arte` (paradas A2 e A3). Até a arte chegar,
  a carta usa o que já existe: `assets/sprites/<id>/<id>_base_v3.png` e
  `assets/backgrounds/mata/mata_manha_v3.png`; sem nenhum dos dois, o fallback desenhado em código.
- Nome, nível, estrelas e números são desenhados pelo Godot (nunca pintados na imagem).
- Desempenho: só a carta aberta em tamanho grande roda o shader completo; a grade usa cartas
  paradas. Partículas com `CPUParticles2D` (renderizador de compatibilidade).
- Memória: respeitar a pendência de texturas do P-ARTE (≈100 MB). Cenários das cartas importados
  com compressão VRAM e no máximo 1024 px.

---

## P46 — Estrelas do guardião: especificação (só design)

**Agentes:** `designer-regras` (Opus) → `solver-engineer` (Sonnet, simulação) → `revisor` (Opus)
→ `doc-keeper` (Haiku)
**Depende de:** P28

### Objetivo
Dar uso aos fragmentos e definir a categoria da carta. **Categoria = estrelas do guardião**
(campo `estrelas` 1–5 que o perfil já guarda): 1★ Bronze, 2★ Prata, 3★ Ouro, 4★ Platina,
5★ Ultimate. O **Nível** (1–30, moedas, Poder) continua separado e não muda.

### Tarefas
1. Nova seção `docs/PROGRESSAO.md` §22 "Estrelas do guardião e categoria da carta":
   - Custo em fragmentos para subir cada estrela (proposta inicial: 10, 25, 50, 100;
     ajustar com a simulação). Subir estrela **gasta** fragmentos.
   - Guardião bloqueado não sobe estrela; o pago (Curupira) só depois de comprado.
   - Fragmentos também no **Desafio do Dia** e no **Modo Infinito** (hoje só a Progressão dá),
     porque a campanha é desigual: Caramelo está em 40 fases e o Boto em 5. Definir quantos.
   - Estrela de guardião **não muda Poder nem regra**: é só coleção e visual.
   - Se o formato do perfil precisar mudar, dizer qual `FORMAT_VERSION` e a migração.
2. **Reconciliar com a §20 (decisão do Marco, 2026-12-10: a §22 substitui a §20 onde
   conflitam).** Listar, item por item, o que da §20 cai (princípio 3 "fragmentos nunca são
   gastos", 20.1 nível calculado dos fragmentos, 20.4 ★ da carta, `Economy.card_stars`, o que
   for preciso), o que fica (ex.: habilidade, feitos, Ajuda do M1) e como fica, e o que muda nos
   prompts antigos P43, P43b, P43c, P44 e P45 da Fase I. Conferir também o §4/§5.3 (fragmentos
   não gastos no desbloqueio) e a PROPOSTA_EVOLUCAO_COLECAO. Nada disso entra em vigor antes do
   OK-P46.
3. Simulação: estender a simulação do §10 (ou criar uma separada, fora do validador) com o
   jogador sem gastar jogando campanha + 60 dias de Desafio + 100 fases do Infinito. Tabela por
   guardião: em quantos dias chega a Prata, Ouro, Platina e Ultimate.
   Meta: Caramelo chega a Ouro na campanha; **todo** guardião chega a Prata; Ultimate leva
   meses para quem joga todo dia.
4. Textos exatos de interface em `docs/CARTOES.md` (seção nova): botão "Subir estrela (N)",
   mensagem de sucesso e falta de fragmentos.

### Não fazer
Não implementar nada; não mudar custo de Nível, moedas nem dicas; não mexer em `Rules`.

### Pronto quando
- [ ] PROGRESSAO §22 escrita, com a lista do que sai da §20; tabela da simulação no relatório
- [ ] Revisor `APROVADO`; linha no STATUS pedindo o OK-P46

---

## P46b — Estrelas do guardião: implementação

**Agentes:** `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` → `revisor`
(Opus) → `doc-keeper` (Haiku)
**Depende de:** P46, OK-P46

### Tarefas
1. `Economy` (funções puras): `card_tier(stars) -> String` ("bronze" … "ultimate"),
   `star_cost(stars) -> int` (−1 no máximo), fragmentos do Desafio e do Infinito conforme §22.
2. `Profile.raise_star(gid) -> String` (erro vazio = deu certo), no mesmo estilo de `evolve`.
3. Migração de perfil, se a §22 pedir.
4. Tela Guardiões atual ganha só o botão "Subir estrela" (a galeria é o P48).

### Testes exigidos (≥ 12)
`card_tier` de 1 a 5 e fora da faixa; custos; não sobe com fragmento a menos; não sobe
bloqueado; pago só depois de comprado; gasta exatamente o custo; Desafio e Infinito dão os
fragmentos da §22 uma vez só; migração de perfil antigo; modo Teste não altera nada;
`Rules.resolve`, goldens e hash inalterados.

### Não fazer
Sem shader nem cena de carta (P47); não mudar Nível, Poder, moedas.

### Pronto quando
- [ ] `GATE: OK`; revisor `APROVADO`; STATUS e CHANGELOG atualizados

---

## P47 — Carta animada: componente (protótipo com o Caramelo)

**Agentes:** `diretor-arte` (Sonnet, confere camadas contra `docs/CARTAS_GUARDIOES.md`) →
`test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` → `qa-runner` (Haiku,
capturas, vídeo e FPS) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P46b

### Objetivo
Uma cena `scenes/ui/guardian_card.tscn` que mostra qualquer guardião em qualquer categoria,
igual ao protótipo versão 2.

### Tarefas
1. Camadas, de trás para frente: aura (só Ultimate), cenário, personagem, primeiro plano,
   moldura base, peças da categoria (bordas de metal, medalhões, gemas, asas do brasão,
   ornamento épico), textos do Godot, brilho holográfico.
2. Textos desenhados pelo Godot: nome na placa de madeira (fonte do título com contorno sépia,
   como o logo), medalhão de Nível, 5 estrelas lapidadas (cheias e vazias), painel com Poder,
   Alcance (mini grade do golpe, tirada de `Guardians`) e Fragmentos.
3. Inclinação 2.5D: shader `canvas_item` de perspectiva; paralaxe entre as camadas; entrada por
   arrastar e por acelerômetro (`Input.get_accelerometer()`); balanço sozinha quando parada.
4. Luz por categoria por shader sobre **um** cenário (amanhecer, manhã, tarde dourada, névoa,
   noite mágica), sem trocar a imagem.
5. Efeitos por categoria como na tabela §1 do `docs/CARTAS_GUARDIOES.md`, com `CPUParticles2D`.
6. Dados da carta em `data/cartas.json`: por guardião, os arquivos de cada camada; o que faltar
   cai no fallback (sprite base, cenário da Mata, moldura desenhada em código).
7. Dois tamanhos: grande (shader completo) e miniatura (parada, sem shader).
8. Medir FPS com a carta grande aberta (PC e celular; sem aparelho: `docs/BLOQUEIOS.md`,
   não bloqueante). Vídeo de 20 s das 5 categorias em `reports/p47/`.

### Testes exigidos (≥ 10)
categoria certa para estrelas 1–5; textos vindos do perfil (nome, nível, Poder, fragmentos);
fallback de cada camada ausente; miniatura sem shader; Ultimate com aura e as outras sem;
alcance da mini grade igual ao de `Guardians` para os 12; `data/cartas.json` válido;
`Rules.resolve`, goldens e hash inalterados.

### Não fazer
Não gerar arte; não trocar a tela Guardiões (P48); não mudar regra nem economia.

### Pronto quando
- [ ] Vídeo e FPS no STATUS; `GATE: OK`; revisor `APROVADO`
- [ ] Aprovação visual do Marco anotada no STATUS (não bloqueia o gate)

---

## P48 — Galeria de Guardiões

**Agentes:** `designer-regras` (Opus, textos em `docs/CARTOES.md`) → `test-writer` (Sonnet) →
`dev-gdscript` (Sonnet) → `/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) →
`doc-keeper` (Haiku)
**Depende de:** P47

### Tarefas
1. A tela Guardiões vira uma grade de miniaturas (ordem fixa do §5.4), com as bloqueadas em
   silhueta e cadeado; o Curupira mostra a carta como prévia, com "Comprar".
2. Tocar numa carta abre a carta grande com: "Evoluir" (Nível, moedas), "Subir estrela"
   (fragmentos), e a habilidade real em uma frase (`Cards.text_of`).
3. Cerimônia ao subir de categoria: a carta vira, a moldura troca, clarão, partículas e a pose
   parada do personagem. ≤ 2,5 s, com toque para pular.
4. A mão do tabuleiro continua compacta (sem cartas grandes no jogo).
5. Cabe em 720×1280 e 1080×2400; alvos de toque ≥ 72 px.

### Testes exigidos (≥ 10)
grade na ordem fixa; bloqueado sem botões de ação; pago com "Comprar"; abrir e fechar a carta;
Evoluir e Subir estrela chamam o Profile e salvam; cerimônia só quando a categoria muda; pular
cerimônia; modo Teste só consulta; versão de lançamento esconde os 3 do Interior.

### Pronto quando
- [ ] Capturas nos dois tamanhos; `GATE: OK`; revisor `APROVADO`

---

## P49 — Cartas do resto do elenco (integração por lote)

**Agentes:** `diretor-arte` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` →
`qa-runner` (Haiku) → `doc-keeper` (Haiku)
**Depende de:** P48 e, para cada lote, a parada A3 daquele lote

### Tarefas
1. Para cada guardião do lote aprovado, preencher `data/cartas.json` com as peças novas.
2. Conferir na carta grande: cenário, primeiro plano, moldura e ornamento épico alinhados com a
   janela em arco; capturas das 5 categorias em `reports/p49/<id>/`.

### Não fazer
Não gerar arte; não mudar código da carta (bug vai para o BLOQUEIOS e volta ao P47).

### Pronto quando
- [ ] Capturas de cada guardião do lote; `GATE: OK`; STATUS com o lote marcado

---

# Fase K — Apresentação: textos, menu, mapa e tabuleiro (P50–P54)

(Entregue como "Fases J, K e L, P46–P59" em `docs/FASE_J_K_L.md`; renumerada em 2026-12-10 para não colidir com a Fase I existente e com a Fase J das cartas: Fases K, L, M, P50–P63, paradas OK-P55, L-A, L-B, M0; PROGRESSAO §23–§25.)
Origem: `docs/PLANO_PRODUTO.md` §1–3. **Nenhuma regra muda.** A Fase K tem a mesma prioridade
da Fase J: só anda quando nenhum prompt da Fase H estiver liberado.
Convenções: as da Fase G, H e J. Arte nova só pelo `/gerar-arte` (parada A4). Fontes são arquivo
de licença OFL, não arte gerada: o `dev-gdscript` pode baixá-las do repositório
`github.com/google/fonts` e registrar em `art/creditos.csv`.

**Parada do Marco:**

| Id | O que o Marco faz | Libera |
| --- | --- | --- |
| A4 | Gera e aprova pelo `/gerar-arte`: placas de madeira (fase, nome), fundo do mapa por capítulo, nós da trilha, ícones do objetivo da fase | arte final de P51–P53 (sem ela, usam fallback) |

---

## P50 — Tipografia e textos do jogo

**Agentes:** `diretor-arte` (Sonnet, tabela de estilos) → `test-writer` (Sonnet) →
`dev-gdscript` (Sonnet) → `/gate-validacao` → `qa-runner` (Haiku, capturas) → `revisor`
(Opus) → `doc-keeper` (Haiku)
**Depende de:** P29

### Objetivo
Trocar a fonte padrão do Godot (`ThemeDB.fallback_font`) por uma identidade própria, como a do
logo, sem perder a leitura a 720×1280.

### Tarefas
1. Fontes: Baloo 2 (ExtraBold, Bold, Medium) e Nunito, com licença OFL, em `assets/fonts/`;
   créditos em `art/creditos.csv`. Conferir acentos e os símbolos ★ ☆ ✓ ↶ (pendência P18/P19).
2. `ui_theme.gd`: estilos nomeados da tabela do `PLANO_PRODUTO` §2 (título, placa, flutuante,
   botão, corpo), com contorno sépia `#3A2A20`.
3. Título com degradê dourado: shader de texto ou `Label` com material. Usar em nome da fase,
   "Vitória!", "Derrota" e nome do guardião.
4. Textos flutuantes do tabuleiro (`board.add_floater`): contorno grosso, cor do guardião que
   causou, entrada crescendo e saltando (≤ 0,4 s), tamanho maior para dano maior. "Cadeia!"
   segue o P36.
5. Nome do guardião na mão sobre uma plaquinha (fallback: painel cor de madeira).

### Testes exigidos (≥ 8)
fonte carregada e diferente da padrão; estilos existem no tema; acentos e ★ renderizam (largura
> 0); flutuante usa a cor do guardião do evento; duração do flutuante ≤ 0,4 s em 1× e cortada em
"Pular"; textos cabem em 720×1280 e 1080×2400; `Rules.resolve`, goldens e hash inalterados.

### Não fazer
Não mudar textos (só o estilo); não gerar arte; não mudar regra.

### Pronto quando
- [ ] Capturas antes e depois em `reports/p50/`; `GATE: OK`; revisor `APROVADO`

---

## P51 — Tela inicial nova

**Agentes:** `designer-regras` (Opus, textos em `docs/CARTOES.md`) → `test-writer` (Sonnet) →
`dev-gdscript` (Sonnet) → `/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) →
`doc-keeper` (Haiku)
**Depende de:** P50, P48

### Tarefas
1. Caramelo animado na tela (sprite `caramelo_idle_v3`), com reação ao toque.
2. Botão principal "Continuar" com o capítulo e a fase em que o jogador parou.
3. Faixa do Desafio do Dia: "Feito ★★☆" ou "Novo desafio", e tempo até o próximo.
4. Três miniaturas de cartas (as de maior categoria) que abrem a Galeria.
5. Faixa de novidades lida de `data/novidades.json` (local, sem rede); some se estiver vazia.
6. Barra inferior: Jogar · Guardiões · Loja · Passe. Loja e Passe ficam escondidos até a Fase L
   ligar (opção `caramelo/loja_ligada`).
7. Moedas, dicas e fragmentos no topo; "Modo: Progressão" sai do menu e vai para os Ajustes.

### Testes exigidos (≥ 10)
"Continuar" aponta a fase certa (perfil novo, meio do capítulo, fim do jogo); faixa do Desafio
nos 3 estados; miniaturas na ordem certa; novidades vazias somem; Loja e Passe escondidos com a
opção desligada; navegação de cada botão; versão de lançamento; modo Teste.

### Pronto quando
- [ ] Capturas nos dois tamanhos; `GATE: OK`; revisor `APROVADO`

---

## P52 — Mapa de capítulos em trilha

**Agentes:** `designer-regras` (Opus) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) →
`/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P51, P32b

### Tarefas
1. A lista de fases vira uma trilha vertical por capítulo, com nós (bloqueada, atual, vencida
   com 0–3★) sobre o fundo do capítulo; a chave de estrelas (P28) aparece como portão.
2. Token do Caramelo no nó atual; ao vencer, ele anda até o próximo.
3. Posições dos nós em `data/mapa.json` (gerado por ferramenta, não à mão para cada fase).
4. Rolagem até a fase atual ao abrir; o Treino (P32b) fica fora da trilha principal.

### Testes exigidos (≥ 8)
estado de cada nó vindo do perfil; portão da chave de estrelas; rolagem inicial; andar do token
só depois de vitória nova; `data/mapa.json` cobre todas as fases de `load_game()`; lançamento.

### Pronto quando
- [ ] Capturas; `GATE: OK`; revisor `APROVADO`

---

## P53 — Tabuleiro com menos texto e resultado animado

**Agentes:** `designer-regras` (Opus) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) →
`/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P36, P50

### Tarefas
1. Topo: nome da fase numa placa; o objetivo de estrelas vira ícones (ex.: 3 guardiões, Poder
   1). O texto completo aparece ao tocar.
2. O cartão de regra do guardião só aparece ao tocar nele (não fica fixo embaixo).
3. O tabuleiro ganha a altura liberada; o RESOLVER continua o botão mais forte da tela.
4. Tela de resultado: estrelas 3D (as mesmas da carta) caem uma a uma; moedas voam até o
   contador; fragmentos voam até a miniatura da carta do guardião usado. ≤ 2,5 s, tocar pula.

### Testes exigidos (≥ 10)
ícones do objetivo batem com a fase; texto completo ao tocar; cartão do guardião abre e fecha;
altura do tabuleiro maior que a de antes em 720×1280; resultado mostra as recompensas que
`Economy.rewards_for` deu; pular resultado; 2× e "Pular animação"; `Rules.resolve`, goldens e
hash inalterados.

### Pronto quando
- [ ] Capturas antes e depois; `GATE: OK`; revisor `APROVADO`

---

## P54 — Sensação: vibração, transições e partículas de vitória

**Agentes:** `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` → `revisor`
(Opus) → `doc-keeper` (Haiku)
**Depende de:** P53, P37

### Tarefas
1. Vibração curta (`Input.vibrate_handheld`) em Bateu, derrota de invasor e vitória; opção nos
   Ajustes (ligada por padrão); nunca com "Pular animação".
2. Transição curta entre telas (≤ 0,25 s).
3. Partículas de vitória com a cor do capítulo (`CPUParticles2D`).

### Pronto quando
- [ ] `GATE: OK`; revisor `APROVADO`; FPS conferido no relatório

---

# Fase L — Monetização e retenção (P55–P61)

Origem: `docs/PLANO_PRODUTO.md` §4. **Só começa depois da R2.** Até o P59 e o P60, anúncio e
compra continuam **falsos** (provedores atuais), então tudo é testável no PC.
Regras fixas: sem sorteio pago ou grátis; nunca vender estrela, vitória nem moedas; nenhuma fase
exige pagamento; nada de punição por ficar dias sem jogar.

**Paradas do Marco:**

| Id | O que o Marco faz | Libera |
| --- | --- | --- |
| OK-P55 | Aprova a especificação (preços, passe, energia, limites de anúncio) e registra a consulta jurídica | P56–P58 |
| L-A | Cria a conta AdMob e os blocos de anúncio; manda os IDs | P59 (com IDs reais; sem eles, IDs de teste) |
| L-B | Cria o app no Play Console, o perfil de pagamentos, os produtos e os testadores de licença | P60 |
| R3 | Teste fechado na Google Play: 12 ou mais testadores por 14 dias seguidos | produção |

---

## P55 — Economia completa: especificação (só design)

**Agentes:** `designer-regras` (Opus) → `solver-engineer` (Sonnet, simulação) → `revisor` (Opus)
→ `doc-keeper` (Haiku)
**Depende de:** R2

### Tarefas
1. `docs/MONETIZACAO.md` a partir do `PLANO_PRODUTO` §4: produtos (id, tipo consumível ou não,
   preço proposto), regras do intersticial, teto diário de anúncios, Remover anúncios, pacote
   inicial.
2. `docs/PROGRESSAO.md` §23 Calendário de 7 dias, §24 Missões diárias (lista fechada de tipos,
   sorteio **determinístico por data**, sem pagamento), §25 Passe da temporada (XP por ação,
   30 níveis, trilhas grátis e premium, duração, o que acontece com XP no fim).
3. Energia: escrever as duas opções do `PLANO_PRODUTO` §3 para o Marco escolher.
4. Primeira abertura: idade (pergunta neutra), aceite de termos, efeito em anúncios.
5. Simulação: jogador sem gastar em 30 dias: moedas, dicas, fragmentos, nível do passe grátis.
   Meta: o passe grátis termina com o guardião da temporada jogando todo dia ~20 min.
6. Textos exatos em `docs/CARTOES.md`.

### Não fazer
Não implementar; não mudar regra do puzzle.

### Pronto quando
- [ ] Documentos e simulação; revisor `APROVADO`; linha no STATUS pedindo o OK-P55

---

## P56 — Recompensas diárias: calendário e missões

**Agentes:** `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` → `revisor`
(Opus) → `doc-keeper` (Haiku)
**Depende de:** P55, OK-P55

### Tarefas
1. Funções puras em `scripts/progress/` (sem `Time` dentro delas: a data entra como parâmetro,
   como no Desafio).
2. Perfil v5 (ou o que a §23 disser), com migração.
3. Tela do calendário e painel de missões, abertos pela tela inicial.

### Testes exigidos (≥ 14)
dia 1 a 7 e volta; pular dias pausa e não zera; recompensa uma vez por data; mudar o relógio
para trás não paga de novo; missões iguais para a mesma data; progresso de cada tipo de missão;
migração; modo Teste não grava.

### Pronto quando
- [ ] `GATE: OK`; revisor `APROVADO`

---

## P57 — Passe da temporada

**Agentes:** `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` → `qa-runner`
(Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P56

### Tarefas
1. Dados da temporada em `data/temporadas/<id>.json` (datas, níveis, recompensas).
2. XP vindo de fases, Desafio e missões (§25).
3. Tela do passe: trilha grátis e premium, resgatar, "Liberar premium" pela compra **falsa**.
4. Cosméticos: bandana do Caramelo e molduras de carta de temporada (camada nova da Fase J).

### Testes exigidos (≥ 12)
XP por ação; níveis e resgate uma vez só; premium só depois da compra; fim da temporada; tudo
determinístico pela data; nenhuma recompensa sorteada.

### Pronto quando
- [ ] `GATE: OK`; revisor `APROVADO`

---

## P58 — Loja

**Agentes:** `designer-regras` (Opus, textos) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet)
→ `/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P57

### Tarefas
1. `PurchaseProvider` passa a vender qualquer produto do `MONETIZACAO.md` (hoje só o guardião);
   a implementação falsa continua no debug.
2. Tela Loja: Remover anúncios, pacotes de dicas, pacote inicial (uma vez), passe, Curupira.
   Preço sempre vindo do provedor (na versão real, da Google Play).
3. "Restaurar compras" nos Ajustes.
4. Liga a opção `caramelo/loja_ligada` (P51).

### Testes exigidos (≥ 12)
cada produto entrega o que promete; não consumível não vende duas vezes; pacote inicial some
depois de comprado; compra pendente não entrega; restaurar; modo Teste não compra.

### Pronto quando
- [ ] `GATE: OK`; revisor `APROVADO`

---

## P59 — Anúncios de verdade (AdMob)

**Agentes:** `solver-engineer` (Opus, spike do plugin) → `test-writer` (Sonnet) → `dev-gdscript`
(Sonnet) → `/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P58 (IDs reais só depois da parada L-A)

### Tarefas
1. Spike: exportar um APK com o plugin de AdMob candidato no Godot 4.7 (há relato de erro de
   Gradle); registrar a escolha em `docs/DECISOES.md`.
2. `AdMobAdProvider` (recompensado e intersticial) atrás da interface `AdProvider` que já existe.
3. Formulário de consentimento da Google (UMP) e configuração por idade da primeira abertura.
4. Regras do intersticial do `MONETIZACAO.md`; Remover anúncios desliga.
5. Sem rede ou sem anúncio carregado: o botão some ou avisa, nunca trava.

### Testes exigidos (≥ 10)
(com provedor simulado) limites e intervalos do intersticial; nunca após derrota nem no Desafio;
teto diário; Remover anúncios; idade menor → pedido não personalizado; falha de carga.

### Pronto quando
- [ ] APK de teste com anúncios de teste funcionando; `GATE: OK`; revisor `APROVADO`

---

## P60 — Compras de verdade (Google Play Billing)

**Agentes:** `solver-engineer` (Opus, spike) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet)
→ `/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P58, L-B

### Tarefas
1. Plugin oficial `godot-google-play-billing` (ou outro, se o spike mostrar problema), com
   Billing Library **8 ou mais nova** (exigência da Google desde 31/08/2026).
2. `GooglePlayPurchaseProvider`: consultar produtos e preços, comprar, reconhecer (acknowledge),
   consumir os consumíveis, tratar pendentes, restaurar ao abrir o jogo.
3. Teste com testadores de licença numa faixa de teste interno.

### Pronto quando
- [ ] Compra de teste de cada produto num aparelho real; `GATE: OK`; revisor `APROVADO`

---

## P61 — Primeira abertura (idade e termos)

**Agentes:** `designer-regras` (Opus, textos) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet)
→ `/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P55, OK-P55 (precisa estar pronto **antes** do P59)

### Tarefas
1. Tela única na primeira abertura: pergunta de idade neutra e aceite de termos e política de
   privacidade (links para o site do Marco).
2. Resposta salva no perfil; usada pelo P59.

### Pronto quando
- [ ] `GATE: OK`; revisor `APROVADO`

---

# Fase M — Conta e nuvem (P62–P63), último passo

Origem: `docs/PLANO_PRODUTO.md` §5. Substitui o P30. **Só depois da parada M0.**

| Id | O que o Marco faz | Libera |
| --- | --- | --- |
| M0 | Configura o Play Games Services no Play Console (projeto, credenciais com o SHA-1 da chave de upload **e** da chave de assinatura da Google Play, testadores) | P62 |

## P62 — Play Games: login automático, conquistas e placar

**Agentes:** `solver-engineer` (Opus, spike do plugin) → `test-writer` (Sonnet) →
`dev-gdscript` (Sonnet) → `/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** M0

### Tarefas
1. Plugin `godot-play-game-services` atrás de uma interface `AccountProvider` (falsa no PC).
2. Login automático ao abrir (Play Games Services v2); sem botão obrigatório; se o automático
   falhar, botão "Entrar no Play Games" no Perfil.
3. Tela Perfil: nome e avatar do Play Games, estatísticas, "Salvar agora" (P63).
4. Conquistas (lista em `docs/CONQUISTAS.md`, feita pelo designer) e placar do Desafio do Dia.

### Pronto quando
- [ ] Login e uma conquista funcionando em aparelho real pela faixa de teste; `GATE: OK`

## P63 — Progresso salvo na nuvem

**Agentes:** `designer-regras` (Opus, regra de conflito) → `test-writer` (Sonnet) →
`dev-gdscript` (Sonnet) → `/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P62

### Tarefas
1. Perfil inteiro salvo em "Saved Games" ao vencer fase, ao comprar e ao sair.
2. Conflito entre aparelho e nuvem: fica o que tem mais progresso (regra exata do designer);
   compras nunca se perdem (vêm da Google Play).
3. Sem login: tudo continua local, como hoje.

### Testes exigidos (≥ 10)
serializar e ler o perfil de volta igual; regra de conflito em casos conhecidos; sem login nada
quebra; perfil antigo migra antes de subir.

### Pronto quando
- [ ] Troca de aparelho testada; `GATE: OK`; revisor `APROVADO`

---

# Fase N — Guardiões novos: Cuca, Caipora e Boi-bumbá (P64–P66)

Origem: aprovação do Marco em 2026-12-18 das opções recomendadas da
`docs/PROPOSTA_HABILIDADES.md` §6 (DECISOES 2026-12-18). Regras já escritas na RULES **1.13**
(4.14 Cuca, 4.15 Caipora, 4.16 Boi-bumbá, 3.1, 3.2, 8, 10.9), PROGRESSAO §15 e §15.9, CARTOES §2.1.

**Ordem:** R2 → OK-E7 → P64 → P65 → P66. A dependência de R2 e OK-E7 é a do P41 (personagem novo
jogável é Etapa 7) e só cai com registro do Marco em DECISOES. **O Marco confirmou em 2026-12-18
que ela continua**; as cartas de Cuca, Caipora e Boi já estão em produção (arte, fora da fila) e
isso não libera nenhum dos três prompts.

Convenções da Fase N:
- Valem as das Fases H e I. Os três só existem em fases **sandbox**: nunca na campanha, no
  Treino, no Infinito, no Desafio do Dia nem no banco (`Monte a equipe`); gerador, Infinito e
  Desafio não os sorteiam.
- As 70 fases, os goldens, o hash de `determinism`, `meta` e `data/infinite/`/`data/daily/`
  ficam iguais: a sequência relativa dos 12 + ET não muda (RULES 3.2).
- Cada guardião novo cumpre os contratos da skill `nova-mecanica` antes dos testes de tela.
- Arte só pelo `/gerar-arte` (nunca pela fila); até lá, letra e cor provisórias da RULES.
- `docs/CARTOES.md` só o `designer-regras` edita: mover o cartão da §2.1 para a §2 é tarefa
  dele, no mesmo prompt que cria o guardião.

---

## P64 — Cuca: "Vira sapo!" (guardiã paga, sandbox)

**Agentes:** `designer-regras` (Opus, só o cartão e ajustes pedidos pelo solver) →
`solver-engineer` (Opus) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) →
`level-designer` (Sonnet) → `/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** R2, OK-E7 (P41) · regra já escrita: RULES 4.14 e 10.9 (v1.13), PROGRESSAO §15.1
e §15.9, CARTOES §2.1 · base: PROPOSTA_CUCA §6–§7, PROPOSTA_HABILIDADES §1.1 e §1.4

### Objetivo
A Cuca transforma em sapo o invasor especial mais perto (Tratorzão, Turista, Garimpeiro,
Influencer ou drone, até 3 casas); o sapo vira invasor comum para todos os outros. Não fere,
não move. Paga, emprestada em Poder 1, só em 2 fases sandbox, sempre como **outra rota** (10.9).

### Tarefas
1. **designer-regras**: mover a linha `cuca` da CARTOES §2.1 para a §2 (id entre crases, ordem
   da §2.1); só mudar a RULES 4.14 se o `solver-engineer` pedir, com registro em DECISOES.
2. **solver-engineer** (antes dos testes): `reach_cuca`, `touch_cuca` (mesma função de escolha
   do `act_cuca`), `max_dmg_cuca` = 0, `never_clears_cuca` = verdadeiro; estado sapo em
   `copy_from`/`reset`; **tetos dos outros com o tipo efetivo** (RULES 4.14.12: drone sapo não tem
   teto 0, Tratorzão sapo se move); conferência 10.9 no `tools/validate_levels.gd` (desenho;
   o código pode ser do `dev-gdscript`); bench em `tools/bench_solver.gd` com Cuca + 3 guardiões
   (pior caso ≤ 5 s em Poder 1 e 2).
3. **test-writer** (testes falhando antes do código; ≥ 30): os 14 casos da RULES 4.14.15; os
   contratos (`reach_` superconjunto e só-encolhe, `touch_` cobre tudo que a ação altera,
   `max_dmg_` e `never_clears_` com Cuca sorteada, tipo efetivo nos tetos); `frog` com campos
   exatos; Influencer sapo com 2 escudos (ordem por `id`); drone sapo no rio sem `splash`;
   uma regra 10.9 reprovando por mensagem (`SEM VITORIA SEM CUCA`, `CUCA SEM ROTA`,
   `FOLGA (mão N, par P)`, `CUCA FORA DO FIM`, `LESSON CUCA`) e uma fase passando; interface
   (letra `CC`, `Cuca posicionada.`, `Virou sapo!`, `Ninguém pra enfeitiçar!`, selo do sapo,
   passo a passo `O <Invasor> virou sapo.`); economia (`PAID_GUARDIANS`, `GUARDIAN_ORDER` com
   `cuca` no fim, `PRICE_LABELS`, escondida no lançamento, textos femininos da compra falsa);
   Desafio: `GUARDIAN_EMOJI["cuca"]` = 🐸 (U+1F438, DESAFIO §3.1; Marco, 2026-12-18), sem mexer
   no caso 18 do `test_desafio` (ele já exige as chaves de `GUARDIAN_ORDER`).
4. **dev-gdscript**: `act_cuca` e o estado sapo em `scripts/rules*.gd` (sem `randi`/`Time`);
   `guardians.gd` com `cuca` (`order` 1, quem age +1, passivos com `order` único < 1 e ≠ −1;
   letra, cor, grito, artigo `a`); `Economy` (PROGRESSAO §15.1); `Daily.GUARDIAN_EMOJI["cuca"]`
   = 🐸 (DESAFIO §3.1); `data/cartoes.json`; prévia,
   flutuantes e `step_text`; compra falsa como a do Curupira. Reescrever os testes da lista
   da DECISOES 2026-12-18 (sem apagar caso, sem afrouxar) e registrar o que mudou.
5. **level-designer**: `data/levels/sandbox/cuca_1.json` (com drone) e `cuca_2.json` (com
   Tratorzão ou Influencer); mão = `par` + 1 com a Cuca por último; passam na 10.9 e no `validate`.

### Testes exigidos (≥ 30)
Os da tarefa 3; `validate` com as 70 fases iguais e as 2 sandbox da Cuca passando; goldens e
hash de `determinism` iguais; playtest `all` sem falha.

### Não fazer
Cuca na campanha, Treino, Infinito, Desafio ou banco; compra real; arte pela fila; mudar as 70
fases ou a sequência relativa da ordem; dar dano ao sapo (decisão D3 de 2026-12-09); mexer em
Caipora ou Boi-bumbá.

### Pronto quando
- [ ] `GATE: OK`; `validate` igual nas 70 fases e com `cuca_1`/`cuca_2` passando na 10.9
- [ ] goldens e hash iguais; bench Cuca + 3 ≤ 5 s
- [ ] DECISOES com os testes reescritos; revisor `APROVADO`; STATUS e CHANGELOG atualizados

---

## P65 — Caipora: "Caçador marcado" (temporada, sandbox)

**Agentes:** `designer-regras` (Opus, só o cartão) → `solver-engineer` (Opus) →
`test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `level-designer` (Sonnet) →
`/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P64 (portanto R2 e OK-E7) · regra já escrita: RULES 4.15 (v1.13), PROGRESSAO
§15.9, CARTOES §2.1 · base: PROPOSTA_HABILIDADES §2.1

### Objetivo
Passiva de fase 0: a Caipora marca o invasor terrestre de maior vida a até 3 casas; todo dano
de guardião nele vale +1 (antes do escudo); dano de ambiente continua 1. Não fere sozinha, não
move, não tem caminho nem pegada (isso é do Curupira).

### Tarefas
1. **designer-regras**: mover a linha `caipora` da CARTOES §2.1 para a §2.
2. **solver-engineer** (antes dos testes): exceção "só a marca" no contrato do P10 (fase 0 de
   passivo); marca em `copy_from`/`reset`; tetos `max_dmg_X` + 1 no terrestre com a Caipora na
   mão (Caramelo `-1`, ET 1, Cuca 0); subconjunto com dois tipos passivos (Curupira + Caipora)
   hoje cai na busca direta: medir e, se preciso, estender a busca incremental; bench Caipora +
   3 guardiões ≤ 5 s.
3. **test-writer** (falhando antes do código; ≥ 24): os 11 casos da RULES 4.15.15; `mark` com
   `id = -1`; +1 em cada fonte de dano de guardião (Caramelo, Saci, Batatão, Boitatá, Galafuz,
   Iara `hit` e `drown`, Boto, Cobra, Lobisomem de dia e de noite, Mula, Mãe-de-Ouro) e nenhum
   +1 em Bateu, Tonto, Queimou, puxão, abdução e `frog`; Influencer marcado derrotado com
   `shield_lost`; contratos do solucionador; interface (`CP`, `P` na mão, `Marcado!`,
   `Ninguém pra marcar!`, folha no marcado, vez da Caipora no `mark`, passo a passo).
4. **dev-gdscript**: `phase0_caipora`; marca no estado; o +1 num único ponto do dano de guardião
   (nunca no de ambiente); `guardians.gd` (passiva, `order` único < 1 e ≠ −1, letra, cor,
   grito, artigo `a`); `data/cartoes.json`; prévia e flutuantes; testes que crescem com o
   `guardians.gd` (DECISOES 2026-12-18), com registro.
5. **level-designer**: `data/levels/sandbox/caipora_1.json` (Mãe-de-Ouro ou escudo) e
   `caipora_2.json` (combo com Caramelo); passam no `validate`.

### Testes exigidos (≥ 24)
Os da tarefa 3; `validate` igual nas 70 fases e com as 2 sandbox; goldens e hash iguais.

### Não fazer
Caipora em `GUARDIAN_ORDER`, perfil, galeria, cartas da Início ou sorteio (isso é o prompt da
temporada); campanha, Treino, Infinito, Desafio, banco; pegada, caminho ou "confundir a trilha";
+1 em dano de ambiente; acumular marcas.

### Pronto quando
- [ ] `GATE: OK`; `validate` igual nas 70 fases e com as 2 sandbox; goldens e hash iguais
- [ ] bench Caipora + 3 ≤ 5 s; revisor `APROVADO`; STATUS e CHANGELOG atualizados

---

## P66 — Boi-bumbá: "Chama pra dançar" (temporada, sandbox)

**Agentes:** `solver-engineer` (Opus, medição primeiro) → `designer-regras` (Opus, cartão e,
se a medição pedir, ajuste da RULES 4.16) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) →
`level-designer` (Sonnet) → `/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P65 (a dança vem depois da marca na fase 0; portanto P64, R2 e OK-E7) · regra já
escrita: RULES 4.16 (v1.13), PROGRESSAO §15.9, CARTOES §2.1 e §5.4 · exceção ao D10 aprovada
(DECISOES 2026-12-18)

### Objetivo
Passivo de fase 0: os guardiões com ação colados na diagonal do Boi agem depois do último da
ordem global. Não fere, não move, não empurra. É o único que muda a vez de outro guardião, e só
com o Boi na mão.

### Tarefas
1. **solver-engineer — medição antes de tudo** (busca nova): implementar num ramo de medição a
   busca por "casa do Boi × conjunto de pares `S`" (RULES 4.16.12) e comparar com a busca direta
   para subconjunto com Boi; bench em `tools/bench_solver.gd` com Boi + 3 guardiões em mãos
   caras (com ET, Mula, Mãe-de-Ouro, Lobisomem); **limite de 5 s** por `solve` em Poder 1 e em
   Poder 2 no PC de referência. Conferir sobre a **ordem efetiva** as otimizações (j), (k), (l),
   o `idle_` do 1º que age e o teto da vida perdida. Relatório no STATUS com tempos e a
   abordagem escolhida.
   **Critério de medição** (fixo antes de medir; DECISOES 2026-12-18):
   - `Rules.solve` **completo** (todas as soluções, como `validate` e margem), em Poder 1 e em
     Poder 2, no PC de referência (o das calibrações do P26), pelo wrapper.
   - Mãos: Boi + 3 guardiões com ação = as **20** combinações de 3 entre `caramelo`, `mula`,
     `et_varginha`, `mae_de_ouro`, `lobisomem` e `cobra`.
   - Mapas: **2 fixos**, gravados no `tools/bench_solver.gd` e no STATUS **antes** da primeira
     medição (um aberto, só Mata e 1 Pedra; um com uma coluna de Rio e 2 Pedras; 4 invasores
     cada, sem drone) e mais as fases sandbox do Boi, se já existirem.
   - Tempo de cada `solve` = **mediana de 3** execuções; vale a **melhor** abordagem (busca
     "casa do Boi × `S`" ou busca direta), escolhida uma só para todas as mãos.
   **Gatilho**: se o **pior** tempo (máximo entre as 20 mãos, os mapas e os 2 Poderes) passar de
   **5,0 s**, entra a **alternativa B** da RULES 4.16.16 ("Roda do boi": a ordem não muda; golpe
   de par +1). Até 5,0 s, fica a regra atual (itens 1–15). A decisão é tomada **uma vez**, com a
   tabela de tempos, numa linha da DECISOES; não se reavalia sem nova ordem do Marco. Com B:
   o mesmo bench (mesmas mãos e mapas) precisa ficar ≤ 5 s; se B também passar, registrar em
   `docs/BLOQUEIOS.md`, marcar `[!]` e parar o prompt.
2. **designer-regras**: mover a linha `boi_bumba` da CARTOES §2.1 para a §2. **Se B entrou**:
   aplicar a RULES 4.16.16 (itens 4, 9, 12, 13 e 15 trocados pelos de B; 3.1, 3.2, 3.3, 8 e
   CARTOES §2.1/§3/§5.3 pela lista de 4.16.16.9), com o cartão de B, e registrar em DECISOES; o
   `test-writer` usa os 13 casos de 4.16.16.10 no lugar dos de 4.16.15.
3. **test-writer** (falhando antes do código; ≥ 24): os 10 casos da RULES 4.16.15;
   `Rules.dancers` (canto, borda, meio, dois Bois, passivo vizinho, aquático no rio); `dance`
   com campos exatos e sempre emitido; ordem dos `act` com 0, 1 e 2 pares; oráculo: soluções do
   solucionador iguais às da busca direta em fases pequenas com Boi; interface (`BB`, `P` na
   mão, `Fim` na ficha do par, `Agora: Fim · <Guardião>`, `Ê, boi!`, `Por último!`,
   `Ninguém pra dançar!`, `EventFx.turns` com `dance`, passo a passo).
4. **dev-gdscript**: `phase0_boi_bumba`, `Rules.dancers` (função única para resolução e
   interface), ordem da fase de ações com os pares no fim, a busca escolhida na tarefa 1;
   `guardians.gd` (passivo, `order` único < 1 e ≠ −1, letra, cor, grito, artigo `o`);
   `data/cartoes.json`; prévia com fitas; testes que crescem com o `guardians.gd`, com registro.
5. **level-designer**: `data/levels/sandbox/boi_bumba_1.json` (o Boi ajuda) e
   `boi_bumba_2.json` (o Boi é armadilha: tirar o par da diagonal vence); passam no `validate`
   dentro dos 5 s.

### Testes exigidos (≥ 24)
Os da tarefa 3; `validate` igual nas 70 fases e com as 2 sandbox; goldens e hash iguais;
nenhuma fase sem Boi muda de tempo de `solve` além do ruído.

### Não fazer
Boi que investe, empurra ou fere; arte de "touro bravo", estrela ou coração na testa
(ESTILO_ARTE §5); Boi fora do sandbox; ordem escolhida pelo jogador sem o Boi (o D10 continua);
o Boi no gerador (o `_dirt_decides` não vale com ele, RULES 4.10.11).

### Pronto quando
- [ ] medição do `solver-engineer` no STATUS antes dos testes, com a decisão A (≤ 5 s) ou B
  (> 5 s, RULES 4.16.16) registrada em DECISOES; a regra que entrou fica ≤ 5 s no bench
- [ ] `GATE: OK`; `validate` igual nas 70 fases e com as 2 sandbox; goldens e hash iguais
- [ ] revisor `APROVADO`; STATUS e CHANGELOG atualizados
---

## Fase O — Ajustes de gameplay antes da R1
Origem: pedido do Marco de 2026-12-21 (avaliação de 8 itens; respostas em `docs/STATUS.md`, "Decisões do Marco 2026-12-21").
**Ordem obrigatória:** P67 → P68 → P69 → R1. A R1 passa a depender do P69 (a pessoa testa a versão ajustada).
**Limites:** nada de RULES, Poder, preços ou economia; goldens do cap0 intocados; sem arte nova e sem créditos Ludo/ElevenLabs; sem push. Cada prompt termina em commit local com `GATE: OK` e revisor `APROVADO`.

## P67 — Os primeiros minutos: aprender a jogar e ver a Iara cedo

**Agentes:** `designer-regras` (Opus, textos) → `level-designer` (Sonnet) → `test-writer` (Sonnet) →
`dev-gdscript` (Sonnet) → `/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) →
`doc-keeper` (Haiku)
**Depende de:** P53

### Por quê
1. Desde o P32b o jogador novo começa em `c1-01`, mas a instrução "Toque no Caramelo, depois numa
   casa" só existe no Treino (`p01`). **Quem começa não recebe instrução de como posicionar.**
2. O melhor momento do jogo (empurrar no rio e a Iara afogar) só aparece em `c2-02`, a 22ª fase da
   campanha. As 4 primeiras têm um guardião só.

### Tarefas
1. **Dica da `c1-01`** passa a ser: `Toque no Caramelo, depois numa casa. Toque nele de novo para
   girar.` (o mesmo texto da `p01`).
2. **Guia visual da primeira partida**, só em `c1-01` e só enquanto o jogador não tem nenhuma
   estrela na campanha. Um pulso suave, uma coisa por vez:
   - a ficha do Caramelo na mão;
   - depois de selecionar, as casas onde ele pode ficar (todas; **nunca** apontar a solução);
   - depois de posicionar, o Caramelo no tabuleiro (para girar) e o botão RESOLVER.
   Não bloqueia toque, não escurece a tela, some na primeira vitória e não cria campo no perfil.
3. **Trocar a `c1-03`** (hoje "Fila de lenhadores", só Caramelo) por esta fase, mantendo o id:

```json
{
  "id": "c1-03",
  "chapter": 1,
  "name": "Todo mundo pra água!",
  "hint": "O latido joga na água. A Iara afoga quem caiu no rio.",
  "period": "dia",
  "map": ["......", "......", "..~..~", "..~~~~", "......", "......"],
  "enemies": [
    {"type": "grileiro", "x": 1, "y": 2},
    {"type": "lenhador", "x": 3, "y": 2},
    {"type": "grileiro", "x": 4, "y": 2}
  ],
  "hand": ["caramelo", "iara"],
  "par": 2,
  "margin_cap": 20,
  "meta": {
    "solutions_nv1": 4,
    "wins_nv2": 9,
    "par_nv2": 1,
    "events": ["defeat", "drown", "hit", "move", "move_then_hit", "push_drown", "splash"],
    "difficulty": 1,
    "teaches": "Combo: o latido empurra para o rio e a Iara afoga quem caiu",
    "recommended_power": 1,
    "boost_power": 1
  }
}
```

   Já conferi esta fase no motor (Godot 4.7, `main` de 2026-12-21): `[OK]` no
   `validate`, 4 soluções em Poder 1, todas com a mão inteira. Em todas, **um latido acerta os 3
   invasores, derruba o lenhador, joga os 2 grileiros no rio e a Iara afoga os dois**. Playtest da
   fase sem falhas. Confirme de novo e recalcule o `meta` com a ferramenta; não confie só nos meus
   números.
4. **O que quebra ao trocar a `c1-03`** (medido: 1235 ok, 7 falhas, todas esperadas):
   - `test_dicas.gd`: rodar `bash tools/godot.sh hints` e atualizar `data/hint_examples.json`;
   - hash ou resultado fixo das 70 fases em `test_assinaturas.gd`, `test_carta_animada.gd`,
     `test_derrota_clara.gd`, `test_sensacao.gd`, `test_tabuleiro_limpo.gd` e `test_tipografia.gd`:
     provar primeiro que **só** `c1-01` e `c1-03` mudaram (comparar fase por fase) e só então
     atualizar o valor esperado, com registro em DECISOES. Não remover nem afrouxar teste.
5. Atualizar `docs/capitulos/cap1.md` (tabela, "Sem Iara no capítulo", contagem de `bump`, `splash`,
   `drown` e rio, decisões 1 a 3), e onde mais o texto antigo estiver citado. A `c1-02` continua
   ensinando o Bateu. O desbloqueio da Iara **não muda**: na `c1-03` ela joga emprestada.
6. Conferir que a fase seguinte (`c1-04`, só o Saci) continua fazendo sentido depois desta.

### Testes exigidos (≥ 12)
dica da `c1-01`; guia aparece no perfil novo, em cada passo, e some depois da 1ª vitória; guia
ausente em outra fase, no Treino, no Desafio e no Infinito; guia não revela a solução nem consome
toque; em toda solução de Poder 1 da `c1-03` há 2 `drown` e 2 `splash`; nenhuma vitória com 1
guardião em Poder 1; `hint_examples` cobre as 70; as outras 68 fases idênticas; simulação do jogador
sem gastar ok.

### Pronto quando
- [ ] Capturas de `c1-01` (cada passo do guia) e `c1-03` (posicionado, resolvendo, resultado)
- [ ] `validate` e playtest `all` sem falhas; `GATE: OK`; revisor `APROVADO`

---

## P68 — Tela de jogo sem atrapalhar

**Agentes:** `designer-regras` (Opus, revisar CARTOES §7) → `test-writer` (Sonnet) → `dev-gdscript`
(Sonnet) → `/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P67

### Por quê
Nas capturas de hoje, os balões tapam uma linha inteira do tabuleiro, com invasores embaixo
(`c1-03`, `c1-16`, `c2-18`, `c2-20`, `c3-19` e a abertura do Desafio do Dia). A linha
"Evolução: desligada · Poder: …" aparece desde a primeira fase sem explicar nada, e com 4 guardiões
quebra em duas linhas.

### Tarefas
1. **Nenhum balão cobre o tabuleiro.** `card_bubble` e `goal_popup` passam a abrir entre o fim do
   tabuleiro e a mão, na largura toda. Isso **substitui** as posições da CARTOES §7.2 e §7.3
   (`"below"` e `"above"` saem). Quando abrem e fecham continua igual. A mensagem que ensina a girar
   (`Toque nele para girar.`) precisa continuar legível junto com o balão. Se faltar altura em
   720×1280, usar o espaço liberado pela tarefa 2 antes de diminuir o tabuleiro ou o texto.
2. **Esconder a linha de Evolução e Poder** (`evo_row`) enquanto nenhum guardião da mão tiver Nível
   maior que 1: até lá o botão não faz diferença. Com Nível maior que 1, tudo como hoje, inclusive o
   aviso de Poder do P36. É solução provisória: o P43b (M1) troca esse botão pela
   "Ajuda: Poder 2". Não antecipar o M1.
3. **Texto da prévia:** trocar `Sozinho, faria isto.` por `Prévia: só este guardião, sem os outros.`
   (`designer-regras` pode encurtar, mantendo o sentido).
4. **Textos flutuantes legíveis:** na `c1-03`, durante o golpe do Caramelo, `Andou!`, `-1` e
   `Derrotado!` saem dourados sobre casas douradas. Conferir numa captura do momento em que o texto
   está no auge. Se confirmar, reforçar o contorno ou escurecer a casa atrás; a cor continua a do
   guardião (P50) e a duração não muda. (Já existe contorno em `board.gd`; o problema provável é o
   contraste e o texto sumindo cedo, não a falta de contorno.)
5. **Configurações para quem testa:** `Modo de jogo` (Progressão / Teste), `Arte: ligada` e
   `Modo debug` são opções de desenvolvimento. Criar **uma** função que diga se elas aparecem:
   somem no build com a feature tag `teste_humano` e no de `lancamento`; no editor continuam. O
   cartão `Dados do teste` (exportar telemetria) **continua visível** com `teste_humano`.
   Com o Debug desligado, a placa `Modo: Progressão · debug` e o botão `Sandbox` já não aparecem:
   só confirmar com teste, sem renomear o Sandbox.
6. **Botão `Sair` da tela inicial:** esconder no Android (o gesto ou botão Voltar já resolve);
   continua no PC.
7. **Plurais:** `Combo: 1 golpe.` / `Combo: N golpes.` e `Sobrou 1 invasor de pé.` / `Sobraram N
   invasores de pé.` em todos os lugares de `game_screen.gd` onde aparecem (hoje, 5 linhas), por uma
   função só. Atualizar os testes e a CARTOES que citam o texto antigo.
8. **Tela de vitória:** `Próxima fase` vira o botão principal: maior que os outros dois e em linha
   própria. `Tentar de novo` e `Trilha` ficam embaixo, menores.
9. **Partículas das estrelas:** conferir em 1080×2400 se saem pixeladas; corrigir só se confirmar.
10. **Véu bege e estrelas cinzas:** confirmar antes de mexer. Hipótese: o "véu" é a prévia de
    alcance pintando muitas casas (Iara, Cobra), e a estrela cinza é o meio da animação. Se for
    isso, registrar "não é bug".

### Testes exigidos (≥ 18)
plurais com 0, 1 e 2; `Sair` escondido no Android e visível no PC; `Próxima fase` maior que os
outros botões e sem corte nos dois tamanhos; retângulo de cada balão não cruza o do tabuleiro em
`c1-01`, `c1-03`, `c1-16`, `c2-20`, `c3-19`, Desafio e Infinito, nos dois tamanhos; balão e
mensagem de girar visíveis ao mesmo tempo; mão, Limpar, Dica e RESOLVER nunca cobertos; `evo_row`
escondida com todos em Nível 1, visível com um em Nível 2, aviso de Poder do P36 igual; Modo Teste
igual; opções de desenvolvimento somem com cada tag e aparecem no editor; exportar telemetria
visível com `teste_humano`; tamanho do tabuleiro não diminui; `Rules.resolve`, goldens e hash
inalterados **em relação ao P67**.

### Pronto quando
- [ ] Capturas antes e depois, nos dois tamanhos; `GATE: OK`; revisor `APROVADO`

---

## P69 — Build de teste para Android e preparação da R1

**Agentes:** `dev-gdscript` (Sonnet) → `qa-runner` (Haiku) → `/gate-validacao` → `revisor` (Opus) →
`doc-keeper` (Haiku)
**Depende de:** P68

### Tarefas
1. Seguir `docs/BLOQUEIOS.md` ("Android: APK debug não gerado"): conferir modelos de exportação do
   Godot 4.7, JDK e Android SDK. **Se faltar algo na minha máquina, não instale sozinho:** diga
   exatamente o que falta, com o passo a passo, e pare neste ponto.
2. Criar o preset Android: `arm64-v8a`, pacote provisório, assinatura de **debug**, permissão
   `VIBRATE` e nenhuma permissão de internet. Feature tags: `lancamento` e `teste_humano`.
   Nenhuma chave ou senha vai para o git.
3. Gerar `export/caramelo_r1.apk` (fora do git). Registrar tamanho, commit e data. Hoje a pasta
   `assets/` tem cerca de 209 MB no projeto: se o APK passar de 150 MB, listar os 10 arquivos que
   mais pesam e **propor** o que reduzir, sem apagar nada.
4. Com um celular ligado (`adb`): instalar, abrir, jogar `c1-01` a `c1-05`, girar, vencer, perder,
   exportar a telemetria e medir FPS e memória. Sem celular, deixar uma lista curta para eu fazer à
   mão, em até 10 minutos.
5. Atualizar `docs/TESTE_HUMANO.md`:
   - o build da R1 é o do P69 e a `c1-03` é nova;
   - **anotar na `c1-03`**: a pessoa reagiu à cadeia (riu, comentou, repetiu)? entendeu que o latido
     empurrou e a Iara afogou?
   - **anotar na `c1-01`**: posicionou, girou e apertou RESOLVER sem ajuda?
   - **"Repete por vontade"**: a métrica atual (`repetiu por estrelas`) quase não pode acontecer no
     Capítulo 1, porque quem vence sem evoluir já ganha 3★. Nova contagem: a pessoa tem **alguma
     fase com `após vencer` ≥ 1**. Esse número já existe na telemetria; não mudar código. A meta
     continua 3 de 8. Anotar também se ela abriu a tela Guardiões sozinha;
   - as outras metas e perguntas não mudam.

### Pronto quando
- [ ] APK gerado (ou a lista exata do que falta); roteiro atualizado; `GATE: OK`; revisor `APROVADO`
- [ ] STATUS com a linha: "R1 liberada para o Marco"

_Notas da Fase O (não são prompts numerados)._

## Ficha dos chefes (só papel, depois do P69 pronto)

**Agente:** `designer-regras` (Opus), 1 chamada → `revisor` (Opus). Escrever
`docs/FICHA_CHEFES.md` com **três** lutas só: **Rei do Desmate** (fim da Mata), **Draga Monstra**
(fim do Rio) e **Eco do Saci** (Revanche). Base: `PROPOSTA_CHEFES_E_MODO.md` §C3–C4 e
`ESTUDO_EVOLUCAO.md` §5. Para cada uma: regra em uma frase, texto no formato da RULES, casos de
teste, fase de exemplo, lugar depois da fase 20, lista de arte com custo em créditos e risco.

Ligar os três numa história: o vilão humano cria a cópia corrompida do guardião; vencer desfaz a
cópia. Não escrever na RULES, não implementar, não gerar arte. O P40 continua esperando R2 e OK-E6.
Se o limite de uso estiver baixo, pule esta parte e me avise: o APK vem primeiro.

## Arte dos invasores: só registrar, não fazer agora

Guardiões e invasores têm acabamentos diferentes: os invasores são mais saturados, com contorno e
sombra mais fortes. Registrar em `docs/IDEIAS.md` como item **para depois da R1**, começando por
Lenhador e Grileiro, com uma tentativa sem créditos primeiro (ajuste de cor por shader). Só vira
tarefa se as pessoas do teste comentarem ou se eu pedir.
