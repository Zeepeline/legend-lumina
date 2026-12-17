@tool
extends RefCounted
## Bentuk 3D item `top_leather_vest`: rompi kulit ranger dengan satu bahu.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# Rompi Kulit Ranger Handcraft: rompi terbuka V bersih + 1 bahu kulit asimetris (lengan bawah utuh bebas terpotong outline!)
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id == 0:
			if mid.z > 0.9 and mid.y > 22.0 + absf(mid.x) * 1.30:
				return false
			return mid.y >= 14.4 and mid.y <= 25.3
		return false
	var mat_fn: Callable = func(mid: Vector3, _part_id: int) -> int:
		if mid.y >= 16.5 and mid.y <= 17.6:
			return 1
		return 0
	mb.add_shell_from_base(pred, 0.48, mat_fn)
	mb.add_sphere(Vector3(-4.55, 23.6, -0.25), Vector3(1.65, 1.35, 1.70), 2, 0.65, 0, 0.35, 1, 12, 8)
