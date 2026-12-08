class_name JournalMenu
extends Control

const TAB_ORDER: Array[String] = ["story", "quests", "skills", "craft", "bestiary"]
const SCROLL_STEP: int = 36
const TWEEN_DUR: float = 0.12

const FISH_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_item_fish.png")
const BOOK_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_book.png")
const SCROLL_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_scroll.png")
const MAP_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_map.png")
const GEAR_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_gear.png")
const POTION_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_potion.png")
const COIN_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_coin.png")

const COL_INK: Color = Color(0.137, 0.110, 0.102, 1.0)
const COL_MUTED: Color = Color(0.353, 0.302, 0.361, 1.0)
const COL_GAIN: Color = Color(0.122, 0.302, 0.361, 1.0)
const COL_LOSS: Color = Color(0.686, 0.212, 0.184, 1.0)
const COL_GOLD_INK: Color = Color(0.478, 0.322, 0.098, 1.0)
const COL_MP_INK: Color = Color(0.16, 0.35, 0.62, 1.0)
const COL_DIM_SIL: Color = Color(0.08, 0.06, 0.08, 0.85)

static var _portrait_cache: Dictionary = {}

@onready var root_panel: Control = %Root
@onready var panel_box: PanelContainer = %Panel
@onready var title_label: Label = %TitleLabel
@onready var close_btn: BaseButton = %CloseBtn
@onready var tab_story: Button = %StoryTab
@onready var tab_quests: Button = %QuestsTab
@onready var tab_skills: Button = %SkillsTab
@onready var tab_craft: Button = %CraftTab
@onready var tab_bestiary: Button = %BestiaryTab
@onready var summary_icon: TextureRect = %SummaryIcon
@onready var summary_label: Label = %SummaryLabel
@onready var hint_label: Label = %HintLabel
@onready var scroll_box: ScrollContainer = %Scroll
@onready var list_box: VBoxContainer = %ListBox

var _tab: String = "quests"
var _quest_filter: StringName = &"all"
var _codex_filter: StringName = &"all"
var _open_tween: Tween = null


## Menghitung rasio penguasaan jurus (0.0 .. 1.0) menuju Tingkat 3 (25 penggunaan).
static func skill_mastery_ratio(uses: int) -> float:
	if uses <= 0:
		return 0.0
	return clampf(float(uses) / 25.0, 0.0, 1.0)


## Menghitung rasio kemajuan ikatan sekutu (0.0 .. 1.0) menuju poin maksimal 100.
static func bond_progress_ratio(pts: int) -> float:
	if pts <= 0:
		return 0.0
	return clampf(float(pts) / 100.0, 0.0, 1.0)


## Mengambil & men-cache tekstur potret 22x22 sekutu dari sheet NPC masing-masing.
static func ally_portrait(ally: Dictionary) -> Texture2D:
	var aid: StringName = ally.get("id", &"") as StringName
	if aid != &"" and _portrait_cache.has(aid):
		return _portrait_cache[aid] as Texture2D
	var sp_path: String = str(ally.get("sprite_path", ""))
	if sp_path.is_empty() or not ResourceLoader.exists(sp_path):
		return null
	var sheet: Texture2D = ResourceLoader.load(sp_path) as Texture2D
	var portrait: Texture2D = DialogueBox.portrait_from_sheet(sheet)
	if aid != &"" and portrait != null:
		_portrait_cache[aid] = portrait
	return portrait


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	if scroll_box != null:
		scroll_box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	title_label.text = tr("ui_journal")
	close_btn.tooltip_text = tr("ui_close")
	tab_story.text = tr("ui_tab_story")
	tab_quests.text = tr("ui_tab_quests")
	tab_skills.text = tr("ui_tab_skills")
	tab_craft.text = tr("ui_tab_craft")
	tab_bestiary.text = tr("ui_tab_bestiary")

	close_btn.pressed.connect(_close)
	tab_story.pressed.connect(func() -> void: _switch_tab("story"))
	tab_quests.pressed.connect(func() -> void: _switch_tab("quests"))
	tab_skills.pressed.connect(func() -> void: _switch_tab("skills"))
	tab_craft.pressed.connect(func() -> void: _switch_tab("craft"))
	tab_bestiary.pressed.connect(func() -> void: _switch_tab("bestiary"))

	if GameStateStore.ref != null and StoryDatabase.is_story_active(GameStateStore.ref.story_stage):
		_tab = "story"
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.connect(_rebuild_if_open)
		EventsBus.ref.skill_changed.connect(_on_skill_changed)
		EventsBus.ref.inventory_changed.connect(_rebuild_if_open)
		EventsBus.ref.forge_craft_requested.connect(_on_forge_craft_requested)
		EventsBus.ref.arcane_study_requested.connect(_on_arcane_study_requested)
		EventsBus.ref.homestead_changed.connect(_rebuild_if_open)
		EventsBus.ref.touch_controls_toggled.connect(_on_touch_toggled)
	GrimoireOrnaments.attach_panel_vines(root_panel, panel_box, true)
	_update_hint()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.quest_updated.is_connected(_rebuild_if_open):
			EventsBus.ref.quest_updated.disconnect(_rebuild_if_open)
		if EventsBus.ref.skill_changed.is_connected(_on_skill_changed):
			EventsBus.ref.skill_changed.disconnect(_on_skill_changed)
		if EventsBus.ref.inventory_changed.is_connected(_rebuild_if_open):
			EventsBus.ref.inventory_changed.disconnect(_rebuild_if_open)
		if EventsBus.ref.forge_craft_requested.is_connected(_on_forge_craft_requested):
			EventsBus.ref.forge_craft_requested.disconnect(_on_forge_craft_requested)
		if EventsBus.ref.arcane_study_requested.is_connected(_on_arcane_study_requested):
			EventsBus.ref.arcane_study_requested.disconnect(_on_arcane_study_requested)
		if EventsBus.ref.homestead_changed.is_connected(_rebuild_if_open):
			EventsBus.ref.homestead_changed.disconnect(_rebuild_if_open)
		if EventsBus.ref.touch_controls_toggled.is_connected(_on_touch_toggled):
			EventsBus.ref.touch_controls_toggled.disconnect(_on_touch_toggled)


func _on_skill_changed(_s: StringName) -> void:
	_rebuild_if_open()


func _on_touch_toggled(_on: bool) -> void:
	_update_hint()


func _is_title_screen_open() -> bool:
	var ui_layer: Node = get_parent()
	if ui_layer == null:
		return false
	var ts: CanvasItem = ui_layer.get_node_or_null(^"TitleScreen") as CanvasItem
	return ts != null and ts.visible


func _can_open_journal() -> bool:
	if get_tree() != null and get_tree().paused:
		return false
	if _is_title_screen_open():
		return false
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return false
	if StoryManager.ref != null and (StoryManager.ref.is_modal_open() or StoryManager.ref.is_in_cutscene()):
		return false
	return true


func _unhandled_input(event: InputEvent) -> void:
	var scene_busy: bool = SceneService.ref != null and SceneService.ref.is_busy()
	if event.is_action_pressed(&"journal") and not scene_busy:
		if _is_title_screen_open():
			return
		if visible:
			get_viewport().set_input_as_handled()
			_close()
		elif _can_open_journal():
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
			if kev.keycode == KEY_Q:
				get_viewport().set_input_as_handled()
				_cycle_tab(-1)
				return
			if kev.keycode == KEY_E:
				get_viewport().set_input_as_handled()
				_cycle_tab(1)
				return
			if kev.keycode == KEY_W:
				get_viewport().set_input_as_handled()
				_scroll_by(-SCROLL_STEP)
				return
			if kev.keycode == KEY_S:
				get_viewport().set_input_as_handled()
				_scroll_by(SCROLL_STEP)
				return
	elif event is InputEventJoypadButton:
		var jev: InputEventJoypadButton = event as InputEventJoypadButton
		if jev.pressed:
			if jev.button_index == JOY_BUTTON_LEFT_SHOULDER:
				get_viewport().set_input_as_handled()
				_cycle_tab(-1)
				return
			if jev.button_index == JOY_BUTTON_RIGHT_SHOULDER:
				get_viewport().set_input_as_handled()
				_cycle_tab(1)
				return

	if event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"move_up"):
		get_viewport().set_input_as_handled()
		_scroll_by(-SCROLL_STEP)
	elif event.is_action_pressed(&"ui_down") or event.is_action_pressed(&"move_down"):
		get_viewport().set_input_as_handled()
		_scroll_by(SCROLL_STEP)


func _open() -> void:
	visible = true
	if get_tree() != null:
		get_tree().paused = true
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if scroll_box != null:
		scroll_box.scroll_vertical = 0
	_update_hint()
	_rebuild()
	_play_open_tween()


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


func _switch_tab(t: String) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_tab = t
	if scroll_box != null:
		scroll_box.scroll_vertical = 0
	_rebuild()


func _cycle_tab(step: int) -> void:
	var cur: int = TAB_ORDER.find(_tab)
	if cur < 0:
		cur = 0
	var nxt: int = (cur + step + TAB_ORDER.size()) % TAB_ORDER.size()
	_switch_tab(TAB_ORDER[nxt])


func _scroll_by(delta_y: int) -> void:
	if scroll_box == null:
		return
	scroll_box.scroll_vertical = maxi(0, scroll_box.scroll_vertical + delta_y)


