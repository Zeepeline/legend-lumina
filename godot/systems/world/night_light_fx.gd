class_name NightLightFx
extends RefCounted
## Utilitas bersama efek cahaya malam untuk lampu jalan dan jendela bangunan (cache tekstur gradien & masker jendela).

static var _grad_tex: Texture2D = null
static var _unshaded_mat: CanvasItemMaterial = null
static var _additive_mat: CanvasItemMaterial = null
static var _window_cache: Dictionary = {}
static var _window_pending: Dictionary = {}


static func night_factor(hour: float) -> float:
	if hour >= 19.0 or hour < 5.0:
		return 1.0
	if hour >= 17.5 and hour < 19.0:
		return (hour - 17.5) / 1.5
	if hour >= 5.0 and hour < 6.5:
		return 1.0 - (hour - 5.0) / 1.5
	return 0.0


## Klasifikasi pola lampu bangunan:
## - "all_night": penginapan, kedai, kuil, katedral, barak, akademi, asrama — hangat sepanjang malam.
## - "shop": toko, bengkel, pasar, roti, apotek, klinik, balai — redup setelah jam tutup malam (~21.0–22.5).
## - "home": rumah warga — menyala bertahap saat senja, lalu sebagian meredup saat jam tidur larut (~22.2–00.5).
static func classify_building_light_profile(path: String, node_name: String = "") -> String:
	var lp: String = (path + "|" + node_name).to_lower()
	for kw: String in [
		"inn", "tavern", "temple", "cathedral", "church", "barracks", "gar_hall",
		"acad", "dorm", "guild", "archive", "library", "arena_hall", "bld_main", "bld_canteen",
		"gatehouse", "citywall_tower", "pavilion",
	]:
		if lp.contains(kw):
			return "all_night"
	for kw: String in [
		"shop", "bakery", "apothecary", "blacksmith", "smith", "bld_forge", "auction",
		"clinic", "lab", "balai_dewan", "dewan", "council", "carpenter", "industrial", "stall",
	]:
		if lp.contains(kw):
			return "shop"
	return "home"


## Faktor cahaya bangunan per individu (0..1): menyala bergantian saat senja, menghangat saat hujan siang,
## dan meredup bertahap saat larut malam sesuai profil bangunan.
static func building_light_factor(hour: float, seed_key: String, profile: String = "home", rain_intensity: float = 0.0) -> float:
	var h: float = fposmod(hour, 24.0)
	var hv: int = absi(seed_key.hash())
	var f1: float = float(hv % 1000) / 1000.0
	var f2: float = float((hv / 97) % 1000) / 1000.0

	# Stagger senja: -0.35 .. +0.85 jam dari 17.50 (17:09 sampai 18:21), ramp 0.65 jam
	var dusk_start: float = 17.5 + lerpf(-0.35, 0.85, f1)
	var dusk_end: float = dusk_start + 0.65
	# Stagger fajar: padam bertahap 05:10 .. 06:45
	var dawn_start: float = 5.15 + lerpf(0.0, 0.70, f2)
	var dawn_end: float = dawn_start + 0.85

	var base_k: float = 0.0
	if h >= dusk_end or h < dawn_start:
		base_k = 1.0
	elif h >= dusk_start and h < dusk_end:
		base_k = (h - dusk_start) / (dusk_end - dusk_start)
	elif h >= dawn_start and h < dawn_end:
		base_k = 1.0 - (h - dawn_start) / (dawn_end - dawn_start)

	# Redup larut malam agar desa/kota terasa punya ritme tidur alami
	if profile == "home" and base_k > 0.0:
		var is_night_owl: bool = (hv % 5) == 0
		var sleep_floor: float = 0.52 if is_night_owl else lerpf(0.12, 0.28, f2)
		var sleep_start: float = 22.1 + lerpf(0.0, 1.6, f1)
		var sleep_end: float = sleep_start + 0.75
		var wake_start: float = 4.6 + lerpf(0.0, 0.55, f2)
		var wake_end: float = wake_start + 0.55
		var night_mult: float = 1.0
		if h >= sleep_end or h < wake_start:
			night_mult = sleep_floor
		elif h >= sleep_start and h < sleep_end:
			night_mult = lerpf(1.0, sleep_floor, (h - sleep_start) / (sleep_end - sleep_start))
		elif h >= wake_start and h < wake_end:
			night_mult = lerpf(sleep_floor, 0.78, (h - wake_start) / (wake_end - wake_start))
		base_k *= night_mult
	elif profile == "shop" and base_k > 0.0:
		var close_start: float = 20.8 + lerpf(0.0, 1.3, f1)
		var close_end: float = close_start + 0.7
		var open_start: float = 5.6 + lerpf(0.0, 0.5, f2)
		var shop_floor: float = 0.20
		var shop_mult: float = 1.0
		if h >= close_end or h < open_start:
			shop_mult = shop_floor
		elif h >= close_start and h < close_end:
			shop_mult = lerpf(1.0, shop_floor, (h - close_start) / (close_end - close_start))
		base_k *= shop_mult

	# Hujan siang/sore: jendela menyala hangat lembut agar kota tetap terasa nyaman
	var ri: float = clampf(rain_intensity, 0.0, 1.0)
	if ri > 0.12:
		var rain_floor: float = ri * (0.62 if profile == "all_night" else (0.54 if profile == "shop" else 0.46))
		base_k = maxf(base_k, rain_floor)

	return clampf(base_k, 0.0, 1.0)


