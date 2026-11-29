class_name RigLimb
extends Sprite2D
## Potongan anggota badan rig piksel yang TIDAK diputar saat berjalan: sudut `pose_angle` dipakai untuk memilih
## gambar yang sudah diputar sebelumnya dengan RotSprite (assets/char_limbs_rot.png, tools/rig/bake_rig_parts.py),
## dibulatkan ke 15°, jadi tidak ada piksel yang hilang/pecah. Pivot = tengah sel 48×48 = posisi node.
##
## Lengan terdiri dari lengan atas (part 0/1) dan lengan bawah berkepalan (part 4/5, anak node bernama "Forearm").
## Sudut lengan bawah RELATIF terhadap lengan atas, dan posisinya selalu ditempel di siku lengan atas
## (RigLimbData.ELBOW diputar sebesar sudut lengan atas yang sudah dibulatkan) — siku tidak bisa lepas.

const ROT_TEX: Texture2D = preload("res://assets/char_limbs_rot.png")
const OUTLINE_SHADER: Shader = preload("res://systems/player/rig_limb_outline.gdshader")
static var _outline_mat: ShaderMaterial = null
static var _outline_mat_leg: ShaderMaterial = null
const CELL: float = 48.0
const STEP_DEG: float = 15.0
const N_ANGLES: int = 24
const N_DIRS: int = 5

## 0 lengan atas depan, 1 lengan atas belakang, 2 kaki depan, 3 kaki belakang, 4 lengan bawah depan, 5 lengan bawah belakang.
@export var part: int = 0
## Sudut pose (radian, searah jarum jam seperti rotation Godot). Dianimasikan sebagai pengganti `rotation`.
## Untuk lengan bawah: sudut tekuk siku relatif terhadap lengan atas (0 = lurus).
@export var pose_angle: float = 0.0:
	set(v):
		pose_angle = v
		_refresh()

var _dir_col: int = 0
## Sudut mutlak yang sudah dibulatkan ke langkah 15° (radian) — sama dengan gambar yang tampil.
var quant_angle: float = 0.0


func _ready() -> void:
	texture = ROT_TEX
	if _outline_mat == null:
		_outline_mat = ShaderMaterial.new()
		_outline_mat.shader = OUTLINE_SHADER
		_outline_mat_leg = ShaderMaterial.new()
		_outline_mat_leg.shader = OUTLINE_SHADER
		_outline_mat_leg.set_shader_parameter(&"skip_top", true)
	material = _outline_mat_leg if part <= 3 else _outline_mat   # kaki & lengan atas: tanpa garis di pangkal (bahu/pinggul)
	region_enabled = true
	offset = Vector2.ZERO
	rotation = 0.0
	_refresh()


func set_dir_col(col: int) -> void:
	_dir_col = clampi(col, 0, N_DIRS - 1)
	_refresh()


func _parent_angle() -> float:
	var p: RigLimb = get_parent() as RigLimb
	return p.quant_angle if p != null else 0.0


func _refresh() -> void:
	var idx: int = posmod(roundi(rad_to_deg(_parent_angle() + pose_angle) / STEP_DEG), N_ANGLES)
	quant_angle = deg_to_rad(float(idx) * STEP_DEG)
	region_rect = Rect2(float(idx) * CELL, float(part * N_DIRS + _dir_col) * CELL, CELL, CELL)
	if part <= 1:
		var fa: RigLimb = get_node_or_null(^"Forearm") as RigLimb
		if fa != null:
			var elbow: Vector2 = RigLimbData.ELBOW[part][_dir_col] as Vector2
			fa.position = elbow.rotated(quant_angle).round()
			fa._dir_col = _dir_col
			fa._refresh()
