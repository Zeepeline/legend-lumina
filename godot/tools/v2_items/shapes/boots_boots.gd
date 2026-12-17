@tool
extends RefCounted
## Bentuk 3D item `boots_boots`: sepatu bot dengan manset lipat.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	var max_y: float = 5.80 # tinggi batang sepatu
	var cuff_y: float = max_y - 0.95
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		return (part_id == 4 or part_id == 5) and mid.y >= 0.30 and mid.y <= max_y
	var inflate_fn: Callable = func(p: Vector3) -> float:
		# Tipiskan sedikit sol terbawah agar outline bawah aman di y<=46 (margin 1 px)
		if p.y < 1.10:
			return lerpf(0.24, 0.54, clampf(p.y / 1.10, 0.0, 1.0))
		return 0.54
	var mat_fn: Callable = func(mid: Vector3, _part_id: int) -> int:
		if mid.y >= cuff_y or mid.y <= 0.60:
			return 1 # lipatan manset / sol sepatu trim
		return 0
	mb.add_shell_from_base(pred, inflate_fn, mat_fn)
	# Angkat halus vertex sol terbawah agar outline tetap aman di y<=46 pada seluruh frame idle/walk/run
	for i: int in range(mb.iv.size()):
		var p: Vector3 = mb.iv[i]
		if p.y < 2.20:
			var t: float = clampf(p.y / 2.20, 0.0, 1.0)
			mb.iv[i] = Vector3(p.x, lerpf(1.32, 2.20, t), p.z)
	# Manset lipat kulit lembut di atas mata kaki
	for side_i: int in range(2):
		var sx: float = -2.35 if side_i == 0 else 2.35
		var bn: int = 7 if side_i == 0 else 9
		mb.add_sphere(Vector3(sx, 5.2, -0.15), Vector3(1.55, 0.65, 1.65), bn, 1.0, bn, 0.0, 1, 12, 6)
