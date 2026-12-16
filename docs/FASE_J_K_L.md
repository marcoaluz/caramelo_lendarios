<!--
COMO USAR
1. Copie PLANO_PRODUTO.md para docs/PLANO_PRODUTO.md.
2. Cole o bloco "PARA O docs/PROMPTS.md" no fim do docs/PROMPTS.md (depois da Fase I).
3. Cole o bloco "PARA O docs/STATUS.md" no fim do docs/STATUS.md.
4. No STATUS, troque a linha do P30 por:
   - [-] P30 — Conta de verdade (só design) · substituído em 2026-12-10 pela Fase L (PLANO_PRODUTO §5)
5. Anote no docs/DECISOES.md a aprovação do PLANO_PRODUTO (ou o que mudou nele).
-->

# ===================== PARA O docs/PROMPTS.md =====================

# Fase J — Apresentação: textos, menu, mapa e tabuleiro (P46–P50)

Origem: `docs/PLANO_PRODUTO.md` §1–3. **Nenhuma regra muda.** A Fase J tem a mesma prioridade
da Fase I: só anda quando nenhum prompt da Fase H estiver liberado.
Convenções: as da Fase G, H e I. Arte nova só pelo `/gerar-arte` (parada A4). Fontes são arquivo
de licença OFL, não arte gerada: o `dev-gdscript` pode baixá-las do repositório
`github.com/google/fonts` e registrar em `art/creditos.csv`.

**Parada do Marco:**

| Id | O que o Marco faz | Libera |
| --- | --- | --- |
| A4 | Gera e aprova pelo `/gerar-arte`: placas de madeira (fase, nome), fundo do mapa por capítulo, nós da trilha, ícones do objetivo da fase | arte final de P47–P49 (sem ela, usam fallback) |

---

## P46 — Tipografia e textos do jogo

**Agentes:** `diretor-arte` (Sonnet, tabela de estilos) → `test-writer` (Sonnet) →
`dev-gdscript` (Sonnet) → `/gate-validacao` → `qa-runner` (Haiku, capturas) → `revisor`
(Opus) → `doc-keeper` (Haiku)
**Depende de:** P29

### Objetivo
Trocar a fonte padrão do Godot (`ThemeDB.fallback_font`) por uma identidade própria, como a do
logo, sem perder a leitura a 720×1280.

### Tarefas
1. Fontes: Baloo 2 (ExtraBold, Bold, Medium) e Nunito, com licença OFL, em `assets/fonts/`;
   créditos em `art/creditos.csv`. Conferir acentos e os símbolos ★ ☆ ✓ ↶ (pendência P18/P19).
2. `ui_theme.gd`: estilos nomeados da tabela do `PLANO_PRODUTO` §2 (título, placa, flutuante,
   botão, corpo), com contorno sépia `#3A2A20`.
3. Título com degradê dourado: shader de texto ou `Label` com material. Usar em nome da fase,
   "Vitória!", "Derrota" e nome do guardião.
4. Textos flutuantes do tabuleiro (`board.add_floater`): contorno grosso, cor do guardião que
   causou, entrada crescendo e saltando (≤ 0,4 s), tamanho maior para dano maior. "Cadeia!"
   segue o P36.
5. Nome do guardião na mão sobre uma plaquinha (fallback: painel cor de madeira).

### Testes exigidos (≥ 8)
fonte carregada e diferente da padrão; estilos existem no tema; acentos e ★ renderizam (largura
> 0); flutuante usa a cor do guardião do evento; duração do flutuante ≤ 0,4 s em 1× e cortada em
"Pular"; textos cabem em 720×1280 e 1080×2400; `Rules.resolve`, goldens e hash inalterados.

### Não fazer
Não mudar textos (só o estilo); não gerar arte; não mudar regra.

### Pronto quando
- [ ] Capturas antes e depois em `reports/p46/`; `GATE: OK`; revisor `APROVADO`

---

## P47 — Tela inicial nova

