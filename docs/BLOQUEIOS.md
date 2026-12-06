# Bloqueios

Legenda: `[!]` bloqueado (ver item). Itens marcados como **NÃO bloqueante do gate** não reprovam o `check_all.sh`.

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
