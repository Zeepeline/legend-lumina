@tool
extends RefCounted
## Bentuk 3D item `hair_long`: rambut panjang mengalir ala penyihir.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")
const HairCommon = preload("res://tools/v2_items/shapes/hair_common.gd")

static func build(mb: V2ItemMesh) -> void:
	HairCommon.build_shell(mb, "long")
	# 4. FLOWING MAGE LONG HAIR (mahkota bulat tanpa tenda, curtain bangs ∩, ujung bawah W berhelai!)
	mb.add_tapered_strand(Vector3(-0.4, 38.6,  2.4), Vector3(-2.6, 35.2,  4.8), Vector2(1.65, 1.05), Vector3(-0.4, 0.2, 0.6), 1, 1.0, 0, 0.0, 0, 0.30)
	mb.add_tapered_strand(Vector3( 0.4, 38.6,  2.4), Vector3( 2.6, 35.2,  4.8), Vector2(1.65, 1.05), Vector3( 0.4, 0.2, 0.6), 1, 1.0, 0, 0.0, 0, 0.30)
	mb.add_tapered_strand(Vector3(-1.6, 38.4,  2.2), Vector3(-4.4, 33.8,  4.0), Vector2(1.65, 1.05), Vector3(-0.4, 0.1, 0.5), 1, 1.0, 0, 0.0, 0, 0.28)
	mb.add_tapered_strand(Vector3( 1.6, 38.4,  2.2), Vector3( 4.4, 33.8,  4.0), Vector2(1.65, 1.05), Vector3( 0.4, 0.1, 0.5), 1, 1.0, 0, 0.0, 0, 0.28)
	# Side locks di belakang pipi
	mb.add_tapered_strand(Vector3(-5.0, 35.4, -0.6), Vector3(-5.1, 24.4, -0.2), Vector2(1.60, 1.30), Vector3(-0.5,-0.2, 0.0), 1, 1.0, 0, 0.0, 0, 0.28)
	mb.add_tapered_strand(Vector3( 5.0, 35.4, -0.6), Vector3( 5.1, 24.4, -0.2), Vector2(1.60, 1.30), Vector3( 0.5,-0.2, 0.0), 1, 1.0, 0, 0.0, 0, 0.28)
	# Massa belakang bulat dari y=37.6 ke bahu (tanpa tenda puncak!)
	# Samakan strand-ID dengan cangkang kepala (PART_SID_BASE + 1) agar tidak muncul bercak SH 2x2 berkedip di N(4).
	mb.cur_sid = V2ItemMesh.PART_SID_BASE + 1
	var segs: int = 18
	var specs: Array = [
		[20.8, 5.2, 1.4, -4.6, 0.25],
		[25.6, 5.7, 1.8, -4.8, 0.55],
		[31.8, 5.5, 2.0, -4.6, 0.85],
		[37.6, 4.8, 2.1, -3.4, 1.00],
	]
	var rings: Array = []
	for sp_var: Variant in specs:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2])
		var zc: float = float(sp[3]); var wh: float = float(sp[4])
		var pts: Array = []
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			pts.append(Vector3(rx * sin(th), y, zc + rz * cos(th)))
		rings.append({"pts": pts, "b0": 0, "w0": 1.0 - wh, "b1": 1, "w1": wh, "mat": 0})
	mb.add_loft(rings, segs, 0, true, true)
	# 3 helai ujung bawah membentuk W (memecah massa belakang dengan crease strand-ID!)
	mb.add_tapered_strand(Vector3(-3.4, 29.0, -4.5), Vector3(-4.2, 19.0, -4.8), Vector2(2.1, 1.5), Vector3(-0.4,-0.3,-0.2), 0, 0.70, 1, 0.30, 0, 0.24)
	mb.add_tapered_strand(Vector3( 0.0, 29.5, -4.8), Vector3( 0.0, 20.6, -5.0), Vector2(2.3, 1.5), Vector3( 0.0,-0.2,-0.2), 0, 0.70, 1, 0.30, 0, 0.26)
	mb.add_tapered_strand(Vector3( 3.4, 29.0, -4.5), Vector3( 4.2, 19.4, -4.8), Vector2(2.1, 1.5), Vector3( 0.4,-0.3,-0.2), 0, 0.70, 1, 0.30, 0, 0.24)
