class_name MiningNode
extends Node2D
## Urat Bijih Besi ("ore") & Serpihan Kristal ("crystal") yang bisa ditambang di alam liar & Gua Batu.
## Mendukung dua cara interaksi: dipukul langsung dengan senjata (Hurtbox) ATAU tombol Aksi [E] (Interactable).
## Setelah habis ditambang, urat pulih kembali setelah REGEN_SECONDS agar bahan tempa (+1..+3) tetap organik.

const ROCK_BIG_TEX: Texture2D = preload("res://assets/art/nature/rock_big.png")
const ROCK_MOSS_TEX: Texture2D = preload("res://assets/art/nature/rock_moss_big.png")
const ROCK_SNOW_TEX: Texture2D = preload("res://assets/art/nature/rock_snow.png")
const ROCK_RIVER_TEX: Texture2D = preload("res://assets/art/nature/rock_river.png")
const CRYSTAL_BLUE_TEX: Texture2D = preload("res://assets/art/props/prop_cave_crystal.png")
const CRYSTAL_VIOLET_TEX: Texture2D = preload("res://assets/art/props/prop_cave_crystal_violet.png")
const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")

const REGEN_SECONDS: float = 90.0
## Jeda minimum antar-pesan lingkungan tambang (global, agar tidak spam).
const FLAVOR_COOLDOWN_MS: int = 40000
## Pesan lingkungan muncul setelah toast hasil tambang memudar.
const FLAVOR_DELAY_SEC: float = 2.6

## Pesan lingkungan singkat per jenis urat & gaya bioma ("_" = umum).
const FLAVOR_ORE: Dictionary = {
	"_": [
		"Bijih besinya berat dan dingin. Cukup untuk mata bajak atau pedang.",
		"Debu karat menempel di jari. Urat ini tebal.",
		"Pak Besi pasti tidak menolak bijih sebersih ini.",
	],
	"rock": [
		"Batu gelapnya retak bersih, memperlihatkan urat besi yang padat.",
		"Serpih batu mineral ikut terlepas bersama bongkahan bijih dari celah cadas.",
	],
	"snow": ["Bijih di bawah lapisan es ini keras, pahat sampai berdenting."],
	"river": [
		"Batu sungai licin, tapi urat besinya bersih tercuci arus.",
		"Endapan pasir kuarsa halus dan kerikil sungai rontok dari sela urat batunya.",
	],
	"moss": ["Lumut tebal menutupi urat besi ini. Jarang orang lewat sini."],
}
const FLAVOR_CRYSTAL: Dictionary = {
	"_": [
		"Serpihan sekecil ini dihargai mahal di kota. Pantas banyak yang mengincar.",
		"Kristalnya tumbuh dari urat yang sama dengan batu di sekitarnya. Tua sekali.",
		"Ada bekas congkelan lama di sekitar urat ini. Orang lain pernah ke sini.",
		"Pendarnya meredup sedikit begitu lepas dari batu induknya.",
	],
	"rock": ["Urat kristal di dalam batu ini berdenyut tipis, seolah menahan sesuatu di bawahnya."],
	"snow": ["Kristal di balik es berpendar samar, dingin menusuk."],
	"river": ["Serpihan kristal di batu sungai ini berkilau dingin, berbeda dari kerikil biasa."],
	"moss": ["Lumut di sekeliling kristal tampak pucat, seperti ikut kehilangan sesuatu."],
}

static var _last_flavor_msec: int = -FLAVOR_COOLDOWN_MS
static var _last_flavor_line: String = ""

@export_enum("ore", "crystal") var vein_kind: String = "ore"
@export var biome_style: String = "rock"
@export var node_id: String = ""
@export var max_hits: int = 3

