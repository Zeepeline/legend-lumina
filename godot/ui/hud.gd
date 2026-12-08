class_name HudOverlay
extends Control
## HUD utama bergaya kayu & perkamen piksel: panel status berpotret, tombol ikon kayu, papan info, catatan misi, bilah jurus kayu.

const PEACE_FADE_DELAY: float = 5.0
const MC_PIXEL_SKIN: String = "hero_arka_v7"
const HERO_TEX_MC2: Texture2D = preload("res://assets/rig/hero_arka_v7/sheet.png")
const HERO_TEX_SLAVE: Texture2D = HERO_TEX_MC2
const COL_SAGE_INK: Color = Color(0.137, 0.110, 0.102, 1.0)

@onready var stats_panel: PanelContainer = $StatsPanel
@onready var portrait_rect: TextureRect = $StatsPanel/HBox/PortraitFrame/Portrait
@onready var hp_bar: HudGradientBar = $StatsPanel/HBox/VBox/HpBar
@onready var hp_label: Label = $StatsPanel/HBox/VBox/HpBar/HpLabel
@onready var sta_bar: HudGradientBar = $StatsPanel/HBox/VBox/StaBar
@onready var mp_bar: HudGradientBar = $StatsPanel/HBox/VBox/MpBar
@onready var mp_label: Label = $StatsPanel/HBox/VBox/MpBar/MpLabel
@onready var level_label: Label = $StatsPanel/HBox/VBox/ExpRow/LevelLabel
@onready var exp_bar: HudGradientBar = $StatsPanel/HBox/VBox/ExpRow/ExpBar

@onready var time_icon: HudVectorIcon = $ClockRow/ClockPlank/TimeGroup/TimeIcon
@onready var time_label: Label = $ClockRow/ClockPlank/TimeGroup/TimeLabel
@onready var compass_icon: HudVectorIcon = $TopRightCapsule/HBox/CompassIcon
@onready var compass_label: Label = $TopRightCapsule/HBox/CompassLabel
@onready var gold_label: Label = $TopRightCapsule/HBox/GoldLabel
@onready var flask_label: Label = $TopRightCapsule/HBox/FlaskLabel
@onready var potion_count_label: Label = $TopRightCapsule/HBox/PotionCountLabel

@onready var quick_bar: VBoxContainer = $QuickBar
@onready var menu_toggle: Button = $ClockRow/MenuToggle
@onready var journal_button: Button = $QuickBar/JournalButton
@onready var bag_button: Button = $QuickBar/BagButton
@onready var map_button: Button = $QuickBar/MapButton
@onready var menu_button: Button = $QuickBar/MenuButton
@onready var dev_button: Button = $QuickBar/DevButton

@onready var quest_card: PanelContainer = $QuestCard
@onready var quest_arrow_icon: HudVectorIcon = get_node_or_null("TopRightCapsule/HBox/QuestArrowIcon") as HudVectorIcon
@onready var quest_name_btn: Button = $TopRightCapsule/HBox/QuestNameBtn
@onready var quest_title_label: Label = $QuestCard/VBox/Header/QuestTitleLabel
@onready var quest_toggle_btn: Button = $QuestCard/VBox/Header/QuestToggleBtn
@onready var quest_divider: Control = $QuestCard/VBox/QuestDivider
@onready var quest_desc_label: Label = $QuestCard/VBox/QuestDescLabel

@onready var region_banner: PanelContainer = $RegionBanner
@onready var region_title_label: Label = $RegionBanner/VBox/RegionTitleLabel
@onready var region_subtitle_label: Label = $RegionBanner/VBox/RegionSubtitleLabel

@onready var boss_panel: PanelContainer = $BossPanel
@onready var boss_name_label: Label = $BossPanel/VBox/BossNameLabel
@onready var boss_hp_bar: HudGradientBar = $BossPanel/VBox/BossHpBar

@onready var prompt_panel: PanelContainer = $PromptPanel
@onready var prompt_label: Label = $PromptPanel/PromptLabel
@onready var toast_panel: PanelContainer = $ToastPanel
@onready var toast_label: Label = $ToastPanel/ToastLabel
@onready var spell_bar: Control = get_node_or_null("SpellBar") as Control

var _hp_target_ratio: float = 1.0
var _trail_ratio: float = 1.0
var _boss_target_ratio: float = 1.0
var _boss_trail_ratio: float = 1.0
var _boss_active: bool = false
var _peace_timer: float = 0.0
var _stats_faded: bool = false
var _quest_collapsed: bool = true
var _last_banner_id: String = ""
var _last_compass_dir: String = ""
var _toast_tween: Tween = null
var _banner_tween: Tween = null
var _stats_tween: Tween = null
## Perangkat masukan terakhir ("kb", "pad", "touch") untuk menyesuaikan petunjuk tombol.
var _device: String = "kb"
var _prompt_key: String = ""
var _active_badge_title: String = ""
var _wayfinder_timer: float = 0.0
var _last_wayfinder_hint: String = ""
var _meal_buff_plank: PanelContainer = null
var _meal_buff_label: Label = null
var _meal_buff_accum: float = 0.0
var _astro_buff_plank: PanelContainer = null
var _astro_buff_label: Label = null
var _status_plank: PanelContainer = null
var _status_label: Label = null
var _status_accum: float = 0.0
var _minimap_hud: MinimapHud = null
var _narrative_hidden: bool = false
var _hp_pulse_t: float = 0.0


