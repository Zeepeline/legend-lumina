@tool
extends RefCounted
## Bentuk 3D item `hair_elder`: rambut tetua/sepuh berwibawa tersisir rapi ke belakang
## dengan belahan dahi lembut di depan dan sanggul/gelung kecil di tengkuk bawah (tanpa bando emas).
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")
const HairCommon = preload("res://tools/v2_items/shapes/hair_common.gd")

static func build(mb: V2ItemMesh) -> void:
	# Cangkang dasar rapi (mahkota 0.85, tanpa bando emas remaja, 100% kepala bone 1)
	HairCommon.build_shell(mb, "short")

	# 1. Belahan dahi lembut simetris (S / SW / SE) — melengkung elegan membuka wajah & mata
	mb.add_tapered_strand(Vector3(-0.6, 38.0,  2.7), Vector3(-4.4, 34.4,  3.6), Vector2(1.55, 1.05), Vector3(-0.45, 0.25, 0.50), 1, 1.0, 0, 0.0, 0, 0.32)
	mb.add_tapered_strand(Vector3( 0.6, 38.0,  2.7), Vector3( 4.4, 34.4,  3.6), Vector2(1.55, 1.05), Vector3( 0.45, 0.25, 0.50), 1, 1.0, 0, 0.0, 0, 0.32)

	# 2. Sisiran samping rapi menyapu ke belakang menuju sanggul tengkuk (W / E / SW / SE / NW / NE)
	mb.add_tapered_strand(Vector3(-3.9, 36.4,  2.0), Vector3(-2.0, 31.8, -4.4), Vector2(1.50, 1.05), Vector3(-1.10, 0.30, -0.35), 1, 1.0, 0, 0.0, 0, 0.42)
	mb.add_tapered_strand(Vector3( 3.9, 36.4,  2.0), Vector3( 2.0, 31.8, -4.4), Vector2(1.50, 1.05), Vector3( 1.10, 0.30, -0.35), 1, 1.0, 0, 0.0, 0, 0.42)
	mb.add_tapered_strand(Vector3(-4.5, 34.4,  1.4), Vector3(-2.4, 30.4, -4.0), Vector2(1.25, 0.95), Vector3(-0.65, -0.15, -0.10), 1, 1.0, 0, 0.0, 0, 0.40)
	mb.add_tapered_strand(Vector3( 4.5, 34.4,  1.4), Vector3( 2.4, 30.4, -4.0), Vector2(1.25, 0.95), Vector3( 0.65, -0.15, -0.10), 1, 1.0, 0, 0.0, 0, 0.40)

	# 3. Tengkuk belakang halus menyatu dengan cangkang kepala (strand-ID sama = PART_SID_BASE + 1, nol bercak berkedip!)
	mb.cur_sid = V2ItemMesh.PART_SID_BASE + 1
	var n_segs: int = 16
	var n_rings: Array = []
	for sp_var: Variant in [[30.2, 3.6, 1.9], [32.8, 4.5, 2.3], [36.0, 4.9, 2.5]]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2])
		var pts: Array = []
		for si: int in range(n_segs):
			var th: float = (float(si) / float(n_segs)) * TAU
			pts.append(Vector3(rx * sin(th), y, -2.5 + rz * cos(th)))
		n_rings.append({"pts": pts, "b0": 1, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": 0})
	mb.add_loft(n_rings, n_segs, 0, true, true)

	# 4. Sanggul/gelung kecil rapi di tengkuk bawah (N / NW / NE / W / E)
	# Samakan strand-ID dengan cangkang/tengkuk agar 0 bercak SH berkedip di N(4), tetap bersiluet sanggul tegas!
	mb.cur_sid = V2ItemMesh.PART_SID_BASE + 1
	mb.add_sphere(Vector3(0.0, 30.2, -6.3), Vector3(2.85, 2.25, 2.25), 1, 1.0, 0, 0.0, 0, 14, 8)

