class_name HudOverlay
extends Control
## HUD utama bergaya Ivory & Aged Gold (480x270, 100% koordinat bulat, Nearest filter):
## - Kiri Atas: Medalion crest hati menyatu (Fused Crest) dengan bar pahatan chevron mengambang + Flask/Potion + chip ikon Buff 16x16.
## - Tengah Atas: Koridor steril BossPanel (ber-BossCrest) & RegionBanner.
## - Kanan Atas: Ruang bersih MinimapHud + Pita Misi Ringkas di bawahnya + QuestCard lipat.
## - Kiri Bawah (PC) / Adaptif Touch: ClockRow (jam + menu + gaya tempur).
## - Kanan Bawah (PC) / Adaptif Touch: Gold mengambang ber-outline.
## - Combat Juice: delayed catch-up damage bar, hit-flash 0.08s, micro-shake, low-HP diegetic vignette, contextual dimming.

const PEACE_FADE_DELAY: float = 3.5
const PEACE_FADE_ALPHA: float = 0.72
const COMBAT_NON_COMBAT_ALPHA: float = 0.52
const PEACE_FADE_DURATION: float = 0.28
const HP_TRAIL_HOLD_SEC: float = 0.38
const BOSS_TRAIL_HOLD_SEC: float = 0.48
const LOW_HP_THRESHOLD: float = 0.30
const LOW_HP_VIG_MIN_ALPHA: float = 0.08
const LOW_HP_VIG_MAX_ALPHA: float = 0.22
const STATS_BASE_POS: Vector2 = Vector2(8.0, 6.0)
const STATS_BASE_SIZE: Vector2 = Vector2(126.0, 42.0)
const BOSS_BASE_HALF_W: float = 100.0
const BOSS_BASE_TOP: float = 6.0
const BOSS_BASE_BOTTOM: float = 46.0
const MC_PIXEL_SKIN: String = "hero_arka_v7"
const COL_SAGE_INK: Color = Color(0.137, 0.110, 0.102, 1.0)
const COL_OUTLINE_DARK: Color = Color(0.114, 0.082, 0.098, 1.0)
const COL_MARKET_INK: Color = Color(0.545, 0.305, 0.065, 1.0)

const IC_MEAL_FALLBACK: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_status_meal.png")
const IC_HUD_SUN: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_hud_sun.png")
const IC_STATUS_RESTED: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_status_rested.png")
const IC_STATUS_BLADE_OIL: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_status_blade_oil.png")
const IC_STATUS_WARD: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_status_ward.png")
const IC_HOLY: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_status_astro.png")
const IC_FIRE: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_status_burn.png")
const IC_VENOM: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_status_poison.png")
const IC_NOVA: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_status_freeze.png")

const BLOCKING_MENU_NAMES: Array[StringName] = [
	&"InventoryMenu",
	&"JournalMenu",
	&"PauseMenu",
	&"WorldMapMenu",
	&"ShopMenu",
	&"CookingMenu",
	&"QuestOfferModal",
	&"CaravanModal",
	&"TitleScreen",
]
const REGION_BANNER_SUBTITLES: Dictionary = {
	&"village": "Pelukan Pohon Induk",
	&"desa_pertanian": "Lumbung Gandum Barat",
	&"desa_rempah": "Kebun Herba & Lumut Lumen",
	&"desa_ternak": "Padang Kafilah Timur",
	&"desa_pesisir": "Dermaga Teluk & Garam Laut",
	&"ibu_kota": "Pelataran Istana & Garda Surya",
	&"training_glade": "Lapangan Latihan Desa",
	&"forest": "Rimba Penyangga Selatan",
	&"deepwood": "Rimba Bayangan & Aurel",
	&"river": "Aliran Batu & Penyeberangan",
	&"lake": "Perairan Suci & Kuil Cahaya",
	&"meadow": "Sabana Kincir & Angin Timur",
	&"cave": "Tambang Kristal Purba",
	&"swamp": "Lahan Basah Berkabut Tenggara",
	&"snow": "Pegunungan Tulang Naga",
	&"road": "Jalur Batu Kerajaan Aurel",
	&"kgate": "Gerbang Seribu Lentera",
	&"kpasar": "Jantung Niaga Kota Lumina",
	&"kpermukiman": "Balai Dewan & Hunian Kota",
	&"kakademi": "Menara Ilmu & Arsip Cahaya",
	&"kbawah": "Lorong Pekerja & Gelanggang",
}


class DiegeticVignette extends Control:
	const BANDS: int = 5
	const EDGE_DEPTH: float = 28.0
	const CRIMSON_BASE: Color = Color(0.56, 0.04, 0.07, 1.0)

	func _ready() -> void:
		name = "LowHpVignette"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if not resized.is_connected(queue_redraw):
			resized.connect(queue_redraw)

	func _draw() -> void:
		var w: float = floorf(size.x)
		var h: float = floorf(size.y)
		if w < 16.0 or h < 16.0:
			return
		var step_d: float = EDGE_DEPTH / float(BANDS)
		for i: int in BANDS:
			var t: float = 1.0 - float(i) / float(BANDS)
			var band_alpha: float = t * t * 0.42
			var col: Color = Color(CRIMSON_BASE.r, CRIMSON_BASE.g, CRIMSON_BASE.b, band_alpha)
			var d0: float = floorf(float(i) * step_d)
			var d1: float = floorf(float(i + 1) * step_d)
			var thick: float = maxf(1.0, d1 - d0)
			# Atas & Bawah
			draw_rect(Rect2(d0, d0, maxf(1.0, w - d0 * 2.0), thick), col)
			draw_rect(Rect2(d0, h - d1, maxf(1.0, w - d0 * 2.0), thick), col)
			# Kiri & Kanan (di antara strip atas-bawah agar sudut tidak menumpuk ganda)
			var mid_h: float = maxf(1.0, h - d1 * 2.0)
			draw_rect(Rect2(d0, d1, thick, mid_h), col)
			draw_rect(Rect2(w - d1, d1, thick, mid_h), col)
		# Peneduh sudut halus untuk siluet vignette melingkar
		var corner_c: Color = Color(CRIMSON_BASE.r * 0.7, CRIMSON_BASE.g, CRIMSON_BASE.b, 0.35)
		var cs: float = 22.0
		draw_colored_polygon(PackedVector2Array([Vector2(0.0, 0.0), Vector2(cs, 0.0), Vector2(0.0, cs)]), corner_c)
		draw_colored_polygon(PackedVector2Array([Vector2(w, 0.0), Vector2(w - cs, 0.0), Vector2(w, cs)]), corner_c)
		draw_colored_polygon(PackedVector2Array([Vector2(0.0, h), Vector2(cs, h), Vector2(0.0, h - cs)]), corner_c)
		draw_colored_polygon(PackedVector2Array([Vector2(w, h), Vector2(w - cs, h), Vector2(w, h - cs)]), corner_c)


@onready var stats_panel: PanelContainer = $StatsPanel
@onready var portrait_frame: PanelContainer = $StatsPanel/HBox/PortraitFrame
@onready var portrait_rect: TextureRect = $StatsPanel/HBox/PortraitFrame/Portrait
@onready var heart_icon: TextureRect = %HeartIcon
@onready var hp_bar: HudGradientBar = $StatsPanel/HBox/VBox/VitalCluster/HpRow/HpBar
@onready var hp_label: Label = $StatsPanel/HBox/VBox/VitalCluster/HpRow/HpLabel
@onready var leaf_icon: TextureRect = $StatsPanel/HBox/VBox/VitalCluster/StaRow/LeafIcon
@onready var sta_bar: HudGradientBar = $StatsPanel/HBox/VBox/VitalCluster/StaRow/StaBar
@onready var mp_row: HBoxContainer = $StatsPanel/HBox/VBox/MpRow
@onready var star_icon: TextureRect = $StatsPanel/HBox/VBox/MpRow/StarIcon
@onready var mp_bar: HudGradientBar = $StatsPanel/HBox/VBox/MpRow/MpBar
@onready var mp_label: Label = $StatsPanel/HBox/VBox/MpRow/MpLabel
@onready var level_label: Label = $StatsPanel/HBox/VBox/ExpRow/LevelLabel
@onready var exp_bar: HudGradientBar = $StatsPanel/HBox/VBox/ExpRow/ExpBar

@onready var _potion_buff_row: HBoxContainer = $PotionBuffRow
@onready var _hud_flask_label: Label = $PotionBuffRow/FlaskBox/HudFlaskLabel
@onready var potion_count_label: Label = $PotionBuffRow/FlaskBox/HudPotionExtraLabel
@onready var _buff_chip_row: HBoxContainer = $PotionBuffRow/BuffChipRow

@onready var _clock_row: Control = get_node_or_null("ClockRow") as Control
@onready var _top_right_capsule: Control = get_node_or_null("TopRightCapsule") as Control
@onready var _gold_container: HBoxContainer = get_node_or_null("GoldContainer") as HBoxContainer
@onready var time_icon: HudVectorIcon = $ClockRow/ClockPlank/TimeGroup/TimeIcon
@onready var time_label: Label = $ClockRow/ClockPlank/TimeGroup/TimeLabel
@onready var compass_icon: HudVectorIcon = $TopRightCapsule/HBox/CompassIcon
@onready var compass_label: Label = $TopRightCapsule/HBox/CompassLabel
@onready var gold_label: Label = $GoldContainer/GoldLabel
@onready var flask_label: Label = $TopRightCapsule/HBox/FlaskLabel

