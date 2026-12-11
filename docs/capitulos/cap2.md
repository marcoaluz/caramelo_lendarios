# Capítulo 2 — O Rio (plano das 20 fases)

Escopo: guardiões do Capítulo 1 (Caramelo, Saci, Curupira, Batatão, Boitatá) mais Iara,
Galafuz, Boto e Cobra Grande; invasores lenhador, grileiro, turista, garimpeiro e drone (o
Tratorzão está no escopo, mas nenhuma fase o usa desde o P34; Influencer é do Capítulo 3); todo mapa tem de 2 a 10 casas de rio. Ids `c2-01` …
`c2-20`, arquivos em `data/levels/cap2_rio/`. Plano feito antes de gerar (skill `nova-fase`,
passo 1). A tabela traz os valores **finais** (soluções Nv1 e vitórias/margem Nv2 medidas
pelo validador); o bloco JSON da seção "Especificação para o gerador" já tem os ajustes da
geração (ver "Ajustes feitos nas specs durante a geração").

Introdução: Iara (01–03, revisão rápida), Galafuz e rio sujo (04–07), Boto (08–10), drone
(11–13), Cobra Grande (14–16), combinações (17–19), prova final (20).

## Tabela do capítulo (valores finais, medidos pelo validador)

Dif = dificuldade 1–5 (planejada). Sol. Nv1 = soluções em Poder 1 (todas com a mão inteira).
Vit. Nv2 = vitórias em Poder 2 (e o par mínimo em Poder 2). Teto = `margin_cap` gravado na
fase (vitórias Nv2 ≤ teto × soluções Nv1). Rio = casas de rio. Eventos = os que acontecem em
**toda** solução de Poder 1 (modo `all`), conferidos com
`bash tools/godot.sh generate cap2 --audit res://data/levels/cap2_rio`. "Rio limpo N" =
vitórias em Poder 1 da mesma fase com cada Garimpeiro trocado por Grileiro (mesma vida, não
suja): quanto N passa de Sol. Nv1 é o número de jogadas que só o rio sujo faz perder.

