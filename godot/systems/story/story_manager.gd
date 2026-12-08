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
const TEX_TOMBSTONE: Texture2D = preload("res://assets/art/props/prop_tombstone.png")
const TEX_RUNESTONE: Texture2D = preload("res://assets/art/props/prop_runestone.png")
const TEX_CAVE_CRYSTAL: Texture2D = preload("res://assets/art/props/prop_cave_crystal.png")
const TEX_LANTERN_REST: Texture2D = preload("res://assets/art/interior/int_lantern.png")
const TEX_PRACTICE_DUMMY: Texture2D = preload("res://assets/art/buildings/sp_b_gar_dummy.png")
const PIXEL_KIT_RIG_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")

const UI_SLOT_TEX: Texture2D = preload("res://assets/art/ui/slot.png")
const UI_SLOT_SEL_TEX: Texture2D = preload("res://assets/art/ui/slot_sel.png")
const UI_BTN_HOVER_TEX: Texture2D = preload("res://assets/art/ui/wood_button_hover.png")
const UI_IC_SCROLL: Texture2D = preload("res://assets/art/ui/ic_scroll.png")
const UI_IC_HOLY: Texture2D = preload("res://assets/art/ui/ic_holy.png")
const MC_PIXEL_SKIN: String = "hero_arka_v7"
const UI_HERO_MC2: Texture2D = preload("res://assets/rig/hero_arka_v7/sheet.png")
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
	"Penjaga Desa": "village_guard_v7",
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
	"Bu Sari": "merchant_f_v7",
	"Bu Rina": "merchant_f_v7",
	"Nenek Ratih": "outlander_f_v7",
	"Mila": "villager_petite_v7",
	"Penduduk Desa": "farmer_v7",
	"Bandit Pengintai": "bandit_melee_v7",
	"Bandit Penjarah": "bandit_melee_v7",
	"Kapten Bandit": "bandit2_v7",
	"Morgath": "morgath_boss_v7",
	"Penyihir Morgath": "morgath_boss_v7",
}

const PATH_ENEMY_SCENE: String = "res://systems/enemies/enemy_base.tscn"
const PATH_ENEMY_SLAVER: String = "res://data/enemies/slaver.tres"
const PATH_ENEMY_SLAVER_CAPTAIN: String = "res://data/enemies/slaver_captain.tres"
const PATH_ENEMY_SHROOM: String = "res://data/enemies/shroom.tres"
const PATH_ENEMY_SLIME: String = "res://data/enemies/ember_slime.tres"

# Koordinat lokal kanonik pada masing-masing peta (dikonversi ke koordinat global BenuaWorld otomatis).
const RIVER_PROLOG_SPRING_POS: Vector2 = Vector2(142.0, 596.0)
## Ordinary enemies within this distance of the player are paused & hidden while the prologue
## tutorial runs (the player starts unarmed at 35 HP; a forest archer used to kill them here).
const PROLOG_SAFE_RADIUS: float = 460.0
const PROLOG_SAFE_CHECK_INTERVAL: float = 0.5
const VILLAGE_WOOD_SPOTS: Array[Vector2] = [
	Vector2(258.0, 340.0),
	Vector2(760.0, 510.0),
	Vector2(612.0, 898.0),
]
const VILLAGE_SHACK_POS: Vector2 = Vector2(324.0, 916.0)
const VILLAGE_MILA_POS: Vector2 = Vector2(536.0, 680.0)
const VILLAGE_REST_POS: Vector2 = Vector2(323.0, 932.0)
const VILLAGE_GUARD_POS: Vector2 = Vector2(468.0, 938.0)
const VILLAGE_PATROL_DUMMY_POS: Vector2 = Vector2(560.0, 914.0)
const VILLAGE_PATROL_SPOTS: Array[Vector2] = [
	Vector2(448.0, 934.0),
	Vector2(616.0, 932.0),
]
const VILLAGE_FARMER_POS: Vector2 = Vector2(656.0, 656.0)
const VILLAGE_MERCHANT_POS: Vector2 = Vector2(636.0, 492.0)
const VILLAGE_INN_DOOR_POS: Vector2 = Vector2(701.0, 417.0)
const VILLAGE_TAVERN_WOODPILE_POS: Vector2 = Vector2(822.0, 404.0)
const VILLAGE_SOUTH_GATE_POS: Vector2 = Vector2(512.0, 968.0)
const INN_BU_RINA_POS: Vector2 = Vector2(66.0, 54.0)
const FOREST_LOGGER_POS: Vector2 = Vector2(342.0, 152.0)
const FOREST_LOG_CART_POS: Vector2 = Vector2(380.0, 156.0)
const FOREST_CHOP_BLOCK_POS: Vector2 = Vector2(314.0, 160.0)
const VILLAGE_FARM_SPOTS: Array[Vector2] = [
	Vector2(592.0, 680.0),
	Vector2(632.0, 712.0),
	Vector2(672.0, 680.0),
]
const VILLAGE_HUNT_SPAWN_POS: Vector2 = Vector2(530.0, 910.0)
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
var _prolog_running: bool = false
var _prolog_safe_timer: float = 0.0
var _prolog_suppressed: Array[Node] = []
var _village_arrival_timer: float = 0.0
var _modal_layer: CanvasLayer = null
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
var _river_wash_node: Area2D = null
var _river_wash_timer: float = 0.0
var _tex_water_sparkle: Texture2D = null
var _waypoint_pos: Vector2 = Vector2.ZERO
var _has_waypoint: bool = false
var _waypoint_arrow: Polygon2D = null
var _prolog_nodes: Array[Node] = []
var _wood_nodes: Array[Area2D] = []
var _farm_nodes: Array[Area2D] = []
var _practice_node: Area2D = null
var _patrol_nodes: Array[Area2D] = []
var _tex_patrol_boot: Texture2D = null
var _tex_patrol_torch: Texture2D = null
var _house_highlight_node: Node2D = null
var _tex_firewood_bundle: Texture2D = null
var _log_cart_node: Area2D = null
var _chop_block_node: Node2D = null
var _tavern_woodpile_node: Node2D = null
var _tex_log_cart: Array[Texture2D] = []
var _tex_chop_block: Texture2D = null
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
		if EventsBus.ref.inventory_changed.is_connected(_on_inventory_changed):
			EventsBus.ref.inventory_changed.disconnect(_on_inventory_changed)
	if _river_wash_node != null and is_instance_valid(_river_wash_node):
		_river_wash_node.queue_free()
	_river_wash_node = null
	if _house_highlight_node != null and is_instance_valid(_house_highlight_node):
		_house_highlight_node.queue_free()
	_house_highlight_node = null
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
	_modal_layer = CanvasLayer.new()
	_modal_layer.name = "StoryModalLayer"
	_modal_layer.layer = 12
	_modal_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_modal_layer)
	_build_name_modal()
	_build_choice_modal()
	_feature_tooltip = FeatureTooltip.new()
	add_child(_feature_tooltip)
	if EventsBus.ref != null:
		EventsBus.ref.map_changed.connect(_on_map_changed)
		EventsBus.ref.enemy_defeated.connect(_on_enemy_defeated)
		EventsBus.ref.inventory_changed.connect(_on_inventory_changed)


func _process(delta: float) -> void:
	_prolog_safe_timer -= delta
	if _prolog_safe_timer <= 0.0:
		_prolog_safe_timer = PROLOG_SAFE_CHECK_INTERVAL
		_update_prolog_safe_zone()
	if GameStateStore.ref != null and GameStateStore.ref.story_stage == 2 and int(GameStateStore.ref.flags.get("prolog_step", 0)) >= 3 and not _busy:
		_village_arrival_timer -= delta
		if _village_arrival_timer <= 0.0:
			_village_arrival_timer = 0.25
			if _active_region_id(GameStateStore.ref) == &"village":
				call_deferred(&"_play_village_arrival")
	else:
		_village_arrival_timer = 0.0
	if GameStateStore.ref != null and GameStateStore.ref.story_stage == 1 and not _busy:
		_river_wash_timer -= delta
		if _river_wash_timer <= 0.0:
			_river_wash_timer = 0.08
			_update_riverbank_wash_spot()
	elif _river_wash_node != null and is_instance_valid(_river_wash_node):
		_river_wash_node.monitorable = false
		_river_wash_node.visible = false
	if not _has_waypoint or SceneService.ref == null:
		if _waypoint_arrow != null and is_instance_valid(_waypoint_arrow):
			_waypoint_arrow.visible = false
		return
	if GameStateStore.ref != null and GameStateStore.ref.story_stage == 1 and _river_wash_node != null and is_instance_valid(_river_wash_node) and _river_wash_node.monitorable:
		if _waypoint_arrow != null and is_instance_valid(_waypoint_arrow):
			_waypoint_arrow.visible = false
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl):
		return
	if GameStateStore.ref != null and GameStateStore.ref.story_stage == 4 and not _wood_nodes.is_empty():
		var nearest_pos: Vector2 = _waypoint_pos
		var best_d2: float = INF
		for wn: Area2D in _wood_nodes:
			if is_instance_valid(wn) and not wn.is_queued_for_deletion():
				var d2: float = pl.global_position.distance_squared_to(wn.global_position)
				if d2 < best_d2:
					best_d2 = d2
					nearest_pos = wn.global_position
		if best_d2 < INF:
			_waypoint_pos = nearest_pos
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


func _cleanup_stage_nodes(keep_prolog: bool = false) -> void:
	for n: Node in _stage_nodes:
		if is_instance_valid(n):
			n.queue_free()
	_stage_nodes.clear()
	if keep_prolog:
		return
	for pn: Node in _prolog_nodes:
		if is_instance_valid(pn):
			pn.queue_free()
	_prolog_nodes.clear()
	for wn: Area2D in _wood_nodes:
		if is_instance_valid(wn):
			wn.queue_free()
	_wood_nodes.clear()
	if _practice_node != null and is_instance_valid(_practice_node):
		_practice_node.queue_free()
	_practice_node = null
	for ptn: Area2D in _patrol_nodes:
		if is_instance_valid(ptn):
			ptn.queue_free()
	_patrol_nodes.clear()
	_clear_house_highlight()
	if _spring_node != null and is_instance_valid(_spring_node):
		_spring_node.queue_free()
	_spring_node = null
	if _river_wash_node != null and is_instance_valid(_river_wash_node):
		_river_wash_node.queue_free()
	_river_wash_node = null
	if _rest_node != null and is_instance_valid(_rest_node):
		_rest_node.queue_free()
	_rest_node = null
	if _mila_node != null and is_instance_valid(_mila_node):
		_mila_node.queue_free()
	_mila_node = null
	if _permanent_grave_node != null and is_instance_valid(_permanent_grave_node):
		_permanent_grave_node.queue_free()
	_permanent_grave_node = null
	if _log_cart_node != null and is_instance_valid(_log_cart_node):
		_log_cart_node.queue_free()
	_log_cart_node = null
	if _chop_block_node != null and is_instance_valid(_chop_block_node):
		_chop_block_node.queue_free()
	_chop_block_node = null
	if _tavern_woodpile_node != null and is_instance_valid(_tavern_woodpile_node):
		_tavern_woodpile_node.queue_free()
	_tavern_woodpile_node = null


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


func is_in_cutscene() -> bool:
	return _in_cutscene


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
	_prolog_running = true
	_cleanup_stage_nodes()
	var gs: GameStateStore = GameStateStore.ref
	gs.set_story_stage(0)
	gs.flags["prolog_started"] = true
	gs.visited_maps = ["res://maps/river.tscn"]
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
		"...Dingin.",
		"Cuma suara arus sungai dan angin daun yang terdengar pelan.",
		"Baju basah kuyup, sobek di bahu. Di pergelangan tangan ada bekas luka bakar samar yang mulai mengering.",
		"...Aku hanyut dari mana? Dan... siapa namaku?",
	], "")

	_pose_player("hurt", Vector2.DOWN)
	if not headless_fast_mode and is_inside_tree():
		await get_tree().create_timer(0.28).timeout
	_pose_player("idle", Vector2.DOWN)
	if _spring_node != null and is_instance_valid(_spring_node):
		var pl_ref: Node2D = SceneService.ref.get_current_player()
		if pl_ref != null and is_instance_valid(pl_ref):
			await _pan_camera((_spring_node.position - pl_ref.position) * 0.65, 0.55)

	await play_narration([
		"Air di tepian sana bening sekali. Coba basuh muka dulu pelan-pelan... biar kepala nggak berputar terus.",
	], "")
	await end_cutscene()

	gs.set_story_stage(1)
	_prolog_running = false
	if SaveService.ref != null and not SaveService.ref.auto_save_suppressed and not headless_fast_mode:
		SaveService.ref.save_slot(SaveService.ref.active_slot)
	var act_hint: String = "Tombol Aksi" if gs.is_touch_enabled() else "[E]"
	var spring_wp: Vector2 = _spring_node.global_position if (_spring_node != null and is_instance_valid(_spring_node)) else region_to_parent_pos(&"river", RIVER_PROLOG_SPRING_POS)
	_point_waypoint_to_world(spring_wp, "Cuci Muka di Tepi Sungai", "Dekati tepi sungai mana saja & tekan %s" % act_hint)
	_busy = false


func _current_region_id() -> StringName:
	if GameStateStore.ref == null:
		return &""
	return WorldLayout.id_from_path(GameStateStore.ref.current_map)


func _on_map_changed(map_path: String, spawn_id: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var rid: StringName = WorldLayout.id_from_path(map_path)
	# Walking across a region border (river <-> forest is ~90 px from the prologue start)
	# must not delete the tutorial bandit, berry, branch or spring.
	var keep_prolog: bool = spawn_id == &"seamless" and _is_prolog_tutorial_active()
	if not keep_prolog:
		_clear_waypoint()
	_cleanup_stage_nodes(keep_prolog)
	var keep_village_tip: bool = rid == &"village" and gs.story_stage in [4, 5, 6]
	if rid != &"river" and rid != &"forest" and not keep_village_tip and _feature_tooltip != null:
		_feature_tooltip.hide_tooltip()
	if gs.story_stage == 0 and bool(gs.flags.get("prolog_started", false)) and not _busy:
		# The game was saved/quit during the opening cutscene (stage still 0): replay the intro
		# instead of dropping the player into the sandbox.
		call_deferred(&"_resume_interrupted_prolog")
	elif rid == &"river" and gs.story_stage == 1:
		call_deferred(&"_resume_prolog_river_wash")
	elif rid == &"forest" and gs.story_stage == 1:
		var act_h: String = "Tombol Aksi" if gs.is_touch_enabled() else "[E]"
		_point_waypoint_to_world(region_to_parent_pos(&"river", RIVER_PROLOG_SPRING_POS), "Cuci Muka di Tepi Sungai", "Kembali ke tepi sungai & tekan %s" % act_h)
	elif rid == &"river" and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 1:
		call_deferred(&"_spawn_prolog_survival_items")
	elif (rid == &"river" or rid == &"forest") and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 2:
		call_deferred(&"_respawn_prolog_bandit_if_missing")
	elif rid == &"river" and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 3:
		call_deferred(&"_guide_to_portal", "ToForest", &"forest", "Menuju Hutan Lumina", "Ikuti panah emas ke barat menuju hutan")
	elif rid == &"forest" and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 3:
		call_deferred(&"_guide_to_portal", "ToVillage", &"village", "Menuju Desa Lumina", "Ikuti panah emas ke utara menuju desa")
	elif rid == &"village" and gs.story_stage == 2 and not _busy and int(gs.flags.get("prolog_step", 0)) >= 3:
		call_deferred(&"_play_village_arrival")
	elif rid == &"village" and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) < 3:
		# Reached the village before finishing the riverbank tutorial: point back instead of
		# playing the arrival cutscene (which would mark the prologue as done).
		_point_waypoint_to_world(region_to_parent_pos(&"river", RIVER_PROLOG_SPRING_POS), "Kembali ke Tepi Sungai", "Selesaikan dulu urusan di tepi sungai sebelum masuk desa")
	elif rid == &"village" and gs.story_stage == 3:
		call_deferred(&"_resume_ch1a_eat_stage", false)
	elif map_path.ends_with("inn.tscn") and gs.story_stage == 3:
		call_deferred(&"_resume_ch1a_eat_stage", true)
	elif rid == &"village" and gs.story_stage == 4:
		call_deferred(&"_resume_ch1a_wood_stage")
	elif rid == &"forest" and gs.story_stage == 4:
		call_deferred(&"_resume_ch1a_forest_logging_stage")
	elif rid == &"village" and gs.story_stage == 5:
		call_deferred(&"_resume_ch1a_mila_stage")
	elif rid == &"village" and gs.story_stage == 6:
		call_deferred(&"_resume_ch1a_rest_stage")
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
	# Zona penebangan tepi utara hutan & tumpukan kayu bakar Tavern tetap muncul secara persisten.
	if rid == &"forest":
		call_deferred(&"_spawn_forest_logging_camp")
	elif rid == &"village" and (bool(gs.flags.get("ch1a_wood_cart_done", false)) or gs.story_stage >= 5):
		call_deferred(&"_spawn_village_tavern_woodpile")
	if rid == &"village":
		call_deferred(&"_spawn_village_south_gate_landmark")


func _resume_interrupted_prolog() -> void:
	# map_changed fires while SceneService is still finishing the load; wait so start_prolog's
	# own change_map to the riverbank is not rejected.
	var guard: int = 0
	while SceneService.ref != null and bool(SceneService.ref.get("_busy")) and guard < 600 and is_inside_tree():
		guard += 1
		await get_tree().process_frame
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and gs.story_stage == 0 and bool(gs.flags.get("prolog_started", false)) and not _busy:
		start_prolog()


func _is_prolog_tutorial_active() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return false
	if _prolog_running or gs.story_stage == 1:
		return true
	return gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) < 3


func _update_prolog_safe_zone() -> void:
	if not _is_prolog_tutorial_active() or not is_inside_tree():
		_release_prolog_suppressed()
		return
	var pl: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	if pl == null or not is_instance_valid(pl):
		return
	for en: Node in get_tree().get_nodes_in_group(&"enemies"):
		if not (en is Node2D) or not is_instance_valid(en) or en.is_queued_for_deletion():
			continue
		if en.has_meta(&"prolog_bandit") or en.has_meta(&"prolog_suppressed"):
			continue
		if (en as Node2D).global_position.distance_to(pl.global_position) > PROLOG_SAFE_RADIUS:
			continue
		en.set_meta(&"prolog_suppressed", true)
		en.process_mode = Node.PROCESS_MODE_DISABLED
		(en as CanvasItem).visible = false
		_prolog_suppressed.append(en)


func _release_prolog_suppressed() -> void:
	if _prolog_suppressed.is_empty():
		return
	for en: Node in _prolog_suppressed:
		if is_instance_valid(en):
			en.remove_meta(&"prolog_suppressed")
			en.process_mode = Node.PROCESS_MODE_INHERIT
			(en as CanvasItem).visible = true
	_prolog_suppressed.clear()


