# Conta de verdade e progresso na nuvem (P30)

2026-12-09 · `designer-regras` · **Só design. Nada aqui foi implementado.** Nenhum SDK, chave,
projeto ou conta foi criado. O SQL abaixo é texto para revisão: não foi executado em lugar nenhum.

Base: decisão do Marco de 2026-12-06 (conta de verdade, em **projeto Supabase novo e dedicado ao
jogo**, a ser criado por ele; os projetos `Torneio_Medieval` e `Agro GFI` não são do jogo e não
são usados), `docs/PLANO_EVOLUCAO.md` (aprovado em 2026-12-09), `docs/PROGRESSAO.md` (perfil v4,
§9; dicas, §13; pagos, §15), `docs/TESTE_HUMANO.md` (telemetria P27, T8),
`docs/PROPOSTA_SORTEIO.md` (§9 e §12), `docs/PROPOSTA_EVOLUCAO_COLECAO.md` (perfil v5).

Valores de preço e textos de lei são o que se sabia até meados de 2026: **conferir na data** antes
de contratar ou publicar. Perguntas abertas: `docs/BLOQUEIOS.md`, "Conta — perguntas em aberto".

---

## 0. Princípios (não mudam)

1. **Sem conta é o padrão.** O jogo inteiro funciona sem conta e sem rede. Nenhuma tela pede login
   no começo; a conta fica em Ajustes → `Conta`.
2. **O arquivo local manda.** `user://perfil.cfg` continua sendo a fonte de onde o jogo lê; a nuvem
   é uma cópia que se junta a ele. Nenhuma ação do jogo espera a rede.
3. **Juntar nunca perde.** Estrela, moeda, dica, fragmento, desbloqueio e fase liberada nunca
   diminuem por causa da sincronização (§4).
4. **Mínimo de dados.** A conta guarda e-mail, a marca "adulto declarado" com a versão do
   consentimento e o perfil do jogo. Nada mais (§7).
5. **Telemetria nunca sobe.** `telemetria.cfg` (P27) e `ajustes.cfg` ficam no aparelho para sempre;
   a T8 do `TESTE_HUMANO.md` continua valendo.
6. **Regras puras.** Nada disto entra em `scripts/rules*.gd`; o merge é função pura, sem relógio.

---

## 1. Provedores

| | **Supabase Auth** (escolha do Marco) | **Firebase Auth** (+ Firestore) | **Google Play Games v2 / Game Center** (jogos salvos) |
| --- | --- | --- | --- |
| Custo | Free: 50 mil usuários ativos/mês, 500 MB de banco, **projeto pausa após 7 dias sem uso**. Pro: US$ 25/mês (100 mil MAU, 8 GB, backup diário) + SMTP próprio (o e-mail embutido é só para teste) | Auth com e-mail e social sem custo na prática (até 50 mil MAU no Identity Platform); Firestore free 1 GiB e 50 mil leituras/dia; e-mails de verificação enviados pelo Google sem custo | Grátis (só as taxas de loja: Google US$ 25 uma vez; Apple US$ 99/ano) |
| Godot 4.7 | **REST via `HTTPRequest`** (GoTrue + PostgREST, ~6 chamadas JSON). Existe addon comunitário, não recomendado: código de terceiros com manutenção incerta | REST via `HTTPRequest` (Identity Toolkit + Firestore REST) ou addon comunitário (GodotFirebase). Sem SDK oficial para Godot | **Plugin nativo** por plataforma (Android: plugin comunitário de Play Games para Godot 4; iOS: plugin GameKit). Dois códigos, nada em comum |
| Offline | Nada embutido: o offline é o nosso (§5). Funciona igual | Via REST, também nada embutido (o cache offline do Firestore é só dos SDKs nativos) | A plataforma guarda em cache e envia depois; login automático no Android |
| Dados que coleta | e-mail, id, datas de login; IP e agente nos logs de auth/API (retenção conforme o plano). Região **São Paulo** disponível; empresa e subprocessadores nos EUA | e-mail, id, IP e agente para antiabuso; Auth sem escolha de região (conferir) | Conta Google / Apple ID; nós recebemos id e apelido do jogador; atividade aparece no perfil Play Games / Game Center |
| Celular → outro sistema | sim (Android ↔ iOS) | sim | **não** (Android e iOS não se enxergam) |
| Menores | conta nossa: nós cuidamos de idade e consentimento (§7) | idem | a plataforma cuida (Family Link / Compartilhamento Familiar); disponibilidade para contas supervisionadas: conferir |
| Apagar conta | nós (função no banco, §6.3) | nós (REST de delete) | só o jogo salvo; a conta é da plataforma |
| Sair do provedor | fácil: o perfil é JSON nosso (§3) | fácil | médio (formato de snapshot por plataforma) |

**Por que Supabase:** escolha do Marco, região São Paulo, SQL com RLS legível, mesmo código para
Android e iOS, sem SDK no projeto (só `HTTPRequest`). **Custo de verdade:** plano Pro antes de
publicar (o Free pausa e isso viraria "provedor fora do ar" toda semana) e um SMTP com domínio
próprio para o código por e-mail.

