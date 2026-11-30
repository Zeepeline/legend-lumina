class_name StoryManager
extends Control
## Pengelola alur cerita & cutscene Legenda Lumina (Prolog: Terdampar di Tepi Sungai -> Mata Air Refleksi -> Tiba di Desa Lumina).

static var ref: StoryManager = null

const TEX_BUSH_BERRY: Texture2D = preload("res://assets/art/nature/bush_berry.png")
const TEX_BUSH_GREEN: Texture2D = preload("res://assets/art/nature/bush_green.png")
const TEX_ROCK_RIVER: Texture2D = preload("res://assets/art/nature/rock_river.png")
const TEX_ROCK_SMALL: Texture2D = preload("res://assets/art/nature/rock_small.png")

var _busy: bool = false
var _name_modal: PanelContainer = null
var _name_input: LineEdit = null
var _name_confirmed: bool = false
var _feature_tooltip: FeatureTooltip = null
var _bar_top: ColorRect = null
var _bar_bottom: ColorRect = null
var _in_cutscene: bool = false
var _hud_was_visible: bool = true
var _touch_was_visible: bool = false
var _spring_node: Area2D = null
var _waypoint_pos: Vector2 = Vector2.ZERO
var _has_waypoint: bool = false
var _waypoint_arrow: Polygon2D = null
var _prolog_nodes: Array[Node] = []
var _wood_nodes: Array[Area2D] = []
var _mila_node: Node2D = null
var _rest_node: Area2D = null


func _enter_tree() -> void:
	ref = self


func _ready() -> void:
	name = "StoryManager"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_cutscene_bars()
	_build_name_modal()
	_feature_tooltip = FeatureTooltip.new()
	add_child(_feature_tooltip)
	if EventsBus.ref != null:
		EventsBus.ref.map_changed.connect(_on_map_changed)
		EventsBus.ref.enemy_defeated.connect(_on_enemy_defeated)


func _process(_delta: float) -> void:
	if not _has_waypoint or SceneService.ref == null:
		if _waypoint_arrow != null and is_instance_valid(_waypoint_arrow):
			_waypoint_arrow.visible = false
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl):
		return
	if _waypoint_arrow == null or not is_instance_valid(_waypoint_arrow):
		_waypoint_arrow = Polygon2D.new()
		_waypoint_arrow.color = Color(0.08, 0.04, 0.02, 0.96)
		_waypoint_arrow.polygon = PackedVector2Array([
			Vector2(8.0, 0.0), Vector2(-5.0, -5.5), Vector2(-2.5, 0.0), Vector2(-5.0, 5.5),
		])
		var inner: Polygon2D = Polygon2D.new()
		inner.color = Color(1.0, 0.84, 0.22, 1.0)
		inner.polygon = PackedVector2Array([
			Vector2(5.5, 0.0), Vector2(-3.5, -3.5), Vector2(-1.5, 0.0), Vector2(-3.5, 3.5),
		])
		_waypoint_arrow.add_child(inner)
		_waypoint_arrow.z_index = 40
		pl.get_parent().add_child(_waypoint_arrow)
	var diff: Vector2 = _waypoint_pos - pl.global_position
	if diff.length() < 24.0:
		_waypoint_arrow.visible = false
		return
	_waypoint_arrow.visible = true
	var dir: Vector2 = diff.normalized()
	var pulse_dist: float = 24.0 + 3.0 * sin(Time.get_ticks_msec() * 0.008)
	_waypoint_arrow.global_position = pl.global_position + Vector2(0.0, -10.0) + dir * pulse_dist
	_waypoint_arrow.rotation = dir.angle()


func start_prolog() -> void:
	if _busy or GameStateStore.ref == null or SceneService.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	gs.story_stage = 0
	gs.skin_id = &"mc2_slave"
	gs.equipped_weapon_id = &""
	gs.owned_weapons = []
	gs.hp = maxi(25, int(float(gs.total_max_hp()) * 0.35))
	gs.stamina = 35.0
	gs.world_hour = 6.2
	if EventsBus.ref != null:
		EventsBus.ref.skin_changed.emit(gs.skin_id)
		EventsBus.ref.time_of_day_changed.emit(gs.world_hour)
		EventsBus.ref.player_stats_changed.emit()

	await SceneService.ref.change_map("res://maps/river.tscn", &"default", true)
	_spawn_prolog_riverbank_props()
	_spawn_prolog_survival_items(false)
	_spawn_reflection_spring()

	await begin_cutscene()
	_pose_player("die", Vector2.RIGHT)
	await _pan_camera(Vector2(0.0, -44.0), 0.01)
	await _pan_camera(Vector2.ZERO, 0.9)

	await play_narration([
		"Dingin... suara arus sungai yang deras memenuhi telingamu.",
		"Kau terdampar sendirian di bebatuan tepi sungai. Pakaianmu koyak, dan bekas belenggu masih memerah di pergelangan tangan.",
		"Kepalamu berdenyut hebat. Kau bahkan tidak bisa mengingat namamu sendiri...",
	], "")

	_pose_player("hurt", Vector2.DOWN)
	if is_inside_tree():
		await get_tree().create_timer(0.28).timeout
	_pose_player("idle", Vector2.DOWN)
	if _spring_node != null and is_instance_valid(_spring_node):
		var pl_ref: Node2D = SceneService.ref.get_current_player()
		if pl_ref != null and is_instance_valid(pl_ref):
			await _pan_camera((_spring_node.position - pl_ref.position) * 0.55, 0.55)

	await play_narration([
		"Di dekat sini ada Mata Air Refleksi yang jernih. Dekati dan tekan [E] untuk membasuh luka dan menenangkan diri.",
	], "")
	await end_cutscene()

	gs.story_stage = 1
	if _feature_tooltip != null:
		var act_hint: String = "Tombol Aksi" if gs.is_touch_enabled() else "[E]"
		_feature_tooltip.show_action("Mata Air Refleksi", "Dekati mata air berkilau & tekan %s" % act_hint, [])
	_busy = false


