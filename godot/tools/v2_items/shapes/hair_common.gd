@tool
extends RefCounted
## Cangkang dasar rambut V2 (mahkota, dahi, tengkuk) yang dipakai bersama semua gaya rambut.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build_shell(mb: V2ItemMesh, style: String) -> void:
	# PAKEM RAMBUT V2 (35° Clean Unlit — Claude Opus 5.5):
	# - Volume mahkota bertingkat (bulat alami, bukan kopiah/helm datar) + garis dahi melengkung
	# - Tanpa tepi topi samping (|x|>5.05), tanpa telinga kelinci/tanduk, poni tumbuh dari mahkota (y>=34.6)
	# - Tiap rumpun punya strand ID unik agar crease 1-px SH memisahkan helai tanpa 3D lighting!
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id != 1:
			return false
		if style == "short" and absf(mid.x) > 4.6 and mid.y >= 31.0 and mid.y <= 34.2 and mid.z >= -1.0 and mid.z <= 1.2:
			return false # telinga terbuka rapi pada gaya short
		if mid.z > 0.6:
			var brow_y: float = 36.2 - 0.09 * mid.x * mid.x
			if style == "arka_ref":
				# Dahi Arka dibentuk oleh rumpun poni terpisah, bukan tepi
				# cangkang dasar yang tampak lurus di atas kedua mata.
				brow_y = 37.5 - 0.06 * mid.x * mid.x
			return mid.y >= brow_y
		var back_min_y: float = 30.6 if style == "short" else 29.2
		return mid.y >= back_min_y

	var crown_top: float = 1.10
	if style == "short" or style == "rogue":
		crown_top = 0.85
	elif style == "ponytail":
		crown_top = 0.62

	var inflate_fn: Callable = func(p: Vector3) -> float:
		var t_y: float = clampf((p.y - 33.0) / 5.5, 0.0, 1.0)
		var st_y: float = t_y * t_y * (3.0 - 2.0 * t_y)
		var base_inf: float = lerpf(0.45, crown_top, st_y)
		if style == "short" and p.y < 36.5 and absf(p.x) > 3.6:
			base_inf = 0.45
		var occiput: float = 0.25 if (p.z < -1.5 and style != "ponytail") else 0.0
		return base_inf + occiput

	var mat_fn: Callable = func(mid: Vector3, _part_id: int) -> int:
		if style == "long" and mid.y >= 36.5 and mid.y <= 37.3 and mid.z >= -0.8 and mid.z <= 2.4:
			return 1 # bando emas tipis
		if style == "rogue":
			var band_shift: float = 0.3 if mid.z < 0.0 else 0.0
			if mid.y >= 35.4 + band_shift and mid.y <= 36.7 + band_shift:
				return 1 # bandana miring sedikit
		return 0
	mb.add_shell_from_base(pred, inflate_fn, mat_fn)