var _hits_left: int = 3
var _depleted: bool = false
var _regen_timer: float = 0.0
var _sprite: Sprite2D = null
var _base_sprite_x: float = 0.0
var _hit_tween: Tween = null
var _accent_sprite: Sprite2D = null
var _shimmer_mat: ShaderMaterial = null
var _crack_overlay: Node2D = null
var _shadow: Polygon2D = null
var _body: StaticBody2D = null
var _hurtbox: Hurtbox = null
var _interact: Interactable = null
var _last_miner_pos: Vector2 = Vector2.ZERO
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func configure(id_str: String, kind: String = "ore", style: String = "rock") -> void:
	node_id = id_str
	vein_kind = kind
	biome_style = style
	if is_node_ready():
		_apply_biome_and_vein_style()
		_restore_cooldown_state()


func is_depleted() -> bool:
	return _depleted


func hits_remaining() -> int:
	return _hits_left


func get_regen_remaining() -> float:
	if not _depleted:
		return 0.0
	if GameStateStore.ref != null and not node_id.is_empty():
		return GameStateStore.ref.get_world_cooldown_remaining(node_id)
	return maxf(0.0, _regen_timer)


func _ready() -> void:
	add_to_group(&"mining_nodes")
	_rng.randomize()
	_hits_left = maxi(1, max_hits)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_visuals()
	_build_physics()
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_visual_quality_changed)
	set_process(false)
	_restore_cooldown_state()


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_visual_quality_changed)
	if _hit_tween != null and _hit_tween.is_valid():
		_hit_tween.kill()
	_hit_tween = null


func _on_visual_quality_changed(_high: bool) -> void:
	_refresh_accent_material()


func _compute_shimmer_phase() -> float:
	var seed_str: String = node_id if not node_id.is_empty() else ("%d_%d" % [int(roundf(position.x)), int(roundf(position.y))])
	return float(absi(seed_str.hash()) % 360) / 100.0


func _refresh_accent_material() -> void:
	if _accent_sprite == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var high: bool = gs == null or gs.visual_quality_high
	if high:
		if _shimmer_mat == null:
			_shimmer_mat = ShaderMaterial.new()
			_shimmer_mat.shader = SHIMMER_SHADER
		var scol: Color = Color(0.58, 0.94, 1.0, 1.0) if vein_kind == "crystal" else Color(1.0, 0.86, 0.46, 1.0)
		_shimmer_mat.set_shader_parameter(&"shine_color", scol)
		_shimmer_mat.set_shader_parameter(&"shine_strength", 0.42 if vein_kind == "crystal" else 0.30)
		_shimmer_mat.set_shader_parameter(&"cycle_seconds", 3.6)
		_shimmer_mat.set_shader_parameter(&"pulse_strength", 0.16)
		_shimmer_mat.set_shader_parameter(&"phase_offset", _compute_shimmer_phase())
		_accent_sprite.material = _shimmer_mat
	else:
		_accent_sprite.material = NightLightFx.unshaded_material() if vein_kind == "crystal" else null


func _apply_biome_and_vein_style() -> void:
	if _sprite != null:
		match biome_style:
			"moss":
				_sprite.texture = ROCK_MOSS_TEX
			"snow":
				_sprite.texture = ROCK_SNOW_TEX
			"river":
				_sprite.texture = ROCK_RIVER_TEX
			_:
				_sprite.texture = ROCK_BIG_TEX
	if _accent_sprite != null:
		if vein_kind == "crystal":
			_accent_sprite.texture = CRYSTAL_VIOLET_TEX if biome_style == "moss" else CRYSTAL_BLUE_TEX
			_accent_sprite.scale = Vector2(0.72, 0.72)
			_accent_sprite.position = Vector2(0.0, -10.0)
			_accent_sprite.modulate = Color.WHITE
		else:
			_accent_sprite.texture = CRYSTAL_BLUE_TEX
			_accent_sprite.scale = Vector2(0.50, 0.45)
			_accent_sprite.position = Vector2(1.0, -9.0)
			_accent_sprite.modulate = Color(0.95, 0.76, 0.34, 0.92)
		_refresh_accent_material()
	if _interact != null and not _depleted:
		_interact.prompt_key = "prompt_mine_crystal" if vein_kind == "crystal" else "prompt_mine_ore"


