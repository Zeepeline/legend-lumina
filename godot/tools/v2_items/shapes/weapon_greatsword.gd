@tool
extends RefCounted
## Bentuk 3D item `weapon_greatsword`: Greatsword raksasa di tangan kanan (crossguard bersayap lebar, bilah baja lebar tajam, bebas clipping!).
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# Genggam di pusat telapak kanan dengan ruang bebas +X agar bebas zirah besar & pauldron.
	var grip: Vector3 = Vector3(6.25, 12.35, 0.50)

	# Pose Greatsword tegak gagah miring keluar (+X ~18°) & sedikit ke depan (+Z ~7°):
	# Sumbu hampir vertikal (+Y=0.935) menjamin bilah selalu tampak PANJANG & LEBAR di semua 8 arah,
	# bebas menembus kepala/pauldron/lantai, dan aman di dalam batas bingkai 48x48 saat idle/walk/run!
	var up_dir: Vector3 = Vector3(0.32, 0.935, 0.13).normalized()
	var ref_side: Vector3 = Vector3(0.86, 0.0, 0.51).normalized()
	var wide_dir: Vector3 = (ref_side - up_dir * ref_side.dot(up_dir)).normalized()
	var thick_dir: Vector3 = wide_dir.cross(up_dir).normalized()
	var rot: Basis = Basis(wide_dir, up_dir, thick_dir)

	# 1. Gagang dua tangan kokoh & pommel berat menyatu rapat (0 titik melayang di N/NE!)
	mb.add_box(grip + rot * Vector3(0.0, 0.10, 0.0), Vector3(1.04, 2.35, 1.04), rot, 5, 2)
	mb.add_sphere(grip + rot * Vector3(0.0, -2.02, 0.0), Vector3(1.26, 1.26, 1.26), 5, 1.0, 5, 0.0, 1, 10, 6)

	# 2. Crossguard BERSAYAP LEBAR & TEBAL (mat=1 emas) — kontras tajam memisahkan gagang & bilah baja di SEMUA 8 arah tanpa ujung putus!
	mb.add_box(grip + rot * Vector3(0.0, 2.45, 0.0), Vector3(2.95, 0.95, 2.05), rot, 5, 1)
	for sx: float in [-1.0, 1.0]:
		var wing_rot: Basis = rot * Basis(Vector3.BACK, deg_to_rad(sx * 22.0))
		mb.add_box(grip + rot * Vector3(sx * 3.22, 3.00, 0.0), Vector3(1.55, 0.92, 1.26), wing_rot, 5, 1)
	# Kerah pangkal bilah ringkas agar bilah baja murni langsung tampak lebar!
	mb.add_box(grip + rot * Vector3(0.0, 3.45, 0.0), Vector3(1.55, 0.42, 1.15), rot, 5, 1)

	# 3. Bilah Greatsword BAJA MURNI RAKSASA (lebar, kokoh di segala sudut, meruncing ke ujung tajam!)
	var b_segs: int = 6
	var b_rings: Array = []
	for sp_var: Variant in [
		[ 3.5, 1.98, 1.16],
		[ 5.6, 2.45, 1.18],
		[11.6, 2.38, 1.14],
		[16.8, 2.15, 1.02],
		[19.4, 1.32, 0.68],
		[21.6, 0.14, 0.14],
	]:
		var sp: Array = sp_var as Array
		var s: float = float(sp[0]); var hw: float = float(sp[1]); var ht: float = float(sp[2])
		var profile: Array[Vector3] = [
			Vector3( hw,        s,  0.0),
			Vector3( hw * 0.44, s,  ht),
			Vector3(-hw * 0.44, s,  ht),
			Vector3(-hw,        s,  0.0),
			Vector3(-hw * 0.44, s, -ht),
			Vector3( hw * 0.44, s, -ht),
		]
		var pts: Array = []
		for lp: Vector3 in profile:
			pts.append(grip + rot * lp)
		b_rings.append({"pts": pts, "b0": 5, "w0": 1.0, "b1": 5, "w1": 0.0, "mat": 0})
	mb.add_loft(b_rings, b_segs, 0, true, true)
