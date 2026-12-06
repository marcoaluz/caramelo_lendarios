# Caramelo e os Lendários — Plano de Melhorias e Estratégia

Dec 4, 2026 · @Marco Aurélio Luz

A estratégia é inverter a ordem do projeto: **provar que o jogo é divertido com o menor esforço possível, e só depois investir em Capítulo 3, arte e loja.** Hoje a engenharia está muito à frente da validação: são 50 fases prontas e nenhum jogador testou.

Este plano responde aos 6 problemas da análise de 04/12/2026, nesta ordem de gravidade:

| # | Problema | Resposta em uma linha |
| --- | --- | --- |
| 1 | Ninguém jogou ainda | Teste com 5 a 8 pessoas na semana 1, com critério para seguir ou mudar |
| 2 | Gênero de nicho | Fases mais curtas, tentativa e erro rápida e reação em cadeia como espetáculo |
| 3 | Monetização fraca | Anúncio com recompensa e dicas como base; o Poder vira progressão ganha jogando |
| 4 | Conteúdo acaba rápido | Modo Infinito com o gerador e o solucionador que já existem |
| 5 | Arte cara e inexistente | Arte simples, começando pelo Caramelo, e vídeo curto antes de lançar |
| 6 | Complexidade crescente | Lançar com 2 capítulos e 9 guardiões; o Capítulo 3 vira atualização |

## 1. Testar com pessoas antes de construir mais

O teste responde à pergunta do README ("posicionar e assistir dá prazer?") e custa uma semana. Sem ele, cada prompt novo é uma aposta.

**Preparação (meio dia de trabalho):**

1. Fechar o P12 e enviar tudo ao GitHub.
2. Carregar os capítulos 1 e 2 no jogo, com um menu simples de capítulo e fase.
3. Gerar um APK de debug e instalar em 2 ou 3 celulares Android comuns, incluindo um modelo básico.

**Como testar:**

- Chamar 5 a 8 pessoas fora da sua bolha, de preferência quem joga no celular por hábito, e não só quem gosta de jogos de lógica.
- Entregar o celular sem explicar nada e só observar. Ajudar apenas se a pessoa ficar travada por mais de 2 minutos.
- Gravar a tela e o rosto, com permissão: mostra onde o dedo hesita, coisa que a pessoa não diz.
- No fim, fazer 3 perguntas: o que achou mais legal, o que irritou, e se jogaria em casa.

**O que anotar de cada pessoa:**

| Medida | Como medir |
| --- | --- |
| Tempo até o primeiro Resolver | Cronômetro, em segundos |
| Onde travou | Número da fase e o motivo |
| Fases jogadas | Quantas antes de devolver o celular por conta própria |
| Pediu mais? | Sim ou não: perguntou "tem mais?" ou continuou jogando |
| Repetiu por estrelas | Se voltou a uma fase vencida para buscar 3★ |

**Critério de decisão:** se pelo menos 5 de 8 pessoas jogarem 10 fases ou mais sem você pedir, siga o plano. Se quase todas pararem antes da fase 5, o problema está no núcleo do jogo, e o foco passa a ser a seção 2 antes de qualquer conteúdo novo.

## 2. Deixar o jogo mais casual sem perder a lógica

O objetivo é trocar "pensar muito antes" por "experimentar rápido", que é como o jogador casual resolve puzzles. A lógica continua a mesma; muda o ritmo.

- **Fases mais curtas no começo.** A meta é menos de 60 segundos por fase nas primeiras 15. Mantenha mãos de 1 ou 2 guardiões até a fase 15 e só depois use mãos de 3 ou 4.
- **"Tentar de novo" mantendo os guardiões.** Depois de perder, os guardiões voltam para o mesmo lugar e o jogador só ajusta um. Errar fica barato, e a tentativa e erro vira parte da diversão.
- **A reação em cadeia como espetáculo.** Tremor de câmera, contador "COMBO x3" crescendo, som a cada acerto e invasores voando para fora do tabuleiro. É esse momento que vai para os vídeos curtos.
- **Arrastar para posicionar.** Testar arrastar o guardião da mão para a casa, em vez de dois toques. Comparar as duas formas no teste com pessoas.
- **Prévia do primeiro golpe.** Ao posicionar, mostrar de leve o que aquele guardião faria sozinho (o empurrão, o redemoinho). Isso ensina sem texto.
- **Velocidade da resolução ajustável.** Um botão 2x para quem quer ir rápido, sem tirar o espetáculo de quem gosta de assistir.

## 3. Monetização: vender o que o jogador quer

Hoje o produto principal é o Poder, mas o bom jogador não precisa dele e o jogador travado não sabe que ele existe. A proposta é ter quatro fontes de receita, nenhuma com sorteio e nenhuma vendendo as 3 estrelas.

