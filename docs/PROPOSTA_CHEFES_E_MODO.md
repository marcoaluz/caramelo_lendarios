# Proposta: elenco de invasores, chefes épicos e um modo novo com as cartas

Pedido do Marco (2026-12-18): "analisar se precisamos de mais inimigos, chefes épicos, quero algo
incrível, e uma sugestão de um tipo diferente de jogo para colocar dentro do jogo que combine com
as cartas épicas".

**É proposta, não é regra.** `docs/RULES.md` (v1.13) continua sendo a fonte da verdade e não muda
até o Marco aprovar. Esta proposta **revisa e amplia** `docs/CHEFES.md` (P21, não aprovado) com a
"couraça que quebra" (DECISOES D6) e a condição A4 (PLANO_EVOLUCAO §3). O P40 (chefes) continua
bloqueado até R2 + OK-E6; nada aqui muda essa fila.

Limites que esta proposta respeita (todos já decididos):
- Uma resolução por posicionamento, sem sorte; invasor não anda sozinho (DECISOES P21, PLANO §4).
- Toda fase tem solução em Poder 1 com `par` guardiões (RULES 10.1); 3★ sem gastar (10.6).
- Estrela e categoria da carta (Bronze…Ultimate) **nunca** mudam regra, Poder ou solução
  (PROGRESSAO §22.2). A única porta que a categoria abre é a das Provas, com Poder fixo no JSON.
- Loja, anúncio real e compra real fora do escopo. Só existem os pontos de entrada falsos
  `AdProvider`/`FakeAdProvider` (P25, PROGRESSAO §13.4 e §19.6) e `FakePurchaseProvider`
  (PROGRESSAO §15.5).

---

## C. Diagnóstico e chefes

### C1. O elenco hoje (contagem nas 60 fases dos capítulos)

| Invasor | Vida | Regra | Cap. 1 (20) | Cap. 2 (20) | Cap. 3 (20) | Total |
| --- | --- | --- | --- | --- | --- | --- |
| Lenhador Lenhoso | 1 | — | 31 | 36 | 19 | 86 |
| Grileiro de Terno | 2 | — | 20 | 25 | 28 | 73 |
| Turista do Pau de Selfie | 2 | desliza | 6 | 8 | 6 | 20 |
| Tratorzão | 3 | firme | 4 | 0 | 9 | 13 |
| Garimpeiro de Draga | 2 | suja o rio | 0 | 8 | 2 | 10 |
| Caçador de Drone | 1 | voa | 0 | 6 | 1 | 7 |
| Influencer do Mato | 1 | escudos | 0 | 0 | 6 | 6 |
| **Fases sem nenhum especial** (só Lenhador, Grileiro, Turista) | | | 16 | 11 | 8 | 35 de 60 |

Fatos que saem da tabela:
1. **74% dos invasores (159 de 215) são Lenhador ou Grileiro**, que só diferem na vida (1 ou 2).
   O jogador lê "um número" e não "um comportamento" na maior parte do tempo.
2. **Cada capítulo ensina 1 ou 2 regras de invasor** (Mata: Turista e Tratorzão; Rio:
   Garimpeiro e Drone; Interior: Influencer). A curva é boa; o que falta é **mistura**: o
   Tratorzão some no Rio, o Drone aparece 1 vez no Interior, o Garimpeiro 2.
3. **Nenhum invasor reage ao que acontece** (todos têm regra de fase 0 ou de movimento). Não há
   "quando leva dano, faz X", e a noite só muda o Lobisomem.
4. **No lançamento** (`launch_chapters`, Interior escondido) o jogador vê 6 tipos; o Influencer
   nunca aparece.
5. **Chefe: não existe nenhum.** `docs/CHEFES.md` (P21) tem 3 propostas paradas; a última fase de
   cada capítulo é "prova" (DECISOES, P52) e a análise já apontou c1-20 e c2-20 como "provas
   finais sem clímax" (PLANO_EVOLUCAO §3, A1).

### C2. Resposta direta

- **Precisamos de mais inimigos? Para o lançamento, não.** O problema não é número de tipos, é
  repetição dos dois comuns e pouca mistura dos especiais que já existem. O remédio barato é de
  fase (level-designer misturar Tratorzão no Rio, Drone e Garimpeiro no Interior), não de regra.
  Depois da R2, **no máximo 1 comum novo por capítulo novo** (C5).
