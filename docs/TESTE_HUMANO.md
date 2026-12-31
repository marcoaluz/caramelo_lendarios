# Roteiro de teste humano (8 pessoas, 2 rodadas)

> **P32** (`docs/PLANO_EVOLUCAO.md` §6, Etapa 1, item 3). Substitui o roteiro de 5 pessoas do
> P20, que fica em "Histórico", no fim. A telemetria usada aqui está em "Telemetria local:
> formato exato" (P27). Quem marca R1 e R2 no STATUS é o Marco.

Objetivo: ver, sem explicação nenhuma, se a pessoa entende as habilidades, entende por que perdeu,
decide (em vez de chutar ou fazer conta) e quer continuar; e onde ela trava. Amostra pequena:
problema visto em **2 ou mais pessoas é real**; em 1, é hipótese.

## 1. Quem joga

- **8 pessoas diferentes**, cada uma joga uma rodada só.
- Perfis: **3 C** (casual de celular), **3 E** (puzzle ou estratégia), **2 F** (fora do nicho: não
  joga no celular nem puzzle).
- Ninguém da família do Marco, do projeto, nem quem já viu o jogo.
- **Rodada 1 (R1)**: 4 pessoas, perfis C, C, E, F. **Rodada 2 (R2)**: as outras 4, perfis C, E, E, F.
- Códigos: P1–P4 na R1, P5–P8 na R2. Nome nunca vai para tabela, arquivo nem relatório.
- Menor de 18 anos: só com autorização do responsável, que fica presente.
- Quando: **R1 depois do P32b** (o jogo novo começa em c1-01; se ainda abrir no Protótipo, não
  comece). **R2 depois do P38** (Etapas 3 e 4 prontas), com o mesmo roteiro.

## 2. Preparação (quem conduz)

Uma vez por rodada:
1. Mesmo build para as 4 pessoas; anotar o commit e a data. Celular Android (preferido) ou PC em
   janela 720x1280.
   - **Desde 2026-12-31 o build da R1 é o `caramelo_teste.apk` do P71** (pacote
     `com.gamedevm.caramelo.teste`), que traz tudo do P69 e do P70. Desinstale também o app antigo
     (`com.caramelo.lendarios.teste`).
   - **Build original da R1 = o do P69** (fase O): a `c1-03` é nova ("Todo mundo pra água!"), não a antiga
     "Fila de lenhadores".
   - **Aparelho limpo:** antes de instalar o build da R1, desinstale o app, para não herdar `Debug`
     nem `Modo Teste` salvos.
   - **Build de debug:** o APK de debug traz `OS.is_debug_build()` verdadeiro; por isso desinstalar
     antes é obrigatório (aparelho limpo), senão as opções de desenvolvimento podem aparecer.
   - **Licenças das fontes:** Baloo 2, Nunito e DejaVu Sans são OFL e não vão no pacote; antes de
     publicar, mostrar o crédito delas.
   - O build da R1 **esconde** as opções de desenvolvimento (`Modo de jogo`, `Arte` e `Debug`) e o
     botão `Sair`. O cartão `Dados do teste` (exportar a telemetria) **continua visível**.
2. Ensaio sozinho num perfil zerado: o jogo abre; o Início mostra `Continuar` com `A Mata · Fase 1`;
   `Jogar` abre a `Trilha`; Exportar dados do teste funciona. Depois, zerar de novo.
3. Só na R2: preparar o **perfil pronto em c2-01**: num perfil zerado (sem `debug`), **sem jogar
   o Treino**, vencer
   c1-01 a c1-20 com 3★ até o Cap. 2 abrir e a próxima fase ser c2-01; guardar uma cópia de
   `perfil.cfg` (e de `progresso.cfg`, se existir) numa pasta `perfil_c2/`. Não guardar
   `ajustes.cfg` nem `telemetria.cfg`.
4. Gravação de tela e das mãos (gravador do celular ou OBS no PC, câmera de cima). Rosto fora.
5. Cronômetro no aparelho de quem conduz e as tabelas da seção 6.

