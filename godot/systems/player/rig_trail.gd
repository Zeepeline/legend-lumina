class_name RigTrail
extends Node2D
## Jejak tebasan senjata rig: pita putih kebiruan antara gagang & ujung bilah dari beberapa sampel terakhir,
## digambar di PixelViewport (jadi tetap berpiksel, dan ikut diberi garis tepi oleh shader siluet).
## Sampel hanya diambil saat bilah bergerak cepat (sedang menebas); memudar dalam LIFE detik.

const LIFE: float = 0.07
const MIN_SPEED: float = 2.5   # px per sampel: di bawah ini bilah dianggap diam (tidak meninggalkan jejak)
const COLOR_HEAD: Color = Color(1.0, 1.0, 1.0, 0.95)
const COLOR_TAIL: Color = Color(0.78, 0.9, 1.0, 0.55)

var _samples: Array[Dictionary] = []   # {tip, grip, age}


func _ready() -> void:
	z_index = 5


## active = bilah sedang menebas (fase "tebas" animasi): ambil sampel; selain itu jejak hanya memudar.
## Dipanggil tiap frame fisika / tiap sub-pose di probe.
func push(wpn: RigWeapon, active: bool, dt: float) -> void:
	for smp: Dictionary in _samples:
		smp["age"] = float(smp["age"]) + dt
	_samples = _samples.filter(func(smp: Dictionary) -> bool: return float(smp["age"]) <= LIFE)
	if wpn == null or not active:
		queue_redraw()
		return
	var parent: Node2D = get_parent() as Node2D
	var tip: Vector2 = parent.to_local(wpn.tip_global())
	var grip: Vector2 = parent.to_local(wpn.global_position)
	if _samples.is_empty() or (tip - (_samples[-1]["tip"] as Vector2)).length() >= MIN_SPEED:
		_samples.append({"tip": tip, "grip": grip, "age": 0.0})
	queue_redraw()


func clear() -> void:
	_samples.clear()
	queue_redraw()


func _draw() -> void:
	if _samples.size() < 2:
		return
	for i: int in range(1, _samples.size()):
		var a: Dictionary = _samples[i - 1]
		var b: Dictionary = _samples[i]
		var k: float = float(i) / float(_samples.size() - 1)
		var col: Color = COLOR_TAIL.lerp(COLOR_HEAD, k)
		# hanya separuh luar bilah (dekat ujung) yang meninggalkan jejak
		var a_in: Vector2 = (a["grip"] as Vector2).lerp(a["tip"] as Vector2, 0.55)
		var b_in: Vector2 = (b["grip"] as Vector2).lerp(b["tip"] as Vector2, 0.55)
		draw_colored_polygon(PackedVector2Array([a_in, a["tip"], b["tip"], b_in]), col)
