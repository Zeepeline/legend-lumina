class_name WorldMapMenu
extends Control
## Menu Peta Benua interaktif bergaya atlas kayu-perkamen Art Bible: bilah filter/zoom, legenda penanda, kartu info 2-baris, & teleportasi Patung Cahaya.

const COL_TOGGLE_ON: Color = Color(0.137, 0.110, 0.102, 1.0)
const COL_TOGGLE_OFF: Color = Color(0.475, 0.430, 0.405, 1.0)
const COL_TOGGLE_ON_HOVER: Color = Color(0.125, 0.245, 0.275, 1.0)
const COL_TOGGLE_OFF_HOVER: Color = Color(0.285, 0.255, 0.240, 1.0)
const MODAL_OPEN_DUR: float = 0.14
const MODAL_OPEN_SCALE: Vector2 = Vector2(0.95, 0.95)
const BACKDROP_COLOR: Color = Color(0.08, 0.06, 0.11, 0.56)

@onready var backdrop: ColorRect = get_node_or_null("Backdrop") as ColorRect
@onready var panel: PanelContainer = %Panel
@onready var title_plate: PanelContainer = %TitlePlate
@onready var title_label: Label = %TitleLabel
@onready var explore_label: Label = %ExploreLabel
@onready var _poi_btn: Button = %PoiToggleBtn
@onready var _npc_btn: Button = %NpcToggleBtn
@onready var _pin_btn: Button = %PinBtn
@onready var focus_btn: Button = %FocusBtn
@onready var fit_btn: Button = %FitBtn
@onready var zoom_out_btn: Button = %ZoomOutBtn
@onready var zoom_in_btn: Button = %ZoomInBtn
@onready var close_btn: BaseButton = %CloseBtn
@onready var map_button: Button = %MapButton
@onready var map_canvas: WorldMapCanvas = $Center/Panel/Margin/VBox/MapCanvas
@onready var _legend_player_lbl: Label = $Center/Panel/Margin/VBox/LegendRow/ItemArka/Lbl
@onready var _footer_paper: Control = get_node_or_null("Center/Panel/Margin/VBox/FooterPaper") as Control
@onready var _legend_row: Control = get_node_or_null("Center/Panel/Margin/VBox/LegendRow") as Control
@onready var _footer_box: Control = get_node_or_null("Center/Panel/Margin/VBox/Footer") as Control
@onready var _info_card: PanelContainer = get_node_or_null("%InfoCard") as PanelContainer
@onready var info_label: Label = %InfoLabel
@onready var teleport_btn: Button = %TeleportBtn

var _selected_id: StringName = &"village"
var _selected_npc: Dictionary = {}
var _selected_landmark: Dictionary = {}
var _selected_fleet_id: StringName = &""
var _open_tween: Tween = null
var _view_adjusted: bool = false

const COMMODITY_NAME_FALLBACKS: Dictionary = {
	&"wood": "Kayu",
	&"honey": "Madu",
	&"fish": "Ikan",
	&"grilled_fish": "Ikan Bakar",
	&"nails": "Paku Besi",
	&"ore": "Bijih Besi",
	&"fine_sand": "Pasir Halus",
	&"wheat_sack": "Karung Gandum",
	&"carrot": "Wortel",
	&"cabbage": "Kubis",
	&"herb": "Herba",
	&"wool_fleece": "Bulu Domba",
	&"sea_salt": "Garam Laut",
	&"bread_mila": "Roti Hangat",
}


## Menghitung jumlah wilayah WorldLayout.REGIONS yang sudah dikunjungi (visited, total).
static func count_visited_regions(gs: GameStateStore) -> Vector2i:
	var total: int = WorldLayout.REGIONS.size()
	if gs == null:
		return Vector2i(0, total)
	var visited: int = 0
	for key: Variant in WorldLayout.REGIONS.keys():
		var rid: StringName = key as StringName
		var reg: Dictionary = WorldLayout.REGIONS[rid] as Dictionary
		var p: String = str(reg.get("path", ""))
		if not p.is_empty() and gs.visited_maps.has(p):
			visited += 1
	return Vector2i(visited, total)


## Memformat ringkasan eksplorasi & petunjuk navigasi singkat di bilah atas peta.
static func format_explore_summary(visited: int, total: int, is_touch: bool) -> String:
	var safe_total: int = maxi(0, total)
	var safe_visited: int = clampi(visited, 0, safe_total)
	var mode_hint: String = "Seret" if is_touch else "Seret/Zoom"
	return "Wilayah %d/%d · %s" % [safe_visited, safe_total, mode_hint]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	if backdrop != null:
		backdrop.color = BACKDROP_COLOR

	title_label.text = tr("ui_worldmap_title")
	_refresh_player_name_labels()
	fit_btn.text = "Penuh"
	close_btn.tooltip_text = tr("ui_close")
	map_button.text = tr("ui_map")
	map_button.tooltip_text = tr("ui_close")
	map_button.pressed.connect(_close)
	teleport_btn.text = tr("ui_teleport")

	_apply_compact_button_styles()
	_configure_info_footer()
	_configure_gamepad_focus()

	_poi_btn.pressed.connect(_on_poi_toggle_pressed)
	_npc_btn.pressed.connect(_on_npc_toggle_pressed)
	_pin_btn.pressed.connect(_on_pin_pressed)
	focus_btn.pressed.connect(_on_focus_pressed)
	fit_btn.pressed.connect(_on_fit_pressed)
	zoom_out_btn.pressed.connect(_on_zoom_out_pressed)
	zoom_in_btn.pressed.connect(_on_zoom_in_pressed)
	close_btn.pressed.connect(_close)
	teleport_btn.pressed.connect(_on_teleport)
	map_canvas.region_selected.connect(_on_region_selected)
	map_canvas.npc_selected.connect(_on_npc_selected)
	map_canvas.landmark_selected.connect(_on_landmark_selected)
	map_canvas.fleet_selected.connect(_on_fleet_selected)
	map_canvas.pin_changed.connect(_refresh_footer)
	if map_canvas != null and not map_canvas.resized.is_connected(_deferred_fit_continent):
		map_canvas.resized.connect(_deferred_fit_continent)

	_sync_pin_btn()
	_sync_npc_btn()
	_sync_poi_btn()
	_refresh_explore_summary()


