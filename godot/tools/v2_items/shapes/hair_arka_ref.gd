@tool
extends RefCounted
## Rambut Arka: massa kastanye penuh, poni serong, dan ujung samping lembut.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")
const HairCommon = preload("res://tools/v2_items/shapes/hair_common.gd")


static func build(mb: V2ItemMesh) -> void:
	HairCommon.build_shell(mb, "arka_ref")
	# Mahkota bertingkat: sisi kiri lebih tinggi, sisi kanan lebih lebar.
	mb.add_sphere(Vector3(-3.5, 38.1, -0.2), Vector3(2.5, 2.5, 2.7), 1, 1.0, 1, 0.0, 0, 12, 7)
	mb.add_sphere(Vector3(-0.8, 39.2, -0.7), Vector3(2.8, 2.2, 2.8), 1, 1.0, 1, 0.0, 0, 12, 7)
	mb.add_sphere(Vector3(2.7, 38.0, -0.5), Vector3(2.7, 2.3, 2.7), 1, 1.0, 1, 0.0, 0, 12, 7)
	mb.add_sphere(Vector3(4.6, 35.8, -0.2), Vector3(1.5, 2.4, 2.0), 1, 1.0, 1, 0.0, 0, 10, 6)
	mb.add_sphere(Vector3(-5.0, 36.2, 0.1), Vector3(1.5, 2.2, 1.9), 1, 1.0, 1, 0.0, 0, 10, 6)
	# Poni acuan menyapu dari kiri mahkota ke kanan dahi; ujungnya
	# saling tumpang tindih menjadi lengkung patah, bukan empat helai tegak.
	mb.add_tapered_strand(Vector3(-5.2, 38.7, 2.7), Vector3(-1.2, 34.5, 5.6), Vector2(2.2, 1.5), Vector3(-0.7, 0.8, 0.8), 1, 1.0, 1, 0.0, 0, 0.36)
	mb.add_tapered_strand(Vector3(-3.1, 39.0, 3.2), Vector3(0.7, 33.6, 5.8), Vector2(2.0, 1.5), Vector3(-0.5, 0.6, 0.7), 1, 1.0, 1, 0.0, 0, 0.36)
	mb.add_tapered_strand(Vector3(-0.4, 38.8, 3.0), Vector3(3.2, 35.0, 5.2), Vector2(1.8, 1.3), Vector3(-0.4, 0.5, 0.6), 1, 1.0, 1, 0.0, 0, 0.33)
	mb.add_tapered_strand(Vector3(2.5, 38.1, 2.5), Vector3(4.3, 35.8, 4.3), Vector2(1.4, 1.0), Vector3(0.1, 0.2, 0.3), 1, 1.0, 1, 0.0, 0, 0.30)
	# Rumpun pelipis berbentuk gelombang pendek, bukan tepi helm rata.
	mb.add_tapered_strand(Vector3(-5.0, 36.4, 1.8), Vector3(-6.5, 32.4, 2.3), Vector2(1.5, 1.0), Vector3(-0.4, 0.1, 0.3), 1, 1.0, 1, 0.0, 0, 0.34)
	mb.add_tapered_strand(Vector3(4.9, 36.0, 1.5), Vector3(6.4, 32.8, 2.0), Vector2(1.45, 1.0), Vector3(0.4, 0.0, 0.2), 1, 1.0, 1, 0.0, 0, 0.34)
	mb.add_tapered_strand(Vector3(-4.5, 35.2, -2.3), Vector3(-5.9, 30.8, -4.5), Vector2(1.45, 1.1), Vector3(-0.4, 0.0, -0.4), 1, 1.0, 1, 0.0, 0, 0.34)
	mb.add_tapered_strand(Vector3(4.2, 35.1, -2.4), Vector3(5.6, 30.9, -4.4), Vector2(1.5, 1.1), Vector3(0.4, 0.0, -0.3), 1, 1.0, 1, 0.0, 0, 0.34)
