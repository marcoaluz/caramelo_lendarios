# Roteiro de teste humano (5 pessoas)

> **Roteiro: P32.** O roteiro de 8 pessoas em duas rodadas (`docs/PLANO_EVOLUCAO.md`, Etapa 1)
> substitui o de 5 pessoas abaixo no P32. A telemetria que ele usa está no fim deste arquivo
> ("Telemetria local: formato exato", P27).

Objetivo: ver se alguém sem explicação entende o jogo, quer mais fases e volta por 3★.

## Preparação (quem conduz)

- Jogo em celular ou em tela 720x1280. Antes de cada pessoa, apagar `user://perfil.cfg`, `user://progresso.cfg` e `user://ajustes.cfg` (o `progresso.cfg` é migrado pelo jogo; o `ajustes.cfg` pode ter `debug=true`, que libera todas as fases). No PC, o `user://` fica em `%APPDATA%\Godot\app_userdata\Caramelo e os Lendários\` (nome em `config/name` do `project.godot`).
- Não explique regras, não mostre a tela de ajuda, não aponte soluções.
- Se a pessoa pedir ajuda, responda só: "Joga aí como você achar melhor."
- Deixe a pessoa jogar sozinha até ela dizer que parou.
- Anote tudo na tabela do fim, sem interpretar na hora.

## Roteiro

1. Entregue o aparelho e diga só: "Esse é um jogo de puzzle. Joga aí."
2. Cronometre desde o início até o **primeiro Resolver** apertado.
3. Anote em que fase e em que momento a pessoa travou (ficou parada mais de 1 minuto sem tocar, ou desistiu).
4. Anote cada fase que a pessoa repetiu (jogou de novo depois de vencer ou de perder).
5. Quando a pessoa parar, pergunte uma vez: "Quer mais fases?" e anote a resposta literal.
6. Dia seguinte (ou uma hora depois, se não for possível): pergunte "Quer jogar de novo?" e anote se ela voltou para tentar 3★.

Não pergunte mais nada além disso.

## Critério de aceite

- **4 de 5** pessoas pedem mais fases.
- **3 de 5** pessoas voltam para tentar 3★.

Se não atingir, não ajuste as fases sem registrar em `docs/DECISOES.md` o que foi observado.

## Tabela de anotação

| Pessoa (código) | Data | Tempo até o 1º Resolver (min:s) | Onde travou (fase e momento) | Fases repetidas | Pediu mais fases? (sim/não) | Voltou para 3★? (sim/não) | Observações |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | | | | | | | |
| 2 | | | | | | | |
| 3 | | | | | | | |
| 4 | | | | | | | |
| 5 | | | | | | | |

Resultado: pedem mais fases ____ de 5 · voltam por 3★ ____ de 5 · critério atingido? (sim/não)

---

## Telemetria local: formato exato (P27)

Mede no aparelho o que o teste com pessoas precisa. **Nada sai do aparelho**: sem rede, sem dado
pessoal. Interface, não regra: `scripts/ui/telemetry.gd` (nada em `scripts/rules*.gd`).

### T1. Como exportar (quem conduz)

1. Ajustes → `Exportar dados do teste`. O texto é copiado (`DisplayServer.clipboard_set`) e
   aparece num painel rolável com a linha `Copiado para a área de transferência.` acima dele
   (essa linha não faz parte do texto copiado).
2. Cole o texto numa mensagem/arquivo com o código da pessoa (ex.: `P3`). O jogo não pede nem guarda
   o código.
3. Antes da próxima pessoa: Ajustes → `Apagar dados do teste` → confirmação
   `Apagar os dados do teste? O progresso do jogo não muda.` com `Apagar` e `Cancelar`.
4. No PC o arquivo fica em `%APPDATA%\Godot\app_userdata\Caramelo e os Lendários\telemetria.cfg`.

| Medida do plano (Etapa 1) | Linha do texto exportado |
| --- | --- |
| Tempo até o 1º RESOLVER | `tempo até o 1º RESOLVER:` (e `1º RESOLVER:` de cada sessão) |
| Trava (> 5 derrotas na mesma fase) | `travou (mais de 5 derrotas):` e `onde travou:` |
| Repete por vontade (volta a fase vencida e sobe estrela) | `repetiu por estrelas:` e `subiu estrelas` por fase |
| Explica a derrota (resposta × eventos) | linhas `derrota na tentativa N:` (quem sobrou, com vida) |
| Dicas | `dicas usadas:` e `dicas` por fase |
| Pular animação | `pular animação:` e `pular animação` por fase |
| Fases jogadas | `fases jogadas:` e uma linha `fase …` por fase |

As medidas "Entende habilidades", "Interesse" e "Decide × faz conta" são de observação/entrevista
(roteiro do P32), não de telemetria.

### T2. Ligar, desligar, apagar

- Ajuste `Registrar dados do teste: ligado` / `Registrar dados do teste: desligado`, em
  `user://ajustes.cfg`, seção `ajustes`, chave `telemetria` (bool, **padrão `true`**; valor de outro
  tipo = `true`). Fica fora do `telemetria.cfg` para sobreviver ao Apagar.