**Agentes:** `designer-regras` (Opus, textos em `docs/CARTOES.md`) → `test-writer` (Sonnet) →
`dev-gdscript` (Sonnet) → `/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) →
`doc-keeper` (Haiku)
**Depende de:** P46, P44

### Tarefas
1. Caramelo animado na tela (sprite `caramelo_idle_v3`), com reação ao toque.
2. Botão principal "Continuar" com o capítulo e a fase em que o jogador parou.
3. Faixa do Desafio do Dia: "Feito ★★☆" ou "Novo desafio", e tempo até o próximo.
4. Três miniaturas de cartas (as de maior categoria) que abrem a Galeria.
5. Faixa de novidades lida de `data/novidades.json` (local, sem rede); some se estiver vazia.
6. Barra inferior: Jogar · Guardiões · Loja · Passe. Loja e Passe ficam escondidos até a Fase K
   ligar (opção `caramelo/loja_ligada`).
7. Moedas, dicas e fragmentos no topo; "Modo: Progressão" sai do menu e vai para os Ajustes.

### Testes exigidos (≥ 10)
"Continuar" aponta a fase certa (perfil novo, meio do capítulo, fim do jogo); faixa do Desafio
nos 3 estados; miniaturas na ordem certa; novidades vazias somem; Loja e Passe escondidos com a
opção desligada; navegação de cada botão; versão de lançamento; modo Teste.

### Pronto quando
- [ ] Capturas nos dois tamanhos; `GATE: OK`; revisor `APROVADO`

---

## P48 — Mapa de capítulos em trilha

**Agentes:** `designer-regras` (Opus) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) →
`/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P47, P32b

### Tarefas
1. A lista de fases vira uma trilha vertical por capítulo, com nós (bloqueada, atual, vencida
   com 0–3★) sobre o fundo do capítulo; a chave de estrelas (P28) aparece como portão.
2. Token do Caramelo no nó atual; ao vencer, ele anda até o próximo.
3. Posições dos nós em `data/mapa.json` (gerado por ferramenta, não à mão para cada fase).
4. Rolagem até a fase atual ao abrir; o Treino (P32b) fica fora da trilha principal.

### Testes exigidos (≥ 8)
estado de cada nó vindo do perfil; portão da chave de estrelas; rolagem inicial; andar do token
só depois de vitória nova; `data/mapa.json` cobre todas as fases de `load_game()`; lançamento.

### Pronto quando
- [ ] Capturas; `GATE: OK`; revisor `APROVADO`

---

## P49 — Tabuleiro com menos texto e resultado animado

