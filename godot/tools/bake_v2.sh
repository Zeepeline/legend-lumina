#!/bin/bash
# Satu perintah untuk bake karakter V2: badan -> layer busana -> anchor senjata -> import.
#
#   tools/bake_v2.sh                                   bake semuanya
#   tools/bake_v2.sh --items top_tunic,hair_bob        layer item tertentu saja (badan tidak dibake)
#   tools/bake_v2.sh --anims jab,cross                 animasi tertentu (badan + semua layer)
#   tools/bake_v2.sh --stage /tmp/v2 --no-install      hanya bake ke folder, aset game tidak disentuh
#   tools/bake_v2.sh --jobs 1                          satu proses saja (default 2, prioritas rendah)
#
# Semua hasil ditulis ke folder staging dulu dan baru disalin ke aset bila SEMUA tahap sukses.
# Bila terputus, jalankan lagi dengan --stage yang sama: tahap yang sudah selesai dilewati.
set -u
cd "$(dirname "$0")/.." || exit 1
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
DEST="assets/rig_3d_v2"
LOCO="idle walk run"
JOBS=2
ITEMS=""
ANIMS=""
STAGE=""
INSTALL=1
CHUNK=5

die() { echo "bake_v2: $*" >&2; exit 1; }

# Jalankan satu tool Godot. Tool bake kadang tidak keluar sendiri, jadi ditunggu sampai mencetak SELESAI.
run_tool() {
	local tag="$1" script="$2" log="$STAGE/logs/$1.log" pid
	[ -f "$STAGE/logs/$tag.done" ] && { echo "lewati $tag (sudah selesai)"; return 0; }
	local prio="nice -n 15"
	command -v taskpolicy >/dev/null && prio="taskpolicy -b nice -n 15"
	$prio "$GODOT" --headless --audio-driver Dummy --path . --script "res://tools/$script" >"$log" 2>&1 &
	pid=$!
	while kill -0 "$pid" 2>/dev/null; do
		if grep -q "SCRIPT ERROR\|Parse Error\|ERROR: Skrip bentuk" "$log"; then kill "$pid"; break; fi
		if grep -q "SELESAI" "$log"; then sleep 2; kill "$pid" 2>/dev/null; break; fi
		sleep 2
	done
	wait "$pid" 2>/dev/null
	if grep -q "SELESAI" "$log" && ! grep -q "SCRIPT ERROR\|Parse Error\|ERROR: Skrip bentuk" "$log"; then
		touch "$STAGE/logs/$tag.done"
		echo "OK    $tag"
		return 0
	fi
	echo "GAGAL $tag, lihat $log" >&2
	return 1
}

# Mode pekerja (dipanggil lewat xargs): tahap|jenis|animasi
if [ "${1:-}" = "--worker" ]; then
	STAGE="$V2_STAGE"
	IFS='|' read -r tag kind anims <<<"$2"
	[ "$kind" = "action" ] && export ONLY_ACTIONS=1 ONLY_ANIMS="$anims"
	case "$tag" in
		body_*) V2_BASE_OUT="$STAGE/base/" run_tool "$tag" bake_3d_to_2d_pixel_v2.gd ;;
		layers_*) V2_LAYERS_OUT="$STAGE/layers/" run_tool "$tag" bake_modular_layers_v2.gd ;;
	esac
	exit $?
fi

while [ $# -gt 0 ]; do
	case "$1" in
		--items) ITEMS="${2:-}"; shift 2 ;;
		--anims) ANIMS="${2:-}"; shift 2 ;;
		--stage) STAGE="${2:-}"; shift 2 ;;
		--jobs) JOBS="${2:-}"; shift 2 ;;
		--no-install) INSTALL=0; shift ;;
		-h|--help) sed -n '2,12p' "$0"; exit 0 ;;
		*) die "opsi tidak dikenal: $1 (lihat --help)" ;;
	esac
done
[ -x "$GODOT" ] || die "Godot tidak ditemukan di $GODOT (atur lewat env GODOT)"
[[ "$JOBS" =~ ^[1-4]$ ]] || die "--jobs harus 1 sampai 4"

