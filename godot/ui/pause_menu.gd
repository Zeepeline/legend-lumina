class_name PauseMenu
extends Control

const MC_PIXEL_SKIN: String = "hero_arka_v7"
const HERO_TEX_MC2: Texture2D = preload("res://assets/rig/hero_arka_v7/sheet.png")
const HERO_TEX_SLAVE: Texture2D = HERO_TEX_MC2
const TWEEN_DUR: float = 0.12
const COL_TOGGLE_ON: Color = Color(0.137, 0.110, 0.102, 1.0)
const COL_TOGGLE_OFF: Color = Color(0.320, 0.265, 0.245, 1.0)

const BLOCKING_MODAL_NAMES: Array[StringName] = [
	&"InventoryMenu",
	&"ShopMenu",
	&"WorldMapMenu",
	&"JournalMenu",
	&"CookingMenu",
	&"QuestOfferModal",
	&"CaravanModal",
	&"TitleScreen",
]

@onready var root_panel: Control = %Root
@onready var panel_box: PanelContainer = %Panel
@onready var title_label: Label = %TitleLabel
@onready var close_btn: BaseButton = %CloseBtn
@onready var session_portrait: TextureRect = %SessionPortrait
@onready var session_name_label: Label = %SessionNameLabel
@onready var session_loc_label: Label = %SessionLocLabel
@onready var session_meta_label: Label = %SessionMetaLabel
@onready var slot_preview_label: Label = %SlotPreviewLabel
@onready var to_title_btn: Button = %ToTitleBtn
@onready var resume_btn: Button = %ResumeBtn
@onready var slot_btn: Button = %SlotBtn
@onready var save_btn: Button = %SaveBtn
@onready var load_btn: Button = %LoadBtn
@onready var skin_btn: Button = %SkinBtn
@onready var relaxed_btn: Button = %RelaxedBtn
@onready var touch_btn: Button = %TouchBtn
@onready var aim_btn: Button = %AimBtn
@onready var quest_compass_btn: Button = %QuestCompassBtn
@onready var _minimap_btn: Button = %MinimapBtn
@onready var visual_quality_btn: Button = %VisualQualityBtn
@onready var camera_zoom_btn: Button = %CameraZoomBtn
@onready var fullscreen_btn: Button = %FullscreenBtn
@onready var music_vol_btn: Button = %MusicVolBtn
@onready var sfx_vol_btn: Button = %SfxVolBtn
@onready var music_bar: HudGradientBar = %MusicBar
@onready var sfx_bar: HudGradientBar = %SfxBar
@onready var _start_story_btn: Button = %StartStoryBtn

var _portrait_atlas: AtlasTexture = null
var _open_tween: Tween = null


## Memformat teks pratinjau ringkas slot simpanan dari SaveService.get_slot_summary().
static func format_slot_preview(slot: int, info: Dictionary) -> String:
	if not bool(info.get("exists", false)):
		return "Slot %d · %s" % [slot, TranslationServer.translate("ui_slot_empty")]
	var lv: int = maxi(1, int(info.get("level", 1)))
	var loc: String = str(info.get("location_name", ""))
	if loc.is_empty():
		loc = SaveService.map_display_name(str(info.get("location", GameStateStore.DEFAULT_MAP)))
	var bak: String = " [Cadangan]" if bool(info.get("from_backup", false)) else ""
	return "Slot %d · Lv.%d %s%s" % [slot, lv, loc, bak]


