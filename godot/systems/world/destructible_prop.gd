class_name DestructibleProp
extends Node2D
## Objek lingkungan yang bisa ditebas/dihancurkan (R-03, ala Zelda: Minish Cap):
## guci terakota ("pot"), peti kayu kecil ("crate"), dan semak liar ("bush").
## Bereaksi terhadap MeleeHitbox & Projectile pemain melalui Hurtbox (layer 4, mask 16),
## menampilkan squash-stretch, kilat putih, serpihan piksel, bekas pecahan di tanah,
## serta peluang drop koin/HP/madu ringan.

const POT_TEX: Texture2D = preload("res://assets/art/props/pot.png")
const CRATE_TEX: Texture2D = preload("res://assets/art/props/prop_crate_small.png")
const BUSH_TEX: Texture2D = preload("res://assets/art/nature/bush_berry.png")
const BUSH_ALT_TEX: Texture2D = preload("res://assets/art/nature/bush_green.png")
const CRACKED_WALL_TEX: Texture2D = preload("res://assets/art/props/prop_cracked_boulder.png")

@export_enum("pot", "crate", "bush", "cracked_wall") var prop_kind: String = "pot"
@export var is_cave_variant: bool = false
@export var persist_flag: StringName = &""
@export var hits_required: int = 1

var _sprite: Sprite2D = null
var _base_sprite_pos: Vector2 = Vector2.ZERO
var _hurt_tween: Tween = null
var _break_tween: Tween = null
var _debris_tween: Tween = null
var _shadow: Polygon2D = null
var _body: StaticBody2D = null
var _hurtbox: Hurtbox = null
var _broken: bool = false
var _hits_taken: int = 0
var _linked_secret: Node2D = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func link_hidden_secret(secret_node: Node2D) -> void:
	_linked_secret = secret_node
	if _linked_secret != null:
		_set_secret_revealed(_linked_secret, _broken)


func _set_secret_revealed(n: Node2D, show_now: bool) -> void:
	if n == null or not is_instance_valid(n):
		return
	n.visible = show_now
	if n is CollisionObject2D:
		(n as CollisionObject2D).set_deferred(&"collision_layer", 1 if show_now else 0)
	for ch: Node in n.get_children():
		if ch is Area2D:
			(ch as Area2D).set_deferred(&"collision_layer", 64 if show_now else 0)
			(ch as Area2D).set_deferred(&"monitoring", show_now)
			(ch as Area2D).set_deferred(&"monitorable", show_now)


func configure(kind: String, cave_variant: bool = false, flag_name: StringName = &"", req_hits: int = -1) -> void:
	prop_kind = kind
	is_cave_variant = cave_variant
	persist_flag = flag_name
	if req_hits > 0:
		hits_required = req_hits
	else:
		hits_required = 2 if kind == "cracked_wall" else 1


func is_broken() -> bool:
	return _broken


func _enter_tree() -> void:
	if _hurtbox != null and is_instance_valid(_hurtbox) and not _broken:
		if not _hurtbox.hurt.is_connected(_on_hurt):
			_hurtbox.hurt.connect(_on_hurt)


func _ready() -> void:
	add_to_group(&"destructibles")
	_rng.randomize()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if not String(persist_flag).is_empty() and GameStateStore.ref != null and bool(GameStateStore.ref.get_flag(persist_flag, false)):
		_broken = true
		if _linked_secret != null:
			_set_secret_revealed(_linked_secret, true)
		queue_redraw()
		return
	if _linked_secret != null:
		_set_secret_revealed(_linked_secret, false)
	_build_visuals()
	_build_physics()


func _kill_all_tweens() -> void:
	if _hurt_tween != null and _hurt_tween.is_valid():
		_hurt_tween.kill()
	_hurt_tween = null
	if _break_tween != null and _break_tween.is_valid():
		_break_tween.kill()
	_break_tween = null
	if _debris_tween != null and _debris_tween.is_valid():
		_debris_tween.kill()
	_debris_tween = null