- **Desligado:** todo gancho é ignorado e o arquivo não é lido para gravar nem escrito. Exportar e
  Apagar continuam funcionando. Desligar no meio de uma visita descarta a visita aberta (sem
  segundos). Ligar no meio do jogo começa uma sessão nova naquele instante (T5).
- **Apagar:** remove `user://telemetria.cfg`, zera a memória, descarta a visita aberta e começa uma
  sessão nova agora (sessão 1, data de hoje, `primeiro_resolver = -1`), se ligado. Nunca toca em
  `perfil.cfg`, `progresso.cfg` nem `ajustes.cfg`. Depois de Apagar, o arquivo só reaparece no
  primeiro gancho que grava; a sessão nova existe em memória até lá.

### T3. Arquivo `user://telemetria.cfg` (ConfigFile, seção única `telemetria`)

| Chave | Tipo | Conteúdo |
| --- | --- | --- |
| `versao` | int | sempre `1` |
| `sessoes_total` | int ≥ 0 | sessões iniciadas desde o último Apagar (continua contando depois do limite) |
| `sessoes` | Array de Dictionary | as **100 primeiras** sessões, em ordem; depois disso não entram mais |
| `fases` | Array de Dictionary | uma entrada por id, na ordem da **primeira abertura**; no máximo 400 (a 401ª fase nova é ignorada; as que já existem continuam somando) |

Entrada de `sessoes`:

| Chave | Tipo | Quando muda |
| --- | --- | --- |
| `data` | String `AAAA-MM-DD` | no início da sessão, pelo relógio (`today()`) |
| `primeiro_resolver` | int ≥ -1 | `-1` no início; no 1º RESOLVER válido da sessão vira `floori(agora − início da sessão)`; nunca muda depois |

Entrada de `fases`:

| Chave | Tipo | Quando muda |
| --- | --- | --- |
| `id` | String não vazia | criada no 1º "abrir fase" daquele id |
| `tentativas` | int ≥ 0 | +1 a cada RESOLVER válido |
| `derrotas` | int ≥ 0 | +1 a cada resultado de derrota |
| `vitorias` | int ≥ 0 | +1 a cada resultado de vitória |
| `estrelas` | int 0..3 | melhor estrela **vista pela telemetria** (não lê o perfil) |
| `segundos` | int ≥ 0 | soma das visitas (T5) |
| `dicas` | int ≥ 0 | +1 a cada dica mostrada (T5) |
| `tentar_de_novo` | int ≥ 0 | +1 a cada "Tentar de novo" |
| `apos_vencer` | int ≥ 0 | +1 a cada RESOLVER válido com `estrelas ≥ 1` naquele momento |
| `subiu` | int ≥ 0 | +1 a cada vitória com `estrelas_antes ≥ 1` e `s > estrelas_antes` |
| `pulou` | int ≥ 0 | +1 a cada resultado cuja resolução teve "Pular animação" apertado |
| `sobras` | Array de String | uma por derrota, as **20 mais recentes** (a 21ª tira a mais antiga); texto pronto da T6 sem o recuo, ex. `derrota na tentativa 2: grileiro 1 (2,4)` |

O total de dicas **não é gravado**: é a soma de `dicas` na exportação.

**Quando gravar:** o arquivo inteiro é salvo (`ConfigFile.save`) logo depois de cada gancho que mudou
algo (início de sessão, abrir, RESOLVER, resultado, dica, tentar de novo, sair, pausar). Falha ao
salvar é ignorada em silêncio (o jogo segue; nada na tela).

