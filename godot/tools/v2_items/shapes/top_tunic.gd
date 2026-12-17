@tool
extends RefCounted
## Bentuk 3D item `top_tunic`: tunik petualang dengan kerah syal dan sabuk.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# Tunik Petualang Handcraft: kerah syal lipat rapi (terlihat gagah dari 35°!), sabuk + gesper kecil, ujung tunik lembut!
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id == 0:
			if mid.z > 0.9 and mid.y > 23.0 + absf(mid.x) * 1.15:
				return false
			return mid.y >= 13.8 and mid.y <= 25.2
		if part_id == 2 or part_id == 3:
			return mid.y >= 20.0 and mid.y <= 24.8
		return false
	var mat_fn: Callable = func(mid: Vector3, part_id: int) -> int:
		if part_id == 0 and mid.y >= 16.6 and mid.y <= 17.6:
			return 1 # 1 sabuk bersih
		if part_id == 0 and mid.y >= 24.1:
			return 1 # kerah syal lembut di sekitar leher
		return 0
	mb.add_shell_from_base(pred, 0.48, mat_fn)
	mb.add_box(Vector3(0.0, 17.1, 2.7), Vector3(0.95, 0.85, 0.40), Basis.IDENTITY, 0, 1)
	# Ujung tunik jatuh rapi di dalam celah lengan (rx<=4.05 agar TIDAK menelan lengan bawah!)
	var segs: int = 20
	var rings: Array = []
	for sp_var: Variant in [[11.8, 4.08, 2.95], [13.4, 3.98, 2.86], [15.0, 3.88, 2.76]]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2])
		var pts: Array = []
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			pts.append(Vector3(rx * sin(th), y, -0.08 + rz * cos(th)))
		rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": 0})
	mb.add_loft(rings, segs, 0, false, false)