func _update_hint() -> void:
	if hint_label == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	hint_label.visible = gs == null or not gs.is_touch_enabled()


func _on_forge_craft_requested() -> void:
	if visible:
		_tab = "craft"
		if scroll_box != null:
			scroll_box.scroll_vertical = 0
		_rebuild()
		return
	if (get_tree() != null and get_tree().paused) or (DialogueBox.ref != null and DialogueBox.ref.is_open()):
		return
	_tab = "craft"
	_open()


func _on_arcane_study_requested() -> void:
	if visible:
		_tab = "skills"
		if scroll_box != null:
			scroll_box.scroll_vertical = 0
		_rebuild()
		return
	if (get_tree() != null and get_tree().paused) or (DialogueBox.ref != null and DialogueBox.ref.is_open()):
		return
	_tab = "skills"
	_open()


func _rebuild_if_open() -> void:
	if visible:
		_rebuild()


func _update_tab_styles() -> void:
	tab_story.theme_type_variation = &"TabOn" if _tab == "story" else &"TabOff"
	tab_quests.theme_type_variation = &"TabOn" if _tab == "quests" else &"TabOff"
	tab_skills.theme_type_variation = &"TabOn" if _tab == "skills" else &"TabOff"
	tab_craft.theme_type_variation = &"TabOn" if _tab == "craft" else &"TabOff"
	tab_bestiary.theme_type_variation = &"TabOn" if _tab == "bestiary" else &"TabOff"


func _update_sub_header(gs: GameStateStore, snap: Dictionary) -> void:
	summary_icon.visible = false
	match _tab:
		"story":
			var st_entry: Dictionary = StoryDatabase.get_stage_for(gs.story_stage, gs.flags)
			var blessed: int = 0
			for ally: Dictionary in BondDatabase.ALLIES:
				if gs.get_bond_rank(ally["id"] as StringName) >= 2:
					blessed += 1
			summary_label.text = "%s · Sekutu %d/%d" % [str(st_entry.get("chapter_title", "")), blessed, BondDatabase.ALLIES.size()]
		"quests":
			var ready_cnt: int = 0
			var total_q: int = QuestDatabase.QUESTS.size()
			for q: Dictionary in QuestDatabase.QUESTS:
				var qid: StringName = q["id"] as StringName
				if not gs.claimed_quests.has(qid) and QuestDatabase.is_completed(q, snap):
					ready_cnt += 1
			summary_label.text = "Selesai %d/%d · Siap Klaim: %d" % [gs.claimed_quests.size(), total_q, ready_cnt]
		"skills":
			var act_sk: Dictionary = SkillDatabase.get_skill(gs.active_skill_id)
			var act_name: String = tr(String(act_sk.get("name_key", "skill_fire")))
			summary_label.text = "Jurus %d/%d · Aktif: %s" % [gs.learned_skills.size(), SkillDatabase.SKILLS.size(), act_name]
		"craft":
			summary_icon.visible = true
			summary_icon.texture = COIN_ICON_TEX
			summary_label.text = "%d %s · Markas %d/%d" % [gs.gold, tr("ui_gold"), gs.homestead_upgrades.size(), HomesteadDatabase.UPGRADES.size()]
		"bestiary":
			var mon_found: int = BestiaryDatabase.discovered_count(gs)
			var mon_total: int = BestiaryDatabase.ENTRIES.size()
			var fish_found: int = gs.caught_fish_species.size()
			var fish_total: int = AnglerDatabase.SPECIES.size()
			var atlas_found: int = RegionCodexDatabase.visited_count(gs)
			var atlas_total: int = RegionCodexDatabase.ENTRIES.size()
			summary_label.text = "Monster %d/%d · Ikan %d/%d · Atlas %d/%d" % [mon_found, mon_total, fish_found, fish_total, atlas_found, atlas_total]


func _rebuild() -> void:
	_update_tab_styles()
	for ch: Node in list_box.get_children():
		list_box.remove_child(ch)
		ch.queue_free()
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var snap: Dictionary = gs.quest_snapshot()
	_update_sub_header(gs, snap)

	if _tab == "story":
		_build_story_tab(gs)
	elif _tab == "quests":
		_build_quests_three_layer_tab(gs, snap)
	elif _tab == "skills":
		_build_skills_tab(gs)
	elif _tab == "bestiary":
		_build_bestiary_tab(gs)
	else:
		_build_craft_tab(gs)


func _build_story_tab(gs: GameStateStore) -> void:
	_add_section_header(tr("ui_story_header"))
	var st_entry: Dictionary = StoryDatabase.get_stage_for(gs.story_stage, gs.flags)
	var st_title: String = "%s · %s" % [str(st_entry.get("chapter_title", "")), str(st_entry.get("stage_title", ""))]
	var st_body: String = "%s: %s\n%s: %s\n%s: %s" % [
		tr("ui_story_immediate"),
		StoryDatabase.format_text(str(st_entry.get("immediate", "")), gs.player_name),
		tr("ui_story_midterm"),
		StoryDatabase.format_text(str(st_entry.get("midterm", "")), gs.player_name),
		tr("ui_story_longterm"),
		StoryDatabase.format_text(str(st_entry.get("longterm", "")), gs.player_name),
	]
	_add_card_row(st_title, st_body, {
		"highlight": true,
		"icon": BOOK_ICON_TEX,
		"icon_box_size": Vector2(24, 24),
		"icon_size": 18,
		"tag_text": "Bab Aktif",
		"tag_tone": &"gold",
	})

	var lore_list: Array[Dictionary] = StoryDatabase.unlocked_lore(gs.story_stage, gs.flags, gs.player_name)
	if not lore_list.is_empty():
		_add_section_header("%s (%d/%d)" % [tr("ui_lore_header"), lore_list.size(), StoryDatabase.LORE_ENTRIES.size()])
		for le: Dictionary in lore_list:
			_add_card_row(str(le.get("title", "")), str(le.get("body", "")), {
				"icon": SCROLL_ICON_TEX,
				"icon_box_size": Vector2(22, 22),
				"icon_size": 16,
				"tag_text": "Lore",
				"tag_tone": &"lavender",
			})

	var disc_list: Array[Dictionary] = StoryDatabase.unlocked_discovery_lore(gs.flags, gs.player_name)
	if not disc_list.is_empty():
		_add_section_header("%s (%d/%d)" % [tr("ui_discovery_lore_header"), disc_list.size(), StoryDatabase.DISCOVERY_LORE_ENTRIES.size()])
		for de: Dictionary in disc_list:
			_add_card_row(str(de.get("title", "")), str(de.get("body", "")), {
				"icon": SCROLL_ICON_TEX,
				"icon_box_size": Vector2(22, 22),
				"icon_size": 16,
				"tag_text": "Temuan",
				"tag_tone": &"mist",
			})

	_build_bonds_section(gs)


func _build_bonds_section(gs: GameStateStore) -> void:
	_add_section_header(tr("ui_bonds_header"))
	for ally: Dictionary in BondDatabase.ALLIES:
		var aid: StringName = ally["id"] as StringName
		var pts: int = gs.get_bond_points(aid)
		var rnk: int = gs.get_bond_rank(aid)
		var next_th: int = BondDatabase.next_threshold(pts)
		var fav_id: StringName = ally["fav_item"] as StringName
		var alt_id: StringName = ally["alt_item"] as StringName
		var has_gift: bool = pts < 100 and (InventoryLogic.count_item(gs.inventory, fav_id) > 0 or InventoryLogic.count_item(gs.inventory, alt_id) > 0)
		var stars: String = "[%s%s]" % ["*".repeat(clampi(rnk, 0, 3)), ".".repeat(clampi(3 - rnk, 0, 3))]
		var title_str: String = "%s %s" % [tr(str(ally["name_key"])), stars]
		var meta_bond: String = "%s (%d/%d)" % [tr(BondDatabase.rank_title_key(rnk)), pts, next_th]
		var perk_txt: String = tr(str(ally.get("perk_key", "")))
		var perk_state: String = ("[%s] %s" % [tr("ui_active_skill"), perk_txt]) if rnk >= 2 else ("%s (%s)" % [perk_txt, tr("ui_bond_rank_2")])
		var desc_str: String = "%s (%s) · %s: %s / %s\n%s" % [
			tr(str(ally["role_key"])),
			tr(str(ally["home_key"])),
			tr("ui_bond_fav"),
			ItemDatabase.display_name(fav_id),
			ItemDatabase.display_name(alt_id),
			perk_state,
		]
		var btn_txt: String = tr("ui_bond_max") if pts >= 100 else tr("ui_bond_gift_btn")
		_add_card_row(title_str, desc_str, {
			"highlight": rnk >= 2,
			"icon": ally_portrait(ally),
			"icon_box_size": Vector2(28, 28),
			"icon_size": 22,
			"meta_right": meta_bond,
			"meta_color": COL_GAIN if rnk >= 2 else COL_MUTED,
			"title_color": COL_GAIN if rnk >= 3 else COL_INK,
			"progress": bond_progress_ratio(pts),
			"progress_color": "rose" if rnk >= 2 else "gold",
			"progress_label": "Ikatan %d/100" % pts,
			"tag_text": "Berkah" if rnk >= 2 else "Sekutu",
			"tag_tone": &"sage" if rnk >= 2 else &"lavender",
			"action_text": btn_txt,
			"disabled": not has_gift,
			"on_press": func() -> void: _on_give_bond_gift(aid, str(ally["name_key"])),
		})