### T4. Leitura e arquivo corrompido

1. Arquivo ausente: começa vazio (`sessoes_total = 0`, listas vazias). Não é erro.
2. `ConfigFile.load` diferente de `OK` (exceto ausente), `versao` que não é o int `1`, ou `sessoes`
   / `fases` que não são Array: **recomeça do zero** sem travar e sem mensagem; o arquivo ruim é
   sobrescrito na próxima gravação. Nada de cópia de segurança.
3. Entrada de lista com qualquer chave faltando, de tipo errado (int tem de ser `int`, não float)
   ou fora da faixa: **só essa entrada** é descartada; as outras ficam. `id` repetido: fica a
   primeira. `sobras` com mais de 20: ficam as 20 últimas. `sessoes_total` inválido ou menor que o
   número de sessões guardadas: vira o número de sessões guardadas.
4. Depois de ler, o início de sessão roda normalmente (T5).

### T5. Ganchos

Relógio injetável: `setup(path: String, now_s: Callable, today: Callable)`. `now_s()` devolve
segundos (float, monotônico); `today()` devolve `AAAA-MM-DD`. Padrão no jogo:
`Time.get_ticks_msec() / 1000.0` e `Time.get_date_string_from_system()`. Os testes passam um
relógio falso (variáveis que o teste avança). Só a telemetria lê o relógio; nada de relógio em regra.

Estado em memória (não gravado): `inicio_sessao` (float), `visita` (id aberto ou `""`),
`inicio_visita` (float), `pulou_agora` (bool).

| Gancho | Onde chamar | Efeito |
| --- | --- | --- |
| início de sessão | ao abrir o app (depois de ler o arquivo), ao ligar o ajuste e depois de Apagar | `sessoes_total += 1`; se há < 100 sessões guardadas, acrescenta `{data: today(), primeiro_resolver: -1}`; `inicio_sessao = now_s()` |
| **abrir fase** (id) | `start_level`, `start_infinite`, `start_daily` (não em `show_daily_saved`) | se há visita aberta, fecha antes (como **sair**); cria a entrada do id se não existe (zerada); `visita = id`, `inicio_visita = now_s()` |
| **RESOLVER** | em `resolve()`, **depois** das recusas ("Posicione pelo menos um guardião.", ET esperando alvo) e antes da animação, nos 3 modos | sem visita: nada. Se `primeiro_resolver` da sessão atual é -1, grava `floori(now_s() − inicio_sessao)`; `tentativas += 1`; se `estrelas ≥ 1`, `apos_vencer += 1`; `pulou_agora = false` |
| "Pular animação" | em `skip_animation()` quando `busy` (o botão) | `pulou_agora = true` (não grava). O modo `instant` dos testes **não** conta |
| **resultado** (win, s, enemies) | depois de `_end_anim()`, antes de mostrar o painel, nos 3 modos | sem visita: nada. `s` = estrelas mostradas (`Rules.stars`; no Desafio `result["stars"]`; derrota = 0). Vitória: `vitorias += 1`; se `estrelas ≥ 1` e `s > estrelas`, `subiu += 1`; `estrelas = max(estrelas, s)`. Derrota: `derrotas += 1` e acrescenta em `sobras` a linha da T6 com `N = tentativas` atual. Se `pulou_agora`, `pulou += 1`. Por fim `pulou_agora = false` |
| **dica** | em `use_hint()`, só na linha que põe uma marca **nova** (`board.hint = target...`) | `dicas += 1`. Não conta: "Sem dica para esta fase.", "tire … do tabuleiro", a mesma marca de novo, painel de ganhar dica aberto |
| **tentar de novo** | `retry()` (botão "Tentar de novo" do painel) | `tentar_de_novo += 1` |
| **sair** | `leave()` (todos os "Voltar") | sem visita: nada. `segundos += clampi(floori(now_s() − inicio_visita), 0, 1800)`; `visita = ""` |
| pausar / retomar | `NOTIFICATION_APPLICATION_PAUSED` e `NOTIFICATION_WM_CLOSE_REQUEST` / `NOTIFICATION_APPLICATION_RESUMED` | pausar: soma o trecho aberto como em **sair**, mas guarda o id; retomar: se havia id, `inicio_visita = now_s()` de novo. Não mexe em mais nada |

