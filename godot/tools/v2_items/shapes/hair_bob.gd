@tool
extends RefCounted
## Bentuk 3D item `hair_bob`: bob manis dengan poni tumpul.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")
const HairCommon = preload("res://tools/v2_items/shapes/hair_common.gd")

static func build(mb: V2ItemMesh) -> void:
	HairCommon.build_shell(mb, "bob")
	# 2. BOB MANIS (loft belakang U bulat dengan tuck-in bawah, 5 poni tumpul, sisi A-line melengkung masuk!)
	mb.cur_sid = mb.alloc_sid()
	var segs: int = 18
	var rings: Array = []
	for sp_var: Variant in [[28.8, 5.0, 2.35], [30.6, 5.75, 3.0], [34.0, 5.85, 3.3], [37.6, 5.0, 2.6]]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2])
		var pts: Array = []
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			pts.append(Vector3(rx * sin(th), y, -1.6 + rz * cos(th)))
		rings.append({"pts": pts, "b0": 1, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": 0})
	mb.add_loft(rings, segs, 0, true, true)
	# Fringe 5 rumpun tumpul (tip_min=0.30, tengah sedikit lebih tinggi agar mata terbuka manis, ujung luar merapat ke helai samping!)
	var bx: Array[float] = [-4.05, -1.8, 0.0, 1.8, 4.05]
	var by: Array[float] = [34.0, 34.6, 35.0, 34.6, 34.0]
	var bz: Array[float] = [4.2, 5.0, 5.1, 5.0, 4.2]
	for bi: int in range(5):
		mb.add_tapered_strand(Vector3(bx[bi] * 0.78, 38.6, 2.2), Vector3(bx[bi], by[bi], bz[bi]), Vector2(1.65, 1.15), Vector3(0.0, 0.2, 0.6), 1, 1.0, 0, 0.0, 0, 0.30)
	# Sisi A-line melengkung ke dalam (tuck-in), dirapatkan ke loft belakang & pelipis agar nol lubang transparan 1px saat idle/walk/run!
	mb.add_tapered_strand(Vector3(-4.75, 35.6, 0.35), Vector3(-4.80, 28.2, 0.65), Vector2(1.90, 1.90), Vector3(-0.55, 0.0, 0.20), 1, 1.0, 0, 0.0, 0, 0.30)
	mb.add_tapered_strand(Vector3( 4.75, 35.6, 0.35), Vector3( 4.80, 28.2, 0.65), Vector2(1.90, 1.90), Vector3( 0.55, 0.0, 0.20), 1, 1.0, 0, 0.0, 0, 0.30)