func _resume_prolog_river_wash() -> void:
	if GameStateStore.ref == null or GameStateStore.ref.story_stage != 1:
		return
	_spawn_reflection_spring()
	var act_hint: String = "Tombol Aksi" if GameStateStore.ref.is_touch_enabled() else "[E]"
	var wp: Vector2 = _spring_node.global_position if (_spring_node != null and is_instance_valid(_spring_node)) else region_to_parent_pos(&"river", RIVER_PROLOG_SPRING_POS)
	_point_waypoint_to_world(wp, "Cuci Muka di Tepi Sungai", "Dekati tepi sungai mana saja & tekan %s" % act_hint)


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
	var use_fixed_bank: bool = SceneService.ref.get_benua_world() != null or (SceneService.ref.get_current_map() != null and GameStateStore.ref != null and WorldLayout.id_from_path(GameStateStore.ref.current_map) == &"river")
	if use_fixed_bank:
		spring.position = region_to_parent_pos(&"river", RIVER_PROLOG_SPRING_POS)
	else:
		spring.position = pl.position + Vector2(40.0, -14.0)
	spring.collision_layer = 64
	spring.collision_mask = 0
	spring.prompt_key = "Cuci Muka di Tepi Sungai [E]"

	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 28.0
	cs.shape = sh
	spring.add_child(cs)

	var pool_spr: Sprite2D = Sprite2D.new()
	pool_spr.name = "Sprite2D"
	pool_spr.texture = _make_spring_texture()
	pool_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pool_spr.z_index = -3
	if use_fixed_bank:
		pool_spr.position = Vector2(0.0, -26.0)
	spring.add_child(pool_spr)
	var beacon_y: float = -40.0 if use_fixed_bank else -18.0
	_add_bobbing_beacon(spring, Vector2(0.0, beacon_y), Color(0.65, 0.96, 1.0, 0.95))

	spring.interacted.connect(_on_spring_interacted)
	parent_node.add_child(spring)
	_spring_node = spring


static func _is_water_atlas_coord(ac: Vector2i) -> bool:
	return ac.x >= 12 and (ac.y == 0 or ac.y == 1)


func _find_ground_terrain_at(world_pos: Vector2) -> TileMapLayer:
	if SceneService.ref == null:
		return null
	var bw: BenuaWorld = SceneService.ref.get_benua_world()
	if bw != null:
		var chunks_v: Variant = bw.get("_loaded_chunks")
		if chunks_v is Dictionary:
			var chunks: Dictionary = chunks_v as Dictionary
			var rid: StringName = WorldLayout.region_at(world_pos)
			if rid == &"":
				rid = bw.get_active_region()
			var chunk: Node = chunks.get(rid, null) as Node
			if chunk != null and is_instance_valid(chunk):
				return chunk.get_node_or_null("GroundTerrain") as TileMapLayer
	var cur_map: Node = SceneService.ref.get_current_map()
	if cur_map != null and is_instance_valid(cur_map):
		return cur_map.get_node_or_null("GroundTerrain") as TileMapLayer
	return null


func _is_world_pos_water(world_pos: Vector2) -> bool:
	var terrain: TileMapLayer = _find_ground_terrain_at(world_pos)
	if terrain == null:
		return false
	var cell: Vector2i = terrain.local_to_map(terrain.to_local(world_pos))
	return _is_water_atlas_coord(terrain.get_cell_atlas_coords(cell))


static func _is_pos_on_bridge(rid: StringName, local_pos: Vector2) -> bool:
	var bridges_v: Variant = BridgesData.LIST.get(rid, null)
	if bridges_v is Array:
		for r: Variant in (bridges_v as Array):
			if r is Rect2i and Rect2(r as Rect2i).has_point(local_pos):
				return true
	return false


func _find_nearest_water_world_pos(world_pos: Vector2, max_dist: float) -> Dictionary:
	var terrain: TileMapLayer = _find_ground_terrain_at(world_pos)
	if terrain == null:
		return {}
	var rid: StringName = _active_region_id(GameStateStore.ref)
	var center_cell: Vector2i = terrain.local_to_map(terrain.to_local(world_pos))
	var tile_rad: int = maxi(1, int(ceilf(max_dist / 16.0)))
	var max_d2: float = max_dist * max_dist
	var best_d2: float = max_d2 + 1.0
	var best_pos: Vector2 = Vector2.ZERO
	for dy: int in range(-tile_rad, tile_rad + 1):
		for dx: int in range(-tile_rad, tile_rad + 1):
			var cell: Vector2i = center_cell + Vector2i(dx, dy)
			if not _is_water_atlas_coord(terrain.get_cell_atlas_coords(cell)):
				continue
			var local_cell_pos: Vector2 = terrain.map_to_local(cell)
			if _is_pos_on_bridge(rid, local_cell_pos):
				continue
			var w_world: Vector2 = terrain.to_global(local_cell_pos)
			var d2: float = world_pos.distance_squared_to(w_world)
			if d2 < best_d2:
				best_d2 = d2
				best_pos = w_world
	if best_d2 <= max_d2:
		return {"pos": best_pos, "dist": sqrt(best_d2)}
	return {}


func _find_safe_dry_pos(origin_pos: Vector2, preferred_offset: Vector2) -> Vector2:
	var base_len: float = maxf(24.0, preferred_offset.length())
	var base_ang: float = preferred_offset.angle()
	var angles: Array[float] = [0.0, 0.785, -0.785, 1.571, -1.571, 2.356, -2.356, PI]
	for scale_mul: float in [1.0, 0.65]:
		for ang_off: float in angles:
			var cand: Vector2 = origin_pos + Vector2.from_angle(base_ang + ang_off) * (base_len * scale_mul)
			if not _is_world_pos_water(cand):
				return cand
	return origin_pos + preferred_offset


func _update_riverbank_wash_spot() -> void:
	if SceneService.ref == null or GameStateStore.ref == null:
		return
	if GameStateStore.ref.story_stage != 1 or _busy:
		if _river_wash_node != null and is_instance_valid(_river_wash_node):
			_river_wash_node.monitorable = false
			_river_wash_node.visible = false
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var water_info: Dictionary = _find_nearest_water_world_pos(pl.global_position, 42.0)
	if water_info.is_empty():
		if _river_wash_node != null and is_instance_valid(_river_wash_node):
			_river_wash_node.monitorable = false
			_river_wash_node.visible = false
		return
	if _spring_node != null and is_instance_valid(_spring_node) and pl.global_position.distance_to(_spring_node.global_position) <= 38.0:
		if _river_wash_node != null and is_instance_valid(_river_wash_node):
			_river_wash_node.monitorable = false
			_river_wash_node.visible = false
		return
	if _river_wash_node == null or not is_instance_valid(_river_wash_node):
		var wash: Interactable = Interactable.new()
		wash.name = "RiverbankWashSpot"
		wash.collision_layer = 64
		wash.collision_mask = 0
		wash.prompt_key = "Cuci Muka di Tepi Sungai [E]"
		var cs: CollisionShape2D = CollisionShape2D.new()
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = 34.0
		cs.shape = sh
		wash.add_child(cs)
		if _tex_water_sparkle == null:
			_tex_water_sparkle = _make_water_sparkle_texture()
		var spr: Sprite2D = Sprite2D.new()
		spr.name = "Sprite2D"
		spr.texture = _tex_water_sparkle
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.z_index = -3
		wash.add_child(spr)
		wash.interacted.connect(_on_spring_interacted)
		pl.get_parent().add_child(wash)
		_river_wash_node = wash
	var w_pos: Vector2 = water_info["pos"] as Vector2
	var delta_w: Vector2 = w_pos - pl.global_position
	var clamp_dist: float = minf(delta_w.length(), 26.0)
	var target_pos: Vector2 = pl.global_position + (delta_w.normalized() * clamp_dist if delta_w.length() > 1.0 else Vector2(0.0, 14.0))
	if not _river_wash_node.monitorable or _river_wash_node.global_position.distance_to(target_pos) > 10.0 or _river_wash_node.global_position.distance_to(pl.global_position) > 30.0:
		_river_wash_node.global_position = target_pos
	var w_spr: Sprite2D = _river_wash_node.get_node_or_null("Sprite2D") as Sprite2D
	if w_spr != null:
		w_spr.position = w_pos - _river_wash_node.global_position
	_river_wash_node.visible = true
	_river_wash_node.monitorable = true


func _on_spring_interacted(_actor: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 1:
		return
	_busy = true
	_clear_waypoint()
	# Stop offering "Cuci Muka [E]": the spring stayed monitorable, so its prompt lingered
	# under the narration and the name modal.
	if _spring_node != null and is_instance_valid(_spring_node):
		_spring_node.monitorable = false
	if _river_wash_node != null and is_instance_valid(_river_wash_node):
		_river_wash_node.monitorable = false
		_river_wash_node.visible = false
	if _feature_tooltip != null:
		_feature_tooltip.hide_tooltip()
	await play_narration([
		"*BYUR...*",
		"Air sungai yang sejuk menyapu lumpur dari wajahmu. Langit di pantulan air tampak tenang.",
		"...Hei.",
		"Di sela gemericik air, samar-samar terdengar suara hangat memanggil sebuah nama...",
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
		"...%s." % chosen_name,
		"Iya. Itu namaku.",
		"Ingatanku masih kabur, perut juga keroncongan... pelan-pelan aja dulu.",
		"Di sekitar semak tepi sungai ada buah beri liar sama ranting kokoh. Lumayan buat isi tenaga dan pegangan jalan.",
	], chosen_name)

	if _spring_node != null and is_instance_valid(_spring_node):
		_spring_node.queue_free()
		_spring_node = null
	if _river_wash_node != null and is_instance_valid(_river_wash_node):
		_river_wash_node.queue_free()
		_river_wash_node = null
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
			berry.position = _find_safe_dry_pos(pl.position, Vector2(36.0, 28.0))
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
		elif show_beacons and existing_berry.position.distance_to(pl.position) > 140.0:
			existing_berry.position = _find_safe_dry_pos(pl.position, Vector2(36.0, 28.0))
		if show_beacons and existing_berry.get_node_or_null("Beacon") == null:
			_add_bobbing_beacon(existing_berry, Vector2(0.0, -18.0), Color(1.0, 0.86, 0.35, 0.95))

	var existing_branch: Node2D = parent_node.get_node_or_null("PrologBranch") as Node2D
	if not bool(gs.flags.get("prolog_branch", false)):
		if existing_branch == null:
			var branch: Interactable = Interactable.new()
			branch.name = "PrologBranch"
			branch.position = _find_safe_dry_pos(pl.position, Vector2(-38.0, 26.0))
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
		elif show_beacons and existing_branch.position.distance_to(pl.position) > 140.0:
			existing_branch.position = _find_safe_dry_pos(pl.position, Vector2(-38.0, 26.0))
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
		var starter_id: StringName = &"starter_sword"
		if ItemDatabase.has_weapon(starter_id):
			if not gs.owned_weapons.has(starter_id):
				gs.owned_weapons.append(starter_id)
			if gs.equipped_weapon_id == &"":
				gs.equipped_weapon_id = starter_id
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"pickup")
		if EventsBus.ref != null:
			EventsBus.ref.inventory_changed.emit()
			EventsBus.ref.player_stats_changed.emit()
			EventsBus.ref.notification_requested.emit("Dahan Kayu diambil sebagai senjata darurat (Pedang Kayu)! Cek Tas [I] kapan saja.")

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
		# Tidak lagi memblokir alur dengan paksa buka-tutup Tas (Pedang Kayu sudah otomatis terpasang):
		# cukup tampilkan info singkat non-blocking lalu lanjut mulus ke latihan tempur.
		if EventsBus.ref != null:
			var bag_hint: String = "Menu -> Tas" if gs.is_touch_enabled() else "Tas [I]"
			EventsBus.ref.notification_requested.emit("Pedang Kayu siap dipakai! Cek bekalmu di %s kapan saja." % bag_hint)
		if is_inside_tree():
			await get_tree().create_timer(0.65).timeout
		if not is_inside_tree() or gs.story_stage != 2:
			return
	call_deferred(&"_start_prolog_combat_tutorial")


func _make_prolog_bandit_data() -> EnemyData:
	var base: EnemyData = ResourceLoader.load(PATH_ENEMY_SLIME) as EnemyData
	if base == null:
		return null
	var tut: EnemyData = base.duplicate() as EnemyData
	if tut == null:
		return null
	tut.max_hp = 20
	tut.attack = 7
	tut.defense = 1
	tut.move_speed = 38.0
	tut.attack_range = 56.0
	tut.lunge_speed = 135.0
	tut.exp_reward = 10
	tut.gold_min = 2
	tut.gold_max = 5
	tut.drop_item_id = &"jelly"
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
		var bush_pos: Vector2 = _find_safe_dry_pos(pl.position, Vector2(54.0, 26.0))
		if ambush_bush != null and ambush_bush.position.distance_to(pl.position) <= 160.0:
			bush_pos = ambush_bush.position

		var enemy_ps: PackedScene = ResourceLoader.load(PATH_ENEMY_SCENE) as PackedScene
		var bandit_data: EnemyData = _make_prolog_bandit_data()
		if enemy_ps != null and bandit_data != null:
			spawned_en = enemy_ps.instantiate() as Node2D
			spawned_en.name = "PrologBandit"
			spawned_en.position = bush_pos + Vector2(14.0, -4.0)
			spawned_en.set("data", bandit_data)
			# Freeze the whole subtree (StateMachine, rig, hitbox) while the ambush dialogue plays.
			spawned_en.process_mode = Node.PROCESS_MODE_DISABLED
			spawned_en.set_meta(&"prolog_bandit", true)
			# force_readable_name: a queued-for-deletion old bandit may still hold the name.
			pl.get_parent().add_child(spawned_en, true)
			_prolog_nodes.append(spawned_en)

	await play_narration([
		"*SREK... PLOP!*",
	], "")
	await play_narration([
		"Whoa—! Slime liar meloncat dari semak!",
		"Pegang ranting kuat-kuat... coba guling menghindar dulu, lalu pukul balik!",
	], gs.player_name)

	if spawned_en != null and is_instance_valid(spawned_en):
		spawned_en.process_mode = Node.PROCESS_MODE_INHERIT

	_busy = false
	if _feature_tooltip != null and not headless_fast_mode:
		var roll_hint: String = "Tombol Guling" if gs.is_touch_enabled() else "[Shift / K]"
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
			_feature_tooltip.show_action("5. Serang Balik!", "Tekan %s untuk mengalahkan Slime liar" % atk_hint, [])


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
	spawned_en.set_meta(&"prolog_bandit", true)
	# force_readable_name keeps the "PrologBandit" prefix if the old one is still queued for deletion.
	parent_n.add_child(spawned_en, true)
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
	gs.world_hour = 22.5
	if WeatherOverlay.ref != null:
		WeatherOverlay.ref.set_weather(&"rain", true)
	if EventsBus.ref != null:
		EventsBus.ref.time_of_day_changed.emit(gs.world_hour)
	if AudioService.ref != null:
		AudioService.ref.play_bgm_id(&"battle")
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
	var plaza_spots: Array[Vector2] = [Vector2(476.0, 646.0), Vector2(560.0, 646.0)]
	for i: int in need:
		var en: Node2D = enemy_ps.instantiate() as Node2D
		en.name = "Ch1BSlaver_%d" % (alive_existing + i)
		en.position = region_to_parent_pos(&"village", plaza_spots[(alive_existing + i) % plaza_spots.size()])
		en.set("data", slaver_data)
		en.set_meta(&"ch1b_raid_slaver", true)
		parent_n.add_child(en)
		_register_stage_node(en)
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 1B: Kalahkan %d Bandit Penjarah yang menyerbu Desa Lumina!" % left)


func _consume_defeated_ch1b_slaver_in_stage_nodes() -> bool:
	for n: Node in _stage_nodes:
		if not is_instance_valid(n) or not n.has_meta(&"ch1b_raid_slaver"):
			continue
		if bool(n.get_meta(&"ch1b_counted", false)):
			continue
		var hp_v: Variant = n.get("hp")
		if n.is_queued_for_deletion() or (hp_v != null and int(hp_v) <= 0):
			n.set_meta(&"ch1b_counted", true)
			return true
	return false


func _on_enemy_defeated(enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var cur_rid: StringName = _active_region_id(gs)

	if gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 2:
		call_deferred(&"_finish_prolog_combat_tutorial")
	elif gs.story_stage == 6 and int(gs.flags.get("ch1a_hunt_state", 0)) == 1 and enemy_id == &"shroom" and cur_rid == &"village":
		var h_left: int = maxi(0, int(gs.flags.get("ch1a_hunt_left", 0)) - 1)
		gs.flags["ch1a_hunt_left"] = h_left
		if EventsBus.ref != null:
			EventsBus.ref.quest_updated.emit()
		if h_left <= 0:
			call_deferred(&"_on_ch1a_day3_hunt_cleared")
		elif EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Berburu Hari 3: Jamur Air (%d/4) — tersisa %d" % [4 - h_left, h_left])
	elif gs.story_stage == 7 and enemy_id == &"slaver" and (cur_rid == &"village" or _consume_defeated_ch1b_slaver_in_stage_nodes()):
		var left: int = int(gs.flags.get("ch1b_slavers_left", 0)) - 1
		gs.flags["ch1b_slavers_left"] = maxi(0, left)
		if left <= 0:
			call_deferred(&"_play_ch1b_aftermath")
		elif EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Bandit Penjarah tersisa: %d" % left)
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
		"Hah... untung ranting tadi cukup kuat.",
		"Tarik napas dulu... di balik pepohonan barat ada asap perapian yang mengepul tenang.",
		"Pasti ada permukiman di sana. Nggak perlu buru-buru ladenin semua monster—ikutin jalur santai ke utara menuju Desa Lumina.",
	], gs.player_name)
	_busy = false
	if _feature_tooltip != null and not headless_fast_mode and _active_region_id(gs) == &"river":
		var map_hint: String = "Menu -> Peta / Jurnal" if gs.is_touch_enabled() else "Peta [M] atau Jurnal [L]"
		_feature_tooltip.show_action("6. Arah Perjalanan", "Buka %s untuk melihat tujuan ke Desa Lumina" % map_hint, ["ClockRow/MenuToggle", "TopRightCapsule"])
		var wmap: Control = get_tree().root.find_child("WorldMapMenu", true, false) as Control
		var jrn: Control = get_tree().root.find_child("JournalMenu", true, false) as Control
		var opened_map_or_jrn: bool = false
		while is_inside_tree() and gs.story_stage == 2 and _active_region_id(gs) == &"river":
			if (wmap != null and wmap.visible) or (jrn != null and jrn.visible):
				opened_map_or_jrn = true
				break
			await get_tree().process_frame
		if not is_inside_tree() or gs.story_stage != 2 or _active_region_id(gs) != &"river":
			return
		if opened_map_or_jrn:
			await _feature_tooltip.complete_action("Selesai!")
	if is_inside_tree() and gs.story_stage == 2 and _active_region_id(gs) == &"river":
		_guide_to_portal("ToForest", &"forest", "Menuju Hutan Lumina", "Ikuti panah emas ke barat menuju hutan")