**Agentes:** `designer-regras` (Opus) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) →
`/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P36, P46

### Tarefas
1. Topo: nome da fase numa placa; o objetivo de estrelas vira ícones (ex.: 3 guardiões, Poder
   1). O texto completo aparece ao tocar.
2. O cartão de regra do guardião só aparece ao tocar nele (não fica fixo embaixo).
3. O tabuleiro ganha a altura liberada; o RESOLVER continua o botão mais forte da tela.
4. Tela de resultado: estrelas 3D (as mesmas da carta) caem uma a uma; moedas voam até o
   contador; fragmentos voam até a miniatura da carta do guardião usado. ≤ 2,5 s, tocar pula.

### Testes exigidos (≥ 10)
ícones do objetivo batem com a fase; texto completo ao tocar; cartão do guardião abre e fecha;
altura do tabuleiro maior que a de antes em 720×1280; resultado mostra as recompensas que
`Economy.rewards_for` deu; pular resultado; 2× e "Pular animação"; `Rules.resolve`, goldens e
hash inalterados.

### Pronto quando
- [ ] Capturas antes e depois; `GATE: OK`; revisor `APROVADO`

---

## P50 — Sensação: vibração, transições e partículas de vitória

**Agentes:** `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` → `revisor`
(Opus) → `doc-keeper` (Haiku)
**Depende de:** P49, P37

### Tarefas
1. Vibração curta (`Input.vibrate_handheld`) em Bateu, derrota de invasor e vitória; opção nos
   Ajustes (ligada por padrão); nunca com "Pular animação".
2. Transição curta entre telas (≤ 0,25 s).
3. Partículas de vitória com a cor do capítulo (`CPUParticles2D`).

### Pronto quando
- [ ] `GATE: OK`; revisor `APROVADO`; FPS conferido no relatório

---

# Fase K — Monetização e retenção (P51–P57)

Origem: `docs/PLANO_PRODUTO.md` §4. **Só começa depois da R2.** Até o P55 e o P56, anúncio e
compra continuam **falsos** (provedores atuais), então tudo é testável no PC.
Regras fixas: sem sorteio pago ou grátis; nunca vender estrela, vitória nem moedas; nenhuma fase
exige pagamento; nada de punição por ficar dias sem jogar.

**Paradas do Marco:**

| Id | O que o Marco faz | Libera |
| --- | --- | --- |
| OK-P51 | Aprova a especificação (preços, passe, energia, limites de anúncio) e registra a consulta jurídica | P52–P54 |
| K-A | Cria a conta AdMob e os blocos de anúncio; manda os IDs | P55 (com IDs reais; sem eles, IDs de teste) |
| K-B | Cria o app no Play Console, o perfil de pagamentos, os produtos e os testadores de licença | P56 |
| R3 | Teste fechado na Google Play: 12 ou mais testadores por 14 dias seguidos | produção |

---

## P51 — Economia completa: especificação (só design)

**Agentes:** `designer-regras` (Opus) → `solver-engineer` (Sonnet, simulação) → `revisor` (Opus)
→ `doc-keeper` (Haiku)
**Depende de:** R2

### Tarefas
1. `docs/MONETIZACAO.md` a partir do `PLANO_PRODUTO` §4: produtos (id, tipo consumível ou não,
   preço proposto), regras do intersticial, teto diário de anúncios, Remover anúncios, pacote
   inicial.
2. `docs/PROGRESSAO.md` §20 Calendário de 7 dias, §21 Missões diárias (lista fechada de tipos,
   sorteio **determinístico por data**, sem pagamento), §22 Passe da temporada (XP por ação,
   30 níveis, trilhas grátis e premium, duração, o que acontece com XP no fim).
3. Energia: escrever as duas opções do `PLANO_PRODUTO` §3 para o Marco escolher.
4. Primeira abertura: idade (pergunta neutra), aceite de termos, efeito em anúncios.
5. Simulação: jogador sem gastar em 30 dias: moedas, dicas, fragmentos, nível do passe grátis.
   Meta: o passe grátis termina com o guardião da temporada jogando todo dia ~20 min.
6. Textos exatos em `docs/CARTOES.md`.

### Não fazer
Não implementar; não mudar regra do puzzle.

### Pronto quando
- [ ] Documentos e simulação; revisor `APROVADO`; linha no STATUS pedindo o OK-P51

---

## P52 — Recompensas diárias: calendário e missões

**Agentes:** `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` → `revisor`
(Opus) → `doc-keeper` (Haiku)
**Depende de:** P51, OK-P51

### Tarefas
1. Funções puras em `scripts/progress/` (sem `Time` dentro delas: a data entra como parâmetro,
   como no Desafio).
2. Perfil v5 (ou o que a §20 disser), com migração.
3. Tela do calendário e painel de missões, abertos pela tela inicial.

### Testes exigidos (≥ 14)
dia 1 a 7 e volta; pular dias pausa e não zera; recompensa uma vez por data; mudar o relógio
para trás não paga de novo; missões iguais para a mesma data; progresso de cada tipo de missão;
migração; modo Teste não grava.

### Pronto quando
- [ ] `GATE: OK`; revisor `APROVADO`

---

## P53 — Passe da temporada

**Agentes:** `test-writer` (Sonnet) → `dev-gdscript` (Sonnet) → `/gate-validacao` → `qa-runner`
(Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P52

### Tarefas
1. Dados da temporada em `data/temporadas/<id>.json` (datas, níveis, recompensas).
2. XP vindo de fases, Desafio e missões (§22).
3. Tela do passe: trilha grátis e premium, resgatar, "Liberar premium" pela compra **falsa**.
4. Cosméticos: bandana do Caramelo e molduras de carta de temporada (camada nova da Fase I).

### Testes exigidos (≥ 12)
XP por ação; níveis e resgate uma vez só; premium só depois da compra; fim da temporada; tudo
determinístico pela data; nenhuma recompensa sorteada.

### Pronto quando
- [ ] `GATE: OK`; revisor `APROVADO`

---

## P54 — Loja

**Agentes:** `designer-regras` (Opus, textos) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet)
→ `/gate-validacao` → `qa-runner` (Haiku) → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P53

### Tarefas
1. `PurchaseProvider` passa a vender qualquer produto do `MONETIZACAO.md` (hoje só o guardião);
   a implementação falsa continua no debug.
2. Tela Loja: Remover anúncios, pacotes de dicas, pacote inicial (uma vez), passe, Curupira.
   Preço sempre vindo do provedor (na versão real, da Google Play).
3. "Restaurar compras" nos Ajustes.
4. Liga a opção `caramelo/loja_ligada` (P47).

### Testes exigidos (≥ 12)
cada produto entrega o que promete; não consumível não vende duas vezes; pacote inicial some
depois de comprado; compra pendente não entrega; restaurar; modo Teste não compra.

### Pronto quando
- [ ] `GATE: OK`; revisor `APROVADO`

---

## P55 — Anúncios de verdade (AdMob)

**Agentes:** `solver-engineer` (Opus, spike do plugin) → `test-writer` (Sonnet) → `dev-gdscript`
(Sonnet) → `/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P54 (IDs reais só depois da parada K-A)