- **Precisamos de chefes? Sim.** É a maior lacuna de "uau" por custo: fim de capítulo sem
  clímax, zero chefe e um desenho já meio pronto. Recomendo **5 chefes**, cada um com **uma regra
  nova**, e uma camada comum de **atos** (2–3 telas por luta) que dá o tamanho "épico" sem quebrar
  o solucionador.

### C3. Regras comuns propostas (valem para os 5)

1. **Chefe é um invasor** terrestre (o Pulverizador começa voando, C4.4), de **uma casa**, que
   conta para a vitória. Uma casa só, de propósito: chefe de 2×2 quebraria distâncias (Boto, ET,
   Cuca, Caipora, Mãe-de-Ouro), empurrão e os contratos do solucionador. O tamanho vem da arte
   (desenho até ~130% da casa, pés dentro dela) e da barra de vida.
2. **No máximo um chefe por fase.** Pode ter capangas (invasores comuns) junto.
3. **Uma regra nova por chefe**, dita numa frase que cabe no cartão (≤ 70 caracteres).
4. **Chefe nunca vira sapo**: a Cuca o ignora e procura o próximo candidato (4.14.2). Motivo: a
   Cuca é paga; se ela desligasse a regra do chefe, a luta épica teria atalho pago.
5. **Atos** (novo, opcional por luta):
   1. A luta é uma lista de 2 ou 3 atos. **Cada ato é uma fase JSON completa** (mapa, invasores,
      mão, `par`) e passa sozinho pelas regras 10.1–10.5. Nada passa de um ato para o outro:
      nem vida a mais, nem guardião, nem sujeira, nem fogo.
   2. Em todo ato que não é o último, o chefe tem `flee_at` = N (≥ 1). **Quando a vida dele fica
      ≤ N depois de um dano, ele foge**: evento `flee`, sai do tabuleiro e libera a casa como um
      derrotado. Fuga não é derrota: sem `defeat`, sem `gold`. A vitória continua "nenhum invasor
      vivo" (RULES 3.1.3 não muda); o chefe fugido conta como fora.
   3. O ato seguinte começa com o chefe na vida escrita no JSON (em geral, N).
   4. Perdeu um ato: repete só aquele ato. Estrelas da luta = **a menor** entre os atos.
   5. **Custo no solucionador: linear.** Cada ato é validado sozinho; a única mudança é o "dano
      que falta" contra o chefe ser `vida − N` em vez de `vida` (teto e `_hopeless`).
6. **Cartas e Ultimates na luta (só visual, nunca regra):**
   1. Cada chefe tem um **guardião rival** do folclore. O cartão de entrada mostra a carta do
      rival: pose Ultimate com ornamento épico se o jogador tem esse guardião em 5★, senão a pose
      de carta.
   2. **Golpe final**: se o golpe que derruba o chefe vem de um guardião em Ultimate, toca o
      finalizador dele (o enfeite que a PROGRESSAO §22.2 já liga ao Ultimate).
   3. **Carta de Chefe**: vencer dá a carta do chefe na Galeria (moldura "vilã" de ferro
      enferrujado, sem estrelas, sem Poder). Coleção pura.
   4. **Revanche Lendária** (opcional): versão difícil de cada luta, aberta quando a carta do
      rival chega a Ouro (★3). Poder fixo no JSON, igual para todos que entram (modelo das Provas,
      PROGRESSAO §20.5 e §22.2). Fragmento só vem de jogar, então ninguém compra a entrada.
7. **Poder 2 nunca é exigido.** As regras de margem (10.4) valem; a "Ajuda: Poder 2" continua
   dando no máximo ★.

### C4. Os 5 chefes

Ordem de ação usada nos exemplos (RULES 3.2): Cuca 1, Mula 2, Caramelo 3, Cobra 4, ET 5, Boto 6,
Saci 7, Batatão 8, Boitatá 9, Galafuz 10, Iara 11, Lobisomem 12, Mãe-de-Ouro 13.

#### C4.1 Rei do Desmate (`trator_rei`) — fim do Cap. 1, A Mata

