class_name NightLightFx
extends RefCounted
## Utilitas bersama efek cahaya malam untuk lampu jalan dan jendela bangunan (cache tekstur gradien & masker jendela).

static var _grad_tex: Texture2D = null
static var _unshaded_mat: CanvasItemMaterial = null
static var _window_cache: Dictionary = {}


static func night_factor(hour: float) -> float:
	if hour >= 19.0 or hour < 5.0:
		return 1.0
	if hour >= 17.5 and hour < 19.0:
		return (hour - 17.5) / 1.5
	if hour >= 5.0 and hour < 6.5:
		return 1.0 - (hour - 5.0) / 1.5
	return 0.0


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


static func is_lit_building_path(path: String) -> bool:
	var lp: String = path.to_lower()
	for kw: String in ["house", "inn", "blacksmith", "temple", "acad", "dorm", "shop", "guild", "tavern"]:
		if lp.contains(kw):
			return true
	return false


static func window_glow_for(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	var key: String = tex.resource_path
	if not key.is_empty() and _window_cache.has(key):
		return _window_cache[key] as Texture2D
	var img: Image = tex.get_image()
	if img == null:
		return null
	var w: int = img.get_width()
	var h: int = img.get_height()
	var out: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var min_y: int = int(float(h) * 0.42)
	var found: bool = false
	for y: int in range(min_y, h):
		for x: int in w:
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.8:
				continue
			# Kaca jendela bernuansa biru/abu-biru sejuk pada dinding bangunan
			if c.b > c.r + 0.06 and c.b >= c.g * 0.92 and c.v > 0.24 and c.v < 0.88:
				out.set_pixel(x, y, Color(1.0, 0.88, 0.44, 0.92))
				found = true
	var res: Texture2D = ImageTexture.create_from_image(out) if found else null
	if not key.is_empty():
		_window_cache[key] = res
	return res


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
