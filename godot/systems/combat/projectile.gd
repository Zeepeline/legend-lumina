class_name Projectile
extends Hitbox

const EMBER_SLIME_ATLAS: Texture2D = preload("res://assets/art/monsters/esh_ember_slime.png")
const EMBER_CELL: float = 24.0
const STONE_GOLEM_ATLAS: Texture2D = preload("res://assets/art/monsters/esh_golem.png")
const GOLEM_CELL_W: float = 204.0
const GOLEM_CELL_H: float = 136.0

@export var grants_mp_on_hit: bool = false

var direction: Vector2 = Vector2.RIGHT
var speed: float = 135.0
var lifetime: float = 1.6
var orb_color: Color = Color(1.0, 0.52, 0.14)
var kind: StringName = &"orb":
	set(value):
		kind = value
		_apply_visual_readability()
var pierce_count: int = 0
var homing_strength: float = 0.0

var _anim_t: float = 0.0
var _exploded: bool = false
var _locked_target_id: int = 0
var _pierced_ids: Dictionary = {}

@onready var orb_poly: Polygon2D = get_node_or_null(^"Orb") as Polygon2D


func _init() -> void:
	material = NightLightFx.unshaded_material()


func _ready() -> void:
	monitoring = true
	monitorable = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_apply_visual_readability()
	if orb_poly != null:
		orb_poly.color = orb_color
		orb_poly.visible = false
	if kind == &"golem_rock":
		var proj_cs: CollisionShape2D = get_node_or_null(^"CollisionShape2D") as CollisionShape2D
		if proj_cs != null and proj_cs.shape is CircleShape2D:
			var dup_proj: CircleShape2D = (proj_cs.shape as CircleShape2D).duplicate() as CircleShape2D
			dup_proj.radius = 12.0
			proj_cs.shape = dup_proj
	_sync_hit_metadata()
	rotation = direction.angle() if direction.is_finite() else 0.0
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	queue_redraw()


static func _is_night_or_cave() -> bool:
	return GameStateStore.ref != null and (
		GameStateStore.ref.is_dark_cave
		or NightLightFx.night_factor(GameStateStore.ref.world_hour) > 0.25
	)


func _apply_visual_readability() -> void:
	material = NightLightFx.unshaded_material()
	if kind == &"rock" or kind == &"golem_rock":
		self_modulate = Color(0.80, 0.82, 0.90, 1.0) if _is_night_or_cave() else Color.WHITE
	else:
		self_modulate = Color.WHITE


## Mengembalikan true bila proyektil berasal dari musuh atau menargetkan pemain.
func is_enemy_projectile() -> bool:
	if source != null:
		if source.is_in_group(&"player"):
			return false
		if source.is_in_group(&"enemies"):
			return true
	return (collision_layer & 32) != 0 or (collision_mask & 2) != 0


func _sync_projectile_group() -> void:
	if is_enemy_projectile():
		if not is_in_group(&"enemy_projectiles"):
			add_to_group(&"enemy_projectiles")
	elif is_in_group(&"enemy_projectiles"):
		remove_from_group(&"enemy_projectiles")


## Menyelaraskan metadata hantaman (weapon_type, push_direction) agar selalu akurat saat menembus/melacak musuh.
func _sync_hit_metadata() -> void:
	if direction.is_finite() and direction.length_squared() > 0.0001:
		direction = direction.normalized()
		push_direction = direction
	elif push_direction.is_finite() and push_direction.length_squared() > 0.0001:
		direction = push_direction.normalized()
		push_direction = direction
	_sync_projectile_group()
	var is_enemy_proj: bool = is_enemy_projectile()
	if not is_enemy_proj:
		if kind == &"arrow" or kind == &"piercing_arrow":
			if weapon_type.strip_edges().is_empty() or weapon_type == "spear":
				weapon_type = "bow"
		elif kind == &"arcane_orb":
			if weapon_type.strip_edges().is_empty():
				weapon_type = "staff"
		elif kind == &"ice_shard" and weapon_type.strip_edges().is_empty() and source != null and source.is_in_group(&"player"):
			weapon_type = "staff"