- **Tema**: o Tratorzão-chefe da madeireira contra o **Curupira** (rival) e o Caramelo, os donos
  da mata.
- **Cartão**: `Rei do Desmate: só sente golpe depois de bater em alguma coisa.`
- **Regra nova — couraça que quebra** (D6). Vida 4, **não é firme** (move-se como comum, não
  desliza).
  1. Começa **com couraça**. Com couraça, **dano de guardião vira 0** (evento `armor_block`,
     "Tóim!"), antes do escudo: o escudo fica intacto.
  2. O primeiro **dano de ambiente** (Bateu, Tonto, Queimou) que tirar vida dele tira 1 e
     **quebra a couraça** (evento `armor_break`). Se o escudo do Influencer absorver esse dano, a
     couraça fica.
  3. Sem couraça, todo dano é normal.
  4. Ato 1 "A serraria": vida 4, `flee_at` 2 (quebrar + um golpe). Ato 2 "A clareira": vida 2,
     **couraça nova** ("remendou a lata"): precisa quebrar de novo e terminar.
- **Leitura de exemplo**: Caramelo late no Rei com uma pedra atrás: "Tóim!" (0), empurrão contra a
  pedra, Bateu −1 (vida 3), couraça cai. Saci (7) −1 (vida 2): no Ato 1 ele já foge aqui.
- **Interações**: o latido (3) fere antes de empurrar, então o golpe dele bate na couraça e o
  empurrão a quebra: o Rei vira o **chefe do empurrão**. Curupira quebra com Tonto (pegada); Mula
  com Queimou (fogo, depois de ser empurrado nele); ET com a soltura em casa ocupada, pegada ou
  fogo. Cobra puxa sem Bateu: não quebra. Boitatá, Iara, Galafuz, Lobisomem, Boto (golpe do
  encantado): 0 até quebrar. Mãe-de-Ouro escolhe pela vida (≤ P), mas com couraça o golpe é 0, sem
  `gold`. Caipora: o +1 entra antes da couraça e também vira 0. Boi-bumbá: mandar o Caramelo para
  o fim é um erro clássico (a couraça fica até ele agir).
- **Solucionador**: estado novo por invasor (couraça), igual ao escudo (`copy_from`/`reset`). Os
  tetos normais continuam válidos (só perdem poda). Poda forte e grátis: subconjunto sem nenhum
  guardião que cause dano de ambiente (Caramelo, Curupira, Mula, ET) cai em `_hopeless`. Espaço de
  busca igual. **Risco baixo.**
- **Visual** (2D chapado em cel, linha sépia, 2 tons, perfil virado para a esquerda; nunca 3D):
  trator amarelo gigante e enferrujado, coroa de motosserras, couraça de chapas rebitadas,
  fumaça preta. Sem couraça: chapas soltas, parafusos voando, cara de espanto.
- **Arte**: base parada, variante "sem couraça", retrato do cartão de entrada, carta de chefe
  (pose + cenário da serraria) ≈ 5 imagens (~8–10 créditos). Golpe, Tóim e derrota por tween
  (modo enxuto). Animação gerada só se o Marco quiser (≈ 9 créditos cada).

#### C4.2 Draga Monstra (`draga`) — fim do Cap. 2, O Rio

- **Tema**: a balsa-draga do garimpo ilegal contra a **Iara** (rival) e a Cobra Grande.
- **Cartão**: `Draga Monstra: suja o rio dela; ferida, o rio volta a ficar limpo.`
- **Regra nova — rio que limpa.** Vida 4, firme (como o Tratorzão), só começa no Rio.
  1. **Fase 0**, junto com os Garimpeiros (ordem da lista): suja `R_D` = as casas de Rio ligadas
     à casa dela por Rio na ortogonal (a mesma região da Cobra, 4.9.1). Evento `dirty`.
  2. **Toda vez que a Draga perde vida** (por qualquer dano), as casas sujas de `R_D` voltam a
     ficar **limpas** (evento `clean`, casas em ordem de leitura). É a única exceção ao "nunca
     volta a ficar limpo" (RULES 1); vale só para `R_D` e só por causa dela.
  3. Ato 1 "O remanso": vida 4, `flee_at` 2, com Garimpeiros. Ato 2 "A cachoeira": vida 2, com
     Drones.
