@tool
extends RefCounted
## Bentuk 3D item `bottom_pants`: celana panjang.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id == 0:
			return mid.y <= 16.4
		if part_id == 4 or part_id == 5:
			return mid.y >= 2.6
		return false
	var mat_fn: Callable = func(mid: Vector3, part_id: int) -> int:
		return 1 if (part_id == 0 and mid.y >= 15.5) else 0
	mb.add_shell_from_base(pred, 0.42, mat_fn)