func _exit_tree() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	_disconnect_if_connected(_poi_btn.pressed, _on_poi_toggle_pressed)
	_disconnect_if_connected(_npc_btn.pressed, _on_npc_toggle_pressed)
	_disconnect_if_connected(_pin_btn.pressed, _on_pin_pressed)
	_disconnect_if_connected(focus_btn.pressed, _on_focus_pressed)
	_disconnect_if_connected(fit_btn.pressed, _on_fit_pressed)
	_disconnect_if_connected(zoom_out_btn.pressed, _on_zoom_out_pressed)
	_disconnect_if_connected(zoom_in_btn.pressed, _on_zoom_in_pressed)
	_disconnect_if_connected(close_btn.pressed, _close)
	_disconnect_if_connected(map_button.pressed, _close)
	_disconnect_if_connected(teleport_btn.pressed, _on_teleport)
	if map_canvas != null and is_instance_valid(map_canvas):
		_disconnect_if_connected(map_canvas.region_selected, _on_region_selected)
		_disconnect_if_connected(map_canvas.npc_selected, _on_npc_selected)
		_disconnect_if_connected(map_canvas.landmark_selected, _on_landmark_selected)
		_disconnect_if_connected(map_canvas.fleet_selected, _on_fleet_selected)
		_disconnect_if_connected(map_canvas.pin_changed, _refresh_footer)
		_disconnect_if_connected(map_canvas.resized, _deferred_fit_continent)


func _disconnect_if_connected(sig: Signal, cb: Callable) -> void:
	if sig.is_connected(cb):
		sig.disconnect(cb)


func _make_compact_button_styles(pad_x: float, pad_y: float, theme_type: StringName = &"Button") -> Dictionary:
	var out: Dictionary = {}
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		var base_sb: StyleBox = get_theme_stylebox(st, theme_type)
		if base_sb != null:
			var dup_sb: StyleBox = base_sb.duplicate()
			dup_sb.content_margin_left = pad_x
			dup_sb.content_margin_right = pad_x
			dup_sb.content_margin_top = (pad_y + 1.0) if st == "pressed" else pad_y
			dup_sb.content_margin_bottom = maxf(1.0, pad_y - 1.0) if st == "pressed" else pad_y
			out[st] = dup_sb
	return out


func _apply_style_dict(btn: Button, styles: Dictionary) -> void:
	if btn == null or styles.is_empty():
		return
	for st: String in styles.keys():
		btn.add_theme_stylebox_override(st, styles[st] as StyleBox)


func _apply_compact_button_styles() -> void:
	var toolbar_styles: Dictionary = _make_compact_button_styles(6.0, 4.0)
	for btn: Button in [_poi_btn, _npc_btn, _pin_btn, focus_btn, fit_btn, zoom_out_btn, zoom_in_btn, map_button]:
		_apply_style_dict(btn, toolbar_styles)
	var tp_styles: Dictionary = _make_compact_button_styles(11.0, 4.0, &"PrimaryButton")
	_apply_style_dict(teleport_btn, tp_styles)


func _configure_info_footer() -> void:
	if _footer_paper != null:
		_footer_paper.offset_top = -80.0
	if _legend_row != null:
		_legend_row.offset_top = -77.0
		_legend_row.offset_bottom = -65.0
	if _footer_box != null:
		_footer_box.offset_top = -63.0
		_footer_box.offset_bottom = -2.0
	if _info_card != null:
		_info_card.custom_minimum_size.y = 60.0
		var base_sb: StyleBox = _info_card.get_theme_stylebox(&"panel", &"ParchmentPanel")
		if base_sb != null:
			var dup_sb: StyleBox = base_sb.duplicate() as StyleBox
			dup_sb.content_margin_left = 16.0
			dup_sb.content_margin_right = 14.0
			dup_sb.content_margin_top = 10.0
			dup_sb.content_margin_bottom = 11.0
			_info_card.add_theme_stylebox_override(&"panel", dup_sb)
	if info_label != null:
		info_label.add_theme_font_size_override(&"font_size", 8)
		info_label.add_theme_constant_override(&"line_spacing", 0)
		info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_label.max_lines_visible = 3
		info_label.clip_text = true
		info_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS


func _configure_gamepad_focus() -> void:
	for btn: BaseButton in [_poi_btn, _npc_btn, _pin_btn, focus_btn, fit_btn, zoom_out_btn, zoom_in_btn, map_button, teleport_btn, close_btn]:
		if btn != null:
			btn.focus_mode = Control.FOCUS_ALL


func _ensure_active_focus() -> void:
	if not is_visible_in_tree():
		return
	var vp: Viewport = get_viewport()
	if vp != null:
		var cur_f: Control = vp.gui_get_focus_owner()
		if cur_f != null and is_ancestor_of(cur_f) and cur_f.is_visible_in_tree() and cur_f.focus_mode == Control.FOCUS_ALL:
			if not (cur_f is BaseButton and (cur_f as BaseButton).disabled):
				return
	for cand: BaseButton in [teleport_btn, map_button, zoom_in_btn, zoom_out_btn, close_btn]:
		if cand != null and cand.is_visible_in_tree() and not cand.disabled and cand.focus_mode == Control.FOCUS_ALL:
			cand.grab_focus()
			return


