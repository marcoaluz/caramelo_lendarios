# Proposta: animação de repouso (idle) para todos os personagens

Pedido do Marco: todo personagem se move mesmo parado (Caramelo respira e balança a cauda, Saci pula de leve, Iara ondula, Boitatá e Mula com chama e crina, Galafuz e drone flutuam, Cuca apoiada no cajado com a lamparina balançando). Só interface; nenhuma mudança em `scripts/rules*.gd`, goldens ou hash.

Correção do ponto de partida: nem tudo é imagem parada. Em `data/arte.json`, 7 personagens já têm folha com laço a 8 fps (Caramelo 12 quadros, Iara 12, Saci 10, Turista, Lenhador, Grileiro, Trator, todos `laco: true`, lidos por `ArtCatalog.frame_region`). Os outros 17 são `quadros: 1`: Curupira, Batatão, Boitatá, Boto, Galafuz, Cobra Grande, Mula, Lobisomem, Mãe-de-Ouro, Garimpeiro, Drone, Influencer, ET, Cuca, Caipora, Boi-bumbá e Negrinho montado. Esses 17 são o alvo real. Os 7 com folha ganham, no máximo, uma camada leve por cima (ver 2.3) ou ficam como estão.

## 1. Como o desenho funciona e onde o idle entra

- `board.gd::_process` chama `painter.advance(delta)` (BoardArt). Esse relógio (`clock`) avança em segundos de jogo (já respeita `Engine.time_scale`). Ele só pede redesenho a cada 1/8 s (`FPS_REDRAW = 8`) ou quando há efeito/golpe/comemoração em curso.
- `board.gd::_draw_art_actors` monta a lista de atores (guardiões e invasores, cada um com `look`: flip, alpha, rot, key, cheer, phase), ordena por y e x e chama `painter.draw_actor` para cada um. A fase (`phase`) já existe: `(x+y)*0.4` para guardiões e `id*0.4` para invasores.
- `BoardArt.draw_actor` já faz exatamente o que o idle precisa: compõe uma `Transform2D` com deslocamento (`offset`), escala (`stretch`) ancorada nos pés e rotação em torno do centro do corpo (`half`), e depois desenha o quadro inteiro com `draw_texture_rect_region`. Golpe (`hit`), ação (`act`) e comemoração (`cheer`) são somados nessas mesmas variáveis (offset e stretch). Ficha sem arte (`Token.draw_piece`) usa a mesma transformação.
- Portanto o idle é mais um termo somado em `offset`, `stretch` e `rot` dentro de `draw_actor`, calculado por uma função pura `idle_pose(id, t, phase) -> {offset, stretch, rot}` (em BoardArt ou arquivo novo `scripts/ui/idle_motion.gd`). Não é preciso mexer em `board.gd` além de um parâmetro de `look` ("idle": false para pausar). Sombra (`draw_shadow`) recebe a mesma pose para acompanhar (ver 1.3).

### 1.1 O que se faz com a imagem inteira (custo: zero de arte, 1 chamada de desenho)
- Respiração: escala em y de 1,00 a 1,03 com x compensando (-1%), pés fixos. Peito sobe e desce, como um todo.
- Pulinho / flutuar: deslocamento em y (de 0,02 a 0,08 casa) com curva `abs(sin)` (pulo, tem "pouso") ou `sin` (flutuar).
- Balanço: rotação de 1 a 3 graus em torno dos pés ou do centro do corpo (sino, lamparina, crina vista como corpo).
- Squash e stretch leve (amassa 2% no pouso, estica 3% no ar): dá peso sem recortar.
- Ondulação lateral do corpo todo: rotação pequena somada a deslocamento x defasado (Iara, Boto, Cobra).

### 1.2 O que NÃO dá com a imagem parada
Partes separadas: a cauda do Caramelo, a chama do Boitatá e da Mula, a crina, a lamparina da Cuca, a ponta do cajado. Cada uma só se move se for uma camada própria; hoje o PNG é um bloco só. Mover o corpo inteiro para "balançar a cauda" faria o cachorro todo balançar. Alternativas, da mais barata à mais cara:

| Alternativa | O que faz | Custo | Risco |
| --- | --- | --- | --- |
| A. Só corpo inteiro (1.1) | respiração, pulo, flutuar, balanço leve | 0 de arte; 1 função; sem shader | Cauda e chama não se movem sozinhas; o "balanço de chama" vira o corpo inteiro balançando 1-2 graus (aceitável para Boitatá e Mula, que são corpo e fogo juntos) |
| B. Sombra e brilho animados | a sombra respira e pulsa com o personagem; brilho laranja pulsando atrás de Boitatá/Mula/Cuca/Galafuz (círculos com `draw_circle`, alfa variando) | 0 de arte; 2-3 `draw_circle` por ator com brilho | Brilho mal calibrado pode parecer "efeito ativo" ou dano. Manter alfa baixo (até 0,25) e cor quente/neutra |
| C. Distorção por shader (ondas de vértice/UV) | um `ShaderMaterial` canvas_item com `TIME` ou uniform de relógio desloca o UV por altura: topo balança mais, pés fixos. Dá cauda, crina, chama e a ondulação da Iara "de graça", sem recorte | Um shader pequeno (~20 linhas), um material compartilhado, uniforms por ator (`instance`/`set_instance_shader_parameter` só vale para nós; em `_draw` o material é do nó inteiro, então cada ator exige uma chamada separada com troca de material, o que quebra o agrupamento de desenho). 36 casas × 1 material = custo aceitável em celular médio; em aparelho fraco, risco de custar FPS. Também a distorção ignora a "máscara" de partes: tudo o que está no alto da imagem balança junto | Distorção em área, sem máscara, pode deformar rosto e cajado. Exige uma máscara em escala de cinza por personagem (arte nova) para dizer o que balança. Sem máscara, usar só uma faixa por altura (topo balança mais) |
| D. Recortar as partes em PNG separados | camada própria para cauda/chama/lamparina | Arte nova por personagem + risco de costura visível em pintura à mão (Ghibli). Fora do pedido ("sem recortar a imagem"). Só vale para casos de alto retorno (Caramelo e Cuca) depois |

Recomendação: começar com A + B para todos (sem arte, sem shader), e deixar C (shader com faixa por altura) como complemento opcional só para Boitatá, Mula, Iara, Boto, Cobra e Galafuz, depois de medir em celular real. D fica fora.

### 1.3 Detalhes de encaixe
- Ancorar nos pés: escala em y e rotação são aplicadas com a origem no ponto dos pés (`anchor`), por isso o personagem não afunda nem sai da casa. Para o que flutua (Galafuz, drone) o offset em y é para cima, sem escala.
- Sombra: usa escala x de `1 - 0,25*h` e alfa menor quando o ator sobe (h = altura do pulo / flutuar). Já existe `draw_shadow`; recebe um fator `lift`.
- Quem tem folha (7 personagens): somar a pose procedural só se `idle` pedir ("camada"); por padrão, a folha continua e nada se soma, para não "dobrar" movimento.
- Ficha (token) de quem não tem arte: pode usar o mesmo `idle_pose` (respiração leve), mas é opcional.
- Retratos e bandeja: são `TextureRect` estáticos (recorte do `retratos` em `arte.json`). Sugestão: fora da primeira versão. Se o Marco quiser, um único `Tween` em loop NO nó do retrato (só na bandeja, 1 a 6 itens) ou o mesmo relógio global via `_process` do painel. Idle em retrato fica no P37 como fase 2.

## 2. Tabela de personagens

Convenções: amplitude em fração da casa (altura da casa = 1,0); `esc` = variação da escala em y (x compensa -1/3 disso); `rot` em graus (positivo = horário); período T em segundos; defasagem = `phase` do ator (já existe) somada ao deslocamento do tipo, para que dois iguais lado a lado não se movam em uníssono. `Quieto quando` aplica-se a todos, salvo exceção: ver seção 4 (resolução, prévia, atordoado/condenado, derrotado em voo, arrastado).

Os personagens com folha (F) mantêm o laço de 8 fps; a coluna mostra o que se soma por cima.

