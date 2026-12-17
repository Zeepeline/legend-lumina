#!/usr/bin/env bash
# Node.js dengan @napi-rs/canvas 1.2.1, Godot 4.7.2 dan Aseprite.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
cd "$here/../../.."
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
dest="$PWD/godot/assets/rig_3d_v2/v3_jurus/elemen"
"$GODOT" --headless --path godot --script "$here/lintasan_elemen.gd" -- "$work/gerak.json"
node "$here/elemen.cjs" "$work"
mkdir -p "$work/atlas" "$work/sumber"
aseprite -b --script-param folder="$work" --script-param out="$work/atlas" --script-param src="$work/sumber" --script-param rig="$(dirname "$dest")" --script-param dasar="$here/debu_dasar.lua" --script "$here/elemen.lua"
mkdir -p "$dest" "$here/elemen"
cp "$work/atlas/"*.png "$dest/"
cp "$work/sumber/"*.aseprite "$here/elemen/"
if [[ -f "$work/combo_pasang.png" ]]; then
    cp "$work/combo_pasang.aseprite" "$here/"
    cp "$work/combo_pasang.png" godot/assets/art/ui/combo/
fi
node eksperimen/arka_v35/pratinjau.cjs --elemen
"$GODOT" --headless --path godot --import --quit
