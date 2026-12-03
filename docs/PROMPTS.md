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