func _on_give_bond_gift(ally_id: StringName, name_key: String) -> void:
	var res: Dictionary = GameStateStore.ref.give_bond_gift(ally_id)
	if bool(res.get("ok", false)):
		var old_r: int = int(res.get("old_rank", 0))
		var new_r: int = int(res.get("new_rank", 0))
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"level_up" if new_r > old_r else &"heal")
		if EventsBus.ref != null:
			if new_r > old_r:
				EventsBus.ref.notification_requested.emit(tr("msg_bond_rank_up") % [tr(name_key), tr(BondDatabase.rank_title_key(new_r))])
			else:
				EventsBus.ref.notification_requested.emit(tr("msg_bond_gifted") % tr(name_key))
		_rebuild()
	elif AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")


func _build_skills_tab(gs: GameStateStore) -> void:
	_add_section_header(tr("ui_tab_skills"))
	for sk: Dictionary in SkillDatabase.SKILLS:
		var sid: StringName = sk["id"] as StringName
		var learned: bool = gs.learned_skills.has(sid)
		var is_act: bool = gs.active_skill_id == sid
		var uses: int = int(gs.skill_uses.get(String(sid), 0))
		var tier: int = gs.skill_tier(sid)
		var mp_cost: int = int(sk.get("mp_cost", 0))
		var title_txt: String = tr(String(sk["name_key"]))
		var meta_mp: String = "MP %d" % mp_cost
		var sub: String = "%s" % tr(String(sk["desc_key"])) if learned else ("%s (%s)" % [tr(String(sk["desc_key"])), tr(String(sk["where_key"]))])
		var elem_spec: Array = ["Jurus", &"sage"]
		match sid:
			&"fire":
				elem_spec = ["Api", &"coral"]
			&"venom":
				elem_spec = ["Racun", &"lavender"]
			&"nova":
				elem_spec = ["Es", &"mist"]
			&"heal":
				elem_spec = ["Pulih", &"sage"]
			&"holy":
				elem_spec = ["Cahaya", &"gold"]
		var prog_lbl: String = ""
		if learned:
			if tier >= 3:
				prog_lbl = "Tk.3 Maks (%d pakai)" % uses
			else:
				var next_cap: int = 10 if tier == 1 else 25
				prog_lbl = "Tk.%d -> Tk.%d (%d/%d)" % [tier, tier + 1, uses, next_cap]
		var btn_txt: String = "" if (is_act or not learned) else tr("ui_equip_skill")
		var sk_icon: Texture2D = SpellBar.ICONS.get(sid, SpellBar.LOCK_TEX) as Texture2D
		_add_card_row(title_txt, sub, {
			"highlight": is_act,
			"icon": sk_icon if learned else SpellBar.LOCK_TEX,
			"icon_box_size": Vector2(24, 24),
			"icon_size": 18,
			"icon_tint": Color.WHITE if learned else Color(0.55, 0.50, 0.45, 0.72),
			"title_color": COL_INK if is_act else (COL_INK if learned else COL_MUTED),
			"meta_right": meta_mp,
			"meta_color": Color(0.345, 0.302, 0.431, 1.0),
			"progress": skill_mastery_ratio(uses) if learned else 0.0,
			"progress_color": "blue" if learned else "gold",
			"progress_label": prog_lbl if learned else "Terkunci",
			"tag_text": String(elem_spec[0]),
			"tag_tone": elem_spec[1] as StringName,
			"action_text": btn_txt,
			"disabled": (not learned) or is_act,
			"on_press": func() -> void: _on_equip_skill(sid),
			"card_modulate": Color.WHITE if learned else Color(1.0, 1.0, 1.0, 0.78),
		})
	_build_archetypes_section(gs)
	_build_tome_study_section(gs)


func _build_archetypes_section(gs: GameStateStore) -> void:
	_add_section_header(tr("ui_arch_header"))
	for arch: Dictionary in ArchetypeDatabase.ARCHETYPES:
		var aid: StringName = arch["id"] as StringName
		var unlocked: bool = ArchetypeDatabase.is_unlocked(aid, gs.learned_skills)
		var is_act: bool = gs.active_archetype_id == aid
		var btn_txt: String = "" if (is_act or not unlocked) else tr("ui_equip_skill")
		var title_txt: String = tr(String(arch["name_key"]))
		_add_card_row(title_txt, tr(String(arch["desc_key"])), {
			"highlight": is_act,
			"icon": BOOK_ICON_TEX,
			"icon_box_size": Vector2(22, 22),
			"icon_size": 16,
			"icon_tint": Color.WHITE if unlocked else Color(0.55, 0.5, 0.45, 0.65),
			"title_color": COL_INK,
			"tag_text": "Aktif" if is_act else ("Siap" if unlocked else "Terkunci"),
			"tag_tone": &"sage" if is_act else (&"gold" if unlocked else &"lavender"),
			"action_text": btn_txt,
			"disabled": (not unlocked) or is_act,
			"on_press": func() -> void: _on_select_archetype(aid),
			"card_modulate": Color.WHITE if unlocked else Color(1.0, 1.0, 1.0, 0.78),
		})


func _on_select_archetype(aid: StringName) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if GameStateStore.ref.set_active_archetype(aid):
		var a: Dictionary = ArchetypeDatabase.get_archetype(aid)
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_archetype_set") % tr(String(a["name_key"])))
		_rebuild()


func _build_tome_study_section(gs: GameStateStore) -> void:
	_add_section_header(tr("ui_tome_study_header"))
	var act_id: StringName = gs.active_skill_id
	var sk: Dictionary = SkillDatabase.get_skill(act_id)
	if sk.is_empty():
		return
	var sk_name: String = tr(String(sk["name_key"]))
	var tier: int = gs.skill_tier(act_id)
	var uses: int = int(gs.skill_uses.get(String(act_id), 0))
	if tier >= 3:
		_add_card_row("%s · %s" % [tr("ui_tome_study_title"), sk_name], tr("ui_tome_study_max_desc"), {
			"highlight": true,
			"icon": BOOK_ICON_TEX,
			"icon_box_size": Vector2(24, 24),
			"icon_size": 14,
			"progress": 1.0,
			"progress_color": "blue",
			"progress_label": "Tk.3 Maks",
			"action_text": tr("ui_bond_max"),
			"disabled": true,
		})
		return
	var have_sh: int = InventoryLogic.count_item(gs.inventory, &"shard")
	var need_eth: int = gs.tome_ether_cost()
	var cost_str: String = "%s %d/1" % [ItemDatabase.display_name(&"shard"), have_sh]
	if need_eth > 0:
		var have_eth: int = InventoryLogic.count_item(gs.inventory, &"ether")
		cost_str += " · %s %d/%d" % [ItemDatabase.display_name(&"ether"), have_eth, need_eth]
	var can_study: bool = gs.can_study_skill_tome(act_id)
	var desc_t: String = "%s (%s)\n%s" % [tr("ui_tome_study_desc"), tr("ui_tier_label") % [tier, uses], cost_str]
	_add_card_row("%s · %s" % [tr("ui_tome_study_title"), sk_name], desc_t, {
		"highlight": true,
		"icon": BOOK_ICON_TEX,
		"icon_box_size": Vector2(24, 24),
		"icon_size": 14,
		"desc_color": COL_GAIN if can_study else COL_LOSS,
		"progress": skill_mastery_ratio(uses),
		"progress_color": "blue",
		"progress_label": "Penguasaan %d/25" % mini(uses, 25),
		"action_text": tr("ui_tome_study_btn"),
		"disabled": not can_study,
		"on_press": func() -> void: _on_study_tome(act_id, sk_name),
	})


func _on_study_tome(sk_id: StringName, sk_name: String) -> void:
	var res: Dictionary = GameStateStore.ref.study_skill_tome(sk_id)
	if bool(res.get("ok", false)):
		var old_t: int = int(res.get("old_tier", 1))
		var new_t: int = int(res.get("new_tier", 1))
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"level_up" if new_t > old_t else &"heal")
		if EventsBus.ref != null:
			if new_t > old_t:
				EventsBus.ref.notification_requested.emit(tr("msg_skill_tier") % [sk_name, new_t])
			else:
				EventsBus.ref.notification_requested.emit(tr("msg_tome_studied") % sk_name)
		_rebuild()
	else:
		if AudioService.ref != null:
			AudioService.ref.play_ui_id(&"ui_click")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_craft_fail"))