| id | Nome | Ensina (`meta.teaches`) | Mão | Invasores | Rio e terreno | Par | Tut. | Eventos em toda solução | Dif | Sol. Nv1 | Vit. Nv2 | Teto |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c2-01 | Canto da Iara | A Iara afoga (2 de dano) quem está no rio e acerta quem está colado nela | iara | lenhador 2, grileiro 1 | rio 5 | 1 | sim | drown, colado | 1 | 1 | 1 (par 1) | 25 |
| c2-02 | Banho forçado | Combo: o latido empurra para o rio e a Iara afoga quem chegou | caramelo, iara | grileiro 2, turista 1 | rio 3 | 2 | não | splash, push_drown, bump | 2 | 1 | 6 (par 2) | 20 |
| c2-03 | Roda na lagoa | Escolher o alvo do empurrão: o latido joga na lagoa quem a Iara vai afogar | caramelo, iara | grileiro 2, lenhador 2 | rio 6 | 2 | não | push_drown, drown, bump | 2 | 2 | 2 (par 2) | 20 |
| c2-04 | Fogo de rio | O Galafuz acerta quem está em qualquer rio do mapa, mesmo longe dele | galafuz | lenhador 3 | rio 6 (3 poças) | 1 | sim | Galafuz fere | 1 | 3 | 3 (par 1) | 25 |
| c2-05 | Água barrenta | O latido joga cada um numa água: a limpa afoga, a suja do garimpeiro só deixa o golpe colado | caramelo, iara | garimpeiro 1, grileiro 1, lenhador 1 | rio 5, 1 pedra | 2 | não | dirty_hit, push_drown, drown (rio limpo 3) | 2 | 1 | 10 (par 1) | 20 |
| c2-06 | Banho de lama | Na água suja o empurrão não vira afogamento: latido e golpe colado somam 2 | caramelo, iara | garimpeiro 1, grileiro 1, lenhador 1 | rio 4 | 2 | não | dirty_hit, move_then_hit, splash, bump (rio limpo 3) | 3 | 2 | 2 (par 2) | 20 |
| c2-07 | Lamaçal | Dois garimpeiros: um cai com latido e Bateu, o outro com fogo no rio e golpe colado | caramelo, galafuz, iara | garimpeiro 2, grileiro 1, lenhador 1 | rio 5, 1 pedra | 3 | não | dirty_hit, drown, bump (rio limpo 4) | 3 | 2 | 12 (par 2) | 20 |
| c2-08 | Encanto do Boto | O Boto encanta o mais próximo, que bate nos vizinhos; o Saci derruba o encantado | boto, saci | lenhador 3 | rio 3, 1 pedra | 2 | sim | charm_hit | 2 | 2 | 2 (par 2) | 25 |
| c2-09 | Chega mais perto | Tirar a isca: o latido derruba quem o Boto encantaria à toa, e o encanto pega quem tem vizinho | caramelo, boto, batatao | grileiro 1, lenhador 4 | rio 3, 2 pedras | 3 | não | bump, charm_hit, ricochet | 2 | 3 | 3 (par 3) | 20 |
| c2-10 | Baile na beira | O latido escolhe o encantado: empurrar alguém para perto do Boto muda quem apanha | caramelo, boto, iara | grileiro 2, lenhador 2, turista 1 | rio 5 | 3 | não | charm_hit, push_drown, bump | 3 | 1 | 15 (par 2) | 20 |
| c2-11 | Zum-zum no céu | Drone: o latido não o fere, mas empurrar alguém contra ele dá Bateu; o Saci o derruba | saci, caramelo | drone 1, grileiro 1, lenhador 2 | rio 6 | 2 | não | hit no drone, bump (no drone) | 2 | 3 | 3 (par 2) | 20 |
| c2-12 | Bola no ar | Ricochete até o drone: a bola gira na pedra e alcança o que voa | caramelo, batatao, iara | drone 2, grileiro 2, lenhador 1 | rio 4, 3 pedras | 3 | não | ricochet (acerta drone), hit no drone, drown, bump | 3 | 1 | 5 (par 3) | 20 |
| c2-13 | Drone na lama | Drone e rio sujo: o latido ajusta o garimpeiro, o Saci acerta dois e a Iara afoga o resto | saci, caramelo, iara | drone 1, garimpeiro 1, grileiro 1, turista 1 | rio 4, 2 pedras | 3 | não | hit no drone, dirty_hit, drown, move_then_hit (rio limpo 256) | 3 | 2 | 15 (par 3) | 20 |
| c2-14 | A Cobra acordou | A Cobra puxa quem está na margem e aperta todo o rio dela | cobra | lenhador 3 | rio 4 | 1 | sim | pull_hit, splash | 2 | 1 | 1 (par 1) | 25 |
| c2-15 | Puxa e queima | A Cobra puxa para a água; a diagonal e o fogo no rio terminam quem tem 2 de vida | cobra, saci, galafuz, caramelo (a mais) | grileiro 2, turista 1, lenhador 2 | rio 8 | 3 | não | pull_hit, Saci fere, Galafuz fere | 3 | 3 | 522 (par 2) | 20 |
| c2-16 | Abraço apertado | Ordem das ações: o latido limpa a margem, a Cobra puxa e a Iara afoga | caramelo, cobra, iara | grileiro 2, turista 1, lenhador 2 | rio 5 | 3 | não | pull_hit, push_drown, drown, bump | 4 | 1 | 1 (par 3) | 20 |
| c2-17 | Rio sem lei | Cobra puxa e aperta, Saci derruba o drone e a Iara lida com água limpa e suja | cobra, saci, iara, caramelo (a mais) | garimpeiro 1, drone 1, grileiro 2, lenhador 1 | rio 5 | 3 | não | pull_hit, dirty_hit, hit no drone, drown (rio limpo 2) | 4 | 1 | 242 (par 2) | 20 |
| c2-18 | Boto, brasa e Cobra | O puxão monta o encanto: a Cobra põe alguém colado no encantado, e o latido leva outro à brasa | caramelo, cobra, boto, boitata | grileiro 2, turista 1, lenhador 2 | rio 3, 3 de trilha, 4 pedras | 4 | não | pull_hit, charm_hit, blaze, bump | 4 | 3 | 13 (par 3) | 5 |
| c2-19 | Mata ciliar | Quatro guardiões: pegada, latido, fogo no rio e canto contra a lama | curupira, caramelo, galafuz, iara | garimpeiro 1, turista 1, grileiro 1, lenhador 2 | rio 5, 3 pedras | 4 | não | tonto, dirty_hit, drown, bump (rio limpo 5) | 4 | 2 | 29 (par 3) | 25 |
| c2-20 | Prova do Rio | Prova final: o latido joga um na água para a Iara afogar; a Cobra puxa outro para o Saci | caramelo, cobra, saci, iara | garimpeiro 1, drone 1, turista 1, grileiro 1, lenhador 2 | rio 6 | 4 | não | push_drown, pull_hit, dirty_hit, hit no drone (rio limpo 24) | 5 | 1 | 4 (par 4) | 25 |

