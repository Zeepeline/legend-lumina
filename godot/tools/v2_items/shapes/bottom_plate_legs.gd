@tool
extends RefCounted
## Bentuk 3D item `bottom_plate_legs`: Zirah Kaki Pelat (cuisses paha baja + pelindung lutut poleyn + sambungan ke greaves).
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# 1. Cangkang baja pelat pinggul, paha (cuisses), lutut, hingga betis menyambung mulus ke boots_greaves
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id == 0:
			return mid.y <= 16.4
		if part_id == 4 or part_id == 5:
			return mid.y >= 2.2
		return false

	var inflate_fn: Callable = func(p: Vector3) -> float:
		if p.y <= 14.5:
			return 0.68 # pelat paha & lutut baja tebal (lebih kokoh dari celana kain 0.42)
		return 0.56 # fauld pinggul baja

	var mat_fn: Callable = func(mid: Vector3, part_id: int) -> int:
		if part_id == 0 and mid.y >= 15.2:
			return 1 # sabuk pinggul baja berlis emas
		if (part_id == 4 or part_id == 5):
			if mid.y >= 7.0 and mid.y <= 8.3:
				return 1 # pita pelindung lutut (poleyn trim)
			if mid.y >= 11.4 and mid.y <= 12.2:
				return 1 # lis tepi atas cuisse paha
		return 0

	mb.add_shell_from_base(pred, inflate_fn, mat_fn)

	# 2. Pelat pelindung lutut 3D (poleyns) & sayap pelat paha luar di kedua kaki
	for side_i: int in range(2):
		var sx: float = -1.0 if side_i == 0 else 1.0
		var thigh_b: int = 6 if side_i == 0 else 8
		var shin_b: int = 7 if side_i == 0 else 9
		# Pelat paha luar baja (cuisse ridge)
		mb.add_sphere(Vector3(sx * 2.75, 10.6, 0.25), Vector3(1.55, 2.20, 1.55), thigh_b, 0.90, shin_b, 0.10, 0, 12, 8)
		# Pelindung lutut 3D (poleyn) menonjol kokoh di depan lutut
		mb.add_sphere(Vector3(sx * 2.35, 7.6, 1.35), Vector3(1.22, 1.15, 1.05), shin_b, 0.72, thigh_b, 0.28, 1, 10, 6)