@onready var quick_bar: VBoxContainer = $QuickBar
@onready var menu_toggle: Button = $ClockRow/MenuToggle
@onready var journal_button: Button = $QuickBar/JournalButton
@onready var bag_button: Button = $QuickBar/BagButton
@onready var skills_button: Button = $QuickBar/SkillsButton
@onready var activity_button: Button = $QuickBar/ActivityButton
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
@onready var boss_crest: TextureRect = $BossPanel/VBox/BossCrest
@onready var boss_name_label: Label = $BossPanel/VBox/BossNameLabel
@onready var boss_hp_bar: HudGradientBar = $BossPanel/VBox/BossHpBar

@onready var prompt_panel: PanelContainer = $PromptPanel
@onready var prompt_glyph: TextureRect = get_node_or_null("PromptPanel/PromptRow/PromptGlyph") as TextureRect
@onready var prompt_label: Label = $PromptPanel/PromptRow/PromptLabel
@onready var toast_panel: PanelContainer = $ToastPanel
@onready var toast_label: Label = $ToastPanel/ToastLabel
@onready var spell_bar: Control = get_node_or_null("SpellBar") as Control

var _hp_target_ratio: float = 1.0
var _trail_ratio: float = 1.0
var _hp_trail_hold: float = 0.0
var _prev_hp: int = -1

var _boss_target_ratio: float = 1.0
var _boss_trail_ratio: float = 1.0
var _boss_trail_hold: float = 0.0
var _boss_active: bool = false
var _prev_boss_ratio: float = 1.0
var _prev_boss_name: String = ""

var _stats_shake_t: float = 0.0
var _stats_shake_dur: float = 0.16
var _stats_shake_amp: float = 0.0
var _boss_shake_t: float = 0.0
var _boss_shake_dur: float = 0.18
var _boss_shake_amp: float = 0.0

var _peace_timer: float = 0.0
var _hover_wake_timer: float = 0.0
var _dim_state: int = 0  # 0=netral(1.0), 1=tempur(stats 1.0, non-tempur 0.52), 2=damai(stats 0.72, non-tempur 1.0)
var _stats_faded: bool = false
var _quest_collapsed: bool = true
var _last_banner_id: String = ""
var _last_compass_dir: String = ""
var _toast_tween: Tween = null
var _banner_tween: Tween = null
var _stats_tween: Tween = null
var _bar_flash_tweens: Dictionary = {}
var _touch_layout_active: bool = false

## Perangkat masukan terakhir ("kb", "pad", "touch") untuk menyesuaikan petunjuk tombol.
var _device: String = "kb"
var _prompt_key: String = ""
var _active_badge_title: String = ""
var _wayfinder_timer: float = 0.0
var _last_wayfinder_hint: String = ""

var _low_hp_vignette: DiegeticVignette = null
var _meal_buff_plank: PanelContainer = null
var _meal_buff_icon: TextureRect = null
var _meal_buff_accum: float = 0.0
var _meal_icon_cache: Dictionary = {}
var _rested_buff_chip: PanelContainer = null
var _blade_oil_buff_chip: PanelContainer = null
var _ward_buff_chip: PanelContainer = null
var _astro_buff_chip: PanelContainer = null
var _astro_buff_icon: TextureRect = null
var _astro_buff_plank: PanelContainer = null  # Pengait kompatibilitas ClockRow/AstroBuffPlank (0x0 tak terlihat)
var _status_plank: PanelContainer = null
var _status_icon: TextureRect = null
var _status_label: Label = null
var _status_accum: float = 0.0

var _minimap_hud: MinimapHud = null
var _style_toggle_btn: Button = null
var _style_drawer: ComboStyleDrawer = null
var _style_wpn_icon_cache: Dictionary = {}
var _narrative_hidden: bool = false
var _hp_pulse_t: float = 0.0
const ActivityMenu = preload("res://ui/activity_menu.gd")
var _activity_menu: ActivityMenu = null
var _watched_menus: Array[CanvasItem] = []

var _portrait_look: CharacterAppearance = null
var _portrait_skin: String = ""

static var ref: HudOverlay = null


func _enter_tree() -> void:
	ref = self


func _ready() -> void:
	prompt_panel.visible = false
	toast_panel.visible = false
	boss_panel.visible = false
	region_banner.visible = false

	_low_hp_vignette = DiegeticVignette.new()
	_low_hp_vignette.visible = false
	_low_hp_vignette.modulate.a = 0.0
	add_child(_low_hp_vignette)
	move_child(_low_hp_vignette, 0)

	journal_button.text = tr("ui_journal")
	bag_button.text = tr("ui_bag")
	skills_button.text = tr("ui_tab_skills")
	var act_label: String = tr("motion_menu")
	activity_button.text = "Gerak" if (act_label.is_empty() or act_label == "motion_menu") else act_label
	map_button.text = tr("ui_map")
	menu_button.text = tr("ui_menu")
	menu_toggle.tooltip_text = tr("ui_menu")
	menu_toggle.pressed.connect(_toggle_quick_menu)
	dev_button.visible = false
	quest_title_label.text = tr("ui_quest_card_title")

	var combo_bar: ComboChainBar = ComboChainBar.new()
	combo_bar.name = "ComboChainBar"
	add_child(combo_bar)

	_setup_style_switcher()
	_activity_menu = ActivityMenu.new()
	add_child(_activity_menu)
	_activity_menu.selected.connect(_on_activity_selected)
	activity_button.pressed.connect(_toggle_activity_menu)

	if EventsBus.ref != null:
		EventsBus.ref.combo_chain_changed.connect(_refresh_style_btn_icon)
		if not EventsBus.ref.inventory_changed.is_connected(_refresh_style_btn_icon):
			EventsBus.ref.inventory_changed.connect(_refresh_style_btn_icon)
		EventsBus.ref.combo_progress.connect(_on_combo_progress_hud)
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
	skills_button.pressed.connect(_on_skills_button_pressed)
	map_button.pressed.connect(func() -> void: _tap_action(&"world_map"))
	menu_button.pressed.connect(func() -> void: _tap_action(&"pause"))
	dev_button.pressed.connect(_on_dev_pressed)
	quest_toggle_btn.pressed.connect(_toggle_quest_card)
	quest_name_btn.pressed.connect(_toggle_quest_card)
	quest_card.resized.connect(_sync_minimap_position)
	if not resized.is_connected(_sync_style_drawer_position):
		resized.connect(_sync_style_drawer_position)
	stats_panel.mouse_entered.connect(_wake_stats_panel)
	if _clock_row != null:
		_clock_row.mouse_entered.connect(_wake_stats_panel)
	if _top_right_capsule != null:
		_top_right_capsule.mouse_entered.connect(_wake_stats_panel)
	if _gold_container != null:
		_gold_container.mouse_entered.connect(_wake_stats_panel)

	_refresh_portrait()
	_setup_meal_buff_pill()
	_setup_rested_buff_chip()
	_setup_blade_oil_buff_chip()
	_setup_ward_buff_chip()
	_setup_astro_buff_pill()
	_setup_status_pill()
	_refresh_stats()
	_refresh_quest_card()
	_refresh_meal_buff()
	_refresh_rested_buff()
	_refresh_blade_oil_buff()
	_refresh_ward_buff()
	_refresh_astro_buff()
	_refresh_status_pill()

	_minimap_hud = MinimapHud.new()
	add_child(_minimap_hud)
	_minimap_hud.visibility_changed.connect(_sync_minimap_position)
	if GameStateStore.ref != null:
		_on_time_changed(GameStateStore.ref.world_hour)
		_on_touch_toggled(GameStateStore.ref.is_touch_enabled())
		if GameStateStore.ref.is_touch_enabled():
			_device = "touch"
	else:
		_apply_responsive_layout(false)
	_sync_minimap_position()
	call_deferred(&"_bind_blocking_menu_watchers")


func _exit_tree() -> void:
	if ref == self:
		ref = null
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
		if EventsBus.ref.combo_chain_changed.is_connected(_refresh_style_btn_icon):
			EventsBus.ref.combo_chain_changed.disconnect(_refresh_style_btn_icon)
		if EventsBus.ref.inventory_changed.is_connected(_refresh_style_btn_icon):
			EventsBus.ref.inventory_changed.disconnect(_refresh_style_btn_icon)
		if EventsBus.ref.combo_progress.is_connected(_on_combo_progress_hud):
			EventsBus.ref.combo_progress.disconnect(_on_combo_progress_hud)
	if _minimap_hud != null and is_instance_valid(_minimap_hud) and _minimap_hud.visibility_changed.is_connected(_sync_minimap_position):
		_minimap_hud.visibility_changed.disconnect(_sync_minimap_position)
	if resized.is_connected(_sync_style_drawer_position):
		resized.disconnect(_sync_style_drawer_position)
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	if _stats_tween != null and _stats_tween.is_valid():
		_stats_tween.kill()
	for bar_key: Variant in _bar_flash_tweens.keys():
		var bar_tw: Tween = _bar_flash_tweens[bar_key] as Tween
		if bar_tw != null and bar_tw.is_valid():
			bar_tw.kill()
	_bar_flash_tweens.clear()
	for m: CanvasItem in _watched_menus:
		if is_instance_valid(m) and m.visibility_changed.is_connected(_on_blocking_menu_visibility_changed):
			m.visibility_changed.disconnect(_on_blocking_menu_visibility_changed)
	_watched_menus.clear()


func _on_skill_changed(_s: StringName) -> void:
	_refresh_stats()


func _on_skin_changed(_skin_id: StringName) -> void:
	_refresh_portrait()


func _refresh_portrait() -> void:
	if portrait_frame == null or not portrait_frame.visible:
		return
	var gs: GameStateStore = GameStateStore.ref
	if portrait_rect == null or gs == null:
		return
	var look: CharacterAppearance = gs.visible_appearance()
	var skin_name: String = gs.get_player_rig_skin()
	if skin_name == _portrait_skin and look.same_as(_portrait_look):
		return
	_portrait_look = look
	_portrait_skin = skin_name
	portrait_rect.texture = V2Portrait.for_player(look, skin_name == MC_PIXEL_SKIN)