func _exit_tree() -> void:
	_kill_all_tweens()
	if _hurtbox != null and is_instance_valid(_hurtbox):
		if _hurtbox.hurt.is_connected(_on_hurt):
			_hurtbox.hurt.disconnect(_on_hurt)


func _build_visuals() -> void:
	_shadow = Polygon2D.new()
	_shadow.name = "Shadow"
	_shadow.z_index = -1
	_shadow.color = Color(0.05, 0.04, 0.03, 0.28)
	var rx: float = 11.0 if prop_kind == "cracked_wall" else (8.0 if prop_kind == "bush" else 6.5)
	var ry: float = 4.5 if prop_kind == "cracked_wall" else (3.2 if prop_kind == "bush" else 2.6)
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 12:
		var ang: float = (float(i) / 12.0) * TAU
		pts.append(Vector2(cos(ang) * rx, sin(ang) * ry))
	_shadow.polygon = pts
	add_child(_shadow)

	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	match prop_kind:
		"cracked_wall":
			_sprite.texture = CRACKED_WALL_TEX
			_sprite.offset = Vector2(0.0, -10.0)
		"crate":
			_sprite.texture = CRATE_TEX
			_sprite.offset = Vector2(0.0, -7.0)
		"bush":
			_sprite.texture = BUSH_TEX if (_rng.randf() < 0.55) else BUSH_ALT_TEX
			_sprite.offset = Vector2(0.0, -8.0)
		_:
			_sprite.texture = POT_TEX
			_sprite.offset = Vector2(0.0, -6.0)
	add_child(_sprite)
	_base_sprite_pos = _sprite.position


func _build_physics() -> void:
	if prop_kind == "pot" or prop_kind == "crate" or prop_kind == "cracked_wall":
		_body = StaticBody2D.new()
		_body.name = "SolidBody"
		_body.collision_layer = 1
		_body.collision_mask = 0
		var bcs: CollisionShape2D = CollisionShape2D.new()
		var bsh: RectangleShape2D = RectangleShape2D.new()
		if prop_kind == "cracked_wall":
			bsh.size = Vector2(18.0, 14.0)
			bcs.position = Vector2(0.0, -5.0)
		else:
			bsh.size = Vector2(12.0, 8.0) if prop_kind == "crate" else Vector2(10.0, 7.0)
			bcs.position = Vector2(0.0, -3.0)
		bcs.shape = bsh
		_body.add_child(bcs)
		add_child(_body)

	_hurtbox = Hurtbox.new()
	_hurtbox.name = "Hurtbox"
	_hurtbox.collision_layer = 4
	_hurtbox.collision_mask = 16
	var hcs: CollisionShape2D = CollisionShape2D.new()
	var hsh: CircleShape2D = CircleShape2D.new()
	hsh.radius = 16.0 if prop_kind == "cracked_wall" else 12.0
	hcs.shape = hsh
	hcs.position = Vector2(0.0, -8.0 if prop_kind == "cracked_wall" else -6.0)
	_hurtbox.add_child(hcs)
	if not _hurtbox.hurt.is_connected(_on_hurt):
		_hurtbox.hurt.connect(_on_hurt)
	add_child(_hurtbox)


func _on_hurt(hb: Hitbox) -> void:
	if _broken:
		return
	_hits_taken += 1
	if get_parent() != null and DisplayServer.get_name() != "headless":
		var hit_dir: Vector2 = Vector2.RIGHT
		if hb != null and is_instance_valid(hb):
			var d: Vector2 = global_position - hb.global_position
			if d.length_squared() > 0.01:
				hit_dir = d.normalized()
		SlashVfx.spawn_impact(get_parent(), global_position + Vector2(0.0, -6.0), _hits_taken >= hits_required and prop_kind == "cracked_wall", hit_dir)
	if _hits_taken < hits_required:
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"hit", &"SFX", -4.0)
		if _hurt_tween != null and _hurt_tween.is_valid():
			_hurt_tween.kill()
		_hurt_tween = null
		if _sprite != null:
			_sprite.position = _base_sprite_pos
		if _sprite != null and is_inside_tree():
			_sprite.modulate = Color(1.65, 1.75, 1.9, 1.0)
			_hurt_tween = create_tween()
			_hurt_tween.set_ignore_time_scale(true)
			_hurt_tween.tween_property(_sprite, "position:x", _base_sprite_pos.x + 2.0, 0.03)
			_hurt_tween.tween_property(_sprite, "position:x", _base_sprite_pos.x - 2.0, 0.03)
			_hurt_tween.tween_property(_sprite, "position:x", _base_sprite_pos.x, 0.03)
			_hurt_tween.parallel().tween_property(_sprite, "modulate", Color(1.15, 1.15, 1.2, 1.0), 0.10)
		return
	break_prop()