## Variasi tipis rona kuning hangat jendela per rumah (lilin, madu, amber).
static func building_warm_tint(seed_key: String) -> Color:
	var idx: int = absi(seed_key.hash()) % 4
	match idx:
		0:
			return Color(1.0, 0.88, 0.52, 1.0) # Emas madu
		1:
			return Color(1.0, 0.81, 0.44, 1.0) # Amber lilin
		2:
			return Color(1.0, 0.92, 0.64, 1.0) # Krim hangat
		_:
			return Color(1.0, 0.77, 0.42, 1.0) # Perapian senja


static func radial_light_texture() -> Texture2D:
	if _grad_tex == null:
		var grad: Gradient = Gradient.new()
		grad.colors = PackedColorArray([Color(1.0, 0.85, 0.56, 1.0), Color(1.0, 0.72, 0.36, 0.0)])
		grad.offsets = PackedFloat32Array([0.0, 1.0])
		var gtex: GradientTexture2D = GradientTexture2D.new()
		gtex.width = 128
		gtex.height = 128
		gtex.fill = GradientTexture2D.FILL_RADIAL
		gtex.fill_from = Vector2(0.5, 0.5)
		gtex.fill_to = Vector2(1.0, 0.5)
		gtex.gradient = grad
		_grad_tex = gtex
	return _grad_tex


static func unshaded_material() -> CanvasItemMaterial:
	if _unshaded_mat == null:
		_unshaded_mat = CanvasItemMaterial.new()
		_unshaded_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return _unshaded_mat


static func additive_light_material() -> CanvasItemMaterial:
	if _additive_mat == null:
		_additive_mat = CanvasItemMaterial.new()
		_additive_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_additive_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return _additive_mat


static func is_lit_building_path(path: String) -> bool:
	var lp: String = path.to_lower()
	for kw: String in [
		"house", "inn", "blacksmith", "temple", "acad", "bld_", "dorm", "shop", "guild", "tavern",
		"cathedral", "church", "balai_dewan", "dewan", "council", "manor", "bakery", "apothecary",
		"carpenter", "barracks", "gar_hall", "library", "canteen", "clinic", "lab", "auction",
		"archive", "smith", "city_", "industrial", "arena_hall", "garden_shed", "windmill",
		"gatehouse", "citywall_tower",
	]:
		if lp.contains(kw):
			return true
	return false


static func window_glow_for(tex: Texture2D) -> Texture2D:
	var key: String = _window_key(tex)
	if tex == null:
		return null
	if not key.is_empty() and _window_cache.has(key):
		return _window_cache[key] as Texture2D
	var img: Image = _window_source_image(tex)
	if img == null:
		return null
	var res: Texture2D = _window_texture_from_mask(img.get_width(), img.get_height(), _compute_window_mask(img.get_data(), img.get_width(), img.get_height(), _is_layered_body_key(key)))
	if not key.is_empty():
		_window_cache[key] = res
	return res


