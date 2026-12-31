# Bloqueios

Legenda: `[!]` bloqueado (ver item). Itens marcados como **NÃO bloqueante do gate** não reprovam o `check_all.sh`.

## P54 — vibração no Android depende da permissão VIBRATE no export (sem preset ainda), não bloqueante

## Conta — perguntas em aberto (P30) — NÃO bloqueante do gate

**Estado:** abertas (2026-12-09). Desenho em `docs/CONTA.md`; decisões provisórias em `docs/DECISOES.md`.
Travam só o P30c (rede); o P30b (merge puro, sem rede) pode andar com as respostas do Marco.

**Para o Marco**
1. Criar o projeto Supabase novo e dedicado ao jogo: região São Paulo (`sa-east-1`) está ok? Nome do projeto?
2. Plano Pro (US$ 25/mês) antes de publicar? O Free pausa o projeto após 7 dias sem uso.
3. SMTP para o código por e-mail (ex.: Resend, Amazon SES) e domínio remetente (`nao-responda@...`). Existe domínio do jogo?
4. Site para a política de privacidade e para a página "pedir exclusão da conta" (exigida pela Google Play).
5. Quem é o controlador dos dados (pessoa física ou CNPJ) e qual e-mail de contato/encarregado aparece na política?
6. Conta **só de adulto** (18+), com o menor jogando na conta do responsável: aprova? (Alternativa: 16–17 com conta própria; depende da pergunta 3 do advogado.)
7. Login social (Google/Apple) fica para depois do teste? No iOS ele obriga a oferecer também um login com privacidade (diretriz 4.8).
8. Jogador **sem conta**: ligar o backup automático do Android (Auto Backup) para o `perfil.cfg` ir junto na troca de celular? Se sim, `telemetria.cfg`, `conta.cfg` e **`aparelho.cfg`** precisam ficar fora do backup. Decidido de qualquer forma: o id do aparelho mora em `user://aparelho.cfg`, fora do `perfil.cfg` e fora do backup; arquivo ausente gera id novo (`docs/CONTA.md` §4.2: o mesmo id em dois aparelhos, ou um perfil antigo restaurado com a entrada recuada, perderia saldo).
9. Aceita os efeitos "a favor do jogador" do merge com dois aparelhos offline (recompensa de primeira vez paga duas vezes; limite diário contornável)? `docs/CONTA.md` §4.5.
10. Quando entram P30b e P30c na fila? Proposta: depois da rodada 2 do teste humano (portão do PLANO §6).
11. Haverá versão iOS? (Muda custo, diretrizes da Apple e o plugin de login social.)

**Para o advogado**
1. O ECA Digital (Lei 15.211/2025) se aplica a este jogo ("acesso provável" por crianças)? Data de vigência e regulamentação em vigor?
2. Tela neutra de ano de nascimento (sem guardar o ano) basta para separar adulto e menor numa conta opcional de progresso, ou o ECA Digital exige verificação mais forte?
3. Adolescente de 16–17 (e de 12–15) pode ter conta própria só com e-mail + progresso, ou precisa de vínculo com o responsável?
4. E-mail do adulto + código de confirmação + caixa de consentimento é "esforço razoável" (LGPD art. 14 §5) para dado de criança?
5. Base legal do progresso na nuvem: consentimento, execução de contrato ou outra? (Enunciado CD/ANPD nº 1/2023.)
6. Precisa de encarregado (DPO)? Agente de pequeno porte tratando dado de criança conta como alto risco (Resolução CD/ANPD nº 2/2022)?
7. Transferência internacional: Supabase (empresa dos EUA, subprocessadores) com dados em São Paulo exige cláusulas-padrão (art. 33)?
8. Prazo para atender exclusão pedida fora do app (proposta: 15 dias) e retenção aceitável em backups (7 dias) e logs do provedor.
9. Apagar contas inativas (ex.: 24 meses sem login) é obrigatório ou recomendável?
10. Anúncio com recompensa, sempre não personalizado e por toque, é permitido para público de acesso provável por menores? E a política de Famílias da Google Play?
11. Conteúdo mínimo da política de privacidade e dos termos de uso; mudança de texto exige novo consentimento?
12. A conta do responsável precisa oferecer mais "ferramentas de supervisão" além de apagar, copiar os dados e os ajustes locais (ex.: `Sorteio: desligado`)?

## Pendências não bloqueantes do P22 (ET de Varginha) — NÃO bloqueante do gate

**Estado:** abertas (P22 concluído, gate OK, revisor APROVADO). Não reprovam o `check_all.sh`.

