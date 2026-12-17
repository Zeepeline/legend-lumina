@tool
extends RefCounted
## Bentuk 3D item `weapon_axe`: kapak di tangan kanan.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# PAKEM SENJATA V2 (GPT-6.2 Sol): genggam tepat di pusat telapak kanan (5.35, 12.15, 0.25),
	# sudut yaw keluar 4°-8° & elevasi natural agar 0 clipping pinggang/paha dan tidak mencuat kaku di S!
	var grip: Vector3 = Vector3(5.35, 12.15, 0.25)

	var rot: Basis = Basis(Vector3.UP, deg_to_rad(8.0)) * Basis(Vector3.RIGHT, deg_to_rad(24.0))
	mb.add_box(grip + rot * Vector3(0.0, 0.0, 3.6), Vector3(0.40, 0.40, 5.8), rot, 5, 1)
	mb.add_box(grip + rot * Vector3(0.0, 1.4, 7.8), Vector3(0.40, 2.20, 1.75), rot, 5, 0)
	mb.add_box(grip + rot * Vector3(0.0, 2.6, 8.1), Vector3(0.26, 0.98, 2.05), rot, 5, 0)
	mb.add_box(grip + rot * Vector3(0.0, -1.0, 7.8), Vector3(0.40, 1.00, 1.15), rot, 5, 0)
