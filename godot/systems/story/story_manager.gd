class_name StoryManager
extends Control
## Pengelola alur cerita, cutscene, properti kisah, dan pilihan pemain Legenda Lumina
## (Prolog -> Bab 1A/1B/1C/1D -> Bab 2 -> Bab 3 -> Bab 4 Investigasi & Pilihan -> Bab 5 Kota Lumina & Arsip Akademi).

static var ref: StoryManager = null

const TEX_BUSH_BERRY: Texture2D = preload("res://assets/art/nature/bush_berry.png")
const TEX_BUSH_GREEN: Texture2D = preload("res://assets/art/nature/bush_green.png")
const TEX_ROCK_RIVER: Texture2D = preload("res://assets/art/nature/rock_river.png")
const TEX_ROCK_SMALL: Texture2D = preload("res://assets/art/nature/rock_small.png")
const TEX_MILA_SHEET: Texture2D = preload("res://assets/art/npc/npc_mc_girl.png")
const TEX_WOODPILE: Texture2D = preload("res://assets/art/props/prop_woodpile.png")
const TEX_TOMBSTONE: Texture2D = preload("res://assets/art/props/prop_tombstone.png")
const TEX_RUNESTONE: Texture2D = preload("res://assets/art/props/prop_runestone.png")
const TEX_CAVE_CRYSTAL: Texture2D = preload("res://assets/art/props/prop_cave_crystal.png")
const TEX_LANTERN_REST: Texture2D = preload("res://assets/art/interior/int_lantern.png")

const UI_SLOT_TEX: Texture2D = preload("res://assets/art/ui/slot.png")
const UI_SLOT_SEL_TEX: Texture2D = preload("res://assets/art/ui/slot_sel.png")
const UI_BTN_HOVER_TEX: Texture2D = preload("res://assets/art/ui/wood_button_hover.png")
const UI_IC_SCROLL: Texture2D = preload("res://assets/art/ui/ic_scroll.png")
const UI_IC_HOLY: Texture2D = preload("res://assets/art/ui/ic_holy.png")
const MC_PIXEL_SKIN: String = "outlander_m_v7"
const UI_HERO_MC2: Texture2D = preload("res://assets/rig/outlander_m_v7/sheet.png")
const UI_HERO_SLAVE: Texture2D = UI_HERO_MC2
const COL_MODAL_DIM: Color = Color(0.024, 0.004, 0.02, 0.56)
const COL_MODAL_INK: Color = Color(0.329, 0.098, 0.125, 1.0)
const COL_MODAL_MUTED: Color = Color(0.45, 0.31, 0.22, 1.0)
const COL_MODAL_SEL: Color = Color(0.84, 0.65, 0.28, 0.45)
const COL_MODAL_FOCUS_GOLD: Color = Color(1.0, 0.90, 0.52, 1.0)
const COL_BAR_WARM: Color = Color(0.024, 0.004, 0.02, 1.0)
const NAME_MAX_LEN: int = 16

const CUTSCENE_SPEAKER_SKINS: Dictionary = {
	"Tetua Bram": "elder_bram_v7",
	"Pemburu Raka": "ranger_v7",
	"Pertapa Sura": "hermit_swamp_v7",
	"Penjaga Nila": "frost_warden_v7",
	"Pendeta Elian": "priest_light_v7",
	"Arsiparis Akademi": "archivist_v7",
	"Kapten Bratasena": "brute_knight_v7",
	"Guru Tua Akademi": "mage_v7",
	"Guru Lestari": "healer_sage_v7",
	"Lina": "villager_petite_v7",
	"Sambo": "pengelana_v7",
	"Pak Besi": "smith_heavy_v7",
	"Pak Darto": "farmer_v7",
	"Nenek Ratih": "outlander_f_v7",
}

const PATH_ENEMY_SCENE: String = "res://systems/enemies/enemy_base.tscn"
const PATH_ENEMY_SLAVER: String = "res://data/enemies/slaver.tres"
const PATH_ENEMY_SLAVER_CAPTAIN: String = "res://data/enemies/slaver_captain.tres"

# Koordinat lokal kanonik pada masing-masing peta (dikonversi ke koordinat global BenuaWorld otomatis).
const VILLAGE_WOOD_SPOTS: Array[Vector2] = [
	Vector2(256.0, 210.0),
	Vector2(748.0, 290.0),
	Vector2(660.0, 560.0),
]
const VILLAGE_REST_POS: Vector2 = Vector2(416.0, 496.0)
const VILLAGE_MILA_GRAVE_POS: Vector2 = Vector2(846.0, 148.0)
const FOREST_TRACK_SPOTS: Array[Vector2] = [
	Vector2(420.0, 320.0),
	Vector2(220.0, 590.0),
]
const DEEPWOOD_CONTRACT_POS: Vector2 = Vector2(1020.0, 1296.0)
const DEEPWOOD_CAPTAIN_POS: Vector2 = Vector2(1020.0, 1298.0)
const CAVE_STELE_POS: Vector2 = Vector2(860.0, 440.0)
const SNOW_RELIEF_POS: Vector2 = Vector2(640.0, 265.0)

## Mode cepat tanpa blokir input untuk pengujian otomatis headless.
var headless_fast_mode: bool = false
var pending_test_name: String = ""
var pending_test_choice: String = ""
var recorded_dialogues: Array[Dictionary] = []

var _busy: bool = false
var _name_overlay: Control = null
var _name_root: Control = null
var _name_modal: PanelContainer = null
var _name_portrait_atlas: AtlasTexture = null
var _name_count_lbl: Label = null
var _name_input: LineEdit = null
var _name_default_btn: Button = null
var _name_confirm_btn: Button = null
var _name_hint_lbl: Label = null
var _name_tween: Tween = null
var _name_confirmed: bool = false
var _choice_overlay: Control = null
var _choice_root: Control = null
var _choice_modal: PanelContainer = null
var _choice_title_lbl: Label = null
var _choice_buttons_box: VBoxContainer = null
var _choice_hint_lbl: Label = null
var _choice_buttons: Array[Button] = []
var _choice_focus_idx: int = 0
var _choice_tween: Tween = null
var _choice_confirmed: bool = false
var _choice_result: String = ""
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
var _permanent_grave_node: Node2D = null
var _stage_nodes: Array[Node] = []


func _enter_tree() -> void:
	ref = self


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.disconnect(_on_map_changed)
		if EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
			EventsBus.ref.enemy_defeated.disconnect(_on_enemy_defeated)
	if _name_tween != null and _name_tween.is_valid():
		_name_tween.kill()
	_name_tween = null
	if _choice_tween != null and _choice_tween.is_valid():
		_choice_tween.kill()
	_choice_tween = null
	if ref == self:
		ref = null


func _ready() -> void:
	name = "StoryManager"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_cutscene_bars()
	_build_name_modal()
	_build_choice_modal()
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


## Mengonversi koordinat lokal suatu peta menjadi koordinat milik parent player
## (di BenuaWorld: parent adalah Chunks pada koordinat global; di peta mandiri/interior: lokal langsung).
func region_to_parent_pos(region_id: StringName, local_pos: Vector2) -> Vector2:
	if SceneService.ref != null and SceneService.ref.get_benua_world() != null and WorldLayout.is_benua_id(region_id):
		var rect: Rect2i = WorldLayout.get_rect(region_id)
		return Vector2(rect.position) + local_pos
	return local_pos


func _cleanup_stage_nodes() -> void:
	for n: Node in _stage_nodes:
		if is_instance_valid(n):
			n.queue_free()
	_stage_nodes.clear()
	for pn: Node in _prolog_nodes:
		if is_instance_valid(pn):
			pn.queue_free()
	_prolog_nodes.clear()
	for wn: Area2D in _wood_nodes:
		if is_instance_valid(wn):
			wn.queue_free()
	_wood_nodes.clear()
	if _spring_node != null and is_instance_valid(_spring_node):
		_spring_node.queue_free()
	_spring_node = null
	if _rest_node != null and is_instance_valid(_rest_node):
		_rest_node.queue_free()
	_rest_node = null
	if _mila_node != null and is_instance_valid(_mila_node):
		_mila_node.queue_free()
	_mila_node = null
	if _permanent_grave_node != null and is_instance_valid(_permanent_grave_node):
		_permanent_grave_node.queue_free()
	_permanent_grave_node = null


func _active_region_id(gs: GameStateStore) -> StringName:
	if SceneService.ref != null and SceneService.ref.get_benua_world() != null:
		var pl: Node2D = SceneService.ref.get_current_player()
		if pl != null and is_instance_valid(pl):
			var at_rid: StringName = WorldLayout.region_at(pl.global_position)
			if at_rid != &"":
				return at_rid
	return WorldLayout.id_from_path(gs.current_map) if gs != null else &"village"


func is_modal_open() -> bool:
	return (_name_modal != null and _name_modal.visible) or (_choice_modal != null and _choice_modal.visible)


func _unhandled_input(event: InputEvent) -> void:
	if not is_modal_open():
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		if get_viewport() != null:
			get_viewport().set_input_as_handled()
		return
	if _choice_modal != null and _choice_modal.visible:
		var k: InputEventKey = event as InputEventKey
		var move_up: bool = event.is_action_pressed(&"ui_up") or (k != null and k.pressed and not k.echo and (k.keycode == KEY_W or k.keycode == KEY_UP))
		var move_down: bool = not move_up and (event.is_action_pressed(&"ui_down") or (k != null and k.pressed and not k.echo and (k.keycode == KEY_S or k.keycode == KEY_DOWN)))
		if move_up:
			_move_choice_focus(-1)
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
			return
		if move_down:
			_move_choice_focus(1)
			if get_viewport() != null:
				get_viewport().set_input_as_handled()
			return
		if k != null and k.pressed and not k.echo:
			var num_idx: int = -1
			match k.keycode:
				KEY_1, KEY_KP_1:
					num_idx = 0
				KEY_2, KEY_KP_2:
					num_idx = 1
				KEY_3, KEY_KP_3:
					num_idx = 2
				KEY_4, KEY_KP_4:
					num_idx = 3
			if num_idx >= 0 and num_idx < _choice_buttons.size():
				_activate_choice_index(num_idx)
				if get_viewport() != null:
					get_viewport().set_input_as_handled()


func _register_stage_node(node: Node) -> void:
	_stage_nodes.append(node)


# ==============================================================================
# PROLOG (STAGE 0 -> 2): TERDAMPAR DI SUNGAI SENJA -> MATA AIR -> DESA LUMINA
# ==============================================================================

func start_prolog() -> void:
	if _busy or GameStateStore.ref == null or SceneService.ref == null:
		return
	_busy = true
	_cleanup_stage_nodes()
	var gs: GameStateStore = GameStateStore.ref
	gs.set_story_stage(0)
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

	await SceneService.ref.change_map("res://maps/river.tscn", &"default", not headless_fast_mode)
	_spawn_prolog_riverbank_props()
	_spawn_prolog_survival_items(false)
	_spawn_reflection_spring()

	await begin_cutscene()
	_pose_player("die", Vector2.RIGHT)
	await _pan_camera(Vector2(0.0, -44.0), 0.01)
	await _pan_camera(Vector2.ZERO, 0.9)

	await play_narration([
		"Dingin... suara arus sungai yang deras memenuhi telingamu.",
		"Kau terdampar sendirian di bebatuan tepi Sungai Senja. Pakaianmu koyak, dan bekas belenggu masih memerah di pergelangan tangan.",
		"Kepalamu berdenyut hebat. Kau bahkan tidak bisa mengingat namamu sendiri...",
	], "")

	_pose_player("hurt", Vector2.DOWN)
	if not headless_fast_mode and is_inside_tree():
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

	gs.set_story_stage(1)
	if _feature_tooltip != null and not headless_fast_mode:
		var act_hint: String = "Tombol Aksi" if gs.is_touch_enabled() else "[E]"
		_feature_tooltip.show_action("Mata Air Refleksi", "Dekati mata air berkilau & tekan %s" % act_hint, [])
	_busy = false