### 1.1 Rede no projeto: quem levanta a proibição

Hoje o P25 (varredura "sem rede") e a T8 do P27 proíbem `HTTPRequest`, `HTTPClient` e afins em todo
o projeto, e o Android não pede a permissão `INTERNET`. Proposta de fila (o orquestrador inclui no
`docs/PROMPTS.md` quando o Marco mandar; **não antes da rodada 2 do teste humano**, portão de escopo
do PLANO §6):

| Prompt | O que faz | Rede? |
| --- | --- | --- |
| **P30b** — Conta sem rede | `scripts/progress/profile_merge.gd` (puro, §4), livro de saldos no perfil (próxima versão livre), `CloudProvider` + `FakeCloudProvider` (padrão do `AdProvider`), tela `Conta` contra o falso, testes do §9 | **não**; varredura do P25 continua |
| **P30c** — Conta com Supabase | `SupabaseCloudProvider` (`HTTPRequest`), permissão `INTERNET` no Android, política de privacidade publicada | **sim, só em `scripts/cloud/`**. **É o P30c que levanta a proibição**: a varredura do P25 passa a aceitar classes de rede **apenas** em `scripts/cloud/supabase_cloud_provider.gd`. Isso é MUDANÇA DE REGRA nos testes de varredura do P25 e do P27 (registrar em DECISOES no P30c). `telemetry.gd` continua sem rede |

Pré-condições do P30c: projeto Supabase criado pelo Marco, respostas do advogado (BLOQUEIOS), plano
Pro e SMTP definidos. A chave publicável vai no app (é pública por desenho; quem protege é o RLS);
a chave `service_role` **nunca** entra no app nem no repositório.

---

## 2. Forma de entrar

| | E-mail + senha | **E-mail + código de 6 dígitos** (recomendado) | Social (Google / Apple) | **Sem conta** (padrão) |
| --- | --- | --- | --- | --- |
| No celular | senha para criar, lembrar e redefinir (link por e-mail → deep link no Godot) | digita o e-mail, recebe um código, digita o código. Sem senha, sem link | 1 toque, mas pede plugin nativo para o token | nada |
| Criança | esquece a senha | o código vai para o e-mail do **adulto** (§7) | conta Google/Apple da criança é supervisionada pela plataforma | nada a fazer |
| Godot | REST | REST (`/auth/v1/otp` + `/auth/v1/verify`) | plugin nativo + `id_token` | — |
| Loja | — | — | no iOS, pela diretriz 4.8 (conferir a versão atual), oferecer login social pede também um login com privacidade (Sign in with Apple ou equivalente) | — |
| Dados | e-mail + hash | e-mail | e-mail + o que o Google/Apple mandar | nenhum |

**Decisão provisória:** v1 = **sem conta** (padrão) + **e-mail com código**. Social fica para
depois, só se o teste mostrar que digitar o código atrapalha. Configuração do Supabase: código de
6 dígitos no modelo de e-mail (`{{ .Token }}`), validade 10 min, login anônimo **desligado**, sessão
sem tempo máximo (o refresh token não expira por tempo; 30 dias offline não derrubam a conta).

---

## 3. O que sobe

**Sobe** o perfil, no **mesmo formato do `perfil.cfg`** (mesmas seções e chaves, em JSON), com a
mesma `versao`. Assim a cadeia de migração v1 → v2 → … serve para o arquivo e para a nuvem.

| Seção do perfil (v4) | Sobe? |
| --- | --- |
| `[perfil] moedas` | sim (pelo livro de saldos, §4.2) |
| `[perfil] modo`, `nivel_teste`, `evolucao` | **não**: preferência do aparelho |
| `[fases]`, `[guardioes]`, `[desafio]`, `[dicas]`, `[infinito]` | sim |
| seções futuras (`feitos` da v5, `[sorteio]`) | sim, **só depois** de a especificação delas declarar a regra de merge (§4.4) |
| `read_only` | nunca existe na nuvem; perfil `read_only` **não sincroniza** |
| `telemetria.cfg`, `ajustes.cfg`, `aparelho.cfg`, `perfil_antigo.cfg`, `progresso.cfg`, `perfil_conta_*.cfg` | **nunca** (os `perfil_conta_*` só sobem depois de juntados, como `perfil.cfg`, §5.3) |

No perfil, a única mudança de formato é o livro de saldos (§4.2), que existe com ou sem conta.
Arquivos novos no aparelho, **fora do perfil**: `user://aparelho.cfg` (só o id do aparelho, §4.2) e
`user://conta.cfg` com `user_id`, e-mail mascarado para exibir (`m***@gmail.com`), `refresh_token`,
`rev` da última sincronização, `pendente` (bool), `ultima_sync` (`AAAA-MM-DD`) e `ultima_conta`
(`user_id` da última conta que esteve neste aparelho). Sem criptografia extra: fica na área privada
do app, e o token só dá acesso ao progresso do próprio jogador.

---

## 4. Juntar dois perfis (merge)

Três funções puras em `ProfileMerge`, sempre nesta ordem:

