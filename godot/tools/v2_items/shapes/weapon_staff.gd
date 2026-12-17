@tool
extends RefCounted
## Bentuk 3D item `weapon_staff`: tongkat penyihir kayu ramping ber-orb (utuh di 8 arah, bebas patah & bebas clipping).
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# Genggam di sisi luar-depan telapak kanan (bone 5) agar batang menyambung utuh bebas terpotong tangan
	# dan miring keluar (+X) & ke depan (+Z) sehingga orb & batang atas menyambung utuh di E(6) & NE(5) tanpa terpotong pipi/leher!
	var grip: Vector3 = Vector3(6.35, 12.60, 2.00)
	var up_dir: Vector3 = Vector3(0.24, 0.92, 0.31).normalized()
	var ref_side: Vector3 = Vector3(0.88, 0.0, 0.47).normalized()
	var wide_dir: Vector3 = (ref_side - up_dir * ref_side.dot(up_dir)).normalized()
	var thick_dir: Vector3 = wide_dir.cross(up_dir).normalized()
	var rot: Basis = Basis(wide_dir, up_dir, thick_dir)

	# 1. Batang kayu tongkat kokoh (tebal 0.80 agar tak pernah patah di 48x48, menyambung utuh dari genggaman ke puncak!)
	mb.add_box(grip + rot * Vector3(0.0, 7.9, 0.0), Vector3(0.80, 9.1, 0.80), rot, 5, 0)
	# Cincin pegangan logam ringkas menyatu rapat di pangkal genggaman (bebas fragmen melayang di bawah tangan)
	mb.add_box(grip + rot * Vector3(0.0, -0.8, 0.0), Vector3(1.06, 0.82, 1.06), rot, 5, 1)

	# 2. Kerah dudukan sederhana & bola orb penyihir di puncak (tetap ramping, lebih sederhana dari archstaff, aman y>=1)
	mb.add_box(grip + rot * Vector3(0.0, 16.9, 0.0), Vector3(1.44, 0.78, 1.44), rot, 5, 1)
	mb.add_sphere(grip + rot * Vector3(0.0, 18.7, 0.0), Vector3(1.88, 1.92, 1.88), 5, 1.0, 5, 0.0, 1, 12, 8)