Regras gerais:
- "Próxima fase" = **abrir** a nova (que fecha a anterior). Voltar à mesma fase depois de sair abre
  visita nova no mesmo id (os números somam).
- Teto de 1800 s **por trecho** (aparelho esquecido aberto não estraga a média).
- Resultado sem RESOLVER antes (não deveria acontecer) é aplicado do mesmo jeito; RESOLVER sem
  resultado (app fechado no meio) deixa `tentativas > vitorias + derrotas`. Ambos são aceitos.
- **Não grava** com Modo Teste valendo na tela (`_testing()` verdadeiro: o Poder é artificial) nem no
  sandbox: nesses casos **abrir fase** não é chamado, e sem visita os outros ganchos não fazem nada.
  Fase aberta pelo `debug` grava normalmente. Desafio do Dia e Modo Infinito ignoram o Modo Teste e gravam sempre (o Poder deles é fixo; decisão registrada em DECISOES).
- Ids: campanha = `level["id"]` (`c1-01`); Desafio do Dia = a data do desafio (`2027-01-05`,
  `daily_date`); Infinito = `inf-%04d` (`inf-0007`). Um id nunca se mistura com outro modo.
- Desafio: `Daily.make_result` hoje devolve só as posições (`alive`); o dev passa a lista
  `enemies` do `Rules.resolve` de dentro dele para o gancho (acrescentar a chave `enemies` no
  resultado; não muda o texto de compartilhamento).

### T6. Invasores que sobraram (por derrota)

Entrada: `result["enemies"]` do **estado final de `Rules.resolve`** (nunca do tabuleiro animado).
1. Filtra `alive == true`.
2. Ordena por `pos.y`, depois `pos.x`, depois `id` (empate na mesma casa).
3. Cada um vira `<type> <hp> (<x>,<y>)` — `type` é o id do invasor (`lenhador`, `grileiro`,
   `turista`, `trator`, `garimpeiro`, `drone`, `influencer`), `hp` a vida que sobrou (escudo não
   entra), `x,y` a casa final, contando de 0.
4. Linha: `derrota na tentativa N: ` + itens unidos por `; `. Lista vazia (não deveria haver
   derrota sem sobrevivente): `derrota na tentativa N: -`.

### T7. Texto exportado (formato fixo)

Linhas separadas por `\n`, **sem `\n` no fim**, sem linha em branco, nesta ordem:

```
Caramelo e os Lendários · dados do teste
formato: 1
sessões: <sessoes_total>
sessão <i>: <data>, 1º RESOLVER: <n> s          (uma por sessão guardada; "-" no lugar de "<n> s" se -1)
tempo até o 1º RESOLVER: <n> s                  (da sessão 1; "-" se não há sessão ou se for -1)
onde travou: <id>, derrotas <n>                 (mais derrotas; empate = a primeira na ordem; "-" se nenhuma derrota)
travou (mais de 5 derrotas): <id>, <id>         (derrotas > 5, na ordem; "-" se nenhuma)
repetiu por estrelas: sim, <id>, <id>           (subiu > 0, na ordem; "não" se nenhuma)
dicas usadas: <soma de dicas>
pular animação: <soma de pulou>
fases jogadas: <fases com tentativas ≥ 1>
fase <id>: tentativas <n>, derrotas <n>, vitórias <n>, estrelas <n>, segundos <n>, dicas <n>, tentar de novo <n>, após vencer <n>, subiu estrelas <n>, pular animação <n>
  derrota na tentativa <N>: ...                 (as sobras da fase, 2 espaços de recuo, da mais antiga à mais nova)
fim
```

(Os comentários entre parênteses acima não fazem parte do texto.) Uma linha `fase` para **cada**
entrada de `fases`, mesmo com 0 tentativas. Sem fases: nenhuma linha `fase`, direto `fim`. Sem
sessões: nenhuma linha `sessão <i>`.

Só entram: as datas `AAAA-MM-DD` das sessões, ids de fase, contagens, segundos, tipos/vida/casa de
invasor. Nada mais.

### T8. Proibido