func _build_craft_tab(gs: GameStateStore) -> void:
	_build_forge_upgrade_section(gs)
	_build_forge_rune_section(gs)
	_build_flask_blessing_section(gs)
	_build_homestead_section(gs)
	_add_section_header(tr("ui_tab_craft"))
	for r: Dictionary in CraftLogic.RECIPES:
		var rid: StringName = r["id"] as StringName
		var can_make: bool = CraftLogic.can_craft(gs.inventory, r)
		var res_id: StringName = r["result_id"] as StringName
		var already_owned: bool = (
			(ItemDatabase.has_weapon(res_id) and gs.owned_weapons.has(res_id))
			or (ItemDatabase.has_armor(res_id) and gs.owned_armors.has(res_id))
			or (CharmDatabase.has_charm(res_id) and gs.owned_charms.has(res_id))
		)
		var is_equipped: bool = (
			(ItemDatabase.has_weapon(res_id) and gs.equipped_weapon_id == res_id)
			or (ItemDatabase.has_armor(res_id) and gs.equipped_armor_id == res_id)
			or (CharmDatabase.has_charm(res_id) and gs.equipped_charm_id == res_id)
		)
		var parts: PackedStringArray = PackedStringArray()
		var need: Dictionary = r["ingredients"] as Dictionary
		for k: Variant in need.keys():
			var iid: StringName = StringName(str(k))
			parts.append("%s %d/%d" % [ItemDatabase.display_name(iid), InventoryLogic.count_item(gs.inventory, iid), int(need[k])])
		var craft_action_lbl: String = tr("ui_craft_btn") if not already_owned else (tr("ui_equipped") if is_equipped else tr("ui_owned"))
		_add_card_row(tr(String(r["name_key"])), ", ".join(parts), {
			"highlight": can_make and not already_owned,
			"icon": InventoryMenu.icon_for(res_id),
			"icon_box_size": Vector2(24, 24),
			"icon_size": 16,
			"title_color": COL_GAIN if already_owned else COL_INK,
			"desc_color": COL_MUTED if already_owned else (COL_GAIN if can_make else COL_LOSS),
			"action_text": craft_action_lbl,
			"disabled": already_owned or not can_make,
			"on_press": func() -> void: _on_craft(rid),
		})


func _build_forge_upgrade_section(gs: GameStateStore) -> void:
	if gs.owned_weapons.is_empty() and gs.owned_armors.is_empty():
		return
	_add_section_header(tr("ui_forge_upgrade_header"))

	for wid: StringName in gs.owned_weapons:
		var w: WeaponData = ItemDatabase.get_weapon(wid)
		var lv: int = gs.get_weapon_upgrade_level(wid)
		var disp: String = ForgeRuneDatabase.format_gear_name_with_rune(gs, CraftLogic.format_name_with_level(tr(w.name_key), lv), wid, "weapon")
		var is_eq: bool = gs.equipped_weapon_id == wid
		var eq_tag: String = "[Dipakai] " if is_eq else ""
		var prog_ratio: float = clampf(float(lv) / float(CraftLogic.MAX_FORGE_LEVEL), 0.0, 1.0)
		if lv >= CraftLogic.MAX_FORGE_LEVEL:
			_add_card_row(eq_tag + disp, tr("ui_forge_max_desc"), {
				"highlight": is_eq,
				"icon": InventoryMenu.icon_for(wid),
				"icon_box_size": Vector2(24, 24),
				"icon_size": 16,
				"title_color": COL_GAIN if is_eq else COL_INK,
				"progress": 1.0,
				"progress_color": "gold",
				"progress_label": "Tempa +%d/%d" % [lv, CraftLogic.MAX_FORGE_LEVEL],
				"action_text": tr("ui_bond_max"),
				"disabled": true,
			})
		else:
			var cost: Dictionary = CraftLogic.forge_upgrade_cost("weapon", lv)
			var can_up: bool = CraftLogic.can_forge_upgrade(gs.inventory, gs.gold, "weapon", lv)
			var desc_w: String = "+%d ATK · +2%% Kritis · %s" % [CraftLogic.WEAPON_ATK_PER_LV, CraftLogic.format_upgrade_cost(gs.inventory, cost)]
			_add_card_row(eq_tag + disp, desc_w, {
				"highlight": is_eq or can_up,
				"icon": InventoryMenu.icon_for(wid),
				"icon_box_size": Vector2(24, 24),
				"icon_size": 16,
				"title_color": COL_GAIN if is_eq else COL_INK,
				"desc_color": COL_GAIN if can_up else COL_LOSS,
				"progress": prog_ratio,
				"progress_color": "gold",
				"progress_label": "Tempa +%d/%d" % [lv, CraftLogic.MAX_FORGE_LEVEL],
				"action_text": tr("ui_forge_btn") % (lv + 1),
				"disabled": not can_up,
				"on_press": func() -> void: _on_upgrade_weapon(wid),
			})

	for aid: StringName in gs.owned_armors:
		var a: ArmorData = ItemDatabase.get_armor(aid)
		var lv_a: int = gs.get_armor_upgrade_level(aid)
		var disp_a: String = ForgeRuneDatabase.format_gear_name_with_rune(gs, CraftLogic.format_name_with_level(tr(a.name_key), lv_a), aid, "armor")
		var is_eq_a: bool = gs.equipped_armor_id == aid
		var eq_tag_a: String = "[Dipakai] " if is_eq_a else ""
		var prog_a: float = clampf(float(lv_a) / float(CraftLogic.MAX_FORGE_LEVEL), 0.0, 1.0)
		if lv_a >= CraftLogic.MAX_FORGE_LEVEL:
			_add_card_row(eq_tag_a + disp_a, tr("ui_forge_max_desc"), {
				"highlight": is_eq_a,
				"icon": InventoryMenu.icon_for(aid),
				"icon_box_size": Vector2(24, 24),
				"icon_size": 16,
				"title_color": COL_GAIN if is_eq_a else COL_INK,
				"progress": 1.0,
				"progress_color": "gold",
				"progress_label": "Tempa +%d/%d" % [lv_a, CraftLogic.MAX_FORGE_LEVEL],
				"action_text": tr("ui_bond_max"),
				"disabled": true,
			})
		else:
			var cost_a: Dictionary = CraftLogic.forge_upgrade_cost("armor", lv_a)
			var can_up_a: bool = CraftLogic.can_forge_upgrade(gs.inventory, gs.gold, "armor", lv_a)
			var desc_a: String = "+%d DEF · +%d HP · %s" % [CraftLogic.ARMOR_DEF_PER_LV, CraftLogic.ARMOR_HP_PER_LV, CraftLogic.format_upgrade_cost(gs.inventory, cost_a)]
			_add_card_row(eq_tag_a + disp_a, desc_a, {
				"highlight": is_eq_a or can_up_a,
				"icon": InventoryMenu.icon_for(aid),
				"icon_box_size": Vector2(24, 24),
				"icon_size": 16,
				"title_color": COL_GAIN if is_eq_a else COL_INK,
				"desc_color": COL_GAIN if can_up_a else COL_LOSS,
				"progress": prog_a,
				"progress_color": "gold",
				"progress_label": "Tempa +%d/%d" % [lv_a, CraftLogic.MAX_FORGE_LEVEL],
				"action_text": tr("ui_forge_btn") % (lv_a + 1),
				"disabled": not can_up_a,
				"on_press": func() -> void: _on_upgrade_armor(aid),
			})


func _on_upgrade_weapon(wid: StringName) -> void:
	if GameStateStore.ref.upgrade_weapon(wid):
		var lv: int = GameStateStore.ref.get_weapon_upgrade_level(wid)
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"level_up")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_forge_upgraded") % [ItemDatabase.display_name(wid), lv])
		_rebuild()
	else:
		if AudioService.ref != null:
			AudioService.ref.play_ui_id(&"ui_click")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_craft_fail"))


func _on_upgrade_armor(aid: StringName) -> void:
	if GameStateStore.ref.upgrade_armor(aid):
		var lv: int = GameStateStore.ref.get_armor_upgrade_level(aid)
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"level_up")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_forge_upgraded") % [ItemDatabase.display_name(aid), lv])
		_rebuild()
	else:
		if AudioService.ref != null:
			AudioService.ref.play_ui_id(&"ui_click")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_craft_fail"))