func _on_map_changed(map_path: String, _spawn: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var rid: StringName = WorldLayout.id_from_path(map_path)
	_clear_waypoint()
	_cleanup_stage_nodes()
	if rid != &"river" and rid != &"forest" and _feature_tooltip != null:
		_feature_tooltip.hide_tooltip()
	if rid == &"river" and gs.story_stage == 1:
		call_deferred(&"_spawn_reflection_spring")
	elif rid == &"river" and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 1:
		call_deferred(&"_spawn_prolog_survival_items")
	elif rid == &"river" and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 2:
		call_deferred(&"_respawn_prolog_bandit_if_missing")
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
	elif rid == &"village" and gs.story_stage == 7:
		call_deferred(&"_respawn_ch1b_slavers_if_missing")
	elif rid == &"village" and gs.story_stage == 8:
		call_deferred(&"_spawn_ch1c_mila_grave")
	elif rid == &"village" and gs.story_stage >= 9 and bool(gs.flags.get("mila_buried", false)):
		call_deferred(&"_spawn_permanent_mila_grave")
	elif rid == &"forest" and gs.story_stage == 9:
		call_deferred(&"_spawn_ch1d_forest_tracks")
	elif rid == &"deepwood" and gs.story_stage == 10:
		call_deferred(&"_setup_ch1d_deepwood")
	elif rid == &"cave" and gs.story_stage == 12:
		call_deferred(&"_setup_ch2_cave")
	elif rid == &"swamp" and gs.story_stage == 13 and bool(gs.flags.get("boss_witch", false)) and not bool(gs.flags.get("ch2_morgath_resolved", false)):
		call_deferred(&"_play_ch2_morgath_aftermath")
	elif rid == &"snow" and gs.story_stage == 14:
		call_deferred(&"_setup_ch3_snow")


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

	var pool_spr: Sprite2D = Sprite2D.new()
	pool_spr.name = "Sprite2D"
	pool_spr.texture = _make_spring_texture()
	pool_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spring.add_child(pool_spr)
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
	gs.flags["prolog_step"] = 1
	gs.flags["prolog_berry"] = false
	gs.flags["prolog_branch"] = false
	gs.set_story_stage(2)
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
	if headless_fast_mode:
		_spawn_prolog_survival_items()
	else:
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
	if done_cnt < 2 and _feature_tooltip != null and not headless_fast_mode:
		var act_hint: String = "Tombol Aksi" if gs.is_touch_enabled() else "[E]"
		_feature_tooltip.update_action("Petik Buah Liar & ambil Dahan Kayu %s (%d/2)" % [act_hint, done_cnt])
	if got_berry and got_branch:
		if headless_fast_mode:
			_start_prolog_combat_tutorial()
		else:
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
	if _feature_tooltip != null and not headless_fast_mode:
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


func _make_prolog_bandit_data() -> EnemyData:
	var base: EnemyData = ResourceLoader.load(PATH_ENEMY_SLAVER) as EnemyData
	if base == null:
		return null
	var tut: EnemyData = base.duplicate() as EnemyData
	if tut == null:
		return null
	tut.max_hp = 24
	tut.attack = 9
	tut.defense = 1
	tut.move_speed = 42.0
	tut.exp_reward = 10
	tut.gold_min = 2
	tut.gold_max = 5
	tut.drop_item_id = &"tusk"
	return tut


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

		var enemy_ps: PackedScene = ResourceLoader.load(PATH_ENEMY_SCENE) as PackedScene
		var bandit_data: EnemyData = _make_prolog_bandit_data()
		if enemy_ps != null and bandit_data != null:
			spawned_en = enemy_ps.instantiate() as Node2D
			spawned_en.name = "PrologBandit"
			spawned_en.position = bush_pos + Vector2(14.0, -4.0)
			spawned_en.set("data", bandit_data)
			spawned_en.set_physics_process(false)
			pl.get_parent().add_child(spawned_en)
			_prolog_nodes.append(spawned_en)

	await play_narration([
		"Srek... srek... Seorang Bandit Pengintai melompat keluar dari semak!",
	], "")

	if spawned_en != null and is_instance_valid(spawned_en):
		spawned_en.set_physics_process(true)

	_busy = false
	if _feature_tooltip != null and not headless_fast_mode:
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
			_feature_tooltip.show_action("5. Serang Balik!", "Tekan %s untuk mengalahkan Bandit Pengintai" % atk_hint, [])


func _respawn_prolog_bandit_if_missing() -> void:
	if _busy or GameStateStore.ref == null or SceneService.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 2 or int(gs.flags.get("prolog_step", 0)) != 2:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var parent_n: Node = pl.get_parent()
	for ch: Node in parent_n.get_children():
		if is_instance_valid(ch) and not ch.is_queued_for_deletion() and String(ch.name).begins_with("PrologBandit"):
			var hp_v: Variant = ch.get("hp")
			if hp_v == null or int(hp_v) > 0:
				return
	var enemy_ps: PackedScene = ResourceLoader.load(PATH_ENEMY_SCENE) as PackedScene
	var bandit_data: EnemyData = _make_prolog_bandit_data()
	if enemy_ps == null or bandit_data == null:
		return
	var ambush_bush: Node2D = parent_n.get_node_or_null("PrologAmbushBush") as Node2D
	var spawn_pos: Vector2 = (ambush_bush.position + Vector2(14.0, -4.0)) if ambush_bush != null else (pl.position + Vector2(-42.0, 20.0))
	var spawned_en: Node2D = enemy_ps.instantiate() as Node2D
	spawned_en.name = "PrologBandit"
	spawned_en.position = spawn_pos
	spawned_en.set("data", bandit_data)
	parent_n.add_child(spawned_en)
	_prolog_nodes.append(spawned_en)


func _respawn_ch1b_slavers_if_missing() -> void:
	if _busy or GameStateStore.ref == null or SceneService.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 7:
		return
	var left: int = int(gs.flags.get("ch1b_slavers_left", 2))
	if left <= 0:
		call_deferred(&"_play_ch1b_aftermath")
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var parent_n: Node = pl.get_parent()
	var alive_existing: int = 0
	for ch: Node in parent_n.get_children():
		if is_instance_valid(ch) and not ch.is_queued_for_deletion() and String(ch.name).begins_with("Ch1BSlaver"):
			var hp_v: Variant = ch.get("hp")
			if hp_v == null or int(hp_v) > 0:
				alive_existing += 1
	var need: int = left - alive_existing
	if need <= 0:
		return
	var enemy_ps: PackedScene = ResourceLoader.load(PATH_ENEMY_SCENE) as PackedScene
	var slaver_data: EnemyData = ResourceLoader.load(PATH_ENEMY_SLAVER) as EnemyData
	if enemy_ps == null or slaver_data == null:
		return
	var offsets: Array[Vector2] = [Vector2(88.0, 24.0), Vector2(-84.0, 36.0)]
	for i: int in need:
		var en: Node2D = enemy_ps.instantiate() as Node2D
		en.name = "Ch1BSlaver_%d" % (alive_existing + i)
		en.position = pl.position + offsets[i % offsets.size()]
		en.set("data", slaver_data)
		parent_n.add_child(en)
		_register_stage_node(en)
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 1B: Kalahkan %d Pemburu Budak yang menyerbu Desa Lumina!" % left)


func _on_enemy_defeated(enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var cur_rid: StringName = _active_region_id(gs)

	if gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 2:
		call_deferred(&"_finish_prolog_combat_tutorial")
	elif gs.story_stage == 7 and enemy_id == &"slaver":
		var left: int = int(gs.flags.get("ch1b_slavers_left", 0)) - 1
		gs.flags["ch1b_slavers_left"] = maxi(0, left)
		if left <= 0:
			call_deferred(&"_play_ch1b_aftermath")
		elif EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Pemburu Budak tersisa: %d" % left)
	elif gs.story_stage == 10 and enemy_id == &"slaver_captain" and cur_rid == &"deepwood":
		gs.flags["ch1d_captain_defeated_in_deepwood"] = true
		call_deferred(&"_on_ch1d_captain_defeated")
	elif gs.story_stage == 12 and enemy_id == &"golemk" and cur_rid == &"cave":
		call_deferred(&"_on_ch2_golem_defeated")
	elif gs.story_stage == 13 and enemy_id == &"witch" and cur_rid == &"swamp":
		call_deferred(&"_play_ch2_morgath_aftermath")
	elif gs.story_stage == 14 and enemy_id == &"kryos" and cur_rid == &"snow":
		call_deferred(&"_on_ch3_kryos_defeated")


func _finish_prolog_combat_tutorial() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	gs.flags["prolog_step"] = 3
	if _feature_tooltip != null and not headless_fast_mode:
		await _feature_tooltip.complete_action("Menang!")
	await play_narration([
		"Hhh... syukurlah, kau berhasil mengalahkannya!",
		"Di balik hutan arah barat tampak kepulan asap cerobong Desa Lumina. Cek peta, lalu ikuti penunjuk jalan melewati hutan!",
	], gs.player_name)
	_busy = false
	if _feature_tooltip != null and not headless_fast_mode:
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
		"Temui Tetua Bram di sekitar alun-alun utara desa untuk meminta izin berteduh.",
	], gs.player_name)
	await end_cutscene()
	gs.set_story_stage(3)
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Prolog selesai! Temui Tetua Bram di Desa Lumina. Cek Jurnal [L] / Peta [M].")
	_busy = false


# ==============================================================================
# PENANGAN INTERAKSI NPC CERITA (STAGE 0..18)
# ==============================================================================

func try_handle_npc_interaction(npc_name_key: String, _npc: Node) -> bool:
	if _busy or GameStateStore.ref == null:
		return false
	var gs: GameStateStore = GameStateStore.ref
	var stage: int = gs.story_stage

	# Mulai kisah utama dari Pak Teguh saat masih di mode sandbox (stage 0)
	if stage == 0 and npc_name_key == "npc_teguh_name":
		call_deferred(&"_play_sandbox_prolog_offer")
		return true

	# Tetua Bram: Bab 1A (3, 4), Bab 1D (11), Bab 4 (16)
	if npc_name_key == "npc_elder_name":
		if stage == 3:
			call_deferred(&"_play_ch1a_bram_intro")
			return true
		if stage == 4:
			call_deferred(&"_play_ch1a_bram_wood_check")
			return true
		if stage == 11:
			call_deferred(&"_play_ch1d_bram_report")
			return true
		if stage == 16:
			call_deferred(&"_play_ch4_bram_confrontation")
			return true

	# Pemburu Raka: Bab 1D (9)
	if npc_name_key == "npc_hunter_name" and stage == 9 and not bool(gs.flags.get("ch1d_raka_met", false)):
		call_deferred(&"_play_ch1d_raka_briefing")
		return true

	# Sambo: Bab 1D (10)
	if npc_name_key == "npc_sambo_name" and stage == 10 and not bool(gs.flags.get("ch1d_sambo_met", false)):
		call_deferred(&"_play_ch1d_sambo_hint")
		return true

	# Pertapa Sura: Bab 2 (13)
	if npc_name_key == "npc_hermit_name" and stage == 13 and not bool(gs.flags.get("ch2_sura_met", false)):
		call_deferred(&"_play_ch2_sura_intro")
		return true

	# Penjaga Nila: Bab 3 (14)
	if npc_name_key == "npc_nila_name" and stage == 14 and not bool(gs.flags.get("ch3_nila_met", false)):
		call_deferred(&"_play_ch3_nila_intro")
		return true

	# Bab 4 Investigasi Tanpa Boss (stage 15): Pendeta Elian (Kuil) & Nenek Ratih (Danau Cermin)
	if stage == 15 and npc_name_key == "npc_priest_name" and not bool(gs.flags.get("ch4_clue_temple", false)):
		call_deferred(&"_play_ch4_temple_clue")
		return true
	if stage == 15 and npc_name_key == "npc_ratih_name" and not bool(gs.flags.get("ch4_clue_ratih", false)):
		call_deferred(&"_play_ch4_ratih_clue")
		return true

	# Bab 5 Kota Lumina (stage 17): Kapten Bratasena (Gerbang) & Arsiparis Akademi (Arsip)
	if stage == 17 and npc_name_key == "npc_bratasena" and not bool(gs.flags.get("ch5_gate_met", false)):
		call_deferred(&"_play_ch5_gate_welcome")
		return true
	if stage == 17 and npc_name_key == "npc_archivist":
		call_deferred(&"_play_ch5_archive_reveal")
		return true

	return false


