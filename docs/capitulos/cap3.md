# Capítulo 3 — O Interior (plano das 20 fases)

Escopo: os 12 guardiões (Caramelo, Saci, Curupira, Batatão, Boitatá, Iara, Galafuz, Boto,
Cobra Grande, Lobisomem, Mula sem Cabeça, Mãe-de-Ouro); invasores dos capítulos 1 e 2 mais
o Influencer (novo); fases noturnas (`period: "noite"`, RULES 6). Ids `c3-01` … `c3-20`,
arquivos em `data/levels/cap3_interior/`. Plano feito antes de gerar (skill `nova-fase`,
passo 1); a tabela traz os valores **finais** medidos pelo validador e o bloco JSON da seção
"Especificação para o gerador" já tem os ajustes da geração.

Ordem: noite e Lobisomem (01–04), Mula e fogo (05–08), Influencer (09–11), Mãe-de-Ouro
(12–14), combinações com os capítulos anteriores (15–19), prova final (20).

## Tabela do capítulo (valores finais, medidos pelo validador)

Sol. Nv1 = soluções em Poder 1 (todas com a mão inteira). Vit. Nv2 = vitórias em Poder 2 (e o
par mínimo em Poder 2). Teto = `margin_cap`. Eventos = os que acontecem em **toda** solução de
Poder 1, conferidos com `bash tools/godot.sh generate cap3 --audit res://data/levels/cap3_interior`.
`gold_finish` = a Mãe-de-Ouro derrota (`gold`) quem já tinha levado dano antes.