## Non-blocking variant: the pixel scan runs on WorkerThreadPool, `on_ready` is called on the
## main thread with the glow texture (or null). Called synchronously when already cached.
static func request_window_glow(tex: Texture2D, on_ready: Callable) -> void:
	if tex == null:
		on_ready.call(null)
		return
	var key: String = _window_key(tex)
	if key.is_empty() or DisplayServer.get_name() == "headless":
		on_ready.call(window_glow_for(tex))
		return
	if _window_cache.has(key):
		on_ready.call(_window_cache[key] as Texture2D)
		return
	if _window_pending.has(key):
		(_window_pending[key] as Array).append(on_ready)
		return
	var img: Image = _window_source_image(tex)
	if img == null:
		_window_cache[key] = null
		on_ready.call(null)
		return
	_window_pending[key] = [on_ready]
	var w: int = img.get_width()
	var h: int = img.get_height()
	var src: PackedByteArray = img.get_data()
	var body_only: bool = _is_layered_body_key(key)
	WorkerThreadPool.add_task(func() -> void:
		var mask: PackedByteArray = _compute_window_mask(src, w, h, body_only)
		_finish_window_glow.call_deferred(key, w, h, mask))


static func _finish_window_glow(key: String, w: int, h: int, mask: PackedByteArray) -> void:
	var res: Texture2D = _window_texture_from_mask(w, h, mask)
	_window_cache[key] = res
	var cbs: Array = _window_pending.get(key, []) as Array
	_window_pending.erase(key)
	for cb: Variant in cbs:
		var c: Callable = cb as Callable
		if c.is_valid():
			c.call(res)


static func _window_key(tex: Texture2D) -> String:
	if tex == null:
		return ""
	if tex is AtlasTexture and (tex as AtlasTexture).atlas != null:
		return "%s@%s" % [(tex as AtlasTexture).atlas.resource_path, str((tex as AtlasTexture).region)]
	return tex.resource_path


static func _is_layered_body_key(key: String) -> bool:
	var lk: String = key.to_lower()
	return lk.contains("/layered/") and lk.ends_with("_body.png")


static func _window_source_image(tex: Texture2D) -> Image:
	var img: Image = tex.get_image()
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	return img


static func _window_texture_from_mask(w: int, h: int, out_bytes: PackedByteArray) -> Texture2D:
	if out_bytes.is_empty():
		return null
	var out: Image = Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, out_bytes)
	return ImageTexture.create_from_image(out)