## Curva e verificação dos requisitos

- Par por fase: 1 2 2 1 2 · 2 3 2 3 3 · 2 3 3 1 3 · 3 3 4 4 4.
  Médias por bloco de 5: 1,6 · 2,6 · 2,4 · 3,6. Fases 1–5: par 1–2. Fases 15–20: par 3–4
  (média 3,5). Os vales em c2-04 e c2-14 são guardiões novos entrando sozinhos. O bloco 11–15
  fica um pouco abaixo do 6–10 desde o P34 (c2-09 e c2-10 precisam de 3 guardiões); aceito.
- Elemento novo a cada 3–4 fases: Iara (01), Galafuz (04), garimpeiro e rio sujo (05), Boto
  (08), drone (11), Cobra Grande (14), combinações (17–19), prova final (20).
- Dificuldade: 01–05 → 1–2; 06–14 → 2–3; 15–20 → 3–5; c2-20 = 5.
- Tutoriais: c2-01, 04, 08, 14.
- Rio sujo decisivo (mínimo 4): 7 fases (05, 06, 07, 13, 17, 19, 20). Critério: em toda
  solução alguém parado em água suja é ferido (`dirty_hit`) **e** o gêmeo de rio limpo tem
  mais vitórias (`dirt_decides`). Em 17 a diferença é de uma única jogada (2 contra 1) e em
  05 de duas (3 contra 1); a mais forte é a 13 (256 contra 2).
- Drone (mínimo 3): 5 fases (11, 12, 13, 17, 20); em todas o drone é ferido em toda solução
  (obrigatório para vencer).
- Puxão da Cobra (mínimo 3): 6 fases (14, 15, 16, 17, 18, 20), com `pull_hit` em toda solução
  (quem é puxado leva dano depois).
- Boto com `charm_hit` em toda solução: 08, 09, 10, 18. Ricochete que acerta: 09, 12. Trilha em
  chamas: 18. Tonto: 19. Trator: nenhuma fase desde o P34 (saiu da c2-18).
- Todos os guardiões do escopo aparecem em ao menos uma fase. O Galafuz caiu de 6 para 4
  fases no P34 (04, 07, 15, 19).
- Rio: de 3 a 8 casas por fase.

### Onde o rio é parcialmente cenário

Medido trocando água por mata: nas fases com guardião aquático o rio é obrigatório. Nas três
fases só com guardiões de terra ele apenas tira casas de posicionamento: c2-08 (sem rio, 6
soluções em vez de 2), c2-09 (só uma das 3 casas de rio muda alguma coisa) e c2-11 (4 em vez
de 3; 5 das 6 casas, a lagoa de cima, não mudam nada).

## Ajustes feitos nas specs durante a geração

Motivos: specs impossíveis pelas regras, sorteio sem candidata ou polimento.

- **Galafuz + Iara sem lama é redundante**: a Iara afoga com 2 de dano todo rio limpo e só o
  Tratorzão tem mais de 2 de vida, então o Galafuz nunca é necessário ao lado dela sem
  garimpeiro. Por isso c2-10 virou Boto + Iara, c2-12 virou Caramelo + Batatão + Iara e
  c2-15 virou Cobra + Saci + Galafuz.
- **Sujar por empurrão pede dois movimentos**: a sujeira inicial já pega os rios colados no
  Garimpeiro (RULES 5.1), então um só empurrão sempre cai em água já suja. A ideia "empurrou,
  sujou" da c2-06 virou "empurrar na água suja não afoga" (ver `docs/IDEIAS.md`).
