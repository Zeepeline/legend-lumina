class_name RigLimb
extends Sprite2D
## Potongan anggota badan rig piksel yang TIDAK diputar saat berjalan: sudut `pose_angle` dipakai untuk memilih
## gambar yang sudah diputar sebelumnya dengan RotSprite (assets/char_limbs_rot.png, tools/rig/bake_rig_parts.py),
## dibulatkan ke 15°, jadi tidak ada piksel yang hilang/pecah. Pivot = tengah sel 48×48 = posisi node.
##
## Lengan = lengan atas (part 0/1) + lengan bawah berkepalan (part 4/5, anak node "Forearm");
## kaki = paha (part 2/3) + betis bersepatu (part 6/7, anak node "Shin").
## Sudut ruas bawah RELATIF terhadap ruas atas, dan posisinya selalu ditempel di sendi (siku/lutut) ruas atas
## (RigLimbData.JOINT diputar sebesar sudut ruas atas yang sudah dibulatkan) — sendi tidak bisa lepas.

const ROT_TEX: Texture2D = preload("res://assets/char_limbs_rot.png")
const OUTLINE_SHADER: Shader = preload("res://systems/player/rig_limb_outline.gdshader")
static var _outline_mat: ShaderMaterial = null
static var _outline_mat_leg: ShaderMaterial = null
const CELL: float = 48.0
const STEP_DEG: float = 15.0
const N_ANGLES: int = 24
const N_DIRS: int = 5

## 0 lengan atas depan, 1 lengan atas belakang, 2 paha depan, 3 paha belakang, 4 lengan bawah depan,
## 5 lengan bawah belakang, 6 betis depan, 7 betis belakang.
@export var part: int = 0
## Sudut pose (radian, searah jarum jam seperti rotation Godot). Dianimasikan sebagai pengganti `rotation`.
## Untuk lengan bawah/betis: sudut tekuk siku/lutut relatif terhadap ruas atas (0 = lurus).
@export var pose_angle: float = 0.0:
	set(v):
		pose_angle = v
		_refresh()

## Vektor sendi [ruas atas][arah]; bawaan = tokoh utama, karakter lain (skin) memberi miliknya sendiri.
var joints: Array = RigLimbData.JOINT
## Ukuran sel atlas RotSprite (tokoh 48; hewan besar memakai sel lebih besar).
var cell: float = CELL
## Jumlah kolom arah di atlas (5, atau 8 untuk skin cut_tpose.py).
var n_dirs: int = N_DIRS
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


## Ganti gambar & sendi (karakter lain). Ruas bawah (Forearm/Shin) ikut diganti.
func apply_skin(tex: Texture2D, skin_joints: Array) -> void:
	texture = tex
	joints = skin_joints
	for c: Node in get_children():
		var low: RigLimb = c as RigLimb
		if low != null:
			low.texture = tex
	_refresh()


func set_dir_col(col: int) -> void:
	_dir_col = clampi(col, 0, n_dirs - 1)
	_refresh()


func _parent_angle() -> float:
	var p: RigLimb = get_parent() as RigLimb
	return p.quant_angle if p != null else 0.0


func _refresh() -> void:
	var idx: int = posmod(roundi(rad_to_deg(_parent_angle() + pose_angle) / STEP_DEG), N_ANGLES)
	quant_angle = deg_to_rad(float(idx) * STEP_DEG)
	region_rect = Rect2(float(idx) * cell, float(part * n_dirs + _dir_col) * cell, cell, cell)
	if part == 4 or part == 5:
		var wpn: RigWeapon = get_node_or_null(^"Weapon") as RigWeapon
		if wpn != null:
			var grip: Vector2 = (RigLimbData.GRIP[part - 4] as Array)[_dir_col if _dir_col < 5 else [3, 2, 1][_dir_col - 5]] as Vector2
			wpn.position = grip.rotated(quant_angle).round()
			wpn.set_base_angle(quant_angle)
	if part <= 3:
		var lower: RigLimb = get_node_or_null(^"Forearm" if part <= 1 else ^"Shin") as RigLimb
		if lower != null:
			var joint: Vector2 = (joints[part] as Array)[_dir_col] as Vector2
			lower.position = joint.rotated(quant_angle).round()
			lower._dir_col = _dir_col
			lower._refresh()