| id | Nome | Ensina (`meta.teaches`) | Mão | Período | Invasores | Par | Tut. | Eventos-chave em toda solução | Dif | Sol. Nv1 | Vit. Nv2 | Teto |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c3-01 | Lua cheia | À noite o Lobisomem bate triplo em todas as 8 casas em volta | lobisomem | noite | trator, grileiro, lenhador | 1 | sim | golpe triplo derruba o trator | 1 | 1 | 1 (par 1) | 25 |
| c3-02 | Uivo e latido | O latido empurra para perto do Lobisomem, que termina à noite | caramelo, lobisomem | noite | trator, grileiro 2 | 2 | não | move_then_hit, firm | 2 | 2 | 23 (par 2) | 20 |
| c3-03 | Sol de rachar | De dia o Lobisomem bate só 1: o Saci completa | saci, lobisomem | dia | grileiro 2, lenhador | 2 | não | Lobisomem e Saci ferem | 2 | 2 | 32 (par 1) | 20 |
| c3-04 | Puxão ao luar | A Cobra puxa para o rio colado no Lobisomem | cobra, lobisomem | noite | grileiro 2, turista | 2 | não | pull_hit, Lobisomem fere | 2 | 2 | 6 (par 2) | 20 |
| c3-05 | Mula sem Cabeça | A Mula acerta toda a linha dela, até por cima do rio | mula | dia | lenhador 3 (1 no rio) | 1 | sim | Mula fere | 1 | 2 | 2 (par 1) | 25 |
| c3-06 | Pisou na brasa | Empurrar para o fogo da Mula dá Queimou | mula, caramelo | dia | grileiro 2, lenhador | 2 | não | **burn** | 2 | 2 | 28 (par 2) | 20 |
| c3-07 | Selfie na fogueira | O Turista desliza pelo fogo e queima | mula, caramelo | dia | turista, grileiro, lenhador | 2 | não | **burn** (turista e grileiro) | 2 | 2 | 30 (par 2) | 20 |
| c3-08 | Brasa ao luar | Fogo, empurrão e Lobisomem na mesma noite | mula, caramelo, lobisomem | noite | trator, grileiro 2, lenhador | 3 | não | **burn**, Lobisomem fere | 3 | 2 | 32 (par 3) | 20 |
| c3-09 | Desliga a live | Derrubar o Influencer antes tira o escudo de quem está colado nele | batatao | dia | influencer, lenhador 2 | 1 | sim | **shield_lost** | 2 | 2 | 2 (par 1) | 25 |
| c3-10 | Escudo de selfie | O escudo absorve 1 golpe: some dois para atravessar | mula, caramelo | dia | influencer, grileiro, lenhador | 2 | não | **shield_block**, **burn** | 2 | 2 | 40 (par 2) | 20 |
| c3-11 | Live da madrugada | Nem o golpe triplo passa inteiro pelo escudo | saci, lobisomem | noite | influencer, trator, grileiro | 2 | não | **shield_block** (trator) | 3 | 2 | 23 (par 1) | 20 |
| c3-12 | Brilho do garimpo | A Mãe-de-Ouro só acerta quem já está fraco | saci, mae_de_ouro | dia | grileiro 2, lenhador | 2 | sim | **gold_finish** | 2 | 5 | 118 (par 1) | 25 |
| c3-13 | Resto é ouro | De dia o Lobisomem fere e a Mãe-de-Ouro termina | lobisomem, mae_de_ouro | dia | grileiro 2, turista, lenhador | 2 | não | **gold_finish** | 3 | 4 | 79 (par 1) | 20 |
| c3-14 | Ouro sem filtro | A investida derruba o Influencer e fere a fila; a Mãe-de-Ouro fecha | mula, mae_de_ouro | dia | influencer, grileiro 2, lenhador | 2 | não | **shield_lost**, **gold_finish** | 3 | 4 | 23 (par 2) | 20 |
| c3-15 | Pegada ao luar | A pegada segura um invasor longe; o Lobisomem cuida dos de perto | curupira, caramelo, lobisomem | noite | grileiro 2, trator, lenhador | 3 | não | tonto, bump, Lobisomem fere | 3 | 3 | 53 (par 2) | 20 |
| c3-16 | Lobisomem do rio | Puxão, canto e golpe triplo contra a lama | cobra, iara, lobisomem | noite | garimpeiro, grileiro, trator, lenhador | 3 | não | pull_hit, dirty_hit, drown | 4 | 3 | 12 (par 2) | 20 |
| c3-17 | Encanto dourado | O encantado fere, o fogo no rio fere e a Mãe-de-Ouro finaliza | boto, galafuz, mae_de_ouro | dia | grileiro 2, turista, lenhador | 3 | não | charm_hit, Galafuz fere, **gold_finish** | 4 | 4 | 65 (par 2) | 20 |
| c3-18 | Trilha da Mula | Fogo da Mula, latido e trilha em chamas na mesma noite | mula, caramelo, boitata | noite | turista, grileiro, trator, lenhador | 3 | não | **burn** (turista e grileiro), blaze | 4 | 4 | 44 (par 3) | 20 |
| c3-19 | Rio assombrado | Quatro guardiões: puxão, fogo no rio, golpe triplo e ouro contra o escudo | cobra, galafuz, lobisomem, mae_de_ouro | noite | influencer, garimpeiro, grileiro, trator, lenhador | 4 | não | pull_hit, **shield_block**, **gold_finish**, dirty_hit | 4 | 2 | 10 (par 3) | 25 |
| c3-20 | Prova do Interior | Prova final: investida, redemoinho, golpe triplo, escudo e ouro juntos | mula, saci, lobisomem, mae_de_ouro | noite | influencer, trator, drone, grileiro, turista | 4 | não | **shield_lost**, **gold_finish**, Mula fere, hit no drone | 5 | 6 | 110 (par 3) | 25 |

## Curva e verificação dos requisitos

- Par por fase: 1 2 2 2 1 · 2 2 3 1 2 · 2 2 2 2 3 · 3 3 3 4 4. Médias por bloco de 5: 1,6 · 2,0 ·
  2,2 · 3,4 (sobe). Fases 1–5: par 1–2. Fases 15–20: par 3–4 (média 3,33). Os vales em 05, 09 e
  12 são elementos novos entrando sozinhos (tutoriais).
- Elemento novo a cada 3–4 fases: noite e Lobisomem (01), Mula e fogo (05), Influencer (09),
  Mãe-de-Ouro (12), combinações (15–19), prova final (20).
- Dificuldade: 01–05 → 1–2; 06–14 → 2–3; 15–20 → 3–5; c3-20 = 5. Tutoriais: 01, 05, 09, 12.
- **Noturnas** (mínimo 6): 10 fases — 01, 02, 04, 08, 11, 15, 16, 18, 19, 20. A c3-03 é de dia de
  propósito (Lobisomem fraco). Na c3-18 a noite é só clima (sem Lobisomem, RULES 6.5).
- **Queimou** decisivo (mínimo 4): 5 fases com `burn` em toda solução — 06, 07, 08, 10, 18.
- **Escudo** decisivo (mínimo 3): 6 fases com `shield_block` ou `shield_lost` em toda solução —
  09, 10, 11, 14, 19, 20.