1. `syncable(p: Dictionary) -> Dictionary`: tira de um perfil o que **não sobe** (`modo`,
   `nivel_teste`, `evolucao`, `read_only`; §3). É o "subconjunto que sobe".
2. `merge(a: Dictionary, b: Dictionary, level_ids: Array) -> Dictionary`: definido **só sobre o
   subconjunto que sobe** (as duas entradas já passaram por `syncable` e estão migradas para a mesma
   `versao`; a nuvem passa pela mesma cadeia do arquivo, em memória). Propriedades exigidas:
   **comutativa** (a,b = b,a), **associativa** e **idempotente** (a,a = a). Por isso a ordem em que os
   aparelhos sincronizam nunca muda o resultado, e repetir uma sincronização (resposta perdida, app
   fechado no meio) nunca soma duas vezes. **Nenhuma regra usa relógio ou `atualizado_em`.**
3. `settle(m: Dictionary, own_id: String) -> Dictionary`: etapa **local, fora do `merge`**, rodada
   pelo aparelho logo depois de cada merge (§4.2, "dívida"). Não precisa ser comutativa.

Depois do `settle`, o aparelho **reaplica** os próprios `modo`, `nivel_teste` e `evolucao` (fora do
merge) e salva.

### 4.1 Por que não basta "máximo" nas moedas

Com `moedas = máximo(a, b)`, dois aparelhos que ganham offline perdem dinheiro: A ganha 50
(100 → 150), B ganha 70 (100 → 170); máximo = 170, o certo é 220. O mesmo vale para dicas compradas
nos dois aparelhos. Daí o livro de saldos.

### 4.2 Livro de saldos por aparelho

Cada instalação ganha um id aleatório de 16 caracteres hexadecimais (`Crypto.generate_random_bytes(8)`,
injetado nos testes; **nunca** `OS.get_unique_id`). O perfil passa a guardar, por id, quanto aquele
aparelho **ganhou** e **gastou** de cada saldo, só crescendo. Uma entrada só pode ser aumentada pelo
aparelho dono do id, e sempre a partir de um valor ≥ ao que ele já publicou (ver "Id do aparelho"):

```json
"saldos": {
  "inicial":          {"dicas+": 3},
  "a3f09c1e77b2d410": {"moedas+": 940, "moedas-": 300, "dicas+": 6, "dicas-": 5,
                       "frag+": {"saci": 12}, "nivel+": {"caramelo": 4}},
  "5be1207f0c9a3e66": {"moedas+": 120, "dicas-": 1}
}
```

- **Total bruto** = soma dos `+` de todas as entradas − soma dos `-`. **Exibido** = bruto saturado na
  faixa do campo (moedas ≥ 0, dicas 0–99, fragmentos ≥ 0 por guardião, nível 1–30 com
  `nivel = 1 + soma de nivel+`). `hints_used` = soma de `dicas-`.
- Merge do livro: **por id e por chave, o máximo** (cada aparelho só aumenta os próprios números).
- A entrada `"inicial"` é `{dicas+: 3}` em todo perfil gerado pelo jogo (as 3 dicas de começo): o
  máximo a conta uma vez só.
- **Setter:** no código, `coins`, `hints` e afins continuam como propriedades. O setter recebe o valor
  novo já com as regras de hoje (ex.: ganho de dica satura em 99) e grava `diff = novo − exibido`
  na entrada do próprio aparelho (`+` se positivo, `-` se negativo). Quem já faz `coins -= 60` não muda.
- **Dívida (piso), etapa `settle`:** depois de cada merge, para cada saldo com piso (moedas, dicas,
  fragmentos de cada guardião), se o **bruto** ficou abaixo do piso, o aparelho grava
  `X+ += piso − bruto` na **própria** entrada. Sem isso, o setter gravaria sobre o exibido e a dívida
  escondida comeria ganhos futuros. Exemplo: base 100; A gasta 100 e B gasta 100 offline; merge =
  100 − 200 = −100 (exibido 0); `settle` grava `moedas+ += 100` → bruto 0; vitória de +30 → **30**.
  Dois aparelhos que fizerem o `settle` da mesma dívida ao mesmo tempo somam a correção duas vezes:
  ganho a mais, aceito (§4.5). `hints_used` não muda (a correção é `dicas+`).
- **Teto:** só no exibido (nenhuma correção no livro). Bruto 104 de dicas depois de um merge aparece
  `99`; gastar 1 baixa o bruto para 103 e o exibido continua `99` até o bruto ficar ≤ 99. Corrigir o
  teto no livro faria dois aparelhos descartarem o mesmo excedente e perder dicas de verdade.
- **Criação do livro** (migração para a versão do P30b, silenciosa): a entrada do aparelho recebe
  `moedas+ = moedas`, `dicas- = hints_used`, `dicas+ = hints + hints_used − 3`, `frag+` = fragmentos
  atuais e `nivel+` = nível − 1; `inicial = {dicas+: 3}`. Em perfil gerado pelo jogo vale sempre
  `hints + hints_used ≥ 3` (começa em 3; gastar passa 1 de um para o outro; ganhar só soma). Se um
  arquivo editado à mão quebrar isso, `dicas+ = 0` e a falta vai para a `inicial`
  (`inicial.dicas+ = hints + hints_used`); `hints_used` **nunca** muda. O saldo exibido e
  `hints_used` ficam **iguais** aos de antes (teste 12). Juntar esse perfil com outro devolve a
  `inicial` a 3 (máximo): a favor do jogador.
