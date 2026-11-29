class_name RigLimbData
extends RefCounted
## Dibuat otomatis oleh tools/rig/bake_rig_parts.py — jangan diedit.
## ELBOW[bagian lengan 0=depan,1=belakang][arah 0..4] = vektor bahu→siku (piksel, lengan tegak ke bawah).
const ELBOW: Array = [
	[Vector2(2, 5), Vector2(2, 5), Vector2(0, 5), Vector2(1, 5), Vector2(2, 5)],
	[Vector2(-2, 5), Vector2(-1, 5), Vector2(0, 5), Vector2(0, 5), Vector2(-2, 5)],
]