### Guardiões (13 entradas em `guardians.gd`, 12 guardiões + Caramelo contados à parte; mais 4 só com arte)

| Personagem | Tipo | Amplitude | Período (s) | Defasagem | Personalidade e leitura | Quieto quando |
| --- | --- | --- | --- | --- | --- | --- |
| Caramelo (F) | respirar + folha (cauda) | esc 0,02 (peito) só se a folha não cobrir | 2,4 | `phase` | Cão calmo, leal, respira fundo. A folha de 12 quadros já balança a cauda: nada além disso | resolução, prévia |
| Saci (F) | pulinho | 0,05 casa em y; `abs(sin)`, amassa 0,03 no pouso | 0,9 | `phase` | Travesso, inquieto, nunca fica parado. Pulinho rápido e curto no lugar (uma perna só) | resolução, prévia |
| Iara (F) | ondular | x 0,02, rot 1,5, esc 0,015 | 3,2 | `phase`+0,5 | Calma e hipnótica, como água. Lenta, ondas largas; sombra de poça com ondas já existe e pulsa junto | resolução, prévia |
| Curupira | pulinho de ombros + balanço | rot 1,5, y 0,015 | 1,8 | `phase` | Esperto, calcanhar virado; balanço de quem espia a mata. Pés quase fixos | resolução, prévia |
| Batatão | respirar pesado | esc 0,025 | 3,0 | `phase` | Pesado, tranquilo; respira devagar, sem pular | resolução, prévia |
| Boitatá | chama (corpo inteiro) + brilho B | rot 2, esc 0,03; brilho laranja alfa 0,12 a 0,25 | 1,3 (corpo), 0,7 (brilho) | `phase`+0,3 | Fogo vivo e ondulante: pulsa rápido, irregular (soma de 2 senos 1,3 s e 0,8 s). Candidato a shader (1.2 C) | resolução, prévia |
| Boto | ondular + boiar | y 0,03 (sobe e desce), rot 1 | 2,6 | `phase` | Sedutor, fluido; boia na água; poça de rio já pulsa | resolução, prévia |
| Galafuz | flutuar | y -0,06 a 0,0 (sobe), brilho alfa 0,1-0,3 | 2,2 | `phase` | Fogo-fátuo, leve, hesita; flutua com pequeno vai e vem em x (0,015) | resolução, prévia |
| Cobra Grande | ondular lento | rot 1,5, x 0,02 | 3,8 | `phase` | Enorme, ameaçadora e calma; ondas lentas e largas | resolução, prévia |
| Mula sem Cabeça | chama + crina | rot 2, esc 0,02; brilho laranja alfa 0,12-0,22 | 1,2 | `phase`+0,2 | Fogo no pescoço; pisa de leve (y 0,01 a cada 1,2 s, como casco inquieto). Candidato a shader | resolução, prévia |
| Lobisomem | respirar ofegante | esc 0,03 | 1,9 | `phase` | Fera contida; respiração mais rápida e funda que a do Batatão | resolução, prévia |
| Mãe-de-Ouro | flutuar suave + brilho | y -0,03, brilho dourado alfa 0,1-0,2 | 3,0 | `phase` | Misteriosa, luminosa; paira e pulsa ouro | resolução, prévia |
| ET de Varginha | balançar curioso | rot 2, y 0,01 | 2,8 | `phase` | Curioso, estranho; inclina a cabeça de leve (rot em torno do corpo, não dos pés), lento | resolução, prévia |
| Cuca | apoiar no cajado + lamparina | rot 1 (corpo), lamparina: brilho alfa 0,1-0,25 | 3,4 (corpo), 1,6 (brilho) | `phase` | Velha e astuta; balanço quase imperceptível, apoiada. A lamparina pulsa. Lamparina separada exigiria D (1.2); com A+B só o corpo inclina e o brilho (círculo atrás) pulsa | resolução, prévia |
| Caipora | respirar + pisadinha | esc 0,02, y 0,02 (pisadinha) | 1,6 | `phase` | Protetora, arisca; pisadinha ocasional (1 a cada 3 ciclos) | resolução, prévia |
| Boi-bumbá | balançar de dança | rot 2, y 0,02 | 1,4 | `phase` | Festivo; gingado de folguedo, balanço a cada meio tempo | resolução, prévia |
| Negrinho montado | respirar do cavalo + capa | esc 0,02, rot 1 | 2,2 | `phase` | Sereno, guardião; o cavalo respira e a figura balança pouco | resolução, prévia |