- **Id do aparelho:** fica em arquivo próprio, `user://aparelho.cfg` (seção `aparelho`, chave `id`),
  **fora do `perfil.cfg` e fora do backup automático do sistema**; nunca sobe como "meu id" (só o
  livro sobe). `aparelho.cfg` ausente → id novo. Também gera id novo quando o `perfil.cfg` é criado do
  zero (inclusive depois de "Perfil ilegível"). Gerar id novo nunca faz mal: é só uma entrada a mais.
  Por que fora do perfil e do backup (os dois cenários que perdem saldo com o mesmo id):
  1. **Dois aparelhos na mesma entrada:** o backup restaura o mesmo id num celular novo enquanto o
     antigo continua em uso; os dois aumentam a mesma entrada, e o máximo descarta os ganhos de um.
  2. **Perfil antigo restaurado:** um `perfil.cfg` velho volta com a entrada do id **recuada** (ex.:
     `moedas+` 300, quando a nuvem já tem 500 para esse id); os próximos 200 ganhos ficam abaixo do
     máximo publicado e somem. Com id novo, os ganhos vão para uma entrada nova.
- Tamanho: ~0,3 KB por aparelho; 100 instalações ≈ 30 KB. Sem limpeza de entradas antigas (limpar
  quebraria a idempotência).
- Na v5 (Coleção) o nível sai do perfil com reembolso; `nivel+` some na mesma migração.

### 4.3 Regra de cada campo (perfil v4)

| Campo | Regra |
| --- | --- |
| `moedas`, `dicas.saldo`, `dicas.usadas`, fragmentos e nível de guardião | livro de saldos (§4.2) |
| `fases.liberadas` | **união**; ordem = ordem de `level_ids`; ids desconhecidos no fim, em ordem alfabética |
| `fases.estrelas`, `fases.ouro` | por id, **máximo** |
| `guardioes.<gid>.desbloqueado` | **ou** (desbloqueado em um = desbloqueado); Caramelo sempre `true` |
| `guardioes.<gid>.estrelas` | **máximo** |
| `desafio.dias` | por data, fica a melhor entrada: `venceu` verdadeiro ganha; depois mais estrelas; depois maior `combo`; depois `texto` em ordem alfabética |
| `desafio.ultimo_dia`, `sequencia` | `ultimo_dia` = a maior data; `sequencia` = a do lado com a maior `ultimo_dia` (mesma data: máximo) |
| `desafio.melhor_sequencia` | máximo entre os dois lados e a `sequencia` final |
| `dicas.anuncio_data`, `anuncio_qtd` | data maior ganha com a sua quantidade; mesma data: máximo da quantidade |
| `infinito.semente` | cada lado já foi normalizado pelo carregador (PROGRESSAO §9.2: semente diferente da do jogo zera as estrelas); fica `Infinite.SEED` |
| `infinito.melhor` | máximo; `atual = min(melhor + 1, TOTAL)` (recalculado) |
| `infinito.estrelas` | por id, máximo |
| `modo`, `nivel_teste`, `evolucao` | fora do subconjunto que sobe (`syncable`): não entram no merge; o aparelho reaplica os seus depois |

Datas são comparadas como texto `AAAA-MM-DD`, como no resto do perfil. Relógio errado num aparelho
pode adiantar um limite diário; aceito (igual ao que já acontece hoje sem conta).

### 4.4 Campos futuros

Todo campo novo do perfil declara a regra de merge na especificação dele (máximo, união, livro ou
"do aparelho"); sem regra, o campo **não sobe**. Já previstos:

- `feitos` (versão da Coleção, a próxima livre depois da energia; DECISOES 2026-12-09): união por
  guardião. `pulada` (§13.7 da PROGRESSAO): união, menos as fases com estrela. O nível do herói
  (PROGRESSAO §20) não é campo: sai dos fragmentos, que já vão pelo livro.
- `[energia]` (PROGRESSAO §19.10): **do aparelho**, fora do `syncable`; não sobe nem junta. Cada
  aparelho tem a sua energia e o seu limite de anúncios de energia (aceito, como o §4.5).
- `[sorteio]`: `itens` união; `total` e moedas pelo livro; `hoje_data`/`hoje_n` como o anúncio;
  `desde_destaque` máximo (a garantia nunca fica mais longe). Para dois aparelhos offline não
  tirarem o **mesmo** sorteio pagando duas vezes, a semente de cada sorteio precisa incluir o id do
  aparelho e o contador dele (`sorteio:<semente>:<aparelho>:<n>`). **Decidir na especificação do
  sorteio** (PROPOSTA_SORTEIO §6.1), antes do P30b.

### 4.5 O que "nunca perder" custa (aceito)