- **Leitura de exemplo**: Cobra (4) aperta a Draga (−1): "o rio limpou!". Galafuz (10) −1. Iara
  (11) afoga a Draga e todo capanga que ainda está no rio dela (−2 cada).
- **Por que muda o C2 do P21**: lá a Iara ficava inútil no rio da Draga (problema A4). Aqui a
  sujeira é o **cadeado** e ferir a Draga é a **chave**: a ordem global (Cobra 4, Galafuz 10,
  Iara 11) vira o puzzle.
- **Interações**: Garimpeiro que entra no rio depois do `clean` suja de novo (regra normal); o
  próximo dano na Draga limpa de novo. Latido: `P` + `firm`. Mula, Saci, Batatão, Boto, Lobisomem
  normais. Boitatá nunca (não está em Trilha). Mãe-de-Ouro: vida ≤ P, golpe normal, `gold`. ET:
  `firm` (como o Tratorzão). Caipora: +1 no dano de guardião, e o `clean` sai do mesmo jeito.
- **Solucionador**: `R_D` depende só do mapa (fase 0 roda uma vez, otimização 7). **Contrato a
  ajustar**: o alcance da Iara exclui `S0` (4.6.5); com Draga, `R_D` tem de ficar **dentro** do
  alcance (pode limpar). Esquecer isso perde soluções: teste obrigatório. Fora do gerador
  (`_dirt_decides` não tem gêmeo): fases feitas à mão. Espaço de busca igual. **Risco médio.**
- **Visual**: balsa enorme de lata remendada, caçambas da esteira como dentes, canos como
  tentáculos, dois faróis como olhos, lama marrom escorrendo. Ferida: lama sumindo, água azul
  voltando em volta dela.
- **Arte**: base, variante "ferida", retrato, carta (pose + cenário do remanso) ≈ 5 imagens; o
  `clean` é um efeito de piso (rio sujo → rio limpo, as duas texturas já existem).

#### C4.3 Coronel Bigodão da Cerca (`coronel`) — fim do Cap. 3, O Interior

- **Tema**: o grileiro-coronel que cerca a terra contra o **Lobisomem** (rival) e a Mula.
- **Cartão**: `Coronel Bigodão: ninguém fica nas 8 casas em volta dele.`
- **Regra nova — cerca** (C3 do P21, mantida). Vida 4, move-se como comum.
  1. A cerca são as casas a Chebyshev 1 da casa de **início** dele. Nenhum guardião pode ser
     posto nelas (nova recusa no posicionamento, texto do P21). Na resolução a cerca não existe.
  2. Ato 1 "A porteira": **dia**, vida 4, `flee_at` 2. Ato 2 "O curral": **noite**, vida 2, com
     Influencer ("cabo eleitoral") dando escudo.
- **Leitura de exemplo**: o Lobisomem não pode começar colado; o Caramelo empurra o Coronel para
  perto dele; à noite o Lobisomem (12) tira 3.
- **Interações**: guardião de contato (Lobisomem, Iara colada, Boto colado) só o alcança se ele
  for empurrado, puxado ou solto (ET) antes. Pegada e fogo podem cair na cerca. Todo o resto
  normal (latido empurra, Cobra puxa, Iara afoga).
- **Solucionador**: só muda a lista de casas válidas (até 8 a menos): busca **menor**. Uma função
  única `fence_cells(level)`. **Risco baixo**; conferir margem (10.4) porque a vida 4 sem couraça
  cede ao Poder 2.
- **Visual**: fazendeiro baixinho e largo, chapéu de couro, bigode enorme em espiral, rolo de
  arame farpado no ombro, botina com espora. A cerca no tabuleiro: mourões e arame hachurado.
- **Arte**: base, retrato, carta (pose + cenário do curral à noite), peça da cerca ≈ 4–5 imagens.
- **Observação**: o Interior fica escondido no lançamento; o Coronel entra com ele.

#### C4.4 Teco-Teco do Veneno (`pulverizador`) — Cap. 4 futuro, temporada ou fim da Expedição

