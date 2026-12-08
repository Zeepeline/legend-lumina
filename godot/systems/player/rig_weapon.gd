class_name RigWeapon
extends Sprite2D
## Senjata yang dipegang kepalan rig (anak node "Weapon" dari Forearm). Seperti RigLimb: TIDAK diputar saat
## berjalan — sudut dipilih dari gambar yang sudah diputar RotSprite tiap 15° (assets/rig/weapons/<nama>_rot.png,
## tools/rig/draw_weapons.py), pivot = titik genggam = tengah sel 48×48. Posisi & sudut dasar diisi RigLimb
## lengan bawah (titik genggam RigLimbData.GRIP, sudut lengan bawah).
##
## Sudut mutlak senjata = sudut lengan bawah + `pose_angle`. Gambar senjata menghadap ATAS pada sudut 0, jadi
## `pose_angle` = PI → bilah lurus melanjutkan lengan (keluar dari kepalan, menjauhi siku).

const CELL: float = 48.0
const STEP_DEG: float = 15.0
const N_ANGLES: int = 24
const TIP_LENGTHS: Dictionary = {
	"sword": 13.0,
	"iron_sword": 13.0,
	"starter_sword": 11.0,
	"steel_sword": 14.5,
	"crystal_sword": 15.0,
	"iron_spear": 15.5,
	"battle_axe": 13.5,
	"wood_axe": 12.0,
}

## Sudut senjata relatif terhadap lengan bawah (radian, searah jarum jam). Dianimasikan.
@export var pose_angle: float = PI:
	set(v):
		pose_angle = v
		_refresh()

var _base_angle: float = 0.0
## Sudut mutlak yang sudah dibulatkan 15° (dipakai jejak tebasan untuk ujung bilah).
var quant_angle: float = 0.0
## Panjang dari titik genggam ke ujung bilah (piksel).
var tip_length: float = 13.0


func _ready() -> void:
	region_enabled = true
	offset = Vector2.ZERO
	rotation = 0.0
	_refresh()


func set_base_angle(a: float) -> void:
	_base_angle = a
	_refresh()


func _refresh() -> void:
	var idx: int = posmod(roundi(rad_to_deg(_base_angle + pose_angle) / STEP_DEG), N_ANGLES)
	quant_angle = deg_to_rad(float(idx) * STEP_DEG)
	region_rect = Rect2(float(idx) * CELL, 0.0, CELL, CELL)


## Ujung bilah di koordinat induk (dipakai jejak tebasan).
func tip_global() -> Vector2:
	return global_position + Vector2(sin(quant_angle), -cos(quant_angle)) * tip_length