func _ready() -> void:
	prompt_panel.visible = false
	toast_panel.visible = false
	boss_panel.visible = false
	region_banner.visible = false

	journal_button.text = tr("ui_journal")
	bag_button.text = tr("ui_bag")
	map_button.text = tr("ui_map")
	menu_button.text = tr("ui_menu")
	menu_toggle.tooltip_text = tr("ui_menu")
	menu_toggle.pressed.connect(_toggle_quick_menu)
	dev_button.visible = false
	quest_title_label.text = tr("ui_quest_card_title")

	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.connect(_refresh_stats)
		EventsBus.ref.inventory_changed.connect(_refresh_stats)
		EventsBus.ref.skill_changed.connect(_on_skill_changed)
		EventsBus.ref.quest_updated.connect(_refresh_quest_card)
		EventsBus.ref.interact_prompt_changed.connect(_on_interact_prompt)
		EventsBus.ref.map_changed.connect(_on_map_changed)
		EventsBus.ref.notification_requested.connect(_show_toast)
		EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"day_changed"):
			EventsBus.ref.day_changed.connect(_on_day_changed)
		EventsBus.ref.boss_hp_changed.connect(_on_boss_hp_changed)
		if EventsBus.ref.has_signal(&"status_effects_changed"):
			EventsBus.ref.status_effects_changed.connect(_refresh_status_pill)
		if EventsBus.ref.has_signal(&"skin_changed"):
			EventsBus.ref.skin_changed.connect(_on_skin_changed)
		EventsBus.ref.touch_controls_toggled.connect(_on_touch_toggled)

	journal_button.pressed.connect(func() -> void: _tap_action(&"journal"))
	bag_button.pressed.connect(func() -> void: _tap_action(&"inventory"))
	map_button.pressed.connect(func() -> void: _tap_action(&"world_map"))
	menu_button.pressed.connect(func() -> void: _tap_action(&"pause"))
	dev_button.pressed.connect(_on_dev_pressed)
	quest_toggle_btn.pressed.connect(_toggle_quest_card)
	quest_name_btn.pressed.connect(_toggle_quest_card)
	quest_card.resized.connect(_sync_minimap_position)
	stats_panel.mouse_entered.connect(_wake_stats_panel)

	_refresh_portrait()
	_refresh_stats()
	_refresh_quest_card()
	_setup_meal_buff_pill()
	_refresh_meal_buff()
	_setup_astro_buff_pill()
	_refresh_astro_buff()
	_setup_status_pill()
	_refresh_status_pill()
	_minimap_hud = MinimapHud.new()
	add_child(_minimap_hud)
	_sync_minimap_position()
	if GameStateStore.ref != null:
		_on_time_changed(GameStateStore.ref.world_hour)
		_on_touch_toggled(GameStateStore.ref.is_touch_enabled())
		if GameStateStore.ref.is_touch_enabled():
			_device = "touch"


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.player_stats_changed.is_connected(_refresh_stats):
			EventsBus.ref.player_stats_changed.disconnect(_refresh_stats)
		if EventsBus.ref.inventory_changed.is_connected(_refresh_stats):
			EventsBus.ref.inventory_changed.disconnect(_refresh_stats)
		if EventsBus.ref.skill_changed.is_connected(_on_skill_changed):
			EventsBus.ref.skill_changed.disconnect(_on_skill_changed)
		if EventsBus.ref.quest_updated.is_connected(_refresh_quest_card):
			EventsBus.ref.quest_updated.disconnect(_refresh_quest_card)
		if EventsBus.ref.interact_prompt_changed.is_connected(_on_interact_prompt):
			EventsBus.ref.interact_prompt_changed.disconnect(_on_interact_prompt)
		if EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.disconnect(_on_map_changed)
		if EventsBus.ref.notification_requested.is_connected(_show_toast):
			EventsBus.ref.notification_requested.disconnect(_show_toast)
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"day_changed") and EventsBus.ref.day_changed.is_connected(_on_day_changed):
			EventsBus.ref.day_changed.disconnect(_on_day_changed)
		if EventsBus.ref.boss_hp_changed.is_connected(_on_boss_hp_changed):
			EventsBus.ref.boss_hp_changed.disconnect(_on_boss_hp_changed)
		if EventsBus.ref.has_signal(&"status_effects_changed") and EventsBus.ref.status_effects_changed.is_connected(_refresh_status_pill):
			EventsBus.ref.status_effects_changed.disconnect(_refresh_status_pill)
		if EventsBus.ref.has_signal(&"skin_changed") and EventsBus.ref.skin_changed.is_connected(_on_skin_changed):
			EventsBus.ref.skin_changed.disconnect(_on_skin_changed)
		if EventsBus.ref.touch_controls_toggled.is_connected(_on_touch_toggled):
			EventsBus.ref.touch_controls_toggled.disconnect(_on_touch_toggled)
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	if _stats_tween != null and _stats_tween.is_valid():
		_stats_tween.kill()