## Menghancurkan prop dan mengembalikan kode drop ("gold", "heal", "item", atau "none").
func break_prop(forced_roll: float = -1.0) -> StringName:
	if _broken:
		return &"none"
	_broken = true
	if not String(persist_flag).is_empty() and GameStateStore.ref != null:
		GameStateStore.ref.set_flag(persist_flag, true)
	if _hurtbox != null:
		_hurtbox.set_invulnerable(true)
	if _body != null:
		_body.set_deferred(&"collision_layer", 0)
		for ch: Node in _body.get_children():
			if ch is CollisionShape2D:
				(ch as CollisionShape2D).set_deferred(&"disabled", true)

	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		var sfx_id: StringName = &"bush_cut" if prop_kind == "bush" else &"pot_break"
		AudioService.ref.play_sfx_id(sfx_id, &"SFX", -4.0 if prop_kind == "cracked_wall" else -5.0)
	if prop_kind == "cracked_wall":
		if _linked_secret != null:
			_set_secret_revealed(_linked_secret, true)
		if get_parent() != null and DisplayServer.get_name() != "headless":
			SlashVfx.spawn_enemy_death_vfx(get_parent(), global_position + Vector2(0.0, -8.0), &"stone", false)
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_cracked_wall_broken"))

	_play_break_fx()
	queue_redraw()
	return _grant_micro_drop(forced_roll)


func _play_break_fx() -> void:
	if _hurt_tween != null and _hurt_tween.is_valid():
		_hurt_tween.kill()
	_hurt_tween = null
	if _break_tween != null and _break_tween.is_valid():
		_break_tween.kill()
	_break_tween = null
	if _sprite != null:
		_sprite.position = _base_sprite_pos
	if _sprite != null and is_inside_tree():
		_sprite.modulate = Color(1.9, 1.85, 1.65, 1.0)
		_break_tween = create_tween()
		_break_tween.set_ignore_time_scale(true)
		_break_tween.tween_property(_sprite, "scale", Vector2(1.28, 0.72), 0.06)
		_break_tween.tween_property(_sprite, "scale", Vector2(0.65, 1.15), 0.05)
		_break_tween.parallel().tween_property(_sprite, "modulate:a", 0.0, 0.07)
		_break_tween.tween_callback(func() -> void:
			if is_instance_valid(_sprite):
				_sprite.visible = false
			if is_instance_valid(_shadow):
				_shadow.visible = false
		)
	elif _sprite != null:
		_sprite.visible = false
		if _shadow != null:
			_shadow.visible = false

	if not is_inside_tree():
		return
	var debris: CPUParticles2D = CPUParticles2D.new()
	debris.name = "BreakDebris"
	debris.position = Vector2(0.0, -6.0)
	debris.z_index = 4
	debris.one_shot = true
	debris.explosiveness = 0.92
	debris.amount = 10
	debris.lifetime = 0.45
	debris.direction = Vector2(0.0, -1.0)
	debris.spread = 68.0
	debris.gravity = Vector2(0.0, 95.0)
	debris.initial_velocity_min = 24.0
	debris.initial_velocity_max = 52.0
	debris.scale_amount_min = 1.6
	debris.scale_amount_max = 2.8
	match prop_kind:
		"crate":
			debris.color = Color(0.76, 0.50, 0.26, 0.96)
		"bush":
			debris.color = Color(0.32, 0.68, 0.28, 0.95)
			debris.gravity = Vector2(0.0, 38.0)
		_:
			debris.color = Color(0.82, 0.48, 0.30, 0.96)
	add_child(debris)
	debris.emitting = DisplayServer.get_name() != "headless"
	if _debris_tween != null and _debris_tween.is_valid():
		_debris_tween.kill()
	_debris_tween = create_tween()
	_debris_tween.set_ignore_time_scale(true)
	_debris_tween.tween_interval(0.55)
	_debris_tween.tween_callback(func() -> void:
		if is_instance_valid(debris):
			debris.queue_free()
	)