func _on_map_changed(map_path: String, _spawn: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var rid: StringName = WorldLayout.id_from_path(map_path)
	_clear_waypoint()
	if rid != &"river" and rid != &"forest" and _feature_tooltip != null:
		_feature_tooltip.hide_tooltip()
	if rid == &"river" and gs.story_stage == 1:
		call_deferred(&"_spawn_reflection_spring")
	elif rid == &"river" and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 1:
		call_deferred(&"_spawn_prolog_survival_items")
	elif rid == &"river" and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 3:
		call_deferred(&"_guide_to_portal", "ToForest", &"forest", "Menuju Hutan Lumina", "Ikuti panah emas ke barat menuju hutan")
	elif rid == &"forest" and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 3:
		call_deferred(&"_guide_to_portal", "ToVillage", &"village", "Menuju Desa Lumina", "Ikuti panah emas ke utara menuju desa")
	elif rid == &"village" and gs.story_stage == 2 and not _busy:
		call_deferred(&"_play_village_arrival")
	elif rid == &"village" and gs.story_stage == 4:
		call_deferred(&"_spawn_ch1a_firewood")
	elif rid == &"village" and gs.story_stage == 5:
		call_deferred(&"_spawn_ch1a_mila")
	elif rid == &"village" and gs.story_stage == 6:
		call_deferred(&"_spawn_ch1b_rest_spot")


func _spawn_reflection_spring() -> void:
	if SceneService.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl):
		return
	if _spring_node != null and is_instance_valid(_spring_node):
		_spring_node.queue_free()

	var parent_node: Node = pl.get_parent()
	if parent_node == null:
		return

	var spring: Interactable = Interactable.new()
	spring.name = "ReflectionSpring"
	spring.position = pl.position + Vector2(-40.0, 14.0)
	spring.collision_layer = 64
	spring.collision_mask = 0
	spring.prompt_key = "Mata Air Refleksi [E]"

	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 24.0
	cs.shape = sh
	spring.add_child(cs)

	var pool: Polygon2D = Polygon2D.new()
	pool.color = Color(0.45, 0.85, 0.98, 0.72)
	pool.polygon = PackedVector2Array([
		Vector2(-14, 0), Vector2(-10, -8), Vector2(0, -10), Vector2(10, -8),
		Vector2(14, 0), Vector2(10, 8), Vector2(0, 10), Vector2(-10, 8),
	])
	spring.add_child(pool)

	var glint: Polygon2D = Polygon2D.new()
	glint.color = Color(0.92, 0.98, 1.0, 0.88)
	glint.polygon = PackedVector2Array([
		Vector2(-5, -3), Vector2(4, -3), Vector2(2, -1), Vector2(-6, -1),
	])
	spring.add_child(glint)
	_add_bobbing_beacon(spring, Vector2(0.0, -18.0), Color(0.65, 0.96, 1.0, 0.95))

	spring.interacted.connect(_on_spring_interacted)
	parent_node.add_child(spring)
	_spring_node = spring


func _on_spring_interacted(_actor: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 1:
		return
	_busy = true
	if _feature_tooltip != null:
		_feature_tooltip.hide_tooltip()
	await play_narration([
		"Air pegunungan yang jernih memantulkan wajahmu yang penuh lumpur dan lelah.",
		"Saat kau membasuh wajah, sebuah bisikan samar dari masa lalu bergema di kepalamu...",
	], "")

	var chosen_name: String = await prompt_player_name()
	gs.player_name = chosen_name
	gs.hp = mini(gs.total_max_hp(), gs.hp + 25)
	gs.stamina = gs.max_stamina
	gs.story_stage = 2
	gs.flags["prolog_step"] = 1
	gs.flags["prolog_berry"] = false
	gs.flags["prolog_branch"] = false
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()

	await play_narration([
		"Ya... namaku %s." % chosen_name,
		"Tubuhku masih kaku kedinginan, tapi aku tidak akan kembali menjadi budak siapa pun.",
	], chosen_name)

	if _spring_node != null and is_instance_valid(_spring_node):
		_spring_node.queue_free()
		_spring_node = null
	_busy = false
	call_deferred(&"_run_prolog_move_step")


func _spawn_prolog_survival_items(show_beacons: bool = true) -> void:
	if SceneService.ref == null or GameStateStore.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl):
		return
	var parent_node: Node = pl.get_parent()
	if parent_node == null:
		return

	var gs: GameStateStore = GameStateStore.ref
	var existing_berry: Node2D = parent_node.get_node_or_null("PrologBerry") as Node2D
	if not bool(gs.flags.get("prolog_berry", false)):
		if existing_berry == null:
			var berry: Interactable = Interactable.new()
			berry.name = "PrologBerry"
			berry.position = pl.position + Vector2(36.0, 32.0)
			berry.collision_layer = 64
			berry.collision_mask = 0
			berry.prompt_key = "Petik Buah Liar [E]"
			var cs1: CollisionShape2D = CollisionShape2D.new()
			var sh1: CircleShape2D = CircleShape2D.new()
			sh1.radius = 22.0
			cs1.shape = sh1
			berry.add_child(cs1)
			var b_spr: Sprite2D = Sprite2D.new()
			b_spr.texture = TEX_BUSH_BERRY
			b_spr.position = Vector2(0.0, -4.0)
			berry.add_child(b_spr)
			berry.interacted.connect(func(_a: Node) -> void: _on_prolog_item_taken("prolog_berry", berry))
			parent_node.add_child(berry)
			_prolog_nodes.append(berry)
			existing_berry = berry
		if show_beacons and existing_berry.get_node_or_null("Beacon") == null:
			_add_bobbing_beacon(existing_berry, Vector2(0.0, -18.0), Color(1.0, 0.86, 0.35, 0.95))

	var existing_branch: Node2D = parent_node.get_node_or_null("PrologBranch") as Node2D
	if not bool(gs.flags.get("prolog_branch", false)):
		if existing_branch == null:
			var branch: Interactable = Interactable.new()
			branch.name = "PrologBranch"
			branch.position = pl.position + Vector2(-46.0, 26.0)
			branch.collision_layer = 64
			branch.collision_mask = 0
			branch.prompt_key = "Ambil Dahan Kayu [E]"
			var cs2: CollisionShape2D = CollisionShape2D.new()
			var sh2: CircleShape2D = CircleShape2D.new()
			sh2.radius = 22.0
			cs2.shape = sh2
			branch.add_child(cs2)
			var st_spr: Sprite2D = Sprite2D.new()
			st_spr.texture = _make_branch_texture()
			branch.add_child(st_spr)
			branch.interacted.connect(func(_a: Node) -> void: _on_prolog_item_taken("prolog_branch", branch))
			parent_node.add_child(branch)
			_prolog_nodes.append(branch)
			existing_branch = branch
		if show_beacons and existing_branch.get_node_or_null("Beacon") == null:
			_add_bobbing_beacon(existing_branch, Vector2(0.0, -14.0), Color(1.0, 0.86, 0.35, 0.95))