func _build_forge_rune_section(gs: GameStateStore) -> void:
	var eq_wpn: StringName = gs.equipped_weapon_id
	var eq_arm: StringName = gs.equipped_armor_id
	if eq_wpn == &"" and eq_arm == &"":
		return
	var ws_disc: String = " (-20% Bengkel)" if gs.has_homestead_upgrade(&"workshop") else ""
	_add_section_header(tr("ui_forge_rune_header") + ws_disc)

	if eq_wpn != &"":
		var w_name: String = ItemDatabase.display_name(eq_wpn)
		var cur_wr: StringName = ForgeRuneDatabase.get_weapon_rune_id(gs, eq_wpn)
		for wr: Dictionary in ForgeRuneDatabase.WEAPON_RUNES:
			var rid: StringName = wr["id"] as StringName
			var is_cur: bool = (cur_wr == rid)
			var can_in: bool = ForgeRuneDatabase.can_inscribe(gs, "weapon", eq_wpn, rid)
			var title_w: String = "%s -> %s" % [tr(String(wr["name_key"])), w_name]
			var desc_w: String = "%s · %s" % [tr(String(wr["desc_key"])), ForgeRuneDatabase.format_rune_cost(gs, wr)]
			_add_card_row(title_w, desc_w, {
				"highlight": is_cur or can_in,
				"icon": InventoryMenu.icon_for(eq_wpn),
				"icon_box_size": Vector2(24, 24),
				"icon_size": 16,
				"title_color": COL_GAIN if is_cur else COL_INK,
				"desc_color": COL_MUTED if is_cur else (COL_GAIN if can_in else COL_LOSS),
				"action_text": tr("ui_forge_rune_active") if is_cur else tr("ui_forge_rune_inscribe"),
				"disabled": is_cur or not can_in,
				"on_press": func() -> void: _on_inscribe_rune("weapon", eq_wpn, rid, String(wr["name_key"])),
			})

	if eq_arm != &"":
		var a_name: String = ItemDatabase.display_name(eq_arm)
		var cur_ar: StringName = ForgeRuneDatabase.get_armor_rune_id(gs, eq_arm)
		for ar: Dictionary in ForgeRuneDatabase.ARMOR_RUNES:
			var arid: StringName = ar["id"] as StringName
			var is_acur: bool = (cur_ar == arid)
			var can_ain: bool = ForgeRuneDatabase.can_inscribe(gs, "armor", eq_arm, arid)
			var title_a: String = "%s -> %s" % [tr(String(ar["name_key"])), a_name]
			var desc_a: String = "%s · %s" % [tr(String(ar["desc_key"])), ForgeRuneDatabase.format_rune_cost(gs, ar)]
			_add_card_row(title_a, desc_a, {
				"highlight": is_acur or can_ain,
				"icon": InventoryMenu.icon_for(eq_arm),
				"icon_box_size": Vector2(24, 24),
				"icon_size": 16,
				"title_color": COL_GAIN if is_acur else COL_INK,
				"desc_color": COL_MUTED if is_acur else (COL_GAIN if can_ain else COL_LOSS),
				"action_text": tr("ui_forge_rune_active") if is_acur else tr("ui_forge_rune_inscribe"),
				"disabled": is_acur or not can_ain,
				"on_press": func() -> void: _on_inscribe_rune("armor", eq_arm, arid, String(ar["name_key"])),
			})


func _on_inscribe_rune(kind: String, gear_id: StringName, rune_id: StringName, rune_name_key: String) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and ForgeRuneDatabase.inscribe_rune(gs, kind, gear_id, rune_id):
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"level_up")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(
				tr("msg_rune_inscribed") % [tr(rune_name_key), ItemDatabase.display_name(gear_id)]
			)
		_rebuild()
	elif AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_ui_id(&"ui_click")


func _build_flask_blessing_section(gs: GameStateStore) -> void:
	_add_section_header(tr("ui_flask_upgrade_header"))
	var need_shards: int = gs.next_flask_upgrade_shards()
	var have_shards: int = InventoryLogic.count_item(gs.inventory, &"shard")
	var fl_ratio: float = clampf(float(gs.flask_max) / float(GameStateStore.MAX_FLASK_CAPACITY), 0.0, 1.0)
	if need_shards <= 0:
		_add_card_row("%s (%d/%d)" % [tr("ui_flask_upgrade_title"), gs.flask_max, GameStateStore.MAX_FLASK_CAPACITY], tr("ui_flask_upgrade_max_desc"), {
			"highlight": true,
			"icon": POTION_ICON_TEX,
			"icon_box_size": Vector2(24, 24),
			"icon_size": 12,
			"progress": 1.0,
			"progress_color": "green",
			"progress_label": "Kapasitas Penuh",
			"action_text": tr("ui_bond_max"),
			"disabled": true,
		})
	else:
		var can_bless: bool = have_shards >= need_shards
		var desc_f: String = "%s · %s %d/%d" % [
			tr("ui_flask_upgrade_desc") % [gs.flask_max, gs.flask_max + 1],
			ItemDatabase.display_name(&"shard"),
			have_shards,
			need_shards,
		]
		_add_card_row("%s (%d/%d)" % [tr("ui_flask_upgrade_title"), gs.flask_max, GameStateStore.MAX_FLASK_CAPACITY], desc_f, {
			"highlight": can_bless,
			"icon": POTION_ICON_TEX,
			"icon_box_size": Vector2(24, 24),
			"icon_size": 12,
			"desc_color": COL_GAIN if can_bless else COL_LOSS,
			"progress": fl_ratio,
			"progress_color": "green",
			"progress_label": "%d / %d isi" % [gs.flask_max, GameStateStore.MAX_FLASK_CAPACITY],
			"action_text": tr("ui_flask_bless_btn"),
			"disabled": not can_bless,
			"on_press": func() -> void: _on_upgrade_flask(),
		})


func _on_upgrade_flask() -> void:
	if GameStateStore.ref.upgrade_flask_capacity():
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"level_up")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_flask_upgraded") % GameStateStore.ref.flask_max)
		_rebuild()
	else:
		if AudioService.ref != null:
			AudioService.ref.play_ui_id(&"ui_click")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_craft_fail"))


func _build_homestead_section(gs: GameStateStore) -> void:
	_add_section_header("%s (%d/%d)" % [tr("ui_homestead_header"), gs.homestead_upgrades.size(), HomesteadDatabase.UPGRADES.size()])
	for u: Dictionary in HomesteadDatabase.UPGRADES:
		var uid: StringName = u["id"] as StringName
		var built: bool = gs.has_homestead_upgrade(uid)
		var can_b: bool = HomesteadDatabase.can_build(gs.inventory, gs.gold, gs.homestead_upgrades, uid)
		var desc_u: String = tr(String(u["desc_key"]))
		if not built:
			desc_u += "\n%s" % HomesteadDatabase.format_cost(gs.inventory, u)
		_add_card_row(tr(String(u["name_key"])), desc_u, {
			"highlight": built or can_b,
			"icon": GEAR_ICON_TEX,
			"icon_box_size": Vector2(24, 24),
			"icon_size": 14,
			"title_color": COL_GAIN if built else COL_INK,
			"desc_color": COL_MUTED if built else (COL_GAIN if can_b else COL_LOSS),
			"action_text": tr("ui_homestead_built") if built else tr("ui_homestead_build_btn"),
			"disabled": built or not can_b,
			"on_press": func() -> void: _on_build_homestead(uid, String(u["name_key"])),
		})


func _on_build_homestead(uid: StringName, name_key: String) -> void:
	if GameStateStore.ref.build_homestead_upgrade(uid):
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"level_up")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_homestead_built") % tr(name_key))
		_rebuild()
	else:
		if AudioService.ref != null:
			AudioService.ref.play_ui_id(&"ui_click")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_craft_fail"))


func set_codex_filter(f: StringName) -> void:
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_ui_id(&"ui_click")
	_codex_filter = f
	if scroll_box != null:
		scroll_box.scroll_vertical = 0
	_rebuild()


func _build_bestiary_tab(gs: GameStateStore) -> void:
	var cbar: HBoxContainer = HBoxContainer.new()
	cbar.name = "CodexFilterBar"
	cbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cbar.add_theme_constant_override("separation", 3)
	for cf: Array in [
		[&"all", "ui_codex_filter_all"],
		[&"monsters", "ui_codex_filter_monsters"],
		[&"fish", "ui_codex_filter_fish"],
		[&"atlas", "ui_codex_filter_atlas"],
	]:
		var cf_id: StringName = cf[0] as StringName
		var cf_btn: Button = Button.new()
		cf_btn.name = "CodexFilter_" + String(cf_id)
		cf_btn.text = tr(String(cf[1]))
		cf_btn.custom_minimum_size = Vector2(0, 17)
		cf_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cf_btn.focus_mode = Control.FOCUS_NONE
		cf_btn.theme_type_variation = &"TabOn" if _codex_filter == cf_id else &"TabOff"
		cf_btn.pressed.connect(func() -> void: set_codex_filter(cf_id))
		cbar.add_child(cf_btn)
	list_box.add_child(cbar)

	if _codex_filter == &"all" or _codex_filter == &"monsters":
		_build_monsters_section(gs)
	if _codex_filter == &"all" or _codex_filter == &"fish":
		_build_angler_section(gs)
	if _codex_filter == &"all" or _codex_filter == &"atlas":
		_build_atlas_section(gs)


func _build_monsters_section(gs: GameStateStore) -> void:
	var found_cnt: int = BestiaryDatabase.discovered_count(gs)
	var total_cnt: int = BestiaryDatabase.ENTRIES.size()
	_add_section_header("%s (%d/%d) · %s: %d" % [tr("ui_bestiary_header"), found_cnt, total_cnt, tr("ui_bestiary_total_kills"), gs.kill_count])
	var mon_bar: HudGradientBar = _make_progress_bar(float(found_cnt) / maxf(1.0, float(total_cnt)), "gold")
	list_box.add_child(mon_bar)

	var boss_section_started: bool = false
	for entry: Dictionary in BestiaryDatabase.ENTRIES:
		var ed: EnemyData = entry["res"] as EnemyData
		if ed == null:
			continue
		if ed.is_boss and not boss_section_started:
			boss_section_started = true
			_add_section_header(tr("ui_bestiary_boss_header"))

		var known: bool = BestiaryDatabase.is_discovered(gs, entry)
		var kills: int = BestiaryDatabase.effective_kills(gs, entry)
		var habitat_txt: String = tr(str(entry["map_key"]))
		var title_t: String = ""
		var desc_t: String = ""
		if known:
			var prefix_tag: String = "[BOS] " if ed.is_boss else ""
			title_t = "%s%s  (×%d)" % [prefix_tag, tr(ed.name_key), kills]
			var drop_txt: String = tr("ui_bestiary_no_drop")
			if not String(ed.drop_item_id).is_empty() and ed.drop_chance > 0.0:
				drop_txt = "%s (%d%%)" % [ItemDatabase.display_name(ed.drop_item_id), roundi(ed.drop_chance * 100.0)]
			var weak_txt: String = (" · %s" % tr("ui_bestiary_holy_weak")) if bool(entry["holy_weak"]) else ""
			desc_t = "HP %d · ATK %d · DEF %d · %s\n%s: %s%s" % [
				ed.max_hp,
				ed.attack,
				ed.defense,
				habitat_txt,
				tr("ui_bestiary_drop"),
				drop_txt,
				weak_txt,
			]
		else:
			title_t = "[BOS] ???" if ed.is_boss else "???"
			desc_t = tr("ui_bestiary_unknown_fmt") % habitat_txt

		_add_card_row(title_t, desc_t, {
			"highlight": known and ed.is_boss,
			"icon": BestiaryDatabase.preview_texture(ed),
			"icon_box_size": Vector2(28, 28),
			"icon_size": 22,
			"icon_tint": ed.sprite_tint if known else Color(0.06, 0.06, 0.10, 0.88),
			"title_color": COL_LOSS if ed.is_boss else (COL_INK if known else COL_MUTED),
			"desc_color": COL_INK if known else COL_MUTED,
			"card_modulate": Color.WHITE if known else Color(1.0, 1.0, 1.0, 0.82),
		})


