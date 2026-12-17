@tool
extends RefCounted
## Bentuk 3D item `hair_ponytail`: kuncir kuda tinggi.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")
const HairCommon = preload("res://tools/v2_items/shapes/hair_common.gd")

static func build(mb: V2ItemMesh) -> void:
	HairCommon.build_shell(mb, "ponytail")
	# 5. HIGH PONYTAIL (tarikan ke belakang, ikat kecil TRIM_SH, ekor jatuh di belakang |x|<=3.5, + helai bingkai pipi!)
	mb.add_tapered_strand(Vector3(-2.5, 37.8,  2.8), Vector3(-0.3, 37.2, -4.8), Vector2(1.75, 1.10), Vector3(-0.5, 1.1, 0.0), 1, 1.0, 0, 0.0, 0, 0.45)
	mb.add_tapered_strand(Vector3( 0.0, 38.0,  2.8), Vector3( 0.0, 37.2, -4.8), Vector2(1.85, 1.10), Vector3( 0.0, 1.2, 0.0), 1, 1.0, 0, 0.0, 0, 0.45)
	mb.add_tapered_strand(Vector3( 2.5, 37.8,  2.8), Vector3( 0.3, 37.2, -4.8), Vector2(1.75, 1.10), Vector3( 0.5, 1.1, 0.0), 1, 1.0, 0, 0.0, 0, 0.45)
	# Poni samping bersih & 2 helai pembingkai wajah imut
	mb.add_tapered_strand(Vector3(-1.4, 38.4,  2.4), Vector3(-3.4, 34.8,  4.6), Vector2(1.65, 1.00), Vector3(-0.3, 0.2, 0.5), 1, 1.0, 0, 0.0, 0, 0.28)
	mb.add_tapered_strand(Vector3( 1.2, 38.4,  2.4), Vector3( 3.2, 34.8,  4.6), Vector2(1.65, 1.00), Vector3( 0.3, 0.2, 0.5), 1, 1.0, 0, 0.0, 0, 0.28)
	mb.add_tapered_strand(Vector3(-4.9, 35.2,  1.2), Vector3(-5.0, 30.6,  1.0), Vector2(1.10, 0.95), Vector3(-0.2, 0.0, 0.0), 1, 1.0, 0, 0.0, 0, 0.28)
	mb.add_tapered_strand(Vector3( 4.9, 35.2,  1.2), Vector3( 5.0, 30.6,  1.0), Vector2(1.10, 0.95), Vector3( 0.2, 0.0, 0.0), 1, 1.0, 0, 0.0, 0, 0.28)
	# Ikat rambut kecil (mat=2 -> TRIM_SH, bukan titik kuning raksasa!)
	mb.cur_sid = mb.alloc_sid()
	mb.add_sphere(Vector3(0.0, 37.0, -5.0), Vector3(0.95, 0.75, 0.80), 1, 1.0, 0, 0.0, 2, 10, 6)
	# Ekor jatuh anggun di belakang (tidak mencuat ke samping seperti bendera!)
	mb.add_tapered_strand(Vector3( 0.3, 36.8, -5.4), Vector3( 1.2, 26.5, -6.2), Vector2(2.2, 1.8), Vector3( 0.6, 1.4,-2.0), 1, 0.70, 0, 0.30, 0, 0.16)
	mb.add_tapered_strand(Vector3(-0.4, 36.4, -5.4), Vector3(-0.8, 28.0, -6.6), Vector2(1.5, 1.3), Vector3(-0.4, 1.0,-1.8), 1, 0.70, 0, 0.30, 0, 0.16)
