@tool
extends RefCounted
## Bentuk 3D item `weapon_spear`: tombak miring ke depan-atas.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# PAKEM SENJATA V2 (GPT-6.2 Sol): genggam tepat di pusat telapak kanan (5.35, 12.15, 0.25),
	# sudut yaw keluar 4°-8° & elevasi natural agar 0 clipping pinggang/paha dan tidak mencuat kaku di S!
	var grip: Vector3 = Vector3(5.35, 12.15, 0.25)

	# Tombak dibawa miring tegak ke depan-atas (+62°) sehingga gagah & bebas menembus pinggang/kaki!
	var rot: Basis = Basis(Vector3.UP, deg_to_rad(7.0)) * Basis(Vector3.RIGHT, deg_to_rad(-62.0))
	mb.add_box(grip + rot * Vector3(0.0, 0.0, 2.8), Vector3(0.36, 0.36, 9.2), rot, 5, 1)
	mb.add_box(grip + rot * Vector3(0.0, 0.0, 12.0), Vector3(0.58, 0.58, 0.50), rot, 5, 1)
	mb.add_box(grip + rot * Vector3(0.0, 0.0, 14.0), Vector3(0.32, 1.05, 1.85), rot, 5, 0)
	mb.add_box(grip + rot * Vector3(0.0, 0.0, 16.2), Vector3(0.20, 0.60, 1.00), rot, 5, 0)