func _on_prolog_item_taken(flag_key: String, node: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if bool(gs.flags.get(flag_key, false)):
		return
	gs.flags[flag_key] = true
	if is_instance_valid(node):
		node.queue_free()
	if flag_key == "prolog_berry":
		gs.hp = mini(gs.total_max_hp(), gs.hp + 35)
		gs.stamina = gs.max_stamina
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"heal")
		if EventsBus.ref != null:
			EventsBus.ref.player_stats_changed.emit()
			EventsBus.ref.notification_requested.emit("Buah Liar dimakan! HP & Stamina pulih.")
	else:
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"pickup")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Dahan Kayu diambil sebagai senjata darurat! Cek Tas [I] kapan saja.")

	var got_berry: bool = bool(gs.flags.get("prolog_berry", false))
	var got_branch: bool = bool(gs.flags.get("prolog_branch", false))
	var done_cnt: int = (1 if got_berry else 0) + (1 if got_branch else 0)
	if done_cnt < 2 and _feature_tooltip != null:
		var act_hint: String = "Tombol Aksi" if gs.is_touch_enabled() else "[E]"
		_feature_tooltip.update_action("Petik Buah Liar & ambil Dahan Kayu %s (%d/2)" % [act_hint, done_cnt])
	if got_berry and got_branch:
		call_deferred(&"_start_prolog_bag_and_combat")


func _run_prolog_move_step() -> void:
	if GameStateStore.ref == null or SceneService.ref == null or _feature_tooltip == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl):
		return
	var start_pos: Vector2 = pl.position
	var move_hint: String = "Joystick kiri" if gs.is_touch_enabled() else "[WASD / Panah]"
	_feature_tooltip.show_action("1. Gerakkan Tubuh", "Jalan di tepi sungai untuk melenturkan kaki %s" % move_hint, ["StatsPanel"])
	while is_inside_tree() and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 1:
		pl = SceneService.ref.get_current_player()
		if pl == null or not is_instance_valid(pl):
			return
		if pl.position.distance_to(start_pos) >= 34.0:
			break
		await get_tree().process_frame
	if not is_inside_tree() or gs.story_stage != 2:
		return
	gs.flags["prolog_moved"] = true
	await _feature_tooltip.complete_action("Selesai!")
	_spawn_prolog_survival_items()
	var act_hint: String = "Tombol Aksi" if gs.is_touch_enabled() else "[E]"
	_feature_tooltip.show_action("2. Bertahan Hidup", "Petik Buah Liar & ambil Dahan Kayu %s (0/2)" % act_hint, ["StatsPanel"])


func _start_prolog_bag_and_combat() -> void:
	if _busy or GameStateStore.ref == null or SceneService.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if _feature_tooltip != null:
		await _feature_tooltip.complete_action("Selesai!")
		var bag_hint: String = "Tombol Menu -> Tas" if gs.is_touch_enabled() else "Tas [I] (atau Menu)"
		_feature_tooltip.show_action("3. Periksa Tas", "Buka %s untuk melihat barang & bekalmu" % bag_hint, ["ClockRow/MenuToggle"])
		var inv_menu: Control = get_tree().root.find_child("InventoryMenu", true, false) as Control
		if inv_menu != null:
			while is_inside_tree() and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 1 and not inv_menu.visible:
				await get_tree().process_frame
			while is_inside_tree() and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 1 and inv_menu.visible:
				await get_tree().process_frame
		if not is_inside_tree() or gs.story_stage != 2:
			return
		await _feature_tooltip.complete_action("Selesai!")
	call_deferred(&"_start_prolog_combat_tutorial")


