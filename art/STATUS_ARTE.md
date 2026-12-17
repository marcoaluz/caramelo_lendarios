# Status da arte

Legenda do manifesto: `pendente` → `gerado` → `aprovado` (só o Marco) · `refazer` · `falhou` · `bloqueado`.

| Onda | Total | Situação (manifesto) |
| --- | --- | --- |
| 0 | 8 | gerado 7, substituído 1 |
| 1 | 56 | aprovado 45, obsoleto 11 (v1 9, v2 2) |
| 2 | 40 | aprovado 33, pendente 7 |
| 3 | 19 | aprovado 8, pendente 11 |
| 4 | 26 | aprovado 12, pendente 14 |
| 5 | 20 | aprovado 5, pendente 15 |
| 6 | 12 | aprovado 5, pendente 5, substituído 1, descartado 1 |
| 7 | 65 | aprovado 22, gerado 10, pendente 33 |
| 8 | 111 | aprovado 71, gerado 15, recomendada (aguarda Marco) 12, pendente 12, substituído 1 |
| 9 | 13 | aprovado 12, bloqueado 1 |

Total do manifesto: 370 itens (contagem de 2026-12-17, conferida por parse de `art/manifesto.json`). O histórico abaixo foi mantido.

## Histórico

- 2026-12-06: onda 2 (kit de UI), piloto aprovado pelo Marco (botão primário v1, painel v2, estrela cheia v1, moeda v1_alpha), em `assets/ui/`.
- 2026-12-07: onda 2, fase 2 revisada: 10 itens `gerado`, nenhum `refazer`, aguardando o Marco. Pendências: remover o fundo das 4 folhas antes do recorte e confirmar o "i" do logo. Detalhes em `art/revisao_20261207-1200.md`.
- 2026-12-09: 14 itens aprovados pelo Marco; turista_afogando_v3 a refazer
- 2026-12-10: 7 itens aprovados pelo Marco (turista_afogando_v3, galafuz_parado, boto_parado, cobra_grande_parado, garimpeiro_parado, drone_parado, e fundo_cap2 na variação v3). Animações copiadas para assets/ com .tres (folhas 6x2, 12 quadros). Geração: 55,5 créditos (saldo 550,51); a importação não gastou créditos. Parados e fundo ligados no jogo; turista_afogando_v3 ainda sem uso no código.

## Onda 8 — cartas: Caramelo (2026-12-10)

11 peças aprovadas pelo Marco em `assets/ui/cartas/`: pose, pose Ultimate, moldura, primeiro plano, ornamento Ultimate, camadas Prata/Ouro/Platina, borda de metal e folhas de metal e madeira (folhas ainda por recortar). Cenário reaproveitado (`mata_manha_v3`). Gasto: 18,5 créditos; saldo 532,01.

Pendente na integração: a bandana da camada Prata invade a janela (subir ou reduzir a camada); ordem das camadas: moldura, Ouro, Platina, Prata.

## Carta do Saci (2026-12-10)

Carta do Saci: 9 peças aprovadas em `assets/ui/cartas/saci/`. Créditos gastos no Saci: 19 (soma das linhas `carta_saci_*` de `art/creditos.csv`).

## Carta da Iara (2026-12-11)

Carta da Iara: 9 peças aprovadas pelo Marco em `assets/ui/cartas/iara/`. Créditos gastos na Iara: 15; saldo 496,01.