Observação: `Guardians.GUARDIANS` tem 13 entradas (curupira, mula, caramelo, cobra, et_varginha, boto, saci, batatao, boitata, galafuz, iara, lobisomem, mae_de_ouro). Cuca, Caipora, Boi-bumbá e Negrinho ainda só têm arte e entrada no catálogo (`arte.json`), sem linha em `guardians.gd` (aguardam P32 a P41). A tabela de idle é por `id` do catálogo de arte, então já pode incluí-los.

### Invasores (7 em `enemies.gd`)

Invasor sempre tem tom mais "duro" e mecânico que o guardião: amplitude menor, período mais regular e quase nunca com brilho. Para não parecer que vai agir, o idle dos invasores é de espera/inquietude, nunca de avanço.

| Personagem | Tipo | Amplitude | Período (s) | Defasagem | Personalidade e leitura | Quieto quando |
| --- | --- | --- | --- | --- | --- | --- |
| Lenhador (F) | respirar pesado | esc 0,015 (se a folha não cobrir) | 2,6 | `phase` (id) | Rude, pesado; tem folha 8 fps | resolução, prévia, condenado |
| Grileiro (F) | olhar em volta: balanço | rot 1,5 | 3,0 | `phase` | Dissimulado; balanço curto como quem vigia | idem |
| Turista (F) | balançar distraído | rot 1,5, y 0,01 | 2,2 | `phase` | Distraído e curioso; vira de um lado a outro | idem; atenção: ele desliza (movimento do jogo): idle pausa quando `vis` não é casa inteira |
| Trator (F) | vibrar de motor | y 0,004 (tremor), esc 0,008 | 0,25 | `phase` | Pesado e imóvel (regra: nunca se move). Tremor mínimo de motor ligado; amplitude minúscula | idem |
| Garimpeiro | respirar + peneirar | rot 1,5, y 0,01 | 2,0 | `phase` | Cansado, obstinado; balanço de quem peneira | idem |
| Drone | flutuar (hover) | y -0,05 a 0,0, rot 1 | 1,1 (rápido) | `phase` | Máquina que paira; vai e vem curto, com pequeno tremor (soma 0,3 s, 0,01) | idem; nunca com brilho |
| Influencer | pose de selfie | rot 1,5, esc 0,015 | 2,4 | `phase` | Vaidoso; inclina a cabeça, como se posasse | idem |

Todos os 7 invasores e os guardiões que flutuam (Galafuz, Mãe-de-Ouro, Drone) mantêm os pés ancorados em y = `GROUND`; a "altura" do voo é offset, e a sombra reage.

## 3. Desempenho em celular