- **Boto sozinho (ou só com quem age antes dele) nunca vence**: o encantado não leva dano.
  c2-08 ganhou o Saci (tutorial com par 2) e c2-09 virou Boto + Batatão.
- c2-15 e c2-16 sem Tratorzão (3 de vida na margem não caía com a mão); c2-20 trocou o
  Tratorzão por um lenhador.
- c2-19: pedras `[2,4]` → `[5,8]` para passar na margem (4 depois do polimento).
- Polimento à mão: pedras que não mudavam as soluções Nv1 nem as vitórias Nv2 foram removidas
  das candidatas; c2-09 e c2-11 trocaram uma pedra por água (c2-09 manteve 4 soluções; c2-11
  passou de 2 para 3). Por isso o mapa final pode ter menos pedras que a faixa da spec.
- Candidatas usadas (tentativa, semente padrão): 01:11, 02:11, 03:30, 04:11, 05:3, 06:3,
  07:10, 08:10, 09:96, 10:12, 11:12, 12:189, 13:84, 14:11, 15:12, 16:21, 17:26, 18:82,
  19:439, 20:163.

## Limitações conhecidas

- c2-04 é um tutorial quase sem erro possível: qualquer casa de rio livre vence.
- c2-07: um dos garimpeiros cai em terra (latido + Bateu); a lama pesa só no outro.
- c2-19 e c2-20 não usam o Boto (a mão tem no máximo 4); a prova final não tem Tratorzão nem
  Galafuz (ver P34 abaixo).
- c2-05 e c2-10 ficam mais fáceis em Poder 2 (10 e 15 vitórias; economizam 1 guardião).
- A dificuldade é a planejada; só teste com pessoas confirma.

## P34 — Lote A (c2-05, c2-10, c2-03, c2-09, c2-18, c2-20)

Refeitas para o Caramelo ser a peça que muda o resultado de outro guardião (PLANO §5.2). Nas
seis, `audit cap2` mostra soma `não`, empurrão `sim` em toda solução e chute < 1 %. Busca:
gerador mais filtros do `audit` (script temporário fora do repositório), com terreno que não
mudava as soluções removido à mão; as candidatas não saem de uma semente do `generate`.

Três direções do plano não existem nas regras atuais:

- **c2-05, "o Garimpeiro suja a casa ao entrar"**: a sujeira inicial já pega todo rio colado
  nele (RULES 5.1.2) e o latido move 1 casa, então ele sempre cai em água já suja. Antes da
  Cobra (c2-14) nada mais o move. Ficou: o mesmo latido joga o Grileiro na água limpa (afoga)
  e o Garimpeiro na suja (precisa do golpe colado). A ideia do plano aparece na c2-20, em que
  o latido o afasta e a Cobra o puxa para um rio limpo.
- **c2-10, "Caramelo + Boto"**: o encantado não leva dano e o Boto age depois do Caramelo, então
  a dupla nunca vence com o encanto. Entrou a Iara (c2-09 mantém o Batatão pelo mesmo motivo).
- **c2-20, "empurra→rio→afoga" com "puxa→Galafuz"** (com o elenco do cap. 2): o latido tira 1 antes de empurrar e o
  Galafuz (ordem 9) tira 1 de todo rio antes da Iara (10); nenhum invasor móvel do capítulo tem
  mais de 2 de vida, então ninguém empurrado chega vivo à Iara. O Galafuz saiu; a segunda cadeia
  é puxa→Saci.

Com o Caramelo evoluído (Poder 2 ou 3, os outros em Poder 1) as seis continuam com vitória. A
c2-10 foi ajustada na revisão para isso (a primeira versão não tinha solução).

## P33b — Caramelo na mão (c2-15, c2-17)

As duas fases do Rio que não tinham o Caramelo ganham ele **a mais**, no fim da mão (RULES
2.8 e 10.7; `docs/PROPOSTA_CARAMELO_NA_MAO.md`). Mapa, invasores, dica, nome e `par` (3) não
mudam; as duas declaram `lesson: "cobra"` (âncora 10.8: nenhuma solução de 3 vence sem a Cobra).