Antes de cada pessoa (**perfil zerado**):
- Android: Configurações → Apps → Caramelo e os Lendários → Armazenamento → **Limpar dados**
  (apaga perfil, progresso, ajustes e telemetria de uma vez).
- PC: com o jogo fechado, apagar `perfil.cfg`, `progresso.cfg`, `ajustes.cfg` e `telemetria.cfg`
  em `%APPDATA%\Godot\app_userdata\Caramelo e os Lendários\`.
- **Não abra o jogo antes da pessoa chegar.** Limpar dados já deixa o padrão (telemetria
  ligada, sem `debug`). A sessão 1 da telemetria começa quando o app abre, e o "tempo até o 1º
  RESOLVER" conta dali.

## 3. Sessão

1. Consentimento, antes de abrir o jogo: "Posso gravar a tela e as suas mãos? É só para eu rever
   o jogo depois; não aparece seu rosto nem seu nome." Sem consentimento: joga sem gravar e quem
   conduz anota mais.
2. Abra o jogo, entregue na tela inicial e diga **só**: **"É um jogo. Joga aí."** Comece o
   cronômetro.
3. Não explique regras, não mostre a Ajuda, não aponte nada. Qualquer pergunta da pessoa:
   "Joga aí como você achar melhor." (isso não é intervenção). Se ela abrir o `Treino`, deixe
   (não é intervenção) e anote `Treino mm:ss` abaixo da linha da pessoa na tabela (fora da contagem
   de intervenções); as metas contam igual.
4. **Intervenção**, só quando (a) a pessoa fica **3 min sem tocar** na tela ou (b) diz que vai parar
   porque não entende. Diga só: **"Toque num guardião e veja o que ele faria."** Anote minuto,
   fase e motivo (a ou b). Pode repetir; cada vez conta uma.
5. Aos **15:00**: **"Pode parar quando quiser."** Anote o minuto em que ela para.
   Continuou = minuto da parada − 15:00.
6. Teto: aos **30:00**, "Vamos parar aqui, obrigado." Continuou = 15 min (marcar "teto").
7. Assim que ela parar, **antes das perguntas**: exportar a telemetria (seção 5). (Rever a derrota
   na pergunta 1 pode gerar uma tentativa nova.)
8. Perguntas finais (seção 4).
9. **Só na R2 — sessão 2**: pausa de até 5 min. Feche o jogo, ponha a cópia de `perfil_c2/` no
   lugar do perfil (PC: copiar os arquivos para a pasta do `user://`; Android: só com build de
   teste e `adb`; se não der, a sessão 2 é no PC) e apague `telemetria.cfg` se existir. Abra o
   jogo, entregue e diga só **"Joga aí."** Itens 3 a 7 iguais, com o arquivo `R2_P<n>_s2.txt`.
   Perguntas: 1, 3 (com um guardião do Cap. 2 que ela usou), 4 e 5.

## 4. Perguntas finais (texto exato, nesta ordem; nada além delas)