- **Tema**: o avião pulverizador de agrotóxico contra a **Mãe-de-Ouro** e o Lobisomem, guardiões
  da roça e da serra (rival: Saci, que com o Batatão derruba voador desde o Cap. 1).
- **Cartão**: `Teco-Teco do Veneno: voa até levar o 1º golpe; aí cai e vira alvo.`
- **Regra nova — rasante.** Vida 4.
  1. Começa **voando**: vale a regra do drone (5.3): só Saci e Batatão o acertam, o ET o leva,
     ninguém o empurra; bloqueia movimento (Bateu).
  2. **Na primeira vez que perde vida, ele pousa** (evento `land`) na casa onde está e vira
     **invasor terrestre comum** até o fim da resolução (se a casa for Rio, fica na água, sem
     `splash`, como o drone sapo, 4.14.4).
  3. Ato 1 "O milharal" (dia), Ato 2 "A serra" (noite).
- **Leitura de exemplo**: Saci (7) acerta: pousou. Boitatá (9) queima a trilha embaixo dele (−2);
  à noite o Lobisomem (12) termina (−3). Iara (11) afoga se ele caiu no rio limpo.
- **Interações**: tudo que age **antes** do Saci (Mula 2, Caramelo 3, Cobra 4) não o vê; depois do
  pouso, Boitatá, Galafuz, Iara, Lobisomem e Mãe-de-Ouro o acertam. ET (5) leva o avião ainda
  voando para cima de uma trilha ou de um rio e prepara o pouso. Boi-bumbá: mandar o Caramelo
  para o fim permite empurrar o avião já pousado. Cuca: ignora (C3.4).
- **Solucionador**: estado "pousado" por invasor, igual ao sapo da Cuca (tipo efetivo). Os tetos
  precisam valer para o tipo efetivo: usar o pior caso (terrestre) quando houver Pulverizador
  (perde poda, não solução). **Risco médio; fica barato depois do P64 (Cuca)**, que cria a
  máquina de tipo efetivo. Por isso vem por último.
- **Visual**: teco-teco amarelo e verde-veneno, hélice suja, nuvem verde saindo das asas, piloto
  de óculos e máscara. Pousado: asa torta, hélice parada, nuvem dissipando.
- **Arte**: base voando, variante pousado, retrato, carta ≈ 5 imagens. A nuvem é efeito de tween.

#### C4.5 Doutor Grileirão (`grileirao`) — final da campanha ou chefe da Expedição

- **Tema**: o chefão de terno dourado, dono do cartório, por trás de todos os invasores, contra
  **todos os Lendários** (rival: Caramelo; o cartão de entrada mostra as cartas do time).
- **Cartão**: `Doutor Grileirão: não sente nada enquanto tiver capanga em pé.`
- **Regra nova — papelada.** Vida 3, move-se como comum.
  1. **Enquanto houver outro invasor vivo, ele não leva dano nenhum** (de guardião ou de
     ambiente): evento `immune`, "Tem papel!", antes do escudo (o escudo fica intacto). Empurrado
     contra algo, para como sempre, mas sem perder vida.
  2. Caído o último capanga (capanga não foge; só chefe foge), daí em diante o dano é normal,
     inclusive dentro da mesma ação.
  3. Três atos: "O cartório" (Lenhadores e Grileiros), "A comitiva" (Influencer e Drone), "O
     palanque" (Tratorzão e Turista).
- **Leitura de exemplo**: Saci (7) derruba o último capanga; Boitatá (9) queima a trilha com o
  Grileirão em cima (−2); Iara (11) termina se ele foi empurrado para o rio.
- **Interações**: é o chefe da **ordem de ação**: quem age cedo limpa os capangas, quem age tarde
  termina o chefe. Brilha com o Boi-bumbá (manda o finalizador para o fim) e com a Caipora (+1 no
  golpe que conta). Mãe-de-Ouro (13, a última) é finalizadora natural. Escudo do Influencer: vale
  normalmente quando a papelada cai.
- **Solucionador**: sem estado novo (a imunidade lê "há outro invasor vivo?"). Tetos normais
  continuam válidos. Espaço de busca igual. **Risco baixo.**
- **Visual**: homem enorme de terno dourado e gravata de cifrão, pasta de documentos que
  transborda, carimbo gigante na mão, óculos escuros. Papelada: folhas girando em volta dele
  (some quando a imunidade cai).