- **c2-15 "Puxa e queima"**: mão cobra, saci, galafuz, **caramelo**. As 3 soluções de Poder 1
  com 3 guardiões são as mesmas, sem o Caramelo. Em Poder 2 vence com 2 guardiões (522
  vitórias, antes 7); `boost_power` 1 → 2. Ganha o aviso `soma` do `audit` (aceito, Marco-2) e
  empurrão `parcial`.
- **c2-17 "Rio sem lei"**: mão cobra, saci, iara, **caramelo**. A solução única de Poder 1 não
  usa o Caramelo; Poder 2: 242 vitórias (antes 4), par 2; `boost_power` 1 → 2. Empurrão `não`.
- **Estrelas**: nenhuma solução de 3★ usa o Caramelo. Posicionar o Caramelo sem precisar vence
  com ★★ (4 guardiões, par 3); são as duas únicas fases em que ★★ aparece.
- O `audit` marca `par diferente da mão` nas duas (mão 4, par 3), como esperado.

## Especificação para o gerador

Uma linha JSON por fase, com as chaves do cap1.md mais as do P12: `water` ([min,max] de casas
de rio em manchas conectadas), `water_blobs` ([min,max] de manchas), `enemies_on_river`
([min,max] de invasores que começam no rio), `teaches`. Exigências novas em `need_events`:
`pull_hit`, `charm_hit`, `push_drown`, `dirty_hit`, `src_<guardião>` e a de fase `dirt_decides`
(detalhes no cabeçalho de `tools/generate_levels.gd`).