func _start_prolog_combat_tutorial() -> void:
	if _busy or GameStateStore.ref == null or SceneService.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	gs.flags["prolog_step"] = 2

	var pl: Node2D = SceneService.ref.get_current_player()
	var spawned_en: Node2D = null
	if pl != null and is_instance_valid(pl) and pl.get_parent() != null:
		var ambush_bush: Node2D = pl.get_parent().get_node_or_null("PrologAmbushBush") as Node2D
		var bush_pos: Vector2 = ambush_bush.position if ambush_bush != null else (pl.position + Vector2(-56.0, 24.0))

		var enemy_ps: PackedScene = ResourceLoader.load("res://systems/enemies/enemy_base.tscn") as PackedScene
		var snake_data: EnemyData = ResourceLoader.load("res://data/enemies/snake.tres") as EnemyData
		if enemy_ps != null and snake_data != null:
			spawned_en = enemy_ps.instantiate() as Node2D
			spawned_en.name = "PrologSnake"
			spawned_en.position = bush_pos + Vector2(14.0, -4.0)
			spawned_en.set("data", snake_data)
			spawned_en.set_physics_process(false)
			pl.get_parent().add_child(spawned_en)
			_prolog_nodes.append(spawned_en)

	await play_narration([
		"Srek... srek... Seekor Ular Tepi Sungai menerjang dari semak!",
	], "")

	if spawned_en != null and is_instance_valid(spawned_en):
		spawned_en.set_physics_process(true)

	_busy = false
	if _feature_tooltip != null:
		var roll_hint: String = "Tombol Guling" if gs.is_touch_enabled() else "[Shift]"
		_feature_tooltip.show_action("4. Menghindar!", "Tekan %s untuk dash menghindar (cek Stamina hijau)" % roll_hint, ["StatsPanel"])
		while is_inside_tree() and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 2:
			pl = SceneService.ref.get_current_player()
			if pl != null and is_instance_valid(pl) and float(pl.get("roll_cooldown")) > 0.0:
				break
			await get_tree().process_frame
		if not is_inside_tree() or gs.story_stage != 2:
			return
		if int(gs.flags.get("prolog_step", 0)) == 2:
			await _feature_tooltip.complete_action("Selesai!")
		if is_inside_tree() and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 2:
			var atk_hint: String = "Tombol Serang" if gs.is_touch_enabled() else "[Klik Kiri / J]"
			_feature_tooltip.show_action("5. Serang Balik!", "Tekan %s untuk mengalahkan Ular Tepi Sungai" % atk_hint, [])


func _on_enemy_defeated(_enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 2:
		call_deferred(&"_finish_prolog_combat_tutorial")
	elif gs.story_stage == 7:
		var left: int = int(gs.flags.get("ch1b_slavers_left", 0)) - 1
		gs.flags["ch1b_slavers_left"] = maxi(0, left)
		if left <= 0:
			call_deferred(&"_play_ch1b_aftermath")
		elif EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Pemburu Budak tersisa: %d" % left)


func _finish_prolog_combat_tutorial() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	gs.flags["prolog_step"] = 3
	if _feature_tooltip != null:
		await _feature_tooltip.complete_action("Menang!")
	await play_narration([
		"Hhh... syukurlah, kau berhasil mengalahkannya!",
		"Di balik hutan arah barat tampak kepulan asap cerobong Desa Lumina. Cek peta, lalu ikuti penunjuk jalan melewati hutan!",
	], gs.player_name)
	_busy = false
	if _feature_tooltip != null:
		var map_hint: String = "Menu -> Peta / Jurnal" if gs.is_touch_enabled() else "Peta [M] atau Jurnal [L]"
		_feature_tooltip.show_action("6. Arah Perjalanan", "Buka %s untuk melihat tujuan ke Desa Lumina" % map_hint, ["ClockRow/MenuToggle", "TopRightCapsule"])
		var wmap: Control = get_tree().root.find_child("WorldMapMenu", true, false) as Control
		var jrn: Control = get_tree().root.find_child("JournalMenu", true, false) as Control
		while is_inside_tree() and gs.story_stage == 2:
			if (wmap != null and wmap.visible) or (jrn != null and jrn.visible):
				break
			await get_tree().process_frame
		if is_inside_tree() and gs.story_stage == 2:
			await _feature_tooltip.complete_action("Selesai!")
	if is_inside_tree() and gs.story_stage == 2:
		_guide_to_portal("ToForest", &"forest", "Menuju Hutan Lumina", "Ikuti panah emas ke barat menuju hutan")


func _play_village_arrival() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await begin_cutscene()
	var pl_ref: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	if pl_ref != null and is_instance_valid(pl_ref):
		await _move_player_to(pl_ref.position + Vector2(0.0, -22.0), 0.7)
	await _pan_camera(Vector2(0.0, -34.0), 0.85)
	await play_narration([
		"Kepulan asap itu berasal dari sebuah desa kecil yang tenang — Desa Lumina.",
		"Beberapa warga melirik curiga melihat pakaianmu yang compang-camping dan bekas luka di pergelangan tanganmu.",
		"Temui Tetua Bram di dekat sumur pusat desa untuk meminta izin berteduh.",
	], gs.player_name)
	await end_cutscene()
	gs.story_stage = 3
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Prolog selesai! Temui Tetua Bram di dekat sumur. Cek Jurnal [L] / Peta [M].")
	_busy = false


func try_handle_npc_interaction(npc_name_key: String, _npc: Node) -> bool:
	if _busy or GameStateStore.ref == null:
		return false
	var gs: GameStateStore = GameStateStore.ref
	if npc_name_key == "npc_elder_name":
		if gs.story_stage == 3:
			call_deferred(&"_play_ch1a_bram_intro")
			return true
		if gs.story_stage == 4:
			call_deferred(&"_play_ch1a_bram_wood_check")
			return true
	return false


func _play_ch1a_bram_intro() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await begin_cutscene()
	await _pan_camera(Vector2(0.0, -16.0), 0.45)
	await play_narration([
		"Hmm... wajah baru. Pakaianmu koyak, dan bekas rantai di pergelangan tanganmu itu bukan luka biasa.",
		"Desa Lumina ini desa kecil yang damai, anak muda. Kami tidak ingin masalah... tapi aku juga tak tega mengusir orang yang hampir mati di sungai.",
		"Ada gubuk kayu kosong di sisi desa yang boleh kau pakai berteduh. Tapi di sini tidak ada yang gratis.",
		"Bantu warga dulu: kumpulkan 3 ikat kayu bakar di sekitar pinggiran Desa Lumina, lalu bawa kembali padaku.",
	], "Tetua Bram")
	await end_cutscene()
	gs.flags["ch1a_wood_count"] = 0
	gs.flags["ch1a_wood_taken"] = []
	gs.story_stage = 4
	_spawn_ch1a_firewood()
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 1A: Kumpulkan 3 ikat kayu bakar di pinggiran Desa Lumina (0/3)")
	_busy = false


func _spawn_ch1a_firewood() -> void:
	if SceneService.ref == null or GameStateStore.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl):
		return
	var parent_node: Node = pl.get_parent()
	if parent_node == null:
		return
	for wn: Area2D in _wood_nodes:
		if is_instance_valid(wn):
			wn.queue_free()
	_wood_nodes.clear()

	var taken: Array = GameStateStore.ref.flags.get("ch1a_wood_taken", []) as Array
	var spots: Array[Vector2] = [
		Vector2(240.0, 220.0),
		Vector2(760.0, 260.0),
		Vector2(690.0, 560.0),
	]
	for i: int in spots.size():
		if taken.has(i):
			continue
		var bundle: Interactable = Interactable.new()
		bundle.name = "FirewoodBundle_%d" % i
		bundle.position = spots[i]
		bundle.collision_layer = 64
		bundle.collision_mask = 0
		bundle.prompt_key = "Ambil Kayu Bakar [E]"

		var cs: CollisionShape2D = CollisionShape2D.new()
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = 22.0
		cs.shape = sh
		bundle.add_child(cs)

		# Visual ikatan kayu bakar sederhana & jelas terlihat
		for log_y: float in [-4.0, 0.0, 4.0]:
			var log_poly: Polygon2D = Polygon2D.new()
			log_poly.color = Color(0.46, 0.28, 0.14, 1.0) if log_y != 0.0 else Color(0.56, 0.35, 0.18, 1.0)
			log_poly.polygon = PackedVector2Array([
				Vector2(-10, log_y - 2), Vector2(10, log_y - 2),
				Vector2(10, log_y + 2), Vector2(-10, log_y + 2),
			])
			bundle.add_child(log_poly)
		var rope: Polygon2D = Polygon2D.new()
		rope.color = Color(0.86, 0.72, 0.38, 1.0)
		rope.polygon = PackedVector2Array([
			Vector2(-2, -6), Vector2(2, -6), Vector2(2, 6), Vector2(-2, 6),
		])
		bundle.add_child(rope)

		var idx: int = i
		bundle.interacted.connect(func(_actor: Node) -> void: _on_wood_collected(idx, bundle))
		parent_node.add_child(bundle)
		_wood_nodes.append(bundle)