| Fonte | Como funciona | Preço sugerido | Quem compra |
| --- | --- | --- | --- |
| Anúncio com recompensa | Ver um anúncio para ganhar uma dica que revela onde fica 1 guardião | Grátis para o jogador | Quem travou e não quer pagar (a maior parte no Brasil) |
| Dicas e "pular fase" | Pacote de dicas ou pular uma fase difícil | R$ 4,90 a R$ 9,90 | Quem travou e quer continuar |
| Passe de temporada sem sorteio | Trilha de recompensas fixas: visuais do Caramelo (coleira, chapéu de festa junina, fantasia), molduras e o guardião da temporada | R$ 14,90 por temporada | Quem gosta do jogo e quer se expressar |
| Remover anúncios | Compra única | R$ 14,90 a R$ 19,90 | Quem joga todo dia |

**O que muda no design:**

- **O Poder vira progressão ganha jogando,** e não o produto principal. Moedas e fragmentos continuam, mas a loja deixa de girar em torno deles.
- **A dica é a peça central.** Ela atende o momento em que o jogador mais desiste, que é quando trava numa fase. O solucionador já sabe a resposta de toda fase, então a dica sai de graça do ponto de vista técnico.
- **Os visuais do Caramelo vendem identidade.** O caramelo é um meme nacional, e vestir o seu com a camisa do time ou a fantasia de São João é algo que o brasileiro compartilha.

**Cuidado legal:** o ECA Digital proíbe loot box, mas também tem regras sobre publicidade e coleta de dados de crianças e adolescentes. Antes de ligar anúncios, consulte um advogado e use a configuração de público infantil das redes de anúncio e da Google Play. Este plano não verificou os detalhes da lei sobre anúncios.

## 4. Conteúdo infinito com o solucionador

O gerador e o solucionador já criam e validam fases sozinhos. Eles são o ativo mais valioso do projeto e hoje só servem para o desenvolvimento.

- **Modo Infinito.** Uma sequência de fases geradas por semente, com a dificuldade subindo aos poucos (mais invasores, menos par, mão maior). Para não pesar no celular, as fases são geradas antes, no computador, em blocos de algumas centenas, como já está planejado para o Desafio do Dia.
- **Pacote semanal de 10 fases.** O `level-designer` gera candidatas, escolhe as melhores e valida. Com o time de agentes, o custo é baixo e dá um motivo para o jogador voltar toda semana.
- **Estrelas como chave.** Cada capítulo só abre com um número mínimo de estrelas do anterior. O jogador repete fases vencidas em busca de 3★ antes de consumir as novas, e as 60 fases duram mais.
- **Ranking entre amigos no Desafio do Dia.** O texto em emojis já compara número de guardiões e combo. Funciona no grupo do WhatsApp sem precisar de servidor.
- **Fases "de autor".** Quando houver jogadores, deixar a comunidade sugerir fases pelo editor do sandbox, validadas pelo solucionador antes de entrar.

## 5. Arte barata e focada no que aparece em vídeo

Ninguém compartilha formas e letras, mas também não é preciso arte cara para viralizar. É preciso personagem com cara e humor.

- **Estilo de adesivo de WhatsApp.** Formas chapadas, contorno grosso e expressões exageradas. Combina com a paródia, é rápido de produzir e roda leve em celular básico.
- **Ordem de produção:**
  1. O Caramelo, com 4 ou 5 expressões (latindo, feliz, assustado, orgulhoso). Ele é o rosto do jogo.
  2. Os 3 invasores mais engraçados: o turista do pau de selfie, o grileiro de terno e o influencer.
  3. Os guardiões do Capítulo 1.
  4. O tabuleiro, que pode ficar simples por muito tempo.
- **Rascunho com IA, acabamento com pessoa.** Use ferramentas de IA para explorar estilos e um ilustrador freelancer para fechar o Caramelo e os invasores principais. Arte final gerada só por IA pode ter problema de direitos e de aprovação em loja.
- **Vídeo antes do jogo.** Montar um clipe de 15 segundos de uma reação em cadeia: o Caramelo late, o turista escorrega para o rio, a Iara afoga e aparece "COMBO x3". Postar no TikTok e no Reels antes do lançamento é o teste de viralização mais barato que existe.
- **Meta do vídeo:** se um clipe passar de 10 mil visualizações sem anúncio pago, o tema tem tração. Se nenhum de 5 clipes passar de mil, revise o gancho antes de gastar com arte.

## 6. Complexidade: lançar menor e crescer por atualização

O jogo completo tem 12 guardiões, 7 invasores, 4 terrenos e dia e noite. É muito para o primeiro contato de um jogador casual, e o Capítulo 3 adiaria o lançamento em semanas.

