class_name WorldMapMenu
extends Control
## Menu Peta Benua interaktif bergaya atlas kayu-perkamen Art Bible: bilah filter/zoom, legenda penanda, kartu info 2-baris, & teleportasi Patung Cahaya.

const COL_TOGGLE_ON: Color = Color(0.137, 0.110, 0.102, 1.0)
const COL_TOGGLE_OFF: Color = Color(0.475, 0.430, 0.405, 1.0)
const COL_TOGGLE_ON_HOVER: Color = Color(0.125, 0.245, 0.275, 1.0)
const COL_TOGGLE_OFF_HOVER: Color = Color(0.285, 0.255, 0.240, 1.0)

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
@onready var map_canvas: WorldMapCanvas = $Center/Panel/Margin/VBox/MapCanvas
@onready var _legend_player_lbl: Label = $Center/Panel/Margin/VBox/LegendRow/ItemArka/Lbl
@onready var info_label: Label = %InfoLabel
@onready var teleport_btn: Button = %TeleportBtn

var _selected_id: StringName = &"village"
var _selected_npc: Dictionary = {}
var _open_tween: Tween = null
var _view_adjusted: bool = false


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

	title_label.text = tr("ui_worldmap_title")
	_refresh_player_name_labels()
	fit_btn.text = "Penuh"
	close_btn.tooltip_text = tr("ui_close")
	teleport_btn.text = tr("ui_teleport")

	_apply_compact_button_styles()
	GrimoireOrnaments.attach_panel_vines(self, panel, true)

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
	map_canvas.pin_changed.connect(_refresh_footer)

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
	_disconnect_if_connected(teleport_btn.pressed, _on_teleport)
	if map_canvas != null and is_instance_valid(map_canvas):
		_disconnect_if_connected(map_canvas.region_selected, _on_region_selected)
		_disconnect_if_connected(map_canvas.npc_selected, _on_npc_selected)
		_disconnect_if_connected(map_canvas.pin_changed, _refresh_footer)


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
	var toolbar_styles: Dictionary = _make_compact_button_styles(3.0, 2.0)
	for btn: Button in [_poi_btn, _npc_btn, _pin_btn, focus_btn, fit_btn, zoom_out_btn, zoom_in_btn]:
		_apply_style_dict(btn, toolbar_styles)
	var tp_styles: Dictionary = _make_compact_button_styles(5.0, 3.0, &"PrimaryButton")
	_apply_style_dict(teleport_btn, tp_styles)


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
		if visible:
			get_viewport().set_input_as_handled()
			_close()
		elif not get_tree().paused and not dlg_open and not story_blocked:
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


func _open() -> void:
	visible = true
	get_tree().paused = true
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	var cur_id: StringName = &"village"
	if GameStateStore.ref != null:
		cur_id = WorldLayout.id_from_path(GameStateStore.ref.current_map)
		if not WorldLayout.is_benua_id(cur_id):
			var found_special: bool = false
			for m: Dictionary in WorldLayout.SPECIAL_MARKERS:
				if (m["id"] as StringName) == cur_id:
					found_special = true
					break
			if not found_special:
				cur_id = &"village"
	_selected_id = cur_id
	_selected_npc = {}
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
	if DisplayServer.get_name() != "headless" and is_inside_tree():
		_play_open_tween()


func _deferred_fit_continent() -> void:
	if visible and not _view_adjusted and map_canvas != null:
		map_canvas.fit_continent()