func _build_visuals() -> void:
	_shadow = Polygon2D.new()
	_shadow.name = "Shadow"
	_shadow.z_index = -1
	_shadow.color = Color(0.04, 0.04, 0.05, 0.30)
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 12:
		var ang: float = (float(i) / 12.0) * TAU
		pts.append(Vector2(cos(ang) * 11.0, sin(ang) * 4.5))
	_shadow.polygon = pts
	add_child(_shadow)

	_sprite = Sprite2D.new()
	_sprite.name = "RockSprite"
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.offset = Vector2(0.0, -9.0)
	add_child(_sprite)
	_base_sprite_x = _sprite.position.x

	_accent_sprite = Sprite2D.new()
	_accent_sprite.name = "VeinAccent"
	_accent_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_accent_sprite)

	_apply_biome_and_vein_style()

	_crack_overlay = Node2D.new()
	_crack_overlay.name = "CrackOverlay"
	_crack_overlay.z_index = 2
	_crack_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_crack_overlay.material = NightLightFx.unshaded_material()
	_crack_overlay.draw.connect(_draw_crack_overlay)
	add_child(_crack_overlay)


func get_crack_stage() -> int:
	if _depleted or _hits_left >= max_hits:
		return 0
	var dmg: int = max_hits - _hits_left
	if _hits_left <= 1 and max_hits >= 2:
		return 2
	return clampi(dmg, 1, 2)


func _draw_crack_overlay() -> void:
	if _crack_overlay == null:
		return
	var stage: int = get_crack_stage()
	if stage <= 0:
		return
	var ink: Color = Color(0.11, 0.09, 0.11, 0.95)
	var rim: Color = Color(0.84, 0.80, 0.74, 0.65)
	var glint: Color = Color(0.58, 0.96, 1.0, 0.98) if vein_kind == "crystal" else Color(1.0, 0.86, 0.36, 0.98)
	var glint_hi: Color = Color(0.94, 1.0, 1.0, 1.0) if vein_kind == "crystal" else Color(1.0, 0.98, 0.74, 1.0)
	# Tahap 1 (2 hit tersisa): retakan halus 1-px di badan batu
	ExplorationJuiceFx.draw_pixel_line(_crack_overlay, Vector2(-4.0, -13.0), Vector2(-1.0, -10.0), ink)
	ExplorationJuiceFx.draw_pixel_line(_crack_overlay, Vector2(-1.0, -10.0), Vector2(3.0, -11.0), ink)
	ExplorationJuiceFx.draw_pixel_line(_crack_overlay, Vector2(-1.0, -10.0), Vector2(-2.0, -7.0), ink)
	_crack_overlay.draw_rect(Rect2(-3.0, -12.0, 1.0, 1.0), rim)
	_crack_overlay.draw_rect(Rect2(1.0, -10.0, 1.0, 1.0), rim)
	if stage >= 2:
		# Tahap 2 (1 hit tersisa): retak bercabang dalam + kilau urat bijih/kristal mengintip
		ExplorationJuiceFx.draw_pixel_line(_crack_overlay, Vector2(3.0, -11.0), Vector2(6.0, -8.0), ink)
		ExplorationJuiceFx.draw_pixel_line(_crack_overlay, Vector2(3.0, -11.0), Vector2(5.0, -14.0), ink)
		ExplorationJuiceFx.draw_pixel_line(_crack_overlay, Vector2(-2.0, -7.0), Vector2(-6.0, -5.0), ink)
		ExplorationJuiceFx.draw_pixel_line(_crack_overlay, Vector2(-2.0, -7.0), Vector2(2.0, -5.0), ink)
		ExplorationJuiceFx.draw_pixel_line(_crack_overlay, Vector2(-1.0, -10.0), Vector2(0.0, -14.0), ink)
		# Celah kilau bijih emas / kristal cyan menyembul di persimpangan retakan
		_crack_overlay.draw_rect(Rect2(-2.0, -10.0, 3.0, 2.0), glint)
		_crack_overlay.draw_rect(Rect2(-1.0, -10.0, 1.0, 1.0), glint_hi)
		_crack_overlay.draw_rect(Rect2(2.0, -11.0, 2.0, 2.0), glint)
		_crack_overlay.draw_rect(Rect2(-3.0, -7.0, 2.0, 1.0), glint)
		ExplorationJuiceFx.draw_pixel_star(_crack_overlay, Vector2(3.0, -12.0), 2, glint_hi)
		ExplorationJuiceFx.draw_pixel_star(_crack_overlay, Vector2(-4.0, -8.0), 1, glint_hi)