`OS.get_unique_id`, `OS.get_model_name`, `OS.get_processor_name`, `OS.get_environment`, nome,
e-mail, conta, localização, hora do dia (só a data), qualquer rede (`HTTPRequest`, `HTTPClient`,
`StreamPeerTCP`, `TCPServer`, `PacketPeerUDP`, `WebSocketPeer`, `WebRTC*`, `JavaScriptBridge`), envio
automático e gravação fora de `user://telemetria.cfg` (e da chave `telemetria` do `ajustes.cfg`).

### T9. Casos de teste (≥ 13)

Relógio falso: `t` (segundos) e `d` (data), avançados pelo teste. Caminho temporário em `user://`.
"vitória s=N" / "derrota" = gancho RESOLVER seguido do gancho resultado; `enemies` montado à mão
quando o caso não diz `Rules.resolve`. "Abrir" sem id = `c1-01`.

| # | Entrada | Saída esperada |
| --- | --- | --- |
| 1 | Início em t=0; abrir `c1-01` t=10; RESOLVER t=47; RESOLVER t=200. Nova instância lê o arquivo, início t=0 `d=2027-01-05`; RESOLVER t=30 | sessão 1 `primeiro_resolver = 47` (não 200); sessão 2 = 30; `sessoes_total = 2` |
| 2 | Abrir `c1-02`; derrota, derrota; abrir `c1-03`; derrota | `c1-02` derrotas 2, tentativas 2; `c1-03` derrotas 1; `onde travou: c1-02, derrotas 2` |
| 3 | Abrir `c1-01`; vitória s=2; vitória s=1 | vitorias 2, estrelas 2, subiu 0, apos_vencer 1 |
| 4 | Abrir `c1-01`; vitória s=1; sair; abrir `c1-01`; vitória s=3 | subiu 1, apos_vencer 1, estrelas 3; texto `repetiu por estrelas: sim, c1-01` |
| 5 | Abrir `c1-01`; vitória s=2; vitória s=2 | subiu 0 (igual não conta); `repetiu por estrelas: não` |
| 6 | Dica em `c1-01` ×2, em `c1-02` ×1; em `use_hint`: mensagem "tire … do tabuleiro" e mesma marca de novo | dicas 2 e 1; `dicas usadas: 3`; as duas recusas não somam |
| 7 | Ajuste desligado; início, abrir, RESOLVER, resultado, dica, sair | arquivo **não existe** depois; ligar de novo: `sessoes_total = 1`, t do início = t do ligar |
| 8 | Com dados e `perfil.cfg` salvo; Apagar | `telemetria.cfg` ausente; `perfil.cfg` com bytes idênticos; export: `sessões: 1`, `fases jogadas: 0`, sem linhas `fase` |
| 9 | Snapshot (abaixo) | texto exportado **idêntico** ao bloco |
| 10 | Arquivo = `[[[lixo`; depois `versao=2`; depois `fases` com 1 entrada válida + 1 com `tentativas=1.5` | lixo e versao 2: sem travar, `sessoes_total = 1` (só a nova), listas vazias, arquivo regravado válido; o 3º: fica só a entrada válida |
| 11 | Abrir `2027-01-05` (Desafio) e `inf-0007` (Infinito), RESOLVER e resultado em cada | linhas `fase 2027-01-05: …` e `fase inf-0007: …`, separadas; nada em `c1-…` |
| 12 | Varredura de `scripts/` (texto) | nenhum `OS.get_unique_id`; nenhuma classe de rede da T8; `telemetry.gd` sem `get_model_name`, `get_processor_name`, `get_environment`, `get_time`, `get_datetime` |
| 13 | Fase de teste mínima no formato de `data/levels` (`map` 6×`"......"`, `hand` vazio, `par` 1), `enemies` [lenhador (4,3), grileiro (1,0), trator (0,3)]; `Rules.resolve` com `placements = []`, poder 1; resultado derrota com esse `enemies` | sobras: `derrota na tentativa 1: grileiro 2 (1,0); trator 3 (0,3); lenhador 1 (4,3)` |
| 14 | `enemies` à mão: {id 0 grileiro hp 1 (2,4) vivo}, {id 1 lenhador hp 0 (5,1) **morto**}, {id 2 turista hp 2 (0,4) vivo}, {id 3 drone hp 1 (3,1) vivo}, {id 4 lenhador hp 1 (3,1) vivo} | `derrota na tentativa 1: drone 1 (3,1); lenhador 1 (3,1); turista 2 (0,4); grileiro 1 (2,4)` (morto fora; empate de casa por id) |
| 15 | Abrir; 3 resoluções: 1ª com "Pular animação", 2ª sem, 3ª com o botão apertado 2× | pulou 2; `pular animação: 2`; resolução com `instant` e sem o botão: pulou não muda |
| 16 | Abrir `c1-01` t=0, sair t=2500; abrir `c1-01` t=3000; abrir `c1-02` t=3040 | `c1-01` segundos 1800 + 40 = 1840 (abrir fecha a anterior) |
| 17 | Abrir t=0; pausar t=100; retomar t=5000; sair t=5030 | segundos 130 |
| 18 | 21 derrotas na mesma fase | derrotas 21; `sobras` com 20, a 1ª é `derrota na tentativa 2: …`; `travou (mais de 5 derrotas): <id>` |
| 19 | Modo Teste ligado na campanha (e fase do sandbox): abrir, RESOLVER, resultado | nenhuma entrada de fase criada |

