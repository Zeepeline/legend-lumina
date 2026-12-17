@tool
extends RefCounted
## Bentuk 3D item `weapon_sword`: pedang di tangan kanan.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# PAKEM SENJATA V2 (GPT-6.2 Sol): genggam tepat di pusat telapak kanan (5.35, 12.15, 0.25),
	# sudut yaw keluar 4°-8° & elevasi natural agar 0 clipping pinggang/paha dan tidak mencuat kaku di S!
	var grip: Vector3 = Vector3(5.35, 12.15, 0.25)

	var rot: Basis = Basis(Vector3.UP, deg_to_rad(6.0)) * Basis(Vector3.RIGHT, deg_to_rad(18.0))
	mb.add_box(grip + rot * Vector3(0.0, 0.0, -0.6), Vector3(0.42, 0.42, 1.4), rot, 5, 1)
	mb.add_sphere(grip + rot * Vector3(0.0, 0.0, -2.1), Vector3(0.60, 0.60, 0.60), 5, 1.0, 5, 0.0, 1, 8, 6)
	mb.add_box(grip + rot * Vector3(0.0, 0.0,  1.2), Vector3(1.9, 0.50, 0.42), rot, 5, 1)
	mb.add_box(grip + rot * Vector3(0.0, 0.0,  5.4), Vector3(0.42, 0.98, 3.9), rot, 5, 0)
	mb.add_box(grip + rot * Vector3(0.0, 0.0, 10.1), Vector3(0.30, 0.68, 1.3), rot, 5, 0)
	mb.add_box(grip + rot * Vector3(0.0, 0.0, 11.6), Vector3(0.18, 0.36, 0.60), rot, 5, 0)