- A mesma recompensa de primeira vez ganha nos dois aparelhos offline (mesma fase em 3★) paga
  duas vezes; gastar nos dois aparelhos o mesmo saldo leva o bruto abaixo de zero, e o `settle`
  perdoa a dívida (§4.2), às vezes duas vezes se dois aparelhos a perdoarem juntos; saldo acima do
  teto depois de um merge fica guardado no bruto. Todos esses erros são **a favor do jogador**. Aceito porque moeda nunca é vendida (PLANO R8;
  PROPOSTA_SORTEIO §12.3). Se um dia houver ranking ou moeda paga, o servidor precisa validar.
- O limite diário (3 anúncios, 10 sorteios) pode ser contornado com dois aparelhos offline no mesmo
  dia. Aceito; o máximo continua sendo o limite dentro de cada aparelho.

---

## 5. Offline-first: sincronização

### 5.1 Quando tenta

Só com conta conectada e perfil que não é `read_only`:
1. ao abrir o app;
2. depois de salvar um resultado (no máximo 1 envio a cada 2 min; os outros ficam `pendente`);
3. ao pausar o app (melhor esforço, 5 s);
4. no botão `Sincronizar agora`.

Cada chamada tem limite de 10 s. Falhou: marca `pendente` e espera o próximo gatilho. **Sem laço de
tentativas, sem tela de espera, sem bloquear nada.** O jogo nunca mostra erro de rede fora da tela
`Conta`.

### 5.2 Passos (determinísticos)

1. Lê a linha da nuvem. Não existe → envia o local com `rev = 1`. Outra gravação chegou antes →
   volta ao passo 1 (no máximo 3 vezes; depois, `pendente`).
2. `versao` da nuvem > `FORMAT_VERSION` do jogo → **não junta, não envia**. Tela `Conta`:
   `Sua conta tem progresso de uma versão mais nova. Atualize o jogo para sincronizar.` O local
   continua jogável.
3. Migra a nuvem para a versão do jogo (em memória) e calcula
   `M = settle(merge(syncable(local), syncable(nuvem)), own_id)`.
4. `M == nuvem` → nada a enviar. Senão, grava `M` **só se** a `rev` da nuvem ainda for a lida
   (atualização condicional `rev = eq.N`, nova `rev = N + 1`). Zero linhas atualizadas → passo 1.
5. Aplica no aparelho `settle(merge(M, syncable(local_agora)), own_id)` (o jogador pode ter vencido
   uma fase durante a espera; o merge é idempotente, então isso é seguro), reaplica `modo`,
   `nivel_teste` e `evolucao` do aparelho, salva o `perfil.cfg`, `pendente = false` se nada mudou
   desde o envio.
6. Telas abertas atualizam ao voltar para elas; nada muda no meio de uma fase.

### 5.3 Entrar numa conta neste aparelho

| Situação | O que acontece |
| --- | --- |
| Nuvem vazia | sobe o perfil local |
| Local nunca jogado (perfil novo) | merge normal: o resultado é a nuvem (o `inicial` do livro conta uma vez) |
| Local com progresso, `ultima_conta` vazia (nunca teve conta) | **merge**, sem perguntar: `Juntamos o progresso deste aparelho com o da sua conta. Nada foi perdido.` |
| Local com progresso, `ultima_conta` = outra conta Y | **não junta com a nova conta** (seria misturar duas pessoas, ex.: irmãos no mesmo tablet). O local é guardado em `user://perfil_conta_<Y>.cfg` (**um arquivo por conta**, nome com o `user_id`; se já existir, os dois são juntados por `merge` antes de gravar, nada se perde) e o `perfil.cfg` passa a ser o da conta que entrou (linha abaixo): `O progresso da outra conta ficou guardado neste aparelho.` |
| Entra a conta X e existe `perfil_conta_<X>.cfg` (X já esteve aqui) | o local atual vai para o arquivo da sua conta (linha acima); depois `perfil.cfg = settle(merge(perfil_conta_<X>, nuvem de X))`, salva e **apaga** `perfil_conta_<X>.cfg`: `Bem-vindo de volta. Juntamos o progresso guardado neste aparelho com o da sua conta.` Nada do que X fez neste aparelho, mesmo sem enviar, se perde |
| Entra a conta X sem arquivo dela, depois de guardar o local da outra conta | `perfil.cfg` = nuvem de X (passada pelo `settle`), ou perfil novo se a nuvem está vazia |
| Local com progresso, `ultima_conta` = a mesma | merge normal |

**Sair da conta:** sincroniza antes se houver rede. Offline com `pendente`: `Ainda não salvamos tudo
na nuvem. Sair mesmo assim? O progresso continua neste aparelho.` O perfil local fica; o token é
apagado; `ultima_conta` guarda o id. **Apagar a conta X** também apaga `perfil_conta_<X>.cfg`, se
existir.

### 5.4 Tela `Conta` (Ajustes → `Conta`; textos provisórios)

- Sem conta: `Seu progresso fica só neste aparelho.` · botão `Salvar na nuvem`.
- Conectado: `Conectado: m***@gmail.com` · `Salvo na nuvem em 09/12.` ou `Sem internet: salvo neste
  aparelho. Enviaremos depois.` · botões `Sincronizar agora`, `Copiar meus dados`, `Sair da conta`,
  `Apagar conta`.
