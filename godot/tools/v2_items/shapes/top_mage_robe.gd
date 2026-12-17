@tool
extends RefCounted
## Bentuk 3D item `top_mage_robe`: jubah penyihir dengan capelet dan lengan lonceng.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# Jubah Penyihir Handcraft: capelet bahu belakang meruncing V elegan + 1 stola vertikal + lengan lonceng!
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id == 0:
			return mid.y >= 14.0 and mid.y <= 25.4
		if part_id == 2 or part_id == 3:
			return mid.y >= 14.6 and mid.y <= 24.8
		return false
	var mat_fn: Callable = func(mid: Vector3, part_id: int) -> int:
		if part_id == 0 and mid.z > 1.2 and absf(mid.x) <= 0.80 and mid.y >= 14.0:
			return 1
		if (part_id == 2 or part_id == 3) and mid.y <= 15.8:
			return 1
		return 0
	mb.add_shell_from_base(pred, 0.52, mat_fn)
	# Capelet bahu elegan: depan agak tinggi, belakang meruncing V turun ke punggung!
	var c_segs: int = 20
	var c_rings: Array = []
	for sp_var: Variant in [[20.8, 5.15, 3.50, 1], [21.7, 5.05, 3.42, 0], [23.6, 4.60, 3.15, 0], [25.2, 3.10, 2.50, 0]]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2]); var m: int = int(sp[3])
		var pts: Array = []
		for si: int in range(c_segs):
			var th: float = (float(si) / float(c_segs)) * TAU
			var cz: float = cos(th)
			var front_lift: float = 1.1 * pow(maxf(0.0, cz), 3.0) if y < 22.8 else 0.0
			var back_drop: float = -2.2 * pow(maxf(0.0, -cz), 3.0) if y < 22.8 else 0.0
			pts.append(Vector3(rx * sin(th), y + front_lift + back_drop, -0.15 + rz * cz))
		c_rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(c_rings, c_segs, 0, false, false)
	var segs: int = 20
	var rings: Array = []
	for sp_var: Variant in [[5.4, 4.95, 3.45, 1], [6.4, 4.82, 3.38, 0], [10.0, 4.35, 3.12, 0], [15.2, 3.92, 2.80, 0]]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2]); var m: int = int(sp[3])
		var pts: Array = []
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			pts.append(Vector3(rx * sin(th), y, -0.08 + rz * cos(th)))
		rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(rings, segs, 0, false, false)
