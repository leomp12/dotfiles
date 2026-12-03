#!/bin/bash
# Recebe o link clicado em HERDR_PLUGIN_CLICKED_URL: file:///caminho, file://host/caminho, com ou sem #linha.
set -euo pipefail
fail() { notify-send -a herdr "Abrir arquivo" "$1"; exit 1; }

url=${HERDR_PLUGIN_CLICKED_URL:?sem URL}
rest=${url#file://}
rest=${rest%%[?#]*}                      # descarta query e #linha
case $rest in
  /*) path=$rest ;;                       # file:///caminho
  */*) host=${rest%%/*}; path=/${rest#*/} # file://host/caminho: só aceita esta máquina
       [[ $host == localhost || $host == "$(uname -n)" ]] || fail "Link de outra máquina ($host)" ;;
  *) fail "Link inválido" ;;
esac
path=$(python3 -I -c 'import sys, urllib.parse; print(urllib.parse.unquote(sys.argv[1]))' "$path")
path=${path%:[0-9]*}                     # caminho:linha
[ -e "$path" ] || fail "Não existe: $path"

float="$HOME/.bin/float-exec"
if [ -d "$path" ]; then
  setsid -f "$float" kitty --class yazi -e yazi -- "$path" >/dev/null 2>&1 </dev/null
  exit 0
fi

mime=$(file -bL --mime-type -- "$path")
case $mime in
  image/*)
    setsid -f "$float" imv -- "$path" >/dev/null 2>&1 </dev/null ;;
  text/*|inode/x-empty|application/json|application/javascript|application/x-ndjson|application/xml|application/toml|application/x-yaml|application/x-shellscript|application/x-sh)
    setsid -f "$float" gnome-text-editor -- "$path" >/dev/null 2>&1 </dev/null ;;
  *) fail "Tipo não suportado ($mime): $path" ;;
esac
