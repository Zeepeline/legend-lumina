@tool
extends RefCounted
## Bentuk 3D item `bottom_skirt`: rok A-line berlipit.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# Rok A-line 3D mengembang rapi (y = 7.4 .. 16.4)
	var segs: int = 24
	var rings: Array = []
	for sp_var: Variant in [
		[ 7.4, 5.70, 3.85, 1],
		[ 8.5, 5.55, 3.75, 0],
		[11.5, 5.10, 3.45, 0],
		[14.2, 4.75, 3.20, 0],
		[16.4, 4.45, 3.00, 1],
	]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2]); var m: int = int(sp[3])
		var pts: Array = []
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			var pleat: float = 1.0 + 0.06 * cos(th * 8.0)
			pts.append(Vector3(rx * pleat * sin(th), y, -0.08 + rz * pleat * cos(th)))
		rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(rings, segs, 0, false, false)