func _play_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	if panel != null:
		var p_sz: Vector2 = panel.size if panel.size.x > 0.0 else panel.custom_minimum_size
		panel.pivot_offset = p_sz * 0.5
		panel.scale = Vector2(0.95, 0.95)
		panel.modulate.a = 0.0
	if title_plate != null:
		title_plate.modulate.a = 0.0
	if close_btn != null:
		close_btn.modulate.a = 0.0
	_open_tween = create_tween()
	_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_open_tween.set_parallel(true)
	if panel != null:
		_open_tween.tween_property(panel, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_open_tween.tween_property(panel, "modulate:a", 1.0, 0.12)
	if title_plate != null:
		_open_tween.tween_property(title_plate, "modulate:a", 1.0, 0.12)
	if close_btn != null:
		_open_tween.tween_property(close_btn, "modulate:a", 1.0, 0.12)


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
	_refresh_footer()


func _on_npc_selected(info: Dictionary) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_selected_npc = info
	_selected_id = info.get("region_id", &"village") as StringName
	_refresh_footer()


func _lookup_entry(rid: StringName) -> Dictionary:
	var reg: Dictionary = WorldLayout.get_region(rid)
	if not reg.is_empty():
		return reg
	for m: Dictionary in WorldLayout.SPECIAL_MARKERS:
		if (m["id"] as StringName) == rid:
			return m
	return {}


func _refresh_footer() -> void:
	_sync_pin_btn()
	_sync_npc_btn()
	_sync_poi_btn()
	_refresh_explore_summary()
	var entry: Dictionary = _lookup_entry(_selected_id)
	if entry.is_empty():
		teleport_btn.disabled = true
		info_label.text = tr("ui_worldmap_hint")
		return
	var gs: GameStateStore = GameStateStore.ref
	var path: String = str(entry.get("path", ""))
	var name_str: String = str(entry.get("name", str(_selected_id)))
	var is_cur: bool = gs != null and gs.current_map == path
	var is_vis: bool = gs != null and gs.visited_maps.has(path)
	var status: String = tr("ui_current_loc") if is_cur else (tr("ui_visited") if is_vis else tr("ui_unvisited"))
	var parts: PackedStringArray = PackedStringArray(["%s — %s" % [name_str, status]])
	var svc: String = WorldLayout.services_for(_selected_id)
	var quest_tag: String = ""
	if gs != null:
		if StoryDatabase.is_story_active(gs.story_stage) and StoryDatabase.target_region_for(gs.story_stage, gs.flags) == _selected_id:
			var st_cur: Dictionary = StoryDatabase.get_stage_for(gs.story_stage, gs.flags)
			quest_tag = "* Cerita: %s" % str(st_cur.get("stage_title", ""))
		else:
			var snap: Dictionary = gs.quest_snapshot()
			var aq: Dictionary = QuestDatabase.active_quest_for(snap, gs.claimed_quests, gs.story_stage, gs.accepted_quests)
			var active_accepted_cnt: int = 0
			for acc_id: StringName in gs.accepted_quests:
				if not gs.claimed_quests.has(acc_id):
					active_accepted_cnt += 1
			if not aq.is_empty():
				if QuestDatabase.is_completed(aq, snap):
					quest_tag = "* Misi Siap Klaim!"
				elif QuestDatabase.target_regions_for_quest(aq["id"] as StringName, snap).has(_selected_id):
					if active_accepted_cnt > 1:
						quest_tag = "* Misi (%d aktif): %s" % [active_accepted_cnt, tr(String(aq["name_key"]))]
					else:
						quest_tag = "* Misi: %s" % tr(String(aq["name_key"]))
	var block_reason: String = _teleport_block_reason(gs)
	if not _selected_npc.is_empty():
		var n_nm: String = str(_selected_npc.get("name", ""))
		var n_reg: String = str(_selected_npc.get("region_name", name_str))
		var n_act: String = str(_selected_npc.get("activity", ""))
		var npc_txt: String = tr("ui_map_npc_footer") % [n_nm, n_reg, n_act]
		if not block_reason.is_empty():
			npc_txt += " | %s" % block_reason
		info_label.text = npc_txt
		teleport_btn.disabled = is_cur or not is_vis or not block_reason.is_empty()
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
	info_label.text = " | ".join(parts)
	teleport_btn.disabled = is_cur or not is_vis or not block_reason.is_empty()


func _on_teleport() -> void:
	if not _teleport_block_reason(GameStateStore.ref).is_empty():
		return
	var entry: Dictionary = _lookup_entry(_selected_id)
	if entry.is_empty() or SceneService.ref == null:
		return
	var target_path: String = str(entry.get("path", ""))
	if target_path.is_empty():
		return
	_close()
	SceneService.ref.change_map(target_path, &"default", true)
