@tool
extends RefCounted
## Bentuk 3D item `hair_woodsman`: rambut pria rimbawan/pandai besi bertekstur alami
## dengan poni agak acak di dahi, jambang/helai pelipis tegas, dan ujung tengkuk berlapis.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")
const HairCommon = preload("res://tools/v2_items/shapes/hair_common.gd")

static func build(mb: V2ItemMesh) -> void:
	HairCommon.build_shell(mb, "short")

	# 1. Poni agak acak / alami di dahi (4 helai bervariasi, bebas menutup mata & bebas clipping y==0)
	mb.add_tapered_strand(Vector3(-3.1, 37.3,  2.9), Vector3(-4.0, 34.6,  4.4), Vector2(1.55, 1.00), Vector3(-0.20, 0.10, 0.35), 1, 1.0, 0, 0.0, 0, 0.24)
	mb.add_tapered_strand(Vector3(-1.3, 37.6,  3.1), Vector3(-0.9, 34.4,  5.0), Vector2(1.65, 1.05), Vector3( 0.10, 0.15, 0.45), 1, 1.0, 0, 0.0, 0, 0.22)
	mb.add_tapered_strand(Vector3( 1.2, 37.6,  3.1), Vector3( 1.9, 34.8,  4.8), Vector2(1.60, 1.05), Vector3( 0.20, 0.15, 0.40), 1, 1.0, 0, 0.0, 0, 0.24)
	mb.add_tapered_strand(Vector3( 3.1, 37.3,  2.8), Vector3( 4.0, 34.8,  4.2), Vector2(1.55, 1.00), Vector3( 0.20, 0.10, 0.35), 1, 1.0, 0, 0.0, 0, 0.24)

	# 2. Tekstur puncak kepala rimbawan (profil rendah agar aman y >= 1 di semua klip)
	mb.add_tapered_strand(Vector3(-1.8, 37.6,  1.6), Vector3( 1.6, 38.0, -2.4), Vector2(1.80, 1.10), Vector3( 0.20, 0.30, 0.00), 1, 1.0, 0, 0.0, 0, 0.30)
	mb.add_tapered_strand(Vector3( 2.0, 37.5,  1.5), Vector3( 3.8, 36.8, -2.6), Vector2(1.60, 1.05), Vector3( 0.25, 0.20, 0.00), 1, 1.0, 0, 0.0, 0, 0.30)

	# 3. Jambang / helai pelipis rimbawan & penutup belakang telinga
	mb.add_tapered_strand(Vector3(-4.6, 35.3,  1.4), Vector3(-4.8, 30.8,  1.3), Vector2(1.35, 1.05), Vector3(-0.15, 0.00, 0.05), 1, 1.0, 0, 0.0, 0, 0.28)
	mb.add_tapered_strand(Vector3( 4.6, 35.3,  1.4), Vector3( 4.8, 30.8,  1.3), Vector2(1.35, 1.05), Vector3( 0.15, 0.00, 0.05), 1, 1.0, 0, 0.0, 0, 0.28)
	mb.add_tapered_strand(Vector3(-4.5, 34.4, -1.7), Vector3(-4.4, 30.0, -2.7), Vector2(1.35, 1.10), Vector3(-0.15, -0.10, -0.10), 1, 1.0, 0, 0.0, 0, 0.26)
	mb.add_tapered_strand(Vector3( 4.5, 34.4, -1.7), Vector3( 4.4, 30.0, -2.7), Vector2(1.35, 1.10), Vector3( 0.15, -0.10, -0.10), 1, 1.0, 0, 0.0, 0, 0.26)

	# 4. Loft tengkuk menyatu dengan cangkang kepala (strand-ID sama = PART_SID_BASE + 1, nol bercak!)
	mb.cur_sid = V2ItemMesh.PART_SID_BASE + 1
	var n_segs: int = 14
	var n_rings: Array = []
	for sp_var: Variant in [[29.8, 3.8, 2.0], [32.2, 4.6, 2.4], [35.6, 5.0, 2.5]]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2])
		var pts: Array = []
		for si: int in range(n_segs):
			var th: float = (float(si) / float(n_segs)) * TAU
			pts.append(Vector3(rx * sin(th), y, -2.6 + rz * cos(th)))
		n_rings.append({"pts": pts, "b0": 1, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": 0})
	mb.add_loft(n_rings, n_segs, 0, true, true)

	# 5. Tiga ujung tengkuk bertekstur alami di belakang
	mb.add_tapered_strand(Vector3(-2.3, 31.6, -4.0), Vector3(-3.0, 27.9, -5.3), Vector2(1.60, 1.15), Vector3(-0.20, -0.10, -0.20), 1, 1.0, 0, 0.0, 0, 0.22)
	mb.add_tapered_strand(Vector3( 0.0, 31.4, -4.3), Vector3( 0.2, 27.7, -5.5), Vector2(1.75, 1.20), Vector3( 0.00, -0.10, -0.20), 1, 1.0, 0, 0.0, 0, 0.22)
	mb.add_tapered_strand(Vector3( 2.3, 31.6, -4.0), Vector3( 3.0, 28.1, -5.3), Vector2(1.60, 1.15), Vector3( 0.20, -0.10, -0.20), 1, 1.0, 0, 0.0, 0, 0.22)

