@tool
extends RefCounted
## Bentuk 3D item `hair_kerchief`: kerudung kepala dengan pita melengkung mengikuti kontur dahi.
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# Cangkang kerudung mengikuti kontur kepala (pola hair_common "short") dengan pita dahi
	# langsung pada permukaan cangkang (tanpa kotak lurus yang tenggelam/tembus di belakang N).
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id != 1:
			return false
		if absf(mid.x) > 4.6 and mid.y >= 31.0 and mid.y <= 34.2 and mid.z >= -1.0 and mid.z <= 1.2:
			return false # telinga/sisi bawah rapi
		if mid.z > 0.6:
			var brow_y: float = 36.2 - 0.09 * mid.x * mid.x
			return mid.y >= brow_y
		return mid.y >= 30.6

	var inflate_fn: Callable = func(p: Vector3) -> float:
		var t_y: float = clampf((p.y - 33.0) / 5.5, 0.0, 1.0)
		var st_y: float = t_y * t_y * (3.0 - 2.0 * t_y)
		var base_inf: float = lerpf(0.45, 0.85, st_y)
		if p.y < 36.5 and absf(p.x) > 3.6:
			base_inf = 0.45
		var occiput: float = 0.25 if p.z < -1.5 else 0.0
		return base_inf + occiput

	var mat_fn: Callable = func(mid: Vector3, _part_id: int) -> int:
		# Pita kerudung melengkung utuh di atas dahi depan (S/SW/SE/W/E) dan tidak menembus ke N(4).
		if mid.z > 0.6:
			var brow_y: float = 36.2 - 0.09 * mid.x * mid.x
			if mid.y >= brow_y and mid.y <= brow_y + 1.55:
				return 1
		return 0

	mb.add_shell_from_base(pred, inflate_fn, mat_fn)
	# Ujung kain kerudung jatuh di kiri & kanan wajah
	mb.add_tapered_strand(Vector3(-4.2, 35.8, 1.4), Vector3(-4.6, 29.0, -0.4), Vector2(1.35, 1.0), Vector3(-0.2, -0.1, 0.0), 1, 1.0, 0, 0.0, 0, 0.25)
	mb.add_tapered_strand(Vector3(4.2, 35.8, 1.4), Vector3(4.6, 29.0, -0.4), Vector2(1.35, 1.0), Vector3(0.2, -0.1, 0.0), 1, 1.0, 0, 0.0, 0, 0.25)