## Pure pixel scan (thread-safe): returns RGBA8 glow bytes, or empty when no window pane is found.
static func _compute_window_mask(src_bytes: PackedByteArray, w: int, h: int, body_only: bool = false) -> PackedByteArray:
	var total_px: int = w * h
	var cand: PackedByteArray = PackedByteArray()
	cand.resize(total_px)
	var solid: PackedByteArray = PackedByteArray()
	solid.resize(total_px)
	for idx: int in total_px:
		var bi: int = idx << 2
		var a_b: int = src_bytes[bi + 3]
		if a_b >= 64:
			solid[idx] = 1
		if a_b < 217:
			continue
		var r_b: int = src_bytes[bi]
		var g_b: int = src_bytes[bi + 1]
		var b_b: int = src_bytes[bi + 2]
		var v_b: int = maxi(r_b, maxi(g_b, b_b))
		var blue_pane: bool = b_b > r_b + 10 and b_b * 100 >= g_b * 88 and v_b >= 36 and v_b < 220
		var stained_pane: bool = r_b > g_b + 13 and b_b > g_b + 8 and v_b >= 30 and v_b <= 72
		if blue_pane or stained_pane:
			cand[idx] = 1

	var vis: PackedByteArray = PackedByteArray()
	vis.resize(total_px)
	var out_bytes: PackedByteArray = PackedByteArray()
	out_bytes.resize(total_px * 4)
	var eff_top: int = h
	var eff_bot: int = -1
	for py_i: int in h:
		var row_off: int = py_i * w
		for px_i: int in w:
			if solid[row_off + px_i] != 0:
				if py_i < eff_top:
					eff_top = py_i
				eff_bot = py_i
				break
	var min_allowed_y: int = int(float(h) * 0.44)
	var max_allowed_y: int = int(float(h) * 0.93)
	var min_allowed_x: int = int(float(w) * 0.14)
	var max_allowed_x: int = int(float(w) * 0.86)
	if body_only and eff_bot >= eff_top:
		var eff_h_body: int = eff_bot - eff_top + 1
		min_allowed_y = maxi(0, eff_top + int(float(eff_h_body) * 0.06))
		max_allowed_y = mini(h, eff_bot - 4)
		min_allowed_x = int(float(w) * 0.08)
		max_allowed_x = int(float(w) * 0.92)
	elif eff_bot >= eff_top and eff_bot < h - 16:
		var eff_h: int = eff_bot - eff_top + 1
		min_allowed_y = maxi(0, eff_top + int(float(eff_h) * 0.34))
		max_allowed_y = mini(h, eff_bot - 4)
	var found: bool = false
	var queue: PackedInt32Array = PackedInt32Array()
	var wide_slats: Array[PackedInt32Array] = []
	var normal_pane_count: int = 0

	for sy: int in range(min_allowed_y, max_allowed_y):
		var row_base: int = sy * w
		for sx: int in range(min_allowed_x, max_allowed_x):
			var start_idx: int = row_base + sx
			if cand[start_idx] == 0 or vis[start_idx] != 0:
				continue
			queue.clear()
			queue.append(start_idx)
			vis[start_idx] = 1
			var head_i: int = 0
			var touches_transp: bool = false
			var min_x: int = sx
			var max_x: int = sx
			var min_y: int = sy
			var max_y: int = sy
			var comp_max_b: int = 0
			var comp_max_br: int = 0
			while head_i < queue.size():
				var cur_idx: int = queue[head_i]
				head_i += 1
				var cbi: int = cur_idx << 2
				var cr: int = src_bytes[cbi]
				var cb: int = src_bytes[cbi + 2]
				if cb > comp_max_b:
					comp_max_b = cb
				if cb - cr > comp_max_br:
					comp_max_br = cb - cr
				var cx: int = cur_idx % w
				var cy: int = cur_idx / w
				if cx < min_x:
					min_x = cx
				if cx > max_x:
					max_x = cx
				if cy < min_y:
					min_y = cy
				if cy > max_y:
					max_y = cy
				if cx < 3 or cx >= w - 3 or cy < 3 or cy >= h - 3:
					touches_transp = true
				elif solid[cy * w + (cx - 3)] == 0 or solid[cy * w + (cx + 3)] == 0 or solid[(cy - 3) * w + cx] == 0 or solid[(cy + 3) * w + cx] == 0:
					touches_transp = true
				for dy: int in range(-1, 2):
					for dx: int in range(-1, 2):
						if dx == 0 and dy == 0:
							continue
						var nx: int = cx + dx
						var ny: int = cy + dy
						if nx < 0 or nx >= w or ny < 0 or ny >= h:
							touches_transp = true
							continue
						var nidx: int = ny * w + nx
						if solid[nidx] == 0:
							touches_transp = true
							continue
						if cand[nidx] != 0 and vis[nidx] == 0:
							vis[nidx] = 1
							queue.append(nidx)
			if touches_transp:
				continue
			if min_y < min_allowed_y or max_y > max_allowed_y or min_x < min_allowed_x or max_x > max_allowed_x:
				continue
			var area: int = queue.size()
			var bw: int = max_x - min_x + 1
			var bh: int = max_y - min_y + 1
			if area < 5 or area > 180 or bw < 2 or bw > 22 or bh < 3 or bh > 28:
				continue
			var w_ratio: float = float(bw) / float(bh)
			var h_ratio: float = float(bh) / float(bw)
			if h_ratio > 4.5:
				continue
			if w_ratio > 3.2:
				# Kisi kaca horizontal lebar (mis. 10x3 / 11x3 pada rumah kampung) hanya lolos bila
				# berupa kaca biru cerah (bukan engsel besi kusam) dan berpasangan dengan panel jendela lain.
				if body_only and w_ratio <= 3.8 and comp_max_b >= 140 and comp_max_br >= 55:
					wide_slats.append(queue.duplicate())
				continue
			for pidx: int in queue:
				var obi: int = pidx << 2
				out_bytes[obi] = 255
				out_bytes[obi + 1] = 224
				out_bytes[obi + 2] = 112
				out_bytes[obi + 3] = 235
			normal_pane_count += 1
			found = true

	if normal_pane_count > 0 or wide_slats.size() >= 2:
		for slat: PackedInt32Array in wide_slats:
			for pidx: int in slat:
				var obi: int = pidx << 2
				out_bytes[obi] = 255
				out_bytes[obi + 1] = 224
				out_bytes[obi + 2] = 112
				out_bytes[obi + 3] = 235
			found = true

	if not found:
		return PackedByteArray()
	return out_bytes


