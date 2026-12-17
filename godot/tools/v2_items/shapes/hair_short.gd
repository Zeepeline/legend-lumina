@tool
extends RefCounted
## Bentuk 3D item `hair_short`: rambut pendek disisir ala ksatria.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")
const HairCommon = preload("res://tools/v2_items/shapes/hair_common.gd")

static func build(mb: V2ItemMesh) -> void:
	HairCommon.build_shell(mb, "short")
	# 3. SWEPT KNIGHT (mahkota ramping 0.85, telinga terbuka, 1 quiff bersih + 1 helai jatuh kiri + tengkuk meruncing!)
	mb.add_tapered_strand(Vector3(-3.2, 37.4,  3.0), Vector3( 2.6, 39.2,  0.4), Vector2(2.15, 1.35), Vector3( 0.3, 0.5, 0.6), 1, 1.0, 0, 0.0, 0, 0.20)
	mb.add_tapered_strand(Vector3(-2.6, 37.6,  3.2), Vector3(-2.8, 35.0,  4.8), Vector2(1.60, 1.00), Vector3(-0.1, 0.1, 0.4), 1, 1.0, 0, 0.0, 0, 0.18)
	mb.add_tapered_strand(Vector3( 3.2, 37.8,  2.4), Vector3( 4.8, 37.0, -2.0), Vector2(1.65, 1.15), Vector3( 0.3, 0.2, 0.1), 1, 1.0, 0, 0.0, 0, 0.22)
	mb.add_tapered_strand(Vector3( 2.2, 38.0,  2.0), Vector3( 4.2, 37.4, -2.6), Vector2(1.60, 1.15), Vector3( 0.2, 0.2, 0.0), 1, 1.0, 0, 0.0, 0, 0.22)
	# Cambang tipis depan telinga
	mb.add_tapered_strand(Vector3(-4.7, 35.0,  1.2), Vector3(-4.8, 31.8,  1.2), Vector2(1.05, 0.85), Vector3( 0.0, 0.0, 0.0), 1, 1.0, 0, 0.0, 0, 0.20)
	mb.add_tapered_strand(Vector3( 4.7, 35.0,  1.2), Vector3( 4.8, 31.8,  1.2), Vector2(1.05, 0.85), Vector3( 0.0, 0.0, 0.0), 1, 1.0, 0, 0.0, 0, 0.20)
	# Loft tengkuk meruncing alami
	mb.cur_sid = mb.alloc_sid()
	var n_segs: int = 14
	var n_rings: Array = []
	for sp_var: Variant in [[30.6, 3.4, 1.8], [32.6, 4.2, 2.2], [36.0, 5.0, 2.5]]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2])
		var pts: Array = []
		for si: int in range(n_segs):
			var th: float = (float(si) / float(n_segs)) * TAU
			pts.append(Vector3(rx * sin(th), y, -2.6 + rz * cos(th)))
		n_rings.append({"pts": pts, "b0": 1, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": 0})
	mb.add_loft(n_rings, n_segs, 0, true, true)
	mb.add_tapered_strand(Vector3(-1.4, 31.8, -4.4), Vector3(-1.6, 29.6, -5.0), Vector2(1.45, 1.00), Vector3(0.0, 0.0,-0.1), 1, 1.0, 0, 0.0, 0, 0.14)
	mb.add_tapered_strand(Vector3( 1.4, 31.8, -4.4), Vector3( 1.6, 29.6, -5.0), Vector2(1.45, 1.00), Vector3(0.0, 0.0,-0.1), 1, 1.0, 0, 0.0, 0, 0.14)