func _on_wood_collected(idx: int, node: Area2D) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var taken: Array = gs.flags.get("ch1a_wood_taken", []) as Array
	if taken.has(idx):
		return
	taken.append(idx)
	gs.flags["ch1a_wood_taken"] = taken
	var count: int = taken.size()
	gs.flags["ch1a_wood_count"] = count
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"pickup")
	if is_instance_valid(node):
		node.queue_free()
	if EventsBus.ref != null:
		if count >= 3:
			EventsBus.ref.notification_requested.emit("Kayu bakar terkumpul (3/3)! Kembalilah menemui Tetua Bram.")
		else:
			EventsBus.ref.notification_requested.emit("Kayu bakar terkumpul (%d/3)" % count)


func _play_ch1a_bram_wood_check() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	var count: int = int(gs.flags.get("ch1a_wood_count", 0))
	if count < 3:
		await play_narration([
			"Baru %d ikat kayu bakar? Kumpulkan 3 ikat di pinggiran desa dulu, baru kembali padaku." % count,
		], "Tetua Bram")
		_busy = false
		return

	await play_narration([
		"Bagus... tanganmu memang terbiasa bekerja keras, %s." % gs.player_name,
		"Gubuk di sisi desa sekarang boleh kau tempati. Ambil juga pakaian desa bersih ini—jangan terus memakai kain budak yang sobek itu.",
		"Warga di sini ramah kalau kau sudah mau membaur. Istirahatlah dulu... oh, sepertinya si kecil Mila sedang mencarimu di dekat sini.",
	], "Tetua Bram")

	gs.skin_id = &"mc2"
	gs.story_stage = 5
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		EventsBus.ref.skin_changed.emit(gs.skin_id)
		EventsBus.ref.notification_requested.emit("Pakaian desa dipakai! Temui Mila di dekat sumur desa.")
	_spawn_ch1a_mila()
	_busy = false


func _spawn_ch1a_mila() -> void:
	if SceneService.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl):
		return
	var parent_node: Node = pl.get_parent()
	if parent_node == null:
		return
	if _mila_node != null and is_instance_valid(_mila_node):
		_mila_node.queue_free()

	var mila: Node2D = Node2D.new()
	mila.name = "StoryMila"
	mila.position = pl.position + Vector2(44.0, 22.0)

	var spr: Sprite2D = Sprite2D.new()
	var tex: Texture2D = ResourceLoader.load("res://assets/art/npc/npc_mc_girl.png") as Texture2D
	spr.texture = tex
	spr.region_enabled = true
	spr.region_rect = Rect2(0, 168, 64, 56) # idle_down frame 0
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.scale = Vector2(0.84, 0.84)
	spr.offset = Vector2(0.0, -24.0)
	mila.add_child(spr)

	var lbl: Label = Label.new()
	lbl.text = "Mila"
	lbl.position = Vector2(-12.0, -40.0)
	lbl.add_theme_color_override("font_color", Color(0.98, 0.94, 0.86))
	lbl.add_theme_color_override("font_shadow_color", Color(0.024, 0.004, 0.02, 1.0))
	lbl.add_theme_constant_override("shadow_offset_x", 1)
	lbl.add_theme_constant_override("shadow_offset_y", 1)
	mila.add_child(lbl)

	var ia: Interactable = Interactable.new()
	ia.collision_layer = 64
	ia.collision_mask = 0
	ia.prompt_key = "Bicara dengan Mila [E]"
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 24.0
	cs.shape = sh
	ia.add_child(cs)
	ia.interacted.connect(_on_mila_interacted)
	mila.add_child(ia)

	parent_node.add_child(mila)
	_mila_node = mila