- `Copiar meus dados` copia o JSON que está na nuvem (busca atender a portabilidade do art. 18 da LGPD; confirmar com o advogado), como o export
  da telemetria.

---

## 6. Banco (proposta em SQL, só texto, não executado)

Projeto Supabase novo e dedicado, região São Paulo (`sa-east-1`), plano Pro antes de publicar.

### 6.1 Tabelas

```sql
-- Consentimento: existe uma linha por conta, criada antes do primeiro envio de perfil.
create table public.conta (
  user_id              uuid primary key references auth.users (id) on delete cascade,
  adulto_declarado     boolean not null check (adulto_declarado),  -- conta só de adulto (§7.2)
  consentimento_versao text    not null,                           -- ex.: '2027-01'
  consentimento_em     timestamptz not null default now()
);

-- Progresso: uma linha por conta.
create table public.perfil_nuvem (
  user_id        uuid primary key references auth.users (id) on delete cascade,
  versao         int    not null check (versao between 1 and 99),
  rev            bigint not null check (rev >= 1),
  dados          jsonb  not null check (pg_column_size(dados) <= 131072),  -- 128 KB
  atualizado_em  timestamptz not null default now()
);

-- rev só anda de 1 em 1; versão nunca volta; data do servidor.
create function public.perfil_nuvem_guarda() returns trigger
language plpgsql set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    if new.rev <> 1 then raise exception 'rev inicial deve ser 1'; end if;
  else
    if new.user_id <> old.user_id then raise exception 'user_id não muda'; end if;
    if new.rev <> old.rev + 1 then raise exception 'rev fora de ordem'; end if;
    if new.versao < old.versao then raise exception 'versão não volta'; end if;
  end if;
  new.atualizado_em := now();
  return new;
end $$;

create trigger perfil_nuvem_guarda
before insert or update on public.perfil_nuvem
for each row execute function public.perfil_nuvem_guarda();
```

### 6.2 RLS

```sql
alter table public.conta        enable row level security;
alter table public.perfil_nuvem enable row level security;

revoke all on public.conta, public.perfil_nuvem from anon;
revoke delete on public.conta, public.perfil_nuvem from authenticated;  -- apagar só pela §6.3

-- conta: o dono lê e cria a sua; não altera (novo consentimento = nova versão, ver BLOQUEIOS)
create policy conta_le_a_sua on public.conta
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy conta_cria_a_sua on public.conta
  for insert to authenticated
  with check (
    (select auth.uid()) = user_id
    and coalesce(((select auth.jwt()) ->> 'is_anonymous')::boolean, false) = false
  );

-- perfil: o dono lê, cria e atualiza o seu; só com consentimento registrado
create policy perfil_le_o_seu on public.perfil_nuvem
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy perfil_cria_o_seu on public.perfil_nuvem
  for insert to authenticated
  with check (
    (select auth.uid()) = user_id
    and exists (select 1 from public.conta c where c.user_id = (select auth.uid()))
  );

create policy perfil_atualiza_o_seu on public.perfil_nuvem
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check (
    (select auth.uid()) = user_id
    and exists (select 1 from public.conta c where c.user_id = (select auth.uid()))
  );
```

Envio condicional pelo PostgREST: `PATCH /rest/v1/perfil_nuvem?user_id=eq.<id>&rev=eq.<N>` com
`Prefer: return=representation`; resposta vazia = alguém gravou antes (§5.2 passo 4).

### 6.3 Apagar a conta

```sql
create function public.apagar_minha_conta() returns void
language plpgsql security definer set search_path = '' as $$
begin
  delete from auth.users where id = (select auth.uid());  -- cascata: conta e perfil_nuvem
end $$;

revoke all on function public.apagar_minha_conta() from public, anon;
grant execute on function public.apagar_minha_conta() to authenticated;
```

Alternativa, se o revisor preferir não apagar `auth.users` por SQL: Edge Function com a API de
admin (`deleteUser`), chamada com o token do próprio jogador. O resultado é o mesmo.

### 6.4 Chamadas do app (P30c)

`POST /auth/v1/otp` (`{email, create_user: true}`), `POST /auth/v1/verify` (`{type: "email", email,
token}`), `POST /auth/v1/token?grant_type=refresh_token`, `GET /rest/v1/perfil_nuvem?select=*`,
`POST`/`PATCH /rest/v1/perfil_nuvem`, `POST /rest/v1/conta`, `POST /rest/v1/rpc/apagar_minha_conta`,
`POST /auth/v1/logout`. Cabeçalhos `apikey` (chave publicável) e `Authorization: Bearer <token>`.

---

## 7. LGPD, ECA Digital e lojas

### 7.1 O que se sabe (conferir o texto atual com o advogado)