func _play_village_arrival() -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 2 or int(gs.flags.get("prolog_step", 0)) < 3:
		return
	_busy = true
	_clear_waypoint()
	if _feature_tooltip != null:
		_feature_tooltip.hide_tooltip()
	await begin_cutscene()
	var pl_ref: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	if pl_ref != null and is_instance_valid(pl_ref):
		await _move_player_to(pl_ref.position + Vector2(0.0, -22.0), 0.7)
	await _pan_camera(Vector2(0.0, -34.0), 0.85)
	await play_narration([
		"Desa Lumina. Bau kayu bakar dan aroma sup hangat mengepul dari arah rumah makan di timur alun-alun.",
		"Beberapa warga sempat melirik pengelana berbaju compang-camping—tapi suara perutmu jauh lebih nyaring.",
	], "")
	await play_narration([
		"*KRUYUK...*",
		"Buah beri tadi mana cukup... perutku udah nggak bisa diajak kompromi.",
		"Cari kedai atau penginapan dulu deh buat beli makan.",
	], gs.player_name)
	await end_cutscene()
	gs.flags["ch1a_ate_food"] = false
	gs.set_story_stage(3)
	_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_INN_DOOR_POS), "Cari Rumah Makan", "Masuk ke Kedai & Penginapan Daun Emas di timur alun-alun")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Prolog selesai! Perut keroncongan — masuk ke Kedai & Penginapan Daun Emas untuk cari makan. Cek Jurnal [L] / Peta [M].")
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

	# Bu Rina (Kedai/Penginapan Daun Emas): Bab 1A awal masuk desa (stage 3, pesan makan dulu sebelum Tetua Bram)
	if npc_name_key == "npc_inn_name" and stage == 3 and not bool(gs.flags.get("ch1a_ate_food", false)):
		call_deferred(&"_play_ch1a_find_food")
		return true

	# Tetua Bram: Bab 1A (3, 4, Hari 3 di stage 6), Bab 1D (11), Bab 4 (16)
	if npc_name_key == "npc_elder_name":
		if stage == 3:
			if not bool(gs.flags.get("ch1a_ate_food", false)):
				call_deferred(&"_play_ch1a_bram_eat_first")
				return true
			call_deferred(&"_play_ch1a_bram_intro")
			return true
		if stage == 4:
			call_deferred(&"_play_ch1a_bram_wood_check")
			return true
		if stage == 6 and int(gs.flags.get("ch1a_day", 0)) >= 3 and int(gs.flags.get("ch1a_hunt_state", 0)) >= 2 and not bool(gs.flags.get("ch1a_day3_bram_done", false)):
			call_deferred(&"_play_ch1a_day3_bram_welcome")
			return true
		if stage == 11:
			call_deferred(&"_play_ch1d_bram_report")
			return true
		if stage == 16:
			call_deferred(&"_play_ch4_bram_confrontation")
			return true

	# Penduduk Desa Penebang (Tepi Utara Hutan Lumina): Bab 1A Hari 1 (stage 4, bantu tebang pohon & setor gerobak)
	if npc_name_key == "npc_lumberjack_name" and stage == 4:
		call_deferred(&"_play_ch1a_logger_interaction")
		return true

	# Pak Darto: Bab 1A Hari 2 (stage 5, ch1a_day == 2, bertani di ladang barat desa)
	if npc_name_key == "npc_farmer_name" and stage == 5 and int(gs.flags.get("ch1a_day", 0)) == 2 and int(gs.flags.get("ch1a_farm_state", 0)) == 0:
		call_deferred(&"_play_ch1a_day2_farmer_briefing")
		return true

	# Penjaga Desa & Pemburu Raka: Bab 1A Hari 3 (stage 6, ch1a_day >= 3, berburu di pinggir selatan desa)
	if npc_name_key == "npc_guard_name" and stage == 6 and int(gs.flags.get("ch1a_day", 0)) >= 3 and int(gs.flags.get("ch1a_hunt_state", 0)) == 0:
		call_deferred(&"_play_ch1a_day3_hunt_briefing")
		return true

	# Penjaga Desa (kompatibilitas save lama Hari 2)
	if npc_name_key == "npc_guard_name" and stage == 5 and int(gs.flags.get("ch1a_day", 0)) == 2 and int(gs.flags.get("ch1a_patrol_state", 0)) == 0 and int(gs.flags.get("ch1a_farm_state", 0)) >= 2:
		call_deferred(&"_play_ch1a_day2_guard_briefing")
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
		"Arus Sungai Senja lagi deras. Kadang ada aja pengelana yang kebawa arus sampai nyangkut di tepi batu sini.",
		"Mau mulai kisahnya dari awal—pas terdampar di tepi sungai?",
	], "Pak Teguh")
	var pick: String = await prompt_story_choice("Mulai Cerita Utama?", [
		{"id": "start", "label": "Mulai dari Prolog (Terdampar di Sungai)"},
		{"id": "stay", "label": "Nanti dulu, lanjut jalan-jalan"},
	])
	_busy = false
	if pick == "start":
		call_deferred(&"start_prolog")


# ==============================================================================
# BAB 1A (STAGE 3 -> 6): KEHIDUPAN MEMBUMI DI DESA LUMINA
# ==============================================================================

func _resume_ch1a_eat_stage(is_inside_inn: bool) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.story_stage != 3:
		return
	var ate: bool = bool(gs.flags.get("ch1a_ate_food", false))
	if not ate:
		if is_inside_inn:
			_point_waypoint_to_world(INN_BU_RINA_POS, "Pesan Makan", "Dekati konter Bu Rina & tekan [E]")
			_spawn_inn_counter_affordance()
		else:
			_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_INN_DOOR_POS), "Cari Rumah Makan", "Masuk ke Kedai & Penginapan Daun Emas di timur alun-alun")
	elif not is_inside_inn:
		var bram_pos: Vector2 = _find_npc_world_pos("npc_elder_name", &"village", Vector2(486.0, 145.0))
		_point_waypoint_to_world(bram_pos, "Temui Tetua Bram", "Temui Tetua Bram di alun-alun utara Desa Lumina")


func _play_ch1a_bram_eat_first() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	await play_narration([
		"Whoa... muka pucat gitu, Nak. Kamu belum makan dari tadi?",
		"Mampir dulu ke Kedai Daun Emas di timur alun-alun buat isi perut, baru balik ke sini buat bicara.",
	], "Tetua Bram")
	_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_INN_DOOR_POS), "Cari Rumah Makan", "Masuk ke Kedai & Penginapan Daun Emas di timur alun-alun")
	_busy = false


func _play_ch1a_find_food() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	_clear_waypoint()
	if _feature_tooltip != null:
		_feature_tooltip.hide_tooltip()
	await begin_cutscene()
	await play_narration([
		"Permisi, Bu... aku mau pesan semangkuk sup hangat sama roti. Cuma punya receh segini, cukup nggak?",
	], gs.player_name)
	await play_narration([
		"Hoo, pengelana baru? Tenang, seporsi sup sayur di Kedai Daun Emas ramah kantong kok. Sini, duduk sebentar!",
	], "Bu Rina")
	await play_narration([
		"*SRUP... NYAM!*",
		"Sup sayur hangat dan roti gandum segar. Badan yang dingin sejak dari sungai akhirnya mulai hangat lagi.",
	], "")
	var meal_cost: int = mini(gs.gold, 2)
	if meal_cost > 0:
		gs.gold -= meal_cost
	gs.hp = gs.total_max_hp()
	gs.stamina = gs.max_stamina
	gs.flags["ch1a_ate_food"] = true
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"heal")
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.quest_updated.emit()
	await play_narration([
		"Fuh... enak banget, Bu. Makasih.",
	], gs.player_name)
	await play_narration([
		"Sama-sama! Kalau kamu masih butuh tempat berteduh atau cari kerjaan di desa, keluar dari kedai lalu temui Tetua Bram di alun-alun utara ya.",
		"Beliau yang ngurus pendatang baru—kelihatan tegas, tapi sebenarnya baik kok.",
	], "Bu Rina")
	await end_cutscene()
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Perut terisi penuh! Keluar dari kedai dan temui Tetua Bram di alun-alun utara Desa Lumina.")
	_busy = false


func _play_ch1a_bram_intro() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await begin_cutscene()
	await _pan_camera(Vector2(0.0, -16.0), 0.45)
	await play_narration([
		"Berhenti sebentar, Nak.",
		"Wajah asing, baju sobek, plus bekas luka di pergelangan... kamu habis kena arus sungai?",
		"Belakangan gerombolan bandit makin sering berkeliaran, jadi warga agak waspada sama orang luar. Tapi mengusir pengelana yang baru selamat? Bukan caraku.",
	], "Tetua Bram")

	# Sorot langsung Gubuk Kosong (HouseArka) dengan kamera + bingkai emas + label agar pemain langsung tahu letaknya!
	_show_house_highlight(VILLAGE_SHACK_POS, "Gubuk Kosong")
	await _pan_camera_to_world(region_to_parent_pos(&"village", VILLAGE_SHACK_POS + Vector2(0.0, -52.0)), 0.72)
	await play_narration([
		"Lihat gubuk kosong di pinggir desa? Kamu boleh berteduh di sana.",
		"Tapi di sini nggak ada yang gratis.",
	], "Tetua Bram")
	_clear_house_highlight()

	# Spawn 3 ikat kayu bakar + pinjamkan Kapak Tebang agar pemain bisa menebang pohon betulan!
	if not gs.owned_weapons.has(&"wood_axe"):
		gs.owned_weapons.append(&"wood_axe")
	gs.equipped_weapon_id = &"wood_axe"
	gs.flags["ch1a_day"] = 1
	gs.flags["ch1a_mila_meetings"] = 0
	gs.flags["ch1a_patrol_state"] = 0
	gs.flags["ch1a_farm_state"] = 0
	gs.flags["ch1a_farm_done"] = []
	gs.flags["ch1a_hunt_state"] = 0
	gs.flags["ch1a_hunt_left"] = 0
	gs.flags["ch1a_practice_done"] = false
	gs.flags["ch1a_patrol_found"] = []
	gs.flags["ch1a_day3_bram_done"] = false
	gs.flags["ch1a_wood_count"] = 0
	gs.flags["ch1a_wood_baseline"] = gs.get_item_count(&"wood")
	gs.flags["ch1a_wood_foreshadow"] = false
	gs.flags["ch1a_wood_taken"] = []
	gs.flags["ch1a_logger_met"] = false
	gs.flags["ch1a_wood_delivered"] = 0
	gs.flags["ch1a_wood_cart_done"] = false
	if EventsBus.ref != null:
		EventsBus.ref.inventory_changed.emit()
		EventsBus.ref.player_stats_changed.emit()
	_spawn_ch1a_firewood()
	_show_spot_highlight(VILLAGE_SOUTH_GATE_POS, "Tepi Hutan Utara")
	await _pan_camera_to_world(region_to_parent_pos(&"village", VILLAGE_SOUTH_GATE_POS), 0.72)
	await play_narration([
		"Nih, pakai Kapak Tebang ini. Keluar lewat gerbang selatan menuju tepi utara Hutan Lumina—di sana banyak pohon rimbun.",
		"Ada warga desa yang lagi kewalahan menebang kayu buat stok tungku kedai sama tambal atap gubukmu. Bantu dia tebang 3 kayu lalu susun ke gerobaknya sebelum gelap.",
	], "Tetua Bram")
	_clear_house_highlight()

	await end_cutscene()
	gs.set_story_stage(4)
	_update_ch1a_wood_guidance()
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 1A (Hari 1): Turun lewat gerbang selatan ke tepi utara Hutan Lumina & bantu menebang pohon (0/3)")
	_busy = false


func _resume_ch1a_wood_stage() -> void:
	_spawn_ch1a_firewood()
	if GameStateStore.ref != null and bool(GameStateStore.ref.flags.get("ch1a_wood_cart_done", false)):
		_spawn_village_tavern_woodpile()
	_update_ch1a_wood_guidance()


func _resume_ch1a_forest_logging_stage() -> void:
	_spawn_forest_logging_camp()
	_update_ch1a_wood_guidance()


func _resume_ch1a_mila_stage() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.story_stage != 5:
		return
	var day: int = int(gs.flags.get("ch1a_day", 0))
	if day <= 0:
		day = 1
		gs.flags["ch1a_day"] = 1
	var mila_n: int = int(gs.flags.get("ch1a_mila_meetings", 0))
	if day == 1:
		if mila_n < 1:
			_spawn_ch1a_mila()
			_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_MILA_POS), "Temui Mila", "Ikuti panah emas ke alun-alun desa")
		else:
			_spawn_ch1b_rest_spot("Istirahat Malam Hari 1 [E]")
			_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_REST_POS), "Istirahat Malam Hari 1", "Hampiri lentera di depan gubukmu untuk tidur malam pertama")
		return
	var fstate: int = int(gs.flags.get("ch1a_farm_state", 0))
	if fstate == 0:
		var farmer_pos: Vector2 = _find_npc_world_pos("npc_farmer_name", &"village", VILLAGE_FARMER_POS)
		_point_waypoint_to_world(farmer_pos, "Bantu Pak Darto Bertani", "Pagi Hari ke-2! Temui Pak Darto di ladang desa")
	elif fstate == 1:
		_spawn_ch1a_farm_plots()
		_update_ch1a_farm_guidance()
	else:
		if mila_n < 2:
			_spawn_ch1a_mila()
			_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_MILA_POS), "Temui Mila", "Mila menunggumu di alun-alun desa")
		else:
			_spawn_ch1b_rest_spot("Istirahat Malam Hari 2 [E]")
			_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_REST_POS), "Istirahat Malam Hari 2", "Hampiri lentera depan gubukmu saat siap bermalam")


func _resume_ch1a_rest_stage() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.story_stage != 6:
		return
	var day: int = int(gs.flags.get("ch1a_day", 0))
	if day >= 3:
		var hstate: int = int(gs.flags.get("ch1a_hunt_state", 0))
		if hstate == 0:
			var guard_pos: Vector2 = _find_npc_world_pos("npc_guard_name", &"village", VILLAGE_GUARD_POS)
			_point_waypoint_to_world(guard_pos, "Berburu Hari ke-3", "Temui Penjaga Desa & Raka di gerbang selatan")
			return
		if hstate == 1:
			var h_left: int = int(gs.flags.get("ch1a_hunt_left", 0))
			if h_left > 0:
				_spawn_ch1a_day3_hunt_pack()
				_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_HUNT_SPAWN_POS), "Buru Gerombolan Jamur", "Kalahkan gerombolan Jamur Air di selatan desa (%d tersisa)" % h_left)
			else:
				_spawn_ch1a_day3_clue()
				_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_PATROL_SPOTS[0]), "Periksa Jejak Asing", "Periksa jejak sepatu bot & obor hitam di selatan desa [E]")
			return
		if not bool(gs.flags.get("ch1a_day3_bram_done", false)):
			var bram_pos: Vector2 = _find_npc_world_pos("npc_elder_name", &"village", Vector2(486.0, 145.0))
			_point_waypoint_to_world(bram_pos, "Temui Tetua Bram", "Kembali ke Tetua Bram di alun-alun utara")
			return
		var mila_n: int = int(gs.flags.get("ch1a_mila_meetings", 0))
		if mila_n < 3:
			_spawn_ch1a_mila()
			_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_MILA_POS), "Temui Mila", "Bagikan kabar baik ke Mila di alun-alun")
			return
	_spawn_ch1b_rest_spot("Istirahat Malam Hari 3 [E]")
	_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_REST_POS), "Istirahat Malam Hari 3", "Hampiri lentera di depan gubukmu untuk bermalam")


func _update_ch1a_wood_guidance() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.story_stage != 4:
		return
	var cart_done: bool = bool(gs.flags.get("ch1a_wood_cart_done", false))
	var delivered: int = int(gs.flags.get("ch1a_wood_delivered", 0))
	var total: int = _ch1a_total_wood(gs)
	var act_hint: String = "Tombol Aksi" if gs.is_touch_enabled() else "[E]"
	if cart_done or total >= 3:
		var bram_pos: Vector2 = _find_npc_world_pos("npc_elder_name", &"village", Vector2(512.0, 220.0))
		if cart_done:
			_point_waypoint_to_world(bram_pos, "Kembali ke Tetua Bram", "Gerobak kayu penuh (3/3)! Kembali ke Tetua Bram di utara desa")
		else:
			_point_waypoint_to_world(bram_pos, "Kembali ke Tetua Bram", "Kayu bakar lengkap (3/3)! Bawa balik ke Tetua Bram")
		return
	var cur_rid: StringName = _current_region_id()
	if cur_rid == &"forest":
		if not bool(gs.flags.get("ch1a_logger_met", false)):
			var logger_pos: Vector2 = _find_npc_world_pos("npc_lumberjack_name", &"forest", FOREST_LOGGER_POS)
			_point_waypoint_to_world(logger_pos, "Temui Penduduk Desa", "Hampiri warga penebang di rumpun pohon kiri atas %s" % act_hint)
			return
		var in_bag: int = maxi(0, gs.get_item_count(&"wood") - int(gs.flags.get("ch1a_wood_baseline", 0)))
		if in_bag > 0 or delivered > 0:
			_point_waypoint_to_world(
				region_to_parent_pos(&"forest", FOREST_LOG_CART_POS),
				"Setor Kayu ke Gerobak",
				"Tebang pohon sekitar sini lalu taruh kayu ke gerobak %s (%d/3)" % [act_hint, delivered],
			)
		else:
			_point_waypoint_to_world(
				region_to_parent_pos(&"forest", FOREST_LOG_CART_POS),
				"Tebang Pohon & Setor Kayu",
				"Ayun Kapak Tebang ke pohon sekitar sini, lalu setor ke gerobak (%d/3)" % delivered,
			)
		return
	# Di Desa Lumina: arahkan ke gerbang selatan menuju zona penebangan tepi utara Hutan Lumina.
	_point_waypoint_to_world(
		region_to_parent_pos(&"village", VILLAGE_SOUTH_GATE_POS),
		"Ke Tepi Hutan Utara",
		"Turun lewat gerbang selatan untuk bantu menebang pohon (%d/3)" % maxi(delivered, total),
	)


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
	if _practice_node != null and is_instance_valid(_practice_node):
		_practice_node.queue_free()
	_practice_node = null
	for ptn: Area2D in _patrol_nodes:
		if is_instance_valid(ptn):
			ptn.queue_free()
	_patrol_nodes.clear()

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
		sh.radius = 24.0
		cs.shape = sh
		bundle.add_child(cs)

		_add_ground_highlight_ring(bundle, 13.0, Color(1.0, 0.88, 0.36, 0.92))

		if _tex_firewood_bundle == null:
			_tex_firewood_bundle = _make_firewood_bundle_texture()
		var wood_spr: Sprite2D = Sprite2D.new()
		wood_spr.name = "Sprite2D"
		wood_spr.texture = _tex_firewood_bundle
		wood_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		wood_spr.offset = Vector2(0.0, -5.0)
		bundle.add_child(wood_spr)
		_add_bobbing_beacon(bundle, Vector2(0.0, -19.0), Color(1.0, 0.88, 0.36, 0.98))

		var idx: int = i
		bundle.interacted.connect(func(_actor: Node) -> void: _on_wood_collected(idx, bundle))
		parent_node.add_child(bundle)
		_wood_nodes.append(bundle)


func _ch1a_total_wood(gs: GameStateStore) -> int:
	if bool(gs.flags.get("ch1a_wood_cart_done", false)):
		return 3
	var delivered: int = int(gs.flags.get("ch1a_wood_delivered", 0))
	var base_w: int = int(gs.flags.get("ch1a_wood_baseline", 0))
	var chopped: int = maxi(0, gs.get_item_count(&"wood") - base_w)
	var picked: int = (gs.flags.get("ch1a_wood_taken", []) as Array).size()
	return delivered + chopped + picked


