#!/bin/zsh
set -e
cd "${0:A:h}"
if [[ ! -f web/index.pck || ! -f web/index.wasm ]]; then
    mkdir -p web
    touch web/.gdignore
    engine=/Applications/Godot.app/Contents/MacOS/Godot
    if [[ ! -x "$engine" ]]; then engine=godot; fi
    "$engine" --headless --import
    "$engine" --headless --export-release Web web/index.html
fi
exec python3 tools/play.py "$@"