## Memformat baris meta sesi (emas, hari, dan jam) dengan glyph aman lumina_pixel.fnt.
static func format_session_meta(gold: int, world_day: int, world_hour: float) -> String:
	var h: int = clampi(int(floorf(world_hour)), 0, 23)
	var m: int = clampi(int(floorf((world_hour - floorf(world_hour)) * 60.0)), 0, 59)
	return "%d G · H%d %02d:%02d" % [maxi(0, gold), maxi(1, world_day), h, m]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	var face_at: AtlasTexture = AtlasTexture.new()
	var init_skin: String = GameStateStore.ref.get_player_rig_skin() if GameStateStore.ref != null else MC_PIXEL_SKIN
	var init_tex: Texture2D = GameStateStore.get_hero_sheet_for_skin(init_skin)
	face_at.atlas = init_tex if init_tex != null else HERO_TEX_SLAVE
	face_at.region = PixelKitRig.get_skin_portrait_rect(init_skin)
	_portrait_atlas = face_at
	session_portrait.texture = _portrait_atlas

	_apply_compact_button_styles()
	GrimoireOrnaments.attach_panel_vines(root_panel, panel_box, true)

	resume_btn.pressed.connect(_close)
	close_btn.pressed.connect(_close)
	slot_btn.pressed.connect(_on_cycle_slot)
	to_title_btn.pressed.connect(_on_return_to_title)
	save_btn.pressed.connect(_on_save)
	load_btn.pressed.connect(_on_load)
	skin_btn.pressed.connect(_on_switch_skin)
	relaxed_btn.pressed.connect(_on_toggle_relaxed)
	touch_btn.pressed.connect(_on_toggle_touch)
	aim_btn.pressed.connect(_on_toggle_aim)
	quest_compass_btn.pressed.connect(_on_toggle_quest_compass)
	_minimap_btn.pressed.connect(_on_toggle_minimap)
	visual_quality_btn.pressed.connect(_on_toggle_visual_quality)
	camera_zoom_btn.pressed.connect(_on_toggle_camera_zoom)
	fullscreen_btn.pressed.connect(_on_toggle_fullscreen)
	music_vol_btn.pressed.connect(_on_cycle_music_vol)
	sfx_vol_btn.pressed.connect(_on_cycle_sfx_vol)
	_start_story_btn.pressed.connect(_on_start_story)

	if EventsBus.ref != null:
		EventsBus.ref.skin_changed.connect(_on_skin_changed)
	_refresh_labels()


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.skin_changed.is_connected(_on_skin_changed):
		EventsBus.ref.skin_changed.disconnect(_on_skin_changed)


func _on_skin_changed(_id: StringName) -> void:
	if visible:
		_refresh_labels()


func _apply_compact_button_styles() -> void:
	var compact_styles: Dictionary = {}
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		var base_sb: StyleBox = get_theme_stylebox(st, "Button")
		if base_sb != null:
			var dup_sb: StyleBox = base_sb.duplicate()
			dup_sb.content_margin_left = 6.0
			dup_sb.content_margin_right = 6.0
			dup_sb.content_margin_top = 3.5 if st == "pressed" else 3.0
			dup_sb.content_margin_bottom = 2.0 if st == "pressed" else 3.0
			compact_styles[st] = dup_sb
	if compact_styles.is_empty():
		return
	var targets: Array[Button] = [
		_start_story_btn, slot_btn, save_btn, load_btn, to_title_btn,
		skin_btn, relaxed_btn, touch_btn, aim_btn, quest_compass_btn,
		_minimap_btn, visual_quality_btn, camera_zoom_btn, fullscreen_btn, music_vol_btn, sfx_vol_btn,
	]
	for btn: Button in targets:
		if btn == null:
			continue
		for st: String in compact_styles.keys():
			btn.add_theme_stylebox_override(st, compact_styles[st] as StyleBox)


func _has_blocking_ui_open() -> bool:
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return true
	if StoryManager.ref != null and StoryManager.ref.is_modal_open():
		return true
	var ui_layer: Node = get_parent()
	if ui_layer != null:
		for modal_name: StringName in BLOCKING_MODAL_NAMES:
			var modal_node: CanvasItem = ui_layer.get_node_or_null(NodePath(modal_name)) as CanvasItem
			if modal_node != null and modal_node.visible:
				return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo:
			var is_f11: bool = kev.keycode == KEY_F11
			var is_alt_enter: bool = (kev.keycode == KEY_ENTER or kev.keycode == KEY_KP_ENTER) and kev.alt_pressed
			var is_mac_fs: bool = kev.keycode == KEY_F and kev.meta_pressed and kev.ctrl_pressed
			if is_f11 or is_alt_enter or is_mac_fs:
				get_viewport().set_input_as_handled()
				_on_toggle_fullscreen()
				return
	var scene_busy: bool = SceneService.ref != null and SceneService.ref.is_busy()
	# Saat DialogueBox aktif, tahan pintasan modal/jeda agar tidak menumpuk di atas dialog.
	if not visible and DialogueBox.ref != null and DialogueBox.ref.is_open():
		if (
			event.is_action_pressed(&"pause")
			or event.is_action_pressed(&"inventory")
			or event.is_action_pressed(&"journal")
			or event.is_action_pressed(&"world_map")
		):
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed(&"pause") and not scene_busy:
		if visible:
			get_viewport().set_input_as_handled()
			_close()
		elif not get_tree().paused and not _has_blocking_ui_open():
			get_viewport().set_input_as_handled()
			_open()
	elif visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _open() -> void:
	_refresh_labels()
	visible = true
	if get_tree() != null:
		get_tree().paused = true
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_play_open_tween()
	resume_btn.grab_focus()


