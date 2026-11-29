class_name RigLimb
extends Sprite2D
## Lengan/kaki rig piksel yang TIDAK diputar saat berjalan: sudut `pose_angle` dipakai untuk memilih gambar yang sudah
## diputar sebelumnya dengan RotSprite (assets/char_limbs_rot.png, tools/rig/bake_rig_parts.py), dibulatkan ke 15°.
## Dengan begitu tidak ada piksel yang hilang/pecah. Pivot (bahu/pinggul) = tengah sel 48×48 = posisi node.

const ROT_TEX: Texture2D = preload("res://assets/char_limbs_rot.png")
const CELL: float = 48.0
const STEP_DEG: float = 15.0
const N_ANGLES: int = 24
const N_DIRS: int = 5

## 0 = lengan depan, 1 = lengan belakang, 2 = kaki depan, 3 = kaki belakang (urutan baris atlas).
@export var part: int = 0
## Sudut pose (radian, searah jarum jam seperti rotation Godot). Dianimasikan sebagai pengganti `rotation`.
@export var pose_angle: float = 0.0:
	set(v):
		pose_angle = v
		_refresh()

var _dir_col: int = 0


func _ready() -> void:
	texture = ROT_TEX
	region_enabled = true
	offset = Vector2.ZERO
	rotation = 0.0
	_refresh()


func set_dir_col(col: int) -> void:
	_dir_col = clampi(col, 0, N_DIRS - 1)
	_refresh()


func _refresh() -> void:
	var idx: int = posmod(roundi(rad_to_deg(pose_angle) / STEP_DEG), N_ANGLES)
	region_rect = Rect2(float(idx) * CELL, float(part * N_DIRS + _dir_col) * CELL, CELL, CELL)
