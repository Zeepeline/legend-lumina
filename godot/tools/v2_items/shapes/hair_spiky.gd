@tool
extends RefCounted
## Bentuk 3D item `hair_spiky`: rambut duri ala pahlawan.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")
const HairCommon = preload("res://tools/v2_items/shapes/hair_common.gd")

static func build(mb: V2ItemMesh) -> void:
	HairCommon.build_shell(mb, "spiky")
	# 1. SPIKY HERO (5 duri kipas menyapu ke belakang — nol telinga kelinci! + 4 poni asimetris)
	mb.add_tapered_strand(Vector3( 0.0, 38.6, -1.0), Vector3( 0.4, 39.8, -5.6), Vector2(1.75, 1.35), Vector3( 0.1, 0.4,-0.3), 1, 1.0, 0, 0.0, 0, 0.08)
	mb.add_tapered_strand(Vector3(-1.4, 38.4, -1.0), Vector3(-3.0, 38.6, -5.0), Vector2(1.70, 1.30), Vector3(-0.3, 0.3,-0.2), 1, 1.0, 0, 0.0, 0, 0.08)
	mb.add_tapered_strand(Vector3( 1.4, 38.4, -1.0), Vector3( 3.0, 38.6, -5.0), Vector2(1.70, 1.30), Vector3( 0.3, 0.3,-0.2), 1, 1.0, 0, 0.0, 0, 0.08)
	mb.add_tapered_strand(Vector3(-3.2, 37.2, -1.2), Vector3(-5.6, 36.8, -4.0), Vector2(1.65, 1.25), Vector3(-0.3, 0.1,-0.2), 1, 1.0, 0, 0.0, 0, 0.08)
	mb.add_tapered_strand(Vector3( 3.2, 37.2, -1.2), Vector3( 5.6, 36.8, -4.0), Vector2(1.65, 1.25), Vector3( 0.3, 0.1,-0.2), 1, 1.0, 0, 0.0, 0, 0.08)
	# 4 poni asimetris tumbuh dari mahkota (celah mata bersih y>=34.6, 1 aksen di x=-1.2)
	mb.add_tapered_strand(Vector3(-3.0, 38.6,  2.2), Vector3(-3.8, 34.8,  4.6), Vector2(1.70, 1.05), Vector3(-0.2, 0.2, 0.6), 1, 1.0, 0, 0.0, 0, 0.12)
	mb.add_tapered_strand(Vector3(-1.0, 38.7,  2.4), Vector3(-1.2, 34.4,  5.2), Vector2(1.70, 1.05), Vector3(-0.1, 0.2, 0.6), 1, 1.0, 0, 0.0, 0, 0.12)
	mb.add_tapered_strand(Vector3( 1.2, 38.7,  2.4), Vector3( 1.4, 34.8,  5.1), Vector2(1.70, 1.05), Vector3( 0.1, 0.2, 0.6), 1, 1.0, 0, 0.0, 0, 0.12)
	mb.add_tapered_strand(Vector3( 3.0, 38.5,  2.2), Vector3( 3.8, 35.0,  4.5), Vector2(1.65, 1.05), Vector3( 0.2, 0.2, 0.5), 1, 1.0, 0, 0.0, 0, 0.12)
	# Rumpun pelipis & cambang
	mb.add_tapered_strand(Vector3(-5.0, 36.4,  0.8), Vector3(-5.2, 31.4,  0.4), Vector2(1.25, 1.00), Vector3(-0.2,-0.1, 0.0), 1, 1.0, 0, 0.0, 0, 0.18)
	mb.add_tapered_strand(Vector3( 5.0, 36.4,  0.8), Vector3( 5.2, 31.4,  0.4), Vector2(1.25, 1.00), Vector3( 0.2,-0.1, 0.0), 1, 1.0, 0, 0.0, 0, 0.18)
	# 3 duri tengkuk rapi (berakhir di z=-5.4, tidak mencuat panjang ke belakang!)
	mb.add_tapered_strand(Vector3(-2.4, 32.8, -4.0), Vector3(-3.6, 29.4, -5.4), Vector2(1.65, 1.25), Vector3(-0.2,-0.1,-0.2), 1, 1.0, 0, 0.0, 0, 0.12)
	mb.add_tapered_strand(Vector3( 2.4, 32.8, -4.0), Vector3( 3.6, 29.4, -5.4), Vector2(1.65, 1.25), Vector3( 0.2,-0.1,-0.2), 1, 1.0, 0, 0.0, 0, 0.12)
	mb.add_tapered_strand(Vector3( 0.0, 32.6, -4.4), Vector3( 0.0, 29.0, -5.5), Vector2(1.85, 1.25), Vector3( 0.0,-0.1,-0.2), 1, 1.0, 0, 0.0, 0, 0.12)