func _build_physics() -> void:
	_body = StaticBody2D.new()
	_body.name = "SolidBody"
	_body.collision_layer = 1
	_body.collision_mask = 0
	var bcs: CollisionShape2D = CollisionShape2D.new()
	var bsh: RectangleShape2D = RectangleShape2D.new()
	bsh.size = Vector2(18.0, 10.0)
	bcs.shape = bsh
	bcs.position = Vector2(0.0, -4.0)
	_body.add_child(bcs)
	add_child(_body)

	_hurtbox = Hurtbox.new()
	_hurtbox.name = "Hurtbox"
	_hurtbox.collision_layer = 4
	_hurtbox.collision_mask = 16
	var hcs: CollisionShape2D = CollisionShape2D.new()
	var hsh: CircleShape2D = CircleShape2D.new()
	hsh.radius = 15.0
	hcs.shape = hsh
	hcs.position = Vector2(0.0, -8.0)
	_hurtbox.add_child(hcs)
	_hurtbox.hurt.connect(_on_hurt)
	add_child(_hurtbox)

	_interact = Interactable.new()
	_interact.name = "MineInteractable"
	_interact.prompt_key = "prompt_mine_crystal" if vein_kind == "crystal" else "prompt_mine_ore"
	_interact.collision_layer = 64
	_interact.collision_mask = 0
	var ics: CollisionShape2D = CollisionShape2D.new()
	var ish: CircleShape2D = CircleShape2D.new()
	ish.radius = 24.0
	ics.shape = ish
	ics.position = Vector2(0.0, -6.0)
	_interact.add_child(ics)
	_interact.interacted.connect(_on_interacted)
	add_child(_interact)


func _apply_depleted_visual() -> void:
	if _crack_overlay != null:
		_crack_overlay.queue_redraw()
	if _accent_sprite != null:
		_accent_sprite.visible = false
	if _sprite != null:
		_sprite.modulate = Color(0.62, 0.62, 0.66, 0.90)
	if _interact != null:
		_interact.prompt_key = "prompt_mine_depleted"


func _restore_cooldown_state() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or node_id.is_empty():
		return
	var rem: float = gs.get_world_cooldown_remaining(node_id)
	if rem > 0.0:
		_depleted = true
		_hits_left = 0
		_regen_timer = rem
		set_process(true)
		_apply_depleted_visual()
	elif gs.world_cooldowns.has(node_id):
		gs.clear_world_cooldown(node_id)


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if not _depleted:
		set_process(false)
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and not node_id.is_empty():
		_regen_timer = gs.get_world_cooldown_remaining(node_id)
		if _regen_timer <= 0.0:
			respawn_vein()
	else:
		_regen_timer -= delta
		if _regen_timer <= 0.0:
			respawn_vein()


func _on_hurt(hb: Hitbox) -> void:
	if hb != null:
		if hb.source is Node2D and is_instance_valid(hb.source):
			_last_miner_pos = (hb.source as Node2D).global_position
		else:
			_last_miner_pos = hb.global_position
	var power: int = 2 if (hb != null and hb.is_crit) else 1
	mine_hit(power)


