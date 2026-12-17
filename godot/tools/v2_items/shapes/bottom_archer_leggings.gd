@tool
extends RefCounted
## Bentuk 3D item `bottom_archer_leggings`: Celana Kulit Pemanah (celana pengintai kokoh + sabuk paha + pelindung lutut kulit lentur).
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id == 0:
			return mid.y <= 16.4
		if part_id == 4 or part_id == 5:
			return mid.y >= 2.2
		return false

	var inflate_fn: Callable = func(p: Vector3) -> float:
		if p.y <= 14.5:
			return 0.56 # celana kulit pengintai lebih tebal & tegas dari celana kain biasa
		return 0.50

	var mat_fn: Callable = func(mid: Vector3, part_id: int) -> int:
		if part_id == 0 and mid.y >= 15.3:
			return 1 # sabuk pinggul kulit
		if (part_id == 4 or part_id == 5):
			if mid.y >= 11.0 and mid.y <= 12.0:
				return 1 # tali sabuk paha pemanah
			if mid.y >= 7.1 and mid.y <= 8.2:
				return 1 # pita pelindung lutut kulit
		return 0

	mb.add_shell_from_base(pred, inflate_fn, mat_fn)

	# Pelindung lutut kulit (leather knee-pad) & sarung belati paha kanan
	for side_i: int in range(2):
		var sx: float = -1.0 if side_i == 0 else 1.0
		var thigh_b: int = 6 if side_i == 0 else 8
		var shin_b: int = 7 if side_i == 0 else 9
		mb.add_sphere(Vector3(sx * 2.30, 7.6, 1.25), Vector3(1.12, 1.05, 0.92), shin_b, 0.72, thigh_b, 0.28, 1, 10, 6)
	# Kantong/sarung belati pengintai di sisi paha kanan
	mb.add_box(Vector3(3.45, 11.1, 0.20), Vector3(0.68, 1.55, 0.92), Basis(Vector3.FORWARD, deg_to_rad(-8.0)), 8, 1)
