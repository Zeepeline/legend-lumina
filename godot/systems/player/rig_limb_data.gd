class_name RigLimbData
extends RefCounted
## Dibuat otomatis oleh tools/rig/bake_rig_parts.py — jangan diedit.
## JOINT[ruas atas 0..3][arah 0..4] = vektor pivot→sendi bawah (siku/lutut), ruas menggantung lurus.
const JOINT: Array = [
	[Vector2(2, 5), Vector2(2, 5), Vector2(0, 5), Vector2(1, 5), Vector2(2, 5)],
	[Vector2(-2, 5), Vector2(-1, 5), Vector2(0, 5), Vector2(0, 5), Vector2(-2, 5)],
	[Vector2(0, 5), Vector2(0, 5), Vector2(0, 5), Vector2(0, 5), Vector2(0, 5)],
	[Vector2(0, 5), Vector2(0, 5), Vector2(0, 5), Vector2(0, 5), Vector2(0, 5)],
]
## Anak RigLimb untuk ruas atas: lengan atas → "Forearm", paha → "Shin".
const LOWER_OF: Array = [4, 5, 6, 7]