func _play_sandbox_prolog_offer() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	await play_narration([
		"Arus Sungai Senja hari ini deras sekali, anak muda. Kadang dari hulu ada pengelana atau pelarian yang hanyut sampai bebatuan sini.",
		"Apakah kau ingin memulai kisah utama Legenda Lumina dari awal Prolog?",
	], "Pak Teguh")
	var pick: String = await prompt_story_choice("Mulai Kisah Utama?", [
		{"id": "start", "label": "Mulai Prolog (Terdampar di Sungai Senja)"},
		{"id": "stay", "label": "Tetap di Eksplorasi Bebas"},
	])
	_busy = false
	if pick == "start":
		call_deferred(&"start_prolog")


# ==============================================================================
# BAB 1A (STAGE 3 -> 6): KEHIDUPAN MEMBUMI DI DESA LUMINA
# ==============================================================================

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
	gs.set_story_stage(4)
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
	for i: int in VILLAGE_WOOD_SPOTS.size():
		if taken.has(i):
			continue
		var bundle: Interactable = Interactable.new()
		bundle.name = "FirewoodBundle_%d" % i
		bundle.position = region_to_parent_pos(&"village", VILLAGE_WOOD_SPOTS[i])
		bundle.collision_layer = 64
		bundle.collision_mask = 0
		bundle.prompt_key = "Ambil Kayu Bakar [E]"

		var cs: CollisionShape2D = CollisionShape2D.new()
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = 22.0
		cs.shape = sh
		bundle.add_child(cs)

		var wood_spr: Sprite2D = Sprite2D.new()
		wood_spr.name = "Sprite2D"
		wood_spr.texture = TEX_WOODPILE
		wood_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		wood_spr.scale = Vector2(0.72, 0.72)
		wood_spr.offset = Vector2(0.0, -6.0)
		bundle.add_child(wood_spr)
		_add_bobbing_beacon(bundle, Vector2(0.0, -18.0), Color(1.0, 0.86, 0.35, 0.95))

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
		"Warga di sini ramah kalau kau sudah mau membaur. Istirahatlah dulu... oh, sepertinya si kecil Mila sedang mencarimu di dekat sumur.",
	], "Tetua Bram")

	gs.skin_id = &"mc2"
	gs.set_story_stage(5)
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
	mila.position = region_to_parent_pos(&"village", Vector2(536.0, 392.0))

	var spr: Sprite2D = Sprite2D.new()
	spr.texture = TEX_MILA_SHEET
	spr.region_enabled = true
	spr.region_rect = Rect2(0, 168, 64, 56)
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
	ia.name = "Interactable"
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
	_add_bobbing_beacon(mila, Vector2(0.0, -52.0), Color(1.0, 0.90, 0.42, 0.95))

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
		"Kalau sudah malam, istirahat saja di gubuk desa. Aku senang akhirnya punya kakak di sini!",
	], "Mila")
	gs.add_item(&"bread_mila", 1)
	gs.hp = gs.total_max_hp()
	gs.stamina = gs.max_stamina
	gs.flags["ch1a_mila_met"] = true
	gs.set_story_stage(6)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"heal")
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.notification_requested.emit("Roti Hangat diterima! Istirahat di depan rumahmu [E] saat siap lanjut ke Bab 1B.")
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
	rest.position = region_to_parent_pos(&"village", VILLAGE_REST_POS)
	rest.collision_layer = 64
	rest.collision_mask = 0
	rest.prompt_key = "Istirahat Menuju Malam (Bab 1B) [E]"

	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 24.0
	cs.shape = sh
	rest.add_child(cs)

	var rest_spr: Sprite2D = Sprite2D.new()
	rest_spr.name = "Sprite2D"
	rest_spr.texture = TEX_LANTERN_REST
	rest_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rest_spr.offset = Vector2(0.0, -8.0)
	rest.add_child(rest_spr)
	_add_bobbing_beacon(rest, Vector2(0.0, -22.0), Color(1.0, 0.88, 0.45, 0.95))

	rest.interacted.connect(_on_ch1b_rest_interacted)
	pl.get_parent().add_child(rest)
	_rest_node = rest