func _build_atlas_section(gs: GameStateStore) -> void:
	var vis_cnt: int = RegionCodexDatabase.visited_count(gs)
	var tot_cnt: int = RegionCodexDatabase.ENTRIES.size()
	_add_section_header("%s (%d/%d)" % [tr("ui_atlas_header"), vis_cnt, tot_cnt])
	var atl_bar: HudGradientBar = _make_progress_bar(float(vis_cnt) / maxf(1.0, float(tot_cnt)), "green")
	list_box.add_child(atl_bar)

	for ms: Dictionary in RegionCodexDatabase.MILESTONES:
		var need_n: int = int(ms["need"])
		var claimed: bool = bool(gs.flags.get(str(ms["flag"]), false))
		var can_cl: bool = RegionCodexDatabase.can_claim_milestone(gs, need_n)
		var ms_title: String = tr(String(ms["name_key"]))
		var ms_desc: String = "Jelajahi %d/%d wilayah · %s" % [mini(vis_cnt, need_n), need_n, RegionCodexDatabase.format_milestone_reward(ms)]
		_add_card_row(ms_title, ms_desc, {
			"highlight": can_cl,
			"icon": MAP_ICON_TEX,
			"icon_box_size": Vector2(24, 24),
			"icon_size": 14,
			"title_color": COL_GAIN if claimed else COL_INK,
			"desc_color": COL_MUTED if claimed else (COL_GAIN if can_cl else COL_INK),
			"action_text": tr("ui_claimed") if claimed else (tr("ui_claim") if can_cl else ("%d/%d" % [mini(vis_cnt, need_n), need_n])),
			"disabled": claimed or not can_cl,
			"on_press": func() -> void: _on_claim_atlas_milestone(need_n),
		})

	for entry: Dictionary in RegionCodexDatabase.ENTRIES:
		var known: bool = RegionCodexDatabase.is_visited(gs, entry)
		var rname: String = tr(String(entry["name_key"]))
		var title_r: String = rname if known else "???"
		var desc_r: String = ""
		if known:
			var badges: String = RegionCodexDatabase.region_badges_summary(gs, entry)
			desc_r = tr(String(entry["lore_key"]))
			if not badges.is_empty():
				desc_r += "\n" + badges
		else:
			desc_r = "Wilayah belum dijelajahi - temukan jalurnya di Benua Lumina."
		_add_card_row(title_r, desc_r, {
			"icon": MAP_ICON_TEX,
			"icon_box_size": Vector2(24, 24),
			"icon_size": 14,
			"icon_tint": Color.WHITE if known else Color(0.08, 0.08, 0.12, 0.85),
			"title_color": COL_INK if known else COL_MUTED,
			"desc_color": COL_INK if known else COL_MUTED,
			"card_modulate": Color.WHITE if known else Color(1.0, 1.0, 1.0, 0.82),
		})


func _on_claim_atlas_milestone(need_n: int) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var res: Dictionary = RegionCodexDatabase.claim_milestone(gs, need_n)
	if bool(res.get("ok", false)):
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"level_up")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_atlas_claimed") % str(res["reward_text"]))
		_rebuild()


func _build_angler_section(gs: GameStateStore) -> void:
	var caught_types: int = gs.caught_fish_species.size()
	var total_types: int = AnglerDatabase.SPECIES.size()
	var rank_str: String = AnglerGuildDatabase.rank_title_for(gs)
	_add_section_header("%s (%d/%d) · %s · %s: %d" % [tr("ui_angler_header"), caught_types, total_types, rank_str, tr("ui_angler_total"), gs.fish_count])
	var ang_bar: HudGradientBar = _make_progress_bar(float(caught_types) / maxf(1.0, float(total_types)), "blue")
	list_box.add_child(ang_bar)

	# Pesanan Ikan Harian Serikat Pemancing Desa Muara
	var order: Dictionary = AnglerGuildDatabase.daily_order_for(gs)
	if not order.is_empty():
		var o_theme: Dictionary = order["theme"] as Dictionary
		var o_done: bool = bool(order["done"])
		var o_can: bool = bool(order["can_deliver"])
		var mkt_tag: String = " (+25% Hari Pasar)" if bool(order["market_bonus"]) else ""
		var o_title: String = "%s%s" % [tr(String(o_theme["name_key"])), mkt_tag]
		var o_desc: String = "%s\n%s %d/%d · +%dG · +%d EXP" % [
			tr(String(o_theme["desc_key"])),
			ItemDatabase.display_name(&"fish"),
			mini(int(order["have_fish"]), int(order["need_fish"])),
			int(order["need_fish"]),
			int(order["gold"]),
			int(order["exp"]),
		]
		_add_card_row(o_title, o_desc, {
			"highlight": o_can,
			"icon": FISH_ICON_TEX,
			"icon_box_size": Vector2(24, 24),
			"icon_size": 16,
			"title_color": COL_GAIN if o_done else COL_MP_INK,
			"desc_color": COL_MUTED if o_done else (COL_GAIN if o_can else COL_INK),
			"action_text": tr("ui_claimed") if o_done else tr("ui_angler_deliver_btn"),
			"disabled": o_done or not o_can,
			"on_press": func() -> void: _on_deliver_angler_order(),
		})

	# 3 Tonggak Rekor Spesies Serikat Pemancing
	for ams: Dictionary in AnglerGuildDatabase.MILESTONES:
		var need_sp: int = int(ams["need"])
		var a_claimed: bool = bool(gs.flags.get(str(ams["flag"]), false))
		var a_can: bool = AnglerGuildDatabase.can_claim_milestone(gs, need_sp)
		var ams_desc: String = "Spesies %d/%d · %s" % [mini(caught_types, need_sp), need_sp, AnglerGuildDatabase.format_milestone_reward(ams)]
		_add_card_row(tr(String(ams["name_key"])), ams_desc, {
			"highlight": a_can,
			"icon": FISH_ICON_TEX,
			"icon_box_size": Vector2(24, 24),
			"icon_size": 16,
			"title_color": COL_GAIN if a_claimed else COL_INK,
			"desc_color": COL_MUTED if a_claimed else (COL_GAIN if a_can else COL_INK),
			"action_text": tr("ui_claimed") if a_claimed else (tr("ui_claim") if a_can else ("%d/%d" % [mini(caught_types, need_sp), need_sp])),
			"disabled": a_claimed or not a_can,
			"on_press": func() -> void: _on_claim_angler_milestone(need_sp),
		})

	for sp: Dictionary in AnglerDatabase.SPECIES:
		var sid: String = String(sp["id"])
		var rec: Dictionary = gs.caught_fish_species.get(sid, {}) as Dictionary
		var known: bool = not rec.is_empty()
		var hab_txt: String = tr(String(sp["habitat_key"]))
		var title_f: String = ""
		var desc_f: String = ""
		if known:
			var cnt: int = int(rec.get("count", 1))
			var max_cm: int = int(rec.get("max_cm", int(sp["min_cm"])))
			title_f = "%s  (×%d · %d cm)" % [tr(String(sp["name_key"])), cnt, max_cm]
			desc_f = "%s (%s)" % [tr(String(sp["desc_key"])), hab_txt]
		else:
			title_f = "???"
			desc_f = tr("ui_bestiary_unknown_fmt") % hab_txt
		_add_card_row(title_f, desc_f, {
			"icon": FISH_ICON_TEX,
			"icon_box_size": Vector2(28, 28),
			"icon_size": 18,
			"icon_tint": (sp["tint"] as Color) if known else Color(0.06, 0.06, 0.10, 0.88),
			"title_color": COL_MP_INK if known else COL_MUTED,
			"desc_color": COL_INK if known else COL_MUTED,
			"card_modulate": Color.WHITE if known else Color(1.0, 1.0, 1.0, 0.82),
		})