func _on_inventory_changed() -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 4:
		return
	var prev: int = int(gs.flags.get("ch1a_wood_count", 0))
	var total: int = _ch1a_total_wood(gs)
	if total <= prev:
		return
	gs.flags["ch1a_wood_count"] = total
	_update_ch1a_wood_guidance()
	if total >= 2 and not bool(gs.flags.get("ch1a_wood_foreshadow", false)):
		gs.flags["ch1a_wood_foreshadow"] = true
		call_deferred(&"_play_ch1a_day1_wood_foreshadow")
	if EventsBus.ref != null:
		if _current_region_id() == &"forest" and not bool(gs.flags.get("ch1a_wood_cart_done", false)):
			var deliv: int = int(gs.flags.get("ch1a_wood_delivered", 0))
			EventsBus.ref.notification_requested.emit("Kayu didapat (%d/3)! Taruh ke gerobak kayu di samping Penduduk Desa [E]." % mini(3, total))
			if _log_cart_node != null and is_instance_valid(_log_cart_node):
				(_log_cart_node as Interactable).prompt_key = "Setor Kayu ke Gerobak (%d/3) [E]" % deliv
		elif total >= 3:
			EventsBus.ref.notification_requested.emit("Kayu bakar lengkap (3/3)! Bawa balik ke Tetua Bram.")
		else:
			EventsBus.ref.notification_requested.emit("Kayu bakar terkumpul (%d/3)" % total)


func _play_ch1a_day1_wood_foreshadow() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	if _current_region_id() == &"forest":
		await play_narration([
			"*KRAK!* — Tunggu...",
			"Batang pohon di sebelah sini sudah ada bekas bacokan dalam banget.",
		], gs.player_name)
		await play_narration([
			"Lho? Itu bukan bekas kapak warga... terlalu kasar, kayak tebasan golok berat.",
			"Dan burung hutan mendadak diam semua. Cepat beresin sampai gerobak penuh yuk, jangan kelamaan di pinggir rimba.",
		], "Penduduk Desa")
	else:
		await play_narration([
			"*KRAK!* — Tunggu...",
			"Bekas tebasan di batang pohon ini... terlalu dalam buat kapak warga.",
			"Dan kenapa burung hutan mendadak diam semua?",
		], gs.player_name)
	_busy = false


func _spawn_forest_logging_camp() -> void:
	if SceneService.ref == null or GameStateStore.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl):
		return
	var parent_node: Node = pl.get_parent()
	if parent_node == null:
		return
	if _log_cart_node != null and is_instance_valid(_log_cart_node):
		_log_cart_node.queue_free()
	_log_cart_node = null
	if _chop_block_node != null and is_instance_valid(_chop_block_node):
		_chop_block_node.queue_free()
	_chop_block_node = null

	var gs: GameStateStore = GameStateStore.ref
	_ensure_logging_textures()

	# 1) Talenan potong kayu + kapak tancap sebagai penanda visual clearing penebangan.
	var blk: Node2D = Node2D.new()
	blk.name = "ForestChopBlock"
	blk.position = region_to_parent_pos(&"forest", FOREST_CHOP_BLOCK_POS)
	var blk_spr: Sprite2D = Sprite2D.new()
	blk_spr.name = "Sprite2D"
	blk_spr.texture = _tex_chop_block
	blk_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	blk_spr.offset = Vector2(0.0, -6.0)
	blk.add_child(blk_spr)
	parent_node.add_child(blk)
	_chop_block_node = blk

	# 2) Gerobak kayu progresif (0 kosong -> 1 setengah -> 2 penuh diikat tali).
	var cart: Interactable = Interactable.new()
	cart.name = "ForestLogCart"
	cart.position = region_to_parent_pos(&"forest", FOREST_LOG_CART_POS)
	cart.collision_layer = 64
	cart.collision_mask = 0
	var delivered: int = int(gs.flags.get("ch1a_wood_delivered", 0))
	var cart_done: bool = bool(gs.flags.get("ch1a_wood_cart_done", false)) or gs.story_stage >= 5
	if gs.story_stage == 4 and not cart_done:
		cart.prompt_key = "Setor Kayu ke Gerobak (%d/3) [E]" % delivered
	else:
		cart.prompt_key = "Periksa Gerobak Kayu [E]"

	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 28.0
	cs.shape = sh
	cart.add_child(cs)

	var cart_spr: Sprite2D = Sprite2D.new()
	cart_spr.name = "Sprite2D"
	cart_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cart_spr.offset = Vector2(0.0, -9.0)
	cart.add_child(cart_spr)

	if gs.story_stage == 4 and not cart_done:
		_add_ground_highlight_ring(cart, 18.0, Color(1.0, 0.88, 0.36, 0.90))
		_add_bobbing_beacon(cart, Vector2(0.0, -24.0), Color(1.0, 0.88, 0.36, 0.98))

	cart.interacted.connect(func(_actor: Node) -> void: _on_log_cart_interacted())
	parent_node.add_child(cart)
	_log_cart_node = cart
	_refresh_log_cart_visual()


func _refresh_log_cart_visual() -> void:
	if _log_cart_node == null or not is_instance_valid(_log_cart_node) or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var delivered: int = int(gs.flags.get("ch1a_wood_delivered", 0))
	var full: bool = bool(gs.flags.get("ch1a_wood_cart_done", false)) or gs.story_stage >= 5 or delivered >= 3
	var tier: int = 2 if full else (1 if delivered >= 1 else 0)
	var spr: Sprite2D = _log_cart_node.get_node_or_null("Sprite2D") as Sprite2D
	if spr != null and tier < _tex_log_cart.size():
		spr.texture = _tex_log_cart[tier]
	if full:
		(_log_cart_node as Interactable).prompt_key = "Periksa Gerobak Kayu [E]"
		var glow: Node = _log_cart_node.get_node_or_null("GroundGlow")
		if glow != null:
			glow.queue_free()
		var bcn: Node = _log_cart_node.get_node_or_null("Beacon")
		if bcn != null:
			bcn.queue_free()
	else:
		(_log_cart_node as Interactable).prompt_key = "Setor Kayu ke Gerobak (%d/3) [E]" % delivered


func _spawn_village_tavern_woodpile() -> void:
	if SceneService.ref == null or GameStateStore.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl):
		return
	var parent_node: Node = pl.get_parent()
	if parent_node == null:
		return
	if _tavern_woodpile_node != null and is_instance_valid(_tavern_woodpile_node):
		return
	if _tex_firewood_bundle == null:
		_tex_firewood_bundle = _make_firewood_bundle_texture()
	var pile: Node2D = Node2D.new()
	pile.name = "TavernWoodpile"
	pile.position = region_to_parent_pos(&"village", VILLAGE_TAVERN_WOODPILE_POS)
	var offsets: Array[Vector2] = [Vector2(-7.0, 2.0), Vector2(7.0, 2.0), Vector2(0.0, -5.0)]
	for i: int in offsets.size():
		var s: Sprite2D = Sprite2D.new()
		s.name = "LogStack_%d" % i
		s.texture = _tex_firewood_bundle
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.position = offsets[i]
		s.offset = Vector2(0.0, -5.0)
		pile.add_child(s)
	parent_node.add_child(pile)
	_tavern_woodpile_node = pile


func _play_ch1a_logger_interaction() -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if bool(gs.flags.get("ch1a_wood_cart_done", false)):
		_busy = true
		await play_narration([
			"Gerobak sudah penuh! Kayunya sebentar lagi kubawa ke tungku kedai sama buat tambal gubuk kosong.",
			"Sana temui Tetua Bram di alun-alun utara desa—aku sudah titip kabar kamu rajin kerja!",
		], "Penduduk Desa")
		_busy = false
		return
	var delivered: int = int(gs.flags.get("ch1a_wood_delivered", 0))
	var available_bag: int = gs.get_item_count(&"wood")
	if bool(gs.flags.get("ch1a_logger_met", false)) and available_bag > 0 and delivered < 3:
		_on_log_cart_interacted()
		return
	_busy = true
	if not gs.owned_weapons.has(&"wood_axe"):
		gs.owned_weapons.append(&"wood_axe")
	gs.equipped_weapon_id = &"wood_axe"
	if not bool(gs.flags.get("ch1a_logger_met", false)):
		gs.flags["ch1a_logger_met"] = true
		await begin_cutscene()
		await play_narration([
			"Oh, kamu pendatang dari kedai tadi? Pas banget—pohon di tepi hutan sini lagi rimbun, tapi tenagaku sendirian kewalahan.",
			"Pakai Kapak Tebangmu, ayun ke batang pohon di sekitar sini sampai tumbang jadi tunggul, lalu pungut kayunya.",
			"Kalau sudah dapat, taruh ke gerobak di sebelahku ya! Cukup 3 kayu buat stok tungku kedai sama tambal papan gubuk.",
		], "Penduduk Desa")
		await end_cutscene()
		if EventsBus.ref != null:
			EventsBus.ref.player_stats_changed.emit()
			EventsBus.ref.quest_updated.emit()
			EventsBus.ref.notification_requested.emit("Tebang pohon di sekitar sini pakai Kapak Tebang, lalu setor 3 kayu ke gerobak [E]!")
		_update_ch1a_wood_guidance()
	else:
		await play_narration([
			"Gerobak baru terisi %d/3 kayu. Tebang pohon di sekitar sini pakai Kapak Tebang, pungut kayunya, lalu taruh ke gerobak sebelahku ya!" % delivered,
		], "Penduduk Desa")
	_busy = false


func _on_log_cart_interacted() -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 4 or bool(gs.flags.get("ch1a_wood_cart_done", false)):
		_busy = true
		await play_narration([
			"Gerobak kayu penuh tersusun rapi — siap diangkut ke tungku Kedai Daun Emas. Pohon di tepi hutan sini juga akan tumbuh kembali dalam beberapa hari.",
		], "")
		_busy = false
		return

	var delivered: int = int(gs.flags.get("ch1a_wood_delivered", 0))
	var need: int = maxi(0, 3 - delivered)
	var bag_wood: int = gs.get_item_count(&"wood")
	if bag_wood <= 0:
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Belum ada kayu di tas! Tebang pohon di sekitar sini pakai Kapak Tebang lalu pungut kayunya (%d/3)." % delivered)
		return

	var take: int = mini(need, bag_wood)
	gs.remove_item(&"wood", take)
	delivered += take
	gs.flags["ch1a_wood_delivered"] = delivered
	gs.flags["ch1a_wood_count"] = maxi(int(gs.flags.get("ch1a_wood_count", 0)), delivered)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"pickup")
	_refresh_log_cart_visual()

	if delivered < 3:
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Kayu disusun ke gerobak (%d/3)! Tebang pohon lagi untuk sisanya." % delivered)
			EventsBus.ref.quest_updated.emit()
		_update_ch1a_wood_guidance()
		return

	# Gerobak penuh 3/3 -> selesai membantu NPC menebang pohon!
	gs.flags["ch1a_wood_cart_done"] = true
	gs.flags["ch1a_wood_count"] = 3
	_refresh_log_cart_visual()
	_busy = true
	await begin_cutscene()
	await play_narration([
		"*DUK! DUK!* — Tiga ikat gelondongan tersusun penuh di atas gerobak kayu.",
	], "")
	await play_narration([
		"Mantap! Gerobaknya penuh—ringan banget dibantu kamu, %s!" % gs.player_name,
		"Nih upah kerja jujurmu (+12 Emas). Kapak Tebangnya bawa saja—pohon di tepi hutan sini bakal tumbuh lagi beberapa hari ke depan kalau kamu butuh kayu buat kerajinan atau dijual.",
		"Kayu ini kubawa ke tungku Kedai Daun Emas sama buat tambal gubuk kosong. Sana kembali ke desa dan temui Tetua Bram—aku sudah titip pesan kamu mau kerja keras!",
	], "Penduduk Desa")
	gs.grant_rewards(15, 12)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"level_up")
	await end_cutscene()
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.notification_requested.emit("Gerobak kayu penuh (3/3)! +12 Emas & +15 EXP. Kembali ke Tetua Bram di Desa Lumina.")
	_update_ch1a_wood_guidance()
	_busy = false


func _on_wood_collected(idx: int, node: Area2D) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var taken: Array = gs.flags.get("ch1a_wood_taken", []) as Array
	if taken.has(idx):
		return
	taken.append(idx)
	gs.flags["ch1a_wood_taken"] = taken
	var count: int = _ch1a_total_wood(gs)
	gs.flags["ch1a_wood_count"] = count
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"pickup")
	_wood_nodes.erase(node)
	if is_instance_valid(node):
		node.queue_free()
	_update_ch1a_wood_guidance()
	if count >= 2 and not bool(gs.flags.get("ch1a_wood_foreshadow", false)):
		gs.flags["ch1a_wood_foreshadow"] = true
		call_deferred(&"_play_ch1a_day1_wood_foreshadow")
	if EventsBus.ref != null:
		if count >= 3:
			EventsBus.ref.notification_requested.emit("Kayu bakar lengkap (3/3)! Bawa balik ke Tetua Bram.")
		else:
			EventsBus.ref.notification_requested.emit("Kayu bakar terkumpul (%d/3)" % count)


func _play_ch1a_bram_wood_check() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	var count: int = _ch1a_total_wood(gs)
	var cart_done: bool = bool(gs.flags.get("ch1a_wood_cart_done", false))
	gs.flags["ch1a_wood_count"] = count
	if not cart_done and count < 3:
		await play_narration([
			"Baru %d kayu? Turun lewat gerbang selatan ke tepi utara Hutan Lumina, bantu warga menebang sampai 3 kayu lalu susun ke gerobaknya dulu." % count,
		], "Tetua Bram")
		_update_ch1a_wood_guidance()
		_busy = false
		return

	_clear_waypoint()
	if _feature_tooltip != null:
		_feature_tooltip.hide_tooltip()
	await begin_cutscene()
	if cart_done:
		await play_narration([
			"Hmm... warga penebang tadi sudah lapor. Gerobak penuh buat tungku kedai, sisanya dipakai tambal papan gubuk kosong. Tanganmu biasa kerja keras, %s." % gs.player_name,
			"Malam ini gubuk itu boleh kamu tempati. Nih—ganti bajumu. Baju basah dan lusuh itu bikin warga makin waswas.",
		], "Tetua Bram")
	else:
		await play_narration([
			"Hmm... cepat juga. Tanganmu biasa kerja keras, %s." % gs.player_name,
			"Malam ini gubuk itu milikmu. Nih—ganti bajumu. Baju sobek itu bikin warga makin waswas.",
		], "Tetua Bram")
	_spawn_village_tavern_woodpile()

	gs.skin_id = &"mc2"
	gs.flags["ch1a_day"] = 1
	gs.flags["ch1a_mila_meetings"] = 0
	gs.flags["ch1a_patrol_state"] = 0
	gs.set_story_stage(5)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		EventsBus.ref.skin_changed.emit(gs.skin_id)
		EventsBus.ref.notification_requested.emit("Baju bersih dipakai! Ada anak kecil mengintip dari alun-alun desa.")
	_spawn_ch1a_mila()
	await _pan_camera_to_world(region_to_parent_pos(&"village", VILLAGE_MILA_POS), 0.65)
	await play_narration([
		"Jangan keluyuran malam-malam. Istirahat dulu—besok kita lihat kamu bisa bantu apa lagi.",
	], "Tetua Bram")
	await end_cutscene()
	_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_MILA_POS), "Temui Mila", "Anak kecil tampak mengintip malu-malu di alun-alun")
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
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
	mila.position = region_to_parent_pos(&"village", VILLAGE_MILA_POS)

	var used_rig: bool = false
	var meta_path: String = "res://assets/rig/villager_petite_v7/anim_meta.json"
	if FileAccess.file_exists(meta_path):
		var pkr: PixelKitRig = PIXEL_KIT_RIG_SCENE.instantiate() as PixelKitRig
		if pkr != null:
			pkr.skin = "villager_petite_v7"
			pkr.position = Vector2(0.0, Player.PIXEL_KIT_FEET_Y)
			mila.add_child(pkr)
			pkr.face_vec(Vector2.DOWN)
			pkr.play("idle")
			used_rig = true

	if not used_rig:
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
	lbl.position = Vector2(-12.0, -58.0 if used_rig else -40.0)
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
	_add_bobbing_beacon(mila, Vector2(0.0, -68.0 if used_rig else -52.0), Color(1.0, 0.90, 0.42, 0.95))

	parent_node.add_child(mila)
	_mila_node = mila


func _on_mila_interacted(_actor: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var day: int = int(gs.flags.get("ch1a_day", 1))
	var mila_n: int = int(gs.flags.get("ch1a_mila_meetings", 0))

	# Pertemuan #1 (Hari 1, stage 5): Sapaan malu-malu, belum langsung akrab
	if gs.story_stage == 5 and day <= 1 and mila_n < 1:
		_busy = true
		_clear_waypoint()
		if _feature_tooltip != null:
			_feature_tooltip.hide_tooltip()
		await begin_cutscene()
		await play_narration([
			"E-eh... halo!",
			"Kakak yang angkat kayu bakar sendirian tadi, kan?!",
			"Kata orang dewasa nggak boleh deket-deket... tapi mata Kakak nggak jahat kok.",
			"Nih! Roti hangat dari dapur penginapan. Namaku Mila—aku kabur dulu ya sebelum dicari Ibu Lina!",
		], "Mila")
		_spawn_ch1b_rest_spot("Istirahat Malam Hari 1 [E]")
		_show_house_highlight(VILLAGE_SHACK_POS, "Gubukmu")
		await _pan_camera_to_world(region_to_parent_pos(&"village", VILLAGE_SHACK_POS + Vector2(0.0, -40.0)), 0.65)
		await play_narration([
			"Tidur yang nyenyak di gubuk sana ya, Kak %s! Dadah!" % gs.player_name,
		], "Mila")
		_clear_house_highlight()
		if _mila_node != null and is_instance_valid(_mila_node):
			_mila_node.visible = false
			if _mila_node.get_parent() != null:
				_mila_node.get_parent().remove_child(_mila_node)
			_mila_node.queue_free()
			_mila_node = null
		await end_cutscene()
		gs.add_item(&"bread_mila", 1)
		gs.hp = gs.total_max_hp()
		gs.stamina = gs.max_stamina
		gs.flags["ch1a_mila_met"] = true
		gs.flags["ch1a_mila_meetings"] = 1
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"heal")
		if EventsBus.ref != null:
			EventsBus.ref.player_stats_changed.emit()
			EventsBus.ref.quest_updated.emit()
			EventsBus.ref.notification_requested.emit("Roti Hangat diterima! Hampiri lentera di depan gubukmu [E] untuk istirahat Malam Hari 1.")
		_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_REST_POS), "Istirahat Malam Hari 1", "Hampiri lentera di depan gubukmu untuk tidur malam pertama")
		_busy = false
		return

	# Pertemuan #2 (Hari 2 sore, stage 5 pasca ronda): Cerita pita merah ibunya & janji sungai
	if gs.story_stage == 5 and day == 2 and int(gs.flags.get("ch1a_patrol_state", 0)) >= 2 and mila_n < 2:
		_busy = true
		_clear_waypoint()
		if _feature_tooltip != null:
			_feature_tooltip.hide_tooltip()
		await begin_cutscene()
		await play_narration([
			"Kak %s! Tadi aku lihat Kakak latihan di gerbang—KEREN BANGET!" % gs.player_name,
			"Oh iya, rumput liar depan gubuk Kakak udah kucabutin tadi siang. Biar rapi!",
		], "Mila")
		await play_narration([
			"...Makasih, Mila. Kamu nggak takut main ke sini? Warga lain aja masih jaga jarak.",
		], gs.player_name)
		await play_narration([
			"Nggak! Lihat pita merah di rambutku?",
			"Ini peninggalan ibuku. Kata Ibu, merah itu warna berani—jangan takut cuma gara-gara omongan orang!",
			"Besok ajarin aku mancing di sungai ya, Kak! Janji?",
		], "Mila")
		_spawn_ch1b_rest_spot("Istirahat Malam Hari 2 [E]")
		await end_cutscene()
		if _mila_node != null and is_instance_valid(_mila_node):
			_mila_node.queue_free()
			_mila_node = null
		gs.add_item(&"bread_mila", 1)
		gs.hp = gs.total_max_hp()
		gs.stamina = gs.max_stamina
		gs.flags["ch1a_mila_meetings"] = 2
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"heal")
		if EventsBus.ref != null:
			EventsBus.ref.player_stats_changed.emit()
			EventsBus.ref.quest_updated.emit()
			EventsBus.ref.notification_requested.emit("Malam Hari 2 tiba! Kamu bebas keliling desa dulu, lalu istirahat di gubukmu [E].")
		_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_REST_POS), "Istirahat Malam Hari 2", "Hampiri lentera depan gubukmu saat siap tidur malam kedua")
		_busy = false
		return

	# Pertemuan #3 (Hari 3 sore, stage 6 pasca Bram menerima): Puncak kehangatan sebelum badai
	if gs.story_stage == 6 and day >= 3 and bool(gs.flags.get("ch1a_day3_bram_done", false)) and mila_n < 3:
		_busy = true
		_clear_waypoint()
		if _feature_tooltip != null:
			_feature_tooltip.hide_tooltip()
		await begin_cutscene()
		await play_narration([
			"KAK %s!! Tetua Bram beneran bolehin Kakak tinggal di sini?!" % gs.player_name.to_upper(),
			"Nih, roti paling gede hari ini! Buat ngerayain!",
			"Hehe... akhirnya aku punya kakak di desa!",
		], "Mila")
		_spawn_ch1b_rest_spot("Istirahat Malam Hari 3 [E]")
		_show_house_highlight(VILLAGE_SHACK_POS, "Gubukmu")
		await _pan_camera_to_world(region_to_parent_pos(&"village", VILLAGE_SHACK_POS + Vector2(0.0, -40.0)), 0.65)
		await play_narration([
			"Eh, langitnya gelap banget... kayaknya mau badai.",
			"Istirahat di sana ya, Kak. Besok pagi jangan lupa—janji kita ke sungai!",
		], "Mila")
		_clear_house_highlight()
		if _mila_node != null and is_instance_valid(_mila_node):
			_mila_node.visible = false
			if _mila_node.get_parent() != null:
				_mila_node.get_parent().remove_child(_mila_node)
			_mila_node.queue_free()
			_mila_node = null
		await end_cutscene()
		gs.add_item(&"bread_mila", 1)
		gs.hp = gs.total_max_hp()
		gs.stamina = gs.max_stamina
		gs.flags["ch1a_mila_meetings"] = 3
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"heal")
		if EventsBus.ref != null:
			EventsBus.ref.player_stats_changed.emit()
			EventsBus.ref.quest_updated.emit()
			EventsBus.ref.notification_requested.emit("Roti Hangat diterima! Hampiri lentera di depan gubukmu [E] saat siap bermalam.")
		_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_REST_POS), "Istirahat Malam Hari 3", "Hampiri lentera di depan gubukmu untuk bermalam")
		_busy = false


