# Capítulo 1 — A Mata (plano das 20 fases)

Escopo: guardiões Caramelo, Saci, Curupira, Batatão, Boitatá; invasores lenhador, grileiro,
turista, trator; terrenos mata, pedra, trilha (rio raro). A Iara aparece uma vez, emprestada,
na c1-03 (P67). Ids `c1-01` … `c1-20`,
arquivos em `data/levels/cap1_mata/`. Plano feito antes de gerar (skill `nova-fase`, passo 1).
A tabela abaixo traz os valores **finais** (soluções Nv1 e vitórias/margem Nv2 medidas pelo
validador); o bloco JSON da seção "Especificação para o gerador" foi atualizado com os ajustes
da geração (ver "Ajustes feitos nas specs durante a geração").

Legenda de eventos exigidos: `tonto` (pegada do Curupira), `ricochet` (Batatão gira na pedra),
`bump` (Bateu), `splash` (invasor cai no rio), `drown` (a Iara afoga quem caiu), `blaze` (Boitatá incendeia a trilha).
"Exige" = o evento acontece em **toda** solução de Poder 1 da fase (modo `all`), não só na
solução de exemplo. **Iara só na c1-03** (P67, emprestada em Poder 1): é a única fase do
capítulo com `drown`; nas outras, o rio é só fim de deslize (`splash`).

## Tabela do capítulo (valores finais, medidos pelo validador)

Dif = dificuldade 1–5. Sol. Nv1 = soluções em Poder 1 (todas com a mão inteira; tutorial isento
da regra 1–6, mas ficou ≤ 5). Vit. Nv2 = vitórias em Poder 2 (e o par mínimo em Poder 2).
Teto = `margin_cap` gravado na fase (vitórias Nv2 ≤ teto × soluções Nv1). Eventos = os que
acontecem em **toda** solução de Poder 1 (modo `all`), conferidos com `bash tools/godot.sh check <id>`.