func _on_interacted(by: Node) -> void:
	if _depleted:
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_mine_depleted"))
		return
	if by is Node2D and is_instance_valid(by):
		_last_miner_pos = (by as Node2D).global_position
	if by is Player:
		var player: Player = by as Player
		player.update_facing(global_position - player.global_position)
		if player.activities.start(player, "kerja_tambang", false, 1.65):
			# Serpihan dan hasil tambang muncul pada pose kontak. Pembatalan tidak memberi hasil.
			var token: int = player.activities.serial
			await get_tree().create_timer(1.54 * 16.0 / 26.0 / 1.65, false).timeout
			if not is_inside_tree() or _depleted or not is_instance_valid(player) or not player.is_inside_tree():
				return
			if player.activities.serial != token or player.activities.active != "kerja_tambang":
				return
	# Satu ketukan tetap menuntaskan tambang.
	mine_hit(_hits_left)


func _roll_ore_byproduct() -> StringName:
	if vein_kind != "ore":
		return &""
	var roll: float = _rng.randf()
	match biome_style:
		"river":
			return &"fine_sand" if roll < 0.55 else &"pebble_shard"
		"rock":
			return &"pebble_shard" if roll < 0.40 else &""
		"moss":
			return &"pebble_shard" if roll < 0.35 else &""
		_:
			return &""


## Menerima pukulan tambang (`power` = 1..max_hits). Mengembalikan dictionary hasil tambang.
func mine_hit(power: int = 1) -> Dictionary:
	if _depleted:
		return {"ok": false, "depleted": true}
	_hits_left = maxi(0, _hits_left - maxi(1, power))
	var is_final_hit: bool = _hits_left <= 0
	if _crack_overlay != null:
		_crack_overlay.queue_redraw()
	_play_hit_fx(is_final_hit)
	if not is_final_hit:
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"hit")
		return {"ok": true, "depleted": false, "hits_left": _hits_left}

	_depleted = true
	_regen_timer = REGEN_SECONDS
	set_process(true)
	_apply_depleted_visual()
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"chest")

	var gs: GameStateStore = GameStateStore.ref
	var item_id: StringName = &"shard" if vein_kind == "crystal" else &"ore"
	var qty: int = 1 if vein_kind == "crystal" else (2 if biome_style in ["rock", "snow"] else 1)
	var extra_ore: int = 1 if vein_kind == "crystal" else 0
	var byproduct_id: StringName = _roll_ore_byproduct()
	var byproduct_qty: int = 1 if byproduct_id != &"" else 0
	var exp_gain: int = 6 if vein_kind == "crystal" else 4
	var gold_gain: int = 5 if vein_kind == "crystal" else 3

	if gs != null:
		if not node_id.is_empty():
			gs.set_world_cooldown(node_id, REGEN_SECONDS)
		gs.add_item(item_id, qty)
		if extra_ore > 0:
			gs.add_item(&"ore", extra_ore)
		if byproduct_qty > 0:
			gs.add_item(byproduct_id, byproduct_qty)
		gs.grant_rewards(exp_gain, gold_gain)
		gs.record_env_action("env_nodes_mined", 1)

	var popup_col: Color = Color(0.60, 0.96, 1.0, 1.0) if vein_kind == "crystal" else Color(1.0, 0.88, 0.42, 1.0)
	var item_name: String = ItemDatabase.display_name(item_id)
	var byproduct_name: String = ItemDatabase.display_name(byproduct_id) if byproduct_qty > 0 else ""
	var popup_text: String = "+%d %s" % [qty, item_name]
	var toast_item_label: String = item_name
	if byproduct_qty > 0 and not byproduct_name.is_empty():
		popup_text = "+%d %s, +%d %s" % [qty, item_name, byproduct_qty, byproduct_name]
		toast_item_label = "%s & +%d %s" % [item_name, byproduct_qty, byproduct_name]
	if get_parent() != null and DisplayServer.get_name() != "headless":
		DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -14.0), popup_text, popup_col)
	if EventsBus.ref != null:
		var msg_key: String = "msg_mined_crystal" if vein_kind == "crystal" else "msg_mined_ore"
		EventsBus.ref.notification_requested.emit(tr(msg_key) % [qty, toast_item_label, exp_gain])
		_maybe_queue_flavor()
	return {
		"ok": true,
		"depleted": true,
		"item_id": item_id,
		"qty": qty,
		"extra_ore": extra_ore,
		"byproduct_id": byproduct_id,
		"byproduct_qty": byproduct_qty,
		"exp": exp_gain,
	}