func _spawn_ch1b_rest_spot(prompt_text: String = "Istirahat Malam Hari 3 [E]") -> void:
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
	rest.prompt_key = prompt_text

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
	var gs: GameStateStore = GameStateStore.ref
	var day: int = int(gs.flags.get("ch1a_day", 0))
	if gs.story_stage == 5:
		if day <= 1 and int(gs.flags.get("ch1a_mila_meetings", 0)) >= 1:
			call_deferred(&"_play_ch1a_calm_night_rest", 1)
			return
		if day == 2 and int(gs.flags.get("ch1a_mila_meetings", 0)) >= 2:
			call_deferred(&"_play_ch1a_calm_night_rest", 2)
			return
		return
	if gs.story_stage != 6:
		return
	call_deferred(&"_play_ch1b_storm_raid")


func _play_ch1a_calm_night_rest(day_finished: int) -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	_clear_waypoint()
	if _feature_tooltip != null:
		_feature_tooltip.hide_tooltip()
	if _rest_node != null and is_instance_valid(_rest_node):
		_rest_node.queue_free()
		_rest_node = null

	await begin_cutscene()
	var fade_rect: ColorRect = null
	if not headless_fast_mode and _modal_layer != null:
		fade_rect = ColorRect.new()
		fade_rect.color = Color(0.03, 0.02, 0.05, 0.0)
		fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_modal_layer.add_child(fade_rect)
		var tw_in: Tween = create_tween()
		tw_in.tween_property(fade_rect, "color:a", 0.86, 0.45)
		await tw_in.finished

	if day_finished == 1:
		await play_narration([
			"*KRIEK...* Papan atap berderit pelan diterpa angin malam.",
			"Hangat. Tenang. Cuma suara jangkrik yang menemani sampai matahari pagi naik.",
		], "")
		gs.set_world_day(gs.world_day + 1)
		gs.world_hour = 7.5
		gs.hp = gs.total_max_hp()
		gs.stamina = gs.max_stamina
		gs.flags["ch1a_day"] = 2
		gs.flags["ch1a_farm_state"] = 0
		gs.flags["ch1a_farm_done"] = []
		gs.flags["ch1a_patrol_state"] = 0
		gs.flags["ch1a_practice_done"] = false
		gs.flags["ch1a_patrol_found"] = []
	else:
		await play_narration([
			"Malam kedua berlalu sunyi. Bahu yang tegang mulai kendur.",
			"Pagi hari ketiga—tatapan curiga warga mulai berubah jadi anggukan kecil.",
		], "")
		gs.set_world_day(gs.world_day + 1)
		gs.world_hour = 8.0
		gs.hp = gs.total_max_hp()
		gs.stamina = gs.max_stamina
		gs.flags["ch1a_day"] = 3
		gs.flags["ch1a_hunt_state"] = 0
		gs.flags["ch1a_hunt_left"] = 0
		gs.flags["ch1a_day3_bram_done"] = false
		gs.set_story_stage(6)

	if WeatherOverlay.ref != null:
		WeatherOverlay.ref.set_weather(&"clear", false)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"heal")
	if EventsBus.ref != null:
		EventsBus.ref.time_of_day_changed.emit(gs.world_hour)
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.quest_updated.emit()

	if fade_rect != null and is_instance_valid(fade_rect):
		var tw_out: Tween = create_tween()
		tw_out.tween_property(fade_rect, "color:a", 0.0, 0.45)
		await tw_out.finished
		if is_instance_valid(fade_rect):
			fade_rect.queue_free()

	await end_cutscene()
	if day_finished == 1:
		var farmer_pos: Vector2 = _find_npc_world_pos("npc_farmer_name", &"village", VILLAGE_FARMER_POS)
		_point_waypoint_to_world(farmer_pos, "Bantu Pak Darto Bertani", "Pagi Hari ke-2! Temui Pak Darto di ladang desa")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Hari ke-2! Temui Pak Darto di ladang desa untuk bantu bertani.")
	else:
		var guard_pos: Vector2 = _find_npc_world_pos("npc_guard_name", &"village", VILLAGE_GUARD_POS)
		_point_waypoint_to_world(guard_pos, "Berburu Hari ke-3", "Pagi Hari ke-3! Temui Penjaga Desa & Raka di gerbang selatan")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Hari ke-3! Temui Penjaga Desa & Raka di gerbang selatan untuk berburu di pinggir hutan.")
	if SaveService.ref != null and not SaveService.ref.auto_save_suppressed and not headless_fast_mode:
		SaveService.ref.save_slot(SaveService.ref.active_slot)
	_busy = false


func _play_ch1a_day2_guard_briefing() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	_clear_waypoint()
	if _feature_tooltip != null:
		_feature_tooltip.hide_tooltip()
	await begin_cutscene()
	await play_narration([
		"Hei. Anak baru.",
		"Denger baik-baik—aku masih belum percaya penuh sama kamu.",
		"Tapi dua malam ini ada langkah asing di batas selatan. Ikut cek bareng aku.",
		"Sebelum itu, tunjukin dulu cara pegang senjatamu. Jangan sampai malah jadi beban.",
	], "Penjaga Desa")

	gs.flags["ch1a_patrol_state"] = 1
	gs.flags["ch1a_practice_done"] = false
	gs.flags["ch1a_patrol_found"] = []
	_spawn_ch1a_practice_post()
	_show_spot_highlight(VILLAGE_PATROL_DUMMY_POS, "Boneka Latihan")
	await _pan_camera_to_world(region_to_parent_pos(&"village", VILLAGE_PATROL_DUMMY_POS), 0.65)
	await play_narration([
		"Tebas boneka jerami itu. Aku lihat dari sini.",
	], "Penjaga Desa")
	_clear_house_highlight()
	await end_cutscene()

	_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_PATROL_DUMMY_POS), "Latihan Dasar", "Hampiri Boneka Latihan & tekan [E] untuk uji ayunan")
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.notification_requested.emit("Hari ke-2: Uji ayunan & kuda-kuda di Boneka Latihan [E]!")
	_busy = false


func _spawn_ch1a_practice_post() -> void:
	if SceneService.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	if _practice_node != null and is_instance_valid(_practice_node):
		_practice_node.queue_free()

	var post: Interactable = Interactable.new()
	post.name = "Ch1APracticePost"
	post.position = region_to_parent_pos(&"village", VILLAGE_PATROL_DUMMY_POS)
	post.collision_layer = 64
	post.collision_mask = 0
	post.prompt_key = "Latih Ayunan & Kuda-Kuda [E]"

	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 26.0
	cs.shape = sh
	post.add_child(cs)

	_add_ground_highlight_ring(post, 15.0, Color(1.0, 0.86, 0.38, 0.92))

	var spr: Sprite2D = Sprite2D.new()
	spr.name = "Sprite2D"
	spr.texture = TEX_PRACTICE_DUMMY
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.offset = Vector2(0.0, -18.0)
	post.add_child(spr)
	_add_bobbing_beacon(post, Vector2(0.0, -44.0), Color(1.0, 0.86, 0.38, 0.98))

	post.interacted.connect(_on_ch1a_practice_interacted)
	pl.get_parent().add_child(post)
	_practice_node = post


func _on_ch1a_practice_interacted(_actor: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 5 or int(gs.flags.get("ch1a_day", 0)) != 2 or int(gs.flags.get("ch1a_patrol_state", 0)) != 1:
		return
	if bool(gs.flags.get("ch1a_practice_done", false)):
		return
	_busy = true
	_clear_waypoint()
	await begin_cutscene()
	_pose_player("chop", Vector2.RIGHT)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"slash")
	if _practice_node != null and is_instance_valid(_practice_node) and not headless_fast_mode:
		var base_x: float = _practice_node.position.x
		var tw: Tween = create_tween()
		tw.tween_property(_practice_node, "position:x", base_x + 4.0, 0.07)
		tw.tween_property(_practice_node, "position:x", base_x - 3.0, 0.07)
		tw.tween_property(_practice_node, "position:x", base_x, 0.08)
		await tw.finished
	_pose_player("idle", Vector2.LEFT)
	await play_narration([
		"*SWASH!* — Tangan bergerak lebih dulu dari pikiran. Kuda-kuda langsung terkunci rapi.",
	], "")
	await play_narration([
		"...Hmph. Refleks kayak gitu bukan orang biasa, %s." % gs.player_name,
		"Bantu cek 2 titik mencurigakan di batas selatan—barat dan timur gerbang. Nemu apa pun, langsung lapor.",
	], "Penjaga Desa")

	gs.flags["ch1a_practice_done"] = true
	if _practice_node != null and is_instance_valid(_practice_node):
		_practice_node.queue_free()
		_practice_node = null

	_spawn_ch1a_patrol_clues()
	_show_spot_highlight(VILLAGE_PATROL_SPOTS[0], "Jejak Asing")
	await _pan_camera_to_world(region_to_parent_pos(&"village", VILLAGE_PATROL_SPOTS[0]), 0.65)
	_clear_house_highlight()
	await end_cutscene()

	_update_ch1a_patrol_guidance()
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.notification_requested.emit("Latihan selesai! Periksa 2 tanda mencurigakan di batas selatan desa (0/2).")
	_busy = false


func _spawn_ch1a_patrol_clues() -> void:
	if SceneService.ref == null or GameStateStore.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var parent_node: Node = pl.get_parent()
	for ptn: Area2D in _patrol_nodes:
		if is_instance_valid(ptn):
			ptn.queue_free()
	_patrol_nodes.clear()

	var found: Array = GameStateStore.ref.flags.get("ch1a_patrol_found", []) as Array
	var specs: Array[Dictionary] = [
		{
			"name": "Ch1APatrolTrackBoot",
			"prompt": "Periksa Bekas Sepatu Bot [E]",
			"lines": [
				"Bekas sepatu bot berat yang dalam di tanah lembap... jelas bukan sandal warga desa.",
				"Arahnya dari pinggir Hutan Lumina, sempat berhenti lama sambil ngawasin ladang dari balik pagar batu.",
			],
		},
		{
			"name": "Ch1APatrolTrackTorch",
			"prompt": "Periksa Puntung Obor Asing [E]",
			"lines": [
				"Puntung obor berbau ter hitam yang baru padam semalam — jenis obor perjalanan jauh, bukan buatan warga sini.",
				"Seseorang beneran diam-diam memantau Desa Lumina dari gelap...",
			],
		},
	]
	for i: int in specs.size():
		if found.has(i):
			continue
		var sp: Dictionary = specs[i]
		var node: Interactable = Interactable.new()
		node.name = str(sp["name"])
		node.position = region_to_parent_pos(&"village", VILLAGE_PATROL_SPOTS[i])
		node.collision_layer = 64
		node.collision_mask = 0
		node.prompt_key = str(sp["prompt"])

		var cs: CollisionShape2D = CollisionShape2D.new()
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = 24.0
		cs.shape = sh
		node.add_child(cs)

		_add_ground_highlight_ring(node, 13.0, Color(1.0, 0.84, 0.34, 0.92))

		if _tex_patrol_boot == null:
			_tex_patrol_boot = _make_patrol_boot_texture()
		if _tex_patrol_torch == null:
			_tex_patrol_torch = _make_patrol_torch_texture()
		var spr: Sprite2D = Sprite2D.new()
		spr.name = "Sprite2D"
		spr.texture = _tex_patrol_boot if i == 0 else _tex_patrol_torch
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		node.add_child(spr)
		_add_bobbing_beacon(node, Vector2(0.0, -17.0), Color(1.0, 0.84, 0.34, 0.98))

		var idx: int = i
		var lines_copy: Array[String] = []
		for ln: Variant in sp["lines"] as Array:
			lines_copy.append(str(ln))
		node.interacted.connect(func(_a: Node) -> void: _on_ch1a_patrol_clue_inspected(idx, lines_copy, node))
		parent_node.add_child(node)
		_patrol_nodes.append(node)


func _update_ch1a_patrol_guidance() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.story_stage != 5 or int(gs.flags.get("ch1a_day", 0)) != 2:
		return
	var found: Array = gs.flags.get("ch1a_patrol_found", []) as Array
	for i: int in VILLAGE_PATROL_SPOTS.size():
		if not found.has(i):
			var wp: Vector2 = region_to_parent_pos(&"village", VILLAGE_PATROL_SPOTS[i])
			_point_waypoint_to_world(wp, "Ronda Pinggir Desa", "Periksa tanda mencurigakan di batas selatan (%d/2)" % found.size())
			return
	_clear_waypoint()


func _on_ch1a_patrol_clue_inspected(idx: int, lines: Array[String], node: Area2D) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var found: Array = gs.flags.get("ch1a_patrol_found", []) as Array
	if found.has(idx):
		return
	_busy = true
	await play_narration(lines, gs.player_name)
	found.append(idx)
	gs.flags["ch1a_patrol_found"] = found
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"pickup")
	_patrol_nodes.erase(node)
	if is_instance_valid(node):
		node.queue_free()
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	_busy = false
	if found.size() >= 2:
		call_deferred(&"_play_ch1a_day2_raka_debrief")
	else:
		_update_ch1a_patrol_guidance()


func _play_ch1a_day2_raka_debrief() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	_clear_waypoint()
	await begin_cutscene()
	await play_narration([
		"Dari arah hutan, Pemburu Raka muncul—matanya langsung menyapu catatan jejak di tanganmu.",
	], "")
	await play_narration([
		"Sepatu bot berat... dan obor ter hitam? Sial.",
		"Pagi tadi aku nemu jejak yang sama di tepi sungai. Ini bukan pemburu lokal—komplotan luar.",
	], "Pemburu Raka")
	await play_narration([
		"Tunggu—jangan-jangan komplotan bandit yang sama yang kemarin mencegat anak ini di sungai?!",
	], "Penjaga Desa")
	await play_narration([
		"Tenang. Dia hampir mati hanyut sendirian, jelas bukan mata-mata.",
		"Yang penting mulai malam ini—jaga gerbang diperketat.",
	], "Pemburu Raka")
	await play_narration([
		"Hmph... ya sudah. Lumayan juga bantuanmu tadi, %s." % gs.player_name,
		"Nih, upah jaga sama ramuan. Biar aku lapor ke Tetua Bram.",
	], "Penjaga Desa")

	var levels_gained: int = gs.grant_rewards(20, 15)
	gs.add_item(&"potion", 1)
	gs.flags["ch1a_patrol_state"] = 2
	_spawn_ch1a_mila()
	await _pan_camera_to_world(region_to_parent_pos(&"village", VILLAGE_MILA_POS), 0.65)
	await end_cutscene()

	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"pickup")
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.inventory_changed.emit()
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.notification_requested.emit("Ronda selesai (+15 Emas, +1 Ramuan, +20 EXP)! Mila menunggumu di alun-alun.")
		if levels_gained > 0:
			EventsBus.ref.notification_requested.emit(tr("msg_level_up") % gs.level)
	_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_MILA_POS), "Temui Mila", "Sore hari ke-2 — Mila menunggumu di alun-alun")
	_busy = false


# ==============================================================================
# BAB 1A HARI 2: BERTANI BERSAMA PAK DARTO (FARM SOIL + FORESHADOWING #2)
# ==============================================================================

func _play_ch1a_day2_farmer_briefing() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	_clear_waypoint()
	if _feature_tooltip != null:
		_feature_tooltip.hide_tooltip()
	await begin_cutscene()
	await play_narration([
		"Oh... anak baru yang kemarin nebang kayu buat atap gubuk, ya?",
		"Denger ya—punggungku lagi kumat, sementara anakku masih ikut kafilah ke kota. Ladang ini butuh sayur segar buat makan malam desa.",
		"Bantu aku garap & siram 3 petak tanah di ladang ini. Nanti kubagi hasil panennya!",
	], "Pak Darto")

	gs.flags["ch1a_farm_state"] = 1
	gs.flags["ch1a_farm_done"] = []
	_spawn_ch1a_farm_plots()
	_show_spot_highlight(VILLAGE_FARM_SPOTS[0], "Petak Ladang")
	await _pan_camera_to_world(region_to_parent_pos(&"village", VILLAGE_FARM_SPOTS[0]), 0.65)
	_clear_house_highlight()
	await end_cutscene()

	_update_ch1a_farm_guidance()
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.notification_requested.emit("Hari ke-2 (Bertani): Garap & siram 3 petak ladang Pak Darto [E] (0/3)")
	_busy = false