func _on_ch1b_rest_interacted(_actor: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	if GameStateStore.ref.story_stage != 6:
		return
	call_deferred(&"_play_ch1b_storm_raid")


# ==============================================================================
# BAB 1B (STAGE 6 -> 8): SERBUAN MALAM BADAI & KEMATIAN MILA
# ==============================================================================

func _play_ch1b_storm_raid() -> void:
	if _busy or GameStateStore.ref == null or SceneService.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref

	if _rest_node != null and is_instance_valid(_rest_node):
		_rest_node.queue_free()
		_rest_node = null

	gs.world_hour = 22.5
	if WeatherOverlay.ref != null:
		WeatherOverlay.ref.set_weather(&"rain", true)
	if EventsBus.ref != null:
		EventsBus.ref.time_of_day_changed.emit(gs.world_hour)
	if AudioService.ref != null:
		AudioService.ref.play_bgm_id(&"battle")

	await play_narration([
		"Malam itu hujan badai turun sangat deras. Guntur menggelegar memecah keheningan Desa Lumina...",
		"Tiba-tiba suara jeritan warga dan derap langkah berat menggema dari arah gerbang selatan desa!",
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

	gs.flags["ch1b_slavers_left"] = 2
	gs.set_story_stage(7)
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl != null and is_instance_valid(pl) and pl.get_parent() != null:
		var enemy_ps: PackedScene = ResourceLoader.load(PATH_ENEMY_SCENE) as PackedScene
		var slaver_data: EnemyData = ResourceLoader.load(PATH_ENEMY_SLAVER) as EnemyData
		if enemy_ps != null and slaver_data != null:
			var offsets: Array[Vector2] = [Vector2(88.0, 24.0), Vector2(-84.0, 36.0)]
			for i: int in offsets.size():
				var en: Node2D = enemy_ps.instantiate() as Node2D
				en.name = "Ch1BSlaver_%d" % i
				en.position = pl.position + offsets[i]
				en.set("data", slaver_data)
				pl.get_parent().add_child(en)
				_register_stage_node(en)

	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 1B: Kalahkan 2 Pemburu Budak yang menyerbu Desa Lumina!")
	_busy = false


func _play_ch1b_aftermath() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	gs.world_hour = 6.5
	if WeatherOverlay.ref != null:
		WeatherOverlay.ref.set_weather(&"clear", false)
	if AudioService.ref != null:
		AudioService.ref.play_bgm_id(&"village")
		AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		EventsBus.ref.time_of_day_changed.emit(gs.world_hour)

	if not gs.owned_weapons.has(&"iron_sword"):
		gs.owned_weapons.append(&"iron_sword")
	gs.equipped_weapon_id = &"iron_sword"
	gs.set_story_stage(8)
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.inventory_changed.emit()

	await play_narration([
		"Pemburu budak terakhir tumbang di lumpur. Sisanya kabur ke arah Hutan Lumina sambil menyeret beberapa warga desa yang dirantai.",
		"Dengan tangan gemetar, kau mengambil sebilah Pedang Besi dari jasad penyerang itu.",
		"Fajar menyingsing dingin berselimut kabut dan bau asap. Sebelum mengejar mereka ke hutan, kau harus memakamkan Mila di bawah pohon rindang tepi timur laut desa...",
	], gs.player_name)

	_spawn_ch1c_mila_grave()
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 1C: Datangi pohon rindang timur laut desa untuk memakamkan Mila.")
	_busy = false


# ==============================================================================
# BAB 1C (STAGE 8 -> 9): PEMAKAMAN MILA & SUMPAH PITA MERAH
# ==============================================================================

func _spawn_ch1c_mila_grave() -> void:
	if SceneService.ref == null or GameStateStore.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var parent_node: Node = pl.get_parent()
	if parent_node.get_node_or_null("MilaGraveSpot") != null:
		return

	var spot: Interactable = Interactable.new()
	spot.name = "MilaGraveSpot"
	spot.position = region_to_parent_pos(&"village", VILLAGE_MILA_GRAVE_POS)
	spot.collision_layer = 64
	spot.collision_mask = 0
	spot.prompt_key = "Makamkan Mila [E]"

	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 26.0
	cs.shape = sh
	spot.add_child(cs)

	var grave_spr: Sprite2D = Sprite2D.new()
	grave_spr.name = "Sprite2D"
	grave_spr.texture = TEX_TOMBSTONE
	grave_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	grave_spr.offset = Vector2(0.0, -12.0)
	spot.add_child(grave_spr)

	var ribbon_spr: Sprite2D = Sprite2D.new()
	ribbon_spr.name = "RedRibbon"
	ribbon_spr.texture = _make_red_ribbon_texture()
	ribbon_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ribbon_spr.position = Vector2(0.0, -12.0)
	spot.add_child(ribbon_spr)
	_add_bobbing_beacon(spot, Vector2(0.0, -28.0), Color(0.98, 0.46, 0.42, 0.95))

	spot.interacted.connect(func(_a: Node) -> void: _on_mila_grave_interacted(spot))
	parent_node.add_child(spot)
	_register_stage_node(spot)


func _spawn_permanent_mila_grave() -> void:
	if SceneService.ref == null or GameStateStore.ref == null:
		return
	if not bool(GameStateStore.ref.flags.get("mila_buried", false)):
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var parent_node: Node = pl.get_parent()
	if parent_node.get_node_or_null("MilaGravePermanent") != null:
		return

	var spot: Interactable = Interactable.new()
	spot.name = "MilaGravePermanent"
	spot.position = region_to_parent_pos(&"village", VILLAGE_MILA_GRAVE_POS)
	spot.collision_layer = 64
	spot.collision_mask = 0
	spot.prompt_key = "Berziarah ke Makam Mila [E]"

	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 26.0
	cs.shape = sh
	spot.add_child(cs)

	var grave_spr: Sprite2D = Sprite2D.new()
	grave_spr.name = "Sprite2D"
	grave_spr.texture = TEX_TOMBSTONE
	grave_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	grave_spr.offset = Vector2(0.0, -12.0)
	spot.add_child(grave_spr)

	var ribbon_spr: Sprite2D = Sprite2D.new()
	ribbon_spr.name = "RedRibbon"
	ribbon_spr.texture = _make_red_ribbon_texture()
	ribbon_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ribbon_spr.position = Vector2(0.0, -12.0)
	spot.add_child(ribbon_spr)

	spot.interacted.connect(_on_permanent_mila_grave_interacted)
	parent_node.add_child(spot)
	_permanent_grave_node = spot


func _on_permanent_mila_grave_interacted(_actor: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	_busy = true
	var lines: Array[String] = []
	if gs.story_stage <= 10:
		lines = [
			"Bunga liar kecil masih segar di kaki nisan kayu Mila. Pita merah di pergelangan tanganmu terasa hangat.",
			"\"Tunggu sebentar lagi, Mila... aku sedang mengejar mereka ke Hutan Lumina untuk membawa pulang warga desa.\"",
		]
	elif gs.story_stage <= 13:
		lines = [
			"Seseorang dari desa baru saja menaruh kelopak bunga di makam Mila. Warga yang dulu ditawan telah kembali dengan selamat.",
			"\"Desa sudah aman, Mila. Sekarang aku harus mencari tahu siapa yang menjarah kristal-kristal benua ini.\"",
		]
	elif gs.story_stage <= 17:
		lines = [
			"Angin lembut menggoyangkan dedaunan di atas makam Mila. Kau merapikan pita merah di tanganmu dengan tenang.",
			"\"Ternyata bekas cahaya di tanganku membawa sejarah panjang, Mila. Apa pun kebenaran yang kutemukan, Desa Lumina tetap rumahku.\"",
		]
	else:
		lines = [
			"Sinar matahari menembus rimbunnya pohon di atas nisan Mila—tenang dan hangat, persis seperti senyum kecilnya dahulu.",
			"\"Seluruh catatan Arsip Akademi sudah terbuka, Mila. Perjalanan ke jalur timur sebentar lagi dimulai, dan janjiku padamu akan selalu kubawa.\"",
		]
	await play_narration(lines, gs.player_name)
	gs.flags["mila_grave_visited"] = true
	gs.stamina = gs.max_stamina
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
	_busy = false


func _on_mila_grave_interacted(spot: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 8:
		return
	_busy = true
	await begin_cutscene()
	await play_narration([
		"Di bawah pohon rindang yang tenang, kau menggali tanah basah dengan kedua tanganmu sendiri dan membaringkan Mila dengan lembut.",
		"Sebilah nisan kayu sederhana kau tancapkan di tepi tanah. Kau memungut pita merah milik Mila lalu mengikatkannya erat di pergelangan tanganmu—tepat menutupi bekas luka belenggu besi masa lalumu.",
		"Pergelangan tangan yang dulu terikat rantai kepasrahan, kini terikat janji untuk melindungi.",
		"\"Beristirahatlah dengan tenang, Mila. Aku akan mengejar mereka ke Hutan Lumina dan membawa pulang warga desa.\"",
	], gs.player_name)
	await end_cutscene()

	gs.flags["mila_buried"] = true
	gs.flags["ch1d_tracks_found"] = []
	gs.set_story_stage(9)
	if is_instance_valid(spot):
		spot.queue_free()
	_spawn_permanent_mila_grave()
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"heal")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 1D dimulai! Masuk ke Hutan Lumina di selatan untuk melacak jejak pemburu budak.")
	_busy = false


# ==============================================================================
# BAB 1D (STAGE 9 -> 12): PELACAKAN HUTAN -> MARKAS PEMBURU BUDAK -> KONTRAK UPETI
# ==============================================================================

func _play_ch1d_raka_briefing() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await play_narration([
		"Aku sudah dengar apa yang terjadi di Desa Lumina semalam, %s. Gerombolan Pemburu Budak itu menyeret gerobak tawanan menembus gerbang selatan sini." % gs.player_name,
		"Lumpur setelah badai memudahkan kita membaca jejaknya. Periksa alur roda gerobak dan ceceran kain warga di jalur hutan ini—semuanya mengarah ke barat menuju Hutan Dalam.",
	], "Pemburu Raka")
	gs.flags["ch1d_raka_met"] = true
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	_check_ch1d_tracking_complete()
	_busy = false


func _spawn_ch1d_forest_tracks() -> void:
	if SceneService.ref == null or GameStateStore.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var parent_node: Node = pl.get_parent()
	var found: Array = GameStateStore.ref.flags.get("ch1d_tracks_found", []) as Array
	var specs: Array[Dictionary] = [
		{
			"name": "SlaverTrackMud",
			"prompt": "Periksa Jejak Roda Gerobak [E]",
			"color": Color(0.45, 0.32, 0.22, 0.92),
			"lines": [
				"Alur roda gerobak yang dalam amblas di tanah basah, masih baru sejak semalam.",
				"Arah roda jelas berbelok ke barat daya menuju celah Hutan Dalam.",
			],
		},
		{
			"name": "SlaverTrackCloth",
			"prompt": "Periksa Sobekan Kain Warga [E]",
			"color": Color(0.84, 0.78, 0.62, 0.96),
			"lines": [
				"Sobekan kain pakaian warga tersangkut di ranting semak di tepi setapak.",
				"Di tanah di dekatnya tergeletak obor padam bertali rotan kasar—tanda gerombolan pemburu budak masuk ke Hutan Dalam.",
			],
		},
	]
	for i: int in specs.size():
		if found.has(i):
			continue
		var sp: Dictionary = specs[i]
		var node: Interactable = Interactable.new()
		node.name = str(sp["name"])
		node.position = region_to_parent_pos(&"forest", FOREST_TRACK_SPOTS[i])
		node.collision_layer = 64
		node.collision_mask = 0
		node.prompt_key = str(sp["prompt"])

		var cs: CollisionShape2D = CollisionShape2D.new()
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = 24.0
		cs.shape = sh
		node.add_child(cs)

		var mark_spr: Sprite2D = Sprite2D.new()
		mark_spr.name = "Sprite2D"
		mark_spr.texture = _make_track_mud_texture() if i == 0 else _make_track_cloth_texture()
		mark_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		node.add_child(mark_spr)
		_add_bobbing_beacon(node, Vector2(0.0, -16.0), Color(1.0, 0.84, 0.32, 0.95))

		var idx: int = i
		var lines_copy: Array[String] = []
		for ln: Variant in sp["lines"] as Array:
			lines_copy.append(str(ln))
		node.interacted.connect(func(_a: Node) -> void: _on_forest_track_inspected(idx, lines_copy, node))
		parent_node.add_child(node)
		_register_stage_node(node)


func _on_forest_track_inspected(idx: int, lines: Array[String], node: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var found: Array = gs.flags.get("ch1d_tracks_found", []) as Array
	if found.has(idx):
		return
	_busy = true
	await play_narration(lines, gs.player_name)
	found.append(idx)
	gs.flags["ch1d_tracks_found"] = found
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"pickup")
	if is_instance_valid(node):
		node.queue_free()
	_busy = false
	_check_ch1d_tracking_complete()


func _check_ch1d_tracking_complete() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.story_stage != 9:
		return
	var found: Array = gs.flags.get("ch1d_tracks_found", []) as Array
	if found.size() >= 2:
		gs.set_story_stage(10)
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Jejak mengarah ke Hutan Dalam (barat)! Serbu markas Kapten Pemburu Budak.")


func _play_ch1d_sambo_hint() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await play_narration([
		"Kalau kau mengejar gerombolan berkerangkeng itu, markas utama Kapten Pemburu Budak ada di lembah barat daya Hutan Dalam.",
		"Jaga staminamu—kapten mereka berbadan besar dengan ayunan berat. Oh ya, di sisi utara rimba ini juga tersembunyi batu-batu tua Reruntuhan Aurel, tapi utamakan warga yang ditawan dulu!",
	], "Sambo")
	gs.flags["ch1d_sambo_met"] = true
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	_busy = false


func _setup_ch1d_deepwood() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or SceneService.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var cap_down: bool = bool(gs.flags.get("ch1d_captain_defeated_in_deepwood", false))
	if cap_down:
		_spawn_ch1d_contract_spot()
		return
	# Jika pemain sudah pernah mengalahkan slaver_captain di Arena Kota Bawah sebelumnya,
	# BossBanditCaptain di peta tidak spawn otomatis karena boss_slaver_captain sudah true -> spawn kapten cerita khusus!
	if bool(gs.flags.get("boss_slaver_captain", false)):
		var enemy_ps: PackedScene = ResourceLoader.load(PATH_ENEMY_SCENE) as PackedScene
		var cap_res: EnemyData = ResourceLoader.load(PATH_ENEMY_SLAVER_CAPTAIN) as EnemyData
		if enemy_ps != null and cap_res != null:
			var dup_data: EnemyData = cap_res.duplicate() as EnemyData
			dup_data.boss_flag = &"ch1d_captain_defeated_in_deepwood"
			var en: Node2D = enemy_ps.instantiate() as Node2D
			en.name = "StoryBanditCaptain"
			en.position = region_to_parent_pos(&"deepwood", DEEPWOOD_CAPTAIN_POS)
			en.set("data", dup_data)
			pl.get_parent().add_child(en)
			_register_stage_node(en)


func _on_ch1d_captain_defeated() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await play_narration([
		"\"Cih... budak rongsokan... kau kira kalau aku tumbang, pesanan mereka berhenti? Pemesan di luar rimba selalu butuh lebih banyak serpihan...\"",
		"Kapten Pemburu Budak roboh tak berkutik. Suara warga desa terdengar memanggil dari dekat tenda pemimpin!",
	], "")
	_spawn_ch1d_contract_spot()
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bebaskan warga & periksa Surat Kontrak Upeti di dekat tenda pemimpin!")
	_busy = false


func _spawn_ch1d_contract_spot() -> void:
	if SceneService.ref == null or GameStateStore.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var parent_node: Node = pl.get_parent()
	if parent_node.get_node_or_null("SlaverContractSpot") != null:
		return
	if bool(GameStateStore.ref.flags.get("ch1d_contract_found", false)):
		return

	var spot: Interactable = Interactable.new()
	spot.name = "SlaverContractSpot"
	spot.position = region_to_parent_pos(&"deepwood", DEEPWOOD_CONTRACT_POS)
	spot.collision_layer = 64
	spot.collision_mask = 0
	spot.prompt_key = "Bebaskan Warga & Ambil Kontrak [E]"

	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 28.0
	cs.shape = sh
	spot.add_child(cs)

	var scroll_spr: Sprite2D = Sprite2D.new()
	scroll_spr.name = "Sprite2D"
	scroll_spr.texture = _make_contract_scroll_texture()
	scroll_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spot.add_child(scroll_spr)
	_add_bobbing_beacon(spot, Vector2(0.0, -18.0), Color(0.55, 0.94, 0.96, 0.95))

	spot.interacted.connect(func(_a: Node) -> void: _on_ch1d_contract_taken(spot))
	parent_node.add_child(spot)
	_register_stage_node(spot)


func _on_ch1d_contract_taken(spot: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 10:
		return
	_busy = true
	await begin_cutscene()
	await play_narration([
		"Kau membuka gembok rantai dan membebaskan warga Desa Lumina yang ditawan. Dengan tangis haru, mereka bergegas kembali menuju desa lewat jalan aman.",
		"Di atas meja tenda sang kapten, kau menemukan selembar Surat Kontrak Upeti bersegel lilin—memuat pesanan tenaga kerja paksa sekaligus penjarahan serpihan kristal dari tambang-tambang tua.",
		"Saat jarimu menyentuh bongkahan kecil serpihan kristal rampasan di samping surat itu, seberkas cahaya biru-pucat mendadak berkedip dari balik pita merah di tanganmu...",
		"Hanya sekejap lalu padam. Kau menatap tanganmu dengan heran. Tetua Bram harus melihat kontrak ini.",
	], gs.player_name)
	await end_cutscene()

	gs.flags["ch1d_contract_found"] = true
	gs.flags["ch1d_villagers_freed"] = true
	gs.add_item(&"shard", 1)
	var lv_ch1d: int = gs.grant_rewards(70, 60)
	gs.set_story_stage(11)
	if is_instance_valid(spot):
		spot.queue_free()
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Warga bebas & Kontrak Upeti ditemukan! Kembali ke Desa Lumina menemui Tetua Bram.")
		if lv_ch1d > 0:
			EventsBus.ref.notification_requested.emit(tr("msg_level_up") % gs.level)
	_busy = false


func _play_ch1d_bram_report() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await begin_cutscene()
	await play_narration([
		"Warga yang kau bebaskan baru saja tiba dengan selamat, %s. Seluruh Desa Lumina berutang besar kepadamu—kau bukan lagi orang asing di sini." % gs.player_name,
		"...Tunggu. Boleh aku lihat surat kontrak yang kau temukan di tenda kapten mereka?",
		"(Wajah Tetua Bram mendadak pucat saat membaca daftar pesanan serpihan kristal pada surat itu.)",
		"Penjarahan serpihan kristal... Tidak salah lagi. Beberapa pekan terakhir, cahaya kristal desa terasa meredup, dan para pelintas dari Padang Angin melapor bahwa Gua Batu serta Rawa Senja makin tak terkendali.",
		"Jika kau sanggup, pergilah ke timur melewati Padang Angin untuk memeriksa tambang tua di Gua Batu, lalu lanjutkan ke Rawa Senja di tenggara. Kita harus tahu apa yang memicu kegelisahan ini.",
	], "Tetua Bram")
	await end_cutscene()

	gs.set_story_stage(12)
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 2 dimulai! Pergi ke Gua Batu (timur Padang Angin) dan periksa urat kristal.")
	_busy = false


# ==============================================================================
# BAB 2 (STAGE 12 -> 14): GUA BATU (GOLEM PURBA) & RAWA SENJA (MORGATH + SURA)
# ==============================================================================

func _setup_ch2_cave() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if bool(gs.flags.get("boss_golemk", false)) and not bool(gs.flags.get("ch2_cave_stele_read", false)):
		_spawn_ch2_cave_stele()


func _on_ch2_golem_defeated() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	await play_narration([
		"Golem Purba mereda dan runtuh menjadi bongkahan batu berurat cahaya teal yang perlahan padam.",
		"Di belakang tempatnya berjaga tampak sebuah prasasti batu tua yang berkilau redup di samping urat kristal yang bekas dipahat paksa.",
	], "")
	_spawn_ch2_cave_stele()
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Periksa Prasasti Segel Tambang di dekat ruang Golem Purba!")
	_busy = false


func _spawn_ch2_cave_stele() -> void:
	if SceneService.ref == null or GameStateStore.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var parent_node: Node = pl.get_parent()
	if parent_node.get_node_or_null("CaveSealStele") != null:
		return

	var stele: Interactable = Interactable.new()
	stele.name = "CaveSealStele"
	stele.position = region_to_parent_pos(&"cave", CAVE_STELE_POS)
	stele.collision_layer = 64
	stele.collision_mask = 0
	stele.prompt_key = "Baca Prasasti Tambang Tua [E]"

	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 26.0
	cs.shape = sh
	stele.add_child(cs)

	var stone_spr: Sprite2D = Sprite2D.new()
	stone_spr.name = "Sprite2D"
	stone_spr.texture = TEX_RUNESTONE
	stone_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stone_spr.offset = Vector2(0.0, -13.0)
	stele.add_child(stone_spr)

	var cryst_spr: Sprite2D = Sprite2D.new()
	cryst_spr.name = "CrystalAccent"
	cryst_spr.texture = TEX_CAVE_CRYSTAL
	cryst_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cryst_spr.position = Vector2(10.0, 0.0)
	cryst_spr.scale = Vector2(0.65, 0.65)
	cryst_spr.offset = Vector2(0.0, -10.0)
	stele.add_child(cryst_spr)
	_add_bobbing_beacon(stele, Vector2(0.0, -28.0), Color(0.50, 0.94, 0.92, 0.95))

	stele.interacted.connect(func(_a: Node) -> void: _on_ch2_cave_stele_read(stele))
	parent_node.add_child(stele)
	_register_stage_node(stele)


func _on_ch2_cave_stele_read(stele: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 12:
		return
	_busy = true
	await play_narration([
		"Ukiran kuno pada prasasti masih terbaca: \"Urat kristal ini adalah paku segel Penjaga Cahaya. Golem dibentuk untuk menjaga segel, bukan menyerang manusia. Bila kristal dicongkel, yang tertidur di bawah akar akan menggema.\"",
		"Bekas pahatan baru tampak di dinding gua—seseorang telah menambang serpihan kristal ini secara serakah, memicu amukan sang golem penjaga.",
		"Saat kau mundur selangkah, tanda di tanganmu kembali terasa hangat. Saatnya melanjutkan penyelidikan ke Rawa Senja di tenggara.",
	], gs.player_name)

	gs.flags["ch2_cave_stele_read"] = true
	gs.set_story_stage(13)
	if is_instance_valid(stele):
		stele.queue_free()
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"chest")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Prasasti terbaca! Menuju Rawa Senja di tenggara untuk menemui Pertapa Sura & Morgath.")
	_busy = false


func _play_ch2_sura_intro() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await play_narration([
		"Langkahmu membawa sisa debu kristal Gua Batu, %s. Di selatan rawa ini, kabut pekat lahir dari sihir Morgath." % gs.player_name,
		"Ia dulunya murid berbakat di Akademi Cahaya sebelum diusir karena meneliti sihir terlarang. Sekarang ia terobsesi pada suara gelap yang berbisik dari bawah rawa.",
		"Hentikan dia sebelum racun Rawa Senja menghancurkan seluruh hilir Sungai Senja!",
	], "Pertapa Sura")
	gs.flags["ch2_sura_met"] = true
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	_busy = false


func _play_ch2_morgath_aftermath() -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 13 or bool(gs.flags.get("ch2_morgath_resolved", false)):
		return
	_busy = true
	await begin_cutscene()
	await play_narration([
		"\"Mustahil... cahaya di tanganmu itu...\"",
		"\"Kalian tidak mengerti! Akademi mengusirku, tapi Dia di bawah akar menjanjikan cahaya abadi! Suaranya memanggil dari setiap kristal yang retak... bahkan sampai ke puncak es utara!\"",
	], "Morgath")
	await play_narration([
		"Pertapa Sura melangkah mendekat saat kabut racun perlahan terurai, lalu matanya terbelalak melihat percikan cahaya pucat yang sempat menyala di tanganmu.",
		"\"Tanda itu... tak mungkin salah. Aku pernah melihat tanda yang sama enam belas tahun lalu pada seorang Penjaga Cahaya bernama Selene.\"",
		"\"Bila Morgath benar bahwa bisikan itu menjalar sampai ke utara, berarti naga purba di Puncak Beku telah terusik. Pergilah ke Puncak Beku melalui Padang Angin, %s!\"" % gs.player_name,
	], "Pertapa Sura")
	await end_cutscene()

	gs.flags["ch2_morgath_resolved"] = true
	gs.flags["ch2_sura_met"] = true
	gs.set_story_stage(14)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 3 dimulai! Daki Puncak Beku di utara Padang Angin dan temui Penjaga Nila.")
	_busy = false


# ==============================================================================
# BAB 3 (STAGE 14 -> 15): PUNCAK BEKU — KRYOS & RELIEF OBOR KUNO
# ==============================================================================

func _play_ch3_nila_intro() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await play_narration([
		"Angin Puncak Beku menggila sejak beberapa hari lalu, %s. Naga Es Kryos yang tidur di puncak Pegunungan sejak Perang Akar mendadak terbangun!" % gs.player_name,
		"Anehnya, Kryos tidak turun membakar pemukiman—ia meraung seperti makhluk yang kesakitan oleh sesuatu di bawah es. Tenangkan dia di puncak, lalu periksa batu relief kuno di dekat sarangnya.",
	], "Penjaga Nila")
	gs.flags["ch3_nila_met"] = true
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	_busy = false


func _setup_ch3_snow() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if bool(gs.flags.get("boss_kryos", false)) and not bool(gs.flags.get("ch3_snow_relief_read", false)):
		_spawn_ch3_snow_relief()


func _on_ch3_kryos_defeated() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	await play_narration([
		"Naga Es Kryos mengembuskan napas dingin panjang lalu menundukkan kepalanya; kilau ungu gelisah di matanya meredup kembali menjadi biru es yang tenang.",
		"Gema suaranya yang berat bergetar di udara puncak: \"...Bisikan dari bawah akar telah membangunkanku dari tidur panjang... Kau membawa cahaya sang Penjaga yang dulu menenangkanku...\"",
		"Di dekat puncak tempat Kryos berjaga, angin salju menyingkap sebuah Relief Obor Kuno yang terpahat jelas di batu.",
	], "")
	_spawn_ch3_snow_relief()
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Periksa Relief Obor Kuno di puncak untuk menyingkap petunjuk berikutnya!")
	_busy = false


func _spawn_ch3_snow_relief() -> void:
	if SceneService.ref == null or GameStateStore.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var parent_node: Node = pl.get_parent()
	if parent_node.get_node_or_null("SnowReliefStele") != null:
		return

	var stele: Interactable = Interactable.new()
	stele.name = "SnowReliefStele"
	stele.position = region_to_parent_pos(&"snow", SNOW_RELIEF_POS)
	stele.collision_layer = 64
	stele.collision_mask = 0
	stele.prompt_key = "Periksa Relief Obor Kuno [E]"

	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 26.0
	cs.shape = sh
	stele.add_child(cs)

	var stone_spr: Sprite2D = Sprite2D.new()
	stone_spr.name = "Sprite2D"
	stone_spr.texture = TEX_RUNESTONE
	stone_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stone_spr.modulate = Color(0.84, 0.94, 1.0, 1.0)
	stone_spr.offset = Vector2(0.0, -13.0)
	stele.add_child(stone_spr)
	_add_bobbing_beacon(stele, Vector2(0.0, -28.0), Color(0.72, 0.95, 1.0, 0.95))

	stele.interacted.connect(func(_a: Node) -> void: _on_ch3_snow_relief_read(stele))
	parent_node.add_child(stele)
	_register_stage_node(stele)


func _on_ch3_snow_relief_read(stele: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 14:
		return
	_busy = true
	await play_narration([
		"Relief kuno itu memahat sosok seorang wanita berjubah Penjaga Cahaya berdiri di samping paku kristal. Pada telapak tangannya terukir lambang cahaya yang persis sama dengan tanda yang selama ini tersembunyi di tanganmu.",
		"Morgath, Golem Purba, hingga Naga Es Kryos—semuanya hanyalah korban dari satu sumber bisikan yang sama di bawah akar.",
		"Bukan pedang yang bisa menjawab misteri ini. Kau harus membawa temuanmu ke Kuil Penjaga Cahaya di Danau Cermin dan menggali kesaksian tentang apa yang terjadi 16 tahun silam.",
	], gs.player_name)

	gs.flags["ch3_snow_relief_read"] = true
	gs.flags["ch3_nila_met"] = true
	gs.set_story_stage(15)
	if is_instance_valid(stele):
		stele.queue_free()
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 4 (Investigasi): Pergi ke Danau Cermin — temui Pendeta Elian di Kuil & Nenek Ratih.")
	_busy = false


# ==============================================================================
# BAB 4 (STAGE 15 -> 17): INVESTIGASI TANPA BOSS & PILIHAN PEMAIN DI TETUA BRAM
# ==============================================================================

func _play_ch4_temple_clue() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await play_narration([
		"Saat kau melangkah mendekati altar Kuil Penjaga Cahaya, cahaya biru-keemasan mendadak berdenyut kuat dan memantul tepat pada pergelangan tanganmu—pita merah Mila melonggar sedikit, menyingkap lambang cahaya yang berpendar jelas.",
	], "")
	await play_narration([
		"Demi Cahaya Lumina... Tanda itu adalah Segel Pewaris Ordo Penjaga Cahaya!",
		"Tanda itu tidak bisa dipalsukan, %s. Ia hanya menyala di dekat paku segel—kunci untuk menguatkan segel atau membukanya." % gs.player_name,
		"Penjaga Cahaya terakhir yang membawa tanda serupa adalah Selene, enam belas tahun silam. Tanyakan juga pada warga sepuh di tepi Danau Cermin seperti Nenek Ratih, lalu bicaralah dengan Tetua Bram di Desa Lumina.",
	], "Pendeta Elian")
	gs.flags["ch4_clue_temple"] = true
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"heal")
	_busy = false
	_check_ch4_investigation_complete()


func _play_ch4_ratih_clue() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await play_narration([
		"Enam belas tahun yang lalu? Mana mungkin aku lupa malam itu, %s..." % gs.player_name,
		"Langit di atas Desa Lumina berpendar biru-emas seterang siang, dan permukaan Danau Cermin bergetar walau tak ada angin. Orang-orang bilang Penjaga Cahaya bernama Selene sedang menahan sesuatu di bawah pohon besar desa.",
		"Esok paginya ia menghilang tanpa jejak. Hanya Tetua Bram yang paling lama berbicara dengannya sebelum malam itu berlalu.",
	], "Nenek Ratih")
	gs.flags["ch4_clue_ratih"] = true
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"pickup")
	_busy = false
	_check_ch4_investigation_complete()


func _check_ch4_investigation_complete() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.story_stage != 15:
		return
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	if bool(gs.flags.get("ch4_clue_temple", false)) and bool(gs.flags.get("ch4_clue_ratih", false)):
		gs.set_story_stage(16)
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Semua petunjuk Bab 4 terkumpul! Kembali ke Desa Lumina menemui Tetua Bram.")


func _play_ch4_bram_confrontation() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await begin_cutscene()
	await play_narration([
		"Kau kembali dari Danau Cermin dengan wajah tegang, %s... Ada apa?" % gs.player_name,
		"(Saat kau memperlihatkan tanda cahaya di balik pita merah pergelangan tanganmu, tongkat kayu Tetua Bram bergetar dan matanya membelalak.)",
		"Tidak mungkin... tanda itu... tertutup bekas belenggu saat pertama kali kau datang ke sini...",
	], "Tetua Bram")

	var choice_id: String = await prompt_story_choice("Bagaimana sikapmu menghadapi Tetua Bram?", [
		{"id": "confront", "label": "Desak langsung: Kenapa kau menyembunyikan kisah Selene & segel ini?"},
		{"id": "gentle", "label": "Tanya tenang: Aku tidak menyalahkanmu, tapi aku berhak tahu kebenarannya."},
	])
	gs.flags["ch4_bram_choice"] = choice_id

	if choice_id == "confront":
		await play_narration([
			"Kau... kau benar, %s. Maafkan orang tua pengecut ini." % gs.player_name,
			"Aku berjanji kepada Selene untuk tidak memancing perhatian makhluk yang tertidur di bawah akar desa. Semakin sedikit yang tahu, kupikir desa akan tetap aman.",
		], "Tetua Bram")
	else:
		await play_narration([
			"Terima kasih karena masih mau berbicara dengan tenang kepadaku, %s... Beban ini sudah terlalu lama kupikul sendirian." % gs.player_name,
			"Kau memang sudah bukan orang asing lagi—dan kau berhak mengetahui kebenaran yang kusimpan demi janjiku pada Selene.",
		], "Tetua Bram")

	await play_narration([
		"Enam belas tahun silam, segel di bawah Desa Lumina melemah. Selene, Penjaga Cahaya terakhir—ibumu—menyegel ulang 'Yang Tertidur di Bawah Akar' lalu menghilang.",
		"Sebelum pergi, ia menitipkan bayinya agar dijauhkan dari desa supaya tidak diincar bisikan bawah akar. Namun kekacauan di jalur selatan membuat jejak rombongan itu hilang bertahun-tahun lalu... Aku tak menyangka anak yang hanyut dari perbudakan di Sungai Senja adalah dirimu.",
		"Aku tidak tahu di mana Selene berada sekarang. Tapi dulu aku mengajar di Akademi Cahaya di Kota Lumina—tempat Morgath pernah kuusir karena sihir terlarang.",
		"Susurilah Jalan Raya Lama dari utara Danau Cermin menuju Kota Lumina, lalu temui Arsiparis di Arsip Akademi Cahaya. Catatan resmi Ordo Penjaga Cahaya dan jejak terakhir Selene tersimpan di sana.",
	], "Tetua Bram")
	await end_cutscene()

	gs.flags["ch4_bram_confessed"] = true
	gs.set_story_stage(17)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 5 dimulai! Tempuh Jalan Raya Lama menuju Kota Lumina & Arsip Akademi Cahaya.")
	_busy = false


# ==============================================================================
# BAB 5 (STAGE 17 -> 18): KOTA SERIBU LENTERA & ARSIP AKADEMI CAHAYA
# ==============================================================================

func _play_ch5_gate_welcome() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await play_narration([
		"Selamat datang di Gerbang Kota Lumina, %s! Kau datang dari Desa Lumina di selatan?" % gs.player_name,
		"Garnisun kami belakangan sibuk menghadang penyelundup serpihan kristal dan perompak di Jalan Raya Lama. Jika tujuanmu Arsip Akademi Cahaya, ikuti jalan batu ke utara melewati Distrik Pasar menuju Distrik Akademi.",
	], "Kapten Bratasena")
	gs.flags["ch5_gate_met"] = true
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	_busy = false


func _play_ch5_archive_reveal() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await begin_cutscene()
	await play_narration([
		"Ah... jadi kau utusan Tetua Bram—dan kau membawa tanda Penjaga Cahaya yang sama seperti catatan lama kami. Mari kubuka tiga gulungan tersegel di Arsip Akademi.",
		"Pertama: sekitar seribu tahun silam dalam Perang Akar, Kerajaan Aurel runtuh ditelan akar purba. Ordo Penjaga Cahaya menanam kristal-kristal Lumina sebagai paku segel di penjuru benua, dan para penyintas membangun Kota Lumina di tepi Danau Cermin.",
		"Kedua: laporan niaga terbaru mengonfirmasi kekhawatiran Tetua Bram. Serpihan kristal yang ditambang dari jalur tambang timur kini diperdagangkan jaringan Serikat Dagang hingga ke luar benua—dan setiap serpihan yang dicabut ikut melemahkan paku segel di seluruh Benua Lumina.",
		"Ketiga: catatan pengusiran Morgath membuktikan ia hanya terpikat bisikan dari segel yang retak. Sedangkan catatan perjalanan terakhir Selene mengarah ke wilayah tambang dan kota niaga di timur untuk memutus rantai penjarahan kristal itu.",
		"Salinan seluruh catatan ini telah kumasukkan ke jurnalmu, %s. Bersiaplah—perjalanan menuju jalur tambang timur akan menjadi babak baru bagi Benua Lumina." % gs.player_name,
	], "Arsiparis Akademi")
	await end_cutscene()

	gs.flags["ch5_archive_read"] = true
	var lv_ch5: int = gs.grant_rewards(180, 150)
	gs.set_story_stage(18)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 5 Selesai! (+180 EXP, +150 Emas). Seluruh catatan lore Bab 1-5 tersimpan di Jurnal [L].")
		if lv_ch5 > 0:
			EventsBus.ref.notification_requested.emit(tr("msg_level_up") % gs.level)
	_busy = false


# ==============================================================================
# UTILITAS CUTSCENE, NARASI, PILIHAN PEMAIN, & MODAL
# ==============================================================================

func _resolve_cutscene_portrait(speaker: String) -> Dictionary:
	if speaker.is_empty():
		return {"sheet": null, "rect": Rect2()}
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and speaker == gs.player_name:
		return {"sheet": DialogueBox.HERO_SHEET, "rect": Rect2()}
	if speaker == "Mila":
		return {"sheet": TEX_MILA_SHEET, "rect": Rect2()}
	if is_inside_tree():
		for node: Node in get_tree().get_nodes_in_group(&"npcs"):
			if not (node is NpcActor):
				continue
			var npc: NpcActor = node as NpcActor
			var disp: String = tr(npc.npc_name_key) if not npc.npc_name_key.is_empty() else String(npc.name)
			if disp == speaker or String(npc.name) == speaker:
				return {
					"sheet": npc.call("_get_portrait_sheet") as Texture2D,
					"rect": npc.call("_get_portrait_rect") as Rect2,
				}
	var skin_id: String = str(CUTSCENE_SPEAKER_SKINS.get(speaker, ""))
	if not skin_id.is_empty():
		var sheet_path: String = "res://assets/rig/%s/sheet.png" % skin_id
		if ResourceLoader.exists(sheet_path):
			return {
				"sheet": ResourceLoader.load(sheet_path) as Texture2D,
				"rect": PixelKitRig.get_skin_portrait_rect(skin_id),
			}
	return {"sheet": null, "rect": Rect2()}


func play_narration(lines: Array[String], speaker: String = "") -> void:
	if EventsBus.ref == null or lines.is_empty():
		return
	var p_info: Dictionary = _resolve_cutscene_portrait(speaker)
	var p_sheet: Texture2D = p_info.get("sheet", null) as Texture2D
	var p_rect: Rect2 = p_info.get("rect", Rect2()) as Rect2
	DialogueBox.pending_sheet = p_sheet
	DialogueBox.pending_portrait_rect = p_rect
	DialogueBox.pending_activity = ""
	recorded_dialogues.append({
		"speaker": speaker,
		"lines": lines.duplicate(),
		"has_portrait": p_sheet != null,
	})
	var dlg: DialogueData = DialogueData.new()
	dlg.speaker_key = speaker
	dlg.line_keys = PackedStringArray(lines)
	EventsBus.ref.dialogue_requested.emit(dlg)
	if headless_fast_mode:
		EventsBus.ref.dialogue_finished.emit(dlg.id)
		return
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
	_bar_top.color = COL_BAR_WARM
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
	_bar_bottom.color = COL_BAR_WARM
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
	if headless_fast_mode:
		return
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
	if headless_fast_mode:
		return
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
			tc.visible = _touch_was_visible and (GameStateStore.ref != null and GameStateStore.ref.is_touch_enabled())
	if SceneService.ref != null:
		var pl: Player = SceneService.ref.get_current_player() as Player
		if pl != null and is_instance_valid(pl) and pl.state_machine.is_in(&"Locked"):
			pl.state_machine.transition_to(&"Idle")


func _pan_camera(target_offset: Vector2, duration: float) -> void:
	if headless_fast_mode or not is_inside_tree() or SceneService.ref == null:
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
	if _feature_tooltip != null and not headless_fast_mode:
		_feature_tooltip.show_action(title_text, body_text, [])


func _clear_waypoint() -> void:
	_has_waypoint = false
	_waypoint_pos = Vector2.ZERO
	if _waypoint_arrow != null and is_instance_valid(_waypoint_arrow):
		_waypoint_arrow.queue_free()
	_waypoint_arrow = null


func _make_pixel_tex(rows: Array[String], pal: Dictionary) -> Texture2D:
	var h: int = rows.size()
	var w: int = rows[0].length() if h > 0 else 1
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y: int in h:
		var r: String = rows[y]
		for x: int in r.length():
			img.set_pixel(x, y, pal.get(r[x], Color(0, 0, 0, 0)) as Color)
	return ImageTexture.create_from_image(img)


func _make_branch_texture() -> Texture2D:
	return _make_pixel_tex([
		"..........oo....",
		".........ohgo...",
		"........oggo....",
		"....ooo.oo......",
		"..oollmmooo.....",
		".olmmdmmdo......",
		".odmddo.........",
		"..oooo..........",
	], {
		".": Color(0, 0, 0, 0),
		"o": Color(0.16, 0.09, 0.04, 1.0),
		"d": Color(0.38, 0.22, 0.10, 1.0),
		"m": Color(0.56, 0.36, 0.17, 1.0),
		"l": Color(0.72, 0.50, 0.26, 1.0),
		"g": Color(0.24, 0.54, 0.22, 1.0),
		"h": Color(0.42, 0.74, 0.32, 1.0),
	})


func _make_spring_texture() -> Texture2D:
	return _make_pixel_tex([
		"......oooooooo......",
		"....oorrbbbbbroo....",
		"...orbblwwwwlbbro...",
		"..orblwlllllllbbro..",
		".orbbllllllwlllbbro.",
		".orbbllwllllllbbbro.",
		".orbbbbllllllbbbbro.",
		"..orbbbbbbbbbbbbro..",
		"...orrrrbbbbbrrro...",
		".....oooooooooo.....",
	], {
		".": Color(0, 0, 0, 0),
		"o": Color(0.16, 0.22, 0.28, 0.92),
		"r": Color(0.42, 0.48, 0.52, 0.95),
		"b": Color(0.24, 0.64, 0.84, 0.92),
		"l": Color(0.48, 0.86, 0.96, 0.95),
		"w": Color(0.92, 0.99, 1.0, 0.98),
	})


func _make_red_ribbon_texture() -> Texture2D:
	return _make_pixel_tex([
		"..oooooooo..",
		".orrrhhrrro.",
		"..oorrrroo..",
		"....or.ro...",
		"...or...ro..",
		"...oo...oo..",
	], {
		".": Color(0, 0, 0, 0),
		"o": Color(0.26, 0.04, 0.05, 1.0),
		"r": Color(0.84, 0.16, 0.18, 1.0),
		"h": Color(0.98, 0.46, 0.44, 1.0),
	})


func _make_track_mud_texture() -> Texture2D:
	return _make_pixel_tex([
		"....oooooooooooo....",
		"..ooddddddddddddoo..",
		".oddmmdmddmmdmdddo..",
		".oddddddddddddddo...",
		"..oooooooooooooo....",
		"...oodddddddddoo....",
		"..oddmddmmdmdddo....",
		"...oooooooooooo.....",
	], {
		".": Color(0, 0, 0, 0),
		"o": Color(0.18, 0.11, 0.06, 0.88),
		"d": Color(0.36, 0.24, 0.15, 0.94),
		"m": Color(0.50, 0.35, 0.22, 0.94),
	})


func _make_track_cloth_texture() -> Texture2D:
	return _make_pixel_tex([
		".....ooooo......",
		"...oocllcco.....",
		"..occllllcco....",
		"..occcssccco....",
		"...oocccoo.oo...",
		"....oo..oommmo..",
		".......omdddo...",
		"........oooo....",
	], {
		".": Color(0, 0, 0, 0),
		"o": Color(0.18, 0.12, 0.08, 1.0),
		"c": Color(0.76, 0.70, 0.56, 1.0),
		"l": Color(0.92, 0.88, 0.76, 1.0),
		"s": Color(0.56, 0.48, 0.38, 1.0),
		"m": Color(0.48, 0.30, 0.16, 1.0),
		"d": Color(0.28, 0.16, 0.08, 1.0),
	})


func _make_contract_scroll_texture() -> Texture2D:
	return _make_pixel_tex([
		"..oooooooooooo..",
		".oppppppppppppo.",
		".opddpppppddppo.",
		".oppppppppppppo.",
		".opddpprrppddpo.",
		".opppprrrrppppo.",
		".oppppprrpppppo.",
		".oppppppppppppo.",
		"..oooooooooooo..",
	], {
		".": Color(0, 0, 0, 0),
		"o": Color(0.24, 0.15, 0.08, 1.0),
		"p": Color(0.94, 0.86, 0.66, 1.0),
		"d": Color(0.58, 0.44, 0.28, 1.0),
		"r": Color(0.82, 0.16, 0.16, 1.0),
	})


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
	if not headless_fast_mode:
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
	if headless_fast_mode:
		pl.position = target_pos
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


static func format_name_counter(raw_text: String) -> String:
	return "%d/%d huruf" % [raw_text.length(), NAME_MAX_LEN]


static func format_choice_label(index: int, raw_label: String) -> String:
	return "%d. %s" % [index + 1, raw_label]


static func _make_slot_stylebox(tex: Texture2D) -> StyleBoxTexture:
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 3.0
	sb.texture_margin_top = 3.0
	sb.texture_margin_right = 3.0
	sb.texture_margin_bottom = 3.0
	sb.content_margin_left = 6.0
	sb.content_margin_top = 3.0
	sb.content_margin_right = 6.0
	sb.content_margin_bottom = 3.0
	return sb


static func _make_button_focus_stylebox() -> StyleBoxTexture:
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	sb.texture = UI_BTN_HOVER_TEX
	sb.modulate_color = Color(1.16, 1.02, 0.78, 1.0)
	sb.texture_margin_left = 5.0
	sb.texture_margin_top = 5.0
	sb.texture_margin_right = 5.0
	sb.texture_margin_bottom = 5.0
	sb.content_margin_left = 7.0
	sb.content_margin_top = 4.0
	sb.content_margin_right = 7.0
	sb.content_margin_bottom = 4.0
	return sb


static func _estimate_wrapped_lines(raw_text: String, chars_per_line: int) -> int:
	if raw_text.is_empty():
		return 1
	var limit: int = maxi(12, chars_per_line)
	var words: PackedStringArray = raw_text.split(" ", false)
	var lines: int = 1
	var cur_len: int = 0
	for w: String in words:
		var wl: int = w.length()
		if cur_len == 0:
			cur_len = wl
		elif cur_len + 1 + wl <= limit:
			cur_len += 1 + wl
		else:
			lines += 1
			cur_len = wl
	return maxi(1, lines)


func _play_ui_click() -> void:
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_ui_id(&"ui_click")


func _apply_button_focus_style(btn: Button) -> void:
	btn.add_theme_stylebox_override(&"focus", _make_button_focus_stylebox())
	btn.add_theme_color_override(&"font_focus_color", COL_MODAL_FOCUS_GOLD)


func _refresh_name_portrait() -> void:
	if _name_portrait_atlas == null:
		return
	var use_slave: bool = GameStateStore.ref != null and GameStateStore.ref.skin_id == &"mc2_slave"
	_name_portrait_atlas.atlas = UI_HERO_SLAVE if use_slave else UI_HERO_MC2
	_name_portrait_atlas.region = PixelKitRig.get_skin_portrait_rect(MC_PIXEL_SKIN)


func _update_name_counter(raw_text: String) -> void:
	if _name_count_lbl != null:
		_name_count_lbl.text = format_name_counter(raw_text)


func _on_name_text_submitted(_text: String) -> void:
	_name_confirmed = true


func _on_name_default_pressed() -> void:
	if _name_input != null:
		_name_input.text = "Arka"
		_name_input.caret_column = _name_input.text.length()
		if is_inside_tree():
			_name_input.grab_focus()
	_update_name_counter("Arka")
	_play_ui_click()


func _on_name_confirm_pressed() -> void:
	_name_confirmed = true


func _set_name_modal_open(show: bool) -> void:
	if _name_tween != null and _name_tween.is_valid():
		_name_tween.kill()
	_name_tween = null
	if _name_overlay != null:
		_name_overlay.visible = show
	if _name_modal != null:
		_name_modal.visible = show
	if not show:
		return
	_refresh_name_portrait()
	_update_name_counter(_name_input.text if _name_input != null else "Arka")
	if _name_hint_lbl != null:
		var is_touch: bool = GameStateStore.ref != null and GameStateStore.ref.is_touch_enabled()
		_name_hint_lbl.text = "Ketuk kotak untuk ketik · Konfirmasi lanjut" if is_touch else "[Enter] Konfirmasi · Maks 16 huruf"
	if _name_root != null:
		if is_inside_tree() and DisplayServer.get_name() != "headless":
			_name_root.pivot_offset = _name_root.size * 0.5
			_name_root.scale = Vector2(0.94, 0.94)
			_name_root.modulate = Color(1.0, 1.0, 1.0, 0.0)
			_name_tween = create_tween()
			_name_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			_name_tween.set_parallel(true)
			_name_tween.tween_property(_name_root, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_name_tween.tween_property(_name_root, "modulate:a", 1.0, 0.12)
		else:
			_name_root.scale = Vector2.ONE
			_name_root.modulate = Color(1.0, 1.0, 1.0, 1.0)


func prepare_name_modal(initial_name: String = "") -> void:
	_name_confirmed = false
	var chosen: String = initial_name
	if chosen.is_empty():
		chosen = GameStateStore.ref.player_name if GameStateStore.ref != null else "Arka"
	if chosen.is_empty():
		chosen = "Arka"
	if _name_input != null:
		_name_input.text = chosen.left(NAME_MAX_LEN)
	_set_name_modal_open(true)


func _set_choice_modal_open(show: bool) -> void:
	if _choice_tween != null and _choice_tween.is_valid():
		_choice_tween.kill()
	_choice_tween = null
	if _choice_overlay != null:
		_choice_overlay.visible = show
	if _choice_modal != null:
		_choice_modal.visible = show
	if not show:
		return
	if _choice_hint_lbl != null:
		var is_touch: bool = GameStateStore.ref != null and GameStateStore.ref.is_touch_enabled()
		_choice_hint_lbl.text = "Ketuk salah satu pilihan untuk menentukan" if is_touch else "[W/S] Pilih · [1-%d] Cepat · [Enter] Tentukan" % maxi(1, _choice_buttons.size())
	if _choice_root != null:
		if is_inside_tree() and DisplayServer.get_name() != "headless":
			_choice_root.pivot_offset = _choice_root.size * 0.5
			_choice_root.scale = Vector2(0.94, 0.94)
			_choice_root.modulate = Color(1.0, 1.0, 1.0, 0.0)
			_choice_tween = create_tween()
			_choice_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			_choice_tween.set_parallel(true)
			_choice_tween.tween_property(_choice_root, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_choice_tween.tween_property(_choice_root, "modulate:a", 1.0, 0.12)
		else:
			_choice_root.scale = Vector2.ONE
			_choice_root.modulate = Color(1.0, 1.0, 1.0, 1.0)


func prepare_choice_modal(title_text: String, options: Array[Dictionary]) -> void:
	_choice_confirmed = false
	_choice_result = str(options[0].get("id", "")) if not options.is_empty() else ""
	_choice_focus_idx = 0
	if _choice_title_lbl != null:
		_choice_title_lbl.text = title_text

	_choice_buttons.clear()
	if _choice_buttons_box != null:
		for ch: Node in _choice_buttons_box.get_children():
			_choice_buttons_box.remove_child(ch)
			ch.queue_free()

	var btns_total_h: float = 0.0
	for i: int in range(options.size()):
		var opt: Dictionary = options[i]
		var opt_id: String = str(opt.get("id", ""))
		var formatted: String = format_choice_label(i, str(opt.get("label", opt_id)))
		var line_cnt: int = _estimate_wrapped_lines(formatted, 44)
		var btn_h: float = maxf(26.0, float(line_cnt * 11 + 12))
		btns_total_h += btn_h
		if i > 0:
			btns_total_h += 5.0

		var btn: Button = Button.new()
		btn.name = "ChoiceBtn_%d" % i
		btn.text = formatted
		btn.custom_minimum_size = Vector2(0.0, btn_h)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_font_size_override(&"font_size", 10)
		_apply_button_focus_style(btn)
		var btn_idx: int = i
		btn.pressed.connect(func() -> void:
			_choice_result = opt_id
			_choice_confirmed = true
		)
		btn.focus_entered.connect(func() -> void:
			_choice_focus_idx = btn_idx
		)
		_choice_buttons_box.add_child(btn)
		_choice_buttons.append(btn)

	for i: int in range(_choice_buttons.size()):
		var b: Button = _choice_buttons[i]
		var prev_b: Button = _choice_buttons[posmod(i - 1, _choice_buttons.size())]
		var next_b: Button = _choice_buttons[posmod(i + 1, _choice_buttons.size())]
		b.focus_neighbor_top = b.get_path_to(prev_b)
		b.focus_neighbor_bottom = b.get_path_to(next_b)

	if _choice_root != null:
		var q_lines: int = _estimate_wrapped_lines(title_text, 48)
		var q_h: float = float(q_lines * 11 + 10)
		var est_h: float = 10.0 + 14.0 + 10.0 + q_h + 12.0 + btns_total_h + 12.0 + 6.0
		var target_h: float = clampf(est_h, 148.0, 248.0)
		_choice_root.custom_minimum_size = Vector2(364.0, target_h)
		_choice_root.size = Vector2(364.0, target_h)

	_set_choice_modal_open(true)


func _move_choice_focus(step: int) -> void:
	if _choice_buttons.is_empty():
		return
	_choice_focus_idx = posmod(_choice_focus_idx + step, _choice_buttons.size())
	var target: Button = _choice_buttons[_choice_focus_idx]
	if is_instance_valid(target) and target.visible:
		target.grab_focus()
	_play_ui_click()


func _activate_choice_index(idx: int) -> void:
	if idx < 0 or idx >= _choice_buttons.size():
		return
	_choice_focus_idx = idx
	var btn: Button = _choice_buttons[idx]
	if is_instance_valid(btn):
		btn.grab_focus()
		btn.emit_signal(&"pressed")


func prompt_player_name() -> String:
	if headless_fast_mode:
		var tname: String = pending_test_name.strip_edges()
		if tname.is_empty():
			tname = GameStateStore.ref.player_name if GameStateStore.ref != null else "Arka"
		return tname
	var initial: String = GameStateStore.ref.player_name if GameStateStore.ref != null else "Arka"
	prepare_name_modal(initial)
	mouse_filter = Control.MOUSE_FILTER_STOP
	get_tree().paused = true
	_name_input.grab_focus()
	_name_input.select_all()

	while not _name_confirmed and is_inside_tree():
		await get_tree().process_frame

	var result: String = _name_input.text.strip_edges()
	if result.is_empty():
		result = "Arka"
	_set_name_modal_open(false)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if get_tree() != null:
		get_tree().paused = false
	_play_ui_click()
	return result


func prompt_story_choice(title_text: String, options: Array[Dictionary]) -> String:
	if options.is_empty():
		return ""
	if headless_fast_mode:
		if not pending_test_choice.is_empty():
			for opt: Dictionary in options:
				if str(opt.get("id", "")) == pending_test_choice:
					return pending_test_choice
		return str(options[0].get("id", ""))

	prepare_choice_modal(title_text, options)
	mouse_filter = Control.MOUSE_FILTER_STOP
	get_tree().paused = true
	if not _choice_buttons.is_empty() and is_instance_valid(_choice_buttons[0]):
		_choice_buttons[0].grab_focus()

	while not _choice_confirmed and is_inside_tree():
		await get_tree().process_frame

	_set_choice_modal_open(false)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if get_tree() != null:
		get_tree().paused = false
	_play_ui_click()
	return _choice_result


func _build_name_modal() -> void:
	_name_overlay = Control.new()
	_name_overlay.name = "NameOverlay"
	_name_overlay.visible = false
	_name_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_name_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_name_overlay)

	var dim: ColorRect = ColorRect.new()
	dim.name = "Dim"
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = COL_MODAL_DIM
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_name_overlay.add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name_overlay.add_child(center)

	_name_root = Control.new()
	_name_root.name = "NameRoot"
	_name_root.custom_minimum_size = Vector2(276.0, 146.0)
	_name_root.size = Vector2(276.0, 146.0)
	_name_root.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(_name_root)

	_name_modal = PanelContainer.new()
	_name_modal.name = "NameModalPanel"
	_name_modal.visible = false
	_name_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_name_modal.offset_top = 10.0
	_name_root.add_child(_name_modal)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 4)
	margin.add_theme_constant_override(&"margin_right", 4)
	margin.add_theme_constant_override(&"margin_top", 8)
	margin.add_theme_constant_override(&"margin_bottom", 2)
	_name_modal.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override(&"separation", 6)
	margin.add_child(vbox)

	var id_row: HBoxContainer = HBoxContainer.new()
	id_row.add_theme_constant_override(&"separation", 8)
	vbox.add_child(id_row)

	var p_frame: PanelContainer = PanelContainer.new()
	p_frame.name = "PortraitSlot"
	p_frame.theme_type_variation = &"SlotPanel"
	p_frame.custom_minimum_size = Vector2(34.0, 34.0)
	p_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	id_row.add_child(p_frame)

	_name_portrait_atlas = AtlasTexture.new()
	_name_portrait_atlas.atlas = UI_HERO_SLAVE
	_name_portrait_atlas.region = PixelKitRig.get_skin_portrait_rect(MC_PIXEL_SKIN)

	var p_tex: TextureRect = TextureRect.new()
	p_tex.name = "Portrait"
	p_tex.custom_minimum_size = Vector2(24.0, 24.0)
	p_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p_tex.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	p_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p_tex.texture = _name_portrait_atlas
	p_frame.add_child(p_tex)

	var info_col: VBoxContainer = VBoxContainer.new()
	info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_col.add_theme_constant_override(&"separation", 2)
	id_row.add_child(info_col)

	var prompt_lbl: Label = Label.new()
	prompt_lbl.text = "Tulis nama panggilanmu:"
	prompt_lbl.add_theme_font_size_override(&"font_size", 10)
	prompt_lbl.add_theme_color_override(&"font_color", COL_MODAL_INK)
	info_col.add_child(prompt_lbl)

	_name_count_lbl = Label.new()
	_name_count_lbl.name = "NameCountLabel"
	_name_count_lbl.text = format_name_counter("Arka")
	_name_count_lbl.add_theme_font_size_override(&"font_size", 10)
	_name_count_lbl.add_theme_color_override(&"font_color", COL_MODAL_MUTED)
	info_col.add_child(_name_count_lbl)

	_name_input = LineEdit.new()
	_name_input.name = "NameLineEdit"
	_name_input.text = "Arka"
	_name_input.placeholder_text = "Arka"
	_name_input.max_length = NAME_MAX_LEN
	_name_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_input.custom_minimum_size = Vector2(0.0, 24.0)
	_name_input.add_theme_stylebox_override(&"normal", _make_slot_stylebox(UI_SLOT_TEX))
	_name_input.add_theme_stylebox_override(&"read_only", _make_slot_stylebox(UI_SLOT_TEX))
	_name_input.add_theme_stylebox_override(&"focus", _make_slot_stylebox(UI_SLOT_SEL_TEX))
	_name_input.add_theme_color_override(&"font_color", COL_MODAL_INK)
	_name_input.add_theme_color_override(&"font_selected_color", COL_MODAL_INK)
	_name_input.add_theme_color_override(&"font_placeholder_color", COL_MODAL_MUTED)
	_name_input.add_theme_color_override(&"caret_color", COL_MODAL_INK)
	_name_input.add_theme_color_override(&"selection_color", COL_MODAL_SEL)
	_name_input.add_theme_font_size_override(&"font_size", 10)
	_name_input.text_changed.connect(_update_name_counter)
	_name_input.text_submitted.connect(_on_name_text_submitted)
	vbox.add_child(_name_input)

	var btn_row: HBoxContainer = HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override(&"separation", 8)
	vbox.add_child(btn_row)

	_name_default_btn = Button.new()
	_name_default_btn.name = "DefaultNameBtn"
	_name_default_btn.text = "Bawaan (Arka)"
	_name_default_btn.custom_minimum_size = Vector2(98.0, 22.0)
	_name_default_btn.add_theme_font_size_override(&"font_size", 10)
	_apply_button_focus_style(_name_default_btn)
	_name_default_btn.pressed.connect(_on_name_default_pressed)
	btn_row.add_child(_name_default_btn)

	_name_confirm_btn = Button.new()
	_name_confirm_btn.name = "ConfirmNameBtn"
	_name_confirm_btn.text = "Konfirmasi"
	_name_confirm_btn.custom_minimum_size = Vector2(98.0, 22.0)
	_name_confirm_btn.add_theme_font_size_override(&"font_size", 10)
	_apply_button_focus_style(_name_confirm_btn)
	_name_confirm_btn.pressed.connect(_on_name_confirm_pressed)
	btn_row.add_child(_name_confirm_btn)

	_name_hint_lbl = Label.new()
	_name_hint_lbl.name = "NameHintLabel"
	_name_hint_lbl.text = "[Enter] Konfirmasi · Maks 16 huruf"
	_name_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_hint_lbl.add_theme_font_size_override(&"font_size", 10)
	_name_hint_lbl.add_theme_color_override(&"font_color", COL_MODAL_MUTED)
	vbox.add_child(_name_hint_lbl)

	var title_plate: PanelContainer = PanelContainer.new()
	title_plate.name = "NameTitlePlate"
	title_plate.theme_type_variation = &"PlankPanel"
	title_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_plate.custom_minimum_size = Vector2(136.0, 20.0)
	title_plate.size = Vector2(136.0, 20.0)
	title_plate.position = Vector2(70.0, 0.0)
	_name_root.add_child(title_plate)

	var tp_row: HBoxContainer = HBoxContainer.new()
	tp_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tp_row.add_theme_constant_override(&"separation", 4)
	tp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_plate.add_child(tp_row)

	var tp_ic: TextureRect = TextureRect.new()
	tp_ic.custom_minimum_size = Vector2(12.0, 12.0)
	tp_ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tp_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tp_ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	tp_ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tp_ic.texture = UI_IC_SCROLL
	tp_ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tp_row.add_child(tp_ic)

	var tp_lbl: Label = Label.new()
	tp_lbl.text = "Siapa namamu?"
	tp_lbl.theme_type_variation = &"LightLabel"
	tp_lbl.add_theme_font_size_override(&"font_size", 10)
	tp_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tp_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tp_row.add_child(tp_lbl)


func _build_choice_modal() -> void:
	_choice_overlay = Control.new()
	_choice_overlay.name = "ChoiceOverlay"
	_choice_overlay.visible = false
	_choice_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_choice_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_choice_overlay)

	var dim: ColorRect = ColorRect.new()
	dim.name = "Dim"
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = COL_MODAL_DIM
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_choice_overlay.add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_choice_overlay.add_child(center)

	_choice_root = Control.new()
	_choice_root.name = "ChoiceRoot"
	_choice_root.custom_minimum_size = Vector2(364.0, 148.0)
	_choice_root.size = Vector2(364.0, 148.0)
	_choice_root.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(_choice_root)

	_choice_modal = PanelContainer.new()
	_choice_modal.name = "ChoiceModalPanel"
	_choice_modal.visible = false
	_choice_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_choice_modal.offset_top = 10.0
	_choice_root.add_child(_choice_modal)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 4)
	margin.add_theme_constant_override(&"margin_right", 4)
	margin.add_theme_constant_override(&"margin_top", 8)
	margin.add_theme_constant_override(&"margin_bottom", 2)
	_choice_modal.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override(&"separation", 6)
	margin.add_child(vbox)

	var q_card: PanelContainer = PanelContainer.new()
	q_card.name = "QuestionCard"
	q_card.theme_type_variation = &"ParchmentPanel"
	vbox.add_child(q_card)

	_choice_title_lbl = Label.new()
	_choice_title_lbl.name = "ChoiceTitleLabel"
	_choice_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_choice_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_choice_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_choice_title_lbl.theme_type_variation = &"HeadLabel"
	_choice_title_lbl.add_theme_font_size_override(&"font_size", 10)
	_choice_title_lbl.add_theme_color_override(&"font_color", COL_MODAL_INK)
	q_card.add_child(_choice_title_lbl)

	_choice_buttons_box = VBoxContainer.new()
	_choice_buttons_box.name = "ChoiceButtonsBox"
	_choice_buttons_box.add_theme_constant_override(&"separation", 5)
	vbox.add_child(_choice_buttons_box)

	_choice_hint_lbl = Label.new()
	_choice_hint_lbl.name = "ChoiceHintLabel"
	_choice_hint_lbl.text = "[W/S] Pilih · [1-2] Cepat · [Enter] Tentukan"
	_choice_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_choice_hint_lbl.add_theme_font_size_override(&"font_size", 10)
	_choice_hint_lbl.add_theme_color_override(&"font_color", COL_MODAL_MUTED)
	vbox.add_child(_choice_hint_lbl)

	var title_plate: PanelContainer = PanelContainer.new()
	title_plate.name = "ChoiceTitlePlate"
	title_plate.theme_type_variation = &"PlankPanel"
	title_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_plate.custom_minimum_size = Vector2(136.0, 20.0)
	title_plate.size = Vector2(136.0, 20.0)
	title_plate.position = Vector2(114.0, 0.0)
	_choice_root.add_child(title_plate)

	var cp_row: HBoxContainer = HBoxContainer.new()
	cp_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cp_row.add_theme_constant_override(&"separation", 4)
	cp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_plate.add_child(cp_row)

	var cp_ic: TextureRect = TextureRect.new()
	cp_ic.custom_minimum_size = Vector2(12.0, 12.0)
	cp_ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cp_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cp_ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	cp_ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cp_ic.texture = UI_IC_HOLY
	cp_ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cp_row.add_child(cp_ic)

	var cp_lbl: Label = Label.new()
	cp_lbl.text = "Pilihan Cerita"
	cp_lbl.theme_type_variation = &"LightLabel"
	cp_lbl.add_theme_font_size_override(&"font_size", 10)
	cp_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cp_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cp_row.add_child(cp_lbl)