func _apply_toggle_tint(btn: Button, is_on: bool) -> void:
	if btn == null:
		return
	btn.add_theme_color_override("font_color", COL_TOGGLE_ON if is_on else COL_TOGGLE_OFF)
	btn.add_theme_color_override("font_hover_color", COL_TOGGLE_ON_HOVER if is_on else COL_TOGGLE_OFF_HOVER)
	btn.modulate = Color.WHITE if is_on else Color(0.88, 0.84, 0.82, 1.0)


func _is_title_screen_open() -> bool:
	var ui_layer: Node = get_parent()
	if ui_layer == null:
		return false
	var ts: CanvasItem = ui_layer.get_node_or_null(^"TitleScreen") as CanvasItem
	return ts != null and ts.visible


func _refresh_player_name_labels() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var pname: String = ""
	if gs != null and not gs.player_name.strip_edges().is_empty():
		pname = gs.player_name.strip_edges()
	else:
		pname = tr("ui_focus_arka")
	if focus_btn != null:
		focus_btn.text = "• %s" % pname
	if _legend_player_lbl != null:
		_legend_player_lbl.text = pname


func _is_arena_trial_active() -> bool:
	if ArenaTrialController.ref != null and is_instance_valid(ArenaTrialController.ref):
		return ArenaTrialController.ref.is_trial_active()
	if SceneService.ref != null:
		var cur_map: Node = SceneService.ref.get_current_map()
		if cur_map != null:
			var ctrl: ArenaTrialController = cur_map.get_node_or_null(^"ArenaTrialController") as ArenaTrialController
			if ctrl != null and ctrl.is_trial_active():
				return true
	return false


func _teleport_block_reason(gs: GameStateStore) -> String:
	if gs != null and gs.is_prolog_in_progress():
		return "Teleport terkunci selama Prolog"
	if gs != null and gs.story_stage == 7:
		return "Teleport terkunci saat serbuan malam desa"
	if gs != null and gs.story_stage == 8 and not bool(gs.flags.get("mila_buried", false)):
		return "Makamkan Mila terlebih dahulu di bawah pohon timur laut desa sebelum bepergian."
	if _is_arena_trial_active():
		return "Teleport terkunci saat ronde Gelanggang aktif"
	return ""


func _unhandled_input(event: InputEvent) -> void:
	var scene_busy: bool = SceneService.ref != null and SceneService.ref.is_busy()
	if event.is_action_pressed(&"world_map") and not scene_busy:
		if _is_title_screen_open():
			return
		var dlg_open: bool = DialogueBox.ref != null and DialogueBox.ref.is_open()
		var story_blocked: bool = StoryManager.ref != null and (StoryManager.ref.is_modal_open() or StoryManager.ref.is_in_cutscene())
		var other_menu_open: bool = false
		var ui_layer: Node = get_parent()
		if ui_layer != null:
			for other_name: StringName in [&"PauseMenu", &"InventoryMenu", &"JournalMenu", &"ShopMenu", &"CookingMenu", &"CaravanModal"]:
				var other: CanvasItem = ui_layer.get_node_or_null(NodePath(other_name)) as CanvasItem
				if other != null and other.visible:
					other_menu_open = true
					break
		if visible:
			get_viewport().set_input_as_handled()
			_close()
		elif not get_tree().paused and not dlg_open and not story_blocked and not other_menu_open:
			get_viewport().set_input_as_handled()
			_open()
		return
	if not visible:
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
		return
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo:
			match kev.keycode:
				KEY_EQUAL, KEY_KP_ADD:
					get_viewport().set_input_as_handled()
					_on_zoom_in_pressed()
				KEY_MINUS, KEY_KP_SUBTRACT:
					get_viewport().set_input_as_handled()
					_on_zoom_out_pressed()
				KEY_F:
					get_viewport().set_input_as_handled()
					_on_focus_pressed()
				KEY_R:
					get_viewport().set_input_as_handled()
					_on_fit_pressed()
				KEY_BRACKETRIGHT, KEY_K:
					get_viewport().set_input_as_handled()
					if map_canvas != null:
						map_canvas.cycle_selected_fleet(1)
				KEY_BRACKETLEFT:
					get_viewport().set_input_as_handled()
					if map_canvas != null:
						map_canvas.cycle_selected_fleet(-1)


func _open() -> void:
	HitStop.cancel()
	visible = true
	if get_tree() != null:
		get_tree().paused = true
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	var cur_id: StringName = &"village"
	if GameStateStore.ref != null:
		cur_id = WorldLayout.id_from_path(GameStateStore.ref.current_map)
		if not WorldLayout.is_benua_id(cur_id):
			var found_special: bool = false
			for m: Dictionary in WorldMapCanvas.get_all_special_markers():
				if (m["id"] as StringName) == cur_id:
					found_special = true
					break
			if not found_special:
				cur_id = &"village"
	_selected_id = cur_id
	_selected_npc = {}
	_selected_landmark = {}
	_selected_fleet_id = &""
	_view_adjusted = false
	map_canvas.set_selected_id(_selected_id)
	map_canvas.fit_continent()
	call_deferred(&"_deferred_fit_continent")
	_sync_pin_btn()
	_sync_npc_btn()
	_sync_poi_btn()
	_refresh_player_name_labels()
	_refresh_explore_summary()
	_refresh_footer()
	_ensure_active_focus()
	_play_open_tween()


func _deferred_fit_continent() -> void:
	if visible and not _view_adjusted and map_canvas != null:
		map_canvas.fit_continent()