func _on_skill_changed(_s: StringName) -> void:
	_refresh_stats()


func _on_skin_changed(_skin_id: StringName) -> void:
	_refresh_portrait()


func _refresh_portrait() -> void:
	if portrait_rect == null or GameStateStore.ref == null:
		return
	var at: AtlasTexture = portrait_rect.texture as AtlasTexture
	if at != null:
		var skin_name: String = GameStateStore.ref.get_player_rig_skin()
		var tex: Texture2D = GameStateStore.get_hero_sheet_for_skin(skin_name)
		at.atlas = tex if tex != null else (HERO_TEX_MC2 if GameStateStore.ref.skin_id == &"mc2" else HERO_TEX_SLAVE)
		at.region = PixelKitRig.get_skin_portrait_rect(skin_name)


func _on_touch_toggled(enabled: bool) -> void:
	_refresh_spell_bar_visibility()
	if prompt_panel == null:
		return
	prompt_panel.offset_top = -92.0 if enabled else -72.0
	prompt_panel.offset_bottom = -72.0 if enabled else -52.0
	if enabled:
		prompt_panel.visible = false
	else:
		prompt_panel.visible = not _prompt_key.is_empty()
		if prompt_panel.visible:
			prompt_label.text = device_prompt(tr(_prompt_key), _device)


func _refresh_spell_bar_visibility() -> void:
	if spell_bar == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var touch_on: bool = gs != null and gs.is_touch_enabled()
	var has_skills: bool = gs != null and not gs.learned_skills.is_empty()
	# Progressive Disclosure: sembunyikan SpellBar bila pemain belum punya jurus sihir (Prolog & awal Bab 1)
	spell_bar.visible = (not touch_on) and has_skills and (not _narrative_hidden)


func _set_narrative_focus(hidden: bool) -> void:
	if _narrative_hidden == hidden:
		return
	_narrative_hidden = hidden
	var show_hud: bool = not hidden
	if stats_panel != null:
		stats_panel.visible = show_hud
	var clock_row: CanvasItem = get_node_or_null("ClockRow") as CanvasItem
	if clock_row != null:
		clock_row.visible = show_hud
	var top_right: CanvasItem = get_node_or_null("TopRightCapsule") as CanvasItem
	if top_right != null:
		top_right.visible = show_hud
	if quick_bar != null and hidden:
		quick_bar.visible = false
	if quest_card != null:
		quest_card.visible = show_hud and (not _quest_collapsed)
	if _minimap_hud != null:
		_minimap_hud.visible = show_hud
	if prompt_panel != null and hidden:
		prompt_panel.visible = false
	_refresh_spell_bar_visibility()


static func _compact_badge_title(raw: String, max_len: int = 22) -> String:
	var s: String = raw.strip_edges()
	if s.length() <= max_len:
		return s
	return s.substr(0, maxi(1, max_len - 1)).strip_edges() + "…"


func _is_feature_tooltip_visible() -> bool:
	if StoryManager.ref == null:
		return false
	var ft: CanvasItem = StoryManager.ref.get("_feature_tooltip") as CanvasItem
	return ft != null and ft.visible


func _process(delta: float) -> void:
	# Fokus naratif: sembunyikan HUD & minimap saat kotak dialog / cutscene aktif agar layar bersih!
	var in_narrative: bool = (
		(DialogueBox.ref != null and DialogueBox.ref.visible)
		or (StoryManager.ref != null and bool(StoryManager.ref.get("_in_cutscene")))
	)
	_set_narrative_focus(in_narrative)
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		var cap_hp: int = gs.total_max_hp()
		_hp_target_ratio = clampf(float(gs.hp) / float(maxi(1, cap_hp)), 0.0, 1.0)
		if _trail_ratio > _hp_target_ratio:
			_trail_ratio = maxf(_hp_target_ratio, _trail_ratio - delta * 0.45)
		else:
			_trail_ratio = _hp_target_ratio
		hp_bar.set_ratios(_hp_target_ratio, _trail_ratio)
		# Denyut halus peringatan HP rendah (< 40%) agar kondisi lemah di Prolog terasa jelas
		if _hp_target_ratio < 0.40 and hp_label != null:
			_hp_pulse_t += delta * 5.0
			var pulse: float = 0.72 + 0.28 * sin(_hp_pulse_t)
			hp_label.modulate = Color(1.0, pulse, pulse, 1.0)
		elif hp_label != null:
			hp_label.modulate = Color.WHITE

		var is_peaceful: bool = (
			gs.hp >= cap_hp
			and gs.mp >= gs.total_max_mp()
			and gs.stamina >= gs.max_stamina - 0.5
			and not _boss_active
			and not gs.has_any_status()
		)
		if is_peaceful:
			_peace_timer += delta
			if _peace_timer >= PEACE_FADE_DELAY and not _stats_faded:
				_set_stats_faded(true)
		else:
			_wake_stats_panel()

	if _boss_active:
		if _boss_trail_ratio > _boss_target_ratio:
			_boss_trail_ratio = maxf(_boss_target_ratio, _boss_trail_ratio - delta * 0.38)
		else:
			_boss_trail_ratio = _boss_target_ratio
		boss_hp_bar.set_ratios(_boss_target_ratio, _boss_trail_ratio)

	if compass_icon != null and compass_icon.is_visible_in_tree():
		_update_compass()
	_wayfinder_timer -= delta
	if _wayfinder_timer <= 0.0:
		_wayfinder_timer = 0.25
		_update_quest_wayfinder()
	_meal_buff_accum -= delta
	if _meal_buff_accum <= 0.0:
		_meal_buff_accum = 0.5
		_refresh_meal_buff()
	_status_accum -= delta
	if _status_accum <= 0.0:
		_status_accum = 0.25
		_refresh_status_pill()