- 2026-12-15/16: Curupira, Batatão e Boitatá aprovados pelo Marco e montados em `assets/ui/cartas/` (commit f43bfcc).
- 2026-12-16: lote 8 (cartas, refazer) e lote 9 (trilha) gerados. Saldo 409,51 (`art/creditos.csv`).
- 2026-12-16: 27 peças de cartas (Curupira, Batatão, Boitatá) aprovadas pelo Marco na conversa e montadas (f43bfcc). O commit f040958 diz "nada aprovado" porque registrou só a geração dos lotes 8 e 9.
- 2026-12-16: onda 9, 7 peças da trilha aprovadas pelo Marco na conversa (rio_f1, rio_f3, mata_f2 com tom verde dominante, no_pedra, no_musgo com miolo limpo por tools/clear_center.gd, no_prova, marco) e copiadas para `assets/backgrounds/trilha/` e `assets/ui/trilha/`.
- 2026-12-17: as 7 peças da trilha acima ligadas em `TrailArt.SLOTS` (revisor APROVADO; gate OK). A tabela acima não foi recalculada nesta data.
- 2026-12-17: lote 10 (trilha, 5 peças: portal_mata, portal_rio, cipo_fechado, icone_pegada_atual, icone_lanterna_desafio) gerado, 7,5 créditos. Recomendadas: portal_mata v1, portal_rio v2, cipo_fechado v1, pegada v3, lanterna v2. Aguardando o Marco; slots ainda com `approved=false`, não ligadas.
- 2026-12-17: cartas dos 6 guardiões que faltam: 54 itens `carta_*` criados no manifesto (pendentes).
- 2026-12-17: etapa 1 do lote 1 (Cobra Grande, Boto, Galafuz): lote_11 gerou 9 itens (18 créditos); 6 foram bloqueados por tipo_imagem "background" inválido e refeitos no lote_11b (6 itens, 9 créditos), com cenário em `fixed_background` e primeiro plano em sprite. As 15 peças-base estão com recomendada, aguardando o Marco. Etapa 2 (4 estilos por guardião) não gerada; lote 2 (Mula, Lobisomem, Mãe-de-Ouro) não iniciado.
- 2026-12-17: créditos gastos na sessão 34,5 (7,5 + 27); saldo 375,01 (`art/creditos.csv`).
- 2026-12-17: limpeza aprovada pelo Marco da Ultimate recomendada do Galafuz (v4): cópia `art/raw/carta_galafuz_pose_ultimate/editImage-c3c584e3-v4-limpo.png` sem a estrela de 4 pontas e sem as faíscas azuis (tools/clean_stray.gd, mais apagado manual da estrela). Original intacto; sem créditos. Antes/depois em `reports/galafuz_ult_v4_antes_depois.png`.
- 2026-12-17: o Marco aprovou na conversa as 5 peças do lote 10: portal_mata v1, portal_rio v2, cipo_fechado v1, pegada v3, lanterna v2. Normalizadas e ligadas (`approved=true` em `trail_art.gd`): portais 720x480 com o mesmo vão; cipó 640x238; pegada e lanterna 512x512 com fundo transparente. Originais em `art/raw` intactos.
- 2026-12-17: lote 12 (etapa 2 do lote 1: 12 estilos, 18 créditos) revisado pelo diretor-arte. 10 com `variacao_recomendada` (status `gerado`), 2 a refazer. Nada aprovado: aguarda o Marco.

