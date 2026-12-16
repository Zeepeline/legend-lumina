extends RefCounted
## Satu jam mengatur pose, lintasan dan benturan untuk satu klip utuh.
const RULES = preload("res://core/kombo.json")
const TRACKS = preload("res://assets/rig_3d_v2/v3_jurus/lintasan.json")
var selesai: bool = false
var pamungkas: bool
var klip: String
var _data: Dictionary
var _jalur: Array
var _potongan: bool
var radius: float = 0.0
var _jumlah: int = 0
var _posisi: float = 0.0
var _jam: float = 0.0
var _mulai: int = -1
var _asal: Vector3 = Vector3.ZERO
var _dari_jeda: bool = false


func _init(slot: int, id: StringName, arah: int, gaya: StringName, sambung: bool = false) -> void:
	pamungkas = slot == ComboDatabase.FINISHER_SLOT
	var pam_dict: Dictionary = RULES.data.pamungkas as Dictionary
	var dasar_dict: Dictionary = RULES.data.dasar as Dictionary
	var safe_id: String = String(id)
	if pamungkas:
		if not pam_dict.has(safe_id):
			safe_id = String(ComboDatabase.DEFAULT_FINISHER)
		_data = pam_dict[safe_id] as Dictionary
		radius = ComboDatabase.area_radius(StringName(safe_id))
	else:
		var safe_gaya: String = String(gaya)
		if not dasar_dict.has(safe_gaya):
			safe_gaya = String(ComboDatabase.DEFAULT_BASIC)
		var steps: Array = dasar_dict[safe_gaya] as Array
		var safe_slot: int = clampi(slot, 0, maxi(0, steps.size() - 1))
		_data = steps[safe_slot] as Dictionary
	klip = safe_id if pamungkas else String(_data.get("klip", ""))
	if _data.has("mulai"):
		# Ketiga ketukan V3.1 meneruskan satu lintasan yang sama.
		_mulai = int(_data.mulai)
		_jumlah = int(_data.lanjut)
		_jalur = ComboDatabase.V31_TRACKS.data[klip][arah]
		_dari_jeda = _mulai > 0 and not sambung
		_asal = ComboDatabase.v31_root(_jalur, _mulai - 1 if _dari_jeda else _mulai)
		return
	if _data.has("waktu"):
		_potongan = true
		_jumlah = _data.pose.size()
		return
	_jalur = TRACKS.data[klip][arah]
	# Langkah Lumina dan gaya klasik membagi satu atlas menjadi ketukan terpisah.
	_potongan = _data.has("pose")
	_jumlah = _data.pose.size() if _potongan else _jalur.size()


# Waktu kumulatif mencakup tahan kontak dan jeda sebelum ayunan.
static func fase(waktu: Array, jam: float) -> float:
	var i := clampi(waktu.bsearch(jam, false) - 1, 0, waktu.size() - 2)
	return i + inverse_lerp(float(waktu[i]), float(waktu[i + 1]), jam)


func majukan(ms: float) -> void:
	_jam += ms
	if _data.has("waktu"):
		_posisi = fase(_data.waktu, _jam)
	else:
		_posisi += ms / float(_data.ms)
	selesai = _posisi >= _jumlah


func bingkai() -> int:
	var i: int = mini(int(_posisi), _jumlah - 1)
	if _mulai >= 0:
		return _mulai + i
	return int(_data.pose[i]) if _potongan else i


func akar_atlas() -> Vector3:
	if _data.has("waktu"):
		return Vector3.ZERO
	if _mulai >= 0:
		return ComboDatabase.v31_root(_jalur, bingkai())
	var xyz: Array = _jalur[bingkai()]
	return Vector3(xyz[0], xyz[1], xyz[2])


func _titik(i: int, arah: Vector2) -> Vector3:
	if not _potongan:
		var xyz: Array = _jalur[i]
		return Vector3(xyz[0], xyz[1], xyz[2])
	var lantai: Vector2 = arah * float(_data.maju[i])
	var tinggi: float = float(_data.tinggi[i]) if _data.has("tinggi") else 0.0
	return Vector3(lantai.x, lantai.y, tinggi)


# Tangen monoton menjaga telapak tetap menapak saat berhenti atau berbalik.
static func _tangen(a: Vector3, b: Vector3) -> Vector3:
	var t := Vector3.ZERO
	for axis: int in 3:
		if a[axis] * b[axis] > 0.0:
			t[axis] = 2.0 * a[axis] * b[axis] / (a[axis] + b[axis])
	return t


static func lintasan(a: Vector3, b: Vector3, c: Vector3, d: Vector3, u: float) -> Vector3:
	var t: float = clampf(u, 0.0, 1.0)
	var delta: Vector3 = c - b
	return (b + delta * (t * t * (3.0 - 2.0 * t))
			+ t * (1.0 - t) * ((1.0 - t) * _tangen(b - a, delta) - t * _tangen(delta, d - c)))


static func posisi_v31(track: Array, frame: float) -> Vector3:
	var last: int = track.size() - 1
	var i: int = clampi(int(frame), 0, last)
	return lintasan(ComboDatabase.v31_root(track, maxi(0, i - 1)),
			ComboDatabase.v31_root(track, i), ComboDatabase.v31_root(track, mini(i + 1, last)),
			ComboDatabase.v31_root(track, mini(i + 2, last)), frame - i)


func posisi(arah: Vector2, sambung: bool = false) -> Vector3:
	if _mulai >= 0:
		# Tanpa masukan berikutnya berhenti di pose terakhir ketukan ini.
		var batas: int = _jumlah if sambung else _jumlah - 1
		var fase: float = minf(_posisi, batas)
		if _dari_jeda and fase < 1.0:
			# Susul jarak dari ketukan lalu tanpa memindahkan badan seketika.
			fase -= (1.0 - fase) * (1.0 - fase)
		var titik: Vector3 = posisi_v31(_jalur, _mulai + fase)
		return Vector3(titik.x - _asal.x, titik.y - _asal.y, titik.z)
	var i: int = mini(int(_posisi), _jumlah - 1)
	return lintasan(_titik(maxi(0, i - 1), arah), _titik(i, arah),
			_titik(mini(i + 1, _jumlah - 1), arah), _titik(mini(i + 2, _jumlah - 1), arah), _posisi - i)


func kena() -> bool:
	return _posisi >= float(_data.kena)


func lewat_kena() -> bool:
	return _posisi >= float(_data.kena) + 3.0


func bisa_lanjut() -> bool:
	return not pamungkas and _posisi >= float(_data.lanjut)


func sisa_ms() -> float:
	if _data.has("waktu"):
		return maxf(0.0, _jam - float(_data.waktu[int(_data.lanjut)]))
	return maxf(0.0, _posisi - _jumlah) * float(_data.ms) if _mulai >= 0 else 0.0