func _setup_meal_buff_pill() -> void:
	var clock_row: Container = get_node_or_null("ClockRow") as Container
	if clock_row == null or _meal_buff_plank != null:
		return
	_meal_buff_plank = PanelContainer.new()
	_meal_buff_plank.name = "MealBuffPlank"
	_meal_buff_plank.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_meal_buff_plank.theme_type_variation = &"GrimoireSagePanel"
	_meal_buff_plank.visible = false
	clock_row.add_child(_meal_buff_plank)

	_meal_buff_label = Label.new()
	_meal_buff_label.name = "MealBuffLabel"
	_meal_buff_label.theme_type_variation = &"HeadLabel"
	_meal_buff_label.add_theme_font_size_override(&"font_size", 8)
	_meal_buff_label.add_theme_color_override(&"font_color", COL_SAGE_INK)
	_meal_buff_plank.add_child(_meal_buff_label)


func _refresh_meal_buff() -> void:
	if _meal_buff_plank == null or _meal_buff_label == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.active_meal_id == &"" or gs.meal_buff_timer <= 0.0:
		_meal_buff_plank.visible = false
		return
	var meal: Dictionary = CookingDatabase.get_meal(gs.active_meal_id)
	if meal.is_empty():
		_meal_buff_plank.visible = false
		return
	_meal_buff_plank.visible = true
	_meal_buff_label.text = "* %s %s" % [tr(str(meal["buff_name_key"])), CookingDatabase.format_timer(gs.meal_buff_timer)]


func _setup_astro_buff_pill() -> void:
	var clock_row: Container = get_node_or_null("ClockRow") as Container
	if clock_row == null or _astro_buff_plank != null:
		return
	_astro_buff_plank = PanelContainer.new()
	_astro_buff_plank.name = "AstroBuffPlank"
	_astro_buff_plank.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_astro_buff_plank.theme_type_variation = &"PlankPanel"
	_astro_buff_plank.visible = false
	clock_row.add_child(_astro_buff_plank)

	_astro_buff_label = Label.new()
	_astro_buff_label.name = "AstroBuffLabel"
	_astro_buff_label.theme_type_variation = &"LightLabel"
	_astro_buff_label.add_theme_font_size_override(&"font_size", 8)
	_astro_buff_plank.add_child(_astro_buff_label)


func _refresh_astro_buff() -> void:
	if _astro_buff_plank == null or _astro_buff_label == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		_astro_buff_plank.visible = false
		return
	var astro: Dictionary = gs.active_astro_blessing()
	if astro.is_empty():
		_astro_buff_plank.visible = false
		return
	_astro_buff_plank.visible = true
	_astro_buff_label.text = "* %s (%s)" % [str(astro["short"]), str(astro["bonus_text"])]
	var col: Color = astro.get("color", Color(0.84, 0.90, 1.0, 1.0)) as Color
	_astro_buff_label.add_theme_color_override(&"font_color", col)


func _setup_status_pill() -> void:
	var clock_row: Container = get_node_or_null("ClockRow") as Container
	if clock_row == null or _status_plank != null:
		return
	_status_plank = PanelContainer.new()
	_status_plank.name = "StatusEffectPlank"
	_status_plank.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_plank.theme_type_variation = &"PlankPanel"
	_status_plank.visible = false
	clock_row.add_child(_status_plank)

	_status_label = Label.new()
	_status_label.name = "StatusEffectLabel"
	_status_label.theme_type_variation = &"LightLabel"
	_status_label.add_theme_font_size_override(&"font_size", 8)
	_status_plank.add_child(_status_label)