| id | Nome | Ensina (`meta.teaches`) | Mão | Invasores | Terreno | Par | Tut. | Eventos em toda solução | Dif | Sol. Nv1 | Vit. Nv2 | Teto |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c1-01 | Late, Caramelo! | O latido empurra e acerta todos na linha | caramelo | lenhador 2 | 0 pedras | 1 | sim | — | 1 | 3 | 3 (par 1) | 25 |
| c1-02 | Pedra no caminho | Empurrão contra pedra dá Bateu e derruba o grileiro | caramelo | grileiro 1, lenhador 1 | 2 pedras | 1 | não | bump | 1 | 1 | 1 (par 1) | 20 |
| c1-03 | Todo mundo pra água! | Combo: o latido empurra para o rio e a Iara afoga quem caiu | caramelo, iara (emprestada) | grileiro 2, lenhador 1 | 0 pedras, 6 de rio | 2 | não | splash, drown | 1 | 4 | 9 (par 1) | 20 |
| c1-04 | Saci no redemoinho | O Saci acerta as quatro diagonais, até 2 casas | saci | lenhador 2 | 0 pedras | 1 | sim | — | 1 | 2 | 2 (par 1) | 25 |
| c1-05 | Empurra e roda | Combo: empurrar para a diagonal do Saci | caramelo, saci | grileiro 1, lenhador 2 | 1 pedras | 2 | não | empurra+golpe | 2 | 4 | 4 (par 2) | 20 |
| c1-06 | Selfie na beira | Empurrar contra a borda dá Bateu; o Saci derruba o invasor no rio | caramelo, saci | turista 1, lenhador 1, grileiro 1 | 0 pedras, 3 de rio | 2 | não | bump, empurra+golpe, splash | 2 | 4 | 13 (par 2) | 15 |
| c1-07 | Pegadas do Curupira | Pegada barra a entrada: o invasor fica Tonto | curupira, caramelo | grileiro 1, lenhador 1 | 1 pedras | 2 | sim | tonto | 2 | 5 | 101 (par 1) | 25 |
| c1-08 | Muro invisível | Empurrar contra a pegada soma Tonto ao latido | curupira, caramelo | grileiro 2, lenhador 1 | 2 pedras | 2 | não | bump, tonto | 2 | 4 | 93 (par 1) | 25 |
| c1-09 | Trio na pegada | Três guardiões: a pegada trava um invasor enquanto latido e diagonal resolvem o resto | curupira, caramelo, saci | turista 1, grileiro 1, lenhador 1 | 3 pedras | 3 | não | bump, tonto | 3 | 4 | 53 (par 2) | 15 |
| c1-10 | Bola de fogo | O Batatão atravessa a linha e gira à direita na pedra | batatao | lenhador 3 | 1 pedras | 1 | sim | ricochet | 1 | 3 | 3 (par 1) | 25 |
| c1-11 | Quina de pedra | A bola gira à direita na pedra | batatao, caramelo | grileiro 2, lenhador 1 | 2 pedras | 2 | não | bump, empurra+golpe, ricochet | 2 | 2 | 14 (par 2) | 15 |
| c1-12 | Trator não sai | O trator tem 3 de vida: três golpes diferentes | batatao, saci, caramelo | trator 1, lenhador 2 | 5 pedras | 3 | não | firm, ricochet | 3 | 5 | 74 (par 2) | 15 |
| c1-13 | Trilha em chamas | O Boitatá queima toda a trilha ligada a ele | boitata | grileiro 1, lenhador 1 | 0 pedras, 3 de trilha | 1 | sim | blaze | 1 | 5 | 5 (par 1) | 25 |
| c1-14 | Puxa pro fogo | Empurrar o invasor para a trilha antes do Boitatá agir | boitata, caramelo | grileiro 2, lenhador 1 | 1 pedras, 5 de trilha | 2 | não | blaze, empurra+golpe | 2 | 4 | 16 (par 2) | 15 |
| c1-15 | Trator na brasa | Fogo vale dobro (2 dano) e o Saci completa o trator | boitata, saci, caramelo | trator 1, lenhador 1, grileiro 1 | 3 pedras, 4 de trilha | 3 | não | blaze, bump | 3 | 3 | 35 (par 3) | 15 |
| c1-16 | Trilha sem saída | Pegada, latido e fogo da trilha numa só jogada | curupira, caramelo, boitata | turista 1, grileiro 1, lenhador 2 | 7 pedras, 3 de trilha | 3 | não | blaze, tonto | 3 | 4 | 45 (par 2) | 12 |
| c1-17 | Trio em ordem | Três guardiões: empurrão, diagonal do Saci e a bola do Batatão fecha | caramelo, batatao, saci | lenhador 1, grileiro 2, turista 1 | 5 pedras | 3 | não | bump | 4 | 3 | 34 (par 2) | 20 |
| c1-18 | Beira do rio em fogo | Latido, diagonal e trilha em fogo: cada guardião limpa um invasor | caramelo, saci, boitata | turista 1, grileiro 1, lenhador 2 | 1 pedras, 3 de trilha, 2 de rio | 3 | não | blaze, empurra+golpe, splash | 4 | 4 | 12 (par 3) | 12 |
| c1-19 | Mata fechada | Quatro guardiões: pegada, latido (Tonto), diagonal e fogo | curupira, saci, boitata, caramelo | lenhador 2, trator 1, grileiro 1 | 4 pedras, 4 de trilha | 4 | não | blaze, firm, tonto | 4 | 2 | 29 (par 3) | 20 |
| c1-20 | Prova da Mata | Prova final: empurrão, ricochete, diagonal, trilha e trator juntos | caramelo, batatao, saci, boitata | trator 1, lenhador 1, grileiro 1, turista 1 | 5 pedras, 6 de trilha | 4 | não | blaze, bump, ricochet | 5 | 2 | 45 (par 3) | 25 |

## Curva e verificação dos requisitos