| Item | Recomendada | Motivo / ajuste |
| --- | --- | --- |
| cobra ornamento_epico | v1 | Voltas de corpo verde com manchas e faixas creme, sem cabeça/olhos, centro vazio e transparente. v2 tem miolo azul opaco; v3 parece várias serpentes soltas. |
| cobra prata_motivo | v1 | Medalhões prata com espiral bem legível, simétricos. Precisa apagar o pergaminho copiado embaixo e subir os medalhões para 25%/75% e 22% (script). Reserva: v2 (limpa, mas pequena e opaca). v3 puxa para bronze. |
| cobra ouro_flora | v2 | Mangue com vitórias-régias, raízes e musgo, sem flor rosa, sem nada no meio; mais limpa e simétrica que v1 (musgo solto) e v3 (faíscas demais). |
| cobra platina_cristais | REFAZER | As 3 saem em verde-água igual ao da Iara (mesmo layout, escudo de madeira). Ver prompt de refação abaixo. |
| boto ornamento_epico | REFAZER | As 3 copiam a moldura (arco de madeira, escudo, pinos; v3 até placa e pergaminho): dupla moldura. A onda rosa e as vitórias-régias são boas. Ver refação. |
| boto prata_motivo | v3 | Prata de verdade, onda em curva, x em 25%/75%; subir de y~14% para 22% e conferir o brilho. v1 está no meio da tela (reposicionável, mas maior que o disco); v2 é cobre. |
| boto ouro_flora | v2 | Lírios rosa e brancos, 4 lanterninhas por lado (diferencia da Iara), sem texto; a mais cheia e limpa. |
| boto platina_cristais | v2 | Rosa-turmalina mais suave que o coral-vermelho de v1/v3 (que lembra o Boitatá/Batatão); pérolas e filigrana de ondas ok. Aglomerados do meio maiores que no guia: ajustar por script. |
| galafuz ornamento_epico | v1 | Anel de chamas em gota azul/ciano, sem rosto, centro vazio; não lembra o Batatão. Limpar a névoa azul do pé (opcional). v2 e v3 têm miolo azul opaco. |
| galafuz prata_motivo | v2 | Medalhão prata com gota, 25%/75% e ~21% de altura (já no lugar), limpo. v1 tem pontinhos soltos; v3 tem miolo de madeira (não é prata). |
| galafuz ouro_flora | v1 | Juncos escuros com espigas, névoa azul-pálida e faíscas ciano, fiel à ficha. v2 e v3 quase sem névoa. |
| galafuz platina_cristais | v3 | Safira com reflexo ciano, pérola pedra-da-lua; azul que ninguém mais usa (Iara jade, Curupira âmbar/esmeralda, Batatão laranja). v1 é azul-royal saturado, v2 apagado. |

Checagens para o arte-runner (0 crédito): `tools/check_alpha.gd` nas 10 recomendadas (alfa fora e dentro da janela; no viewer galafuz ouro v1 aparece transparente e as demais de prata/ouro/platina com fundo claro: confirmar que é alfa e não branco opaco); `tools/clean_stray.gd` em cobra prata v1 (pergaminho), galafuz ornamento v1 (respingos) e galafuz prata v2 (faíscas).

Refações (max 3 créditos; total da etapa 2 = 18 + 3 = 21, dentro dos 25):
- cobra platina (entrada `assets/ui/cartas/iara/platina_cristais.png`, n=3): no prompt atual, trocar a frase das cores por "every crystal cluster is made of pointed crystals in pale silver-blue moonstone and icy blue-white, with only a thin deep emerald vein or one small emerald crystal at the center of each cluster; the overall look is blue-silver, not green, clearly different from mint, jade and aquamarine". Escudinho com gema única azul-prateada. O resto do prompt fica igual.
- boto ornamento_epico (entrada `assets/ui/cartas/iara/ornamento_epico.png`, n=3): "Use this image only as a guide for size and layout of a closed ring ornament; repaint it as a great pink foam wave arching over the top and flowing down both sides, with teal water, pale pink lotus petals, round green lily pads at the two bottom corners, bright star glints and tiny droplets; remove every old shell, flower, leaf and trace of the old colors. Only the ring: no frame, no wood, no arch, no shield, no plank, no parchment, no animal, no dolphin, no face, no characters, no text, no letters, no numbers. Center fully empty and transparent. Hand-painted 2D, gouache and watercolor, dark sepia hand-inked outline, matte, not 3D. Nothing cut off at the edges." (a Iara ornamento é um anel de água turquesa: pedir cor rosa evita copiá-la).
- 2026-12-17: lote 12, checagens do arte-runner (0 crédito). check_alpha: as 10 recomendadas e as 6 variações das refações têm alfa real (a0 de 45% a 98%, quase-branco opaco <=0,11%); o fundo claro no viewer é só o visualizador. Cópias sem alterar originais (`arquivo_limpo` no manifesto): cobra prata v1 `-limpo-pos` (pergaminho apagado e medalhões em x25%/75%, y22%), boto prata v3 `-pos` (medalhões de y~14% para 22%), galafuz épico v1 `-limpo` (névoa do pé enfraquecida, ainda resta um pouco nos cantos baixos), galafuz prata v2 `-limpo` (3 pontos soltos removidos; já estava em ~20%). Refações já geradas, só informativo, escolha do diretor-arte: cobra platina ab4d5246 v1 a v3 continuam verde-água/menta (v2 é a mais azulada, escudo cinza-azulado; nenhuma é azul-prateada de verdade; escudo de madeira nas três); boto épico 09ad89b2 v1 anel rosa e turquesa sem moldura (pétalas, vitórias-régias), v2 anel de onda rosa e turquesa com lótus, vitórias-régias e brilhos, sem moldura, v3 arco/cascata rosa em cima com conchas e base em névoa azulada (mais pesado, lembra arco). Folhas: `reports/cartas_lote12_antes_depois.png`, `reports/cartas_refacoes_cobra_platina_boto_epico.png`.

