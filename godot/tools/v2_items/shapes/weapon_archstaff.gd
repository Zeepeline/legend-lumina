@tool
extends RefCounted
## Bentuk 3D item `weapon_archstaff`: Tongkat Agung Penyihir (batang kokoh berukir + sabit emas bersayap di puncak + bola kristal arcane menyala, bebas clipping!).
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# Genggam di pusat telapak kanan (bone 5), digeser sedikit keluar (+X) agar bebas jubah & mantel bahu!
	var grip: Vector3 = Vector3(6.35, 12.60, 0.65)
	var up_dir: Vector3 = Vector3(0.24, 0.96, 0.14).normalized()
	var ref_side: Vector3 = Vector3(0.88, 0.0, 0.47).normalized()
	var wide_dir: Vector3 = (ref_side - up_dir * ref_side.dot(up_dir)).normalized()
	var thick_dir: Vector3 = wide_dir.cross(up_dir).normalized()
	var rot: Basis = Basis(wide_dir, up_dir, thick_dir)

	# 1. Batang tongkat kokoh & padat (tebal 0.86 agar tidak pernah putus pada 48x48!)
	mb.add_box(grip + rot * Vector3(0.0, 2.45, 0.0), Vector3(0.86, 11.05, 0.86), rot, 5, 0)
	# Ujung bawah tongkat berlapis logam emas
	mb.add_sphere(grip + rot * Vector3(0.0, -8.8, 0.0), Vector3(1.18, 1.35, 1.18), 5, 1.0, 5, 0.0, 1, 10, 6)
	# Cincin pegangan tengah
	mb.add_box(grip + rot * Vector3(0.0, 0.4, 0.0), Vector3(1.22, 0.95, 1.22), rot, 5, 1)

	# 2. Dudukan kepala tongkat berbentuk sabit bersayap emas (winged crescent cradle!)
	mb.add_box(grip + rot * Vector3(0.0, 13.5, 0.0), Vector3(2.55, 0.95, 1.65), rot, 5, 1)
	for sx: float in [-1.0, 1.0]:
		var prong_rot: Basis = rot * Basis(Vector3.BACK, deg_to_rad(-sx * 24.0))
		mb.add_box(grip + rot * Vector3(sx * 2.55, 15.7, 0.0), Vector3(0.88, 2.35, 1.05), prong_rot, 5, 1)
		var tip_rot: Basis = rot * Basis(Vector3.BACK, deg_to_rad(sx * 28.0))
		mb.add_box(grip + rot * Vector3(sx * 2.25, 18.3, 0.0), Vector3(0.75, 1.45, 0.90), tip_rot, 5, 1)

	# 3. Bola Kristal Sihir Agung (orb besar mengapung di tengah sabit, mat=0 mengikuti warna kristal palet!)
	mb.add_sphere(grip + rot * Vector3(0.0, 16.5, 0.0), Vector3(2.15, 2.30, 2.15), 5, 1.0, 5, 0.0, 0, 14, 10)
	# Puncak mahkota emas tipis di atas bola kristal (diturunkan sedikit agar run_8dir NE/E bebas clipping y0=0!)
	mb.add_sphere(grip + rot * Vector3(0.0, 19.3, 0.0), Vector3(0.95, 0.95, 0.95), 5, 1.0, 5, 0.0, 1, 10, 6)