- Par por fase: 1 1 2 1 2 · 2 2 2 3 1 · 2 3 1 2 3 · 3 3 3 4 4.
  Médias por bloco de 5: 1,4 · 2,0 · 2,2 · 3,4 (sobe). Fases 1–5: par 1–2 (média 1,4).
  Fases 15–20: par 3–4 (média 3,33). O vale no par da c1-10 e c1-13 é esperado: guardião novo
  entra sozinho (tutorial), sem subir o par.
- Elemento novo a cada 3 fases, sempre sozinho primeiro: Caramelo (01), Iara emprestada com
  rio e afogamento (03, a única exceção: combo logo cedo), Saci (04), turista e
  rio sem Iara (06), Curupira (07), Batatão (10), trator (12), Boitatá e trilha (13), combos (16–19), final (20).
- Dificuldade: 1–5 → 1–2; 6–14 → 2–3; 15–20 → 3–5; c1-20 = 5.
- Tutoriais (sim): c1-01, 04, 07, 10, 13.
- `tonto` em: 07, 08, 09, 16, 19 (5 fases; mínimo 4). Na c1-17 e na c1-20 ficou só o que o motor permite (ver ajustes).
- `ricochet` que importa em: 10, 11, 12, 20 (4 fases; mínimo 3). Na c1-17 o ricochete aparece mas é decorativo, não conta.
- Trilha em: 13, 14, 15, 16, 18, 19, 20 (7 fases; mínimo 3).
- Rio (raro): só 03, 06 e 18. `splash` nessas três; `drown` só na 03 (Iara emprestada).
- `bump` exigido em 8 fases: 02, 06, 08, 09, 11, 15, 17, 20 (a c1-03 antiga também exigia; a nova não).
- Invasores novos: lenhador (01), grileiro (02), turista (06), trator (12).
- Par 4 (c1-19, c1-20) exige mão de 4 guardiões. Mãos escolhidas com no máximo 2 direcionais
  (19: Curupira + Caramelo; 20: Caramelo + Batatão, sem Curupira). As duas saíram com par 4 real,
  sem usar a saída de emergência (mão de 3).
- Fases com Curupira usam par ≥ 2, pois ele não causa dano sozinho.

## Ajustes feitos nas specs durante a geração

Todos os ajustes mantêm a tabela e o bloco JSON consistentes. Motivos: (a) specs impossíveis
pelas regras; (b) metas apertadas demais (soluções demais em mapa aberto); (c) 4 guardiões.

- c1-07: dois lenhadores de 1 vida morrem no latido antes de o empurrão contra a pegada
  acontecer (sem Tonto). Virou grileiro 1 + lenhador 1.
- c1-08: `margin_cap` 15 → 25 (padrão da RULES 10.4; com Curupira, Poder 2 vence bastante).
- c1-09: renomeada "Trio na pegada" e 2–3 pedras (era 1–2). Na solução o Tonto cai no
  grileiro, não no turista; o texto `teaches` foi reescrito para refletir o que acontece.
- c1-12: 3–5 pedras (era 1–2); c1-15: 2–3 pedras (era 1); c1-16: 3–7 pedras e lenhador 2
  (era 1 lenhador), `margin_cap` 12 mantido; todos para reduzir soluções em mapa aberto.
- c1-17: o plano exigia `tonto` com Curupira + Batatão + Saci, impossível (ninguém empurra, só o
  latido move invasor). Com Curupira + Caramelo + Batatão (3 direcionais) nenhuma candidata
  passou da margem (Poder 2 vence demais). Virou "Trio em ordem": Caramelo + Batatão + Saci,
  exige `bump` (o ricochete ficou decorativo), `margin_cap` 20, até 6 soluções.
- c1-19: 2–5 pedras, até 6 soluções, `margin_cap` 10 → 20 (4 guardiões abrem muitas vitórias em Poder 2).
- c1-20: mesma razão; mão Curupira → Saci (Caramelo + Batatão + Saci + Boitatá), exige só
  `ricochet` e `blaze`, `margin_cap` 25 (era 10), até 6 soluções, 2–5 pedras. Sem Curupira, o
  `tonto` não é exigido nela.