func _on_touch_toggled(enabled: bool) -> void:
	_touch_layout_active = enabled
	_apply_responsive_layout(enabled)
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
			_update_prompt_visual()


func _sync_style_drawer_position() -> void:
	if _style_drawer == null:
		return
	var target_y: float = 88.0 if _touch_layout_active else 54.0
	var vp_h: float = get_viewport_rect().size.y if is_inside_tree() else (size.y if size.y > 0.0 else 270.0)
	if vp_h <= 0.0:
		vp_h = 270.0
	var clamped_y: float = minf(target_y, maxf(68.0, vp_h - ComboStyleDrawer.DRAWER_SIZE.y - 4.0))
	_style_drawer.position = Vector2(8.0, clamped_y)


func _apply_responsive_layout(touch_enabled: bool) -> void:
	_touch_layout_active = touch_enabled
	if _clock_row != null:
		if touch_enabled:
			# Mode touch: ClockRow naik ke Kiri-Atas (x=8, y=66) agar bebas dari joystick kiri-bawah
			_clock_row.anchor_left = 0.0
			_clock_row.anchor_right = 0.0
			_clock_row.anchor_top = 0.0
			_clock_row.anchor_bottom = 0.0
			_clock_row.grow_vertical = Control.GROW_DIRECTION_END
			_clock_row.offset_left = 8.0
			_clock_row.offset_right = 144.0
			_clock_row.offset_top = 66.0
			_clock_row.offset_bottom = 86.0
		else:
			# Mode PC/Mac: ClockRow di Kiri-Bawah (x=8, y=-26..-6)
			_clock_row.anchor_left = 0.0
			_clock_row.anchor_right = 0.0
			_clock_row.anchor_top = 1.0
			_clock_row.anchor_bottom = 1.0
			_clock_row.grow_vertical = Control.GROW_DIRECTION_BEGIN
			_clock_row.offset_left = 8.0
			_clock_row.offset_right = 144.0
			_clock_row.offset_top = -26.0
			_clock_row.offset_bottom = -6.0

	if quick_bar != null:
		if touch_enabled:
			quick_bar.anchor_left = 0.0
			quick_bar.anchor_right = 0.0
			quick_bar.anchor_top = 0.0
			quick_bar.anchor_bottom = 0.0
			quick_bar.grow_vertical = Control.GROW_DIRECTION_END
			quick_bar.offset_left = 8.0
			quick_bar.offset_right = 94.0
			quick_bar.offset_top = 90.0
			quick_bar.offset_bottom = 228.0
		else:
			quick_bar.anchor_left = 0.0
			quick_bar.anchor_right = 0.0
			quick_bar.anchor_top = 1.0
			quick_bar.anchor_bottom = 1.0
			quick_bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
			quick_bar.offset_left = 8.0
			quick_bar.offset_right = 94.0
			quick_bar.offset_top = -168.0
			quick_bar.offset_bottom = -30.0

	_sync_style_drawer_position()

	_sync_minimap_position()


func _refresh_spell_bar_visibility() -> void:
	if spell_bar == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var touch_on: bool = gs != null and gs.is_touch_enabled()
	var has_skills: bool = gs != null and not gs.learned_skills.is_empty()
	var in_prolog: bool = gs != null and gs.story_stage in [1, 2]
	# Progressive Disclosure: sembunyikan SpellBar bila pemain belum punya jurus sihir atau masih di Prolog
	spell_bar.visible = (not touch_on) and has_skills and (not in_prolog) and (not _narrative_hidden)


func _set_narrative_focus(hidden: bool) -> void:
	if _narrative_hidden == hidden:
		return
	_narrative_hidden = hidden
	_wake_stats_panel()
	if hidden and _activity_menu != null:
		_activity_menu.hide()
	var show_hud: bool = not hidden
	if stats_panel != null:
		stats_panel.visible = show_hud
	if _potion_buff_row != null:
		_potion_buff_row.visible = show_hud
	if _clock_row != null:
		_clock_row.visible = show_hud
	if _top_right_capsule != null:
		_top_right_capsule.visible = show_hud
	if _gold_container != null:
		_gold_container.visible = show_hud and not (_touch_layout_active and quest_card != null and quest_card.visible)
	if _low_hp_vignette != null and hidden:
		_low_hp_vignette.visible = false
	if quick_bar != null and hidden:
		quick_bar.visible = false
	if _style_drawer != null and hidden:
		_style_drawer.visible = false
	if quest_card != null:
		if hidden:
			_collapse_quest_card()
		else:
			quest_card.visible = not _quest_collapsed
	if _minimap_hud != null:
		_minimap_hud.visible = show_hud
	if prompt_panel != null and hidden:
		prompt_panel.visible = false
	if region_banner != null and hidden:
		region_banner.visible = false
	if toast_panel != null and hidden:
		toast_panel.visible = false
	_refresh_spell_bar_visibility()


func _bind_blocking_menu_watchers() -> void:
	var ui_layer: Node = get_parent()
	if ui_layer == null:
		return
	for mname: StringName in BLOCKING_MENU_NAMES:
		var node: CanvasItem = ui_layer.get_node_or_null(NodePath(mname)) as CanvasItem
		if node == null or _watched_menus.has(node):
			continue
		if not node.visibility_changed.is_connected(_on_blocking_menu_visibility_changed):
			node.visibility_changed.connect(_on_blocking_menu_visibility_changed)
		_watched_menus.append(node)
	_on_blocking_menu_visibility_changed()


func _has_blocking_menu_open() -> bool:
	for m: CanvasItem in _watched_menus:
		if is_instance_valid(m) and m.visible:
			return true
	return false


func _on_blocking_menu_visibility_changed() -> void:
	if _has_blocking_menu_open():
		_wake_stats_panel()
		_close_hud_popovers()
		if prompt_panel != null:
			prompt_panel.visible = false
		if region_banner != null:
			region_banner.visible = false
		if toast_panel != null:
			toast_panel.visible = false


func _collapse_quest_card() -> void:
	if _quest_collapsed and (quest_card == null or not quest_card.visible):
		return
	_quest_collapsed = true
	if quest_card != null:
		quest_card.visible = false
	_refresh_quest_card()
	_sync_minimap_position()


func _close_hud_popovers() -> void:
	if _activity_menu != null:
		_activity_menu.hide()
	if quick_bar != null:
		quick_bar.visible = false
	if _style_drawer != null:
		_style_drawer.visible = false
	_collapse_quest_card()


static func _compact_badge_title(raw: String, max_len: int = 20) -> String:
	var s: String = raw.strip_edges()
	if s.length() <= max_len:
		return s
	return s.substr(0, maxi(1, max_len - 3)).strip_edges() + "..."


func _is_feature_tooltip_visible() -> bool:
	if StoryManager.ref == null:
		return false
	var ft: CanvasItem = StoryManager.ref.get("_feature_tooltip") as CanvasItem
	return ft != null and ft.visible


func _trigger_bar_hit_flash(bar: HudGradientBar, duration: float = 0.08) -> void:
	if bar == null:
		return
	for m: Dictionary in bar.get_method_list():
		if String(m.get("name", "")) == "trigger_hit_flash":
			var args: Array = m.get("args", []) as Array
			if args.is_empty():
				bar.call(&"trigger_hit_flash")
			else:
				bar.call(&"trigger_hit_flash", duration)
			return
	var bar_id: int = bar.get_instance_id()
	if _bar_flash_tweens.has(bar_id):
		var old_tw: Tween = _bar_flash_tweens[bar_id] as Tween
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
		_bar_flash_tweens.erase(bar_id)
	var has_flash_prop: bool = false
	for prop: Dictionary in bar.get_property_list():
		if String(prop.get("name", "")) == "flash_alpha":
			has_flash_prop = true
			break
	if has_flash_prop:
		bar.set(&"flash_alpha", 1.0)
		if is_inside_tree() and DisplayServer.get_name() != "headless":
			var tw: Tween = create_tween()
			tw.set_ignore_time_scale(true)
			_bar_flash_tweens[bar_id] = tw
			tw.tween_property(bar, "flash_alpha", 0.0, duration)
		else:
			bar.set(&"flash_alpha", 0.0)
		return
	if not is_inside_tree() or DisplayServer.get_name() == "headless":
		bar.self_modulate = Color.WHITE
		return
	bar.self_modulate = Color(1.45, 1.45, 1.45, 1.0)
	var ftw: Tween = create_tween()
	ftw.set_ignore_time_scale(true)
	_bar_flash_tweens[bar_id] = ftw
	ftw.tween_property(bar, "self_modulate", Color.WHITE, duration)


func _trigger_stats_shake(amp: float = 1.5, duration: float = 0.16) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_stats_shake_amp = maxf(_stats_shake_amp, clampf(amp, 1.0, 2.0))
	_stats_shake_dur = duration
	_stats_shake_t = duration


func _trigger_boss_shake(amp: float = 1.5, duration: float = 0.18) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_boss_shake_amp = maxf(_boss_shake_amp, clampf(amp, 1.0, 2.0))
	_boss_shake_dur = duration
	_boss_shake_t = duration