func _refresh_status_pill() -> void:
	if _status_plank == null or _status_label == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or not gs.has_any_status():
		_status_plank.visible = false
		return
	var txt: String = StatusEffects.format_hud_summary(gs.active_statuses)
	if txt.is_empty():
		_status_plank.visible = false
		return
	_status_plank.visible = true
	_status_label.text = "! %s" % txt
	_status_label.add_theme_color_override(&"font_color", StatusEffects.dominant_color(gs.active_statuses))


func _update_compass() -> void:
	if SceneService.ref == null:
		return
	var player: Node2D = SceneService.ref.get_current_player()
	if player == null or not is_instance_valid(player):
		return
	var f_var: Variant = player.get("facing")
	if not (f_var is Vector2):
		return
	var f: Vector2 = f_var as Vector2
	if f.length_squared() < 0.01:
		return
	compass_icon.needle_angle = f.angle()
	var sector: int = posmod(roundi(f.angle() / (PI / 4.0)), 8)
	var dirs: Array[String] = ["T", "TG", "S", "BD", "B", "BL", "U", "TL"]
	var d_text: String = dirs[sector]
	if d_text != _last_compass_dir:
		_last_compass_dir = d_text
		compass_label.text = d_text


func _wake_stats_panel() -> void:
	_peace_timer = 0.0
	if _stats_faded:
		_set_stats_faded(false)


func _set_stats_faded(faded: bool) -> void:
	_stats_faded = faded
	if not is_inside_tree():
		stats_panel.modulate.a = 0.75 if faded else 1.0
		return
	if _stats_tween != null and _stats_tween.is_valid():
		_stats_tween.kill()
	_stats_tween = create_tween()
	_stats_tween.tween_property(stats_panel, "modulate:a", 0.75 if faded else 1.0, 0.35)


func _refresh_stats() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	_refresh_portrait()
	_refresh_meal_buff()
	_refresh_astro_buff()
	_wake_stats_panel()

	var cap_hp: int = gs.total_max_hp()
	_hp_target_ratio = clampf(float(gs.hp) / float(maxi(1, cap_hp)), 0.0, 1.0)
	if _trail_ratio < _hp_target_ratio:
		_trail_ratio = _hp_target_ratio
	hp_bar.set_ratios(_hp_target_ratio, _trail_ratio)
	hp_label.text = "%d/%d" % [gs.hp, cap_hp]
	hp_label.visible = true

	var sta_ratio: float = clampf(gs.stamina / maxf(1.0, gs.max_stamina), 0.0, 1.0)
	sta_bar.set_ratios(sta_ratio)

	var has_skills: bool = not gs.learned_skills.is_empty()
	var cap_mp: int = gs.total_max_mp()
	var mp_ratio: float = clampf(float(gs.mp) / float(maxi(1, cap_mp)), 0.0, 1.0)
	mp_bar.set_ratios(mp_ratio)
	mp_bar.visible = has_skills
	mp_label.text = "%d/%d" % [gs.mp, cap_mp]
	mp_label.visible = has_skills
	_refresh_spell_bar_visibility()

	level_label.text = "Lv %d" % gs.level
	var needed_exp: int = maxi(1, CombatMath.exp_to_next_level(gs.level))
	var exp_ratio: float = clampf(float(gs.exp) / float(needed_exp), 0.0, 1.0)
	exp_bar.set_ratios(exp_ratio)

	gold_label.text = "%d" % gs.gold
	flask_label.text = "%d" % gs.flask_charges
	var pot_count: int = (
		InventoryLogic.count_item(gs.inventory, &"potion")
		+ InventoryLogic.count_item(gs.inventory, &"hi_potion")
	)
	potion_count_label.visible = pot_count > 0
	potion_count_label.text = "+%d" % pot_count
	_refresh_quest_card()