- A contagem de `tonto` fica em 5 fases (07, 08, 09, 16, 19), acima do mínimo de 4.

## Decisões de planejamento

1. Fases 1–2 só com o Caramelo (par 1): a c1-01 ensina a posicionar, girar e o latido em linha
   (dica igual à da `p01` e guia da primeira partida, CARTOES §12); a c1-02 ensina o Bateu.
   **A c1-03 já é um combo** (P67, pedido do Marco 2026-12-21): Caramelo + Iara, par 2, "Todo
   mundo pra água!". Um latido derruba o lenhador e joga os 2 grileiros no rio; a Iara afoga os
   dois. Motivo: o melhor momento do jogo (empurrar no rio e a Iara afogar) só aparecia na c2-02,
   a 22ª fase. É a **única exceção** a "guardião novo entra sozinho primeiro": a Iara chega antes
   do tutorial dela (c2-01), que continua igual. Repetir o mesmo guardião na mão não existe nas
   regras; fora da c1-03, par 2 só a partir do Saci (c1-05).
2. `bump` é exigido na c1-02 para ensinar "empurrão contra pedra": o grileiro (2 de vida) só cai
   com latido + Bateu. A c1-02 **continua** sendo a fase que ensina o Bateu. A c1-03 antiga
   ("Fila de lenhadores") também exigia `bump`; a nova não exige (os grileiros caem no rio, não
   batem). Onde mais o `bump` é exigido fica na tabela (contagem a cargo do `level-designer`).
3. **Rio na c1-03, na 06 e na 18.** Na c1-03 o rio é de afogar: a Iara está na mão, **emprestada
   em Poder 1** (PROGRESSAO §5: toda fase é jogável com a mão inteira, desbloqueada ou não), e
   afoga quem caiu (`splash` + `drown`). Na 06 e na 18, sem Iara, o rio é só fim de deslize
   (`splash`), com o turista. **A regra do desbloqueio da Iara é a mesma** (PROGRESSAO §21.5: vencer `p10`,
   vencer `c2-20` ou 10 fragmentos). **Muda só o momento:** na c1-03 a Iara é emprestada, como o Curupira nas fases dele, e vencer a fase com ela dá fragmentos a ela (PROGRESSAO §6, passo 4). Assim os 10 fragmentos chegam na c2-03, e não na c2-05. Aceito pelo Marco em 2026-12-21.
4. Trator entra em 12 (3 de vida = 3 guardiões diferentes) e reaparece em 15, 19 e 20.
   Ele não é empurrado nem puxado (`firm`), então Caramelo só conta como golpe de latido.
5. Boitatá causa 2 × P; na c1-15 o trator leva 2 (fogo) + 1 (Saci) e o Caramelo ocupa o 3º golpe
   (ou o empurrão ajuda os outros dois invasores).
6. Dica (`hint`) final de cada fase: ≤ 90 caracteres, sem posição; escrita só na etapa de polimento.

## Pendências do gerador (para o solver-engineer)

`tools/generate_levels.gd` hoje: não gera trilha; `_features` só reconhece `move_then_hit`,
`drown`, `bump`, `splash`, `trator`; grava só ao fim; sem `--tries`; slot é número; saída em
`_candidatas` com `chapter 0`. Para o P08 precisa de:

1. Carregar as specs abaixo (JSON) em vez de `SPECS` fixo; saída `id`/`chapter 1` e nomes.
2. Gerar trilha: caminho ortogonal conectado de N casas (faixa `trail`), em casas de mata, com
   invasores podendo começar nela; ao menos uma casa de trilha ortogonal a uma casa de mata livre
   para o Boitatá (o filtro do solucionador descarta o resto).
3. Novas features (a partir das soluções de Poder 1, modo `all`): `tonto`, `ricochet`, `blaze`,
   `bump`, `splash`, `move_then_hit`.