func _spawn_ch1a_farm_plots() -> void:
	if SceneService.ref == null or GameStateStore.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var parent_node: Node = pl.get_parent()
	for fn: Area2D in _farm_nodes:
		if is_instance_valid(fn):
			fn.queue_free()
	_farm_nodes.clear()

	var done_arr: Array = GameStateStore.ref.flags.get("ch1a_farm_done", []) as Array
	for i: int in VILLAGE_FARM_SPOTS.size():
		if done_arr.has(i):
			continue
		var plot: Interactable = Interactable.new()
		plot.name = "Ch1AFarmPlot_%d" % i
		plot.position = region_to_parent_pos(&"village", VILLAGE_FARM_SPOTS[i])
		plot.collision_layer = 64
		plot.collision_mask = 0
		plot.prompt_key = "Garap & Siram Ladang [E]"

		var cs: CollisionShape2D = CollisionShape2D.new()
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = 24.0
		cs.shape = sh
		plot.add_child(cs)

		_add_ground_highlight_ring(plot, 13.0, Color(0.54, 0.92, 0.42, 0.92))
		_add_bobbing_beacon(plot, Vector2(0.0, -20.0), Color(0.54, 0.92, 0.42, 0.98))

		var idx: int = i
		plot.interacted.connect(func(_a: Node) -> void: _on_ch1a_farm_plot_interacted(idx, plot))
		parent_node.add_child(plot)
		_farm_nodes.append(plot)


func _update_ch1a_farm_guidance() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.story_stage != 5:
		return
	var done_arr: Array = gs.flags.get("ch1a_farm_done", []) as Array
	for i: int in VILLAGE_FARM_SPOTS.size():
		if not done_arr.has(i):
			_point_waypoint_to_world(
				region_to_parent_pos(&"village", VILLAGE_FARM_SPOTS[i]),
				"Bertani (%d/3)" % done_arr.size(),
				"Garap & siram petak ladang Pak Darto [E]"
			)
			return
	_clear_waypoint()


func _on_ch1a_farm_plot_interacted(idx: int, node: Area2D) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var done_arr: Array = gs.flags.get("ch1a_farm_done", []) as Array
	if done_arr.has(idx):
		return
	_busy = true
	_pose_player("chop", Vector2.DOWN)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"pickup")
	if is_instance_valid(node) and node.get_parent() != null:
		SlashVfx.spawn_water_shroom_vfx(node.get_parent(), node.position, &"step", Vector2.DOWN)
	done_arr.append(idx)
	gs.flags["ch1a_farm_done"] = done_arr
	_farm_nodes.erase(node)
	if is_instance_valid(node):
		node.queue_free()
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.notification_requested.emit("Petak ladang selesai (%d/3)" % done_arr.size())
	_busy = false
	if done_arr.size() >= VILLAGE_FARM_SPOTS.size():
		call_deferred(&"_play_ch1a_day2_farmer_complete")
	else:
		_update_ch1a_farm_guidance()


func _play_ch1a_day2_farmer_complete() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	_clear_waypoint()
	await begin_cutscene()
	await play_narration([
		"Tunggu... pagar kayu di ujung ladang ini patah bersih.",
		"Bukan bekas serudukan babi hutan.",
	], gs.player_name)
	await play_narration([
		"Nah, itu juga yang bikin aku merinding, %s. Semalam kambingku nggak mau berhenti mengembik!" % gs.player_name,
		"Tapi makasih banyak udah bantu ladangku. Hasil panen ini bakal kuserahin ke dapur desa buat makan malam.",
		"Nih, upah kerja kerasmu. Besok pagi coba temui Penjaga Desa & Raka di gerbang selatan—katanya butuh tenaga buat berburu lauk.",
	], "Pak Darto")

	var levels_gained: int = gs.grant_rewards(20, 15)
	gs.add_item(&"potion", 1)
	gs.flags["ch1a_farm_state"] = 2
	gs.flags["ch1a_patrol_state"] = 2
	_spawn_ch1a_mila()
	await _pan_camera_to_world(region_to_parent_pos(&"village", VILLAGE_MILA_POS), 0.65)
	await end_cutscene()

	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"pickup")
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.inventory_changed.emit()
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.notification_requested.emit("Bertani selesai (+15 Emas, +1 Ramuan, +20 EXP)! Mila menunggumu di alun-alun.")
		if levels_gained > 0:
			EventsBus.ref.notification_requested.emit(tr("msg_level_up") % gs.level)
	_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_MILA_POS), "Temui Mila", "Sore hari ke-2 — Mila menunggumu di alun-alun")
	_busy = false


# ==============================================================================
# BAB 1A HARI 3: BERBURU DI PINGGIR HUTAN (JAMUR AIR + FORESHADOWING #3)
# ==============================================================================

func _play_ch1a_day3_hunt_briefing() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	_clear_waypoint()
	if _feature_tooltip != null:
		_feature_tooltip.hide_tooltip()
	await begin_cutscene()
	await play_narration([
		"Pagi, %s! Kata Pak Darto sayur buat makan malam udah beres. Sekarang giliran bahan lauk!" % gs.player_name,
		"Gerombolan Jamur Air lagi ribut di pinggir selatan gerbang. Raka baru aja ngusir separuhnya—sisanya giliran kamu!",
	], "Penjaga Desa")
	await play_narration([
		"Hati-hati—jamur biru itu muncul bergerombol berempat dan nyeruduk gantian. Guling menghindar pas mereka merunduk!",
	], "Pemburu Raka")

	gs.flags["ch1a_hunt_state"] = 1
	gs.flags["ch1a_hunt_left"] = 4
	_spawn_ch1a_day3_hunt_pack()
	await _pan_camera_to_world(region_to_parent_pos(&"village", VILLAGE_HUNT_SPAWN_POS), 0.65)
	await end_cutscene()

	_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_HUNT_SPAWN_POS), "Buru Gerombolan Jamur", "Kalahkan 4 Jamur Air di pinggir selatan desa")
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.notification_requested.emit("Hari ke-3 (Berburu): Kalahkan gerombolan Jamur Air di pinggir selatan desa!")
	_busy = false


func _spawn_ch1a_day3_hunt_pack() -> void:
	if SceneService.ref == null or GameStateStore.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var parent_n: Node = pl.get_parent()
	var alive_cnt: int = 0
	for ch: Node in parent_n.get_children():
		if ch.name.begins_with("Ch1AHuntShroom") and is_instance_valid(ch) and not ch.is_queued_for_deletion():
			alive_cnt += 1
	var need: int = clampi(int(GameStateStore.ref.flags.get("ch1a_hunt_left", 4)), 1, 4)
	if alive_cnt >= need:
		return
	var enemy_ps: PackedScene = ResourceLoader.load(PATH_ENEMY_SCENE) as PackedScene
	var shroom_data: EnemyData = ResourceLoader.load(PATH_ENEMY_SHROOM) as EnemyData
	if enemy_ps == null or shroom_data == null:
		return
	# Spawn seluruh gerombolan 4 Jamur Air (perbaikan bug softlock sebelumnya yang hanya spawn 1 ekor!)
	var offsets: Array[Vector2] = [
		Vector2(-32.0, -8.0),
		Vector2( 28.0, -10.0),
		Vector2(-18.0,  20.0),
		Vector2( 24.0,  18.0),
	]
	var base_pos: Vector2 = region_to_parent_pos(&"village", VILLAGE_HUNT_SPAWN_POS)
	for i: int in range(alive_cnt, need):
		var en: Node2D = enemy_ps.instantiate() as Node2D
		en.name = "Ch1AHuntShroom_%d" % i
		en.position = _find_safe_dry_pos(base_pos, offsets[i % offsets.size()])
		en.set("data", shroom_data)
		parent_n.add_child(en)
		_register_stage_node(en)


func _on_ch1a_day3_hunt_cleared() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await play_narration([
		"Hah... beres. Bahan lauk aman.",
		"...Tunggu. Apa itu di balik semak dekat gerbang?",
	], gs.player_name)
	_spawn_ch1a_day3_clue()
	_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_PATROL_SPOTS[0]), "Periksa Jejak Asing", "Periksa jejak sepatu bot & obor hitam [E]")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Berburu selesai! Periksa benda mencurigakan di pinggir selatan gerbang [E].")
	_busy = false


func _spawn_ch1a_day3_clue() -> void:
	if SceneService.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var parent_n: Node = pl.get_parent()
	if parent_n.get_node_or_null("Ch1ADay3Clue") != null:
		return
	var clue: Interactable = Interactable.new()
	clue.name = "Ch1ADay3Clue"
	clue.position = region_to_parent_pos(&"village", VILLAGE_PATROL_SPOTS[0])
	clue.collision_layer = 64
	clue.collision_mask = 0
	clue.prompt_key = "Periksa Jejak Sepatu Bot & Obor [E]"

	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 24.0
	cs.shape = sh
	clue.add_child(cs)

	_add_ground_highlight_ring(clue, 13.0, Color(1.0, 0.72, 0.34, 0.92))
	_add_bobbing_beacon(clue, Vector2(0.0, -20.0), Color(1.0, 0.72, 0.34, 0.98))
	clue.interacted.connect(func(_a: Node) -> void: _play_ch1a_day3_hunt_debrief(clue))
	parent_n.add_child(clue)
	_register_stage_node(clue)


func _play_ch1a_day3_hunt_debrief(clue_node: Area2D) -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	_clear_waypoint()
	if is_instance_valid(clue_node):
		clue_node.queue_free()
	await begin_cutscene()
	await play_narration([
		"Jejak sepatu bot berat... dan obor ter hitam yang masih bau minyak!",
		"Tebasan di pohon kemarin, pagar ladang Pak Darto... semua nyambung sekarang.",
	], gs.player_name)
	await play_narration([
		"Sepatu bot berat sama obor ter hitam? Sial... ini komplotan luar. Mereka udah di pinggir desa!",
		"Mulai malam ini aku sama Penjaga bakal perketat gerbang. Kamu balik dulu ke alun-alun utara—Tetua Bram mau bicara sama kamu, %s." % gs.player_name,
	], "Pemburu Raka")
	await end_cutscene()

	var levels_gained: int = gs.grant_rewards(30, 20)
	gs.add_item(&"potion", 1)
	gs.flags["ch1a_hunt_state"] = 2
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"pickup")
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.inventory_changed.emit()
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.notification_requested.emit("Berburu selesai (+20 Emas, +1 Ramuan, +30 EXP)! Temui Tetua Bram di alun-alun utara.")
		if levels_gained > 0:
			EventsBus.ref.notification_requested.emit(tr("msg_level_up") % gs.level)
	var bram_pos: Vector2 = _find_npc_world_pos("npc_elder_name", &"village", Vector2(486.0, 145.0))
	_point_waypoint_to_world(bram_pos, "Temui Tetua Bram", "Tetua Bram menunggumu di alun-alun utara")
	_busy = false


func _play_ch1a_day3_bram_welcome() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	_clear_waypoint()
	if _feature_tooltip != null:
		_feature_tooltip.hide_tooltip()
	await begin_cutscene()
	await play_narration([
		"Sore, %s. Pak Darto, Raka, sama Penjaga udah cerita semua soal kerjamu tiga hari ini." % gs.player_name,
		"Menebang kayu, garap ladang, sampai turun berburu di selatan... kamu buktiin lewat tindakan sendiri.",
		"Mulai hari ini, gubuk itu rumahmu. Tinggal saja selama yang kamu mau.",
	], "Tetua Bram")

	gs.flags["ch1a_day3_bram_done"] = true
	_spawn_ch1a_mila()
	await _pan_camera_to_world(region_to_parent_pos(&"village", VILLAGE_MILA_POS), 0.65)
	await play_narration([
		"Oh—si Mila dari tadi gelisah nungguin kamu di alun-alun. Samperin gih.",
		"Langit mulai gelap... jangan kemalaman di luar.",
	], "Tetua Bram")
	await end_cutscene()

	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"heal")
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.notification_requested.emit("Warga mulai menerimamu! Temui Mila di alun-alun desa.")
	_point_waypoint_to_world(region_to_parent_pos(&"village", VILLAGE_MILA_POS), "Temui Mila", "Bagikan kabar baik ke Mila di alun-alun")
	_busy = false


# ==============================================================================
# BAB 1B (STAGE 6 -> 8): SERBUAN MALAM BADAI & KEMATIAN MILA
# ==============================================================================

func _play_ch1b_storm_raid() -> void:
	if _busy or GameStateStore.ref == null or SceneService.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	_clear_waypoint()
	if _feature_tooltip != null:
		_feature_tooltip.hide_tooltip()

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
		"*DUARRR!!* — Hujan badai menghantam atap gubuk.",
		"Tunggu. Itu bukan petir... itu suara teriakan dari gerbang selatan!",
	], "")

	await play_narration([
		"BAKAR LUMBUNGNYA!!",
		"Sikat hasil panen—sandera beberapa warga buat tebusan! Yang ngalangin, TEBAS!!",
	], "Bandit Penjarah")

	await play_narration([
		"KAK %s!! TOLONG—!!" % gs.player_name.to_upper(),
		"Rumah-rumah... kebakar semua—!",
	], "Mila")

	await play_narration([
		"Mila berlari menerobos hujan. Baru satu langkah tanganmu terulur—",
		"*SRING!!*",
		"Bayangan gelap menyambar dari samping. Tubuh kecil Mila ambruk di lumpur.",
	], "")

	await play_narration([
		"Ka... Kak...",
		"Jangan... tinggalin... desa...",
	], "Mila")

	await play_narration([
		"...",
		"Tangan kecilnya lepas begitu saja. Dingin.",
	], "")

	await play_narration([
		"...Cukup.",
		"Kali ini... aku nggak bakal lari lagi.",
	], gs.player_name)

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
				en.set_meta(&"ch1b_raid_slaver", true)
				pl.get_parent().add_child(en)
				_register_stage_node(en)

	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 1B: Kalahkan 2 Bandit Penjarah yang menyerbu Desa Lumina!")
	_busy = false


func _play_ch1b_aftermath() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	gs.set_world_day(gs.world_day + 1)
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
		"Penyerang terakhir tumbang. Sisanya kabur ke Hutan Lumina sambil menyeret beberapa warga yang disandera.",
		"*KLANG...* — Dengan tangan gemetar, kau genggam pedang besi milik penyerang itu.",
	], "")
	await play_narration([
		"Fajar naik... baunya cuma asap sama tanah basah.",
		"Sebelum aku ngejar mereka ke hutan—Mila harus dimakamin dengan layak. Di bawah pohon timur laut.",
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
	_point_waypoint_to_world(spot.position, "Makamkan Mila", "Ikuti panah emas ke pohon rindang timur laut desa")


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
	var desc_line: String = ""
	var quote_line: String = ""
	if gs.story_stage <= 10:
		desc_line = "Bunga liar segar di kaki nisan kayu Mila. Pita merah di pergelanganmu terasa hangat."
		quote_line = "Tunggu sebentar lagi, Mila... aku bakal bawa warga pulang."
	elif gs.story_stage <= 13:
		desc_line = "Kelopak bunga baru di makam Mila. Warga yang ditawan sudah kembali dengan selamat."
		quote_line = "Desa udah aman, Mila. Sekarang giliran aku bongkar siapa dalang penjarahan kristal itu."
	elif gs.story_stage <= 17:
		desc_line = "Angin menggoyang dedaunan di atas nisan. Kau rapikan pita merah di tanganmu."
		quote_line = "Ternyata tanda di tanganku nyimpan rahasia panjang... tapi apa pun jawabannya, Desa Lumina tetap rumahku."
	else:
		desc_line = "Sinar matahari jatuh hangat di atas nisan Mila—persis senyum kecilnya dulu."
		quote_line = "Semua catatan Arsip sudah terbuka, Mila. Jalur timur menungguku... dan janjiku ikut bersama langkahku."
	await play_narration([desc_line], "")
	await play_narration([quote_line], gs.player_name)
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
		"Tanah basah digali dengan tangan sendiri. Nisan kayu sederhana berdiri di bawah pohon yang sunyi.",
		"Pita merah milik Mila kau ikat erat di pergelangan—menutup bekas luka lama dengan janji pelindung.",
	], "")
	await play_narration([
		"Istirahat yang tenang, Mila.",
		"Aku kejar mereka ke Hutan Lumina... dan bawa pulang semua warga.",
	], gs.player_name)
	await end_cutscene()

	gs.flags["mila_buried"] = true
	gs.flags["ch1d_tracks_found"] = []
	_clear_waypoint()
	gs.set_story_stage(9)
	if is_instance_valid(spot):
		spot.queue_free()
	_spawn_permanent_mila_grave()
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"heal")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 1D dimulai! Masuk ke Hutan Lumina di selatan untuk melacak jejak Bandit Penjarah.")
	_busy = false


# ==============================================================================
# BAB 1D (STAGE 9 -> 12): PELACAKAN HUTAN -> MARKAS KAPTEN BANDIT -> KONTRAK UPETI
# ==============================================================================