- **LGPD art. 14** (nossa leitura): dado de criança (< 12) só com consentimento específico e em destaque de pelo
  menos um dos pais (§1), com esforço razoável para verificar quem consentiu (§5) e informação em
  linguagem simples (§6); pela nossa leitura, o jogo não deve condicionar a participação a dados
  além do estritamente necessário (§4). Art. 18: acesso, portabilidade e eliminação.
- **ECA Digital (Lei nº 15.211/2025):** pela nossa leitura, vale para serviços direcionados a
  crianças e adolescentes **ou de acesso provável** por eles (provavelmente o nosso caso,
  PROPOSTA_SORTEIO §12.1; confirmar com o advogado) e pede, entre outros: configuração mais
  protetiva por padrão, mínimo de dados, ferramentas para os responsáveis, proibição de perfilamento
  para publicidade dirigida a menores, proibição de caixa de recompensa. Data de vigência e
  regulamentação: conferir.
- **Lojas** (políticas de 2026; conferir as atuais): Google Play e Apple pedem **apagar a conta
  dentro do app**; a Google Play pede também um **link na web** para pedir a exclusão; formulário de
  Segurança dos Dados / rótulo de privacidade; política de Famílias se o público incluir crianças.

### 7.2 Como o desenho busca atender (tudo a confirmar com o advogado)

| Tema | Decisão provisória |
| --- | --- |
| Sem conta | o jogo inteiro, para sempre; busca atender o art. 14 §4 (confirmar com o advogado) |
| Idade | a conta é **só de adulto** (18+). Antes do e-mail, tela neutra: `Em que ano você nasceu?` (roda sem valor marcado). Menor de 18: `Para salvar na nuvem, chame um adulto.` e a tela fecha. **O ano não é guardado** |
| Menor de 16 (e de 18) | joga na conta do responsável: o e-mail e o código são do adulto, que lê e marca o consentimento. A criança não informa nada |
| Consentimento | tela: `Vamos guardar seu e-mail e o progresso do jogo (fases, estrelas, moedas, guardiões). Nada mais. Você pode apagar tudo quando quiser.` + caixa `Sou maior de 18 anos e responsável por quem joga neste aparelho.` + link da política. Grava `adulto_declarado` e `consentimento_versao` (§6.1) |
| Mínimo de dados | sem nome, apelido, foto, amigos, chat, localização, idade, id do aparelho do sistema ou telemetria. Logs do provedor (IP, agente) ficam só pelo prazo do plano |
| Apagar conta e dados | botão no app (imediato, §6.3) + página web + e-mail de contato. Pergunta depois: `Manter o progresso neste aparelho?` (padrão: sim; é dado local do jogo, sem e-mail). Cópias de backup do provedor somem no prazo do plano (Pro: 7 dias), dito na política |
| Responsáveis | a conta é do adulto: ele apaga, copia os dados e sai. Ajustes locais já previstos (`Sorteio: desligado`, PROPOSTA_SORTEIO S12) valem com ou sem conta |
| Publicidade para menores (`AdProvider`) | **todo jogador é tratado como possível criança**, com ou sem conta: anúncio real (quando houver) só **com recompensa, por toque**, **nunca personalizado**, com as marcas de público infantil do SDK, SDK certificado para Famílias, nunca perto do sorteio nem durante a fase. A idade/consentimento da conta **nunca** é usado para anúncio (finalidade). Hoje o `AdProvider` é falso e nada muda |
| Compras reais (futuro) | a loja é a fonte da verdade (restaurar compras); a conta só guarda o efeito (`desbloqueado`) |

---

## 8. Recomendação

**Supabase Auth em projeto novo (São Paulo, plano Pro), conta opcional só de adulto com e-mail +
código, perfil local como fonte e nuvem juntada por máximo/união com livro de saldos por aparelho;
rede só no P30c, depois da rodada 2 e do parecer jurídico.**

---

## 9. Os 8 casos do P30

| # | Caso | Resposta |
| --- | --- | --- |
| 1 | **30 dias sem rede** | Joga tudo normalmente; cada resultado fica no `perfil.cfg` e `pendente = true`. Ao voltar a rede, o próximo gatilho (§5.1) renova o token (não expira por tempo) e junta. Se o token tiver sido revogado: `Entre de novo para salvar na nuvem.`; nada local se perde |
| 2 | **Troca de celular** | Com conta: instala, Ajustes → `Conta`, e-mail + código; local novo + nuvem = nuvem (§5.3). Sem conta: o progresso não vai junto (o backup do sistema é pergunta em aberto). O celular antigo, se usado de novo, junta sem perder nada |
| 3 | **Dois aparelhos com progresso diferente** | Merge (§4): A tem c1-05 ★★ e 150 moedas ganhas offline; B tem c1-05 ★★★, c1-06 liberada e 70 moedas ganhas → c1-05 ★★★, c1-06 liberada, moedas = base + 150 + 70. Mesmo resultado em qualquer ordem de sincronização |
| 4 | **Jogador menor de 16** | Joga sem conta, sem dar nenhum dado. Para nuvem, a tela de idade pede um adulto; a conta é do responsável, com o e-mail dele e o consentimento dele. Anúncio, se houver, nunca personalizado (vale para todos) |
| 5 | **Pedido para apagar a conta** | No app: `Apagar conta` → `Apagar a conta e o progresso salvo na nuvem? Não dá para desfazer.` → `apagar_minha_conta()` apaga `auth.users`, `conta` e `perfil_nuvem` na hora; `conta.cfg` é apagado; o jogador escolhe manter ou não o progresso local. Fora do app: página web ou e-mail; prazo proposto 15 dias (confirmar com o advogado) |
| 6 | **Perfil antigo sem conta** | v0 (`progresso.cfg`) a v4 seguem a cadeia de migração existente (PROGRESSAO §9.3) e a do livro (§4.2); ao entrar na conta, `ultima_conta` vazia → merge. Saldos iguais aos de antes da migração |
| 7 | **Primeiro uso sem rede** | Nada muda: perfil novo, nenhuma tela de login. A tela `Conta` mostra `Sem internet agora. Seu progresso fica neste aparelho.` |
| 8 | **Provedor fora do ar** | Igual a sem rede: limite de 10 s, `pendente`, tenta no próximo gatilho. Tela `Conta`: `Nuvem indisponível. Seu progresso está salvo neste aparelho.` Se o provedor sumir de vez, `Copiar meus dados` e o formato próprio (§3) permitem trocar de provedor sem perder nada |