## Lote 13 — cartas do lote 2 (Mula sem Cabeça, Lobisomem, Mãe-de-Ouro), etapa 1 (2026-12-17)

Revisão do diretor-arte (olhando cada PNG; alfa NÃO conferido por bytes, vale só o que o viewer mostra). 15 itens `gerado` com `variacao_recomendada` no manifesto; **nada aprovado** (só o Marco). Nenhum item reprovado: nenhuma refação do lote 13 é necessária (teto adicional de 8 créditos fica sem uso). Gasto do lote: 27 créditos.

Riscos: **Mula** — nas 8 variações (pose e Ultimate) não há cabeça, focinho, olhos, orelhas nem rosto na chama (chama lisa saindo da coleira), 4 patas, sem sangue. **Lobisomem** — 8 variações com boca fechada, sem marcas de garra, sem gore (os tracinhos nos dedos dos pés são iguais aos da base). **Mãe-de-Ouro** — 8 variações adultas, vestido fechado de gola alta e mangas longas, sem decote, recatadas.

| Item | Recomendada | Reserva | Motivo / ajuste |
| --- | --- | --- | --- |
| mula cenário | v1 | v3 | Estrada de terra vermelha, igrejinha de janela acesa, lua cheia dourada; centro limpo. v2 tem capim escuro no terço de baixo; v3 tem curva e flores no meio. |
| mula primeiro plano | v3 | v1 | Capim só nos cantos, poeira translucida. A faixa flutua no meio da tela: descer à borda de baixo por script. v1 tem poeira opaca; v2 assimétrica. |
| mula pose | v3 | v1 | Corpo robusto como a base, passada viva. v4: a chama faz silhueta de cabeça de cavalo (evitar). |
| mula pose Ultimate | v1 | v3 | Salto com dianteiras esticadas, margem >= 19%. v3 é mais heroica mas a ponta da chama fica a ~15% do topo e tem 2 pontinhos cinza. |
| mula moldura | v4 | v3 | Ferradura legível, medalhões de ferro lisos e foscos. v1 ferradura minúscula e medalhão com brilho; v2 brasão vazio; v3 medalhões em cúpula (aspecto 3D). |
| lobisomem cenário | v1 | v3 | Milharal e cerca sob lua cheia, centro livre, acolhedor. Conferir se a cabeça cobre a lua na montagem. v2: cerca quebrada e caminho claro no meio. |
| lobisomem primeiro plano | v3 | v1 | Já na borda de baixo, centro livre, leve. v2 flutua; vaga-lumes parecem insetos (apagar se incomodar). |
| lobisomem pose | v1 | v2 | Rosto igual à base, mão inteira ao lado da cabeça sem tapar o rosto. v3/v4 aproximam a mão do focinho. |
| lobisomem pose Ultimate | v1 | v3 | Braços em V, perfil, sorriso fechado. v2 e v4 giram o tronco de frente; v2 passa da margem. |
| lobisomem moldura | v2 | v3 | Cerca cinza-marrom, medalhões lisos, lua cheia no brasão, sem garras. **v1 REPROVADA** (confirma o relato): janela com aquarela azul semiopaca e manchas fora da moldura. v4 medalhões com veio. |
| mãe-de-ouro cenário | v2 | — | Parede ocre de valor médio: única em que a personagem dourada não some (v1 e v3 têm centro amarelo-claro). Conferir contraste do contorno na montagem; se faltar, escurecer o centro por script. |
| mãe-de-ouro primeiro plano | v1 | v2 | Simétrico, leve, perto da borda. Apagar a faixa clara opaca da base (y > ~815) por script. v3 pesado (pedras cobrem a barra). |
| mãe-de-ouro pose | v1 | v4 | Rosto e cabelo mais fiéis à base; vestido fechado. |
| mãe-de-ouro pose Ultimate | v1 | v3 | Braços em V, mangas até o pulso. **v2 REPROVADA por margem** (cabelo a ~9% do topo). |
| mãe-de-ouro moldura | v2 | v1 | Pedra ocre com veios finos de ouro, pepita legível no brasão, medalhões lisos. v3 medalhões em cúpula; v4 marrom de madeira com veios brancos. |