func _play_ch1d_raka_briefing() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await play_narration([
		"Bram nyuruh aku nahan kamu, %s. Baru tiga hari di desa, ngejar komplotan bersenjata sendirian... itu gila." % gs.player_name,
		"Tapi aku lihat kamu nggak lari semalam. Dan aku lihat pita merah di tanganmu itu.",
		"...Percuma nahan kamu.",
		"Tanah masih becek—jejak roda gerobak sama sobekan kain warga kelihatan jelas. Ikuti ke barat, masuk Hutan Dalam.",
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
				"Alur roda gerobak dalam banget—masih baru dari semalam.",
				"Belok ke barat daya... langsung ke Hutan Dalam.",
			],
		},
		{
			"name": "SlaverTrackCloth",
			"prompt": "Periksa Sobekan Kain Warga [E]",
			"color": Color(0.84, 0.78, 0.62, 0.96),
			"lines": [
				"Sobekan baju warga nyangkut di duri semak.",
				"Ada obor padam di bawahnya. Benar—mereka diseret masuk Hutan Dalam!",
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
	_point_next_ch1d_track()


func _point_next_ch1d_track() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.story_stage != 9:
		return
	var found: Array = gs.flags.get("ch1d_tracks_found", []) as Array
	for i: int in FOREST_TRACK_SPOTS.size():
		if not found.has(i):
			var target_wp: Vector2 = region_to_parent_pos(&"forest", FOREST_TRACK_SPOTS[i])
			var rem_lbl: String = "Periksa jejak pemburu di Hutan Lumina (%d/2)" % found.size()
			_point_waypoint_to_world(target_wp, "Lacak Jejak Pemburu", rem_lbl)
			return
	_clear_waypoint()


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
		_clear_waypoint()
		gs.set_story_stage(10)
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Jejak mengarah ke Hutan Dalam (barat)! Serbu markas Kapten Bandit.")
	else:
		_point_next_ch1d_track()


func _play_ch1d_sambo_hint() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await play_narration([
		"Ngejar gerombolan penyandera? Markas Kapten Bandit ada di lembah barat daya.",
		"Awas—badannya gede, ayunannya berat. Jaga staminamu.",
		"Di utara juga ada Reruntuhan Aurel, tapi utamakan warga dulu!",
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
		"Cih... bocah pengelana!",
		"Pikir aku tumbang terus pesanan mereka berhenti?! Orang-orang di luar rimba selalu minta serpihan kristal lebih banyak...!",
	], "Kapten Bandit")
	await play_narration([
		"*BRUK!* — Sang kapten roboh. Dari arah tenda utama, suara teriakan warga memanggil!",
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
		"*KLEK!* — Gembok tenda terbuka. Warga desa yang disandera menangis lega lalu bergegas pulang lewat jalur aman.",
		"Di meja tenda: Surat Kontrak Upeti bersegel lilin. Pesanan jarahan... dan penambangan paksa serpihan kristal dari tambang tua.",
		"Begitu jarimu menyentuh serpihan kristal di sebelahnya—",
		"*ZING!* — Cahaya biru pucat berkedip tajam dari balik pita merah di tanganmu, lalu padam.",
	], "")
	await play_narration([
		"...Apa barusan?! Tanganku... nyala?",
		"Tetua Bram harus lihat surat ini.",
	], gs.player_name)
	await end_cutscene()

	gs.flags["ch1d_contract_found"] = true
	gs.flags["ch1d_villagers_freed"] = true
	gs.add_item(&"shard", 1)
	var got_vest: bool = false
	if not gs.owned_armors.has(&"leather_vest"):
		gs.add_item(&"leather_vest", 1)
		got_vest = true
	var lv_ch1d: int = gs.grant_rewards(70, 60)
	gs.set_story_stage(11)
	if is_instance_valid(spot):
		spot.queue_free()
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		var ch1d_msg: String = "Warga bebas%s & Kontrak Upeti ditemukan! Kembali ke Desa Lumina menemui Tetua Bram." % (" (+Rompi Kulit)" if got_vest else "")
		EventsBus.ref.notification_requested.emit(ch1d_msg)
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
		"Semua warga sudah pulang selamat, %s." % gs.player_name,
		"Kemarin aku meragukanmu... aku salah besar. Mulai hari ini, seluruh Desa Lumina percaya penuh padamu.",
	], "Tetua Bram")
	await play_narration([
		"Ada hal lain, Tetua. Surat Kontrak Upeti ini—mereka dibayar buat njarah serpihan kristal.",
		"Dan pas aku sentuh serpihannya... tanda di pergelanganku panas. Berkedip terang.",
	], gs.player_name)
	await play_narration([
		"Wajah Tetua Bram mendadak pucat pasi.",
	], "")
	await play_narration([
		"Penjarahan kristal... jadi itu sebabnya cahaya desa makin redup. Gua Batu dan Rawa Senja juga makin kacau.",
		"Aku nggak akan memaksamu lagi, %s. Tapi kalau kau mau cari tahu dalangnya—dan arti tanda di tanganmu—jalur mereka ke timur, lewat Padang Angin menuju Gua Batu." % gs.player_name,
		"Apa pun yang kau hadapi, Desa Lumina ada di belakangmu.",
	], "Tetua Bram")
	await end_cutscene()

	gs.add_item(&"hi_potion", 2)
	gs.set_story_stage(12)
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 2 dimulai (+2 Ramuan Besar)! Pergi ke Gua Batu (timur Padang Angin) dan periksa urat kristal.")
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
	_point_waypoint_to_world(stele.position, "Prasasti Tambang Tua", "Baca prasasti bercahaya di ruang Golem Purba")


func _on_ch2_cave_stele_read(stele: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 12:
		return
	_busy = true
	await play_narration([
		"\"Urat kristal adalah paku segel Penjaga Cahaya. Bila dicongkel... yang tertidur di bawah akar akan menggema.\"",
		"Bekas pahatan baru di dinding gua—ada yang serakah menambang segel ini sampai sang golem mengamuk.",
		"Tanda di tanganku kembali panas. Berikutnya... Rawa Senja di tenggara.",
	], gs.player_name)

	gs.flags["ch2_cave_stele_read"] = true
	var lv_ch2a: int = gs.grant_rewards(90, 80)
	var got_mail: bool = false
	if not gs.owned_armors.has(&"iron_chainmail"):
		gs.add_item(&"iron_chainmail", 1)
		got_mail = true
	_clear_waypoint()
	gs.set_story_stage(13)
	if is_instance_valid(stele):
		stele.queue_free()
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"chest")
	if EventsBus.ref != null:
		var ch2a_msg: String = "Prasasti terbaca! (+90 EXP, +80 Emas%s). Menuju Rawa Senja di tenggara untuk menemui Pertapa Sura & Morgath." % (", +Zirah Rantai Besi" if got_mail else "")
		EventsBus.ref.notification_requested.emit(ch2a_msg)
		if lv_ch2a > 0:
			EventsBus.ref.notification_requested.emit(tr("msg_level_up") % gs.level)
	_busy = false


func _play_ch2_sura_intro() -> void:
	if _busy or GameStateStore.ref == null:
		return
	_busy = true
	var gs: GameStateStore = GameStateStore.ref
	await play_narration([
		"Debu kristal Gua Batu menempel di langkahmu, %s." % gs.player_name,
		"Kabut beracun di selatan itu ulah Morgath—bekas murid buangan Akademi Cahaya. Dia terobsesi pada bisikan dari bawah rawa.",
		"Hentikan dia, sebelum racunnya membunuh seluruh hilir Sungai Senja!",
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
		"Mustahil... cahaya di tanganmu itu—?!",
		"Kalian tak mengerti! Dia di bawah akar menjanjikan cahaya abadi! Suaranya memanggil dari tiap kristal yang retak... sampai ke puncak es utara!!",
	], "Morgath")
	await play_narration([
		"Kabut racun terurai. Mata Pertapa Sura terbelalak menatap pendar cahaya di tanganmu.",
		"Tanda itu... tak mungkin salah. Enam belas tahun lalu aku melihatnya pada seorang Penjaga Cahaya—Selene.",
		"Jika bisikan itu menjalar ke utara, naga purba Puncak Beku pasti terusik. Cepat ke Puncak Beku lewat Padang Angin, %s!" % gs.player_name,
	], "Pertapa Sura")
	await end_cutscene()

	gs.flags["ch2_morgath_resolved"] = true
	gs.flags["ch2_sura_met"] = true
	var lv_ch2b: int = gs.grant_rewards(120, 100)
	gs.add_item(&"hi_potion", 2)
	gs.set_story_stage(14)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("Bab 3 dimulai! (+120 EXP, +100 Emas, +2 Ramuan Besar). Daki Puncak Beku di utara Padang Angin dan temui Penjaga Nila.")
		if lv_ch2b > 0:
			EventsBus.ref.notification_requested.emit(tr("msg_level_up") % gs.level)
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
		"Angin Puncak Beku menggila, %s! Naga Es Kryos terbangun dari tidur panjangnya!" % gs.player_name,
		"Anehnya dia tak menyerang desa—dia meraung seperti kesakitan oleh sesuatu di bawah es.",
		"Tenangkan Kryos di puncak, lalu cek relief kuno di dekat sarangnya!",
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
		"*WUUUSH...* — Kryos mengembuskan napas es terakhir lalu menunduk. Mata ungunya kembali biru tenang.",
		"\"...Bisikan dari bawah akar membangunkanku... Kau membawa cahaya sang Penjaga yang dulu menenangkanku...\"",
		"Badai salju mereda, menyingkap Relief Obor Kuno di dinding batu puncak.",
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
	_point_waypoint_to_world(stele.position, "Relief Obor Kuno", "Periksa pahatan relief di puncak salju")