**Snapshot (caso 9).** Sem arquivo, ligado.
Sessão 1 (`d = 2027-01-04`): início t=0 · abrir `c1-01` t=10 · RESOLVER t=47 · resultado derrota
(enemies: lenhador hp 1 (1,3) vivo) · tentar de novo t=60 · RESOLVER t=75 · "Pular animação" ·
resultado vitória s=1 · sair t=80 · abrir `c1-02` t=90 · dica t=100 · RESOLVER t=130 · resultado
derrota (grileiro hp 1 (2,4) id 0; turista hp 2 (0,4) id 1) · tentar de novo t=135 · RESOLVER t=140 ·
resultado derrota (grileiro hp 1 (2,4)) · sair t=150 · abrir `c1-01` t=160 · RESOLVER t=170 ·
resultado vitória s=3 · abrir `inf-0007` t=185 · RESOLVER t=200 · resultado vitória s=2 · sair t=212.
Sessão 2 (nova instância lê o arquivo, `d = 2027-01-05`): início t=0 · abrir `2027-01-05` t=5 ·
RESOLVER t=45 · "Pular animação" · resultado derrota (drone hp 1 (3,1)) · sair t=70.

```
Caramelo e os Lendários · dados do teste
formato: 1
sessões: 2
sessão 1: 2027-01-04, 1º RESOLVER: 47 s
sessão 2: 2027-01-05, 1º RESOLVER: 45 s
tempo até o 1º RESOLVER: 47 s
onde travou: c1-02, derrotas 2
travou (mais de 5 derrotas): -
repetiu por estrelas: sim, c1-01
dicas usadas: 1
pular animação: 2
fases jogadas: 4
fase c1-01: tentativas 3, derrotas 1, vitórias 2, estrelas 3, segundos 95, dicas 0, tentar de novo 1, após vencer 1, subiu estrelas 1, pular animação 1
  derrota na tentativa 1: lenhador 1 (1,3)
fase c1-02: tentativas 2, derrotas 2, vitórias 0, estrelas 0, segundos 60, dicas 1, tentar de novo 1, após vencer 0, subiu estrelas 0, pular animação 0
  derrota na tentativa 1: turista 2 (0,4); grileiro 1 (2,4)
  derrota na tentativa 2: grileiro 1 (2,4)
fase inf-0007: tentativas 1, derrotas 0, vitórias 1, estrelas 2, segundos 27, dicas 0, tentar de novo 0, após vencer 0, subiu estrelas 0, pular animação 0
fase 2027-01-05: tentativas 1, derrotas 1, vitórias 0, estrelas 0, segundos 65, dicas 0, tentar de novo 0, após vencer 0, subiu estrelas 0, pular animação 1
  derrota na tentativa 1: drone 1 (3,1)
fim
```

Conta do snapshot: `c1-01` segundos = (80−10) + (185−160) = 95; `c1-02` = 150−90 = 60; `inf-0007` =
212−185 = 27; `2027-01-05` = 70−5 = 65; sessão 2: 45−0 = 45. `onde travou`: `c1-02` tem 2 (as outras
≤ 1).