- **Mãe-de-Ouro finalizando** (mínimo 3): 6 fases com `gold_finish` em toda solução — 12, 13,
  14, 17, 19, 20.
- Os 12 guardiões aparecem: Lobisomem (01–04, 08, 11, 13, 15, 16, 19, 20), Caramelo, Saci (03,
  11, 12, 20), Cobra (04, 16, 19), Mula (05–08, 10, 14, 18, 20), Batatão (09), Mãe-de-Ouro (12–14,
  17, 19, 20), Curupira (15), Iara (16), Boto e Galafuz (17, Galafuz também 19), Boitatá (18).

## Ajustes feitos nas specs durante a geração

- **c3-14**: Mula + Caramelo + Mãe-de-Ouro (par 3) nunca ficou com ≤ 5 soluções (a área 5×5 da
  Mãe-de-Ouro abre casas demais; 0 candidatas em 880 tentativas). Virou Mula + Mãe-de-Ouro (par 2).
- **c3-15**: Curupira + Mula + Caramelo (Tonto + Queimou) e Curupira + Caramelo + Mãe-de-Ouro não
  passaram do sorteio construtivo (0 candidatas). Virou Curupira + Caramelo + Lobisomem à noite;
  gerada com a spec de id `c3-15b` (arquivo avulso), tentativa 45.
- **c3-20**: a prova planejada (Mula, Caramelo, Lobisomem, Mãe-de-Ouro, com Queimou) não fechou:
  com sorteio livre quase sempre vence com 3 guardiões; com desenho à mão chegou a par 4 e 2
  soluções, mas Poder 2 dava 4–6 mil vitórias (a Mãe-de-Ouro em P2 termina todo invasor de vida 2).
  Virou Mula, Saci, Lobisomem e Mãe-de-Ouro contra drone (só o Saci alcança) e Influencer;
  gerada com id `c3-20c`, tentativa 208. O Queimou ficou fora da prova (já está em 5 fases).
- Gerador (P16): chaves novas `period` e `plan` (posicionamento fixo no modo construtivo; testado
  na c3-20, não usado nas fases finais) e feature `gold_finish`.
- Candidatas usadas (tentativa, semente padrão): 01:4, 02:9, 03:2, 04:4, 05:3, 06:7, 07:5, 08:6,
  09:3, 10:64, 11:33, 12:45, 13:100, 14:3, 15:45 (`c3-15b`), 16:6, 17:80, 18:95, 19:31,
  20:208 (`c3-20c`). Nenhuma pedra foi mexida à mão nas fases finais.

## Limitações conhecidas

- c3-13 tem a margem Nv2 mais apertada (79 vitórias, teto 80); c3-12 (tutorial) tem 118 (teto 125).
- c3-20 tem 6 soluções (o máximo) e não tem Queimou nem Caramelo.
- `meta.recommended_power` saiu 2 em 15 das 20 fases (vitórias Nv2 ≥ 5× as do Nv1); é só
  informativo até o P17.
- Desempenho: as 20 fases validam em ≤ 0,3 s cada; no gerador, mãos de 4 com Mula + Caramelo +
  Lobisomem + Mãe-de-Ouro tiveram avaliações isoladas de 36–50 s (mapa aberto).
- A dificuldade é a planejada; só teste com pessoas confirma.

## Especificação para o gerador

Chaves do cap1.md e do cap2.md mais `period` (P16). Exigências novas em `need_events`:
`burn`, `shield`, `shield_block`, `shield_lost`, `gold` (kinds de evento) e a derivada
`gold_finish` (a Mãe-de-Ouro derrota quem já tinha levado dano antes; ver cabeçalho de
`tools/generate_levels.gd`).