- **Arte**: base, variante "sem papelada", retrato, carta (pose + cenário do cartório) ≈ 5 imagens.

### C5. Invasores comuns novos (só depois da R2, um por capítulo novo)

| Invasor | Vida | Regra (uma frase) | Onde | Por que | Custo |
| --- | --- | --- | --- | --- | --- |
| **Lancheiro do Jet-ski** (`lancheiro`) | 2 | "No rio, a lancha não para": movido para dentro do Rio, continua deslizando pelo Rio na mesma direção até sair dele, bater (Bateu) ou ser parado; em terra, move 1 como comum | Rio (cap. 2 ou expansão) | dá ao Rio um comum com comportamento (o Rio tem 11 fases sem especial); reaproveita o deslize do Turista (3.4.7) com uma condição | baixo; 1 sprite |
| **Queimador do Fósforo** (`queimador`) | 2 | "Quando cai, a casa dele pega fogo"; ele mesmo não leva Queimou | Interior ou expansão | primeiro invasor que **reage**; o fogo (4.12) já existe; abre cadeias com o empurrão do Caramelo | baixo; 1 sprite |

Recomendação: **nenhum antes da R2**. Se houver capítulo novo, o Lancheiro primeiro.

### C6. Recomendação ordenada (chefes)

1. **Rei do Desmate** (couraça que quebra): mais barato, já decidido em D6, entra no lançamento
   (Mata), ensina o empurrão. Piloto da camada de **atos**.
2. **Draga Monstra** (rio que limpa): resolve o A4, entra no lançamento (Rio), combo da ordem.
3. **Doutor Grileirão** (papelada): regra mais simples de ler, risco baixo, final épico; serve
   também à Expedição (D2).
4. **Coronel Bigodão** (cerca): junto com o Interior.
5. **Teco-Teco do Veneno** (rasante): depois do P64 (Cuca), que deixa o tipo efetivo pronto.

Custo de arte dos 5: ≈ 25 imagens (≈ 40–50 créditos Ludo, saldo atual 221,01), sem animação
gerada. Com 2 animações por chefe: +90 créditos e cuidado com VRAM (o ET já ficou sem animação
por ~41 MB).

---

## D. Um modo novo que combine com as cartas épicas

Modos que já existem ou estão desenhados: campanha, Treino, Desafio do Dia, Modo Infinito,
Monte a equipe (P39), Provas (P45). As 3 opções abaixo são diferentes deles. Em todas, a
categoria da carta é só visual (PROGRESSAO §22.2), Poder 1 para todos e nada pago dá vantagem.

### D1. Duelo de Causos (cartas por turnos contra um chefe) — "um tipo diferente de jogo"

- **Como joga**: mesa com 5 rodadas. O chefe (os vilões do C4) mostra **as 5 cartas dele,
  abertas e na ordem** em que vai jogar. O jogador tem 5 cartas de guardião (mão dada pelo
  duelo) e escolhe qual joga em cada rodada. Maior **Força** vence a rodada; empate, ninguém.
  Vence quem ganhar 3 rodadas. Cada guardião tem um **causo** (efeito de uma frase) que imita o
  golpe do tabuleiro:
  - Caramelo `Late`: a próxima carta do chefe vai para o fim da fila (empurrão).
  - Saci `Redemoinho`: troca de lugar as duas próximas cartas do chefe.
  - Curupira `Pegadas`: a próxima carta do chefe perde 1 de Força.
  - Cobra `Puxão`: puxa a última carta do chefe para a próxima rodada.
  - ET `Abdução`: tira uma carta do chefe da fila e põe onde você escolher.
  - Lobisomem: nas rodadas 4 e 5 ("noite") vale Força +2.
  - Mãe-de-Ouro: vence qualquer carta de Força 1.
  - Cuca: a próxima carta especial do chefe vira sapo (Força 0).
  - (Os outros seguem o mesmo molde; lista fechada na especificação.)
- **Como reaproveita as cartas**: aqui a carta **é** a peça. A carta animada (P47) aparece
  inteira na mesa; Ultimate joga com aura, ornamento épico e finalizador (só visual). Os chefes
  ganham cartas de ameaça (Motosserra, Lama, Arame, Veneno, Carimbo).
