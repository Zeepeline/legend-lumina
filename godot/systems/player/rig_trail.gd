class_name RigTrail
extends Node2D
## Jejak tebasan (smear) senjata rig, gaya SLYNYRD Pixelblog 56: bulan sabit PUTIH PADAT tanpa garis tepi
## (shader siluet melewati piksel putih murni). Bagian terbaru paling lebar (dari dekat gagang sampai ujung),
## makin lama makin tipis ke arah ujung bilah, lalu hilang → frame tebas pertama paling tebal, berikutnya menipis.
## Digambar di PixelViewport (tetap berpiksel). Sampel hanya diambil di fase tebas.

const LIFE: float = 0.11
const MIN_SPEED: float = 2.5   # px per sampel: di bawah ini bilah dianggap diam (tidak meninggalkan jejak)
const COLOR: Color = Color(1.0, 1.0, 1.0, 1.0)
const INNER_NEW: float = 0.25   # sampel terbaru: jejak mulai 25 % panjang bilah dari gagang
const INNER_OLD: float = 0.85   # sampel tertua: hanya ujung bilah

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
		var fa: float = lerpf(INNER_NEW, INNER_OLD, clampf(float(a["age"]) / LIFE, 0.0, 1.0))
		var fb: float = lerpf(INNER_NEW, INNER_OLD, clampf(float(b["age"]) / LIFE, 0.0, 1.0))
		var a_in: Vector2 = (a["grip"] as Vector2).lerp(a["tip"] as Vector2, fa)
		var b_in: Vector2 = (b["grip"] as Vector2).lerp(b["tip"] as Vector2, fb)
		draw_colored_polygon(PackedVector2Array([a_in, a["tip"], b["tip"], b_in]), COLOR)