func _play_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	if root_panel == null:
		return
	root_panel.pivot_offset = root_panel.custom_minimum_size * 0.5
	if DisplayServer.get_name() == "headless":
		root_panel.scale = Vector2.ONE
		root_panel.modulate.a = 1.0
		return
	root_panel.scale = Vector2(0.94, 0.94)
	root_panel.modulate.a = 0.0
	_open_tween = create_tween()
	_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_open_tween.set_parallel(true)
	_open_tween.tween_property(root_panel, "scale", Vector2.ONE, TWEEN_DUR).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_open_tween.tween_property(root_panel, "modulate:a", 1.0, TWEEN_DUR * 0.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _close() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	if not visible:
		return
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	visible = false
	if get_tree() != null:
		get_tree().paused = false


func _apply_toggle_tint(btn: Button, is_on: bool) -> void:
	if btn == null:
		return
	btn.add_theme_color_override("font_color", COL_TOGGLE_ON if is_on else COL_TOGGLE_OFF)


func _refresh_labels() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	title_label.text = tr("ui_pause_title")
	to_title_btn.text = tr("ui_to_title")
	resume_btn.text = tr("ui_resume")

	if _portrait_atlas != null:
		var skin_name: String = gs.get_player_rig_skin()
		var tex: Texture2D = GameStateStore.get_hero_sheet_for_skin(skin_name)
		_portrait_atlas.atlas = tex if tex != null else (HERO_TEX_MC2 if gs.skin_id == &"mc2" else HERO_TEX_SLAVE)
		_portrait_atlas.region = PixelKitRig.get_skin_portrait_rect(skin_name)
	var p_name: String = gs.player_name if not gs.player_name.is_empty() else "Arka"
	session_name_label.text = "%s · %s%d" % [p_name, tr("ui_level"), gs.level]
	session_loc_label.text = SaveService.map_display_name(gs.current_map)
	session_meta_label.text = format_session_meta(gs.gold, gs.world_day, gs.world_hour)

	var cur_slot: int = SaveService.ref.active_slot if SaveService.ref != null else 1
	var slot_info: Dictionary = SaveService.ref.get_slot_summary(cur_slot) if SaveService.ref != null else {"exists": false}
	var has_cur: bool = bool(slot_info.get("exists", false))
	slot_btn.text = "Slot %d%s" % [cur_slot, "*" if has_cur else ""]
	slot_preview_label.text = format_slot_preview(cur_slot, slot_info)
	save_btn.text = tr("ui_save_short")
	load_btn.text = tr("ui_load_short")

	var preset: Dictionary = GameStateStore.get_hero_preset(gs.hero_preset_id)
	var hero_label: String = str(preset.get("name", "Arka Asli"))
	if gs.hero_preset_id == GameStateStore.DEFAULT_HERO_PRESET and gs.skin_id == &"mc2_slave":
		hero_label = tr("ui_skin_mc2_slave")
	skin_btn.text = tr("ui_switch_skin") % hero_label

	var touch_on: bool = gs.is_touch_enabled()
	relaxed_btn.text = tr("ui_relaxed_mode") % tr("ui_on" if gs.relaxed_mode else "ui_off")
	touch_btn.text = tr("ui_touch_controls") % tr("ui_on" if touch_on else "ui_off")
	aim_btn.text = tr("ui_aim_assist") % tr("ui_on" if gs.aim_assist else "ui_off")
	quest_compass_btn.text = tr("ui_quest_compass") % tr("ui_on" if gs.quest_compass else "ui_off")
	_minimap_btn.text = tr("ui_minimap_toggle") % tr("ui_on" if gs.show_minimap else "ui_off")
	visual_quality_btn.text = tr("ui_visual_quality") % tr("ui_quality_high" if gs.visual_quality_high else "ui_quality_low")
	camera_zoom_btn.text = tr("ui_camera_zoom") % tr("ui_cam_wide" if gs.camera_wide else "ui_cam_close")
	var is_fs: bool = _is_fullscreen()
	fullscreen_btn.text = "Layar Penuh: %s" % tr("ui_on" if is_fs else "ui_off")

	music_vol_btn.text = tr("ui_music_vol") % ("%d%%" % roundi(gs.music_volume * 100.0))
	sfx_vol_btn.text = tr("ui_sfx_vol") % ("%d%%" % roundi(gs.sfx_volume * 100.0))
	music_bar.set_ratios(gs.music_volume, gs.music_volume)
	sfx_bar.set_ratios(gs.sfx_volume, gs.sfx_volume)

	_apply_toggle_tint(relaxed_btn, gs.relaxed_mode)
	_apply_toggle_tint(touch_btn, touch_on)
	_apply_toggle_tint(aim_btn, gs.aim_assist)
	_apply_toggle_tint(quest_compass_btn, gs.quest_compass)
	_apply_toggle_tint(_minimap_btn, gs.show_minimap)
	_apply_toggle_tint(visual_quality_btn, gs.visual_quality_high)
	_apply_toggle_tint(camera_zoom_btn, gs.camera_wide)
	_apply_toggle_tint(fullscreen_btn, is_fs)
	_apply_toggle_tint(music_vol_btn, gs.music_volume > 0.01)
	_apply_toggle_tint(sfx_vol_btn, gs.sfx_volume > 0.01)

	_start_story_btn.text = tr("ui_start_prolog")
	_start_story_btn.visible = gs.story_stage == 0


func _on_cycle_slot() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if SaveService.ref != null:
		SaveService.ref.active_slot = (SaveService.ref.active_slot % SaveService.MAX_SLOTS) + 1
	_refresh_labels()


func _on_return_to_title() -> void:
	_close()
	var ui_layer: Node = get_parent()
	if ui_layer != null:
		var ts: TitleScreen = ui_layer.get_node_or_null(^"TitleScreen") as TitleScreen
		if ts != null:
			ts.open_title()


func _on_save() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	var slot: int = SaveService.ref.active_slot if SaveService.ref != null else 1
	if SaveService.ref != null and SaveService.ref.save_slot(slot):
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("%s (Slot %d)" % [tr("msg_saved"), slot])
	elif EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_save_failed"))
	_refresh_labels()


func _on_load() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if SaveService.ref == null:
		return
	var slot: int = SaveService.ref.active_slot
	if not SaveService.ref.has_slot(slot):
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_no_save"))
		return
	if not SaveService.ref.load_slot(slot):
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_load_failed"))
		return
	_close()
	if EventsBus.ref != null:
		if SaveService.ref.last_load_recovered_from_backup:
			EventsBus.ref.notification_requested.emit("Data dipulihkan dari cadangan (Slot %d)" % slot)
		else:
			EventsBus.ref.notification_requested.emit("%s (Slot %d)" % [tr("msg_loaded"), slot])
	if SceneService.ref != null and GameStateStore.ref != null:
		SceneService.ref.change_map(GameStateStore.ref.current_map, GameStateStore.ref.spawn_id, true)


func _on_switch_skin() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if gs.hero_preset_id == GameStateStore.DEFAULT_HERO_PRESET and gs.skin_id == &"mc2":
		gs.toggle_skin()
	else:
		var presets: Array[Dictionary] = GameStateStore.HERO_PRESETS
		var cur_idx: int = 0
		for i: int in presets.size():
			if (presets[i]["id"] as StringName) == gs.hero_preset_id:
				cur_idx = i
				break
		var next_idx: int = (cur_idx + 1) % maxi(1, presets.size())
		var next_id: StringName = presets[next_idx]["id"] as StringName
		if next_id == GameStateStore.DEFAULT_HERO_PRESET:
			gs.skin_id = &"mc2"
		gs.set_hero_preset(next_id)
	_refresh_labels()


func _on_toggle_relaxed() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.toggle_relaxed_mode()
	_refresh_labels()


func _on_toggle_aim() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.toggle_aim_assist()
	_refresh_labels()


func _on_toggle_quest_compass() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.toggle_quest_compass()
	_refresh_labels()


func _on_toggle_minimap() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.toggle_minimap()
	_refresh_labels()


func _on_toggle_visual_quality() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.toggle_visual_quality()
	_refresh_labels()


func _on_toggle_camera_zoom() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.toggle_camera_wide()
	_refresh_labels()


func _on_toggle_touch() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.toggle_touch_controls()
	_refresh_labels()


func _is_fullscreen() -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	var mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func _on_toggle_fullscreen() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if _is_fullscreen():
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_refresh_labels()


func _next_vol_step(cur: float) -> float:
	if cur >= 0.9:
		return 0.0
	if cur >= 0.4:
		return 1.0
	return 0.5


func _on_cycle_music_vol() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.set_music_volume(_next_vol_step(GameStateStore.ref.music_volume))
	_refresh_labels()


func _on_cycle_sfx_vol() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.set_sfx_volume(_next_vol_step(GameStateStore.ref.sfx_volume))
	_refresh_labels()


func _on_start_story() -> void:
	_close()
	if StoryManager.ref != null:
		StoryManager.ref.start_prolog()
