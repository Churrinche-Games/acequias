#!/usr/bin/env bash
# One folder or file of GUT tests: tools/gut.sh tests/engine
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
"$GODOT" --headless --import > /dev/null 2>&1 || true
flag=-gdir; [ -f "$1" ] && flag=-gtest
"$GODOT" --headless -s addons/gut/gut_cmdln.gd "$flag=res://$1" -ginclude_subdirs -gexit 2>&1 | grep -vE '^$|^\* test|^Godot|res://tests.*\.gd$' | tail -${2:-40}