1. Mostre de novo a última derrota dela (pela gravação; sem gravação, abra aquela fase e peça
   "Põe como estava e aperta Resolver") e pergunte: **"O que aconteceu aí?"**
   *Explicou* = cita quem sobrou ou o que faltou ("faltou acertar o grileiro", "o trator ficou com
   1") de acordo com a linha `derrota na tentativa N:` daquela fase na telemetria. Sem derrota na
   sessão: anotar "sem derrota" e pular.
2. **"O que o Caramelo faz?"** *Certo* = diz as duas ideias: ataca em linha **e** empurra.
3. **"E o [guardião que ela mais usou, fora o Caramelo] faz o quê?"** *Certo* = a ideia da tabela
   abaixo.
4. **"Teve fase em que você pensou e acertou? E uma que pareceu sorte ou conta?"** Anotar as fases
   (ou "não lembro").
5. **"De 1 a 5, quanto você sentiu que tomou decisões? 1 é 'fui tentando até dar', 5 é 'decidi
   cada jogada'."**

Anotar as respostas **literais**; corrigir depois, não na hora.

| Guardião | Ideia que conta como certa |
| --- | --- |
| Caramelo | late/ataca em linha e empurra 1 casa |
| Saci | acerta nas diagonais (em X) |
| Curupira | deixa pegadas; quem é empurrado nelas fica tonto e não passa |
| Batatão | bola de fogo em linha que vira na pedra |
| Boitatá | queima quem está na trilha |
| Iara | afoga quem está no rio (e fere quem está colado nela) |
| Galafuz | acerta quem está no rio |
| Boto | encanta um invasor, que bate em quem está do lado dele |
| Cobra Grande | puxa para o rio |

## 5. Exportar a telemetria (P27)

Formato e linhas: "Telemetria local: formato exato", T1 e T7, abaixo.
1. Logo que a pessoa parar: Início → Configurações → cartão `Dados do teste` → **`Exportar dados do teste`**. O texto vai para a
   área de transferência e aparece num painel.
2. Cole, sem editar, num arquivo de texto UTF-8 `R<rodada>_P<n>.txt` (sessão 2 da R2:
   `R2_P<n>_s2.txt`). Android: cole numa nota ou mensagem para você mesmo e passe para o PC.
3. Confira que começa com `Caramelo e os Lendários · dados do teste` e termina em `fim`.
4. Guarde em `reports/teste_humano/` (o texto não tem dado pessoal; o código da pessoa basta).
   No PC, guarde junto uma cópia do `telemetria.cfg`.
5. Só depois zere o perfil para a próxima pessoa (Limpar dados apaga a telemetria junto).

## 6. Tabelas de anotação

**Tabela A — sessão** (uma linha por pessoa e sessão):

| Pessoa | Rodada | Sessão | Perfil (C/E/F) | Data | Build | Gravou? | Intervenções (nº; minuto, fase, motivo) | Travou (fase; > 3 min parado ou > 5 derrotas) | "Pode parar" (min:s) | Parou (min:s) | Continuou (min) | Arquivo da telemetria |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P1 | 1 | 1 | | | | | | | 15:00 | | | R1_P1.txt |
| P2 | 1 | 1 | | | | | | | 15:00 | | | R1_P2.txt |
| P3 | 1 | 1 | | | | | | | 15:00 | | | R1_P3.txt |
| P4 | 1 | 1 | | | | | | | 15:00 | | | R1_P4.txt |
| P5 | 2 | 1 | | | | | | | 15:00 | | | R2_P5.txt |
| P6 | 2 | 1 | | | | | | | 15:00 | | | R2_P6.txt |
| P7 | 2 | 1 | | | | | | | 15:00 | | | R2_P7.txt |
| P8 | 2 | 1 | | | | | | | 15:00 | | | R2_P8.txt |
| P5 | 2 | 2 | | | | | | | 15:00 | | | R2_P5_s2.txt |
| P6 | 2 | 2 | | | | | | | 15:00 | | | R2_P6_s2.txt |
| P7 | 2 | 2 | | | | | | | 15:00 | | | R2_P7_s2.txt |
| P8 | 2 | 2 | | | | | | | 15:00 | | | R2_P8_s2.txt |

**Tabela B — respostas** (texto literal; "certo?" preenchido depois):

| Pessoa | Sessão | Derrota mostrada (fase) | "O que aconteceu aí?" | Explicou? | "O que o Caramelo faz?" | Certo? | Outro guardião | Resposta | Certo? | Pensou e acertou (fase) | Sorte ou conta (fase) | Nota 1–5 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| P1 | 1 | | | | | | | | | | | |
| P2 | 1 | | | | | | | | | | | |
| P3 | 1 | | | | | | | | | | | |
| P4 | 1 | | | | | | | | | | | |
| P5 | 1 | | | | | | | | | | | |
| P6 | 1 | | | | | | | | | | | |
| P7 | 1 | | | | | | | | | | | |
| P8 | 1 | | | | | | | | | | | |

(Sessão 2 da R2: mesma tabela, linhas P5–P8 com sessão 2; coluna do Caramelo em branco.)

**Tabela C — da telemetria** (linhas do texto exportado, T7):

| Pessoa | Sessão | `tempo até o 1º RESOLVER:` | `travou (mais de 5 derrotas):` | `repetiu por estrelas:` | `dicas usadas:` | `fases jogadas:` | fase com `após vencer` ≥ 1 (ids) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| P1 | 1 | | | | | | |
| … | | | | | | | |

**Tabela D — notas da R1 (build do P69)** (uma linha por pessoa; texto literal, sem interpretar na hora):

| Pessoa | `c1-01`: posicionou, girou e apertou RESOLVER sem ajuda? | `c1-03`: reagiu à cadeia (riu, comentou, repetiu)? | `c1-03`: entendeu que o latido empurrou e a Iara afogou? | Abriu a tela Guardiões sozinha? |
| --- | --- | --- | --- | --- |
| P1 | | | | |
| P2 | | | | |
| P3 | | | | |
| P4 | | | | |

## 7. Metas e como contar

As metas valem para as **8 pessoas somadas, sessão 1** (sessões comparáveis entre as rodadas). A
sessão 2 da R2 entra só em "Trava" e nas observações do Cap. 2. Depois da R1, a mesma conta em
"x de 4" serve só de leitura (proporção arredondada para cima: ≥ 6/8 e ≥ 5/8 → ≥ 3/4; ≥ 3/8 →
≥ 2/4); quem decide é a conta com as 8, depois da R2.

| Medida | Fonte | Meta | Como contar |
| --- | --- | --- | --- |
| Tempo até o 1º RESOLVER | Tabela C | mediana ≤ 90 s | mediana das 8; `-` (nunca apertou) conta como o maior valor |
| Entende habilidades | perguntas 2 e 3 | ≥ 6 de 8 | pessoa conta se acertar as duas |
| Explica a derrota | pergunta 1 | ≥ 3 de 4 na R2 (R1 = linha de base) | entre as pessoas da R2 com derrota na sessão 1; menos de 4 com derrota: ≥ 75 % delas |
| Interesse | Tabela A | ≥ 5 de 8 | continuou ≥ 5 min depois de "pode parar" (teto conta) |
| Repete por vontade | Tabela C | ≥ 3 de 8 | a pessoa tem **alguma** fase com `após vencer` ≥ 1 (linha `fase c1-NN:` da telemetria; sem código novo). Anotar também se ela abriu a tela Guardiões sozinha |
| Decide × faz conta | perguntas 4 e 5 | ≥ 5 de 8 | cita uma fase em que "pensou e acertou" **e** nota ≥ 4 |
| Trava | Tabelas A e C (sessões 1 e 2) | anotar a fase | > 5 derrotas na mesma fase ou > 3 min parado; **2+ pessoas na mesma fase = ajustar** |

Depois de cada rodada: para cada fase em que alguém travou, copie ao lado a linha dela do
`reports/auditoria/audit.csv` (`soma`, `chute_pct`, `empurrao_muda`, `avisos`; `docs/AUDITORIA.md`).
A R1 reordena o lote do Cap. 1 (P35); sem bater as metas na R2, volta-se às Etapas 2–4 antes de
banco e chefes (PLANO §6).

Resultado (preencher): tempo mediano ____ s · entende ____ de 8 · explica (R2) ____ de ____ ·
interesse ____ de 8 · repete ____ de 8 · decide ____ de 8 · fases com trava em 2+ pessoas: ____

---

## Telemetria local: formato exato (P27)

Mede no aparelho o que o teste com pessoas precisa. **Nada sai do aparelho**: sem rede, sem dado
pessoal. Interface, não regra: `scripts/ui/telemetry.gd` (nada em `scripts/rules*.gd`).

### T1. Como exportar (quem conduz)

1. Configurações → cartão `Dados do teste` → `Exportar dados do teste`. O texto é copiado (`DisplayServer.clipboard_set`) e
   aparece num painel rolável com a linha `Copiado para a área de transferência.` acima dele
   (essa linha não faz parte do texto copiado).
2. Cole o texto numa mensagem/arquivo com o código da pessoa (ex.: `P3`). O jogo não pede nem guarda
   o código.
3. Antes da próxima pessoa: Configurações → `Apagar dados do teste` → confirmação
   `Apagar os dados do teste? O progresso do jogo não muda.` com `Apagar` e `Cancelar`.
4. No PC o arquivo fica em `%APPDATA%\Godot\app_userdata\Caramelo e os Lendários\telemetria.cfg`.

| Medida do plano (Etapa 1) | Linha do texto exportado |
| --- | --- |
| Tempo até o 1º RESOLVER | `tempo até o 1º RESOLVER:` (e `1º RESOLVER:` de cada sessão) |
| Trava (> 5 derrotas na mesma fase) | `travou (mais de 5 derrotas):` e `onde travou:` |
| Repete por vontade (alguma fase com após vencer ≥ 1) | após vencer nas linhas fase … |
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

---

## Histórico — roteiro de 5 pessoas (P20, substituído no P32; não usar)

Objetivo: ver se alguém sem explicação entende o jogo, quer mais fases e volta por 3★.

### Preparação (quem conduz)

- Jogo em celular ou em tela 720x1280. Antes de cada pessoa, apagar `user://perfil.cfg`, `user://progresso.cfg` e `user://ajustes.cfg` (o `progresso.cfg` é migrado pelo jogo; o `ajustes.cfg` pode ter `debug=true`, que libera todas as fases). No PC, o `user://` fica em `%APPDATA%\Godot\app_userdata\Caramelo e os Lendários\` (nome em `config/name` do `project.godot`).
- Não explique regras, não mostre a tela de ajuda, não aponte soluções.
- Se a pessoa pedir ajuda, responda só: "Joga aí como você achar melhor."
- Deixe a pessoa jogar sozinha até ela dizer que parou.
- Anote tudo na tabela do fim, sem interpretar na hora.

### Roteiro

1. Entregue o aparelho e diga só: "Esse é um jogo de puzzle. Joga aí."
2. Cronometre desde o início até o **primeiro Resolver** apertado.
3. Anote em que fase e em que momento a pessoa travou (ficou parada mais de 1 minuto sem tocar, ou desistiu).
4. Anote cada fase que a pessoa repetiu (jogou de novo depois de vencer ou de perder).
5. Quando a pessoa parar, pergunte uma vez: "Quer mais fases?" e anote a resposta literal.
6. Dia seguinte (ou uma hora depois, se não for possível): pergunte "Quer jogar de novo?" e anote se ela voltou para tentar 3★.

Não pergunte mais nada além disso.

### Critério de aceite

- **4 de 5** pessoas pedem mais fases.
- **3 de 5** pessoas voltam para tentar 3★.

Se não atingir, não ajuste as fases sem registrar em `docs/DECISOES.md` o que foi observado.

### Tabela de anotação

| Pessoa (código) | Data | Tempo até o 1º Resolver (min:s) | Onde travou (fase e momento) | Fases repetidas | Pediu mais fases? (sim/não) | Voltou para 3★? (sim/não) | Observações |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | | | | | | | |
| 2 | | | | | | | |
| 3 | | | | | | | |
| 4 | | | | | | | |
| 5 | | | | | | | |

Resultado: pedem mais fases ____ de 5 · voltam por 3★ ____ de 5 · critério atingido? (sim/não)

---

## Folha de campo: R1, P35, R2 e conferências do Marco (2026-12-17)

> Folha curta para aplicar os testes com pessoas. Não substitui as seções 1 a 7 acima (roteiro,
> perguntas, tabelas e metas continuam valendo); só diz o que montar, em que ordem e o que o Marco
> precisa validar. **R1, R2 e P35 só o Marco marca no `docs/STATUS.md`.** Se um texto acima
> divergir do jogo atual (o P52 mudou a navegação para a Trilha), vale o que o jogo mostra; a
> correção dos textos antigos aguarda o Marco (pendência R-A1 no STATUS).

### A. Montar antes (vale para R1 e R2)

1. **Build do teste.** Não existe `export_presets.cfg`: o build não sai pronto. Escolha um commit
   explícito (de preferência com o gate em `GATE: OK`), exporte a partir dele e anote o hash e a
   data na coluna `Build` da Tabela A. Mesmo build para as 4 pessoas da rodada.
2. **Perfil limpo antes de cada pessoa.** Android: Configurações → Apps → Caramelo e os Lendários →
   Armazenamento → Limpar dados. PC: com o jogo fechado, apagar `perfil.cfg`, `progresso.cfg`,
   `ajustes.cfg` e `telemetria.cfg` em `%APPDATA%\Godot\app_userdata\Caramelo e os Lendários\`.
   Não abra o jogo antes da pessoa chegar (a sessão 1 da telemetria começa ao abrir).
3. **Telemetria ligada.** O padrão já é ligado e sem `debug` depois de limpar. Confira em
   Configurações: `Registrar dados do teste: ligado`.
4. **Como exportar.** Assim que a pessoa parar, antes das perguntas: Configurações → cartão
   `Dados do teste` → `Exportar dados do teste`. Cole sem editar em `R<rodada>_P<n>.txt` (sessão 2
   da R2: `R2_P<n>_s2.txt`), confira que começa com `Caramelo e os Lendários · dados do teste` e
   termina em `fim`, e guarde em `reports/teste_humano/`. Só depois limpe o perfil.
5. **Ensaio sozinho** antes da rodada: o jogo abre, o Início mostra `Continuar` com
   `A Mata · Fase 1`, `Jogar` abre a Trilha e Exportar dados do teste funciona. Depois, limpe de novo.
6. Gravação de tela e das mãos (com consentimento), cronômetro e as tabelas A, B e C (seção 6).

### B. R1 (4 pessoas: perfis C, C, E, F; códigos P1 a P4)

Pré-condição: P32b concluído (o jogo novo começa em c1-01).

1. Faça a montagem da parte A e limpe o perfil.
2. Consentimento para gravar; abra o jogo na tela inicial, entregue e diga só: **"É um jogo. Joga
   aí."** Inicie o cronômetro.
3. Não explique nada. Pergunta da pessoa: "Joga aí como você achar melhor."
4. Intervenção só se ela ficar 3 min sem tocar ou disser que vai parar por não entender: **"Toque
   num guardião e veja o que ele faria."** Anote minuto, fase e motivo (a ou b), uma linha por vez.
5. Aos 15:00 diga **"Pode parar quando quiser."** e anote o minuto em que ela para (teto de 30:00).
6. Ao parar: exporte a telemetria (A.4), depois faça as 5 perguntas da seção 4, com respostas literais.
7. Preencha as Tabelas A, B e C da pessoa e limpe o perfil para a próxima.
8. Ao fim das 4: faça a leitura em "x de 4" da seção 7 (só leitura) e copie, para cada fase onde
   alguém travou, a linha de `reports/auditoria/audit.csv`. Entregue o relatório da R1 (problemas
   vistos em 2+ pessoas e a telemetria). Quem marca R1 no STATUS é o Marco.

### C. Dados da R1 que alimentam o P35 (c1-12, c1-15, c1-17, c1-20)

O P35 lê o relatório da R1: problema em 2+ pessoas ordena o lote; fase em que 2+ pessoas travaram
entra no lote. Para isso, anote por fase (c1-12, c1-15, c1-17, c1-20 e qualquer outra com trava):

1. **Quem travou e onde:** coluna `Travou` da Tabela A (fase; mais de 3 min parado ou mais de 5
   derrotas) e a linha `travou (mais de 5 derrotas):` da Tabela C.
2. **Derrotas e tempo:** a linha `fase c1-NN:` do texto exportado (tentativas, derrotas, segundos,
   dicas, tentar de novo), colada ao lado da fase.
3. **O que sobrou:** as linhas `derrota na tentativa N:` daquela fase.
4. **O que a pessoa disse** na pergunta 1 ("O que aconteceu aí?") sobre a derrota e nas
   perguntas 4 (pensou e acertou / sorte ou conta): fases citadas, literal.
5. **Auditoria:** a linha da fase em `reports/auditoria/audit.csv` (`soma`, `chute_pct`,
   `empurrao_muda`, `avisos`).
6. **Fase com tempo alto ou trava na c1-01 a c1-15:** destaque; o P35 só mexe em mão e tempo onde a
   R1 mostrar trava ou tempo alto, e c1-09 só com trava em 2+ pessoas.
7. Quem executa o P35 é o fluxo normal (level-designer); o Marco só entrega o relatório e marca
   P35 quando concluir.

### D. R2 (4 pessoas: perfis C, E, E, F; códigos P5 a P8)

Pré-condições: P35 e P38 concluídos e A1 aprovado; vídeos do P37 aprovados (já estão). Mesmo
roteiro e mesmas tabelas da R1, com duas sessões por pessoa.

1. **Perfil pronto em c2-01.** Não existe ferramenta que gere esse perfil. Num perfil limpo, sem
   `debug` e **sem jogar o Treino**, jogue o Capítulo 1 inteiro (c1-01 a c1-20) com 3★ até o Cap. 2
   abrir e a próxima fase ser c2-01. Copie `perfil.cfg` (e `progresso.cfg`, se existir) para uma
   pasta `perfil_c2/`. Não copie `ajustes.cfg` nem `telemetria.cfg`.
2. **Sessão 1** (perfil limpo): igual à R1, passos B.2 a B.7, até 15:00 e perguntas 1 a 5.
3. **Pausa de até 5 min.** Feche o jogo, coloque a cópia de `perfil_c2/` no lugar do perfil (PC:
   copiar para a pasta do `user://`; Android: só com build de teste e `adb`; se não der, a sessão 2
   é no PC) e apague `telemetria.cfg` se existir.