Cenário diferente dos 6 já montados/em revisão: Mula = noite de terra vermelha com igrejinha, Lobisomem = milharal com lua cheia, Mãe-de-Ouro = gruta dourada; nenhum repete mata/rio/pântano. Ressalva: com Batatão e Boitatá já são 4 cartas noturnas (luas diferentes: crescente x cheia), aceitável. Compare com `assets/ui/cartas/` (Curupira/Batatão/Boitatá): molduras no mesmo padrão (arco, escudo, medalhões, placa, pergaminho).

Checagens para o arte-runner (0 crédito, `tools/check_alpha.gd`): janela em arco transparente das molduras recomendadas (mula v4, lobisomem v2, mãe-de-ouro v2; lobisomem v1 é a de alfa parcial, descartada); fundo transparente das poses e primeiros planos; o relato de "as outras 11 ok" vale para as molduras, mas o viewer não distingue alfa de branco. Ajustes por script: mula primeiro plano (descer à borda), mãe-de-ouro primeiro plano (apagar faixa clara), mula Ultimate v3 só se escolhida (2 pontinhos).

### Épico do Boto, refação (09ad89b2): recomendada v2

Anel de onda rosa e turquesa com crista de espuma, lótus rosa, vitórias-régias nos cantos de baixo, gotas e brilhos dourados; sem moldura, madeira, escudo, placa ou animal; centro vazio. v1: anel simples e pesado, folhas soltas. v3: arco em cascata rosa com conchas e espuma (pesado; lembra a forma e as conchas da Iara). Conferir por bytes as colunas 0 e 863 (vitória-régia da esquerda e respingos da direita chegam a ~1% da borda); se cortar, encolher por script.

### Platina da Cobra, refação (ab4d5246): confirmado, ainda não serve

O que vi: **v3 é o clone da Iara** (aquamarine/menta, escudo de madeira); **v2** é jade/verde-azulado com miolo esmeralda escuro e escudo de metal cinza-azulado (ainda perto da Iara); **v1** é a mais azul-prateada (cristais gelo/pedra-da-lua pálidos, uma gema esmeralda pequena por aglomerado), diferente da Iara (teal) e do Galafuz (safira). O relato do arte-runner trocou v1 e v2: confirmar olhando as duas. Recomendada **provisória: v1**. O escudo de madeira não é erro (é igual ao da Iara, Galafuz e Boitatá), mas v2 provou que sai em metal platina. A esmeralda ainda está fraca para a Cobra Grande (verde-floresta).