4. Parâmetros `--tries N`, salvar a cada candidata aceita, e `tutorial: true` aceita até 8 soluções.
5. Para mão de 4, evitar o filtro caro de subconjuntos repetido (limit 1) quando já se sabe que
   o par não pode cair; medir antes (`bash tools/godot.sh bench`).
6. `rock_density` = `[min, max]` de pedras a sortear; `river` = número de faixas de rio (0 ou 1).

## Especificação para o gerador

Uma linha JSON por fase. Chaves: `id`, `name`, `hand`, `enemies` (tipo → quantidade), `rock_density`
([min, max] de pedras), `trail` (`[min, max]` de casas de trilha; `0` = sem trilha), `river`
(faixas de rio), `need_events` (modo `all`, em toda solução Nv1), `par_target` (igual ao tamanho
da mão), `tutorial`, `sol_nv1` ([min, max]), `margin_cap`, `difficulty`.
`enemies_on_trail` = quantos invasores começam em casa de trilha (mínimo).

```json
[
{"id":"c1-01","name":"Late, Caramelo!","hand":["caramelo"],"enemies":{"lenhador":2},"rock_density":[0,0],"trail":0,"river":0,"need_events":[],"par_target":1,"tutorial":true,"sol_nv1":[1,8],"margin_cap":25,"difficulty":1},
{"id":"c1-02","name":"Pedra no caminho","hand":["caramelo"],"enemies":{"grileiro":1,"lenhador":1},"rock_density":[1,2],"trail":0,"river":0,"need_events":["bump"],"par_target":1,"tutorial":false,"sol_nv1":[1,3],"margin_cap":20,"difficulty":1},
{"id":"c1-03","name":"Todo mundo pra água!","hand":["caramelo","iara"],"enemies":{"grileiro":2,"lenhador":1},"rock_density":[0,0],"trail":0,"river":2,"need_events":["splash","drown"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":1},
{"id":"c1-04","name":"Saci no redemoinho","hand":["saci"],"enemies":{"lenhador":2},"rock_density":[0,1],"trail":0,"river":0,"need_events":[],"par_target":1,"tutorial":true,"sol_nv1":[1,8],"margin_cap":25,"difficulty":1},
{"id":"c1-05","name":"Empurra e roda","hand":["caramelo","saci"],"enemies":{"grileiro":1,"lenhador":2},"rock_density":[1,2],"trail":0,"river":0,"need_events":["move_then_hit"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":20,"difficulty":2},
{"id":"c1-06","name":"Selfie na beira","hand":["caramelo","saci"],"enemies":{"turista":1,"lenhador":1,"grileiro":1},"rock_density":[0,1],"trail":0,"river":1,"need_events":["splash"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":15,"difficulty":2},
{"id":"c1-07","name":"Pegadas do Curupira","hand":["curupira","caramelo"],"enemies":{"grileiro":1,"lenhador":1},"rock_density":[0,1],"trail":0,"river":0,"need_events":["tonto"],"par_target":2,"tutorial":true,"sol_nv1":[1,8],"margin_cap":25,"difficulty":2},
{"id":"c1-08","name":"Muro invisível","hand":["curupira","caramelo"],"enemies":{"grileiro":2,"lenhador":1},"rock_density":[1,2],"trail":0,"river":0,"need_events":["tonto"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":25,"difficulty":2},
{"id":"c1-09","name":"Trio na pegada","hand":["curupira","caramelo","saci"],"enemies":{"turista":1,"grileiro":1,"lenhador":1},"rock_density":[2,3],"trail":0,"river":0,"need_events":["tonto"],"par_target":3,"tutorial":false,"sol_nv1":[1,5],"margin_cap":15,"difficulty":3},
{"id":"c1-10","name":"Bola de fogo","hand":["batatao"],"enemies":{"lenhador":3},"rock_density":[1,1],"trail":0,"river":0,"need_events":["ricochet"],"par_target":1,"tutorial":true,"sol_nv1":[1,8],"margin_cap":25,"difficulty":1},
{"id":"c1-11","name":"Quina de pedra","hand":["batatao","caramelo"],"enemies":{"grileiro":2,"lenhador":1},"rock_density":[1,2],"trail":0,"river":0,"need_events":["ricochet"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":15,"difficulty":2},
{"id":"c1-12","name":"Trator não sai","hand":["batatao","saci","caramelo"],"enemies":{"trator":1,"lenhador":2},"rock_density":[3,5],"trail":0,"river":0,"need_events":["ricochet"],"par_target":3,"tutorial":false,"sol_nv1":[1,5],"margin_cap":15,"difficulty":3},
{"id":"c1-13","name":"Trilha em chamas","hand":["boitata"],"enemies":{"grileiro":1,"lenhador":1},"enemies_on_trail":2,"rock_density":[0,1],"trail":[3,5],"river":0,"need_events":["blaze"],"par_target":1,"tutorial":true,"sol_nv1":[1,8],"margin_cap":25,"difficulty":1},
{"id":"c1-14","name":"Puxa pro fogo","hand":["boitata","caramelo"],"enemies":{"grileiro":2,"lenhador":1},"enemies_on_trail":0,"rock_density":[0,1],"trail":[3,5],"river":0,"need_events":["blaze","move_then_hit"],"par_target":2,"tutorial":false,"sol_nv1":[1,4],"margin_cap":15,"difficulty":2},
{"id":"c1-15","name":"Trator na brasa","hand":["boitata","saci","caramelo"],"enemies":{"trator":1,"lenhador":1,"grileiro":1},"enemies_on_trail":1,"rock_density":[2,3],"trail":[4,6],"river":0,"need_events":["blaze"],"par_target":3,"tutorial":false,"sol_nv1":[1,5],"margin_cap":15,"difficulty":3},
{"id":"c1-16","name":"Trilha sem saída","hand":["curupira","caramelo","boitata"],"enemies":{"turista":1,"grileiro":1,"lenhador":2},"enemies_on_trail":0,"rock_density":[3,7],"trail":[3,5],"river":0,"need_events":["tonto","blaze"],"par_target":3,"tutorial":false,"sol_nv1":[1,5],"margin_cap":12,"difficulty":3},
{"id":"c1-17","name":"Trio em ordem","hand":["caramelo","batatao","saci"],"enemies":{"grileiro":2,"lenhador":1,"turista":1},"rock_density":[2,5],"trail":0,"river":0,"need_events":["bump"],"par_target":3,"tutorial":false,"sol_nv1":[1,6],"margin_cap":20,"difficulty":4},
{"id":"c1-18","name":"Beira do rio em fogo","hand":["caramelo","saci","boitata"],"enemies":{"turista":1,"grileiro":1,"lenhador":2},"enemies_on_trail":1,"rock_density":[0,1],"trail":[3,5],"river":1,"need_events":["blaze","splash"],"par_target":3,"tutorial":false,"sol_nv1":[1,4],"margin_cap":12,"difficulty":4},
{"id":"c1-19","name":"Mata fechada","hand":["curupira","saci","boitata","caramelo"],"enemies":{"trator":1,"grileiro":1,"lenhador":2},"enemies_on_trail":1,"rock_density":[2,5],"trail":[4,6],"river":0,"need_events":["tonto","blaze"],"par_target":4,"tutorial":false,"sol_nv1":[1,6],"margin_cap":20,"difficulty":4},
{"id":"c1-20","name":"Prova da Mata","hand":["caramelo","batatao","saci","boitata"],"enemies":{"trator":1,"grileiro":1,"turista":1,"lenhador":1},"enemies_on_trail":1,"rock_density":[2,5],"trail":[4,6],"river":0,"need_events":["ricochet","blaze"],"par_target":4,"tutorial":false,"sol_nv1":[1,6],"margin_cap":25,"difficulty":5}
]
```