func _on_deliver_angler_order() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var res: Dictionary = AnglerGuildDatabase.deliver_daily_order(gs)
	if bool(res.get("ok", false)):
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"heal")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_angler_order_done") % [int(res["gold"]), int(res["exp"])])
		_rebuild()


func _on_claim_angler_milestone(need_sp: int) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var res: Dictionary = AnglerGuildDatabase.claim_milestone(gs, need_sp)
	if bool(res.get("ok", false)):
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"level_up")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_angler_ms_claimed") % str(res["reward_text"]))
		_rebuild()


func _make_progress_bar(ratio: float, color_theme: String = "gold") -> HudGradientBar:
	var bar: HudGradientBar = HudGradientBar.new()
	bar.custom_minimum_size = Vector2(0, 5)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.show_ghost = false
	bar.bg_color = Color(0.227, 0.180, 0.251, 0.94)
	bar.border_color = Color(0.137, 0.110, 0.102, 1.0)
	match color_theme:
		"green":
			bar.fill_top = Color(0.22, 0.65, 0.30, 1.0)
			bar.fill_bottom = Color(0.13, 0.45, 0.20, 1.0)
			bar.highlight = Color(0.46, 0.86, 0.50, 1.0)
		"blue":
			bar.fill_top = Color(0.24, 0.54, 0.84, 1.0)
			bar.fill_bottom = Color(0.15, 0.36, 0.62, 1.0)
			bar.highlight = Color(0.55, 0.80, 0.98, 1.0)
		"rose":
			bar.fill_top = Color(0.76, 0.26, 0.34, 1.0)
			bar.fill_bottom = Color(0.54, 0.14, 0.22, 1.0)
			bar.highlight = Color(0.95, 0.56, 0.62, 1.0)
		_:
			bar.fill_top = Color(0.84, 0.60, 0.20, 1.0)
			bar.fill_bottom = Color(0.62, 0.40, 0.11, 1.0)
			bar.highlight = Color(0.98, 0.84, 0.46, 1.0)
	bar.set_ratios(ratio, ratio)
	return bar


func _add_card_row(title: String, desc: String, opts: Dictionary = {}) -> PanelContainer:
	var card: GrimoireCard = GrimoireCard.new()
	var is_hi: bool = bool(opts.get("highlight", false))
	card.ink_seed = absi(title.hash()) % 997 + list_box.get_child_count() * 13
	card.highlighted = is_hi
	card.set_card_padding(9.0, 6.5)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if opts.has("card_modulate"):
		card.modulate = opts["card_modulate"] as Color

	var card_vb: VBoxContainer = VBoxContainer.new()
	card_vb.add_theme_constant_override("separation", 4)

	var top_row: HBoxContainer = HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 7)

	var ic_tex: Texture2D = opts.get("icon", null) as Texture2D
	if ic_tex != null:
		var raw_ic: float = float(opts.get("icon_size", 18))
		var disp_ic: float = clampf(raw_ic, 16.0, 22.0)
		var ic_tint: Color = opts.get("icon_tint", Color.WHITE) as Color
		top_row.add_child(GrimoireCard.make_floating_icon(ic_tex, Vector2(disp_ic, disp_ic), ic_tint))

	var col: VBoxContainer = VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 1)

	var hdr_row: HBoxContainer = HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 6)

	var lbl_t: Label = Label.new()
	lbl_t.text = title
	lbl_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_t.theme_type_variation = &"HeadLabel"
	lbl_t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if opts.has("title_color"):
		lbl_t.add_theme_color_override("font_color", opts["title_color"] as Color)
	hdr_row.add_child(lbl_t)

	var meta_right: String = str(opts.get("meta_right", ""))
	if not meta_right.is_empty():
		var lbl_m: Label = Label.new()
		lbl_m.text = meta_right
		lbl_m.theme_type_variation = &"HeadLabel"
		lbl_m.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		lbl_m.size_flags_horizontal = Control.SIZE_SHRINK_END
		lbl_m.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		var meta_col: Color = opts.get("meta_color", Color(0.345, 0.302, 0.431, 1.0)) as Color
		lbl_m.add_theme_color_override("font_color", meta_col)
		hdr_row.add_child(lbl_m)
	col.add_child(hdr_row)

	if not desc.is_empty():
		var lbl_d: Label = Label.new()
		lbl_d.text = desc
		lbl_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if opts.has("desc_color"):
			lbl_d.add_theme_color_override("font_color", opts["desc_color"] as Color)
		col.add_child(lbl_d)

	top_row.add_child(col)
	card_vb.add_child(top_row)

	var prog: float = float(opts.get("progress", -1.0))
	var footer_left: String = str(opts.get("footer_left", ""))
	var tag_text: String = str(opts.get("tag_text", ""))
	var action_text: String = str(opts.get("action_text", ""))
	var has_footer: bool = (
		prog >= 0.0
		or not footer_left.is_empty()
		or not tag_text.is_empty()
		or not action_text.is_empty()
	)
	if has_footer:
		var rule: GrimoireDottedRule = GrimoireDottedRule.new()
		rule.dot_seed = card.ink_seed
		card_vb.add_child(rule)

		var foot_row: HBoxContainer = HBoxContainer.new()
		foot_row.add_theme_constant_override("separation", 6)

		var left_slot: VBoxContainer = VBoxContainer.new()
		left_slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		left_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		left_slot.add_theme_constant_override("separation", 2)

		if not footer_left.is_empty():
			var flbl: Label = Label.new()
			flbl.text = footer_left
			flbl.clip_text = true
			flbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			flbl.add_theme_color_override("font_color", opts.get("footer_color", COL_MUTED) as Color)
			left_slot.add_child(flbl)

		if prog >= 0.0:
			var prog_row: HBoxContainer = HBoxContainer.new()
			prog_row.add_theme_constant_override("separation", 5)
			var bar: HudGradientBar = _make_progress_bar(prog, str(opts.get("progress_color", "gold")))
			bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			prog_row.add_child(bar)
			var plbl_txt: String = str(opts.get("progress_label", ""))
			if not plbl_txt.is_empty():
				var plbl: Label = Label.new()
				plbl.text = plbl_txt
				plbl.add_theme_color_override("font_color", COL_MUTED)
				prog_row.add_child(plbl)
			left_slot.add_child(prog_row)

		foot_row.add_child(left_slot)

		if not tag_text.is_empty() or not action_text.is_empty():
			var right_slot: HBoxContainer = HBoxContainer.new()
			right_slot.add_theme_constant_override("separation", 4)
			right_slot.size_flags_horizontal = Control.SIZE_SHRINK_END
			right_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			if not tag_text.is_empty():
				var t_tone: StringName = opts.get("tag_tone", &"sage") as StringName
				right_slot.add_child(GrimoireCard.make_tag_pill(tag_text, t_tone))
			if not action_text.is_empty():
				var btn: Button = Button.new()
				btn.theme_type_variation = &"PrimaryButton"
				btn.text = action_text
				btn.disabled = bool(opts.get("disabled", false))
				btn.focus_mode = Control.FOCUS_NONE
				btn.custom_minimum_size = Vector2(54, 17)
				btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				var on_press: Callable = opts.get("on_press", Callable()) as Callable
				if on_press.is_valid():
					btn.pressed.connect(on_press)
				right_slot.add_child(btn)
			foot_row.add_child(right_slot)

		card_vb.add_child(foot_row)

	card.add_child(card_vb)
	list_box.add_child(card)
	return card


func _on_claim_quest(id: StringName) -> void:
	if GameStateStore.ref.claim_quest(id):
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"level_up")
		var q: Dictionary = QuestDatabase.get_quest(id)
		var rew: String = tr("ui_quest_reward_fmt") % [int(q["reward_gold"]), int(q["reward_exp"])]
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_quest_claimed") % rew)
		_rebuild()


func _on_equip_skill(id: StringName) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.set_active_skill(id)
	_rebuild()


func _on_craft(id: StringName) -> void:
	if GameStateStore.ref.craft_recipe(id):
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"chest")
		var rec: Dictionary = CraftLogic.get_recipe(id)
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_crafted") % ItemDatabase.display_name(rec["result_id"] as StringName))
		_rebuild()
	else:
		if AudioService.ref != null:
			AudioService.ref.play_ui_id(&"ui_click")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_craft_fail"))


func _set_quest_filter(f: StringName) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_quest_filter = f
	if scroll_box != null:
		scroll_box.scroll_vertical = 0
	_rebuild()


func _add_section_header(title: String) -> void:
	var h: Label = Label.new()
	h.text = "— %s —" % title
	h.theme_type_variation = &"TitleLabel"
	h.add_theme_font_size_override("font_size", 9)
	list_box.add_child(h)