```json
[
{"id":"c3-01","name":"Lua cheia","teaches":"À noite o Lobisomem bate triplo em todas as 8 casas em volta","hand":["lobisomem"],"period":"noite","enemies":{"trator":1,"grileiro":1,"lenhador":1},"rock_density":[1,3],"trail":0,"river":0,"need_events":["src_lobisomem","hit:trator"],"par_target":1,"tutorial":true,"sol_nv1":[1,5],"margin_cap":25,"difficulty":1},
{"id":"c3-02","name":"Uivo e latido","teaches":"O latido empurra para perto do Lobisomem, que termina à noite","hand":["caramelo","lobisomem"],"period":"noite","enemies":{"trator":1,"grileiro":2},"rock_density":[1,3],"trail":0,"river":0,"need_events":["move_then_hit","src_lobisomem"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":2},
{"id":"c3-03","name":"Sol de rachar","teaches":"De dia o Lobisomem bate só 1: o Saci completa","hand":["saci","lobisomem"],"period":"dia","enemies":{"grileiro":2,"lenhador":1},"rock_density":[1,3],"trail":0,"river":0,"need_events":["src_lobisomem","src_saci","hit:grileiro"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":2},
{"id":"c3-04","name":"Puxão ao luar","teaches":"A Cobra puxa para o rio colado no Lobisomem","hand":["cobra","lobisomem"],"period":"noite","enemies":{"grileiro":2,"turista":1},"water":[3,6],"water_blobs":[1,1],"rock_density":[0,2],"trail":0,"river":0,"need_events":["pull_hit","src_lobisomem"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":2},
{"id":"c3-05","name":"Mula sem Cabeça","teaches":"A Mula acerta toda a linha dela, até por cima do rio","hand":["mula"],"period":"dia","enemies":{"lenhador":3},"water":[1,3],"water_blobs":[1,1],"enemies_on_river":[1,1],"rock_density":[1,3],"trail":0,"river":0,"need_events":["src_mula"],"par_target":1,"tutorial":true,"sol_nv1":[1,5],"margin_cap":25,"difficulty":1},
{"id":"c3-06","name":"Pisou na brasa","teaches":"Empurrar para o fogo da Mula dá Queimou","hand":["mula","caramelo"],"period":"dia","enemies":{"grileiro":2,"lenhador":1},"rock_density":[1,3],"trail":0,"river":0,"need_events":["burn"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":2},
{"id":"c3-07","name":"Selfie na fogueira","teaches":"O Turista desliza pelo fogo e queima","hand":["mula","caramelo"],"period":"dia","enemies":{"turista":1,"grileiro":1,"lenhador":1},"rock_density":[1,3],"trail":0,"river":0,"need_events":["burn:turista"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":2},
{"id":"c3-08","name":"Brasa ao luar","teaches":"Fogo, empurrão e Lobisomem na mesma noite","hand":["mula","caramelo","lobisomem"],"period":"noite","enemies":{"trator":1,"grileiro":2,"lenhador":1},"rock_density":[1,4],"trail":0,"river":0,"need_events":["burn","src_lobisomem"],"par_target":3,"tutorial":false,"sol_nv1":[1,5],"margin_cap":20,"difficulty":3},
{"id":"c3-09","name":"Desliga a live","teaches":"Derrubar o Influencer antes tira o escudo de quem está colado nele","hand":["batatao"],"period":"dia","enemies":{"influencer":1,"lenhador":2},"rock_density":[1,3],"trail":0,"river":0,"need_events":["shield_lost"],"par_target":1,"tutorial":true,"sol_nv1":[1,5],"margin_cap":25,"difficulty":2},
{"id":"c3-10","name":"Escudo de selfie","teaches":"O escudo absorve 1 golpe: some dois para atravessar","hand":["mula","caramelo"],"period":"dia","enemies":{"influencer":1,"grileiro":1,"lenhador":1},"rock_density":[1,3],"trail":0,"river":0,"need_events":["shield_block"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":2},
{"id":"c3-11","name":"Live da madrugada","teaches":"Nem o golpe triplo passa inteiro pelo escudo","hand":["saci","lobisomem"],"period":"noite","enemies":{"influencer":1,"trator":1,"grileiro":1},"rock_density":[1,3],"trail":0,"river":0,"need_events":["shield_block","src_lobisomem"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":3},
{"id":"c3-12","name":"Brilho do garimpo","teaches":"A Mãe-de-Ouro só acerta quem já está fraco","hand":["saci","mae_de_ouro"],"period":"dia","enemies":{"grileiro":2,"lenhador":1},"rock_density":[1,3],"trail":0,"river":0,"need_events":["gold_finish"],"par_target":2,"tutorial":true,"sol_nv1":[1,5],"margin_cap":25,"difficulty":2},
{"id":"c3-13","name":"Resto é ouro","teaches":"De dia o Lobisomem fere e a Mãe-de-Ouro termina","hand":["lobisomem","mae_de_ouro"],"period":"dia","enemies":{"grileiro":2,"turista":1,"lenhador":1},"rock_density":[1,4],"trail":0,"river":0,"need_events":["gold_finish","src_lobisomem"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":3},
{"id":"c3-14","name":"Ouro sem filtro","teaches":"A investida derruba o Influencer e fere a fila; a Mãe-de-Ouro fecha","hand":["mula","mae_de_ouro"],"period":"dia","enemies":{"influencer":1,"grileiro":2,"lenhador":1},"rock_density":[2,5],"trail":0,"river":0,"need_events":["gold_finish","shield_lost|shield_block"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":3},
{"id":"c3-15","name":"Pegada ao luar","teaches":"A pegada segura um invasor longe; o Lobisomem cuida dos de perto","hand":["curupira","caramelo","lobisomem"],"period":"noite","enemies":{"grileiro":2,"trator":1,"lenhador":1},"rock_density":[1,4],"trail":0,"river":0,"need_events":["tonto","src_lobisomem"],"par_target":3,"tutorial":false,"sol_nv1":[1,5],"margin_cap":20,"difficulty":3},
{"id":"c3-16","name":"Lobisomem do rio","teaches":"Puxão, canto e golpe triplo contra a lama","hand":["cobra","iara","lobisomem"],"period":"noite","enemies":{"garimpeiro":1,"grileiro":1,"trator":1,"lenhador":1},"water":[4,7],"water_blobs":[1,2],"enemies_on_river":[0,1],"river_types":["garimpeiro","grileiro","lenhador"],"rock_density":[1,3],"trail":0,"river":0,"need_events":["pull_hit","src_lobisomem","src_iara"],"par_target":3,"tutorial":false,"sol_nv1":[1,5],"margin_cap":20,"difficulty":4},
{"id":"c3-17","name":"Encanto dourado","teaches":"O encantado fere, o fogo no rio fere e a Mãe-de-Ouro finaliza","hand":["boto","galafuz","mae_de_ouro"],"period":"dia","enemies":{"grileiro":2,"turista":1,"lenhador":1},"water":[3,6],"water_blobs":[1,2],"enemies_on_river":[1,2],"rock_density":[1,3],"trail":0,"river":0,"need_events":["charm_hit","gold_finish","src_galafuz"],"par_target":3,"tutorial":false,"sol_nv1":[1,5],"margin_cap":20,"difficulty":4},
{"id":"c3-18","name":"Trilha da Mula","teaches":"Fogo da Mula, latido e trilha em chamas na mesma noite","hand":["mula","caramelo","boitata"],"period":"noite","enemies":{"turista":1,"grileiro":1,"trator":1,"lenhador":1},"enemies_on_trail":1,"rock_density":[1,3],"trail":[3,5],"river":0,"need_events":["burn","blaze"],"par_target":3,"tutorial":false,"sol_nv1":[1,5],"margin_cap":20,"difficulty":4},
{"id":"c3-19","name":"Rio assombrado","teaches":"Quatro guardiões: puxão, fogo no rio, golpe triplo e ouro contra o escudo","hand":["cobra","galafuz","lobisomem","mae_de_ouro"],"period":"noite","enemies":{"influencer":1,"garimpeiro":1,"grileiro":1,"trator":1,"lenhador":1},"water":[4,7],"water_blobs":[1,2],"enemies_on_river":[0,1],"river_types":["garimpeiro","grileiro","lenhador"],"rock_density":[1,4],"trail":0,"river":0,"need_events":["pull_hit","gold","shield_block|shield_lost"],"par_target":4,"tutorial":false,"sol_nv1":[1,6],"margin_cap":25,"difficulty":4},
{"id":"c3-20","name":"Prova do Interior","teaches":"Prova final: investida, redemoinho, golpe triplo, escudo e ouro juntos","hand":["mula","saci","lobisomem","mae_de_ouro"],"period":"noite","enemies":{"influencer":1,"trator":1,"drone":1,"grileiro":1,"turista":1},"rock_density":[2,6],"trail":0,"river":0,"need_events":["gold_finish","shield_block|shield_lost","src_mula","hit:drone"],"par_target":4,"tutorial":false,"sol_nv1":[1,6],"margin_cap":25,"difficulty":5}
]
```
