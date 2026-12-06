# Bloqueios

Legenda: `[!]` bloqueado (ver item). Itens marcados como **NÃO bloqueante do gate** não reprovam o `check_all.sh`.

## Pendências não bloqueantes do P22 (ET de Varginha) — NÃO bloqueante do gate

**Estado:** abertas (P22 concluído, gate OK, revisor APROVADO). Não reprovam o `check_all.sh`.

1. **Desempenho do solucionador com ET.** `bench --p22`: mãos de 4 guardiões com ET passam de 5 s (dois ETs sem solução, 48–60 s; ET+Curupira+Cobra+Iara com 6 invasores, 26–39 s). **Antes de qualquer fase de campanha ou Desafio do Dia com ET + 3 guardiões, chamar o solver-engineer.** Ideias: `idle_et_varginha` opcional e poda de classes com o ET fora da 1ª posição.
2. **Gerador sem `target`.** `tools/generate_levels.gd` (linhas ~839 e ~1050) não sorteia nem imprime `target`. Ajustar antes de gerar fases com ET.
3. **Comentário enganoso em teste.** `tests/test_et_interface.gd` ~148–160: o comentário de `test_et_longe_com_outro_guardiao_ainda_pede_alvo` promete um cenário (invasor empurrado para dentro da zona) que o teste não monta. Corrigir o comentário ou montar o cenário.
4. **Regra não escrita.** Escolher outro guardião na mão cancela a escolha do alvo (`scripts/ui/game_screen.gd` ~492). RULES 4.13.12 não diz isso. O designer-regras deve registrar uma linha (sem alteração de código).
5. **Fora do meta-jogo.** O ET não tem emoji no Desafio do Dia e fica fora de desbloqueios e Progressão (só sandbox).

## Android: APK debug não gerado (P20, tarefa 5) — NÃO bloqueante do gate

**Estado:** aberto. Não há `export_presets.cfg` nem pasta `export/` no projeto.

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