func _update_hud_shakes(delta: float) -> void:
	if _stats_shake_t > 0.0 and stats_panel != null:
		_stats_shake_t = maxf(0.0, _stats_shake_t - delta)
		if _stats_shake_t <= 0.0:
			_stats_shake_amp = 0.0
			stats_panel.offset_left = STATS_BASE_POS.x
			stats_panel.offset_top = STATS_BASE_POS.y
			stats_panel.offset_right = STATS_BASE_POS.x + STATS_BASE_SIZE.x
			stats_panel.offset_bottom = STATS_BASE_POS.y + STATS_BASE_SIZE.y
		else:
			var decay: float = _stats_shake_t / maxf(0.01, _stats_shake_dur)
			var cur_a: float = _stats_shake_amp * decay
			var sx: float = clampf(roundf(sin(_stats_shake_t * 72.0) * cur_a), -2.0, 2.0)
			var sy: float = clampf(roundf(cos(_stats_shake_t * 58.0) * cur_a * 0.7), -2.0, 2.0)
			stats_panel.offset_left = STATS_BASE_POS.x + sx
			stats_panel.offset_top = STATS_BASE_POS.y + sy
			stats_panel.offset_right = STATS_BASE_POS.x + STATS_BASE_SIZE.x + sx
			stats_panel.offset_bottom = STATS_BASE_POS.y + STATS_BASE_SIZE.y + sy

	if _boss_shake_t > 0.0 and boss_panel != null:
		_boss_shake_t = maxf(0.0, _boss_shake_t - delta)
		if _boss_shake_t <= 0.0 or not _boss_active:
			_boss_shake_t = 0.0
			_boss_shake_amp = 0.0
			boss_panel.offset_left = -BOSS_BASE_HALF_W
			boss_panel.offset_right = BOSS_BASE_HALF_W
			boss_panel.offset_top = BOSS_BASE_TOP
			boss_panel.offset_bottom = BOSS_BASE_BOTTOM
		else:
			var bdecay: float = _boss_shake_t / maxf(0.01, _boss_shake_dur)
			var ba: float = _boss_shake_amp * bdecay
			var bsx: float = clampf(roundf(sin(_boss_shake_t * 68.0) * ba), -2.0, 2.0)
			var bsy: float = clampf(roundf(cos(_boss_shake_t * 54.0) * ba * 0.7), -2.0, 2.0)
			boss_panel.offset_left = -BOSS_BASE_HALF_W + bsx
			boss_panel.offset_right = BOSS_BASE_HALF_W + bsx
			boss_panel.offset_top = BOSS_BASE_TOP + bsy
			boss_panel.offset_bottom = BOSS_BASE_BOTTOM + bsy


func _process(delta: float) -> void:
	# Fokus naratif: sembunyikan HUD & minimap saat kotak dialog / cutscene aktif agar layar bersih!
	var in_narrative: bool = (
		(DialogueBox.ref != null and DialogueBox.ref.visible)
		or (StoryManager.ref != null and bool(StoryManager.ref.get("_in_cutscene")))
	)
	_set_narrative_focus(in_narrative)
	_update_hud_shakes(delta)

	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		var cap_hp: int = gs.total_max_hp()
		_hp_target_ratio = clampf(float(gs.hp) / float(maxi(1, cap_hp)), 0.0, 1.0)
		if _trail_ratio > _hp_target_ratio:
			if _hp_trail_hold > 0.0:
				_hp_trail_hold = maxf(0.0, _hp_trail_hold - delta)
			else:
				var hp_diff: float = _trail_ratio - _hp_target_ratio
				var hp_step: float = maxf(delta * 0.22, hp_diff * minf(1.0, delta * 5.2))
				_trail_ratio = maxf(_hp_target_ratio, _trail_ratio - hp_step)
		else:
			_trail_ratio = _hp_target_ratio
			_hp_trail_hold = 0.0
		hp_bar.set_ratios(_hp_target_ratio, _trail_ratio)

		# Low-HP Diegetic Vignette (<= 30%) + denyut medalion HeartIcon halus
		var is_low_hp: bool = (not _narrative_hidden) and gs.hp > 0 and _hp_target_ratio <= LOW_HP_THRESHOLD
		if is_low_hp:
			_hp_pulse_t = fmod(_hp_pulse_t + delta * 4.5, TAU)
			var pulse01: float = 0.5 + 0.5 * sin(_hp_pulse_t)
			if _low_hp_vignette != null:
				_low_hp_vignette.visible = true
				_low_hp_vignette.modulate.a = lerpf(LOW_HP_VIG_MIN_ALPHA, LOW_HP_VIG_MAX_ALPHA, pulse01)
			if heart_icon != null:
				heart_icon.pivot_offset = heart_icon.size * 0.5
				var hs: float = 1.0 + 0.08 * pulse01
				heart_icon.scale = Vector2(hs, hs)
				heart_icon.modulate = Color(1.0 + 0.14 * pulse01, 0.78 + 0.22 * pulse01, 0.78 + 0.22 * pulse01, 1.0)
			if hp_label != null:
				hp_label.modulate = Color(1.0, 0.72 + 0.28 * pulse01, 0.72 + 0.28 * pulse01, 1.0)
		else:
			_hp_pulse_t = 0.0
			if _low_hp_vignette != null and _low_hp_vignette.visible:
				_low_hp_vignette.visible = false
			if heart_icon != null:
				heart_icon.scale = Vector2.ONE
				heart_icon.modulate = Color.WHITE
			if hp_label != null:
				hp_label.modulate = Color.WHITE

		# Contextual Combat Dimming
		if _hover_wake_timer > 0.0:
			_hover_wake_timer = maxf(0.0, _hover_wake_timer - delta)
		var in_prolog: bool = gs.is_prolog_in_progress() or (gs.story_stage in [1, 2])
		var popup_open: bool = _has_active_hud_popup()
		var in_combat: bool = (
			not _narrative_hidden
			and (
				gs.hp < cap_hp
				or gs.stamina < gs.max_stamina * 0.95
				or _boss_active
				or gs.has_any_status()
			)
		)
		var is_peaceful: bool = (
			not _narrative_hidden
			and not in_prolog
			and not in_combat
			and not popup_open
			and gs.mp >= gs.total_max_mp()
		)
		if _narrative_hidden or popup_open or _hover_wake_timer > 0.0:
			_peace_timer = 0.0
			_set_dim_state(0)
		elif in_combat:
			_peace_timer = 0.0
			_set_dim_state(1)
		elif is_peaceful:
			_peace_timer += delta
			if _peace_timer >= PEACE_FADE_DELAY:
				_set_dim_state(2)
			else:
				_set_dim_state(0)
		else:
			_peace_timer = 0.0
			_set_dim_state(0)

	if _boss_active:
		if _boss_trail_ratio > _boss_target_ratio:
			if _boss_trail_hold > 0.0:
				_boss_trail_hold = maxf(0.0, _boss_trail_hold - delta)
			else:
				var bdiff: float = _boss_trail_ratio - _boss_target_ratio
				var bstep: float = maxf(delta * 0.18, bdiff * minf(1.0, delta * 4.2))
				_boss_trail_ratio = maxf(_boss_target_ratio, _boss_trail_ratio - bstep)
		else:
			_boss_trail_ratio = _boss_target_ratio
			_boss_trail_hold = 0.0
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
		_refresh_rested_buff()
		_refresh_blade_oil_buff()
		_refresh_ward_buff()
	_status_accum -= delta
	if _status_accum <= 0.0:
		_status_accum = 0.25
		_refresh_status_pill()


func _make_buff_chip_panel(chip_name: String, sb_variant: StringName, seed_id: int, icon_tex: Texture2D) -> Dictionary:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = chip_name
	panel.custom_minimum_size = Vector2(20.0, 20.0)
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	panel.visible = false

	var sb: StorybookStyleBox = StorybookStyleBox.create(sb_variant, seed_id)
	sb.draw_shadow = false
	sb.content_margin_left = 4.0
	sb.content_margin_right = 4.0
	sb.content_margin_top = 4.0
	sb.content_margin_bottom = 4.0
	panel.add_theme_stylebox_override(&"panel", sb)

	var icon: TextureRect = TextureRect.new()
	icon.name = "Icon"
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.custom_minimum_size = Vector2(12.0, 12.0)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture = icon_tex
	panel.add_child(icon)
	return {"panel": panel, "icon": icon}


func _resolve_meal_icon(meal_id: StringName) -> Texture2D:
	if _meal_icon_cache.has(meal_id):
		return _meal_icon_cache[meal_id] as Texture2D
	var tex: Texture2D = IconRegistry.for_meal(meal_id)
	if tex == null:
		tex = IC_MEAL_FALLBACK
	_meal_icon_cache[meal_id] = tex
	return tex


func _setup_meal_buff_pill() -> void:
	if _buff_chip_row == null or _meal_buff_plank != null:
		return
	var chip: Dictionary = _make_buff_chip_panel("MealBuffPlank", &"slot_moss", 91, IC_MEAL_FALLBACK)
	_meal_buff_plank = chip["panel"] as PanelContainer
	_meal_buff_icon = chip["icon"] as TextureRect
	_buff_chip_row.add_child(_meal_buff_plank)


func _refresh_meal_buff() -> void:
	if _meal_buff_plank == null or _meal_buff_icon == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.active_meal_id == &"" or gs.meal_buff_timer <= 0.0:
		_meal_buff_plank.visible = false
		return
	var meal: Dictionary = CookingDatabase.get_meal(gs.active_meal_id)
	if meal.is_empty():
		_meal_buff_plank.visible = false
		return
	_meal_buff_icon.texture = IC_MEAL_FALLBACK
	_meal_buff_plank.tooltip_text = ContinentGeography.sanitize_text("%s (%s)" % [
		tr(str(meal["buff_name_key"])),
		CookingDatabase.format_timer(gs.meal_buff_timer),
	])
	_meal_buff_plank.visible = true


func _setup_rested_buff_chip() -> void:
	if _buff_chip_row == null or _rested_buff_chip != null:
		return
	var chip: Dictionary = _make_buff_chip_panel("RestedBuffChip", &"slot_moss", 92, IC_STATUS_RESTED)
	_rested_buff_chip = chip["panel"] as PanelContainer
	_buff_chip_row.add_child(_rested_buff_chip)


