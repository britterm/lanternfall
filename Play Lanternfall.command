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
if [[ ! -f web/retro/Below-the-Wick.ogg || ! -f web/music/Ninety-Seconds-to-Ash.ogg ]]; then python3 tools/web_music.py web; fi
exec python3 tools/play.py "$@"