func _on_mila_interacted(_actor: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 5:
		return
	_busy = true
	await play_narration([
		"Halo, Kakak %s! Aku Mila!" % gs.player_name,
		"Kakak kelihatan jauh lebih segar pakai baju baru! Tadi aku lihat Kakak kerja keras bawa kayu bakar sendirian.",
		"Ini, aku bawakan roti hangat sisa dari penginapan. Makan ya, Kak! Gubuk Kakak juga sudah aku bantu sapu sedikit tadi.",
		"Kalau sudah malam, istirahat saja di desa. Aku senang akhirnya punya kakak di sini!",
	], "Mila")
	gs.hp = gs.total_max_hp()
	gs.stamina = gs.max_stamina
	gs.flags["ch1a_mila_met"] = true
	gs.story_stage = 6
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"heal")
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.notification_requested.emit("Bab 1A selesai! Istirahat di gubuk desa [E] saat kamu siap lanjut ke Bab 1B.")
	_spawn_ch1b_rest_spot()
	_busy = false


func _spawn_ch1b_rest_spot() -> void:
	if SceneService.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	if _rest_node != null and is_instance_valid(_rest_node):
		_rest_node.queue_free()

	var rest: Interactable = Interactable.new()
	rest.name = "Ch1BRestSpot"
	rest.position = Vector2(540.0, 290.0)
	rest.collision_layer = 64
	rest.collision_mask = 0
	rest.prompt_key = "Istirahat Menuju Malam (Bab 1B) [E]"

	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 24.0
	cs.shape = sh
	rest.add_child(cs)

	var glow: Polygon2D = Polygon2D.new()
	glow.color = Color(1.0, 0.85, 0.42, 0.45)
	glow.polygon = PackedVector2Array([
		Vector2(-12, 0), Vector2(-8, -8), Vector2(0, -10), Vector2(8, -8),
		Vector2(12, 0), Vector2(8, 8), Vector2(0, 10), Vector2(-8, 8),
	])
	rest.add_child(glow)

	rest.interacted.connect(_on_ch1b_rest_interacted)
	pl.get_parent().add_child(rest)
	_rest_node = rest