- **Regras e solucionador**: arquivo de regra puro e novo (`scripts/duel/`), fora de
  `rules.gd`. Força fixa por guardião, igual para todos (nunca por estrela). O validador testa
  todas as ordens: 5! = 120 × escolhas do ET ≤ alguns milhares de estados, milissegundos. Mesmas
  regras de qualidade: 1–6 vitórias em 3 rodadas no mínimo; ★★★ = 5 a 0.
- **Escopo para dev solo**: **pequeno a médio**. Uma tela, um arquivo de regra, ~15 duelos à
  mão, sem mudar o motor do tabuleiro, sem mexer em fases nem goldens. Arte: fundo da mesa,
  verso de carta, ~5 cartas de ameaça por chefe.
- **Determinismo**: total (sem embaralhar, sem compra de carta; tudo aberto).
- **Monetização sem pay-to-win**: nada novo. Mão dada pelo duelo, com emprestados (a Cuca paga
  entra emprestada, como nas fases). Recompensa: fragmentos de quem jogou (só de jogar).
- **Prós**: é realmente outro jogo; mostra as cartas épicas em tela cheia; barato; regra curta;
  validação trivial; dá vida aos vilões fora do tabuleiro.
- **Contras**: mais raso que o tabuleiro (risco de enjoar depois de ~20 duelos); exige uma
  segunda folha de regras para ensinar; os causos precisam de balanço próprio; tudo aberto pode
  virar "conta de cabeça".

### D2. Expedição Lendária (rota de 5 tabuleiros + chefe, com escolha de cartas)

- **Como joga**: uma rota por semana (semente fixa, offline, como o Desafio do Dia). Começa com
  3 cartas; depois de cada tabuleiro vencido escolhe **1 de 2 cartas** oferecidas para o baralho.
  Carta usada num tabuleiro **descansa** o tabuleiro seguinte ("fôlego"). Tabuleiro 6 = uma luta
  de chefe com atos (C3.5).
- **Como reaproveita as cartas**: a escolha é feita com as cartas grandes (P47), lado a lado;
  Ultimate mostra o ornamento épico. Selo da expedição e Carta de Chefe na Galeria.
- **Regras e solucionador**: **motor e regras iguais**; só um invólucro de rota. O gerador do
  Infinito faz os tabuleiros; a conferência anda por **todos os caminhos de escolha** (2⁵ = 32 ×
  descanso) e exige que cada tabuleiro tenha solução com a mão daquele caminho. ≈ 32 × 6 solves
  por rota, com o teto de trabalho do Infinito (`WORK_CAP`): cabe no gate se as mãos ficarem ≤ 4.
- **Escopo para dev solo**: **médio**. Tela de escolha, máquina de estados da rota, extensão do
  gerador, seção nova no perfil. Depende dos chefes existirem.
- **Determinismo**: total (semente → tabuleiros e ofertas; só a escolha é do jogador).
- **Monetização sem pay-to-win**: nada vendido. Se houver limite de uma rota por dia, no máximo o
  `FakeAdProvider` existente para "+1 tentativa hoje" (mesmo padrão da energia, §19.6), nunca
  para trocar oferta de carta.
- **Prós**: usa o que o jogo faz melhor (o puzzle); dá destino aos chefes; coleção e decisão
  estratégica (qual carta guardar); reaproveita gerador, solucionador e cartas.
- **Contras**: não é "outro tipo de jogo" (é o mesmo puzzle com moldura); validação por caminhos
  pesa no gate; perfil muda (versão nova, migração); difícil de explicar o descanso em uma linha.

### D3. Noite da Fogueira (defesa curta em 3 ondas)

- **Como joga**: um tabuleiro, 3 ondas de invasores escritas no JSON. Antes de cada onda o
  jogador põe **1 guardião novo** (escolhido entre 2 cartas); **os guardiões postos ficam** de uma
  onda para a outra. Cada onda é uma resolução normal; sobrou invasor, perdeu. Fogo, pegadas e
  sujeira somem entre as ondas.
- **Como reaproveita as cartas**: escolha da carta a cada onda; a fogueira acende mais a cada
  onda vencida; Ultimate entra com o ornamento.