### Tarefas
1. Spike: exportar um APK com o plugin de AdMob candidato no Godot 4.7 (há relato de erro de
   Gradle); registrar a escolha em `docs/DECISOES.md`.
2. `AdMobAdProvider` (recompensado e intersticial) atrás da interface `AdProvider` que já existe.
3. Formulário de consentimento da Google (UMP) e configuração por idade da primeira abertura.
4. Regras do intersticial do `MONETIZACAO.md`; Remover anúncios desliga.
5. Sem rede ou sem anúncio carregado: o botão some ou avisa, nunca trava.

### Testes exigidos (≥ 10)
(com provedor simulado) limites e intervalos do intersticial; nunca após derrota nem no Desafio;
teto diário; Remover anúncios; idade menor → pedido não personalizado; falha de carga.

### Pronto quando
- [ ] APK de teste com anúncios de teste funcionando; `GATE: OK`; revisor `APROVADO`

---

## P56 — Compras de verdade (Google Play Billing)

**Agentes:** `solver-engineer` (Opus, spike) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet)
→ `/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P54, K-B

### Tarefas
1. Plugin oficial `godot-google-play-billing` (ou outro, se o spike mostrar problema), com
   Billing Library **8 ou mais nova** (exigência da Google desde 31/08/2026).
2. `GooglePlayPurchaseProvider`: consultar produtos e preços, comprar, reconhecer (acknowledge),
   consumir os consumíveis, tratar pendentes, restaurar ao abrir o jogo.
3. Teste com testadores de licença numa faixa de teste interno.

### Pronto quando
- [ ] Compra de teste de cada produto num aparelho real; `GATE: OK`; revisor `APROVADO`

---

## P57 — Primeira abertura (idade e termos)

**Agentes:** `designer-regras` (Opus, textos) → `test-writer` (Sonnet) → `dev-gdscript` (Sonnet)
→ `/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P51, OK-P51 (precisa estar pronto **antes** do P55)

### Tarefas
1. Tela única na primeira abertura: pergunta de idade neutra e aceite de termos e política de
   privacidade (links para o site do Marco).
2. Resposta salva no perfil; usada pelo P55.

### Pronto quando
- [ ] `GATE: OK`; revisor `APROVADO`

---

# Fase L — Conta e nuvem (P58–P59), último passo

Origem: `docs/PLANO_PRODUTO.md` §5. Substitui o P30. **Só depois da parada L0.**

| Id | O que o Marco faz | Libera |
| --- | --- | --- |
| L0 | Configura o Play Games Services no Play Console (projeto, credenciais com o SHA-1 da chave de upload **e** da chave de assinatura da Google Play, testadores) | P58 |