func _refresh_quest_card() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	_refresh_portrait()
	_refresh_meal_buff()
	var chev: String = " v" if _quest_collapsed else " ^"
	if StoryDatabase.is_story_active(gs.story_stage):
		var st: Dictionary = StoryDatabase.get_stage_for(gs.story_stage, gs.flags)
		quest_title_label.text = str(st.get("chapter_title", tr("ui_story_card_title")))
		var st_title: String = str(st.get("stage_title", "")).strip_edges()
		# Tampilkan progres berburu langsung di kapsul atas saat Hari 3 Berburu aktif
		if gs.story_stage == 6 and int(gs.flags.get("ch1a_hunt_state", 0)) == 1:
			var h_left: int = int(gs.flags.get("ch1a_hunt_left", 0))
			st_title = "Buru Jamur Air (%d/4)" % (4 - clampi(h_left, 0, 4))
		_active_badge_title = _compact_badge_title(st_title if not st_title.is_empty() else tr("ui_story_card_title"), 22)
		quest_name_btn.text = _active_badge_title + chev
		var story_desc: String = "%s — %s" % [
			str(st.get("stage_title", "")),
			StoryDatabase.format_text(str(st.get("immediate", "")), gs.player_name),
		]
		if not _last_wayfinder_hint.is_empty():
			story_desc += "\nArah: %s" % _last_wayfinder_hint
		quest_desc_label.text = story_desc
		call_deferred(&"_sync_minimap_position")
		return
	var snap: Dictionary = gs.quest_snapshot()
	var chosen: Dictionary = QuestDatabase.active_quest_for(snap, gs.claimed_quests, gs.story_stage, gs.accepted_quests)
	if chosen.is_empty():
		quest_title_label.text = tr("ui_quest_card_title")
		quest_desc_label.text = tr("ui_quest_none")
		_active_badge_title = tr("ui_quest_card_title")
		quest_name_btn.text = _active_badge_title + chev
		call_deferred(&"_sync_minimap_position")
		return

	var is_ready: bool = QuestDatabase.is_completed(chosen, snap)
	var q_name: String = tr(String(chosen["name_key"]))
	var prog_txt: String = QuestDatabase.progress_text(chosen, snap)
	_active_badge_title = _compact_badge_title(q_name, 22) + ("!" if is_ready else "")
	quest_name_btn.text = _active_badge_title + chev
	if is_ready:
		var giver_key: String = String(chosen.get("giver_npc", ""))
		quest_title_label.text = "%s · %s" % [tr("ui_quest_card_title"), tr("ui_quest_ready")]
		if not giver_key.is_empty():
			quest_desc_label.text = "%s — Lapor ke %s atau klaim di Jurnal" % [q_name, tr(giver_key)]
		else:
			quest_desc_label.text = q_name
	else:
		quest_title_label.text = "%s · %s" % [tr("ui_quest_card_title"), prog_txt] if prog_txt.contains("/") else tr("ui_quest_card_title")
		var base_desc: String = "%s: %s" % [q_name, tr(String(chosen["desc_key"]))]
		if not _last_wayfinder_hint.is_empty():
			base_desc += "\nArah: %s" % _last_wayfinder_hint
		quest_desc_label.text = base_desc
	call_deferred(&"_sync_minimap_position")


func compute_quest_wayfinder_for(player_world_pos: Vector2) -> Dictionary:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or not gs.quest_compass or gs.is_indoor:
		return {}
	if StoryDatabase.is_story_active(gs.story_stage):
		if gs.is_dark_cave:
			return {}
		var story_rid: StringName = StoryDatabase.target_region_for(gs.story_stage, gs.flags)
		if story_rid == &"" or story_rid == WorldLayout.region_at(player_world_pos):
			return {}
		if WorldLayout.REGIONS.has(story_rid):
			var sreg: Dictionary = WorldLayout.REGIONS[story_rid] as Dictionary
			var srect: Rect2i = sreg["rect"] as Rect2i
			var ssp: Vector2 = sreg.get("spawn_default", Vector2(srect.size) * 0.5) as Vector2
			return {
				"target_pos": Vector2(srect.position) + ssp,
				"label": str(sreg.get("name", String(story_rid))),
			}
		for sm: Dictionary in WorldLayout.SPECIAL_MARKERS:
			if (sm["id"] as StringName) == story_rid:
				return {
					"target_pos": sm["world_pos"] as Vector2,
					"label": str(sm.get("name", String(story_rid))),
				}
		return {}
	var snap: Dictionary = gs.quest_snapshot()
	var q: Dictionary = QuestDatabase.active_quest_for(snap, gs.claimed_quests, gs.story_stage, gs.accepted_quests)
	if q.is_empty() or QuestDatabase.is_completed(q, snap):
		return {}
	var qid: StringName = q["id"] as StringName
	var kind: String = String(q.get("kind", ""))

	# 1) Cek entitas target langsung di pohon scene yang sedang aktif (bos misi atau guru jurus)
	if is_inside_tree():
		if kind == "flag_any" or kind == "flag_all":
			var want_keys: Array = q.get("keys", []) as Array
			var best_en: EnemyBase = null
			var best_ed: float = INF
			for n: Node in get_tree().get_nodes_in_group(&"enemies"):
				if n is EnemyBase:
					var en: EnemyBase = n as EnemyBase
					if en.hp > 0 and en.data != null and want_keys.has(String(en.data.boss_flag)):
						if not bool(gs.get_flag(en.data.boss_flag, false)):
							var d_en: float = player_world_pos.distance_to(en.global_position)
							if d_en < best_ed:
								best_ed = d_en
								best_en = en
			if best_en != null:
				return {
					"target_pos": best_en.global_position,
					"label": tr(best_en.data.name_key),
				}

	# 2) Bila sedang di dunia luar Benua, arahkan ke wilayah target terdekat (atau penanda khusus seperti Gua Batu)
	if gs.is_dark_cave:
		return {}
	var target_rids: Array[StringName] = QuestDatabase.target_regions_for_quest(qid, snap)
	if target_rids.is_empty():
		return {}
	var cur_rid: StringName = WorldLayout.region_at(player_world_pos)
	var best_pos: Vector2 = Vector2.ZERO
	var best_label: String = ""
	var best_dist: float = INF
	for rid: StringName in target_rids:
		if rid == cur_rid:
			continue
		if WorldLayout.REGIONS.has(rid):
			var reg: Dictionary = WorldLayout.REGIONS[rid] as Dictionary
			var r_rect: Rect2i = reg["rect"] as Rect2i
			var sp_def: Vector2 = reg.get("spawn_default", Vector2(r_rect.size) * 0.5) as Vector2
			var wpos: Vector2 = Vector2(r_rect.position) + sp_def
			var d: float = player_world_pos.distance_to(wpos)
			if d < best_dist:
				best_dist = d
				best_pos = wpos
				best_label = str(reg.get("name", String(rid)))
		else:
			for m: Dictionary in WorldLayout.SPECIAL_MARKERS:
				if (m["id"] as StringName) == rid:
					var mpos: Vector2 = m["world_pos"] as Vector2
					var dm: float = player_world_pos.distance_to(mpos)
					if dm < best_dist:
						best_dist = dm
						best_pos = mpos
						best_label = str(m.get("name", String(rid)))
	if best_dist < INF:
		return {"target_pos": best_pos, "label": best_label}
	return {}