4. **Sessão 2:** abra o jogo, entregue e diga só **"Joga aí."** Itens 3 a 7 da seção 3 iguais;
   exportar como `R2_P<n>_s2.txt`; perguntas 1, 3 (com um guardião do Cap. 2 que ela usou), 4 e 5.
5. Ao fim das 4 pessoas: conta das 8 pessoas (sessão 1 de R1 e R2) com as metas da seção 7;
   preencha a linha "Resultado" e as fases com trava em 2+ pessoas. Sem bater as metas, o plano
   volta às Etapas 2 a 4 antes de banco e chefes. Quem marca R2 é o Marco.

### E. Lista de conferência do Marco (o que só ele valida)

- [ ] **P38, música e ambiente:** ouvir uma cadeia por capítulo (Mata, Rio, Interior) com música e
  ambiente. Hoje não foi feito.
- [ ] **P38, efeitos sonoros:** escolher os 10 efeitos pendentes (botao, estrela, combo, impacto,
  splash, derrota_invasor, vitoria, derrota, abducao, fogo). **Nenhum efeito toca hoje**; só voz,
  música e ambiente. Para liberar cada um: mover o id de `pendentes` para `sfx` em
  `data/audio_aprovados.json` e marcar `sfx_<id>` como aprovado em `art/manifesto.json`.
- [ ] **Desafio do Dia e Infinito:** usam `cap1_mata` + `vento_leve` provisoriamente; decidir se
  ficam assim ou ganham música e ambiente próprios.
- [ ] **Cartas e cerimônia no celular (P48):** abrir a Galeria de Guardiões no aparelho, tocar em
  Evoluir e Subir estrela, ver a cerimônia de categoria (2,30 s, toque para pular) e conferir se
  `refresh()` engasga ao recriar as cartas.
- [ ] **Cartas novas do lote 1 (Cobra Grande, Boto, Galafuz):** ver cada uma nos estilos Épico,
  Prata, Ouro e Platina (12 combinações) e aprovar ou apontar ajustes.
- [ ] **Antes da R1:** decidir se o P52 (Trilha) entra no build do teste e, se entrar, autorizar o
  commit e aplicar a correção R-A1 nos textos antigos acima.
