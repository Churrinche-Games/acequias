#!/usr/bin/env bash
# An SVG as a PNG on paper, with the kit's renderer: tools/art/render.sh <in.svg> <out.png> <width>
set -euo pipefail
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
"$GODOT" --headless --path "$HOME/src/game-kit" -s tools/art/render_svg.gd -- "$@" 2>&1 | grep -E "wrote|could"