func _update_quest_wayfinder() -> void:
	if quest_arrow_icon == null:
		return
	var player: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	if player == null or not is_instance_valid(player):
		quest_arrow_icon.visible = false
		return
	var info: Dictionary = compute_quest_wayfinder_for(player.global_position)
	if info.is_empty():
		quest_arrow_icon.visible = false
		if not _last_wayfinder_hint.is_empty():
			_last_wayfinder_hint = ""
			_refresh_quest_card()
		return
	var tpos: Vector2 = info["target_pos"] as Vector2
	var diff: Vector2 = tpos - player.global_position
	var dist: float = diff.length()
	if dist < 56.0:
		quest_arrow_icon.visible = false
		return
	var ang: float = diff.angle()
	quest_arrow_icon.visible = true
	quest_arrow_icon.needle_angle = ang
	var dirs: Array[String] = ["Timur", "Tenggara", "Selatan", "Barat Daya", "Barat", "Barat Laut", "Utara", "Timur Laut"]
	var short_dirs: Array[String] = ["T", "TG", "S", "BD", "B", "BL", "U", "TL"]
	var sec: int = posmod(roundi(ang / (PI / 4.0)), 8)
	var meters: int = maxi(4, roundi(dist / 16.0))
	var new_hint: String = "%s (%s · %dm)" % [str(info["label"]), dirs[sec], meters]
	quest_arrow_icon.tooltip_text = new_hint
	var chev2: String = " v" if _quest_collapsed else " ^"
	var pill_base: String = _active_badge_title if not _active_badge_title.is_empty() else tr("ui_story_card_title")
	quest_name_btn.text = _compact_badge_title(pill_base, 22) + chev2
	if new_hint != _last_wayfinder_hint:
		_last_wayfinder_hint = new_hint
		if quest_card.visible:
			_refresh_quest_card()


func _toggle_quest_card() -> void:
	_quest_collapsed = not _quest_collapsed
	quest_card.visible = not _quest_collapsed
	_refresh_quest_card()
	_sync_minimap_position()
	call_deferred(&"_sync_minimap_position")
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")


func _sync_minimap_position() -> void:
	if _minimap_hud == null:
		return
	if not quest_card.visible:
		_minimap_hud.set_vertical_offset(30.0)
		return
	var card_h: float = maxf(quest_card.size.y, quest_card.get_combined_minimum_size().y)
	var top_y: float = maxf(94.0, quest_card.position.y + card_h + 4.0)
	_minimap_hud.set_vertical_offset(top_y)


func _on_day_changed(_day: int, _dow: int) -> void:
	_refresh_astro_buff()
	if GameStateStore.ref != null:
		_on_time_changed(GameStateStore.ref.world_hour)
		if GameStateStore.ref.is_market_day() and EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Hari ke-%d · Hari Pasar Lumina! Pasar & alun-alun ramai dikunjungi warga." % GameStateStore.ref.world_day)


func _on_time_changed(hour: float) -> void:
	var hh: int = int(hour) % 24
	var mm: int = int((hour - float(int(hour))) * 60.0)
	var is_day: bool = hour >= 5.5 and hour < 18.5
	time_icon.icon_kind = "sun" if is_day else "moon"
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		if gs.is_market_day():
			time_label.text = "Pasar %02d:%02d" % [hh, mm]
			time_label.add_theme_color_override(&"font_color", Color(1.0, 0.90, 0.56, 1.0))
		else:
			time_label.text = "H%d %02d:%02d" % [gs.world_day, hh, mm]
			time_label.remove_theme_color_override(&"font_color")
		time_label.tooltip_text = "Hari ke-%d · %s" % [gs.world_day, gs.day_name()]
	else:
		time_label.text = "%02d:%02d" % [hh, mm]


