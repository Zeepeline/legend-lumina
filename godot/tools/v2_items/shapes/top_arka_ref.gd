@tool
extends RefCounted
## Tunik Arka: hijau gelap, tali diagonal, sabuk, dan tas pinggang samping.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")
const TopTunic = preload("res://tools/v2_items/shapes/top_tunic.gd")


static func build(mb: V2ItemMesh) -> void:
	TopTunic.build(mb)
	# Mat 2 menjadi kulit gelap, mat 1 emas pada palet Arka.
	var strap_basis: Basis = Basis(Vector3.FORWARD, -0.64)
	mb.add_box(Vector3(0.1, 20.5, 3.35), Vector3(0.46, 4.5, 0.24), strap_basis, 0, 2)
	mb.add_box(Vector3(2.9, 23.3, 3.15), Vector3(0.78, 0.65, 0.35), Basis.IDENTITY, 0, 1)
	mb.add_box(Vector3(0.0, 16.9, 3.15), Vector3(4.0, 0.42, 0.38), Basis.IDENTITY, 0, 2)
	mb.add_box(Vector3(0.0, 17.0, 3.58), Vector3(0.64, 0.65, 0.25), Basis.IDENTITY, 0, 1)
	# Tas menempel di pinggul kanan, bukan melayang di samping karakter.
	mb.add_box(Vector3(4.42, 15.45, 1.60), Vector3(1.42, 1.85, 1.12), Basis.IDENTITY, 0, 2)
	mb.add_box(Vector3(4.42, 16.40, 2.70), Vector3(1.45, 0.48, 0.20), Basis.IDENTITY, 0, 2)
	mb.add_box(Vector3(4.42, 16.43, 2.95), Vector3(0.25, 0.26, 0.12), Basis.IDENTITY, 0, 1)
	# Dua ujung tunik pendek membingkai celana, mengikuti gerak torso.
	mb.add_box(Vector3(-2.55, 12.60, 2.65), Vector3(1.15, 2.20, 0.40), Basis.IDENTITY, 0, 0)
	mb.add_box(Vector3(2.55, 12.60, 2.65), Vector3(1.15, 2.20, 0.40), Basis.IDENTITY, 0, 0)