func _grant_micro_drop(forced_roll: float) -> StringName:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return &"none"
	var r: float = forced_roll if forced_roll >= 0.0 else _rng.randf()
	var parent_n: Node = get_parent()
	if r < 0.45:
		var coins: int = _rng.randi_range(2, 5)
		gs.grant_rewards(0, coins)
		if parent_n != null and DisplayServer.get_name() != "headless":
			DamageNumber.spawn(parent_n, global_position + Vector2(0.0, -14.0), "+%d G" % coins, Color(1.0, 0.88, 0.34))
		return &"gold"
	if r < 0.65:
		if gs.hp < gs.total_max_hp():
			gs.heal_player(8)
			if parent_n != null and DisplayServer.get_name() != "headless":
				DamageNumber.spawn(parent_n, global_position + Vector2(0.0, -14.0), "+8 HP", Color(0.96, 0.42, 0.52))
			return &"heal"
		gs.grant_rewards(0, 3)
		if parent_n != null and DisplayServer.get_name() != "headless":
			DamageNumber.spawn(parent_n, global_position + Vector2(0.0, -14.0), "+3 G", Color(1.0, 0.88, 0.34))
		return &"gold"
	if r < 0.82:
		var drop_id: StringName = &"jelly" if is_cave_variant else &"honey"
		gs.add_item(drop_id, 1)
		if parent_n != null and DisplayServer.get_name() != "headless":
			DamageNumber.spawn(parent_n, global_position + Vector2(0.0, -14.0), "+1 %s" % ItemDatabase.display_name(drop_id), Color(0.68, 0.94, 0.62))
		return &"item"
	return &"none"


func _draw() -> void:
	if not _broken:
		return
	# Jejak serpihan pecahan halus 1-px di tanah setelah ditebas
	match prop_kind:
		"cracked_wall":
			draw_rect(Rect2(-8.0, -2.0, 5.0, 2.0), Color(0.36, 0.34, 0.42, 0.84))
			draw_rect(Rect2(2.0, -1.0, 6.0, 2.0), Color(0.48, 0.46, 0.56, 0.82))
			draw_rect(Rect2(-3.0, 1.0, 5.0, 2.0), Color(0.28, 0.26, 0.34, 0.80))
			draw_rect(Rect2(-1.0, -1.0, 2.0, 1.0), Color(0.46, 0.84, 0.96, 0.65))
		"crate":
			draw_rect(Rect2(-5.0, -1.0, 4.0, 2.0), Color(0.42, 0.25, 0.14, 0.82))
			draw_rect(Rect2(1.0, 0.0, 5.0, 2.0), Color(0.56, 0.35, 0.18, 0.80))
			draw_rect(Rect2(-2.0, 1.0, 3.0, 1.0), Color(0.32, 0.19, 0.10, 0.78))
		"bush":
			draw_rect(Rect2(-4.0, -1.0, 3.0, 2.0), Color(0.24, 0.46, 0.20, 0.78))
			draw_rect(Rect2(1.0, -2.0, 3.0, 2.0), Color(0.30, 0.56, 0.24, 0.76))
			draw_rect(Rect2(-1.0, 1.0, 4.0, 1.0), Color(0.18, 0.36, 0.16, 0.75))
		_:
			draw_rect(Rect2(-4.0, -1.0, 3.0, 2.0), Color(0.62, 0.32, 0.19, 0.84))
			draw_rect(Rect2(1.0, 0.0, 3.0, 2.0), Color(0.76, 0.44, 0.26, 0.82))
			draw_rect(Rect2(-2.0, 1.0, 2.0, 1.0), Color(0.44, 0.22, 0.14, 0.80))