## P58 — Play Games: login automático, conquistas e placar

**Agentes:** `solver-engineer` (Opus, spike do plugin) → `test-writer` (Sonnet) →
`dev-gdscript` (Sonnet) → `/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** L0

### Tarefas
1. Plugin `godot-play-game-services` atrás de uma interface `AccountProvider` (falsa no PC).
2. Login automático ao abrir (Play Games Services v2); sem botão obrigatório; se o automático
   falhar, botão "Entrar no Play Games" no Perfil.
3. Tela Perfil: nome e avatar do Play Games, estatísticas, "Salvar agora" (P59).
4. Conquistas (lista em `docs/CONQUISTAS.md`, feita pelo designer) e placar do Desafio do Dia.

### Pronto quando
- [ ] Login e uma conquista funcionando em aparelho real pela faixa de teste; `GATE: OK`

## P59 — Progresso salvo na nuvem

**Agentes:** `designer-regras` (Opus, regra de conflito) → `test-writer` (Sonnet) →
`dev-gdscript` (Sonnet) → `/gate-validacao` → `revisor` (Opus) → `doc-keeper` (Haiku)
**Depende de:** P58

### Tarefas
1. Perfil inteiro salvo em "Saved Games" ao vencer fase, ao comprar e ao sair.
2. Conflito entre aparelho e nuvem: fica o que tem mais progresso (regra exata do designer);
   compras nunca se perdem (vêm da Google Play).
3. Sem login: tudo continua local, como hoje.

### Testes exigidos (≥ 10)
serializar e ler o perfil de volta igual; regra de conflito em casos conhecidos; sem login nada
quebra; perfil antigo migra antes de subir.

### Pronto quando
- [ ] Troca de aparelho testada; `GATE: OK`; revisor `APROVADO`

# ===================== PARA O docs/STATUS.md =====================

## Fase J — Apresentação (PLANO_PRODUTO, 2026-12-10)
Mesma prioridade da Fase I: só anda quando nenhum prompt da Fase H estiver liberado.
- [ ] P46 — Tipografia e textos do jogo · depende: P29
- [ ] A4 — Arte de placas, mapa, nós e ícones do objetivo pelo /gerar-arte (parada do Marco, fora da fila) · depende: —
- [ ] P47 — Tela inicial nova · depende: P46, P44
- [ ] P48 — Mapa de capítulos em trilha · depende: P47, P32b
- [ ] P49 — Tabuleiro com menos texto e resultado animado · depende: P36, P46
- [ ] P50 — Sensação: vibração, transições e partículas · depende: P49, P37

## Fase K — Monetização e retenção (só depois da R2)
- [ ] P51 — Economia completa: especificação (só design) · depende: R2
- [ ] OK-P51 — Marco aprova a especificação e registra a consulta jurídica (parada do Marco, fora da fila) · depende: P51
- [ ] P52 — Recompensas diárias: calendário e missões · depende: P51, OK-P51
- [ ] P53 — Passe da temporada · depende: P52
- [ ] P54 — Loja · depende: P53
- [ ] P57 — Primeira abertura (idade e termos) · depende: P51, OK-P51
- [ ] K-A — Conta AdMob e blocos de anúncio (parada do Marco, fora da fila) · depende: —
- [ ] P55 — Anúncios de verdade (AdMob) · depende: P54, P57
- [ ] K-B — App, pagamentos e produtos no Play Console (parada do Marco, fora da fila) · depende: —
- [ ] P56 — Compras de verdade (Google Play Billing) · depende: P54, K-B
- [ ] R3 — Teste fechado na Google Play, 12+ testadores por 14 dias (parada do Marco, fora da fila) · depende: P55, P56

## Fase L — Conta e nuvem (último passo)
- [ ] L0 — Play Games Services configurado no Play Console (parada do Marco, fora da fila) · depende: K-B
- [ ] P58 — Play Games: login automático, conquistas e placar · depende: L0
- [ ] P59 — Progresso salvo na nuvem · depende: P58