func _refresh_rested_buff() -> void:
	if _rested_buff_chip == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.rested_buff_timer <= 0.0 or gs.rested_comfort_level <= 0:
		_rested_buff_chip.visible = false
		return
	_rested_buff_chip.tooltip_text = ContinentGeography.sanitize_text("Segar Istirahat Lv.%d (%s)" % [
		gs.rested_comfort_level,
		CookingDatabase.format_timer(gs.rested_buff_timer),
	])
	_rested_buff_chip.visible = true


func _setup_blade_oil_buff_chip() -> void:
	if _buff_chip_row == null or _blade_oil_buff_chip != null:
		return
	var chip: Dictionary = _make_buff_chip_panel("BladeOilBuffChip", &"slot_plum", 95, IC_STATUS_BLADE_OIL)
	_blade_oil_buff_chip = chip["panel"] as PanelContainer
	_buff_chip_row.add_child(_blade_oil_buff_chip)


func _refresh_blade_oil_buff() -> void:
	if _blade_oil_buff_chip == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.fire_blade_timer <= 0.0:
		_blade_oil_buff_chip.visible = false
		return
	_blade_oil_buff_chip.tooltip_text = ContinentGeography.sanitize_text("Minyak Bilah Api (%s)" % [
		CookingDatabase.format_timer(gs.fire_blade_timer),
	])
	_blade_oil_buff_chip.visible = true


func _setup_ward_buff_chip() -> void:
	if _buff_chip_row == null or _ward_buff_chip != null:
		return
	var chip: Dictionary = _make_buff_chip_panel("WardBuffChip", &"slot_moss", 96, IC_STATUS_WARD)
	_ward_buff_chip = chip["panel"] as PanelContainer
	_buff_chip_row.add_child(_ward_buff_chip)


func _refresh_ward_buff() -> void:
	if _ward_buff_chip == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.equipped_charm_id == &"":
		_ward_buff_chip.visible = false
		return
	var ch: Dictionary = CharmDatabase.get_charm(gs.equipped_charm_id)
	if ch.is_empty():
		_ward_buff_chip.visible = false
		return
	var notes: Array[String] = []
	if bool(ch.get("immune_poison", false)):
		notes.append("Kebal Racun")
	if bool(ch.get("immune_freeze", false)):
		notes.append("Kebal Beku")
	if bool(ch.get("immune_burn", false)):
		notes.append("Kebal Api")
	var dur_mult: float = float(ch.get("status_dur_mult", 1.0))
	if dur_mult < 0.99:
		notes.append("Tahan Status -%d%%" % roundi((1.0 - dur_mult) * 100.0))
	if notes.is_empty():
		_ward_buff_chip.visible = false
		return
	_ward_buff_chip.tooltip_text = ContinentGeography.sanitize_text("Perisai Jimat · %s" % ", ".join(notes))
	_ward_buff_chip.visible = true


func _setup_astro_buff_pill() -> void:
	if _buff_chip_row != null and _astro_buff_chip == null:
		var chip: Dictionary = _make_buff_chip_panel("AstroBuffChip", &"slot_plum", 93, IC_HOLY)
		_astro_buff_chip = chip["panel"] as PanelContainer
		_astro_buff_icon = chip["icon"] as TextureRect
		_buff_chip_row.add_child(_astro_buff_chip)

	# Pengait 0x0 tak terlihat di ClockRow untuk menjaga kontrak tes lama tanpa meluber teks ASCII
	var clock_row: Container = get_node_or_null("ClockRow") as Container
	if clock_row != null and _astro_buff_plank == null:
		_astro_buff_plank = PanelContainer.new()
		_astro_buff_plank.name = "AstroBuffPlank"
		_astro_buff_plank.custom_minimum_size = Vector2.ZERO
		_astro_buff_plank.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_astro_buff_plank.add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
		_astro_buff_plank.visible = false
		clock_row.add_child(_astro_buff_plank)


func _refresh_astro_buff() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var astro: Dictionary = gs.active_astro_blessing() if gs != null else {}
	var has_astro: bool = not astro.is_empty()
	if _astro_buff_plank != null:
		_astro_buff_plank.visible = has_astro
	if _astro_buff_chip == null or _astro_buff_icon == null:
		return
	if not has_astro:
		_astro_buff_chip.visible = false
		return
	var col: Color = astro.get("color", Color(0.84, 0.90, 1.0, 1.0)) as Color
	_astro_buff_icon.modulate = col
	_astro_buff_chip.tooltip_text = ContinentGeography.sanitize_text("%s (%s)" % [
		str(astro.get("short", "")),
		str(astro.get("bonus_text", "")),
	])
	_astro_buff_chip.visible = true


func _setup_status_pill() -> void:
	if _buff_chip_row == null or _status_plank != null:
		return
	_status_plank = PanelContainer.new()
	_status_plank.name = "StatusEffectPlank"
	_status_plank.custom_minimum_size = Vector2(20.0, 20.0)
	_status_plank.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_status_plank.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_plank.visible = false

	var sb: StorybookStyleBox = StorybookStyleBox.create(&"slot_plum", 94)
	sb.draw_shadow = false
	sb.content_margin_left = 5.0
	sb.content_margin_right = 5.0
	sb.content_margin_top = 4.0
	sb.content_margin_bottom = 4.0
	_status_plank.add_theme_stylebox_override(&"panel", sb)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override(&"separation", 2)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_plank.add_child(hbox)

	_status_icon = TextureRect.new()
	_status_icon.name = "StatusEffectIcon"
	_status_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_status_icon.custom_minimum_size = Vector2(12.0, 12.0)
	_status_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_status_icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	_status_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_icon.texture = IC_VENOM
	hbox.add_child(_status_icon)

	_status_label = Label.new()
	_status_label.name = "StatusEffectLabel"
	_status_label.theme_type_variation = &"LightLabel"
	_status_label.add_theme_font_size_override(&"font_size", 7)
	_status_label.add_theme_color_override(&"font_outline_color", COL_OUTLINE_DARK)
	_status_label.add_theme_constant_override(&"outline_size", 1)
	_status_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(_status_label)

	_buff_chip_row.add_child(_status_plank)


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
	if _status_icon != null:
		if float(gs.active_statuses.get(&"burn", 0.0)) > 0.05:
			_status_icon.texture = IC_FIRE
		elif float(gs.active_statuses.get(&"poison", 0.0)) > 0.05:
			_status_icon.texture = IC_VENOM
		else:
			_status_icon.texture = IC_NOVA
	_status_plank.visible = true
	_status_label.text = ContinentGeography.sanitize_text(txt)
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


func _has_active_hud_popup() -> bool:
	if _has_blocking_menu_open():
		return true
	if quick_bar != null and quick_bar.visible:
		return true
	if quest_card != null and quest_card.visible:
		return true
	if _style_drawer != null and _style_drawer.visible:
		return true
	if _activity_menu != null and _activity_menu.visible:
		return true
	if prompt_panel != null and prompt_panel.visible:
		return true
	if region_banner != null and region_banner.visible:
		return true
	if toast_panel != null and toast_panel.visible:
		return true
	if _is_feature_tooltip_visible():
		return true
	return false


func _combat_focus_targets() -> Array[CanvasItem]:
	var targets: Array[CanvasItem] = []
	for node: CanvasItem in [stats_panel, _potion_buff_row]:
		if node != null and is_instance_valid(node):
			targets.append(node)
	return targets


func _non_combat_targets() -> Array[CanvasItem]:
	var targets: Array[CanvasItem] = []
	for node: CanvasItem in [_clock_row, _top_right_capsule, _minimap_hud, _gold_container]:
		if node != null and is_instance_valid(node):
			targets.append(node)
	return targets


func _wake_stats_panel() -> void:
	_peace_timer = 0.0
	_hover_wake_timer = 1.2
	if _dim_state != 0:
		_set_dim_state(0)


