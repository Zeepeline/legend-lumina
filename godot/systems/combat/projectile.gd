class_name Projectile
extends Hitbox

const EMBER_SLIME_ATLAS: Texture2D = preload("res://assets/art/monsters/esh_ember_slime.png")
const EMBER_CELL: float = 24.0
const STONE_GOLEM_ATLAS: Texture2D = preload("res://assets/art/monsters/esh_golem.png")
const GOLEM_CELL_W: float = 204.0
const GOLEM_CELL_H: float = 136.0

var direction: Vector2 = Vector2.RIGHT
var speed: float = 135.0
var lifetime: float = 1.6
var orb_color: Color = Color(1.0, 0.52, 0.14)
var kind: StringName = &"orb"

var _anim_t: float = 0.0
var _exploded: bool = false

@onready var orb_poly: Polygon2D = $Orb


func _ready() -> void:
	monitoring = true
	monitorable = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if orb_poly != null:
		orb_poly.color = orb_color
		orb_poly.visible = false
	if kind == &"golem_rock":
		var proj_cs: CollisionShape2D = get_node_or_null(^"CollisionShape2D") as CollisionShape2D
		if proj_cs != null and proj_cs.shape is CircleShape2D:
			var dup_proj: CircleShape2D = (proj_cs.shape as CircleShape2D).duplicate() as CircleShape2D
			dup_proj.radius = 12.0
			proj_cs.shape = dup_proj
	rotation = direction.angle()
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	queue_redraw()


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	_anim_t += delta
	lifetime -= delta
	queue_redraw()
	if lifetime <= 0.0:
		queue_free()


func _px(x: float, y: float, col: Color, sz: float = 1.0) -> void:
	draw_rect(Rect2(roundf(x), roundf(y), sz, sz), col)


func _draw() -> void:
	if kind == &"ember_orb":
		_draw_ember_orb()
	elif kind == &"orb":
		_draw_pixel_fireball()
	elif kind == &"arrow":
		_draw_pixel_arrow()
	elif kind == &"ice_shard":
		_draw_pixel_ice_shard()
	elif kind == &"wind_blade":
		_draw_pixel_wind_blade()
	elif kind == &"rock":
		_draw_pixel_rock()
	elif kind == &"golem_rock":
		_draw_golem_rock()
	else:
		_draw_pixel_fireball()


func _draw_ember_orb() -> void:
	var frame: int = int(floor(_anim_t * 12.0)) % 4
	var source_rect: Rect2 = Rect2(float(frame) * EMBER_CELL, 9.0 * EMBER_CELL, EMBER_CELL, EMBER_CELL)
	draw_texture_rect_region(EMBER_SLIME_ATLAS, Rect2(-12.0, -12.0, EMBER_CELL, EMBER_CELL), source_rect)


func _draw_golem_rock() -> void:
	var frame: int = int(floor(_anim_t * 10.0)) % 4
	var source_rect: Rect2 = Rect2(float(frame) * GOLEM_CELL_W, 9.0 * GOLEM_CELL_H, GOLEM_CELL_W, GOLEM_CELL_H)
	draw_set_transform(Vector2.ZERO, -rotation, Vector2.ONE)
	draw_texture_rect_region(
		STONE_GOLEM_ATLAS,
		Rect2(-GOLEM_CELL_W * 0.5, -GOLEM_CELL_H * 0.5, GOLEM_CELL_W, GOLEM_CELL_H),
		source_rect
	)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_pixel_fireball() -> void:
	var is_fire: bool = orb_color.r >= orb_color.b + 0.15
	var c_core: Color = Color(1.0, 1.0, 1.0, 1.0)
	var c_hi: Color = Color(1.0, 0.94, 0.40, 1.0) if is_fire else orb_color.lightened(0.55)
	var c_mid: Color = Color(1.0, 0.48, 0.10, 1.0) if is_fire else orb_color
	var c_dark: Color = Color(0.77, 0.17, 0.11, 1.0) if is_fire else orb_color.darkened(0.32)

	# Ekor lidah api S-wave bergaya Saint11 (menggelombang tajam di belakang kepala)
	var wave: float = sin(_anim_t * 24.0)
	var wave2: float = sin(_anim_t * 24.0 + 1.8)
	var tail_pts: Array[Vector2] = [
		Vector2(-4.0, roundf(wave * 1.1)),
		Vector2(-6.0, roundf(wave * 1.6)),
		Vector2(-8.0, roundf(wave2 * 1.8)),
		Vector2(-10.0, roundf(-wave * 1.5)),
	]
	for i: int in tail_pts.size():
		var tp: Vector2 = tail_pts[i]
		if i == 0:
			_px(tp.x, tp.y - 2.0, c_mid, 1.0)
			_px(tp.x, tp.y - 1.0, c_hi, 2.0)
			_px(tp.x, tp.y + 1.0, c_mid, 1.0)
		elif i == 1:
			_px(tp.x, tp.y - 1.0, c_mid, 2.0)
			_px(tp.x, tp.y, c_hi, 1.0)
		elif i == 2:
			_px(tp.x, tp.y, c_dark, 2.0)
			_px(tp.x, tp.y, c_mid, 1.0)
		else:
			_px(tp.x, tp.y, c_dark, 1.0)

	# Percikan bara api 1-px lepas di belakang ekor
	var e1_y: float = roundf(sin(_anim_t * 19.0 + 0.5) * 3.0)
	var e2_y: float = roundf(cos(_anim_t * 21.0 + 1.2) * 3.2)
	_px(-12.0 - fposmod(_anim_t * 26.0, 4.0), e1_y, c_mid, 1.0)
	_px(-9.0 - fposmod(_anim_t * 20.0 + 2.0, 5.0), e2_y, c_dark, 1.0)

	# Kepala bola api berlapis piksel tajam (Merah tepi -> Oranye -> Kuning -> Putih inti)
	draw_rect(Rect2(-3.0, -3.0, 7.0, 6.0), c_dark)
	draw_rect(Rect2(-2.0, -4.0, 5.0, 8.0), c_dark)
	draw_rect(Rect2(-3.0, -2.0, 8.0, 4.0), c_mid)
	draw_rect(Rect2(-2.0, -3.0, 6.0, 6.0), c_mid)
	draw_rect(Rect2(-1.0, -2.0, 5.0, 4.0), c_hi)
	draw_rect(Rect2(0.0, -1.0, 3.0, 2.0), c_core)
	_px(4.0, 0.0, c_hi, 1.0)