1. **Desempenho do solucionador com ET.** `bench --p22`: mãos de 4 guardiões com ET passam de 5 s (dois ETs sem solução, 48–60 s; ET+Curupira+Cobra+Iara com 6 invasores, 26–39 s). **Antes de qualquer fase de campanha ou Desafio do Dia com ET + 3 guardiões, chamar o solver-engineer.** Ideias: `idle_et_varginha` opcional e poda de classes com o ET fora da 1ª posição.
2. **Gerador sem `target`.** `tools/generate_levels.gd` (linhas ~839 e ~1050) não sorteia nem imprime `target`. Ajustar antes de gerar fases com ET.
3. **Comentário enganoso em teste.** `tests/test_et_interface.gd` ~148–160: o comentário de `test_et_longe_com_outro_guardiao_ainda_pede_alvo` promete um cenário (invasor empurrado para dentro da zona) que o teste não monta. Corrigir o comentário ou montar o cenário.
4. **Regra não escrita.** Escolher outro guardião na mão cancela a escolha do alvo (`scripts/ui/game_screen.gd` ~492). RULES 4.13.12 não diz isso. O designer-regras deve registrar uma linha (sem alteração de código).
5. **Fora do meta-jogo.** O ET não tem emoji no Desafio do Dia e fica fora de desbloqueios e Progressão (só sandbox).

## Android: APK debug não gerado (P20, tarefa 5) — RESOLVIDO em 2026-12-22

**Estado:** resolvido em 2026-12-22 (P69). Export padrão, sem gradle e sem NDK. Ambiente: modelos de exportação 4.7.2, JDK 17, build-tools 36.0.0, platforms android-36. O export funcionou; o APK está em `export/caramelo_r1.apk` (fora do git).

Histórico (passos originais, mantidos):

Passo a passo para gerar o APK de debug:

1. Instalar os modelos de exportação do Godot 4.7 pelo editor (Editor > Gerenciar modelos de exportação), na mesma versão do executável usado em `GODOT`.
2. Instalar o JDK exigido pelo Godot 4.7 para Android (confirmar a versão na documentação de exportação Android da versão 4.7).
3. Instalar o Android SDK (command-line tools, platform-tools, build-tools e a plataforma exigida pelo template) e informar os caminhos em Editor > Configurações do Editor > Exportar > Android.
4. Criar o preset Android em Projeto > Exportar: nome, pacote (identificador provisório), keystore de debug, arquitetura `arm64-v8a`. Isso gera `export_presets.cfg`.
5. Gerar o APK de debug em `export/`: `bash tools/godot.sh raw --export-debug "Android" export/caramelo_debug.apk` (o `raw` já acrescenta `--headless --path .`; teto padrão de 900 s, aumente com `GT=`).
6. Instalar no celular e conferir a primeira tela.

## Playtest 1080x2400 estourou o tempo (P20, tarefa 1) — RESOLVIDO

**Estado:** resolvido. Resultado: "PLAYTEST: 89 fases, 0 falhas (1080x2400)", rc=0, 275 capturas.

- A primeira tentativa retornou rc=124 no teto padrão de 1800 s do wrapper (`GT:-1800`, `tools/godot.sh:32`). Não era travamento: o teto era baixo para essa janela.
- Resolvido com `GT=5400 bash tools/godot.sh playtest all <pasta> tamanho 1080x2400`.

## P37 — FPS em celular não medido (2026-12-11, não bloqueante)
Sem aparelho disponível. No PC: ~74 FPS no cap1 (pior quadro 85,6 ms). Pergunta para o Marco: medir num celular real antes da R2.

## P47 tarefa 8 — FPS em celular não medido (2026-12-11, não bloqueante)
Sem aparelho celular disponível. No PC, com a carta grande (card_preview, 5 categorias, 20 s): ~74 FPS médio, mediana de quadro ~13 ms, pior quadro 40–75 ms (medição de scratch, fora do gate). Medir num celular real antes da R2.

## P71 — Versão da loja nunca rodou num celular (2026-12-31, BLOQUEIA a publicação)
Sem aparelho nem emulador no ambiente. O pacote exportado foi aberto e jogado no PC. Falta conferir num celular real: desempenho e aquecimento, som, toque e arrasto, recorte da câmera, Compartilhar, vibração, Voltar e o progresso depois de fechar à força. Roteiro: `docs/loja/PUBLICAR.md`, passo 1.

## P71 — Compra real sem provedor (2026-12-31, não bloqueia a primeira versão)
A cobrança da Google Play exige plugin Android e build com Gradle, e o produto cadastrado na Play Console. Os ganchos estão prontos (PROGRESSAO §15.5).