**Nova refação proposta (arte-runner roda; 1,5 crédito, `image edit`, `--image-type ui_asset`, n=3, max 2; total da etapa 2 = 22,5 de 25; saída `art/raw/carta_cobra_platina_cristais_t3/`).**
- Entrada: `art/raw/carta_cobra_platina_cristais/editImage-ab4d5246-v1.png` (a própria v1: já é azul-prateada, então só se muda a cor do cristal central e o material do escudo; evita o viés verde-água da entrada da Iara). Plano B, só se a t3 voltar verde-água: entrada `art/raw/carta_galafuz_platina_cristais/editImage-9991e1c8-v3.png` (safira azul, mesmo layout, ainda não aprovada, serve só de guia) com o mesmo prompt.
- Se a t3 também sair verde-água/menta: parar, usar a v1 de ab4d5246 (sem gastar mais) e avisar o Marco.

Prompt completo (copiar sem alterar):

```
Use this image as the exact guide for the layout, the shapes and the drawing style: a small shield at the top center, one small crystal cluster at the middle of the left side, one at the middle of the right side, one larger crystal cluster at each bottom corner, each cluster standing on a silver filigree base with a round pearly bead, and a completely empty canvas everywhere else. Keep the same positions, the same sizes, the same crystal shapes, the same silver filigree and the same empty areas. Change only the colors and the shield material, for a river serpent legend. In every cluster the tallest central crystal becomes a deep emerald green, rich and dark like forest foliage, with a lighter green highlight along its facets; the smaller side crystals become milky moonstone, pearly white-silver with a faint pale blue sheen. No teal, no aquamarine, no mint and no jade color anywhere. The pearly bead at the foot of each cluster stays white. The shield changes from wood to brushed pale platinum metal with a thin darker silver rim, and holds one single small deep emerald gem set flat and flush in its middle, like an inlay. A few tiny star-shaped glints right next to the gems. Left and right mirrored. Hand-painted 2D game interface element, gouache and watercolor texture, softly painted highlights, hand-inked dark sepia outline, matte painted finish, not 3D, no glossy plastic look. Paint only these separate ornaments, each isolated on its own: do not add any frame, any card border, any wooden or carved frame, any window arch, any banner, name plank, parchment panel or background. Everything else is plain, fully empty and transparent. Nothing cut off at the canvas edges. Front view, no leaves, no wings, no halo, no large glow, no animal, no snake, no characters, no text, no letters, no numbers.
```

Revisão da t3: reprovar se (a) os cristais saírem verde-água/menta/jade de novo, (b) o cristal central ficar do mesmo verde-claro do side, (c) surgir moldura, folha ou animal. Aprovar para recomendação se o central for esmeralda escura e os laterais branco-prateados.

- 2026-12-17: lote 13, arte-runner. Platina da Cobra t3 (1,5 cr, saldo 325,51; etapa 2 = 22,5 de 25): `art/raw/carta_cobra_platina_cristais_t3/editImage-aa461e3c-v1..v3.png`; nenhuma verde-agua/menta (esmeralda + laterais gelo, escudo de metal platina nas tres); nao escolhi, v1 de ab4d5246 segue recomendada provisoria. Checagens de alfa (0 cr): Boto epico v2 colunas 0 e 863 com alfa 0 (conteudo x 7..861), nao precisou de `-limpo`; molduras mula v4, lobisomem v2, mae-de-ouro v2: janela central 35-65% x 25-55% 96% transparente (so uma tira fina em y 465-474); poses e primeiros planos recomendados com borda alfa 0 (so primeiro plano mula tem borda 0,05 e lobisomem/mae-de-ouro ~0,24-0,41, que e o chao). Copias `arquivo_limpo` (originais intactos): mula primeiro plano v3 `-limpo` (descida 296 px ate a borda de baixo), mae-de-ouro primeiro plano v1 `-limpo` (faixa clara apagada). Folha: `reports/cartas_lote13_limpos.png`.