func _on_ch3_snow_relief_read(stele: Node) -> void:
	if _busy or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 14:
		return
	_busy = true
	await play_narration([
		"Relief wanita berjubah di samping paku kristal... dan di telapak tangannya—lambang yang PERSIS sama dengan tanganku!",
		"Golem Purba, Morgath, Kryos... semua cuma korban dari satu bisikan di bawah akar.",
		"Pedang nggak akan menjawab ini. Aku harus ke Kuil Penjaga Cahaya di Danau Cermin—cari tahu apa yang terjadi 16 tahun lalu.",
	], gs.player_name)

	gs.flags["ch3_snow_relief_read"] = true
	gs.flags["ch3_nila_met"] = true
	_clear_waypoint()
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
		"*DENGUNG!!* — Altar kristal berdenyut kuat. Pita merah Mila sedikit melonggar—lambang cahaya di pergelanganmu berpendar terang!",
	], "")
	await play_narration([
		"Demi Cahaya Lumina...!",
		"Itu Segel Pewaris Ordo Penjaga Cahaya! Tak bisa dipalsukan—kunci untuk menguatkan atau membuka paku segel.",
		"Pemilik terakhirnya adalah Selene, enam belas tahun lalu. Temui Nenek Ratih di tepi danau... lalu bicaralah dengan Tetua Bram!",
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
		"Enam belas tahun lalu? Mana mungkin aku lupa malam itu, %s..." % gs.player_name,
		"Langit Desa Lumina terang biru-emas seperti siang. Danau Cermin bergetar tanpa angin—Selene menahan sesuatu di bawah pohon besar desa.",
		"Paginya dia lenyap. Hanya Tetua Bram yang bicara lama dengannya malam itu.",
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
		"Wajahmu tegang sekali, %s... ada apa?" % gs.player_name,
		"*TAK!* — Tongkat kayu Tetua Bram bergetar hebat begitu melihat lambang cahaya di balik pita merahmu.",
		"Tidak... tidak mungkin. Tanda itu tertutup bekas luka bakar waktu kau datang...!",
	], "Tetua Bram")

	var choice_id: String = await prompt_story_choice("Bagaimana sikapmu menghadapi Tetua Bram?", [
		{"id": "confront", "label": "Desak langsung: Kenapa kamu menyembunyikan kisah Selene & segel ini?"},
		{"id": "gentle", "label": "Tanya tenang: Aku tidak menyalahkanmu, tapi aku berhak tahu kebenarannya."},
	])
	gs.flags["ch4_bram_choice"] = choice_id

	if choice_id == "confront":
		await play_narration([
			"...Kau benar, %s. Maafkan orang tua pengecut ini." % gs.player_name,
			"Aku bersumpah pada Selene—jangan sampai makhluk di bawah akar tahu. Kupikir makin sedikit yang tahu, desa akan tetap aman.",
		], "Tetua Bram")
	else:
		await play_narration([
			"Terima kasih masih mau bicara tenang padaku, %s..." % gs.player_name,
			"Beban ini terlalu lama kutanggung sendiri. Kau bukan orang asing lagi—kau berhak tahu semuanya.",
		], "Tetua Bram")

	await play_narration([
		"Enam belas tahun lalu segel desa melemah. Selene—Penjaga Cahaya terakhir... ibumu—menyegel ulang 'Yang Tertidur di Bawah Akar', lalu menghilang.",
		"Ia menitipkan bayinya agar dijauhkan dari desa. Tapi jalur selatan kacau, rombongan itu hilang... Aku tak pernah menyangka anak yang hanyut dari Sungai Senja adalah dirimu.",
		"Dulu aku mengajar di Akademi Cahaya, Kota Lumina—tempat aku mengusir Morgath.",
		"Susuri Jalan Raya Lama ke utara, temui Arsiparis di Arsip Akademi. Jejak terakhir Selene tersimpan di sana.",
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
		"Selamat datang di Gerbang Kota Lumina, %s! Dari Desa Lumina?" % gs.player_name,
		"Kami lagi sibuk memburu penyelundup kristal di Jalan Raya. Kalau cari Arsip Akademi, lurus ke utara lewat Distrik Pasar!",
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
	var bram_choice: String = str(gs.flags.get("ch4_bram_choice", ""))
	var choice_react: String = (
		"Bram mengirim pesan soal betapa tegas kau mendesaknya. Kejujuran keras memang perlu—mari kubuka tiga gulungan tersegel ini."
		if bram_choice == "confront"
		else "Bram menitip salam hormat atas kesabaranmu mendengarkannya. Sebagai balasan kepercayaan itu—mari kubuka tiga gulungan tersegel ini."
	)
	await begin_cutscene()
	await play_narration([
		"Utusan Tetua Bram... dan tanda Penjaga Cahaya itu nyata.",
		choice_react,
		"Gulungan pertama: seribu tahun lalu Kerajaan Aurel tumbang dalam Perang Akar. Ordo menanam kristal Lumina sebagai paku segel di seluruh benua.",
		"Gulungan kedua: serpihan kristal tambang timur kini dijual Serikat Dagang hingga ke luar benua. Tiap serpihan yang dicabut... melemahkan seluruh segel.",
		"Gulungan ketiga: Morgath cuma terpancing bisikan dari segel yang retak. Dan jejak terakhir Selene? Mengarah ke jalur tambang timur—memutus rantai penjarahan itu.",
		"Semua salinan sudah kumasukkan ke jurnalmu, %s. Bersiaplah... babak baru Benua Lumina dimulai dari timur." % gs.player_name,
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
		var mc_skin: String = gs.get_player_rig_skin()
		return {
			"sheet": GameStateStore.get_hero_sheet_for_skin(mc_skin),
			"rect": PixelKitRig.get_skin_portrait_rect(mc_skin),
		}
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
		_hud_was_visible = true if _prolog_running else hud.visible
		hud.visible = false
	var tc: Control = get_tree().root.find_child("TouchControls", true, false) as Control
	if tc != null:
		var touch_en: bool = GameStateStore.ref != null and GameStateStore.ref.is_touch_enabled()
		_touch_was_visible = touch_en if _prolog_running else tc.visible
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
		if is_inside_tree():
			var tc_h: Control = get_tree().root.find_child("TouchControls", true, false) as Control
			if tc_h != null:
				tc_h.visible = GameStateStore.ref != null and GameStateStore.ref.is_touch_enabled()
				if tc_h is TouchControls:
					(tc_h as TouchControls)._refresh_button_states()
					(tc_h as TouchControls)._update_process_state()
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
			if tc is TouchControls:
				if tc.visible:
					(tc as TouchControls)._refresh_button_states()
				(tc as TouchControls)._update_process_state()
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


func _pan_camera_to_world(target_world_pos: Vector2, duration: float) -> void:
	if headless_fast_mode or not is_inside_tree() or SceneService.ref == null:
		return
	var pl: Player = SceneService.ref.get_current_player() as Player
	if pl == null or not is_instance_valid(pl):
		return
	await _pan_camera(target_world_pos - pl.global_position, duration)


func _find_npc_world_pos(npc_key: String, fallback_region: StringName, fallback_local: Vector2) -> Vector2:
	if is_inside_tree():
		for n: Node in get_tree().get_nodes_in_group(&"npcs"):
			if n is Node2D and str(n.get("npc_name_key")) == npc_key:
				return (n as Node2D).global_position
	return region_to_parent_pos(fallback_region, fallback_local)


func _point_waypoint_to_world(world_pos: Vector2, title_text: String, body_text: String) -> void:
	_waypoint_pos = world_pos
	_has_waypoint = true
	if _feature_tooltip != null and not headless_fast_mode:
		_feature_tooltip.show_action(title_text, body_text, [])


func _clear_house_highlight() -> void:
	if _house_highlight_node != null and is_instance_valid(_house_highlight_node):
		_house_highlight_node.queue_free()
	_house_highlight_node = null


func _show_house_highlight(local_pos: Vector2, tag_text: String) -> void:
	_clear_house_highlight()
	if SceneService.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var holder: Node2D = Node2D.new()
	holder.name = "Ch1AHouseHighlight"
	holder.position = region_to_parent_pos(&"village", local_pos)
	holder.z_index = 36

	# 4 siku sudut piksel emas tegas membingkai seluruh rumah HouseArka Full Arch (-148..148, -278..6)
	var corners: Array[Array] = [
		[Vector2(-148.0, -278.0), Vector2(1.0, 1.0)],
		[Vector2(148.0, -278.0), Vector2(-1.0, 1.0)],
		[Vector2(-148.0, 6.0), Vector2(1.0, -1.0)],
		[Vector2(148.0, 6.0), Vector2(-1.0, -1.0)],
	]
	for item: Array in corners:
		var cp: Vector2 = item[0] as Vector2
		var dir: Vector2 = item[1] as Vector2
		var dx: float = dir.x
		var dy: float = dir.y
		var out_poly: Polygon2D = Polygon2D.new()
		out_poly.color = Color(0.20, 0.10, 0.05, 0.96)
		out_poly.polygon = PackedVector2Array([
			cp + Vector2(-dx, -dy),
			cp + Vector2(dx * 17.0, -dy),
			cp + Vector2(dx * 17.0, dy * 4.0),
			cp + Vector2(dx * 4.0, dy * 4.0),
			cp + Vector2(dx * 4.0, dy * 17.0),
			cp + Vector2(-dx, dy * 17.0),
		])
		holder.add_child(out_poly)
		var in_poly: Polygon2D = Polygon2D.new()
		in_poly.color = Color(1.0, 0.90, 0.42, 0.98)
		in_poly.polygon = PackedVector2Array([
			cp,
			cp + Vector2(dx * 16.0, 0.0),
			cp + Vector2(dx * 16.0, dy * 3.0),
			cp + Vector2(dx * 3.0, dy * 3.0),
			cp + Vector2(dx * 3.0, dy * 16.0),
			cp + Vector2(0.0, dy * 16.0),
		])
		holder.add_child(in_poly)

	_add_bobbing_beacon(holder, Vector2(0.0, -149.0), Color(1.0, 0.90, 0.42, 1.0))

	# Label papan kecil tajam (ukuran 10 native lumina_pixel.fnt) dengan jarak lega di atas panah atap
	var tag_bg: PanelContainer = _make_highlight_tag_panel(tag_text, 92.0)
	tag_bg.position = Vector2(-46.0, -182.0)
	holder.add_child(tag_bg)

	pl.get_parent().add_child(holder)
	_house_highlight_node = holder
	if not headless_fast_mode:
		var tw: Tween = holder.create_tween().set_loops()
		tw.tween_property(holder, "modulate:a", 0.72, 0.48).set_trans(Tween.TRANS_SINE)
		tw.tween_property(holder, "modulate:a", 1.0, 0.48).set_trans(Tween.TRANS_SINE)


func _show_spot_highlight(local_pos: Vector2, tag_text: String) -> void:
	_clear_house_highlight()
	if SceneService.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var holder: Node2D = Node2D.new()
	holder.name = "Ch1ASpotHighlight"
	holder.position = region_to_parent_pos(&"village", local_pos)
	holder.z_index = 36

	# 4 siku sudut emas kecil membingkai ikat kayu bakar (-16..16, -15..6)
	var corners: Array[Array] = [
		[Vector2(-16.0, -15.0), Vector2(1.0, 1.0)],
		[Vector2(16.0, -15.0), Vector2(-1.0, 1.0)],
		[Vector2(-16.0, 6.0), Vector2(1.0, -1.0)],
		[Vector2(16.0, 6.0), Vector2(-1.0, -1.0)],
	]
	for item: Array in corners:
		var cp: Vector2 = item[0] as Vector2
		var dir: Vector2 = item[1] as Vector2
		var dx: float = dir.x
		var dy: float = dir.y
		var out_poly: Polygon2D = Polygon2D.new()
		out_poly.color = Color(0.20, 0.10, 0.05, 0.96)
		out_poly.polygon = PackedVector2Array([
			cp + Vector2(-dx, -dy),
			cp + Vector2(dx * 7.0, -dy),
			cp + Vector2(dx * 7.0, dy * 3.0),
			cp + Vector2(dx * 3.0, dy * 3.0),
			cp + Vector2(dx * 3.0, dy * 7.0),
			cp + Vector2(-dx, dy * 7.0),
		])
		holder.add_child(out_poly)
		var in_poly: Polygon2D = Polygon2D.new()
		in_poly.color = Color(1.0, 0.90, 0.42, 0.98)
		in_poly.polygon = PackedVector2Array([
			cp,
			cp + Vector2(dx * 6.0, 0.0),
			cp + Vector2(dx * 6.0, dy * 2.0),
			cp + Vector2(dx * 2.0, dy * 2.0),
			cp + Vector2(dx * 2.0, dy * 6.0),
			cp + Vector2(0.0, dy * 6.0),
		])
		holder.add_child(in_poly)

	var tag_bg: PanelContainer = _make_highlight_tag_panel(tag_text, 108.0)
	tag_bg.position = Vector2(-54.0, -50.0)
	holder.add_child(tag_bg)

	pl.get_parent().add_child(holder)
	_house_highlight_node = holder
	if not headless_fast_mode:
		var tw: Tween = holder.create_tween().set_loops()
		tw.tween_property(holder, "modulate:a", 0.76, 0.48).set_trans(Tween.TRANS_SINE)
		tw.tween_property(holder, "modulate:a", 1.0, 0.48).set_trans(Tween.TRANS_SINE)


func _make_highlight_tag_panel(tag_text: String, min_width: float) -> PanelContainer:
	var tag_bg: PanelContainer = PanelContainer.new()
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.08, 0.06, 0.94)
	sb.border_color = Color(0.96, 0.82, 0.40, 1.0)
	sb.set_border_width_all(1)
	sb.content_margin_left = 6.0
	sb.content_margin_right = 6.0
	sb.content_margin_top = 2.0
	sb.content_margin_bottom = 2.0
	tag_bg.add_theme_stylebox_override(&"panel", sb)
	var lbl: Label = Label.new()
	lbl.text = tag_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override(&"font_size", 10)
	lbl.add_theme_color_override(&"font_color", Color(1.0, 0.94, 0.72, 1.0))
	lbl.add_theme_color_override(&"font_shadow_color", Color(0.08, 0.04, 0.02, 1.0))
	lbl.add_theme_constant_override(&"shadow_offset_x", 1)
	lbl.add_theme_constant_override(&"shadow_offset_y", 1)
	tag_bg.add_child(lbl)
	tag_bg.custom_minimum_size = Vector2(min_width, 0.0)
	return tag_bg


func _add_ground_highlight_ring(parent: Node2D, radius: float, col: Color) -> void:
	# Cincin oktagon piksel emas tegas di bawah ikat kayu agar mencolok di rumput maupun jalan tanah (0 draw_circle!)
	var pts_out: PackedVector2Array = PackedVector2Array()
	var pts_in: PackedVector2Array = PackedVector2Array()
	for i: int in 8:
		var ang: float = (float(i) / 8.0) * TAU + PI * 0.125
		var rx: float = cos(ang) * radius
		var ry: float = sin(ang) * radius * 0.56
		pts_out.append(Vector2(roundf(rx), roundf(ry)))
		pts_in.append(Vector2(roundf(rx * 0.72), roundf(ry * 0.72)))
	var holder: Node2D = Node2D.new()
	holder.name = "GroundGlow"
	holder.z_index = -1
	parent.add_child(holder)
	var outer: Polygon2D = Polygon2D.new()
	outer.color = Color(col.r, col.g, col.b, 0.34)
	outer.polygon = pts_out
	holder.add_child(outer)
	var inner: Polygon2D = Polygon2D.new()
	inner.color = Color(1.0, 0.96, 0.72, 0.44)
	inner.polygon = pts_in
	holder.add_child(inner)
	var rim_dark: Line2D = Line2D.new()
	rim_dark.points = pts_out
	rim_dark.closed = true
	rim_dark.width = 2.0
	rim_dark.default_color = Color(0.22, 0.12, 0.06, 0.75)
	holder.add_child(rim_dark)
	var rim_gold: Line2D = Line2D.new()
	rim_gold.points = pts_out
	rim_gold.closed = true
	rim_gold.width = 1.0
	rim_gold.default_color = Color(1.0, 0.92, 0.46, 0.96)
	holder.add_child(rim_gold)
	if not headless_fast_mode:
		var tw: Tween = holder.create_tween().set_loops()
		tw.tween_property(holder, "scale", Vector2(1.10, 1.10), 0.55).set_trans(Tween.TRANS_SINE)
		tw.tween_property(holder, "scale", Vector2(0.95, 0.95), 0.55).set_trans(Tween.TRANS_SINE)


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


func _ensure_logging_textures() -> void:
	if _tex_chop_block == null:
		_tex_chop_block = _make_pixel_tex([
			"........ooo.....",
			".......oaaao....",
			".......oabao....",
			"........ooho....",
			".........oho....",
			"...oooooooohoo..",
			"..oeccccceoo....",
			".ooccccccco.....",
			".oodmmmmddo.....",
			".oodmmmmddo.....",
			".oodmddmddo.....",
			".oodmddmddo.....",
			"..oodddddo......",
			"...oooooo.......",
		], {
			".": Color(0, 0, 0, 0),
			"o": Color(0.180, 0.118, 0.133, 1.0),
			"d": Color(0.38, 0.21, 0.11, 1.0),
			"m": Color(0.56, 0.34, 0.17, 1.0),
			"h": Color(0.74, 0.49, 0.26, 1.0),
			"e": Color(0.84, 0.69, 0.44, 1.0),
			"c": Color(0.95, 0.86, 0.64, 1.0),
			"a": Color(0.84, 0.89, 0.93, 1.0),
			"b": Color(0.55, 0.62, 0.68, 1.0),
		})
	if _tex_log_cart.is_empty():
		var pal: Dictionary = {
			".": Color(0, 0, 0, 0),
			"o": Color(0.180, 0.118, 0.133, 1.0),
			"d": Color(0.38, 0.21, 0.11, 1.0),
			"m": Color(0.56, 0.34, 0.17, 1.0),
			"h": Color(0.74, 0.49, 0.26, 1.0),
			"e": Color(0.84, 0.69, 0.44, 1.0),
			"c": Color(0.95, 0.86, 0.64, 1.0),
			"r": Color(0.94, 0.84, 0.48, 1.0),
			"i": Color(0.42, 0.46, 0.52, 1.0),
		}
		# Tier 0: gerobak kayu kosong
		_tex_log_cart.append(_make_pixel_tex([
			"............................",
			"............................",
			"............................",
			"............................",
			"............................",
			"....oooooooooooooooooo......",
			"...ohhhhhhhhhhhhhhhhhho.....",
			"..oommmmmmmmmmmmmmmmmmoooo..",
			"..oomddddddddddddddddmo..o..",
			"..oomhhhhhhhhhhhhhhhhmooo...",
			"..oommmmmmmmmmmmmmmmmmo.....",
			"..ooooooooooooooooooooo.....",
			".....oooiio....oooiio.......",
			"....ooddiddo..ooddiddo......",
			"....odiiiido..odiiiido......",
			"....ooddiddo..ooddiddo......",
			".....oooooo....oooooo.......",
			"............................",
		], pal))
		# Tier 1: gerobak setengah penuh log
		_tex_log_cart.append(_make_pixel_tex([
			"............................",
			"............................",
			"............................",
			".....oooooooooooooo.........",
			"....oechhhhhhhhhhhho........",
			"...oecmmmmmmmmmmmmmdo.......",
			"...ohhhhhhhhhhhhhhhhhho.....",
			"..oommmmmmmmmmmmmmmmmmoooo..",
			"..oomddddddddddddddddmo..o..",
			"..oomhhhhhhhhhhhhhhhhmooo...",
			"..oommmmmmmmmmmmmmmmmmo.....",
			"..ooooooooooooooooooooo.....",
			".....oooiio....oooiio.......",
			"....ooddiddo..ooddiddo......",
			"....odiiiido..odiiiido......",
			"....ooddiddo..ooddiddo......",
			".....oooooo....oooooo.......",
			"............................",
		], pal))
		# Tier 2: gerobak penuh log diikat tali rami
		_tex_log_cart.append(_make_pixel_tex([
			".......oooooooooo...........",
			"......oechhrhhhhoo..........",
			".....oecmmrmmmmmmdo.........",
			"....oohhhhrhhhhhhhoo........",
			"...oecmmmmrmmmmmmmmho.......",
			"...oecddddrdddddddddo.......",
			"...ohhhhhhrhhhhhhhhhhho.....",
			"..oommmmmmmmmmmmmmmmmmoooo..",
			"..oomddddddddddddddddmo..o..",
			"..oomhhhhhhhhhhhhhhhhmooo...",
			"..oommmmmmmmmmmmmmmmmmo.....",
			"..ooooooooooooooooooooo.....",
			".....oooiio....oooiio.......",
			"....ooddiddo..ooddiddo......",
			"....odiiiido..odiiiido......",
			"....ooddiddo..ooddiddo......",
			".....oooooo....oooooo.......",
			"............................",
		], pal))


func _make_firewood_bundle_texture() -> Texture2D:
	return _make_pixel_tex([
		".....oooooooooo.....",
		"....oohhhhrthhhoo...",
		"...oeeohhmtrmhhhoo..",
		"..oeccomddtrddmmmoo.",
		"..oecooddotsoddddoo.",
		".oeeoohhhmrtmhhhmmo.",
		"oeccomhhhmtrmhhhmmoo",
		"oeccomddmmtrmddmmmoo",
		"ooecoodddotsodddmmoo",
		"..oeeoohmmrtmmhhmdo.",
		"..oeccomddtrddmddoo.",
		"...oooodddsrddddoo..",
		".....oooooooooooo...",
	], {
		".": Color(0, 0, 0, 0),
		"o": Color(0.180, 0.118, 0.133, 1.0),
		"d": Color(0.38, 0.21, 0.11, 1.0),
		"m": Color(0.56, 0.34, 0.17, 1.0),
		"h": Color(0.74, 0.49, 0.26, 1.0),
		"e": Color(0.84, 0.69, 0.44, 1.0),
		"c": Color(0.95, 0.86, 0.64, 1.0),
		"r": Color(0.98, 0.90, 0.56, 1.0),
		"t": Color(0.86, 0.72, 0.36, 1.0),
		"s": Color(0.62, 0.46, 0.22, 1.0),
	})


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


func _make_water_sparkle_texture() -> Texture2D:
	return _make_pixel_tex([
		"......w.......",
		".....lwl......",
		"..b..lwl...w..",
		".bllbbwbb.lwl.",
		"..blllwwlllb..",
		"....bllllb....",
		"....w....b....",
		"...lwl........",
		"....w.........",
	], {
		".": Color(0, 0, 0, 0),
		"b": Color(0.32, 0.74, 0.92, 0.75),
		"l": Color(0.68, 0.94, 1.0, 0.90),
		"w": Color(0.96, 0.99, 1.0, 0.98),
	})


func _make_spring_texture() -> Texture2D:
	return _make_pixel_tex([
		".........w..........",
		"....bb..lwl..bb.....",
		"..bbllbblwlbllbb....",
		".bllwwllllllwwllb...",
		"bllbbbbwwwwbbbbllb..",
		".bllwwllllllwwllb...",
		"..bbllbbbbbbllbb....",
		"....bbbb..bbbb......",
		"........lwl.........",
		".........w..........",
	], {
		".": Color(0, 0, 0, 0),
		"b": Color(0.28, 0.72, 0.90, 0.68),
		"l": Color(0.62, 0.92, 1.0, 0.88),
		"w": Color(0.95, 0.99, 1.0, 0.98),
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


func _make_patrol_boot_texture() -> Texture2D:
	return _make_pixel_tex([
		"...ooooo........",
		"..odddddo.......",
		"..odmdddo.......",
		"..odddddo..oooo.",
		"...ooooo..oddddo",
		"...odddo..odmmdo",
		"....ooo...oddddo",
		"...........oooo.",
	], {
		".": Color(0, 0, 0, 0),
		"o": Color(0.16, 0.10, 0.06, 1.0),
		"d": Color(0.32, 0.20, 0.12, 1.0),
		"m": Color(0.46, 0.31, 0.19, 1.0),
	})


func _make_patrol_torch_texture() -> Texture2D:
	return _make_pixel_tex([
		".........oooo...",
		"........occcco..",
		".......ocrrcco..",
		"......oocccco...",
		"....oowwwooo....",
		"..oowwmwwo......",
		".owwmwwo........",
		"..oooo..........",
	], {
		".": Color(0, 0, 0, 0),
		"o": Color(0.16, 0.10, 0.08, 1.0),
		"w": Color(0.48, 0.30, 0.16, 1.0),
		"m": Color(0.64, 0.44, 0.24, 1.0),
		"c": Color(0.24, 0.20, 0.22, 1.0),
		"r": Color(0.84, 0.34, 0.14, 1.0),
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
		[Vector2(-8.0, 26.0), TEX_ROCK_SMALL],
		[Vector2(34.0, -6.0), TEX_ROCK_RIVER],
		[Vector2(-36.0, 24.0), TEX_ROCK_RIVER],
	]
	for item: Array in rocks:
		var spr: Sprite2D = Sprite2D.new()
		spr.position = _find_safe_dry_pos(pl.position, item[0] as Vector2)
		spr.texture = item[1] as Texture2D
		parent_node.add_child(spr)
		_prolog_nodes.append(spr)

	# Kayu hanyut naratif di tepian bangun Prolog (mendukung kisah "terdampar terbawa arus")
	var drift: Sprite2D = Sprite2D.new()
	drift.name = "PrologDriftwood"
	drift.position = _find_safe_dry_pos(pl.position, Vector2(-16.0, -14.0))
	drift.texture = _make_branch_texture()
	drift.rotation = -0.35
	parent_node.add_child(drift)
	_prolog_nodes.append(drift)

	var ambush_bush: Sprite2D = Sprite2D.new()
	ambush_bush.name = "PrologAmbushBush"
	ambush_bush.position = _find_safe_dry_pos(pl.position, Vector2(54.0, 44.0))
	ambush_bush.texture = TEX_BUSH_GREEN
	parent_node.add_child(ambush_bush)
	_prolog_nodes.append(ambush_bush)

	var deco_bush: Sprite2D = Sprite2D.new()
	deco_bush.position = pl.position + Vector2(50.0, 38.0)
	deco_bush.texture = TEX_BUSH_GREEN
	parent_node.add_child(deco_bush)
	_prolog_nodes.append(deco_bush)


func _spawn_inn_counter_affordance() -> void:
	if SceneService.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var parent_n: Node = pl.get_parent()
	if parent_n.get_node_or_null("InnCounterMarker") != null:
		return
	var marker: Node2D = Node2D.new()
	marker.name = "InnCounterMarker"
	marker.position = INN_BU_RINA_POS + Vector2(0.0, 26.0)
	_add_ground_highlight_ring(marker, 12.0, Color(1.0, 0.86, 0.42, 0.92))
	_add_bobbing_beacon(marker, Vector2(0.0, -24.0), Color(1.0, 0.88, 0.36, 0.98))
	parent_n.add_child(marker)
	_register_stage_node(marker)


func _spawn_village_south_gate_landmark() -> void:
	if SceneService.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl) or pl.get_parent() == null:
		return
	var parent_n: Node = pl.get_parent()
	if parent_n.get_node_or_null("VillageSouthGateLandmark") != null:
		return
	var gate_root: Node2D = Node2D.new()
	gate_root.name = "VillageSouthGateLandmark"
	gate_root.position = region_to_parent_pos(&"village", VILLAGE_SOUTH_GATE_POS)
	# Dua lentera gerbang mengapit tangga Gerbang Selatan agar langsung terbaca sebagai jalan utama ke Hutan & Berburu!
	for sx: float in [-24.0, 24.0]:
		var post: Sprite2D = Sprite2D.new()
		post.texture = TEX_LANTERN_REST
		post.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		post.position = Vector2(sx, -14.0)
		gate_root.add_child(post)
	var sign_lbl: Label = Label.new()
	sign_lbl.text = "Hutan Lumina"
	sign_lbl.position = Vector2(-34.0, -34.0)
	sign_lbl.custom_minimum_size = Vector2(68.0, 12.0)
	sign_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sign_lbl.add_theme_font_size_override(&"font_size", 8)
	sign_lbl.add_theme_color_override(&"font_color", Color(1.0, 0.93, 0.72, 0.95))
	sign_lbl.add_theme_color_override(&"font_shadow_color", Color(0.06, 0.04, 0.02, 0.95))
	sign_lbl.add_theme_constant_override(&"shadow_offset_x", 1)
	sign_lbl.add_theme_constant_override(&"shadow_offset_y", 1)
	gate_root.add_child(sign_lbl)
	parent_n.add_child(gate_root)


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


static func _make_slot_stylebox(tex: Texture2D, mod_col: Color = Color.WHITE) -> StyleBoxTexture:
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	sb.texture = tex
	sb.modulate_color = mod_col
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
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and gs.hero_preset_id != GameStateStore.DEFAULT_HERO_PRESET:
		var mc_skin: String = gs.get_player_rig_skin()
		var tex: Texture2D = GameStateStore.get_hero_sheet_for_skin(mc_skin)
		_name_portrait_atlas.atlas = tex if tex != null else UI_HERO_MC2
		_name_portrait_atlas.region = PixelKitRig.get_skin_portrait_rect(mc_skin)
		return
	var use_slave: bool = gs != null and gs.skin_id == &"mc2_slave"
	_name_portrait_atlas.atlas = UI_HERO_SLAVE if use_slave else UI_HERO_MC2
	_name_portrait_atlas.region = PixelKitRig.get_skin_portrait_rect(MC_PIXEL_SKIN)


func _update_name_counter(raw_text: String) -> void:
	if _name_count_lbl != null:
		_name_count_lbl.text = format_name_counter(raw_text)


func _on_name_text_submitted(_text: String) -> void:
	_name_confirmed = true


func _default_name_for_active_preset() -> String:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return "Arka"
	return GameStateStore.get_hero_default_name(gs.hero_preset_id)


func _on_name_default_pressed() -> void:
	var def_name: String = _default_name_for_active_preset()
	if _name_input != null:
		_name_input.text = def_name
		_name_input.caret_column = _name_input.text.length()
		if is_inside_tree():
			_name_input.grab_focus()
	_update_name_counter(def_name)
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
	var def_name: String = _default_name_for_active_preset()
	if _name_default_btn != null:
		_name_default_btn.text = "Bawaan (%s)" % def_name
	_refresh_name_portrait()
	_update_name_counter(_name_input.text if _name_input != null else def_name)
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
	var def_name: String = _default_name_for_active_preset()
	var chosen: String = initial_name
	if chosen.is_empty():
		var gs: GameStateStore = GameStateStore.ref
		if gs != null and not gs.player_name.is_empty() and (gs.hero_preset_id == GameStateStore.DEFAULT_HERO_PRESET or gs.player_name != "Arka"):
			chosen = gs.player_name
		else:
			chosen = def_name
	if chosen.is_empty():
		chosen = def_name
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
	if _modal_layer != null:
		_modal_layer.add_child(_name_overlay)
	else:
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
	_name_input.add_theme_stylebox_override(&"normal", _make_slot_stylebox(UI_SLOT_TEX, Color(1.18, 1.15, 1.09, 1.0)))
	_name_input.add_theme_stylebox_override(&"read_only", _make_slot_stylebox(UI_SLOT_TEX, Color(1.14, 1.11, 1.06, 1.0)))
	_name_input.add_theme_stylebox_override(&"focus", _make_slot_stylebox(UI_SLOT_TEX, Color(1.28, 1.24, 1.14, 1.0)))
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
	if _modal_layer != null:
		_modal_layer.add_child(_choice_overlay)
	else:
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