- **Regras e solucionador**: motor igual. Como cada onda acrescenta um guardião e os anteriores
  ficam, a busca é a de **um posicionamento de 3 guardiões** com 3 conferências por folha:
  custo parecido com uma fase de `par` 3 de hoje. Regras de linha e coluna valem para o conjunto.
- **Escopo para dev solo**: **médio**. Estado entre ondas na interface, conferência nova no
  validador, ~10 noites à mão.
- **Determinismo**: total (ondas escritas; nenhum invasor anda sozinho, só aparece).
- **Monetização sem pay-to-win**: nada novo; fragmentos de quem jogou.
- **Prós**: sensação de "segurar a linha" sem quebrar as regras; reaproveita o motor; partida curta
  (3 toques de RESOLVER).
- **Contras**: guardião que fica pode atrapalhar a onda seguinte (Bateu contra ele, linha
  bloqueada), o que é profundo mas confuso no celular; interface nova de "ondas"; parece "defesa"
  mas os invasores não andam, o que pode frustrar quem espera tower defense.

### D4. Recomendação

1. **Duelo de Causos, como piloto pequeno** (10–15 duelos, sem PvP): é o único que é de fato um
   "tipo diferente de jogo", é o que mais mostra as cartas épicas e é o mais barato e seguro de
   validar. Medir no teste se as pessoas voltam a ele.
2. **Expedição Lendária** depois dos chefes: é o modo de longo prazo (rota semanal + chefe), mas
   depende do C4 e mexe no perfil.
3. **Noite da Fogueira**: não agora; guardar para quando houver dado de que o jogador quer
   partidas mais longas.

Ordem geral sugerida (depois da R2): Rei com atos (piloto) → Draga → Duelo de Causos (piloto) →
Grileirão → Expedição → Coronel (com o Interior) → Teco-Teco (depois do P64).

---

## O que o Marco precisa decidir

1. Esta lista substitui o `docs/CHEFES.md` como base do P40? (sim / não)
2. Aprova cada chefe? Responder sim ou não para: (a) Rei do Desmate com couraça que quebra;
   (b) Draga Monstra com rio que limpa; (c) Coronel com cerca; (d) Teco-Teco do Veneno com
   rasante; (e) Doutor Grileirão com papelada.
3. Lutas em **atos** (2–3 telas, chefe foge e volta)? (sim / não, só uma tela por chefe)
4. Perdeu um ato: (a) repete só o ato (recomendado) ou (b) recomeça a luta inteira?
5. O ato em que o jogador parou fica salvo no perfil ao fechar o jogo? (sim / não, recomeça do
   ato 1)
6. A luta de chefe é (a) uma 21ª fase do capítulo, num nó próprio depois do portal
   (recomendado), ou (b) substitui a fase 20?
7. Chefes imunes à Cuca, para a guardiã paga não virar atalho? (sim, recomendado / não)
8. Carta de Chefe na Galeria ao vencer, só coleção? (sim / não)
9. Revanche Lendária aberta pela carta do rival em Ouro (★3), com Poder fixo no JSON? (sim /
   não / depois)
10. Arte dos chefes: (a) imagem parada + tween (≈ 40–50 créditos os 5, recomendado) ou (b) com 2
    animações geradas por chefe (+≈ 90 créditos e mais VRAM)?
11. Invasores comuns novos: (a) nenhum até a R2 (recomendado); (b) Lancheiro no Rio; (c)
    Queimador no Interior; (d) os dois.
12. Pedir ao level-designer, depois da R2, mais mistura dos especiais existentes (Tratorzão no
    Rio, Drone e Garimpeiro no Interior)? (sim / não)
13. Modo novo: (a) Duelo de Causos piloto (recomendado); (b) Expedição Lendária; (c) Noite da
    Fogueira; (d) nenhum agora.
14. No Duelo de Causos, a mão é (a) dada pelo duelo (recomendado) ou (b) montada pelo jogador com
    as cartas desbloqueadas?
15. O P40 (chefes) continua esperando a R2 e o OK-E6? (sim, recomendado / não, adiantar o Rei)
16. Ordem de implementação: Rei → Draga → Grileirão → Coronel → Teco-Teco? (sim / outra ordem)
