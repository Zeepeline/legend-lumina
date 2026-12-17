@tool
extends RefCounted
## Bentuk 3D item `top_iron_armor`: zirah baja, pauldron, dan half-cape.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# Zirah Ksatria Handcraft: breastplate baja bersih + pauldron rapi + half-cape melengkung organik (lengan bawah utuh kokoh!)
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id == 0:
			return mid.y >= 13.8 and mid.y <= 25.4
		if part_id == 2 or part_id == 3:
			return mid.y >= 20.6 and mid.y <= 24.8
		return false
	var mat_fn: Callable = func(mid: Vector3, part_id: int) -> int:
		if part_id == 0 and mid.y >= 16.6 and mid.y <= 17.6:
			return 1 # sabuk zirah
		return 0
	mb.add_shell_from_base(pred, 0.56, mat_fn)
	mb.add_sphere(Vector3(-4.55, 23.5, -0.28), Vector3(1.62, 1.42, 1.68), 2, 0.65, 0, 0.35, 0, 14, 8)
	mb.add_sphere(Vector3( 4.55, 23.5, -0.28), Vector3(1.62, 1.42, 1.68), 4, 0.65, 0, 0.35, 0, 14, 8)
	# Half-cape melengkung mengalir alami ke bawah (berlipat halus, tidak kotak lurus!)
	var c_segs: int = 16
	var c_rings: Array = []
	for sp_var: Variant in [
		[ 8.0, 5.2, 0.65, -4.7],
		[13.2, 4.7, 0.72, -4.2],
		[18.8, 4.1, 0.72, -3.6],
		[24.4, 3.5, 0.70, -2.7],
	]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2]); var zc: float = float(sp[3])
		var pts: Array = []
		for si: int in range(c_segs):
			var th: float = (float(si) / float(c_segs)) * TAU
			var sx: float = sin(th)
			# Ujung bawah cape sedikit melengkung naik di samping (bentuk jubah kesatria organik)
			var arch_y: float = (1.3 * sx * sx) if y < 10.0 else 0.0
			var wave_z: float = 0.25 * cos(th * 4.0) if y < 18.0 else 0.0
			pts.append(Vector3(rx * sx, y + arch_y, zc + rz * cos(th) + wave_z))
		c_rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": 1})
	mb.add_loft(c_rings, c_segs, 1, true, true)