func _build_quests_three_layer_tab(gs: GameStateStore, snap: Dictionary) -> void:
	# Bilah filter cepat Jurnal 3 Lapis (Semua / Non-Bos / Buruan / Misteri)
	var filter_bar: HBoxContainer = HBoxContainer.new()
	filter_bar.name = "QuestFilterBar"
	filter_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filter_bar.add_theme_constant_override("separation", 3)
	var filters: Array[Array] = [
		[&"all", "ui_qfilter_all"],
		[&"non_boss", "ui_qfilter_nonboss"],
		[&"bounty", "ui_qfilter_bounty"],
		[&"mystery", "ui_qfilter_mystery"],
	]
	for fp: Array in filters:
		var fid: StringName = fp[0] as StringName
		var fbtn: Button = Button.new()
		fbtn.name = "Filter_" + String(fid)
		fbtn.text = tr(String(fp[1]))
		fbtn.custom_minimum_size = Vector2(0, 17)
		fbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fbtn.focus_mode = Control.FOCUS_NONE
		fbtn.theme_type_variation = &"TabOn" if _quest_filter == fid else &"TabOff"
		fbtn.pressed.connect(func() -> void: _set_quest_filter(fid))
		filter_bar.add_child(fbtn)
	list_box.add_child(filter_bar)

	# Saat filter khusus "Misteri" aktif, tampilkan Pelacak Misteri Benua paling atas agar langsung terbaca!
	if _quest_filter == &"mystery":
		_add_section_header(tr("ui_journal_layer3"))
		_append_mystery_tracker_card(gs, true)

	# LAPIS 1: Langkah Terdekat (Fokus Cerita + 1 Misi Prioritas Aktif)
	var pinned_qid: StringName = &""
	if _quest_filter == &"all" or _quest_filter == &"mystery":
		_add_section_header(tr("ui_journal_layer1"))
		var st_e: Dictionary = StoryDatabase.get_stage_for(gs.story_stage, gs.flags)
		var imm: String = StoryDatabase.format_text(str(st_e.get("immediate", "")), gs.player_name)
		var st_lbl: String = "%s · %s" % [str(st_e.get("chapter_title", "")), str(st_e.get("stage_title", ""))]
		_add_card_row(st_lbl, imm, {
			"highlight": true,
			"icon": BOOK_ICON_TEX,
			"icon_box_size": Vector2(22, 22),
			"icon_size": 18,
			"tag_text": "Fokus",
			"tag_tone": &"sage",
		})
		var top_q: Dictionary = QuestDatabase.active_quest_for(snap, gs.claimed_quests, gs.story_stage, gs.accepted_quests)
		if not top_q.is_empty():
			pinned_qid = top_q["id"] as StringName
			_append_quest_row(top_q, gs, snap)

	# LAPIS 2: Misi Non-Bos — Eksplorasi, Investigasi, & Bantu Warga
	if _quest_filter == &"all" or _quest_filter == &"non_boss":
		var nb_list: Array[Dictionary] = QuestDatabase.quests_for_layer(&"non_boss")
		var nb_done: int = 0
		for qn: Dictionary in nb_list:
			if gs.claimed_quests.has(qn["id"] as StringName) or QuestDatabase.is_completed(qn, snap):
				nb_done += 1
		_add_section_header("%s (%d/%d)" % [tr("ui_journal_layer2"), nb_done, nb_list.size()])
		for qn2: Dictionary in nb_list:
			if _quest_filter == &"all" and (qn2["id"] as StringName) == pinned_qid:
				continue
			_append_quest_row(qn2, gs, snap)

	# LAPIS 3: Buruan Penguasa & Misteri Besar Benua Lumina
	if _quest_filter == &"all" or _quest_filter == &"bounty":
		var b_list: Array[Dictionary] = QuestDatabase.quests_for_layer(&"bounty")
		var b_done: int = 0
		for qb: Dictionary in b_list:
			if gs.claimed_quests.has(qb["id"] as StringName) or QuestDatabase.is_completed(qb, snap):
				b_done += 1
		_add_section_header("%s (%d/%d)" % [tr("ui_journal_layer3"), b_done, b_list.size()])
		if _quest_filter == &"all":
			_append_mystery_tracker_card(gs, false)
		for qb2: Dictionary in b_list:
			if _quest_filter == &"all" and (qb2["id"] as StringName) == pinned_qid:
				continue
			_append_quest_row(qb2, gs, snap)

	if _quest_filter == &"all":
		_add_section_header(tr("ui_ach_header"))
		for ach: Dictionary in QuestDatabase.ACHIEVEMENTS:
			var done_a: bool = QuestDatabase.is_completed(ach, snap)
			var mark: String = "[OK] " if done_a else ""
			_add_card_row(mark + tr(String(ach["name_key"])), tr(String(ach["desc_key"])), {
				"highlight": done_a,
				"title_color": COL_GAIN if done_a else COL_MUTED,
				"desc_color": COL_INK if done_a else COL_MUTED,
				"card_modulate": Color.WHITE if done_a else Color(1.0, 1.0, 1.0, 0.84),
			})


func _append_mystery_tracker_card(gs: GameStateStore, include_midterm: bool) -> void:
	var mt: Dictionary = QuestDatabase.mystery_tracker(gs)
	var st_m: Dictionary = StoryDatabase.get_stage_for(gs.story_stage, gs.flags)
	var m_mid: String = StoryDatabase.format_text(str(st_m.get("midterm", "")), gs.player_name)
	var m_long: String = StoryDatabase.format_text(str(st_m.get("longterm", "")), gs.player_name)
	var m_counts: String = tr("ui_journal_mystery_body") % [
		int(mt["runes"]), int(mt["runes_max"]),
		int(mt["bottles"]), int(mt["bottles_max"]),
		int(mt["secrets"]), int(mt["secrets_max"]),
		int(mt["gallery"]), int(mt["gallery_max"]),
	]
	var cur_tot: int = int(mt["runes"]) + int(mt["bottles"]) + int(mt["secrets"]) + int(mt["gallery"])
	var max_tot: int = int(mt["runes_max"]) + int(mt["bottles_max"]) + int(mt["secrets_max"]) + int(mt["gallery_max"])
	var body_txt: String = ("%s\n%s\n%s" % [m_counts, m_mid, m_long]) if include_midterm else ("%s\n%s" % [m_counts, m_long])
	_add_card_row(tr("ui_journal_mystery_title"), body_txt, {
		"highlight": true,
		"icon": MAP_ICON_TEX,
		"icon_box_size": Vector2(24, 24),
		"icon_size": 18,
		"title_color": COL_GOLD_INK,
		"meta_right": "%d/%d Misteri" % [cur_tot, max_tot],
		"meta_color": COL_GOLD_INK,
		"progress": float(cur_tot) / maxf(1.0, float(max_tot)),
		"progress_color": "gold",
		"progress_label": "%d/%d" % [cur_tot, max_tot],
		"tag_text": "Misteri",
		"tag_tone": &"gold",
	})


func _append_quest_row(q: Dictionary, gs: GameStateStore, snap: Dictionary) -> void:
	var qid: StringName = q["id"] as StringName
	var done: bool = QuestDatabase.is_completed(q, snap)
	var claimed: bool = gs.claimed_quests.has(qid)
	var accepted: bool = gs.accepted_quests.has(qid)
	var rew: String = tr("ui_quest_reward_fmt") % [int(q["reward_gold"]), int(q["reward_exp"])]
	var extra_items: PackedStringArray = PackedStringArray()
	var r_items: Dictionary = q.get("reward_items", {}) as Dictionary
	for rk: Variant in r_items.keys():
		var rqty: int = int(r_items[rk])
		if rqty > 0:
			extra_items.append("+%d %s" % [rqty, ItemDatabase.display_name(StringName(str(rk)))])
	var prog_txt: String = QuestDatabase.progress_text(q, snap)
	var giver_key: String = String(q.get("giver_npc", ""))
	var giver_str: String = (tr("ui_quest_giver_fmt") % tr(giver_key)) if not giver_key.is_empty() else ""

	var tag_pill: String = ""
	var tag_tone: StringName = &"lavender"
	var t_col: Color = COL_INK
	var is_ready: bool = done and not claimed
	if claimed:
		tag_pill = tr("ui_quest_status_claimed")
		tag_tone = &"mist"
		t_col = COL_MUTED
	elif done:
		tag_pill = tr("ui_quest_status_ready")
		tag_tone = &"sage"
		t_col = COL_GAIN
	elif accepted:
		tag_pill = "%s · %s" % [tr("ui_quest_status_active"), prog_txt]
		tag_tone = &"gold"
		t_col = COL_GOLD_INK
	else:
		tag_pill = tr("ui_quest_status_available")
		tag_tone = &"lavender"
		t_col = COL_INK

	var desc_txt: String = tr(String(q["desc_key"]))
	if not extra_items.is_empty():
		desc_txt = "%s (%s)" % [desc_txt, " · ".join(extra_items)]
	var foot_txt: String = giver_str if not giver_str.is_empty() else ("Progres: %s" % prog_txt)
	var btn_txt: String = tr("ui_claim") if is_ready else ""
	_add_card_row(tr(String(q["name_key"])), desc_txt, {
		"highlight": is_ready,
		"icon": SCROLL_ICON_TEX,
		"icon_box_size": Vector2(22, 22),
		"icon_size": 18,
		"title_color": t_col,
		"meta_right": rew,
		"meta_color": Color(0.345, 0.302, 0.431, 1.0),
		"desc_color": COL_MUTED if claimed else COL_INK,
		"footer_left": foot_txt,
		"footer_color": COL_MUTED,
		"tag_text": tag_pill,
		"tag_tone": tag_tone,
		"action_text": btn_txt,
		"disabled": claimed or not done,
		"on_press": func() -> void: _on_claim_quest(qid),
		"card_modulate": Color(1.0, 1.0, 1.0, 0.80) if claimed else Color.WHITE,
	})