static func ensure_occluders_for_body(body: StaticBody2D) -> void:
	if body == null or not is_instance_valid(body):
		return
	var lower_name: String = String(body.name).to_lower()
	if lower_name.contains("border") or lower_name.contains("bound"):
		return
	var shapes: Array[Node] = body.find_children("*", "CollisionShape2D", true, false)
	for node: Node in shapes:
		var collision: CollisionShape2D = node as CollisionShape2D
		if collision == null or collision.disabled or collision.shape == null:
			continue
		if collision.get_node_or_null("LightOccluder") != null:
			continue
		var points: PackedVector2Array = _occluder_points(collision.shape)
		if points.size() < 3:
			continue
		var polygon: OccluderPolygon2D = OccluderPolygon2D.new()
		polygon.polygon = points
		polygon.cull_mode = OccluderPolygon2D.CULL_DISABLED
		var occluder: LightOccluder2D = LightOccluder2D.new()
		occluder.name = "LightOccluder"
		occluder.occluder = polygon
		collision.add_child(occluder)


static func ensure_occluders_near(root: Node, light_positions: Array[Vector2], radius: float = 112.0) -> void:
	if root == null or light_positions.is_empty():
		return
	var radius_sq: float = radius * radius
	var bodies: Array[Node] = root.find_children("*", "StaticBody2D", true, false)
	for node: Node in bodies:
		var body: StaticBody2D = node as StaticBody2D
		if body == null or not body.is_visible_in_tree():
			continue
		var is_near: bool = false
		for light_pos: Vector2 in light_positions:
			if body.global_position.distance_squared_to(light_pos) <= radius_sq:
				is_near = true
				break
		if is_near:
			ensure_occluders_for_body(body)


static func _occluder_points(shape: Shape2D) -> PackedVector2Array:
	if shape is RectangleShape2D:
		var rect: RectangleShape2D = shape as RectangleShape2D
		if maxf(rect.size.x, rect.size.y) > 160.0:
			return PackedVector2Array()
		var half: Vector2 = rect.size * 0.5
		return PackedVector2Array([
			Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
			Vector2(half.x, half.y), Vector2(-half.x, half.y),
		])
	if shape is CircleShape2D:
		var circle: CircleShape2D = shape as CircleShape2D
		if circle.radius > 80.0:
			return PackedVector2Array()
		var circle_points: PackedVector2Array = PackedVector2Array()
		for i: int in 10:
			circle_points.append(Vector2.RIGHT.rotated(TAU * float(i) / 10.0) * circle.radius)
		return circle_points
	if shape is CapsuleShape2D:
		var capsule: CapsuleShape2D = shape as CapsuleShape2D
		if maxf(capsule.radius * 2.0, capsule.height) > 160.0:
			return PackedVector2Array()
		var half_width: float = capsule.radius
		var half_height: float = capsule.height * 0.5
		return PackedVector2Array([
			Vector2(-half_width, -half_height), Vector2(half_width, -half_height),
			Vector2(half_width, half_height), Vector2(-half_width, half_height),
		])
	if shape is ConvexPolygonShape2D:
		return (shape as ConvexPolygonShape2D).points
	return PackedVector2Array()