func _set_dim_state(next_state: int) -> void:
	if _dim_state == next_state:
		return
	_dim_state = next_state
	_stats_faded = next_state == 2
	if _stats_tween != null and _stats_tween.is_valid():
		_stats_tween.kill()
		_stats_tween = null

	var stats_alpha: float = PEACE_FADE_ALPHA if next_state == 2 else 1.0
	var non_combat_alpha: float = COMBAT_NON_COMBAT_ALPHA if next_state == 1 else 1.0
	var c_targets: Array[CanvasItem] = _combat_focus_targets()
	var nc_targets: Array[CanvasItem] = _non_combat_targets()

	if not is_inside_tree() or DisplayServer.get_name() == "headless":
		for node: CanvasItem in c_targets:
			node.modulate.a = stats_alpha
		for node: CanvasItem in nc_targets:
			node.modulate.a = non_combat_alpha
		return

	_stats_tween = create_tween()
	_stats_tween.set_ignore_time_scale(true)
	_stats_tween.set_parallel(true)
	for node: CanvasItem in c_targets:
		_stats_tween.tween_property(node, "modulate:a", stats_alpha, PEACE_FADE_DURATION).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	for node: CanvasItem in nc_targets:
		_stats_tween.tween_property(node, "modulate:a", non_combat_alpha, PEACE_FADE_DURATION).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _refresh_stats() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	_refresh_portrait()
	_refresh_meal_buff()
	_refresh_rested_buff()
	_refresh_astro_buff()

	var cap_hp: int = gs.total_max_hp()
	var new_hp_ratio: float = clampf(float(gs.hp) / float(maxi(1, cap_hp)), 0.0, 1.0)
	if _prev_hp >= 0 and gs.hp < _prev_hp:
		var dmg_ratio: float = float(_prev_hp - gs.hp) / float(maxi(1, cap_hp))
		_hp_trail_hold = HP_TRAIL_HOLD_SEC
		_trigger_bar_hit_flash(hp_bar, 0.08)
		_trigger_stats_shake(2.0 if dmg_ratio >= 0.18 else 1.5)
	_prev_hp = gs.hp
	_hp_target_ratio = new_hp_ratio
	if _trail_ratio < _hp_target_ratio:
		_trail_ratio = _hp_target_ratio
		_hp_trail_hold = 0.0
	hp_bar.set_ratios(_hp_target_ratio, _trail_ratio)
	hp_label.text = "%d/%d" % [gs.hp, cap_hp]
	hp_label.visible = true

	var sta_ratio: float = clampf(gs.stamina / maxf(1.0, gs.max_stamina), 0.0, 1.0)
	sta_bar.set_ratios(sta_ratio)

	var has_skills: bool = not gs.learned_skills.is_empty()
	var cap_mp: int = gs.total_max_mp()
	var mp_ratio: float = clampf(float(gs.mp) / float(maxi(1, cap_mp)), 0.0, 1.0)
	mp_bar.set_ratios(mp_ratio)
	if mp_row != null:
		mp_row.visible = has_skills
	if star_icon != null:
		star_icon.visible = has_skills
	mp_bar.visible = has_skills
	mp_label.text = "%d/%d" % [gs.mp, cap_mp]
	mp_label.visible = has_skills
	_refresh_spell_bar_visibility()

	level_label.text = "Lv %d" % gs.level
	var needed_exp: int = maxi(1, CombatMath.exp_to_next_level(gs.level))
	var exp_ratio: float = clampf(float(gs.exp) / float(needed_exp), 0.0, 1.0)
	exp_bar.set_ratios(exp_ratio)

	gold_label.text = "%d" % gs.gold
	if flask_label != null:
		flask_label.text = "%d" % gs.flask_charges
	if _hud_flask_label != null:
		_hud_flask_label.text = "×%d" % gs.flask_charges
		_hud_flask_label.modulate = Color(0.76, 0.68, 0.66, 0.85) if gs.flask_charges <= 0 else Color.WHITE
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
	_refresh_spell_bar_visibility()
	_refresh_meal_buff()
	if StoryDatabase.is_story_active(gs.story_stage):
		var st: Dictionary = StoryDatabase.get_stage_for(gs.story_stage, gs.flags)
		quest_title_label.text = ContinentGeography.sanitize_text(str(st.get("chapter_title", tr("ui_story_card_title"))))
		var st_title: String = ContinentGeography.sanitize_text(str(st.get("stage_title", ""))).strip_edges()
		# Tampilkan progres berburu langsung di pita misi saat berburu aktif
		if gs.story_stage == 6 and int(gs.flags.get("ch1a_hunt_state", 0)) == 1:
			var h_left: int = int(gs.flags.get("ch1a_hunt_left", 0))
			st_title = "Buru Jamur Air (%d/4)" % (4 - clampi(h_left, 0, 4))
		_active_badge_title = _compact_badge_title(st_title if not st_title.is_empty() else tr("ui_story_card_title"), 28)
		quest_name_btn.text = _active_badge_title
		var story_desc: String = ContinentGeography.sanitize_text("%s - %s" % [
			st_title,
			StoryDatabase.format_text(str(st.get("immediate", "")), gs.player_name),
		])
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
		quest_name_btn.text = _active_badge_title
		call_deferred(&"_sync_minimap_position")
		return

	var is_ready: bool = QuestDatabase.is_completed(chosen, snap)
	var q_name: String = ContinentGeography.sanitize_text(tr(String(chosen["name_key"])))
	var prog_txt: String = ContinentGeography.sanitize_text(QuestDatabase.progress_text(chosen, snap))
	_active_badge_title = _compact_badge_title(q_name, 24) + ("!" if is_ready else "")
	quest_name_btn.text = _active_badge_title
	if is_ready:
		var giver_key: String = String(chosen.get("giver_npc", ""))
		quest_title_label.text = "%s · %s" % [tr("ui_quest_card_title"), tr("ui_quest_ready")]
		if not giver_key.is_empty():
			quest_desc_label.text = ContinentGeography.sanitize_text("%s - Lapor ke %s atau klaim di Jurnal" % [q_name, tr(giver_key)])
		else:
			quest_desc_label.text = q_name
	else:
		quest_title_label.text = "%s · %s" % [tr("ui_quest_card_title"), prog_txt] if prog_txt.contains("/") else tr("ui_quest_card_title")
		var base_desc: String = ContinentGeography.sanitize_text("%s: %s" % [q_name, tr(String(chosen["desc_key"]))])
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
		if not WorldLayout.is_benua_map(gs.current_map):
			return {}
		var story_rid: StringName = WorldLayout.gateway_region(StoryDatabase.target_region_for(gs.story_stage, gs.flags))
		if story_rid == &"" or story_rid == WorldLayout.region_at(player_world_pos):
			return {}
		if WorldLayout.REGIONS.has(story_rid):
			var sreg: Dictionary = WorldLayout.REGIONS[story_rid] as Dictionary
			var srect: Rect2i = sreg["rect"] as Rect2i
			var ssp: Vector2 = sreg.get("spawn_default", Vector2(srect.size) * 0.5) as Vector2
			return {
				"target_pos": Vector2(srect.position) + ssp,
				"label": canonical_region_name(story_rid, str(sreg.get("name", String(story_rid)))),
			}
		for sm: Dictionary in WorldLayout.SPECIAL_MARKERS:
			if (sm["id"] as StringName) == story_rid:
				return {
					"target_pos": sm["world_pos"] as Vector2,
					"label": canonical_region_name(story_rid, str(sm.get("name", String(story_rid)))),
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
	if gs.is_dark_cave or not WorldLayout.is_benua_map(gs.current_map):
		return {}
	var target_rids: Array[StringName] = QuestDatabase.target_regions_for_quest(qid, snap)
	if target_rids.is_empty():
		return {}
	var cur_rid: StringName = WorldLayout.region_at(player_world_pos)
	var best_pos: Vector2 = Vector2.ZERO
	var best_label: String = ""
	var best_dist: float = INF
	for target_rid: StringName in target_rids:
		var rid: StringName = WorldLayout.gateway_region(target_rid)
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
				best_label = canonical_region_name(rid, str(reg.get("name", String(rid))))
		else:
			for m: Dictionary in WorldLayout.SPECIAL_MARKERS:
				if (m["id"] as StringName) == rid:
					var mpos: Vector2 = m["world_pos"] as Vector2
					var dm: float = player_world_pos.distance_to(mpos)
					if dm < best_dist:
						best_dist = dm
						best_pos = mpos
						best_label = canonical_region_name(rid, str(m.get("name", String(rid))))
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
	var sec: int = posmod(roundi(ang / (PI / 4.0)), 8)
	var meters: int = maxi(4, roundi(dist / 16.0))
	var new_hint: String = "%s (%s · %dm)" % [str(info["label"]), dirs[sec], meters]
	quest_arrow_icon.tooltip_text = new_hint
	var pill_base: String = _active_badge_title if not _active_badge_title.is_empty() else tr("ui_story_card_title")
	quest_name_btn.text = _compact_badge_title(pill_base, 28)
	if new_hint != _last_wayfinder_hint:
		_last_wayfinder_hint = new_hint
		if quest_card.visible:
			_refresh_quest_card()


func _toggle_quest_card() -> void:
	_wake_stats_panel()
	if _activity_menu != null:
		_activity_menu.hide()
	_quest_collapsed = not _quest_collapsed
	quest_card.visible = not _quest_collapsed
	if quest_card.visible:
		if quick_bar != null:
			quick_bar.visible = false
		if _style_drawer != null:
			_style_drawer.visible = false
	_refresh_quest_card()
	_sync_minimap_position()
	call_deferred(&"_sync_minimap_position")
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")


func _sync_minimap_position() -> void:
	# Minimap tetap di sudut Kanan-Atas (x=416..472, y=6..70); Pita Misi di bawahnya (y=74).
	if _minimap_hud != null and is_instance_valid(_minimap_hud):
		_minimap_hud.set_vertical_offset(6.0)
	var minimap_vis: bool = _minimap_hud != null and is_instance_valid(_minimap_hud) and _minimap_hud.visible
	var ribbon_top: float = 74.0 if minimap_vis else 6.0
	var ribbon_h: float = 20.0
	if _top_right_capsule != null:
		_top_right_capsule.offset_left = -166.0
		_top_right_capsule.offset_right = -8.0
		_top_right_capsule.offset_top = ribbon_top
		_top_right_capsule.offset_bottom = ribbon_top + ribbon_h
		ribbon_h = maxf(20.0, ceilf(_top_right_capsule.get_combined_minimum_size().y))
		_top_right_capsule.offset_bottom = ribbon_top + ribbon_h

	var ribbon_bottom: float = ribbon_top + ribbon_h
	if quest_card != null:
		var q_top: float = ribbon_bottom + 4.0
		quest_card.offset_left = -194.0
		quest_card.offset_right = -8.0
		quest_card.offset_top = q_top
		var q_min_h: float = quest_card.get_combined_minimum_size().y
		var q_h: float = maxf(42.0, ceilf(q_min_h))
		quest_card.offset_bottom = q_top + q_h
		quest_card.size.y = q_h

	if _gold_container != null:
		if _touch_layout_active:
			# Mode touch: Gold pindah tepat di bawah pita misi kanan-atas agar bebas dari tombol serang
			# Sembunyikan sesaat bila QuestCard sedang dibentangkan agar 0 overlap
			var qc_open: bool = quest_card != null and quest_card.visible
			_gold_container.visible = (not _narrative_hidden) and (not qc_open)
			var g_top: float = floorf(ribbon_bottom + 4.0)
			_gold_container.anchor_left = 1.0
			_gold_container.anchor_right = 1.0
			_gold_container.anchor_top = 0.0
			_gold_container.anchor_bottom = 0.0
			_gold_container.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			_gold_container.grow_vertical = Control.GROW_DIRECTION_END
			_gold_container.offset_left = -82.0
			_gold_container.offset_right = -8.0
			_gold_container.offset_top = g_top
			_gold_container.offset_bottom = g_top + 14.0
		else:
			# Mode PC/Mac: Gold mengambang bersih di Kanan-Bawah (right=-10, bottom=-8)
			_gold_container.visible = not _narrative_hidden
			_gold_container.anchor_left = 1.0
			_gold_container.anchor_right = 1.0
			_gold_container.anchor_top = 1.0
			_gold_container.anchor_bottom = 1.0
			_gold_container.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			_gold_container.grow_vertical = Control.GROW_DIRECTION_BEGIN
			_gold_container.offset_left = -82.0
			_gold_container.offset_right = -10.0
			_gold_container.offset_top = -22.0
			_gold_container.offset_bottom = -8.0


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
			time_label.add_theme_color_override(&"font_color", COL_MARKET_INK)
		else:
			time_label.text = "H%d %02d:%02d" % [gs.world_day, hh, mm]
			time_label.add_theme_color_override(&"font_color", Color(0.239, 0.2, 0.18, 1.0))
		time_label.tooltip_text = "Hari ke-%d · %s" % [gs.world_day, gs.day_name()]
	else:
		time_label.text = "%02d:%02d" % [hh, mm]


func _on_boss_hp_changed(boss_name: String, cur_hp: int, cap_hp: int, active: bool) -> void:
	var was_active: bool = _boss_active
	_boss_active = active and cur_hp > 0
	boss_panel.visible = _boss_active
	if _boss_active:
		boss_name_label.text = boss_name
		var new_ratio: float = clampf(float(cur_hp) / float(maxi(1, cap_hp)), 0.0, 1.0)
		var same_boss: bool = was_active and boss_name == _prev_boss_name
		if same_boss and new_ratio < _prev_boss_ratio - 0.001:
			var drop: float = _prev_boss_ratio - new_ratio
			var entered_phase2: bool = _prev_boss_ratio > 0.5 and new_ratio <= 0.5
			_boss_trail_hold = BOSS_TRAIL_HOLD_SEC
			_trigger_bar_hit_flash(boss_hp_bar, 0.08)
			if entered_phase2:
				_trigger_boss_shake(2.0, 0.22)
			elif drop >= 0.06:
				_trigger_boss_shake(1.5, 0.16)
		elif not same_boss:
			_boss_trail_ratio = new_ratio
			_boss_trail_hold = 0.0
		_prev_boss_name = boss_name
		_prev_boss_ratio = new_ratio
		_boss_target_ratio = new_ratio
		if _boss_trail_ratio < _boss_target_ratio:
			_boss_trail_ratio = _boss_target_ratio
			_boss_trail_hold = 0.0
		boss_hp_bar.set_ratios(_boss_target_ratio, _boss_trail_ratio)
	else:
		_boss_target_ratio = 1.0
		_boss_trail_ratio = 1.0
		_boss_trail_hold = 0.0
		_prev_boss_ratio = 1.0
		_prev_boss_name = ""
		_boss_shake_t = 0.0
		boss_panel.offset_left = -BOSS_BASE_HALF_W
		boss_panel.offset_right = BOSS_BASE_HALF_W
		boss_panel.offset_top = BOSS_BASE_TOP
		boss_panel.offset_bottom = BOSS_BASE_BOTTOM


func _on_interact_prompt(label_key: String, is_visible: bool) -> void:
	_prompt_key = label_key if (is_visible and not label_key.is_empty()) else ""
	var touch_on: bool = GameStateStore.ref != null and GameStateStore.ref.is_touch_enabled()
	prompt_panel.visible = (not _prompt_key.is_empty()) and not touch_on
	if prompt_panel.visible:
		_update_prompt_visual()


static func _is_playstation_pad() -> bool:
	var pads: Array[int] = Input.get_connected_joypads()
	if pads.is_empty():
		return false
	var jname: String = Input.get_joy_name(pads[0]).to_lower()
	return jname.contains("playstation") or jname.contains("dualshock") or jname.contains("dualsense") or jname.contains("sony") or jname.contains("ps4") or jname.contains("ps5")


func _update_prompt_visual() -> void:
	if prompt_label == null:
		return
	var raw: String = tr(_prompt_key)
	var has_key_token: bool = raw.contains("[E]")
	if prompt_glyph != null and has_key_token and _device != "touch":
		var g_id: StringName = &"key_e"
		if _device == "pad":
			g_id = &"pad_cross" if _is_playstation_pad() else &"pad_a"
		var g_tex: Texture2D = IconRegistry.for_glyph(g_id)
		prompt_glyph.texture = g_tex
		prompt_glyph.visible = g_tex != null
		if prompt_glyph.visible:
			prompt_label.text = raw.replace("[E] ", "").replace(" [E]", "").replace("[E]", "")
			return
	if prompt_glyph != null:
		prompt_glyph.visible = false
	prompt_label.text = device_prompt(raw, _device)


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
			_update_prompt_visual()


static func canonical_region_name(rid: StringName, fallback: String = "") -> String:
	var base: String = String(rid)
	var key: String = "map_%s" % base
	var translated: String = String(TranslationServer.translate(StringName(key)))
	if translated != key and not translated.is_empty():
		return ContinentGeography.sanitize_text(translated)
	if ContinentGeography.CANONICAL_REGION_NAMES.has(base):
		return ContinentGeography.canonical_region_name(base)
	if not fallback.is_empty():
		return ContinentGeography.sanitize_text(fallback)
	return ContinentGeography.sanitize_text(base.capitalize())


static func canonical_region_subtitle(rid: StringName, fallback: String = "", is_indoor: bool = false) -> String:
	if REGION_BANNER_SUBTITLES.has(rid):
		return str(REGION_BANNER_SUBTITLES[rid])
	var base: String = String(rid)
	if base == "temple":
		return "Danau Cermin"
	if base in ["home", "home_gallery", "inn", "elderhome", "linahome"]:
		return "Desa Lumina"
	if base in ["cathedral_hall", "balai_dewan", "clinic_kitchen"]:
		return "Distrik Permukiman"
	if base == "garnisun_hall":
		return "Gerbang Kota Lumina"
	if base == "kinn":
		return "Distrik Pasar"
	if base == "arsip":
		return "Distrik Akademi"
	if base == "arena":
		return "Kota Bawah"
	if not fallback.is_empty() and fallback != "Benua Lumina":
		return ContinentGeography.sanitize_text(fallback)
	if is_indoor:
		return "Gelanggang & Ruangan"
	return "Wilayah Benua Lumina"


func _on_map_changed(map_path: String, _spawn_id: StringName) -> void:
	if SceneService.ref != null:
		var pl: Player = SceneService.ref.get_current_player() as Player
		if pl != null and is_instance_valid(pl):
			pl.combo_momentum = 0
			pl.combo_momentum_timer = 0.0
	var base: String = map_path.get_file().get_basename()
	var rid: StringName = StringName(base)
	var reg: Dictionary = WorldLayout.get_region(rid)
	var is_indoor: bool = GameStateStore.ref != null and GameStateStore.ref.is_indoor
	var title_text: String = canonical_region_name(rid, str(reg.get("name", "")))
	var sub_text: String = canonical_region_subtitle(rid, str(reg.get("subtitle", "")), is_indoor)
	if base != _last_banner_id:
		_last_banner_id = base
		_show_region_banner(title_text, sub_text)
	_refresh_quest_card()
	call_deferred(&"_sync_minimap_position")


func show_biome_banner(biome_id: StringName) -> void:
	if _narrative_hidden or region_banner == null:
		return
	var meta: Dictionary = ContinentGeography.biome_meta(biome_id)
	var b_title: String = str(meta.get("name", ""))
	var b_sub: String = str(meta.get("subtitle", ""))
	if b_title.is_empty():
		return
	var key: String = "biome_%s" % String(biome_id)
	if key == _last_banner_id:
		return
	_last_banner_id = key
	_show_region_banner(b_title, b_sub)


func _show_region_banner(title_text: String, sub_text: String) -> void:
	region_title_label.text = ContinentGeography.sanitize_text(title_text)
	region_subtitle_label.text = ContinentGeography.sanitize_text(sub_text)
	var banner_top: float = 56.0 if _is_feature_tooltip_visible() else 12.0
	if boss_panel != null and boss_panel.visible:
		banner_top = maxf(banner_top, ceilf(boss_panel.offset_top + maxf(boss_panel.size.y, 44.0) + 4.0))
	if _is_feature_tooltip_visible():
		var ft: Node = StoryManager.ref.get("_feature_tooltip") if StoryManager.ref != null else null
		var ft_panel: Control = ft.get("_panel") as Control if ft != null else null
		if ft_panel != null and ft_panel.visible:
			banner_top = maxf(banner_top, ceilf(ft_panel.offset_top + maxf(ft_panel.size.y, 44.0) + 6.0))
	region_banner.offset_top = banner_top
	region_banner.offset_bottom = banner_top + 34.0
	region_banner.visible = true
	region_banner.modulate.a = 1.0
	if not is_inside_tree():
		return
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	region_banner.modulate.a = 0.0
	_banner_tween = create_tween()
	_banner_tween.set_ignore_time_scale(true)
	_banner_tween.tween_property(region_banner, "modulate:a", 1.0, 0.28)
	_banner_tween.tween_interval(1.8)
	_banner_tween.tween_property(region_banner, "modulate:a", 0.0, 0.45)
	_banner_tween.tween_callback(func() -> void: region_banner.visible = false)


func _on_combo_progress_hud(idx: int, _length: int) -> void:
	if idx >= 0 and toast_panel != null and toast_panel.visible:
		if _toast_tween != null and _toast_tween.is_valid():
			_toast_tween.kill()
		toast_panel.visible = false


func _show_toast(msg: String) -> void:
	toast_label.text = ContinentGeography.sanitize_text(msg)
	var bottom_margin: float = -12.0
	if prompt_panel != null and prompt_panel.visible:
		bottom_margin = prompt_panel.offset_top - 6.0
	elif spell_bar != null and spell_bar.visible:
		bottom_margin = -54.0
	toast_panel.anchor_top = 1.0
	toast_panel.anchor_bottom = 1.0
	toast_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	toast_panel.offset_bottom = bottom_margin
	toast_panel.offset_top = bottom_margin - 20.0
	toast_panel.visible = true
	toast_panel.modulate.a = 1.0
	if not is_inside_tree():
		return
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.set_ignore_time_scale(true)
	_toast_tween.tween_interval(2.0)
	_toast_tween.tween_property(toast_panel, "modulate:a", 0.0, 0.45)
	_toast_tween.tween_callback(func() -> void: toast_panel.visible = false)


func _on_dev_pressed() -> void:
	var dbg: DebugMenu = get_tree().root.find_child("DebugMenu", true, false) as DebugMenu
	if dbg != null:
		dbg.toggle_open()


func _toggle_activity_menu() -> void:
	_wake_stats_panel()
	if _activity_menu.visible:
		_activity_menu.hide()
	elif _can_toggle_style_drawer() and not _has_blocking_menu_open():
		_close_hud_popovers()
		_activity_menu.open()


func _on_activity_selected(id: String) -> void:
	var player: Player = SceneService.ref.get_current_player() as Player if SceneService.ref != null else null
	if player == null or not _can_toggle_style_drawer():
		return
	if id.is_empty():
		if player._is_sitting:
			player.activities.begin_stand()
		else:
			player.activities.stop(player)
	elif not player.activities.choose(player, id):
		_show_toast(tr("motion_busy"))


func _toggle_quick_menu() -> void:
	_wake_stats_panel()
	if _activity_menu != null:
		_activity_menu.hide()
	quick_bar.visible = not quick_bar.visible
	if quick_bar.visible:
		if _style_drawer != null:
			_style_drawer.visible = false
		_collapse_quest_card()
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")


func _make_style_toggle_sb(sb_variant: StringName, seed_id: int, pressed_state: bool = false) -> StorybookStyleBox:
	var sb: StorybookStyleBox = StorybookStyleBox.create(sb_variant, seed_id)
	sb.wobble_amp = 0.0
	sb.corner_radius = 2.5
	sb.draw_shadow = not pressed_state
	sb.content_margin_left = 8.0
	sb.content_margin_right = 8.0
	sb.content_margin_top = 5.0 if pressed_state else 4.0
	sb.content_margin_bottom = 4.0 if pressed_state else 5.0
	return sb


func _setup_style_switcher() -> void:
	var clock_row: Control = get_node_or_null("ClockRow") as Control
	if clock_row != null and _style_toggle_btn == null:
		_style_toggle_btn = Button.new()
		_style_toggle_btn.name = "StyleToggle"
		_style_toggle_btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_style_toggle_btn.focus_mode = Control.FOCUS_NONE
		_style_toggle_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_style_toggle_btn.custom_minimum_size = Vector2(54.0, 20.0)
		_style_toggle_btn.text = tr("hud_style_btn")
		_style_toggle_btn.tooltip_text = tr("hud_style_title")
		_style_toggle_btn.add_theme_font_size_override(&"font_size", 8)
		_style_toggle_btn.add_theme_constant_override(&"icon_max_width", 12)
		_style_toggle_btn.add_theme_color_override(&"font_color", COL_SAGE_INK)
		_style_toggle_btn.add_theme_color_override(&"font_hover_color", COL_SAGE_INK)
		_style_toggle_btn.add_theme_color_override(&"font_pressed_color", COL_SAGE_INK)
		_style_toggle_btn.expand_icon = true
		var sb_n: StorybookStyleBox = _make_style_toggle_sb(&"button", 77, false)
		var sb_h: StorybookStyleBox = _make_style_toggle_sb(&"button_hover", 78, false)
		var sb_p: StorybookStyleBox = _make_style_toggle_sb(&"button_pressed", 79, true)
		_style_toggle_btn.add_theme_stylebox_override(&"normal", sb_n)
		_style_toggle_btn.add_theme_stylebox_override(&"hover", sb_h)
		_style_toggle_btn.add_theme_stylebox_override(&"pressed", sb_p)
		_style_toggle_btn.add_theme_stylebox_override(&"hover_pressed", sb_p)
		_style_toggle_btn.add_theme_stylebox_override(&"focus", sb_h)
		_style_toggle_btn.pressed.connect(_toggle_style_drawer)
		clock_row.add_child(_style_toggle_btn)
		if menu_toggle != null:
			clock_row.move_child(_style_toggle_btn, menu_toggle.get_index() + 1)
	if _style_drawer == null:
		_style_drawer = ComboStyleDrawer.new()
		add_child(_style_drawer)
	_refresh_style_btn_icon()


func _resolve_weapon_style_icon(wpn_id: StringName) -> Texture2D:
	if wpn_id == &"":
		return null
	if _style_wpn_icon_cache.has(wpn_id):
		return _style_wpn_icon_cache[wpn_id] as Texture2D
	var path: String = "res://assets/art/ui/ic_wpn_%s.png" % String(wpn_id)
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = ResourceLoader.load(path) as Texture2D
	_style_wpn_icon_cache[wpn_id] = tex
	return tex


func _refresh_style_btn_icon() -> void:
	if _style_toggle_btn == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var fin_id: StringName = gs.finisher_id if gs != null else ComboDatabase.DEFAULT_FINISHER
	var move_d: Dictionary = ComboDatabase.get_move(fin_id)
	var chosen_tex: Texture2D = move_d.get("icon", null) as Texture2D
	var tip: String = tr("hud_style_title")
	if gs != null and gs.equipped_weapon_id != &"":
		var wpn: WeaponData = ItemDatabase.get_weapon(gs.equipped_weapon_id)
		if wpn != null:
			var wtype: String = wpn.weapon_type
			var is_greatsword: bool = wtype == "greatsword" or String(wpn.id).contains("greatsword")
			if wtype == "bow":
				var bow_tex: Texture2D = _resolve_weapon_style_icon(wpn.id)
				if bow_tex != null:
					chosen_tex = bow_tex
				tip = "%s · Busur (tembakan 3-hit kipas & tahan Serang)" % tr("hud_style_title")
			elif wtype == "staff":
				var staff_tex: Texture2D = _resolve_weapon_style_icon(wpn.id)
				if staff_tex != null:
					chosen_tex = staff_tex
				tip = "%s · Tongkat (tembakan 3-hit kipas & tahan Serang)" % tr("hud_style_title")
			elif is_greatsword:
				var gs_tex: Texture2D = _resolve_weapon_style_icon(wpn.id)
				if gs_tex != null:
					chosen_tex = gs_tex
				tip = "%s · Pedang Besar (%s)" % [tr("hud_style_title"), tr("combo_" + String(fin_id))]
	if chosen_tex != null:
		_style_toggle_btn.icon = chosen_tex
	_style_toggle_btn.tooltip_text = tip


func _can_toggle_style_drawer() -> bool:
	if _narrative_hidden:
		return false
	if get_tree() != null and get_tree().paused:
		return false
	var ui_layer: Node = get_parent()
	if ui_layer != null:
		var ts: CanvasItem = ui_layer.get_node_or_null(^"TitleScreen") as CanvasItem
		if ts != null and ts.visible:
			return false
	return true


func _toggle_style_drawer() -> void:
	_wake_stats_panel()
	if _activity_menu != null:
		_activity_menu.hide()
	if _style_drawer == null:
		return
	if _style_drawer.visible:
		_style_drawer.close_drawer()
	elif _can_toggle_style_drawer():
		quick_bar.visible = false
		_collapse_quest_card()
		_sync_style_drawer_position()
		_style_drawer.open_drawer()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_Y and _can_toggle_style_drawer() and not _has_blocking_menu_open():
		_toggle_activity_menu()
		get_viewport().set_input_as_handled()
		return
	if _activity_menu != null and _activity_menu.visible and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		_activity_menu.hide()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		if _style_drawer != null and _style_drawer.visible:
			_style_drawer.close_drawer()
			get_viewport().set_input_as_handled()
			return
		if quick_bar != null and quick_bar.visible:
			quick_bar.visible = false
			get_viewport().set_input_as_handled()
			return
		if quest_card != null and quest_card.visible:
			_collapse_quest_card()
			get_viewport().set_input_as_handled()
			return
	if _style_drawer == null:
		return
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo and kev.keycode == KEY_G:
			if _style_drawer.visible or _can_toggle_style_drawer():
				_toggle_style_drawer()
				get_viewport().set_input_as_handled()


func _on_skills_button_pressed() -> void:
	quick_bar.visible = false
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if JournalMenu.ref != null:
		JournalMenu.ref.open_skills_menu()


func _tap_action(action_name: StringName) -> void:
	quick_bar.visible = false
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	var ev: InputEventAction = InputEventAction.new()
	ev.action = action_name
	ev.pressed = true
	Input.parse_input_event(ev)