func _on_boss_hp_changed(boss_name: String, cur_hp: int, cap_hp: int, active: bool) -> void:
	_boss_active = active and cur_hp > 0
	boss_panel.visible = _boss_active
	if _boss_active:
		_wake_stats_panel()
		boss_name_label.text = boss_name
		_boss_target_ratio = clampf(float(cur_hp) / float(maxi(1, cap_hp)), 0.0, 1.0)
		if _boss_trail_ratio < _boss_target_ratio:
			_boss_trail_ratio = _boss_target_ratio
		boss_hp_bar.set_ratios(_boss_target_ratio, _boss_trail_ratio)
	else:
		_boss_target_ratio = 1.0
		_boss_trail_ratio = 1.0


func _on_interact_prompt(label_key: String, is_visible: bool) -> void:
	_prompt_key = label_key if (is_visible and not label_key.is_empty()) else ""
	var touch_on: bool = GameStateStore.ref != null and GameStateStore.ref.is_touch_enabled()
	prompt_panel.visible = (not _prompt_key.is_empty()) and not touch_on
	if prompt_panel.visible:
		prompt_label.text = device_prompt(tr(_prompt_key), _device)


## Ganti petunjuk tombol [E] sesuai perangkat: [A] untuk controller, tanpa petunjuk untuk layar sentuh.
static func device_prompt(text: String, device: String) -> String:
	if device == "pad":
		return text.replace("[E]", "[A]")
	if device == "touch":
		return text.replace("[E] ", "").replace(" [E]", "").replace("[E]", "")
	return text


func _input(event: InputEvent) -> void:
	var dev: String = _device
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.5):
		dev = "pad"
	elif event is InputEventScreenTouch:
		dev = "touch"
	elif event is InputEventKey or event is InputEventMouseButton:
		dev = "kb"
	if dev != _device:
		_device = dev
		if not _prompt_key.is_empty():
			prompt_label.text = device_prompt(tr(_prompt_key), _device)


func _on_map_changed(map_path: String, _spawn_id: StringName) -> void:
	var base: String = map_path.get_file().get_basename()
	var rid: StringName = StringName(base)
	var reg: Dictionary = WorldLayout.get_region(rid)
	var title_text: String = ""
	var sub_text: String = ""
	if not reg.is_empty():
		title_text = str(reg.get("name", ""))
		sub_text = str(reg.get("subtitle", ""))
	else:
		var key: String = "map_%s" % base
		var translated: String = tr(key)
		title_text = translated if translated != key else base.capitalize()
		if base == "cave":
			sub_text = "Gua Gelap"
		elif base == "temple":
			sub_text = "Danau Cermin"
		elif base in ["home", "home_gallery", "inn", "elderhome", "linahome"]:
			sub_text = "Desa Lumina"
		elif base in ["cathedral_hall", "balai_dewan", "clinic_kitchen", "garnisun_hall"]:
			sub_text = "Balai & Bangunan Kota"
		elif GameStateStore.ref != null and GameStateStore.ref.is_indoor:
			sub_text = "Gelanggang & Ruangan"
		else:
			sub_text = "Wilayah Khusus"
	if base != _last_banner_id:
		_last_banner_id = base
		_show_region_banner(title_text, sub_text)
	_refresh_quest_card()


func _show_region_banner(title_text: String, sub_text: String) -> void:
	region_title_label.text = title_text
	region_subtitle_label.text = sub_text
	var banner_top: float = 82.0 if _is_feature_tooltip_visible() else 42.0
	region_banner.offset_top = banner_top
	region_banner.offset_bottom = banner_top + 30.0
	region_banner.visible = true
	region_banner.modulate.a = 1.0
	if not is_inside_tree():
		return
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	region_banner.modulate.a = 0.0
	_banner_tween = create_tween()
	_banner_tween.tween_property(region_banner, "modulate:a", 1.0, 0.28)
	_banner_tween.tween_interval(1.8)
	_banner_tween.tween_property(region_banner, "modulate:a", 0.0, 0.45)
	_banner_tween.tween_callback(func() -> void: region_banner.visible = false)


func _show_toast(msg: String) -> void:
	toast_label.text = msg
	var stack_down: bool = _is_feature_tooltip_visible() or (region_banner != null and region_banner.visible)
	var toast_top: float = 116.0 if stack_down else 92.0
	toast_panel.offset_top = toast_top
	toast_panel.offset_bottom = toast_top + 18.0
	toast_panel.visible = true
	toast_panel.modulate.a = 1.0
	if not is_inside_tree():
		return
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(2.0)
	_toast_tween.tween_property(toast_panel, "modulate:a", 0.0, 0.45)
	_toast_tween.tween_callback(func() -> void: toast_panel.visible = false)


func _on_dev_pressed() -> void:
	var dbg: DebugMenu = get_tree().root.find_child("DebugMenu", true, false) as DebugMenu
	if dbg != null:
		dbg.toggle_open()


func _toggle_quick_menu() -> void:
	quick_bar.visible = not quick_bar.visible
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")


func _tap_action(action_name: StringName) -> void:
	quick_bar.visible = false
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	var ev: InputEventAction = InputEventAction.new()
	ev.action = action_name
	ev.pressed = true
	Input.parse_input_event(ev)
