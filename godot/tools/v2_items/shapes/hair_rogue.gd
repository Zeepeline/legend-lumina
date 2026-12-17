@tool
extends RefCounted
## Bentuk 3D item `hair_rogue`: rambut acak dengan bandana.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")
const HairCommon = preload("res://tools/v2_items/shapes/hair_common.gd")

static func build(mb: V2ItemMesh) -> void:
	HairCommon.build_shell(mb, "rogue")
	# 6. MESSY ROGUE + BANDANA (4 jumput acak atas, 3 poni bawah pita, 2 tali bandana sejajar ke 1 sisi — nol huruf X!)
	mb.add_tapered_strand(Vector3( 0.0, 37.6,  0.4), Vector3(-0.6, 39.4, -3.4), Vector2(1.85, 1.30), Vector3(-0.2, 0.4,-0.2), 1, 1.0, 0, 0.0, 0, 0.10)
	mb.add_tapered_strand(Vector3(-2.0, 37.4,  0.0), Vector3(-3.2, 38.4, -3.0), Vector2(1.70, 1.25), Vector3(-0.3, 0.3,-0.2), 1, 1.0, 0, 0.0, 0, 0.10)
	mb.add_tapered_strand(Vector3( 2.0, 37.4,  0.0), Vector3( 3.2, 38.4, -3.0), Vector2(1.70, 1.25), Vector3( 0.3, 0.3,-0.2), 1, 1.0, 0, 0.0, 0, 0.10)
	mb.add_tapered_strand(Vector3( 0.4, 37.6, -1.6), Vector3( 1.6, 38.6, -4.8), Vector2(1.65, 1.25), Vector3( 0.2, 0.3,-0.2), 1, 1.0, 0, 0.0, 0, 0.10)
	# 3 poni pendek bergerigi di bawah pita bandana (bebas mata!)
	mb.add_tapered_strand(Vector3(-3.0, 35.8,  4.0), Vector3(-3.8, 34.4,  4.8), Vector2(1.55, 0.95), Vector3(-0.2, 0.1, 0.3), 1, 1.0, 0, 0.0, 0, 0.12)
	mb.add_tapered_strand(Vector3( 0.0, 35.8,  4.4), Vector3(-0.4, 34.8,  5.2), Vector2(1.60, 0.95), Vector3(-0.1, 0.1, 0.3), 1, 1.0, 0, 0.0, 0, 0.12)
	mb.add_tapered_strand(Vector3( 2.8, 35.8,  4.0), Vector3( 3.8, 34.6,  4.7), Vector2(1.55, 0.95), Vector3( 0.2, 0.1, 0.3), 1, 1.0, 0, 0.0, 0, 0.12)
	# 3 ujung tengkuk acak (z=-5.4)
	mb.add_tapered_strand(Vector3(-2.4, 32.8, -4.0), Vector3(-3.6, 29.4, -5.4), Vector2(1.60, 1.20), Vector3(-0.2,-0.1,-0.2), 1, 1.0, 0, 0.0, 0, 0.12)
	mb.add_tapered_strand(Vector3( 0.0, 32.6, -4.4), Vector3( 0.2, 29.2, -5.4), Vector2(1.75, 1.20), Vector3( 0.0,-0.1,-0.2), 1, 1.0, 0, 0.0, 0, 0.12)
	mb.add_tapered_strand(Vector3( 2.4, 32.8, -4.0), Vector3( 3.6, 29.6, -5.4), Vector2(1.60, 1.20), Vector3( 0.2,-0.1,-0.2), 1, 1.0, 0, 0.0, 0, 0.12)
	# Simpul kecil & 2 tali bandana SEJAJAR ke satu sisi (kanan) — nol huruf X!
	mb.cur_sid = mb.alloc_sid()
	mb.add_sphere(Vector3(2.4, 35.8, -4.8), Vector3(0.85, 0.70, 0.75), 1, 1.0, 0, 0.0, 2, 8, 6)
	mb.add_tapered_strand(Vector3(2.6, 35.6, -5.0), Vector3(4.2, 30.8, -6.4), Vector2(1.05, 0.70), Vector3(0.4, 0.1,-0.4), 1, 0.85, 0, 0.15, 1, 0.18)
	mb.add_tapered_strand(Vector3(2.0, 35.2, -5.0), Vector3(3.2, 31.6, -6.0), Vector2(0.95, 0.65), Vector3(0.3, 0.1,-0.4), 1, 0.85, 0, 0.15, 2, 0.18)