func _on_ch1b_rest_interacted(_actor: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	if GameStateStore.ref.story_stage != 6:
		return
	call_deferred(&"_play_ch1b_storm_raid")


func _play_ch1b_storm_raid() -> void:
	if _busy or GameStateStore.ref == null or SceneService.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref

	if _rest_node != null and is_instance_valid(_rest_node):
		_rest_node.queue_free()
		_rest_node = null

	# Ubah suasana menjadi malam badai
	gs.world_hour = 22.5
	if EventsBus.ref != null:
		EventsBus.ref.time_of_day_changed.emit(gs.world_hour)
	if AudioService.ref != null:
		AudioService.ref.play_bgm_id(&"battle")

	await play_narration([
		"Malam itu hujan badai turun sangat deras. Guntur menggelegar memecah keheningan Desa Lumina...",
		"Tiba-tiba suara jeritan warga dan derap langkah berat menggema dari arah gerbang desa!",
		"\"Bakar lumbungnya! Ikat yang masih muda, bunuh siapa saja yang menghalangi!\" — gerombolan Pemburu Budak menyerbu desa!",
	], "")

	await play_narration([
		"Kakak %s! Tolong... rumah-rumah dibakar! Aku takut!" % gs.player_name,
	], "Mila")

	await play_narration([
		"Mila berlari menerobos hujan ke arahmu. Namun sebelum kau sempat meraih tangannya, seorang Pemburu Budak menerjang dari kegelapan dan menebasnya tanpa ampun...",
		"Mila roboh di lumpur basah. Kau memeluk tubuh kecilnya yang mulai mendingin di tengah derasnya hujan.",
		"\"Ka...kak... jangan... tinggalin... desa...\" — senyum kecilnya padam untuk selamanya.",
		"Rasa takutmu lenyap, berganti amarah yang membakar dada. Kau tidak akan lari lagi!",
	], "")

	if _mila_node != null and is_instance_valid(_mila_node):
		_mila_node.queue_free()
		_mila_node = null

	# Munculkan 2 Pemburu Budak di Desa Lumina untuk pertarungan hidup-mati pertama
	gs.story_stage = 7
	gs.flags["ch1b_slavers_left"] = 2
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl != null and is_instance_valid(pl) and pl.get_parent() != null:
		var enemy_ps: PackedScene = ResourceLoader.load("res://systems/enemies/enemy_base.tscn") as PackedScene
		var slaver_data: EnemyData = ResourceLoader.load("res://data/enemies/bandit.tres") as EnemyData
		if slaver_data == null:
			slaver_data = ResourceLoader.load("res://data/enemies/goblin.tres") as EnemyData
		if enemy_ps != null and slaver_data != null:
			var offsets: Array[Vector2] = [Vector2(88.0, 24.0), Vector2(-84.0, 36.0)]
			for i: int in offsets.size():
				var en: Node2D = enemy_ps.instantiate() as Node2D
				en.name = "Ch1BSlaver_%d" % i
				en.position = pl.position + offsets[i]
				en.set("data", slaver_data)
				pl.get_parent().add_child(en)

	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 1B: Kalahkan 2 Pemburu Budak yang menyerbu Desa Lumina!")
	_busy = false


func _play_ch1b_aftermath() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	gs.story_stage = 8
	gs.world_hour = 6.5
	if AudioService.ref != null:
		AudioService.ref.play_bgm_id(&"village")
		AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		EventsBus.ref.time_of_day_changed.emit(gs.world_hour)

	# Rebut Pedang Besi pertama dari jasad pemburu budak
	if not gs.owned_weapons.has(&"iron_sword"):
		gs.owned_weapons.append(&"iron_sword")
	gs.equipped_weapon_id = &"iron_sword"
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.inventory_changed.emit()

	await play_narration([
		"Pemburu budak terakhir tumbang di lumpur. Sisanya kabur ke arah Hutan Lumina sambil menyeret beberapa warga desa yang dirantai.",
		"Dengan tangan gemetar, kau mengambil sebilah Pedang Besi dari jasad penyerang itu.",
		"Fajar menyingsing dingin berselimut kabut dan bau asap. Sebelum mengejar mereka ke hutan, kau harus memakamkan Mila dengan layak...",
	], gs.player_name)

	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 1B selesai! Pedang Besi diperoleh. Lanjut ke Bab 1C: Pemakaman Mila.")
	_busy = false


func play_narration(lines: Array[String], speaker: String = "") -> void:
	if EventsBus.ref == null or lines.is_empty():
		return
	var dlg: DialogueData = DialogueData.new()
	dlg.speaker_key = speaker
	dlg.line_keys = PackedStringArray(lines)
	EventsBus.ref.dialogue_requested.emit(dlg)
	await EventsBus.ref.dialogue_finished
	if _in_cutscene and SceneService.ref != null:
		var pl: Player = SceneService.ref.get_current_player() as Player
		if pl != null and is_instance_valid(pl):
			pl.state_machine.transition_to(&"Locked")


func _build_cutscene_bars() -> void:
	var bar_layer: CanvasLayer = CanvasLayer.new()
	bar_layer.layer = 9
	add_child(bar_layer)

	_bar_top = ColorRect.new()
	_bar_top.color = Color(0.02, 0.02, 0.03, 1.0)
	_bar_top.anchor_left = 0.0
	_bar_top.anchor_right = 1.0
	_bar_top.anchor_top = 0.0
	_bar_top.anchor_bottom = 0.0
	_bar_top.offset_top = 0.0
	_bar_top.offset_bottom = 0.0
	_bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar_top.visible = false
	bar_layer.add_child(_bar_top)

	_bar_bottom = ColorRect.new()
	_bar_bottom.color = Color(0.02, 0.02, 0.03, 1.0)
	_bar_bottom.anchor_left = 0.0
	_bar_bottom.anchor_right = 1.0
	_bar_bottom.anchor_top = 1.0
	_bar_bottom.anchor_bottom = 1.0
	_bar_bottom.offset_top = 0.0
	_bar_bottom.offset_bottom = 0.0
	_bar_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar_bottom.visible = false
	bar_layer.add_child(_bar_bottom)


func begin_cutscene() -> void:
	if _in_cutscene or not is_inside_tree():
		return
	_in_cutscene = true
	var hud: Control = get_tree().root.find_child("HUD", true, false) as Control
	if hud != null:
		_hud_was_visible = hud.visible
		hud.visible = false
	var tc: Control = get_tree().root.find_child("TouchControls", true, false) as Control
	if tc != null:
		_touch_was_visible = tc.visible
		tc.visible = false
	if SceneService.ref != null:
		var pl: Player = SceneService.ref.get_current_player() as Player
		if pl != null and is_instance_valid(pl):
			pl.state_machine.transition_to(&"Locked")
	_bar_top.visible = true
	_bar_bottom.visible = true
	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_property(_bar_top, "offset_bottom", 22.0, 0.30)
	tw.tween_property(_bar_bottom, "offset_top", -22.0, 0.30)
	await tw.finished


func end_cutscene() -> void:
	if not _in_cutscene:
		return
	_in_cutscene = false
	if is_inside_tree():
		await _pan_camera(Vector2.ZERO, 0.25)
		var tw: Tween = create_tween().set_parallel(true)
		tw.tween_property(_bar_top, "offset_bottom", 0.0, 0.25)
		tw.tween_property(_bar_bottom, "offset_top", 0.0, 0.25)
		await tw.finished
	_bar_top.visible = false
	_bar_bottom.visible = false
	if is_inside_tree():
		var hud: Control = get_tree().root.find_child("HUD", true, false) as Control
		if hud != null:
			hud.visible = _hud_was_visible
		var tc: Control = get_tree().root.find_child("TouchControls", true, false) as Control
		if tc != null:
			tc.visible = _touch_was_visible
	if SceneService.ref != null:
		var pl: Player = SceneService.ref.get_current_player() as Player
		if pl != null and is_instance_valid(pl) and pl.state_machine.is_in(&"Locked"):
			pl.state_machine.transition_to(&"Idle")


func _pan_camera(target_offset: Vector2, duration: float) -> void:
	if not is_inside_tree() or SceneService.ref == null:
		return
	var pl: Player = SceneService.ref.get_current_player() as Player
	if pl == null or not is_instance_valid(pl) or pl.camera == null:
		return
	if duration <= 0.02:
		pl.camera.offset = target_offset
		return
	var tw: Tween = create_tween()
	tw.tween_property(pl.camera, "offset", target_offset, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished


func _guide_to_portal(portal_name: String, target_rid: StringName, title_text: String, body_text: String) -> void:
	if not is_inside_tree():
		return
	var portal: Node2D = get_tree().root.find_child(portal_name, true, false) as Node2D
	if portal != null and is_instance_valid(portal):
		_waypoint_pos = portal.global_position
		_has_waypoint = true
		_add_bobbing_beacon(portal, Vector2(0.0, -14.0), Color(1.0, 0.86, 0.28, 0.95))
	elif target_rid == &"forest":
		_waypoint_pos = Vector2(4240.0, 4250.0)
		_has_waypoint = true
	elif target_rid == &"village":
		_waypoint_pos = Vector2(3512.0, 3660.0)
		_has_waypoint = true
	if _feature_tooltip != null:
		_feature_tooltip.show_action(title_text, body_text, [])


func _clear_waypoint() -> void:
	_has_waypoint = false
	_waypoint_pos = Vector2.ZERO
	if _waypoint_arrow != null and is_instance_valid(_waypoint_arrow):
		_waypoint_arrow.queue_free()
	_waypoint_arrow = null


func _make_branch_texture() -> Texture2D:
	var pal: Dictionary = {
		".": Color(0, 0, 0, 0),
		"o": Color(0.16, 0.09, 0.04, 1.0),
		"d": Color(0.38, 0.22, 0.10, 1.0),
		"m": Color(0.56, 0.36, 0.17, 1.0),
		"l": Color(0.72, 0.50, 0.26, 1.0),
		"g": Color(0.24, 0.54, 0.22, 1.0),
		"h": Color(0.42, 0.74, 0.32, 1.0),
	}
	var rows: Array[String] = [
		"..........oo....",
		".........ohgo...",
		"........oggo....",
		"....ooo.oo......",
		"..oollmmooo.....",
		".olmmdmmdo......",
		".odmddo.........",
		"..oooo..........",
	]
	var img: Image = Image.create(16, 8, false, Image.FORMAT_RGBA8)
	for y: int in rows.size():
		var r: String = rows[y]
		for x: int in r.length():
			img.set_pixel(x, y, pal.get(r[x], Color(0, 0, 0, 0)) as Color)
	return ImageTexture.create_from_image(img)


func _spawn_prolog_riverbank_props() -> void:
	if SceneService.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var parent_node: Node = pl.get_parent()
	if parent_node.get_node_or_null("PrologAmbushBush") != null:
		return
	var rocks: Array[Array] = [
		[Vector2(-20.0, 12.0), TEX_ROCK_RIVER],
		[Vector2(22.0, 16.0), TEX_ROCK_SMALL],
		[Vector2(-52.0, -4.0), TEX_ROCK_SMALL],
	]
	for item: Array in rocks:
		var spr: Sprite2D = Sprite2D.new()
		spr.position = pl.position + (item[0] as Vector2)
		spr.texture = item[1] as Texture2D
		parent_node.add_child(spr)
		_prolog_nodes.append(spr)

	var ambush_bush: Sprite2D = Sprite2D.new()
	ambush_bush.name = "PrologAmbushBush"
	ambush_bush.position = pl.position + Vector2(-64.0, 24.0)
	ambush_bush.texture = TEX_BUSH_GREEN
	parent_node.add_child(ambush_bush)
	_prolog_nodes.append(ambush_bush)

	var deco_bush: Sprite2D = Sprite2D.new()
	deco_bush.position = pl.position + Vector2(50.0, 38.0)
	deco_bush.texture = TEX_BUSH_GREEN
	parent_node.add_child(deco_bush)
	_prolog_nodes.append(deco_bush)


func _add_bobbing_beacon(parent: Node2D, base_pos: Vector2, col: Color) -> void:
	var arrow: Polygon2D = Polygon2D.new()
	arrow.name = "Beacon"
	arrow.color = Color(0.08, 0.04, 0.02, 0.96)
	arrow.position = base_pos
	arrow.z_index = 35
	arrow.polygon = PackedVector2Array([
		Vector2(-5.0, -5.0), Vector2(5.0, -5.0), Vector2(0.0, 4.0),
	])
	var inner: Polygon2D = Polygon2D.new()
	inner.color = col
	inner.polygon = PackedVector2Array([
		Vector2(-3.5, -4.0), Vector2(3.5, -4.0), Vector2(0.0, 2.0),
	])
	arrow.add_child(inner)
	parent.add_child(arrow)
	var tw: Tween = arrow.create_tween().set_loops()
	tw.tween_property(arrow, "position:y", base_pos.y - 3.5, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(arrow, "position:y", base_pos.y, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _pose_player(pose_name: String, dir: Vector2) -> void:
	if SceneService.ref == null:
		return
	var pl: Player = SceneService.ref.get_current_player() as Player
	if pl == null or not is_instance_valid(pl):
		return
	pl.update_facing(dir)
	pl.play_directional_anim(pose_name, false)


func _move_player_to(target_pos: Vector2, duration: float) -> void:
	if not is_inside_tree() or SceneService.ref == null:
		return
	var pl: Player = SceneService.ref.get_current_player() as Player
	if pl == null or not is_instance_valid(pl):
		return
	var delta_v: Vector2 = target_pos - pl.position
	if delta_v.length_squared() > 1.0:
		pl.update_facing(delta_v)
	pl.play_directional_anim("walk", true)
	var tw: Tween = create_tween()
	tw.tween_property(pl, "position", target_pos, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished
	if is_instance_valid(pl):
		pl.play_directional_anim("idle", false)


func prompt_player_name() -> String:
	_name_confirmed = false
	_name_input.text = GameStateStore.ref.player_name if GameStateStore.ref != null else "Arka"
	_name_modal.visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	get_tree().paused = true
	_name_input.grab_focus()
	_name_input.select_all()

	while not _name_confirmed:
		await get_tree().process_frame

	var result: String = _name_input.text.strip_edges()
	if result.is_empty():
		result = "Arka"
	_name_modal.visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_tree().paused = false
	return result


func _build_name_modal() -> void:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.09, 0.13, 0.96)
	sb.set_border_width_all(2)
	sb.border_color = Color(0.95, 0.80, 0.36, 0.95)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(10)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_name_modal = PanelContainer.new()
	_name_modal.visible = false
	_name_modal.add_theme_stylebox_override("panel", sb)
	_name_modal.custom_minimum_size = Vector2(220.0, 88.0)
	center.add_child(_name_modal)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_name_modal.add_child(vbox)

	var title: Label = Label.new()
	title.text = "Siapa namamu?"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.theme_type_variation = &"HeadLabel"
	vbox.add_child(title)

	_name_input = LineEdit.new()
	_name_input.text = "Arka"
	_name_input.max_length = 16
	_name_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_input.text_submitted.connect(func(_t: String) -> void: _name_confirmed = true)
	vbox.add_child(_name_input)

	var ok_btn: Button = Button.new()
	ok_btn.text = "Konfirmasi"
	ok_btn.pressed.connect(func() -> void: _name_confirmed = true)
	vbox.add_child(ok_btn)