- Relógio global único: `BoardArt.clock` já existe e é compartilhado por todos os atores; `idle_pose(id, clock, phase)` é uma função pura de `t`. Nada de `Tween` por peça (36 casas = 36 tweens vivos, alocação, GC e perda de determinismo); nada de `AnimationPlayer`, `AnimatedSprite2D` nem nós novos. O `draw_actor` continua sendo o único ponto de desenho.
- Redesenho: hoje `advance` devolve `true` a 8 Hz. Idle em 8 Hz fica serrilhado (pulo e flutuar em 8 quadros por segundo parecem "engasgados"). Proposta: taxa própria `IDLE_REDRAW_HZ` (20 Hz padrão, 30 Hz ou 60 Hz em modo "alto"; 12 Hz no modo economia), usada apenas se houver pelo menos um ator animado na tela, e `advance` devolve `true` só quando o quadro de idle muda. Se nenhum ator tiver idle (fase só com fichas, ou "reduzir movimento" ligado), mantém os 8 Hz atuais.
- Custo por quadro com 36 casas: o tabuleiro tem 6×6 e, no máximo, algo como 12 atores visíveis (guardiões posicionados + invasores). `idle_pose` = 2 a 4 `sin`/`cos` por ator + montagem de `Transform2D`: microssegundos. A parte cara é o `_draw` inteiro do tabuleiro (36 pisos, moldura, atores): redesenhá-lo a 20 Hz custa mais que o idle em si. Mitigação: estimar com `bash tools/godot.sh fps cap1 --sem-vsync` (ver nota abaixo) antes e depois; limite aceitável: queda < 10% na folga acima de 60 FPS, e `_draw` < 4 ms em celular de entrada.
- Opção de ouro se o `_draw` do tabuleiro pesar: desenhar os atores em um `Node2D` filho (camada própria) para que o piso e a moldura (estáticos) não sejam refeitos. É uma mudança maior (outro arquivo, ordem de desenho); só se a medição pedir.
- Shader (1.2 C), se entrar, é 1 `ShaderMaterial` compartilhado; um uniform global por `RenderingServer.global_shader_parameter_set` com o relógio (uma chamada por quadro, não por ator).
- Desligar:
  1. Ajuste novo `Settings.movimento: bool = true` ("Movimento dos personagens") na tela Ajustes, junto de `tremor`, persistido em `user://ajustes.cfg` (compatível: ausente = ligado). Desligado: `idle_pose` devolve pose neutra (identidade) e `advance` volta aos 8 Hz.
  2. Economia de bateria: na primeira versão, só o toggle manual; opcionalmente reduzir para 12 Hz quando `OS.get_power_state()` indicar bateria baixa (Android) e `Engine.max_fps` for reduzido. Detecção automática é opcional e fica para depois.
  3. Tela não ativa: `board.gd` já testa `is_visible_in_tree()`; somar `get_tree().paused` e as notificações `NOTIFICATION_APPLICATION_PAUSED`/`FOCUS_OUT` (Android/iOS) para zerar o relógio de idle (não avançá-lo). Janela minimizada no desktop: `NOTIFICATION_WM_WINDOW_FOCUS_OUT`.
  4. Tempo: o `delta` de `advance` já vem multiplicado pelo `Engine.time_scale` (2x da resolução). Para o idle, usar um relógio próprio `idle_clock` que avança com `delta / Engine.time_scale` (isto é, em segundos reais), senão o velocidade 2x faz os personagens "respirarem" dobrado, parecendo agitação.

## 4. Regras para não atrapalhar

1. Legibilidade: a amplitude máxima de y é 0,08 casa, escala máxima 3% e rotação máxima 3 graus (tudo da tabela está abaixo disso). A casa de destino e o alcance (setas, grade) são desenhados por cima e nunca se movem. A vida do invasor (`_draw_life`) e as marcas do guardião (`_draw_guardian_marks`) ficam fixas, fora da pose, para o jogador ler HP e direção sem tremer.
2. Nada que pareça ação ou dano: nenhum avanço em direção ao alvo (isso é `punch` "act"), nenhum tremor lateral rápido (isso é "hit"), nenhum vermelho ou piscar. Brilho só quente suave e baixo, nunca branco nem vermelho (o vermelho é dano). O Trator, por regra, não se move: só vibra 0,004 casa a 4 Hz.
3. O idle é somado por último a `offset`/`stretch`/`rot` mas com peso `idle_weight = 1 - max(punch, cheer)`: durante golpe, ação ou comemoração o idle fica em 0 (sem soma) e volta com suavização de 0,15 s. Assim `hit` e `act` ficam idênticos aos de hoje.
4. Pausa durante a resolução e a prévia: `look["idle"] = false` quando `board.resolving` ou `previewing()`; o idle de todos congela na pose neutra (peso 0, com rampa de 0,15 s, para não "saltar"). Também congela: invasor condenado ou atordoado (estado derivado dos eventos que a UI já guarda em `e`; confirmar os nomes com o designer: a tabela só pede um flag `still`), invasor em movimento (`vis` fracionário) ou em voo (`rot != 0`), guardião arrastado (`drag_ghost`), `hint` (fantasma de dica) e telas de vitória/derrota (nada de "dançar" sobre a derrota; na vitória vale a comemoração `cheer`, que já existe).
5. Determinismo: tempo só na interface. `idle_pose` é função pura do relógio de `BoardArt`, e esse relógio só avança por `advance(delta)`. Nenhuma linha em `scripts/rules*.gd`, `Rules.resolve`, `solve`, validate, goldens ou hash. Nada de `randf`; a defasagem é determinística (`phase` pela casa ou id).
6. Capturas de playtest estáveis: `BoardArt.idle_frozen := true` (ou `idle_clock` fixo em 0) ligado pelos scripts `tools/` de playtest e por testes; com isso `idle_pose` devolve neutra e as imagens ficam idênticas às de hoje. As capturas de vídeo do P37 ligam o idle de propósito.
7. "Reduzir movimento": se o Marco aceitar, respeitar também a configuração de acessibilidade do sistema quando houver (Android `Settings.Global.ANIMATOR_DURATION_SCALE == 0`; no Godot não há API direta, por isso só o ajuste do próprio jogo na primeira versão).