```json
[
{"id":"c2-01","name":"Canto da Iara","teaches":"A Iara afoga (2 de dano) quem está no rio e acerta quem está colado nela","hand":["iara"],"enemies":{"lenhador":2,"grileiro":1},"water":[3,5],"water_blobs":[1,2],"enemies_on_river":[2,2],"rock_density":[0,1],"trail":0,"river":0,"need_events":["drown","src_iara","hit:grileiro|hit:lenhador"],"par_target":1,"tutorial":true,"sol_nv1":[1,5],"margin_cap":25,"difficulty":1},
{"id":"c2-02","name":"Banho forçado","teaches":"Combo: o latido empurra para o rio e a Iara afoga quem chegou","hand":["caramelo","iara"],"enemies":{"grileiro":2,"turista":1},"water":[3,6],"water_blobs":[1,2],"enemies_on_river":[0,1],"rock_density":[0,2],"trail":0,"river":0,"need_events":["push_drown"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":2},
{"id":"c2-03","name":"Roda na lagoa","teaches":"Escolher o alvo do empurrão: o latido joga na lagoa quem a Iara vai afogar","hand":["caramelo","iara"],"enemies":{"grileiro":2,"lenhador":2},"water":[5,7],"water_blobs":[1,1],"enemies_on_river":[0,0],"rock_density":[0,2],"trail":0,"river":0,"need_events":["push_drown","drown"],"par_target":2,"tutorial":false,"sol_nv1":[1,3],"margin_cap":20,"difficulty":2},
{"id":"c2-04","name":"Fogo de rio","teaches":"O Galafuz acerta quem está em qualquer rio do mapa, mesmo longe dele","hand":["galafuz"],"enemies":{"lenhador":3},"water":[6,8],"water_blobs":[3,3],"enemies_on_river":[3,3],"rock_density":[1,2],"trail":0,"river":0,"need_events":["src_galafuz"],"par_target":1,"tutorial":true,"sol_nv1":[1,5],"margin_cap":25,"difficulty":1},
{"id":"c2-05","name":"Água barrenta","teaches":"O latido joga cada um numa água: a limpa afoga, a suja do garimpeiro só deixa o golpe colado","hand":["caramelo","iara"],"enemies":{"garimpeiro":1,"grileiro":1,"lenhador":1},"water":[5,8],"water_blobs":[2,2],"enemies_on_river":[0,2],"rock_density":[0,2],"trail":0,"river":0,"need_events":["dirt_decides","dirty_hit","push_drown"],"par_target":2,"tutorial":false,"sol_nv1":[1,3],"margin_cap":20,"difficulty":2},
{"id":"c2-06","name":"Banho de lama","teaches":"Na água suja o empurrão não vira afogamento: latido e golpe colado somam 2","hand":["caramelo","iara"],"enemies":{"garimpeiro":1,"grileiro":1,"lenhador":1},"water":[3,7],"water_blobs":[1,2],"enemies_on_river":[0,1],"rock_density":[0,2],"trail":0,"river":0,"need_events":["dirt_decides","dirty_hit","move_then_hit"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":3},
{"id":"c2-07","name":"Lamaçal","teaches":"Dois garimpeiros: um cai com latido e Bateu, o outro com fogo no rio e golpe colado","hand":["caramelo","galafuz","iara"],"enemies":{"garimpeiro":2,"grileiro":1,"lenhador":1},"water":[5,8],"water_blobs":[1,3],"enemies_on_river":[1,3],"rock_density":[1,3],"trail":0,"river":0,"need_events":["dirt_decides","dirty_hit","drown","src_galafuz"],"par_target":3,"tutorial":false,"sol_nv1":[1,5],"margin_cap":20,"difficulty":3},
{"id":"c2-08","name":"Encanto do Boto","teaches":"O Boto encanta o mais próximo, que bate nos vizinhos; o Saci derruba o encantado","hand":["boto","saci"],"enemies":{"lenhador":3},"water":[2,4],"water_blobs":[1,1],"enemies_on_river":[0,1],"rock_density":[0,2],"trail":0,"river":0,"need_events":["charm_hit"],"par_target":2,"tutorial":true,"sol_nv1":[1,5],"margin_cap":25,"difficulty":2},
{"id":"c2-09","name":"Chega mais perto","teaches":"Tirar a isca: o latido derruba quem o Boto encantaria à toa, e o encanto pega quem tem vizinho","hand":["caramelo","boto","batatao"],"enemies":{"grileiro":1,"lenhador":4},"water":[2,4],"water_blobs":[1,2],"enemies_on_river":[0,1],"rock_density":[1,3],"trail":0,"river":0,"need_events":["charm_hit","src_batatao","bump"],"par_target":3,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":2},
{"id":"c2-10","name":"Baile na beira","teaches":"O latido escolhe o encantado: empurrar alguém para perto do Boto muda quem apanha","hand":["caramelo","boto","iara"],"enemies":{"grileiro":2,"lenhador":2,"turista":1},"water":[5,7],"water_blobs":[1,2],"enemies_on_river":[0,2],"rock_density":[0,3],"trail":0,"river":0,"need_events":["charm_hit","push_drown"],"par_target":3,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":3},
{"id":"c2-11","name":"Zum-zum no céu","teaches":"Drone: o latido não o fere, mas empurrar alguém contra ele dá Bateu; o Saci o derruba","hand":["saci","caramelo"],"enemies":{"drone":1,"grileiro":1,"lenhador":2},"water":[2,5],"water_blobs":[1,2],"enemies_on_river":[0,2],"rock_density":[1,2],"trail":0,"river":0,"need_events":["hit:drone","bump"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":2},
{"id":"c2-12","name":"Bola no ar","teaches":"Ricochete até o drone: a bola gira na pedra e alcança o que voa","hand":["caramelo","batatao","iara"],"enemies":{"drone":2,"grileiro":2,"lenhador":1},"water":[4,7],"water_blobs":[1,2],"enemies_on_river":[1,3],"rock_density":[2,4],"trail":0,"river":0,"need_events":["hit:drone","drown","ricochet"],"par_target":3,"tutorial":false,"sol_nv1":[1,5],"margin_cap":20,"difficulty":3},
{"id":"c2-13","name":"Drone na lama","teaches":"Drone e rio sujo: o latido ajusta o garimpeiro, o Saci acerta dois e a Iara afoga o resto","hand":["saci","caramelo","iara"],"enemies":{"drone":1,"garimpeiro":1,"grileiro":1,"turista":1},"water":[4,7],"water_blobs":[1,2],"enemies_on_river":[1,3],"rock_density":[1,3],"trail":0,"river":0,"need_events":["hit:drone","drown","dirty_hit","dirt_decides"],"par_target":3,"tutorial":false,"sol_nv1":[1,5],"margin_cap":20,"difficulty":3},
{"id":"c2-14","name":"A Cobra acordou","teaches":"A Cobra puxa quem está na margem e aperta todo o rio dela","hand":["cobra"],"enemies":{"lenhador":3},"water":[4,6],"water_blobs":[1,1],"enemies_on_river":[0,1],"rock_density":[0,2],"trail":0,"river":0,"need_events":["pull_hit"],"par_target":1,"tutorial":true,"sol_nv1":[1,5],"margin_cap":25,"difficulty":2},
{"id":"c2-15","name":"Puxa e queima","teaches":"A Cobra puxa para a água; a diagonal e o fogo no rio terminam quem tem 2 de vida","hand":["cobra","saci","galafuz"],"enemies":{"grileiro":2,"turista":1,"lenhador":2},"water":[5,8],"water_blobs":[2,2],"enemies_on_river":[1,2],"rock_density":[1,3],"trail":0,"river":0,"need_events":["pull_hit","src_galafuz","src_saci"],"par_target":3,"tutorial":false,"sol_nv1":[1,5],"margin_cap":20,"difficulty":3},
{"id":"c2-16","name":"Abraço apertado","teaches":"Ordem das ações: o latido limpa a margem, a Cobra puxa e a Iara afoga","hand":["caramelo","cobra","iara"],"enemies":{"grileiro":2,"turista":1,"lenhador":2},"water":[4,7],"water_blobs":[1,2],"enemies_on_river":[0,1],"rock_density":[1,3],"trail":0,"river":0,"need_events":["pull_hit","move_then_hit","drown"],"par_target":3,"tutorial":false,"sol_nv1":[1,5],"margin_cap":20,"difficulty":4},
{"id":"c2-17","name":"Rio sem lei","teaches":"Cobra puxa e aperta, Saci derruba o drone e a Iara lida com água limpa e suja","hand":["cobra","saci","iara"],"enemies":{"garimpeiro":1,"drone":1,"grileiro":2,"lenhador":1},"water":[5,7],"water_blobs":[1,2],"enemies_on_river":[1,3],"rock_density":[1,3],"trail":0,"river":0,"need_events":["pull_hit","dirt_decides","dirty_hit","hit:drone"],"par_target":3,"tutorial":false,"sol_nv1":[1,5],"margin_cap":20,"difficulty":4},
{"id":"c2-18","name":"Boto, brasa e Cobra","teaches":"O puxão monta o encanto: a Cobra põe alguém colado no encantado, e o latido leva outro à brasa","hand":["caramelo","cobra","boto","boitata"],"enemies":{"grileiro":2,"turista":1,"lenhador":2},"water":[3,6],"water_blobs":[1,2],"enemies_on_river":[0,0],"rock_density":[1,4],"trail":[3,5],"river":0,"need_events":["pull_hit","charm_hit","blaze","move_then_hit"],"par_target":4,"tutorial":false,"sol_nv1":[1,6],"margin_cap":5,"difficulty":4},
{"id":"c2-19","name":"Mata ciliar","teaches":"Quatro guardiões: pegada, latido, fogo no rio e canto contra a lama","hand":["curupira","caramelo","galafuz","iara"],"enemies":{"garimpeiro":1,"turista":1,"grileiro":1,"lenhador":2},"water":[5,7],"water_blobs":[1,2],"enemies_on_river":[1,2],"rock_density":[5,8],"trail":0,"river":0,"need_events":["tonto","drown","src_galafuz","dirty_hit","dirt_decides"],"par_target":4,"tutorial":false,"sol_nv1":[1,6],"margin_cap":25,"difficulty":4},
{"id":"c2-20","name":"Prova do Rio","teaches":"Prova final: o latido joga um na água para a Iara afogar; a Cobra puxa outro para o Saci","hand":["caramelo","cobra","saci","iara"],"enemies":{"garimpeiro":1,"drone":1,"turista":1,"grileiro":1,"lenhador":2},"water":[4,7],"water_blobs":[1,3],"enemies_on_river":[0,2],"rock_density":[0,4],"trail":0,"river":0,"need_events":["push_drown","pull_hit","src_saci","hit:drone","dirty_hit","dirt_decides"],"par_target":4,"tutorial":false,"sol_nv1":[1,4],"margin_cap":25,"difficulty":5}
]
```