## Skala feedback kamera/hitstop agar proyektil penembus (pierce) tidak memicu shake beruntun berlebihan.
func get_hit_feedback_scale() -> float:
	var hit_count: int = maxi(_hit_ids.size(), _pierced_ids.size())
	if hit_count <= 1:
		return 1.0
	if hit_count == 2:
		return 0.35
	return 0.18


func _physics_process(delta: float) -> void:
	if not is_finite(delta) or not direction.is_finite() or not is_finite(speed):
		queue_free()
		return
	if _exploded:
		return
	if DialogueBox.ref != null and DialogueBox.ref.visible:
		return
	if kind == &"rock" or kind == &"golem_rock":
		_apply_visual_readability()
	if homing_strength > 0.0 and is_finite(homing_strength):
		_apply_homing(delta)
	position += direction * speed * delta
	_anim_t = fmod(_anim_t + delta, TAU * 60.0)
	lifetime -= delta
	queue_redraw()
	if lifetime <= 0.0:
		queue_free()


## Pelacakan halus ke musuh terdekat di depan arah terbang proyektil pemain.
func _apply_homing(delta: float) -> void:
	if source != null and source.is_in_group(&"enemies"):
		return
	if not is_inside_tree() or get_tree() == null:
		return
	var dir_norm: Vector2 = direction.normalized() if direction.length_squared() > 0.0001 else Vector2.RIGHT
	var max_dist_sq: float = 165.0 * 165.0
	var best_dist_sq: float = max_dist_sq
	var best_dir: Vector2 = Vector2.ZERO
	var found: bool = false
	for node: Node in get_tree().get_nodes_in_group(&"enemies"):
		if not (node is Node2D) or not is_instance_valid(node):
			continue
		var enemy: Node2D = node as Node2D
		if enemy == source or not enemy.visible or not enemy.is_inside_tree():
			continue
		if _hit_ids.has(enemy.get_instance_id()) or _pierced_ids.has(enemy.get_instance_id()):
			continue
		var to_target: Vector2 = enemy.global_position - global_position
		var dist_sq: float = to_target.length_squared()
		if dist_sq < 1.0 or dist_sq > best_dist_sq:
			continue
		var candidate_dir: Vector2 = to_target / sqrt(dist_sq)
		if dir_norm.dot(candidate_dir) <= 0.25:
			continue
		best_dist_sq = dist_sq
		best_dir = candidate_dir
		found = true
	if found:
		var angle_diff: float = dir_norm.angle_to(best_dir)
		var max_turn: float = homing_strength * delta
		direction = dir_norm.rotated(clampf(angle_diff, -max_turn, max_turn)).normalized()
		push_direction = direction
		rotation = direction.angle()


func _px(x: float, y: float, col: Color, sz: float = 1.0) -> void:
	draw_rect(Rect2(roundf(x), roundf(y), sz, sz), col)