func _play_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if panel != null:
		panel.pivot_offset = Vector2.ZERO
		panel.pivot_offset_ratio = Vector2(0.5, 0.5)
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		if panel != null:
			panel.scale = Vector2.ONE
			panel.modulate.a = 1.0
		if title_plate != null:
			title_plate.modulate.a = 1.0
		if close_btn != null:
			close_btn.modulate.a = 1.0
		if backdrop != null:
			backdrop.modulate.a = 1.0
		return
	if panel != null:
		panel.scale = MODAL_OPEN_SCALE
		panel.modulate.a = 0.0
	if title_plate != null:
		title_plate.modulate.a = 0.0
	if close_btn != null:
		close_btn.modulate.a = 0.0
	if backdrop != null:
		backdrop.modulate.a = 0.0
	_open_tween = create_tween()
	_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_open_tween.set_ignore_time_scale(true)
	_open_tween.set_parallel(true)
	if panel != null:
		_open_tween.tween_property(panel, "scale", Vector2.ONE, MODAL_OPEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_open_tween.tween_property(panel, "modulate:a", 1.0, MODAL_OPEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if title_plate != null:
		_open_tween.tween_property(title_plate, "modulate:a", 1.0, MODAL_OPEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if close_btn != null:
		_open_tween.tween_property(close_btn, "modulate:a", 1.0, MODAL_OPEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if backdrop != null:
		_open_tween.tween_property(backdrop, "modulate:a", 1.0, MODAL_OPEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _close() -> void:
	if not visible:
		return
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if panel != null:
		panel.scale = Vector2.ONE
		panel.modulate = Color.WHITE
	if title_plate != null:
		title_plate.modulate = Color.WHITE
	if close_btn != null:
		close_btn.modulate = Color.WHITE
	if backdrop != null:
		backdrop.modulate = Color.WHITE
	visible = false
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = false


func _refresh_explore_summary() -> void:
	if explore_label == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var counts: Vector2i = count_visited_regions(gs)
	var is_touch: bool = gs != null and gs.is_touch_enabled()
	explore_label.text = format_explore_summary(counts.x, counts.y, is_touch)


func _on_focus_pressed() -> void:
	_view_adjusted = true
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	map_canvas.focus_player()


func _on_fit_pressed() -> void:
	_view_adjusted = true
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	map_canvas.fit_continent()


func _sync_pin_btn() -> void:
	if _pin_btn == null:
		return
	var has_p: bool = GameStateStore.ref != null and GameStateStore.ref.map_pin_active
	_pin_btn.text = tr("ui_map_unpin_btn") if has_p else tr("ui_map_pin_btn")
	_apply_toggle_tint(_pin_btn, has_p)


func _sync_npc_btn() -> void:
	if _npc_btn == null:
		return
	var on: bool = GameStateStore.ref == null or GameStateStore.ref.show_map_npcs
	_npc_btn.text = tr("ui_map_npcs_on") if on else tr("ui_map_npcs_off")
	_apply_toggle_tint(_npc_btn, on)


func _sync_poi_btn() -> void:
	if _poi_btn == null or map_canvas == null:
		return
	var on: bool = map_canvas.show_poi_markers
	_poi_btn.text = tr("ui_map_poi_on") if on else tr("ui_map_poi_off")
	_apply_toggle_tint(_poi_btn, on)


func _on_poi_toggle_pressed() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if map_canvas == null:
		return
	map_canvas.show_poi_markers = not map_canvas.show_poi_markers
	_sync_poi_btn()
	map_canvas.queue_redraw()
	_refresh_footer()


func _on_npc_toggle_pressed() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if GameStateStore.ref == null:
		return
	GameStateStore.ref.show_map_npcs = not GameStateStore.ref.show_map_npcs
	if not GameStateStore.ref.show_map_npcs:
		_selected_npc = {}
	_sync_npc_btn()
	map_canvas.queue_redraw()
	_refresh_footer()


func _on_pin_pressed() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if gs.map_pin_active:
		gs.clear_map_pin()
	elif _selected_fleet_id != &"" and gs.transport_sim != null:
		var fst: Dictionary = gs.transport_sim.get_fleet_state(_selected_fleet_id)
		if not fst.is_empty():
			var pin_target: Vector2 = fst.get("pos", Vector2.ZERO) as Vector2
			var f_mode: StringName = fst.get("mode", &"cart") as StringName
			var f_status: StringName = fst.get("status", &"en_route") as StringName
			if f_mode == &"boat" and f_status == &"disrupted":
				var shore_p: Vector2 = BenuaTrafficController.CURATED_BOAT_SHORE_SPOTS.get(_selected_fleet_id, Vector2.ZERO) as Vector2
				if shore_p != Vector2.ZERO:
					pin_target = shore_p
			gs.set_map_pin(pin_target)
	else:
		var entry: Dictionary = _lookup_entry(_selected_id)
		if entry.has("rect"):
			var r: Rect2i = entry["rect"] as Rect2i
			gs.set_map_pin(Vector2(r.position) + Vector2(r.size) * 0.5)
		elif entry.has("world_pos"):
			gs.set_map_pin(entry["world_pos"] as Vector2)
	map_canvas.queue_redraw()
	_refresh_footer()


func _on_zoom_out_pressed() -> void:
	_view_adjusted = true
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	map_canvas.zoom_out()


func _on_zoom_in_pressed() -> void:
	_view_adjusted = true
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	map_canvas.zoom_in()


func _on_region_selected(rid: StringName) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_selected_id = rid
	_selected_npc = {}
	_selected_landmark = {}
	_selected_fleet_id = &""
	_refresh_footer()


func _on_npc_selected(info: Dictionary) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_selected_npc = info
	_selected_landmark = {}
	_selected_fleet_id = &""
	_selected_id = info.get("region_id", &"village") as StringName
	_refresh_footer()


func _on_landmark_selected(info: Dictionary) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_selected_landmark = info
	_selected_npc = {}
	_selected_fleet_id = &""
	_refresh_footer()


func _on_fleet_selected(fid: StringName) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_selected_fleet_id = fid
	if fid != &"":
		_selected_npc = {}
		_selected_landmark = {}
	_refresh_footer()


func _lookup_entry(rid: StringName) -> Dictionary:
	var reg: Dictionary = WorldLayout.get_region(rid)
	if not reg.is_empty():
		return reg
	for m: Dictionary in WorldMapCanvas.get_all_special_markers():
		if (m["id"] as StringName) == rid:
			return m
	return {}


const CANONICAL_BRANCH_FLAGS: PackedStringArray = [
	"bm1_pajak_ditinjau_istana",
	"bm1_kuota_kompromi_aktif",
	"bm1_jalur_pangan_terbuka",
	"bm2_kontrak_galih_aktif",
	"bm2_jalur_tikus_disegel",
	"bm2_peti_bertanda_dilacak",
	"bm3_ekologi_pulih_keras",
	"bm3_manifes_timur_terbuka",
	"bm_nota_widya_diam",
	"bm_nota_bratasena_buka",
	"bm_buku_publikasi_terbuka",
	"bm_buku_protokol_terkendali",
	"bm_sendaru_reformasi_cakra",
	"bm_sendaru_pasokan_gandewa",
	"bm_balai_mandiri_koperasi",
	"bm_balai_piagam_garnisun",
	"bm_kuil_rawat_warga",
	"bm_kuil_jaga_katedral",
]

const WORLD_MAP_EXTRA_BRANCH_NOTES: Dictionary = {
	"bm_nota_widya_diam": {
		&"ibu_kota": "Audit diam-diam Wakil Dewan Widya mengoreksi kontrak pengadaan tanpa kegaduhan di gedung perbendaharaan.",
		&"village": "Pasokan kota ke Desa Lumina berjalan tenang karena audit pembukuan Wakil Dewan Widya dilakukan senyap.",
	},
	"bm_nota_bratasena_buka": {
		&"village": "Gerobak niaga menuju Desa Lumina membawa surat muat lebih jelas sejak Kapten Bratasena membuka temuan cap ganda.",
	},
	"bm_buku_publikasi_terbuka": {
		&"desa_rempah": "Data lumut lumen dan mutu perairan dari Akademi Cahaya serta Nimas beredar terbuka; pembeli herba makin teliti.",
		&"ibu_kota": "Salinan terbuka buku data paku segel dari Akademi Cahaya dan Pangeran Cakra dibahas terbuka di Ibu Kota.",
		&"village": "Kabar dari buku data lumut lumen membuat warga Desa Lumina ikut mengamati kejernihan sungai dan lentera tepi hutan.",
	},
	"bm_buku_protokol_terkendali": {
		&"desa_rempah": "Protokol distribusi tenang Rektor Seno menjaga stok obat, herba, dan salep dari kebun Nimas tetap stabil.",
		&"desa_pesisir": "Arus garam dan obat pelabuhan berjalan tenang tanpa beli panik berkat protokol terkendali Rektor Seno.",
		&"village": "Stok salep dan ramuan dasar di Desa Lumina tetap stabil di bawah protokol distribusi tenang Rektor Seno.",
	},
	"bm_sendaru_reformasi_cakra": {
		&"village": "Reformasi kuota sukarela Pangeran Cakra membuat pemuda Desa Lumina tenang bekerja di ladang tanpa tarik paksa.",
	},
	"bm_sendaru_pasokan_gandewa": {
		&"desa_ternak": "Pengadaan darurat Benteng Sendaru dari Panglima Gandewa menaikkan permintaan logistik ternak, daging, dan wol.",
		&"village": "Pengadaan darurat Benteng Sendaru menyerap besi dan ransum ke utara sehingga warga Desa Lumina lebih berhemat.",
	},
	"bm_balai_mandiri_koperasi": {
		&"kgate": "Koperasi Mandiri Balai menjual kulit buruan langsung ke desa; paku perawatan senjata menipis.",
		&"desa_ternak": "Kulit buruan dari Balai Tapak Senja kini dijual langsung ke kandang dan kafilah desa.",
		&"village": "Pemburu Balai berbagi hasil buruan lewat koperasi, tetapi perawatan senjata mereka menipis.",
	},
	"bm_balai_piagam_garnisun": {
		&"kgate": "Piagam Garnisun mengalirkan baja dan paku ke Balai; pos perbatasan didahulukan.",
		&"desa_ternak": "Kulit buruan desa lebih jarang tiba karena pemburu Balai ditugaskan ke pos perbatasan.",
		&"village": "Pemburu berpiagam lebih sering ke perbatasan, jadi panggilan kecil desa antre lebih lama.",
	},
	"bm_kuil_rawat_warga": {
		&"village": "Perajin desa merawat lentera sendiri lewat panduan Kuil; ronda malam jaga serpihan.",
		&"desa_rempah": "Herba dan pasir kaca lentera mengalir ke perajin desa berkat panduan terbuka Kuil.",
		&"kpermukiman": "Katedral mewaspadai pengumpul liar sejak perawatan lentera dibuka ke lima desa.",
	},
	"bm_kuil_jaga_katedral": {
		&"kpermukiman": "Katedral dan Akademi memusatkan stok serpihan; lentera kota stabil dan aman.",
		&"village": "Perawatan lentera desa kini menunggu jadwal kiriman kuota dari Katedral Lumina.",
		&"desa_rempah": "Pasokan pasir kaca lentera ke lereng rempah mengikuti kuota berkala Katedral.",
	},
}


static func _sanitize_ui_text(raw: String) -> String:
	return ContinentGeography.sanitize_text(raw).replace("\u2013", "-").replace("\u2014", "-")


static func _compact_note(raw: String, max_chars: int) -> String:
	var clean: String = _sanitize_ui_text(raw).strip_edges()
	if clean.length() <= max_chars:
		return clean
	var cut: int = maxi(1, max_chars - 3)
	var slice: String = clean.substr(0, cut)
	var sp_idx: int = slice.rfind(" ")
	if sp_idx >= int(float(cut) * 0.55):
		slice = slice.substr(0, sp_idx)
	return slice.strip_edges() + "..."


static func _has_region_trade_bulletin(rid: StringName, gs: GameStateStore) -> bool:
	if gs == null or gs.flags.is_empty() or rid == &"":
		return false
	for flag_key: String in CaravanTradeDatabase.BRANCH_BULLETIN_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var raw_entry: Variant = CaravanTradeDatabase.BRANCH_TRADE_BULLETINS.get(flag_key, {})
		if not (raw_entry is Dictionary):
			continue
		var regions_v: Variant = (raw_entry as Dictionary).get("regions", {})
		if regions_v is Dictionary and (regions_v as Dictionary).has(rid):
			return true
	return false


static func _extra_branch_note_for_region(rid: StringName, gs: GameStateStore) -> String:
	if gs == null or gs.flags.is_empty() or rid == &"":
		return ""
	var active_notes: Array[String] = []
	for flag_key: String in CANONICAL_BRANCH_FLAGS:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var reg_map_v: Variant = WORLD_MAP_EXTRA_BRANCH_NOTES.get(flag_key, {})
		if reg_map_v is Dictionary:
			var note: String = _sanitize_ui_text(str((reg_map_v as Dictionary).get(rid, ""))).strip_edges()
			if not note.is_empty():
				active_notes.append(note)
	if active_notes.is_empty():
		return ""
	var pick_idx: int = posmod(maxi(1, gs.world_day) - 1, active_notes.size())
	return active_notes[pick_idx]


static func branch_news_for_region(rid: StringName, gs: GameStateStore) -> String:
	if gs == null or gs.flags.is_empty():
		return ""
	if DistrictLifeDatabase.DISTRICT_PROFILES.has(rid):
		var dist_note: String = _sanitize_ui_text(DistrictLifeDatabase.branch_district_note(rid, gs)).strip_edges()
		if not dist_note.is_empty():
			return dist_note
	if _has_region_trade_bulletin(rid, gs):
		var trade_note: String = _sanitize_ui_text(CaravanTradeDatabase.branch_trade_bulletin(rid, gs)).strip_edges()
		if not trade_note.is_empty():
			return trade_note
	var extra_note: String = _extra_branch_note_for_region(rid, gs)
	if not extra_note.is_empty():
		return extra_note
	return ""


## Menyusun baris ringkas status kafilah koridor atau pasokan pasar live untuk kartu info wilayah Peta Benua.
static func region_transport_economy_line(rid: StringName, gs: GameStateStore) -> String:
	if gs == null or rid == &"" or rid == &"snow":
		return ""
	if gs.transport_sim != null:
		var t_line: String = _sanitize_ui_text(gs.transport_sim.get_summary_line_for_region(rid)).strip_edges()
		if not t_line.is_empty() and not t_line.contains("terpantau tenang"):
			return "Kafilah: %s" % t_line
	if gs.economy_sim != null and WorldEconomySim.REGION_BASELINE_SUPPLY.has(rid):
		var econ: WorldEconomySim = gs.economy_sim
		var flags: Dictionary = gs.flags
		var surp_hi: Array[String] = []
		var surp_lo: Array[String] = []
		var dem_urg: Array[String] = []
		var dem_def: Array[String] = []
		for item_id: StringName in WorldEconomySim.TRADE_COMMODITIES:
			var lvl: int = econ.get_supply_level(rid, item_id, flags)
			if lvl == 0:
				continue
			var iname: String = _sanitize_ui_text(ItemDatabase.display_name(item_id))
			if lvl >= 2:
				surp_hi.append(iname)
			elif lvl == 1:
				surp_lo.append(iname)
			elif lvl <= -2:
				dem_urg.append("%s (Mendesak)" % iname)
			elif lvl == -1:
				dem_def.append(iname)
		var surp: PackedStringArray = PackedStringArray()
		for sh: String in surp_hi:
			if surp.size() >= 2:
				break
			surp.append(sh)
		for sl: String in surp_lo:
			if surp.size() >= 2:
				break
			surp.append(sl)
		var dem: PackedStringArray = PackedStringArray()
		for du: String in dem_urg:
			if dem.size() >= 2:
				break
			dem.append(du)
		for dd: String in dem_def:
			if dem.size() >= 2:
				break
			dem.append(dd)
		var m_parts: PackedStringArray = PackedStringArray()
		if not surp.is_empty():
			m_parts.append("Surplus %s" % ", ".join(surp))
		if not dem.is_empty():
			m_parts.append("Dicari %s" % ", ".join(dem))
		if not m_parts.is_empty():
			return "Niaga: %s" % " · ".join(m_parts)
	return ""


func _build_region_note_lines(rid: StringName, gs: GameStateStore) -> Dictionary:
	var short_lines: Array[String] = []
	var full_lines: Array[String] = []
	var pillar_raw: String = _sanitize_ui_text(RegionCodexDatabase.pillar_note_for(rid)).strip_edges()
	if not pillar_raw.is_empty():
		short_lines.append("Pilar: %s" % _compact_note(pillar_raw, 92))
		full_lines.append("Pilar: %s" % pillar_raw)
	var cur_hour: float = gs.world_hour if gs != null else 9.0
	var cur_rain: float = WeatherOverlay.ref.rain_intensity if WeatherOverlay.ref != null else 0.0
	var daily_raw: String = _sanitize_ui_text(
		LivedInPropsRig.describe_region_daily_life(rid, cur_hour, cur_rain)
	).strip_edges()
	if not daily_raw.is_empty():
		short_lines.append("Suasana: %s" % _compact_note(daily_raw, 90))
		full_lines.append("Suasana: %s" % daily_raw)
	var corridor_line: String = region_transport_economy_line(rid, gs)
	if not corridor_line.is_empty():
		full_lines.append(corridor_line)
	var branch_raw: String = branch_news_for_region(rid, gs)
	if not branch_raw.is_empty():
		full_lines.append("Kabar: %s" % branch_raw)
		if DistrictLifeDatabase.DISTRICT_PROFILES.has(rid) and _has_region_trade_bulletin(rid, gs):
			var trade_extra: String = _sanitize_ui_text(CaravanTradeDatabase.branch_trade_bulletin(rid, gs)).strip_edges()
			if not trade_extra.is_empty() and trade_extra != branch_raw:
				full_lines.append("Kabar Dagang: %s" % trade_extra)
		var short_kabar: String = "Kabar: %s" % _compact_note(branch_raw, 88)
		if not corridor_line.is_empty():
			short_lines.clear()
			short_lines.append(short_kabar)
			short_lines.append(_compact_note(corridor_line, 88))
		elif short_lines.size() < 2:
			short_lines.append(short_kabar)
		else:
			short_lines[1] = short_kabar
	elif not corridor_line.is_empty():
		var short_corr: String = _compact_note(corridor_line, 88)
		if short_lines.size() < 2:
			short_lines.append(short_corr)
		else:
			short_lines[1] = short_corr
	return {"short": short_lines, "full": full_lines}


static func _commodity_display_name(item_id: StringName) -> String:
	var disp: String = _sanitize_ui_text(ItemDatabase.display_name(item_id)).strip_edges()
	var id_str: String = String(item_id)
	if not disp.is_empty() and disp != id_str and not disp.begins_with("item_") and not disp.contains("_"):
		return disp
	if COMMODITY_NAME_FALLBACKS.has(item_id):
		return str(COMMODITY_NAME_FALLBACKS[item_id])
	return disp if not disp.is_empty() else "Muatan"


## Menyusun 3 baris telemetri Bahasa Indonesia padat untuk inspektor armada niaga di Peta Benua (480x270).
static func build_fleet_inspector_lines(fleet_st: Dictionary) -> PackedStringArray:
	var fleet_name: String = _sanitize_ui_text(str(fleet_st.get("name", "Armada Niaga"))).strip_edges()
	var mode: StringName = fleet_st.get("mode", &"cart") as StringName
	var is_boat: bool = mode == &"boat"
	var mode_lbl: String = "Armada Air" if is_boat else "Kafilah Darat"

	var status: StringName = fleet_st.get("status", &"en_route") as StringName
	var wait_h: float = float(fleet_st.get("wait_hours", 0.0))
	var status_lbl: String = "Melintas"
	if status == &"disrupted":
		status_lbl = "DARURAT DICEGAT! (+30G & Muatan)"
	elif status == &"delayed_rain":
		status_lbl = "Melambat Hujan (0.65×)"
	elif status == &"unloading" or wait_h > 0.0:
		status_lbl = "Bongkar-Muat di Pos"
	var line1: String = "%s · %s · %s" % [fleet_name, mode_lbl, status_lbl]

	var going_fwd: bool = bool(fleet_st.get("going_forward", true))
	var base_orig: StringName = fleet_st.get("origin", &"") as StringName
	var base_dest: StringName = fleet_st.get("dest", &"") as StringName
	var act_orig: StringName = base_orig if going_fwd else base_dest
	var act_dest: StringName = base_dest if going_fwd else base_orig
	var orig_name: String = _sanitize_ui_text(WorldMapCanvas.canonical_region_name(act_orig)).strip_edges()
	var dest_name: String = _sanitize_ui_text(WorldMapCanvas.canonical_region_name(act_dest)).strip_edges()

	var raw_cargo: Array = fleet_st.get("active_cargo_items", fleet_st.get("cargo_items", [])) as Array
	var cargo_names: PackedStringArray = PackedStringArray()
	for item_v: Variant in raw_cargo:
		var cid: StringName = StringName(str(item_v))
		if cid == &"":
			continue
		cargo_names.append(_commodity_display_name(cid))
	var cargo_str: String = ", ".join(cargo_names) if not cargo_names.is_empty() else "Perbekalan Niaga"
	var line2: String = _compact_note("%s -> %s · Muatan: %s" % [orig_name, dest_name, cargo_str], 84)

	var line3: String = "Kedatangan armada memulihkan stok & menstabilkan harga pasar tujuan."
	if status == &"disrupted":
		if is_boat:
			line3 = "Datangi Suar Pantai darurat di tepi darat untuk menghalau pencegat!"
		else:
			line3 = "Datangi gerobak di jalur raya atau bantu lewat Pos Kafilah!"

	return PackedStringArray([line1, line2, line3])


func _refresh_footer() -> void:
	_sync_pin_btn()
	_sync_npc_btn()
	_sync_poi_btn()
	_refresh_explore_summary()
	var gs: GameStateStore = GameStateStore.ref
	if _selected_fleet_id != &"":
		var fleet_st: Dictionary = {}
		if gs != null and gs.transport_sim != null:
			fleet_st = gs.transport_sim.get_fleet_state(_selected_fleet_id)
		if not fleet_st.is_empty():
			var fleet_lines: PackedStringArray = build_fleet_inspector_lines(fleet_st)
			var full_text: String = "\n".join(fleet_lines)
			info_label.text = full_text
			info_label.tooltip_text = full_text
			teleport_btn.disabled = true
			_ensure_active_focus()
			return
		_selected_fleet_id = &""
	if not _selected_landmark.is_empty():
		var lm_name: String = ContinentGeography.sanitize_text(str(_selected_landmark.get("name", ""))).strip_edges()
		var lm_desc: String = ContinentGeography.sanitize_text(str(_selected_landmark.get("description", ""))).strip_edges()
		var lm_head: String = "%s - Landmark Benua" % lm_name
		if lm_desc.is_empty():
			info_label.text = lm_head
			info_label.tooltip_text = lm_head
		else:
			info_label.text = "%s\n%s" % [lm_head, _compact_note(lm_desc, 175)]
			info_label.tooltip_text = "%s\n%s" % [lm_head, lm_desc]
		teleport_btn.disabled = true
		_ensure_active_focus()
		return
	var entry: Dictionary = _lookup_entry(_selected_id)
	if entry.is_empty():
		teleport_btn.disabled = true
		info_label.text = ContinentGeography.sanitize_text(tr("ui_worldmap_hint"))
		info_label.tooltip_text = info_label.text
		_ensure_active_focus()
		return
	var path: String = str(entry.get("path", ""))
	var name_str: String = WorldMapCanvas.canonical_region_name(_selected_id, str(entry.get("name", str(_selected_id))))
	var is_cur: bool = gs != null and gs.current_map == path
	var is_vis: bool = gs != null and gs.visited_maps.has(path)
	var status: String = tr("ui_current_loc") if is_cur else (tr("ui_visited") if is_vis else tr("ui_unvisited"))
	var parts: PackedStringArray = PackedStringArray(["%s - %s" % [name_str, status]])
	var svc: String = ContinentGeography.sanitize_text(WorldLayout.services_for(_selected_id))
	var quest_tag: String = ""
	if gs != null:
		if StoryDatabase.is_story_active(gs.story_stage) and StoryDatabase.target_region_for(gs.story_stage, gs.flags) == _selected_id:
			var st_cur: Dictionary = StoryDatabase.get_stage_for(gs.story_stage, gs.flags)
			quest_tag = "Cerita: %s" % ContinentGeography.sanitize_text(str(st_cur.get("stage_title", "")))
		else:
			var snap: Dictionary = gs.quest_snapshot()
			var aq: Dictionary = QuestDatabase.active_quest_for(snap, gs.claimed_quests, gs.story_stage, gs.accepted_quests)
			var active_accepted_cnt: int = 0
			for acc_id: StringName in gs.accepted_quests:
				if not gs.claimed_quests.has(acc_id):
					active_accepted_cnt += 1
			if not aq.is_empty():
				if QuestDatabase.is_completed(aq, snap):
					quest_tag = "Misi Siap Klaim!"
				elif QuestDatabase.target_regions_for_quest(aq["id"] as StringName, snap).has(_selected_id):
					if active_accepted_cnt > 1:
						quest_tag = "Misi (%d aktif): %s" % [active_accepted_cnt, ContinentGeography.sanitize_text(tr(String(aq["name_key"])))]
					else:
						quest_tag = "Misi: %s" % ContinentGeography.sanitize_text(tr(String(aq["name_key"])))
	var block_reason: String = _teleport_block_reason(gs)
	if not _selected_npc.is_empty():
		var n_nm: String = ContinentGeography.sanitize_text(str(_selected_npc.get("name", "")))
		var n_reg: String = ContinentGeography.sanitize_text(str(_selected_npc.get("region_name", name_str)))
		var n_act: String = ContinentGeography.sanitize_text(str(_selected_npc.get("activity", "")))
		var npc_txt: String = ContinentGeography.sanitize_text(tr("ui_map_npc_footer") % [n_nm, n_reg, n_act])
		if not block_reason.is_empty():
			npc_txt += " | %s" % block_reason
		var npc_lines: PackedStringArray = PackedStringArray([npc_txt])
		var npc_full: PackedStringArray = PackedStringArray([npc_txt])
		var npc_notes: Dictionary = _build_region_note_lines(_selected_id, gs)
		for ln: String in (npc_notes["short"] as Array[String]):
			npc_lines.append(ln)
		for fln: String in (npc_notes["full"] as Array[String]):
			npc_full.append(fln)
		info_label.text = "\n".join(npc_lines)
		info_label.tooltip_text = "\n".join(npc_full)
		teleport_btn.disabled = is_cur or not is_vis or not block_reason.is_empty()
		_ensure_active_focus()
		return
	if not svc.is_empty():
		parts.append(svc)
	if is_vis and WorldSecretsSpawner.RUNESTONES.has(_selected_id):
		var r_cfg: Dictionary = WorldSecretsSpawner.RUNESTONES[_selected_id] as Dictionary
		var r_read: bool = gs != null and bool(gs.flags.get(str(r_cfg.get("flag", "")), false))
		parts.append(tr("ui_map_rune_read") if r_read else tr("ui_map_rune_unread"))
	if gs != null and gs.lost_gold_amount > 0 and gs.lost_gold_map == path:
		parts.append(tr("ui_map_trace_fmt") % gs.lost_gold_amount)
	if gs != null and gs.map_pin_active:
		var pin_rid: StringName = WorldLayout.region_at(gs.map_pin_world_pos)
		if pin_rid == _selected_id:
			parts.append(tr("ui_map_pinned_tag"))
	if not quest_tag.is_empty():
		parts.append(quest_tag)
	if not block_reason.is_empty():
		parts.append(block_reason)
	var header_line: String = ContinentGeography.sanitize_text(" | ".join(parts))
	var display_lines: PackedStringArray = PackedStringArray([header_line])
	var full_lines: PackedStringArray = PackedStringArray([header_line])
	var reg_notes: Dictionary = _build_region_note_lines(_selected_id, gs)
	for ln: String in (reg_notes["short"] as Array[String]):
		display_lines.append(ln)
	for fln: String in (reg_notes["full"] as Array[String]):
		full_lines.append(fln)
	info_label.text = "\n".join(display_lines)
	info_label.tooltip_text = "\n".join(full_lines)
	teleport_btn.disabled = is_cur or not is_vis or not block_reason.is_empty()
	_ensure_active_focus()


func _on_teleport() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if not _teleport_block_reason(gs).is_empty():
		return
	var entry: Dictionary = _lookup_entry(_selected_id)
	if entry.is_empty() or SceneService.ref == null:
		return
	var target_path: String = str(entry.get("path", ""))
	if target_path.is_empty():
		return
	if gs == null or not gs.visited_maps.has(target_path) or gs.current_map == target_path:
		return
	_close()
	SceneService.ref.change_map(target_path, &"default", true)