func _draw_pixel_arrow() -> void:
	var c_wood: Color = Color(0.58, 0.34, 0.16, 1.0)
	var c_tip: Color = Color(0.86, 0.92, 0.98, 1.0)
	var c_fletch: Color = Color(0.96, 0.96, 0.92, 1.0)
	draw_rect(Rect2(-7.0, -1.0, 11.0, 2.0), c_wood)
	draw_rect(Rect2(-7.0, -2.0, 3.0, 1.0), c_fletch)
	draw_rect(Rect2(-7.0, 1.0, 3.0, 1.0), c_fletch)
	draw_rect(Rect2(3.0, -2.0, 2.0, 4.0), c_tip)
	draw_rect(Rect2(5.0, -1.0, 3.0, 2.0), Color.WHITE)


func _draw_pixel_ice_shard() -> void:
	var c_edge: Color = Color(0.28, 0.72, 0.98, 1.0)
	var c_mid: Color = Color(0.68, 0.94, 1.0, 1.0)
	draw_rect(Rect2(-6.0, -1.0, 14.0, 2.0), c_edge)
	draw_rect(Rect2(-3.0, -2.0, 9.0, 4.0), c_edge)
	draw_rect(Rect2(-2.0, -1.0, 9.0, 2.0), c_mid)
	draw_rect(Rect2(1.0, -1.0, 6.0, 1.0), Color.WHITE)
	_px(8.0, 0.0, Color.WHITE, 1.0)
	_px(-8.0, roundf(sin(_anim_t * 20.0) * 1.5), c_mid, 1.0)


func _draw_pixel_wind_blade() -> void:
	var c_edge: Color = Color(0.64, 0.92, 1.0, 1.0)
	draw_rect(Rect2(2.0, -6.0, 3.0, 12.0), c_edge)
	draw_rect(Rect2(4.0, -4.0, 2.0, 8.0), Color.WHITE)
	draw_rect(Rect2(0.0, -8.0, 3.0, 3.0), c_edge)
	draw_rect(Rect2(0.0, 5.0, 3.0, 3.0), c_edge)
	_px(-2.0, -8.0, Color.WHITE, 1.0)
	_px(-2.0, 7.0, Color.WHITE, 1.0)


func _draw_pixel_rock() -> void:
	var c_dark: Color = Color(0.42, 0.35, 0.27, 1.0)
	var c_mid: Color = Color(0.60, 0.51, 0.40, 1.0)
	var c_hi: Color = Color(0.76, 0.68, 0.56, 1.0)
	draw_rect(Rect2(-4.0, -3.0, 9.0, 7.0), c_dark)
	draw_rect(Rect2(-3.0, -4.0, 7.0, 9.0), c_dark)
	draw_rect(Rect2(-3.0, -3.0, 7.0, 6.0), c_mid)
	draw_rect(Rect2(-2.0, -3.0, 4.0, 2.0), c_hi)


func _trigger_impact_vfx() -> void:
	if _exploded or get_parent() == null:
		return
	_exploded = true
	if kind == &"orb" or kind == &"ember_orb":
		if status_effect == &"poison" or (orb_color.g > orb_color.r + 0.12 and orb_color.g > orb_color.b + 0.12):
			SlashVfx.spawn_impact(get_parent(), global_position, false, direction, "", &"poison")
		else:
			SlashVfx.spawn_fire_explosion(get_parent(), global_position, orb_color)
	elif kind == &"ice_shard":
		SlashVfx.spawn_impact(get_parent(), global_position, false, direction, "spear", &"freeze")
	elif kind == &"wind_blade":
		SlashVfx.spawn_impact(get_parent(), global_position, false, direction, "sword", status_effect)
	elif kind == &"rock":
		SlashVfx.spawn_impact(get_parent(), global_position, false, direction, "axe", status_effect)
	elif kind == &"arrow":
		SlashVfx.spawn_impact(get_parent(), global_position, false, direction, "spear", status_effect)
	else:
		SlashVfx.spawn_impact(get_parent(), global_position, false, direction, weapon_type, element_id if element_id != &"" else status_effect)


func _on_body_entered(_body: Node2D) -> void:
	_trigger_impact_vfx()
	queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox and area.get_parent() != source:
		_trigger_impact_vfx()
		call_deferred(&"queue_free")