---

## 10. Testes que o P30b vai precisar (merge puro, sem rede)

Os testes 1–3 rodam sobre o subconjunto que sobe (`a`, `b`, `c` já passados por `syncable`), sem
`settle`.

1. **Idempotente:** `merge(a, a) == a` para um perfil v4 completo.
2. **Comutativo:** `merge(a, b) == merge(b, a)`.
3. **Associativo:** `merge(merge(a, b), c) == merge(a, merge(b, c))`.
4. **Moedas offline:** base 100; A ganha 50, B ganha 70 → 220 (não 170).
5. **Dica comprada nos dois:** cada um compra 1 (60 moedas) → as duas dicas e as 120 moedas contam.
6. **Inicial uma vez:** perfil novo + perfil novo → 3 dicas (não 6).
7. **Perfil novo + nuvem:** resultado = nuvem (exceto `modo`, `nivel_teste`, `evolucao`, do aparelho).
8. **Estrelas e liberadas:** máximo por fase; união ordenada por `level_ids`; id desconhecido no fim.
9. **Desafio:** mesma data, A perdeu e B venceu ★★ → fica a de B; `sequencia` do lado com maior `ultimo_dia`.
10. **Anúncio:** A `2027-01-05`/2, B `2027-01-06`/1 → `2027-01-06`/1; mesma data 2 e 3 → 3.
11. **Teto:** bruto de dicas 104 depois do merge → exibido 99, livro sem correção; gastar 1 → bruto 103, exibido 99, `hints_used` +1.
12. **Criação do livro:** migrar um v4 com moedas 137, dicas 4, usadas 6 → exibidos 137 e 4, usadas 6, `inicial = {dicas+: 3}`. Arquivo editado com dicas 1 e usadas 1 → exibido 1, usadas 1, entrada do aparelho `dicas+ = 0`, `inicial.dicas+ = 2`.
13. **Versão da nuvem maior:** sincronizar com `versao` = `FORMAT_VERSION + 1` → nada enviado, local igual.
14. **Outra conta:** `ultima_conta` = Y, entra X → `perfil_conta_<Y>.cfg` com o conteúdo do local; `perfil.cfg` = nuvem de X. Se `perfil_conta_<Y>.cfg` já existia, ele vira o merge dos dois.
15. **Envio perdido:** enviar `M`, perder a resposta, sincronizar de novo → resultado igual a `M` (nada somado duas vezes).
16. **Varredura:** no P30b, nenhuma classe de rede no projeto; no P30c, só em `scripts/cloud/supabase_cloud_provider.gd`.
17. **Gasto duplo offline, depois ganho de 30, mostra 30:** base 100; A gasta 100, B gasta 100; merge → bruto −100; `settle` grava `moedas+ += 100` na entrada do aparelho → exibido 0; vitória de +30 → exibido **30**. Igual para dicas (`dicas+`, `hints_used` sem mudança).
18. **Restauração gera id novo:** `aparelho.cfg` ausente com `perfil.cfg` presente → id novo, entrada nova no livro; os ganhos seguintes vão para ela. Cenário A: dois aparelhos com o mesmo `perfil.cfg` restaurado ganham 50 e 70 → 120 somados (não 70). Cenário B: `perfil.cfg` antigo com `moedas+` 300 para o id velho e nuvem com 500 para ele → ganhar 30 depois da restauração aparece no total (não fica abaixo do máximo publicado).
19. **X volta:** X entra com `perfil_conta_<X>.cfg` presente (moedas ganhas offline e não enviadas) → `perfil.cfg` = merge do arquivo com a nuvem de X, nada perdido; o arquivo é apagado; o local que estava em uso vai para `perfil_conta_<ultima_conta>.cfg`.
20. **Campos do aparelho:** depois de sincronizar, `modo`, `nivel_teste` e `evolucao` são os do aparelho, qualquer que seja o valor do outro lado.