## 5. Data-driven

Em `data/arte.json`, por personagem, campo opcional `idle` e, quando há brilho, `brilho`:

```json
"boitata": {
  "arquivo": "...", "quadro": [512, 459], "quadros": 1, "pivo": [262, 430], "altura": 1.05,
  "idle": {"tipo": "chama", "amplitude": 0.03, "periodo": 1.3, "defasagem": 0.3, "rot": 2.0},
  "brilho": {"cor": [1.0, 0.6, 0.15], "alfa": [0.12, 0.25], "periodo": 0.7}
}
```

- `tipo`: tabela fixa no código (`respirar`, `pulinho`, `ondular`, `chama`, `flutuar`, `balanco`, `vibrar`, `nenhum`); cada tipo define quais componentes usa (y, escala, rot, x). Os campos extras (`amplitude`, `periodo`, `defasagem`, `rot`) sobrescrevem o padrão do tipo. Valores desconhecidos caem em `nenhum`.
- `ArtCatalog` ganha `idle(id) -> Dictionary` (com padrão `{}`) e `glow(id)`; não muda `has_art`/`frame_region`. Sem o campo: pose neutra (fallback), igual a hoje.
- O solucionador, o validador, o gerador, `Rules`, as fases e o salvamento não sabem do campo: só `art_catalog.gd` lê o JSON e só `board_art.gd` desenha. `bash tools/godot.sh validate`, `determinism` e `hints` não mudam, e `data/hint_examples.json` continua válido.
- Os tipos e valores iniciais ficam como tabela única, escrita a partir da seção 2 deste documento, para o level-designer ou o diretor-arte ajustar sem código.

## 6. Testes necessários (tests/test_idle.gd, ~12 testes)

1. Catálogo: todo `id` em `arte.json["personagens"]` tem `idle` com `tipo` válido (ou `nenhum` explícito); todo guardião e invasor de `scripts/data` tem entrada no catálogo.
2. Valores sãos: amplitude y <= 0,08; escala <= 0,03; rot <= 3 graus; período entre 0,2 e 6 s; defasagem finita; brilho: alfa em [0, 0,3].
3. Fallback: personagem sem campo `idle`, `idle` com tipo desconhecido ou valor negativo/NaN: pose neutra, sem erro.
4. Pureza: `idle_pose(id, t, phase)` é igual para o mesmo `t`; periódica (pose(t) == pose(t + período) com tolerância); pé ancorado (offset y <= 0 para voar, escala em torno dos pés: a base não desce).
5. Relógio congelado: com `idle_frozen`, `idle_pose` é neutra e `draw_actor` produz a mesma imagem (transformação) que hoje; golpe e ação com peso 0 do idle ficam idênticos aos valores atuais (`test_arte.gd`/`test_interface_arte.gd` seguem verdes sem alterar).
6. Pausa: com `resolving`, `previewing`, condenado, atordoado, em voo, em movimento: peso 0.
7. Reduzir movimento: com `movimento = false`, neutra e `advance` volta a 8 Hz; `Settings` salva e carrega o campo (ausente = ligado); `advance` não pede redesenho se não há ator animado.
8. Defasagem: dois atores do mesmo tipo com `phase` diferente têm poses diferentes no mesmo `t`.
9. Tempo real: `idle_clock` não avança com `Engine.time_scale` (2x produz a mesma pose por segundo real).
10. Determinismo das regras: `determinism` e os goldens continuam com o mesmo SHA; nenhum arquivo `scripts/rules*.gd` alterado (verificar por diff no gate do revisor).
11. Playtest: capturas de `playtest cap1` idênticas (hash dos PNG) com o idle congelado.
12. Desempenho (medição, não teste): `bash tools/godot.sh fps cap1 --sem-vsync` antes e depois, relatado pelo qa-runner.

