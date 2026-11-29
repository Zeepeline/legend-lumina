class_name RigLimbData
extends RefCounted
## Dibuat otomatis oleh tools/rig/bake_rig_parts.py — jangan diedit.
## JOINT[ruas atas 0..3][arah 0..4] = vektor pivot→sendi bawah (siku/lutut), ruas menggantung lurus.
const JOINT: Array = [
	[Vector2(1, 5), Vector2(2, 5), Vector2(0, 5), Vector2(0, 5), Vector2(0, 5)],
	[Vector2(-1, 5), Vector2(-1, 5), Vector2(0, 5), Vector2(0, 5), Vector2(-1, 5)],
	[Vector2(0, 5), Vector2(2, 5), Vector2(-1, 5), Vector2(0, 5), Vector2(0, 5)],
	[Vector2(0, 5), Vector2(0, 5), Vector2(-1, 5), Vector2(0, 5), Vector2(0, 5)],
]
## PIVOT[arah] = x bahu (ax_f/ax_b) & pinggul (lx_f/lx_b) relatif badan, diukur dari gambar referensi.
const PIVOT: Dictionary = {
	"south": {"ax_f": 7.0, "ax_b": -8.0, "lx_f": 4.0, "lx_b": -4.0},
	"south_west": {"ax_f": 6.0, "ax_b": -7.0, "lx_f": 2.0, "lx_b": -4.0},
	"west": {"ax_f": 0.0, "ax_b": 0.0, "lx_f": 0.0, "lx_b": 0.0},
	"north_west": {"ax_f": 8.0, "ax_b": -6.0, "lx_f": 4.0, "lx_b": -2.0},
	"north": {"ax_f": 8.0, "ax_b": -8.0, "lx_f": 4.0, "lx_b": -4.0},
}
## Anak RigLimb untuk ruas atas: lengan atas → "Forearm", paha → "Shin".
const LOWER_OF: Array = [4, 5, 6, 7]
