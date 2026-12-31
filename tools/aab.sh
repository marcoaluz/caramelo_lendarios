#!/usr/bin/env bash
# Gera o pacote da Google Play (.aab) sem Gradle: exporta o APK do preset "Play Store" e o converte
# com aapt2 + bundletool. O resultado NÃO é assinado: a chave de envio é só do Marco
# (docs/loja/PUBLICAR.md, passo 3).
# Uso: BUNDLETOOL=/caminho/bundletool.jar bash tools/aab.sh [saida.aab]
# Precisa de: Godot 4.7.2 com os modelos de exportação, Java 17+, aapt2, zip e unzip.
set -eu
cd "$(dirname "$0")/.."
OUT="${1:-export/caramelo_loja.aab}"
: "${BUNDLETOOL:?defina BUNDLETOOL com o caminho do bundletool-all.jar}"
APK="export/caramelo_loja.apk"
mkdir -p export
rm -f "$APK" "$OUT"
GT="${GT:-600}" bash tools/godot.sh raw --export-release "Play Store" "$APK"
[ -s "$APK" ] || { echo "ERRO: o Godot não gerou $APK" >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
# O Godot junta themed_icon.xml dentro de icon.xml e tira o arquivo, mas a tabela de recursos ainda o
# cita: o aapt2 recusa. Devolve o arquivo com o mesmo conteúdo do ícone.
if ! unzip -l "$APK" | grep -q themed_icon.xml; then
  mkdir -p "$TMP/fix/res/mipmap-anydpi-v26"
  unzip -p "$APK" res/mipmap-anydpi-v26/icon.xml > "$TMP/fix/res/mipmap-anydpi-v26/themed_icon.xml"
  APK_ABS="$PWD/$APK"
  (cd "$TMP/fix" && zip -q "$APK_ABS" res/mipmap-anydpi-v26/themed_icon.xml)
fi
aapt2 convert --output-format proto -o "$TMP/proto.apk" "$APK"
mkdir "$TMP/in" "$TMP/base"
unzip -q "$TMP/proto.apk" -d "$TMP/in"
# Formato de um módulo de bundle: manifest/, dex/, res/, assets/, lib/, root/ e resources.pb
mkdir "$TMP/base/manifest" "$TMP/base/dex" "$TMP/base/root"
mv "$TMP/in/AndroidManifest.xml" "$TMP/base/manifest/"
mv "$TMP"/in/classes*.dex "$TMP/base/dex/"
for d in res assets lib resources.pb; do mv "$TMP/in/$d" "$TMP/base/"; done
rm -rf "$TMP/in/META-INF"/*.SF "$TMP/in/META-INF"/*.RSA "$TMP/in/META-INF"/MANIFEST.MF
for f in "$TMP/in"/* ; do [ -e "$f" ] && mv "$f" "$TMP/base/root/"; done
(cd "$TMP/base" && zip -q -r -0 ../base.zip .)
# Os arquivos do jogo ficam sem compressão no aparelho (leitura rápida); a Play comprime o download.
echo '{"compression":{"uncompressedGlob":["assets/**"]},"optimizations":{"uncompressNativeLibraries":{"enabled":true}}}' > "$TMP/cfg.json"
java -jar "$BUNDLETOOL" build-bundle --modules="$TMP/base.zip" --config="$TMP/cfg.json" --output="$OUT"
java -jar "$BUNDLETOOL" validate --bundle="$OUT" > /dev/null
echo "AAB: OK $OUT ($(du -m "$OUT" | cut -f1) MB, sem assinatura)"