## 7. Estimativa

- Arquivos: `scripts/ui/idle_motion.gd` (novo, ~150 linhas: tabela de tipos e `idle_pose`), `scripts/ui/board_art.gd` (integra em `draw_actor`, sombra, brilho, relógio e taxa), `scripts/ui/art_catalog.gd` (`idle()` e `glow()`), `scripts/board.gd` (passa `idle`/`still` em `look`; pausa), `scripts/ui/settings.gd` e `settings_screen.gd` (ajuste), `data/arte.json` (campos), `tests/test_idle.gd` (novo), `tools/` do playtest (congelar o relógio). Sem mudança em `rules*`, `levels`, `data/levels`.
- Etapas: (1) designer-regras: nada (não há regra); diretor-arte confere a tabela da seção 2 contra o estilo; (2) test-writer: testes da seção 6; (3) dev-gdscript: `idle_motion.gd` + catálogo + integração; (4) dados em `arte.json`; (5) ajuste "Movimento dos personagens"; (6) medição de FPS e vídeo; (7) revisor.
- Complexidade: média-baixa para A+B (1 dia de dev + 1 de ajuste fino de amplitudes olhando vídeo); +1 dia se entrar shader (C); a camada própria de atores (3 acima) é média e só se a medição pedir.
- Riscos: (a) FPS em celular fraco por redesenhar o tabuleiro todo a 20 Hz (mitigação: Hz configurável, medição, camada de atores); (b) idle em personagem que já tem folha dobra movimento (padrão: não somar); (c) parecer "ação" ou "dano" (limites da seção 4); (d) fadiga visual com 12 personagens mexendo juntos (defasagem + amplitude baixa); (e) cauda/chama/lamparina separadas não saem sem arte nova (expectativa do Marco: avisar que, sem recorte, é o corpo todo que balança, com brilho e sombra ajudando, e que o shader melhora a chama); (f) personagens em `guardians.gd` ainda por entrar (Cuca, Caipora, Boi-bumbá, Negrinho) dependem de P32 a P41 para aparecerem no jogo.

## 8. Onde entra: recomendação

O P37 ("animações por código") já cobre as assinaturas por ação de cada guardião (tween nas ações, com vídeos para o Marco aprovar) e depende do P36. O idle é independente da ação (usa o mesmo `draw_actor`, mas outro arquivo e outros testes) e é onde mais há risco de desempenho; misturar os dois alonga o P37 e mistura a revisão.

Recomendação: prompt próprio **P36b** (entre P36 e P37), só com o idle de corpo inteiro (A+B) para os 17 sem folha e para os 7 com folha só o brilho/sombra, mais o ajuste "Movimento dos personagens" e a medição de FPS. Razões: (1) o P37 então herda um relógio de idle e um `idle_weight` prontos, e a ação passa a pesar o idle em 0 sem retrabalho; (2) a medição de desempenho (item 3) acontece antes de empilhar os tweens do P37; (3) o Marco vê o resultado cedo e decide se quer shader ou recortes (C e D) como P37b. A ordem na fila fica: P36 → P36b → P37 → A1 → P38. P37 passa a depender de P36b.