- **Lançar com 2 capítulos e 9 guardiões,** que já estão prontos e validados. O Capítulo 3 (Mula, Lobisomem, Mãe-de-Ouro, Influencer e dia e noite) vira a primeira grande atualização, com conteúdo novo para anunciar.
- **Uma ideia nova a cada 5 fases,** no máximo, sempre apresentada numa fase-tutorial só com aquele guardião.
- **Cartão de uma frase por guardião,** mostrado ao tocar nele. Exemplo: "Caramelo: late em linha reta e empurra todo mundo 1 casa." Se a regra não cabe numa frase, simplifique a regra.
- **Mão pequena por padrão.** Fases com 4 guardiões ficam para o fim do capítulo e para o Modo Infinito avançado.
- **Cortar o que não for usado.** Se o teste mostrar que um guardião confunde ou não tem função (como o Galafuz com rio limpo), ele sai do lançamento e volta revisado depois.

## Plano das próximas 6 semanas

As seis semanas levam o jogo do estado atual a um soft launch medido. O Capítulo 3, a loja completa e o restante da arte ficam para depois do último portão.

&#91;embedded content: plano de 6 semanas · 4 etapas e 4 portões\]

Se um portão falhar, a etapa é refeita com ajustes antes de seguir; as faixas de cada portão estão em Métricas de decisão.

## Métricas de decisão

Cada etapa termina com uma decisão baseada em número, para não investir meses num caminho que não funciona. As referências de mercado são da análise anterior: para casual e puzzle no Android, D1 de 28% a 32% e D7 de 9% a 12%.

| Momento | Métrica | Seguir | Ajustar | Mudar o rumo |
| --- | --- | --- | --- | --- |
| Teste com pessoas (semana 1) | Pessoas que jogaram 10 fases ou mais sem pedir | 5 de 8 ou mais | 3 ou 4 de 8 | 2 de 8 ou menos |
| Teste com pessoas | Tempo até o primeiro Resolver | Menos de 60 s | 60 a 120 s | Mais de 120 s |
| Vídeos curtos (semana 2) | Visualizações orgânicas do melhor de 5 clipes | Mais de 10 mil | 1 mil a 10 mil | Menos de 1 mil |
| Soft launch (semanas 5 e 6) | Retenção D1 | 35% ou mais | 25% a 34% | Abaixo de 25% |
| Soft launch | Retenção D7 | 10% ou mais | 6% a 9% | Abaixo de 6% |
| Soft launch | Jogadores que veem um anúncio de dica por dia | 20% ou mais | 10% a 19% | Abaixo de 10% |

"Ajustar" significa uma rodada de mudanças e repetir a medição. "Mudar o rumo" significa parar de adicionar conteúdo e repensar o núcleo do jogo. As faixas são metas propostas por este plano, e não padrões do mercado, exceto D1 e D7.

## Prompts novos para a fila

Sete prompts entram entre o P12 e o P13, no mesmo formato do `docs/PROMPTS.md`. O P13 em diante só volta a rodar depois do portão do soft launch.

| Prompt | Entrega | Agentes | Depende de |
| --- | --- | --- | --- |
| P12.1 Carregar capítulos | Menu simples de capítulo e fase; cap0, cap1 e cap2 jogáveis; progresso salvo por capítulo; APK de debug | `dev-gdscript` → `qa-runner` → `revisor` → `doc-keeper` | P12 |
| P12.2 Ritmo casual | "Tentar de novo" mantendo os guardiões; botão de velocidade 2x; arrastar para posicionar (opção nos ajustes) | `dev-gdscript` → `qa-runner` → `revisor` | P12.1 |
| P12.3 Espetáculo da cadeia | Contador de combo, tremor de câmera, invasor voando para fora, ganchos de som (sons provisórios) | `dev-gdscript` → `qa-runner` → `revisor` | P12.1 |
| P12.4 Dica | Revelar 1 guardião (casa e direção) a partir da solução do solucionador; contador de dicas no perfil; ponto de entrada para anúncio, ainda sem rede de anúncio | `designer-regras` → `test-writer` → `dev-gdscript` → `revisor` | P12.1 |
| P12.5 Modo Infinito | Gerador em lote de 300 fases por semente com dificuldade crescente; arquivo em `data/infinite/`; tela do modo | `solver-engineer` → `test-writer` → `dev-gdscript` → `qa-runner` → `revisor` | P12.1 |
| P12.6 Telemetria local | Registrar no aparelho: tempo até o primeiro Resolver, fases jogadas, derrotas por fase, dicas usadas; exportar em texto para o teste com pessoas | `dev-gdscript` → `revisor` | P12.1 |
| P12.7 Rebalancear o Capítulo 1 | Primeiras 15 fases com mão de 1 ou 2 guardiões e menos de 60 s; ajustes com base no teste | `level-designer` → `qa-runner` → `revisor` | Teste com pessoas |

**Fora da fila de agentes** (trabalho seu ou de terceiros): o teste com pessoas, os vídeos curtos, a arte do Caramelo e dos invasores, a consulta jurídica sobre anúncios e o cadastro de teste fechado na Google Play.

**Próximo passo:** se o plano estiver aprovado, os prompts acima podem ser escritos por completo no `docs/PROMPTS.md` e no `docs/STATUS.md`, com casos de teste mínimos e o critério "Pronto quando", e a fila segue com `/executar-fila`.