# Daftar animasi aksi dibaca dari v2_action_motion.gd supaya animasi baru otomatis ikut.
ALL_ACTIONS="$(python3 - <<'PY'
import re
s = open("assets/rig_3d_v2/v2_action_motion.gd").read()
names = []
for block in re.findall(r"const \w*SPECS\b[^=]*=(.*?)(?=\n(?:const|static|var|func|##|#)|\Z)", s, re.S):
    for n in re.findall(r'\[\s*"(\w+)"\s*,\s*\d+', block):
        if n not in names:
            names.append(n)
print(" ".join(names))
PY
)"
[ -n "$ALL_ACTIONS" ] || die "daftar animasi aksi kosong"
for i in ${ITEMS//,/ }; do [ -f "$DEST/items/defs/$i.tres" ] || die "item tidak dikenal: $i"; done

want_loco=0
actions=""
if [ -z "$ANIMS" ]; then
	want_loco=1
	actions="$ALL_ACTIONS"
else
	for a in ${ANIMS//,/ }; do
		if [[ " $LOCO " == *" $a "* ]]; then want_loco=1 # idle/walk/run selalu dibake bertiga
		elif [[ " $ALL_ACTIONS " == *" $a "* ]]; then actions="$actions $a"
		else die "animasi tidak dikenal: $a"; fi
	done
fi

[ -n "$STAGE" ] || STAGE="$(mktemp -d "${TMPDIR:-/tmp}/bake_v2.XXXXXX")"
mkdir -p "$STAGE/base" "$STAGE/layers" "$STAGE/logs" || die "folder staging tidak bisa dibuat"
STAGE="$(cd "$STAGE" && pwd)"
params="items=$ITEMS anims=$ANIMS nocheat=${V2_NO_CHEAT:-}"
if [ -f "$STAGE/logs/params.txt" ] && [ "$(cat "$STAGE/logs/params.txt")" != "$params" ]; then
	die "folder staging ini dipakai untuk opsi lain; pilih folder baru"
fi
echo "$params" >"$STAGE/logs/params.txt"
export V2_STAGE="$STAGE" ONLY_ITEMS="$ITEMS" GODOT
unset ONLY_ACTIONS ONLY_ANIMS ACTION_SET ONLY_HAIR ONLY_WEAPONS

plan="$STAGE/logs/plan.txt"
: >"$plan"
add() { [ -z "$ITEMS" ] && echo "body_$1|$2|$3" >>"$plan"; echo "layers_$1|$2|$3" >>"$plan"; }
[ "$want_loco" = 1 ] && add loco loco ""
set -- $actions
while [ $# -gt 0 ]; do
	group=""
	for _ in $(seq 1 $CHUNK); do [ $# -gt 0 ] && { group="${group:+$group,}$1"; shift; }; done
	add "${group//,/-}" action "$group"
done

echo "Staging: $STAGE ($(wc -l <"$plan" | tr -d ' ') tahap, $JOBS proses)"
tr '\n' '\0' <"$plan" | xargs -0 -n 1 -P "$JOBS" bash "$0" --worker || die "ada tahap yang gagal, aset game tidak diubah"
[ "$INSTALL" = 1 ] || { echo "SELESAI (tanpa pasang): $STAGE"; exit 0; }

for d in base layers; do
	target="$DEST"; [ "$d" = layers ] && target="$DEST/layers"
	find "$STAGE/$d" -name '*.png' -exec cp {} "$target/" \; || die "gagal menyalin $d"
done
echo "Aset terpasang, membangun anchor senjata & import..."
rm -f "$STAGE/logs/anchors.done"
run_tool anchors build_v2_weapon_anchors.gd || exit 1
nice -n 15 "$GODOT" --headless --audio-driver Dummy --path . --import >"$STAGE/logs/import.log" 2>&1 || die "import gagal, lihat $STAGE/logs/import.log"
echo "SELESAI: $(find "$STAGE/base" "$STAGE/layers" -name '*.png' | wc -l | tr -d ' ') sheet terpasang. Log: $STAGE/logs"