## Pilih satu pesan lingkungan (bioma khusus atau umum) yang tidak sama dengan pesan terakhir.
func pick_flavor_line() -> String:
	var table: Dictionary = FLAVOR_CRYSTAL if vein_kind == "crystal" else FLAVOR_ORE
	var pool: Array[String] = []
	for key: String in [biome_style, "_"]:
		var raw: Variant = table.get(key, [])
		if raw is Array:
			for v: Variant in (raw as Array):
				pool.append(str(v))
	if pool.size() > 1 and pool.has(_last_flavor_line):
		pool.erase(_last_flavor_line)
	if pool.is_empty():
		return ""
	return pool[_rng.randi_range(0, pool.size() - 1)]


func _maybe_queue_flavor() -> void:
	if Time.get_ticks_msec() - _last_flavor_msec < FLAVOR_COOLDOWN_MS:
		return
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var line: String = pick_flavor_line()
	if line.is_empty():
		return
	_last_flavor_msec = Time.get_ticks_msec()
	_last_flavor_line = line
	_queue_flavor(tree, line, FLAVOR_DELAY_SEC)


## Statis agar lambda tidak terikat ke node (aman bila urat dibebaskan saat ganti peta).
static func _queue_flavor(tree: SceneTree, line: String, delay: float) -> void:
	var timer: SceneTreeTimer = tree.create_timer(delay, false)
	timer.timeout.connect(func() -> void:
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(line)
	)


func respawn_vein() -> void:
	_depleted = false
	_hits_left = maxi(1, max_hits)
	_regen_timer = 0.0
	set_process(false)
	if GameStateStore.ref != null and not node_id.is_empty():
		GameStateStore.ref.clear_world_cooldown(node_id)
	if _accent_sprite != null:
		_accent_sprite.visible = true
	if _hit_tween != null and _hit_tween.is_valid():
		_hit_tween.kill()
	_hit_tween = null
	if _sprite != null:
		_sprite.position.x = _base_sprite_x
		_sprite.modulate = Color.WHITE
	if _interact != null:
		_interact.prompt_key = "prompt_mine_crystal" if vein_kind == "crystal" else "prompt_mine_ore"
	if _crack_overlay != null:
		_crack_overlay.queue_redraw()


func _play_hit_fx(is_final: bool = false) -> void:
	if get_parent() != null:
		ExplorationJuiceFx.spawn_mining_burst(get_parent(), global_position, vein_kind, is_final, _last_miner_pos)
	if _hit_tween != null and _hit_tween.is_valid():
		_hit_tween.kill()
	_hit_tween = null
	if _sprite != null:
		_sprite.position.x = _base_sprite_x
	if DisplayServer.get_name() == "headless":
		return
	if _sprite != null:
		_hit_tween = create_tween().set_ignore_time_scale(true)
		_hit_tween.tween_property(_sprite, "position:x", _base_sprite_x - 2.0, 0.03)
		_hit_tween.tween_property(_sprite, "position:x", _base_sprite_x + 2.0, 0.04)
		_hit_tween.tween_property(_sprite, "position:x", _base_sprite_x, 0.03)