func _draw() -> void:
	if not is_finite(_anim_t):
		return
	if kind == &"ember_orb":
		_draw_ember_orb()
	elif kind == &"orb":
		_draw_pixel_fireball()
	elif kind == &"arrow":
		_draw_pixel_arrow()
	elif kind == &"piercing_arrow":
		_draw_piercing_arrow()
	elif kind == &"arcane_orb":
		_draw_arcane_orb()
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
	var rot_inv: float = -rotation if is_finite(rotation) else 0.0
	draw_set_transform(Vector2.ZERO, rot_inv, Vector2.ONE)
	if _is_night_or_cave():
		draw_texture_rect_region(
			STONE_GOLEM_ATLAS,
			Rect2(-GOLEM_CELL_W * 0.5, -GOLEM_CELL_H * 0.5 - 1.0, GOLEM_CELL_W, GOLEM_CELL_H),
			source_rect,
			Color(1.0, 1.0, 1.0, 0.85)
		)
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

	# Ekor lidah api S-wave bergaya Saint11 (zero-alloc stack unroll, tanpa Array per frame)
	var wave: float = sin(_anim_t * 24.0)
	var wave2: float = sin(_anim_t * 24.0 + 1.8)
	var ty0: float = roundf(wave * 1.1)
	_px(-4.0, ty0 - 2.0, c_mid, 1.0)
	_px(-4.0, ty0 - 1.0, c_hi, 2.0)
	_px(-4.0, ty0 + 1.0, c_mid, 1.0)

	var ty1: float = roundf(wave * 1.6)
	_px(-6.0, ty1 - 1.0, c_mid, 2.0)
	_px(-6.0, ty1, c_hi, 1.0)

	var ty2: float = roundf(wave2 * 1.8)
	_px(-8.0, ty2, c_dark, 2.0)
	_px(-8.0, ty2, c_mid, 1.0)

	var ty3: float = roundf(-wave * 1.5)
	_px(-10.0, ty3, c_dark, 1.0)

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
	var c_wood_hi: Color = Color(0.76, 0.50, 0.28, 1.0)
	var c_tip: Color = Color(0.86, 0.92, 0.98, 1.0)
	var c_fletch: Color = Color(0.96, 0.96, 0.92, 1.0)
	var c_trail: Color = Color(0.84, 0.94, 1.0, 0.54)
	var c_glint: Color = Color(0.92, 0.98, 1.0, 0.94)
	# Garis jejak angin tipis di belakang ekor panah agar terbaca tajam di Gua Batu / Hutan Dalam malam
	var s1: float = roundf(fposmod(_anim_t * 30.0, 3.0))
	var s2: float = roundf(fposmod(_anim_t * 24.0 + 1.5, 3.0))
	draw_rect(Rect2(-12.0 - s1, -1.0, 4.0, 1.0), c_trail)
	draw_rect(Rect2(-11.0 - s2, 1.0, 3.0, 1.0), Color(0.76, 0.90, 1.0, 0.40))
	# Batang kayu + tepi terang tipis + bulu ekor
	draw_rect(Rect2(-7.0, -1.0, 11.0, 2.0), c_wood)
	draw_rect(Rect2(-4.0, -1.0, 7.0, 1.0), c_wood_hi)
	draw_rect(Rect2(-7.0, -2.0, 3.0, 1.0), c_fletch)
	draw_rect(Rect2(-7.0, 1.0, 3.0, 1.0), c_fletch)
	# Mata panah baja + glint mata panah terang 1-2 px
	draw_rect(Rect2(3.0, -2.0, 2.0, 4.0), c_tip)
	draw_rect(Rect2(5.0, -1.0, 3.0, 2.0), Color.WHITE)
	_px(8.0, 0.0, Color.WHITE, 1.0)
	var glint_wide: bool = int(floor(_anim_t * 18.0)) % 2 == 0
	draw_rect(Rect2(6.0, -2.0, 2.0 if glint_wide else 1.0, 1.0), c_glint)
	draw_rect(Rect2(6.0, 1.0, 1.0, 1.0), c_glint)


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
	var rot_inv: float = -rotation if is_finite(rotation) else 0.0
	draw_set_transform(Vector2.ZERO, rot_inv, Vector2.ONE)
	draw_rect(Rect2(-4.0, -3.0, 9.0, 7.0), c_dark)
	draw_rect(Rect2(-3.0, -4.0, 7.0, 9.0), c_dark)
	draw_rect(Rect2(-3.0, -3.0, 7.0, 6.0), c_mid)
	draw_rect(Rect2(-2.0, -3.0, 4.0, 2.0), c_hi)
	if _is_night_or_cave():
		var c_rim: Color = Color(0.94, 0.95, 1.0, 0.96)
		draw_rect(Rect2(-3.0, -4.0, 7.0, 1.0), c_rim)
		_px(-4.0, -3.0, c_rim, 1.0)
		_px(4.0, -3.0, c_rim, 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Panah angin penembus bercahaya cyan-putih dengan cincin pusaran & ekor streak tipis.
func _draw_piercing_arrow() -> void:
	var c_outer: Color = Color(0.28, 0.80, 0.98, 0.90)
	var c_cyan: Color = Color(0.56, 0.95, 1.0, 1.0)
	var c_white: Color = Color(1.0, 1.0, 1.0, 1.0)
	var c_trail: Color = Color(0.46, 0.90, 1.0, 0.58)

	# Ekor streak angin tipis di belakang pangkal panah
	var s1: float = fposmod(_anim_t * 36.0, 3.0)
	var s2: float = fposmod(_anim_t * 30.0 + 1.5, 3.0)
	draw_rect(Rect2(roundf(-15.0 - s1), -1.0, 4.0, 1.0), c_trail)
	draw_rect(Rect2(roundf(-14.0 - s2), 1.0, 3.0, 1.0), c_trail)
	_px(-12.0, roundf(sin(_anim_t * 28.0) * 1.5), c_outer, 1.0)

	# Batang panah bercahaya cyan-putih memanjang (-11..+8 px)
	draw_rect(Rect2(-11.0, -1.0, 17.0, 2.0), c_outer)
	draw_rect(Rect2(-10.0, -1.0, 16.0, 2.0), c_cyan)
	draw_rect(Rect2(-9.0, 0.0, 15.0, 1.0), c_white)

	# Bulu ekor angin di pangkal (-11..-8 px)
	draw_rect(Rect2(-11.0, -2.0, 3.0, 1.0), c_cyan)
	draw_rect(Rect2(-11.0, 1.0, 3.0, 1.0), c_cyan)
	_px(-11.0, -3.0, c_outer, 1.0)
	_px(-11.0, 2.0, c_outer, 1.0)

	# 2 cincin pusaran angin kecil di sekeliling batang
	var ring_shift: float = fposmod(_anim_t * 22.0, 3.0)
	for r_idx: int in 2:
		var rx: float = roundf((-5.0 if r_idx == 0 else 1.0) - ring_shift * 0.5)
		var ry: float = roundf(sin(_anim_t * 26.0 + float(r_idx) * 2.4) * 1.0)
		draw_rect(Rect2(rx, -4.0 + ry, 1.0, 2.0), c_outer)
		_px(rx + 1.0, -3.0 + ry, c_white, 1.0)
		draw_rect(Rect2(rx, 2.0 + ry, 1.0, 2.0), c_outer)
		_px(rx - 1.0, 2.0 + ry, c_cyan, 1.0)

	# Ujung panah tajam bercahaya hingga +8 px
	draw_rect(Rect2(3.0, -2.0, 3.0, 4.0), c_cyan)
	draw_rect(Rect2(5.0, -1.0, 3.0, 2.0), c_white)
	_px(8.0, 0.0, c_white, 1.0)


## Bola kristal Lumina inti putih, cincin ungu-emas berdenyut, dan 3 bintang mengorbit.
func _draw_arcane_orb() -> void:
	var c_violet_dark: Color = Color(0.46, 0.22, 0.78, 0.92)
	var c_violet: Color = Color(0.72, 0.42, 1.0, 1.0)
	var c_gold: Color = Color(1.0, 0.88, 0.40, 1.0)
	var c_core: Color = Color(1.0, 1.0, 1.0, 1.0)

	# Cincin ungu-emas berdenyut di sekitar kristal
	var pulse: float = 0.5 + 0.5 * sin(_anim_t * 14.0)
	var ring_col: Color = c_violet.lerp(c_gold, pulse)
	var corner_col: Color = c_gold if pulse > 0.5 else c_violet_dark
	var r_out: float = 5.0 if pulse > 0.65 else 4.0
	draw_rect(Rect2(-r_out, -2.0, 1.0, 4.0), ring_col)
	draw_rect(Rect2(r_out - 1.0, -2.0, 1.0, 4.0), ring_col)
	draw_rect(Rect2(-2.0, -r_out, 4.0, 1.0), ring_col)
	draw_rect(Rect2(-2.0, r_out - 1.0, 4.0, 1.0), ring_col)
	_px(-r_out + 1.0, -r_out + 1.0, corner_col, 1.0)
	_px(r_out - 2.0, -r_out + 1.0, corner_col, 1.0)
	_px(-r_out + 1.0, r_out - 2.0, corner_col, 1.0)
	_px(r_out - 2.0, r_out - 2.0, corner_col, 1.0)

	# Bola kristal Lumina berlapis dengan inti putih terang
	draw_rect(Rect2(-3.0, -2.0, 6.0, 4.0), c_violet_dark)
	draw_rect(Rect2(-2.0, -3.0, 4.0, 6.0), c_violet_dark)
	draw_rect(Rect2(-2.0, -2.0, 4.0, 4.0), c_violet)
	draw_rect(Rect2(-2.0, -1.0, 4.0, 2.0), c_gold)
	draw_rect(Rect2(-1.0, -2.0, 2.0, 4.0), c_gold)
	draw_rect(Rect2(-1.0, -1.0, 2.0, 2.0), c_core)

	# 3 bintang piksel mengorbit di sekeliling bola kristal
	var orbit_r: float = 6.5 + 0.8 * sin(_anim_t * 10.0)
	for i: int in 3:
		var ang: float = _anim_t * 7.5 + float(i) * (TAU / 3.0)
		var sx: float = roundf(cos(ang) * orbit_r) - 1.0
		var sy: float = roundf(sin(ang) * orbit_r) - 1.0
		var star_col: Color = c_gold if (i % 2 == 0) else c_violet
		_px(sx, sy, c_core, 1.0)
		_px(sx - 1.0, sy, star_col, 1.0)
		_px(sx + 1.0, sy, star_col, 1.0)
		_px(sx, sy - 1.0, star_col, 1.0)
		_px(sx, sy + 1.0, star_col, 1.0)


func _spawn_impact_vfx() -> void:
	if get_parent() == null:
		return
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
		var arrow_wtype: String = weapon_type if not weapon_type.strip_edges().is_empty() else "bow"
		SlashVfx.spawn_impact(get_parent(), global_position, is_crit, direction, arrow_wtype, element_id if element_id != &"" else status_effect)
	elif kind == &"piercing_arrow":
		SlashVfx.spawn_impact(get_parent(), global_position, is_crit, direction, "bow", element_id if element_id != &"" else status_effect)
	elif kind == &"arcane_orb":
		SlashVfx.spawn_impact(get_parent(), global_position, is_crit, direction, "staff", element_id if element_id != &"" else status_effect)
	else:
		SlashVfx.spawn_impact(get_parent(), global_position, is_crit, direction, weapon_type, element_id if element_id != &"" else status_effect)


func can_hit(target: Node) -> bool:
	if target == null or target == source or target.has_method(&"chop_hit"):
		return false
	var target_id: int = target.get_instance_id()
	if _hit_ids.has(target_id):
		return false
	if _exploded:
		return _locked_target_id != 0 and target_id == _locked_target_id
	return true


func register_hit(target: Node) -> void:
	if target == null or target.has_method(&"chop_hit"):
		return
	var target_id: int = target.get_instance_id()
	if _hit_ids.has(target_id):
		return
	super.register_hit(target)
	_sync_hit_metadata()
	_pierced_ids[target_id] = true
	if _exploded:
		return
	if pierce_count > 0:
		pierce_count -= 1
		_spawn_impact_vfx()
		return
	_locked_target_id = target_id
	_stop_non_pierce()


func _stop_non_pierce() -> void:
	_trigger_impact_vfx()
	set_deferred(&"monitorable", false)
	set_deferred(&"monitoring", false)
	call_deferred(&"queue_free")


func _trigger_impact_vfx() -> void:
	if _exploded:
		return
	_exploded = true
	if get_parent() != null:
		_spawn_impact_vfx()


func _on_body_entered(body: Node2D) -> void:
	if _exploded or body == source:
		return
	if body != null:
		var hb_node: Hurtbox = body.get_node_or_null(^"Hurtbox") as Hurtbox
		if hb_node != null and not hb_node.is_invulnerable():
			var body_id: int = body.get_instance_id()
			if pierce_count > 0 or _hit_ids.has(body_id) or _pierced_ids.has(body_id):
				return
			if _locked_target_id == 0:
				_locked_target_id = body_id
			_stop_non_pierce()
			return
	_stop_non_pierce()


func _on_area_entered(area: Area2D) -> void:
	if _exploded or not (area is Hurtbox):
		return
	var hurtbox: Hurtbox = area as Hurtbox
	var target: Node = hurtbox.get_parent()
	if target == null or target == source or target.has_method(&"chop_hit") or hurtbox.is_invulnerable():
		return
	# Biarkan Hurtbox._on_area_entered memanggil can_hit() + register_hit()
	# agar pengurangan pierce_count & penandaan tembus tidak pernah mendahului damage.
	_sync_hit_metadata()
