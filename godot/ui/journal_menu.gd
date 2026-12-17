class_name JournalMenu
extends Control

const TAB_ORDER: Array[String] = ["story", "quests", "bestiary"]
const SCROLL_STEP: int = 36
const TWEEN_DUR: float = 0.14

const FISH_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_item_fish.png")
const BOOK_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_book.png")
const SCROLL_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_scroll.png")
const MAP_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_map.png")
const GEAR_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_gear.png")
const POTION_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_potion.png")
const COIN_ICON_TEX: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_hud_coin.png")
const DIVIDER_TEX: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_divider.png")
const CLASS_KNIGHT_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_class_knight.png")
const CLASS_ARCHER_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_class_archer.png")
const CLASS_ARCHMAGE_ICON_TEX: Texture2D = preload("res://assets/art/ui/ic_class_archmage.png")
const ARCHETYPE_CLASS_ICONS: Dictionary = {
	&"iron_vanguard": CLASS_KNIGHT_ICON_TEX,
	&"wind_ranger": CLASS_ARCHER_ICON_TEX,
	&"lumina_archmage": CLASS_ARCHMAGE_ICON_TEX,
}
const V2_PORTRAIT := preload("res://assets/rig_3d_v2/items/v2_portrait.gd")

const NPC_PORTRAIT_ALIASES: Dictionary = {
	"lina": "Lina",
	"npc_lina": "Lina",
	"npc_lina_name": "Lina",
	"girl": "Lina",
	"tetua_bram": "TetuaBram",
	"tetuabram": "TetuaBram",
	"bram": "TetuaBram",
	"elder": "TetuaBram",
	"npc_elder": "TetuaBram",
	"npc_elder_name": "TetuaBram",
	"pak_besi": "PakBesi",
	"pakbesi": "PakBesi",
	"besi": "PakBesi",
	"smith": "PakBesi",
	"npc_smith": "PakBesi",
	"npc_smith_name": "PakBesi",
	"pemburu_raka": "PemburuRaka",
	"pembururaka": "PemburuRaka",
	"raka": "PemburuRaka",
	"hunter": "PemburuRaka",
	"npc_hunter": "PemburuRaka",
	"npc_hunter_name": "PemburuRaka",
	"pendeta_elian": "PendetaElian",
	"pendetaelian": "PendetaElian",
	"elian": "PendetaElian",
	"priest": "PendetaElian",
	"npc_priest": "PendetaElian",
	"npc_priest_name": "PendetaElian",
	"pertapa_sura": "PertapaSura",
	"pertapasura": "PertapaSura",
	"sura": "PertapaSura",
	"hermit": "PertapaSura",
	"npc_hermit": "PertapaSura",
	"npc_hermit_name": "PertapaSura",
	"penjaga_nila": "PenjagaNila",
	"penjaganila": "PenjagaNila",
	"nila": "PenjagaNila",
	"npc_nila": "PenjagaNila",
	"npc_nila_name": "PenjagaNila",
	"guru_lestari": "GuruLestari",
	"gurulestari": "GuruLestari",
	"lestari": "GuruLestari",
	"npc_lestari": "GuruLestari",
	"bu_rina": "BuRina",
	"burina": "BuRina",
	"rina": "BuRina",
	"npc_rina": "BuRina",
	"bu_prapti": "BuPrapti",
	"buprapti": "BuPrapti",
	"prapti": "BuPrapti",
	"npc_prapti": "BuPrapti",
	"galih": "Galih",
	"npc_galih": "Galih",
	"nimas": "Nimas",
	"npc_nimas": "Nimas",
	"juragan_mahesa": "JuraganMahesa",
	"juraganmahesa": "JuraganMahesa",
	"mahesa": "JuraganMahesa",
	"npc_mahesa": "JuraganMahesa",
	"nahkoda_pandu": "NahkodaPandu",
	"nahkodapandu": "NahkodaPandu",
	"pandu": "NahkodaPandu",
	"npc_pandu": "NahkodaPandu",
	"wakil_dewan_widya": "WakilDewanWidya",
	"wakildewanwidya": "WakilDewanWidya",
	"dewan_widya": "WakilDewanWidya",
	"widya": "WakilDewanWidya",
	"npc_dewan_widya": "WakilDewanWidya",
	"saudagar_prawira": "SaudagarPrawira",
	"saudagarprawira": "SaudagarPrawira",
	"prawira": "SaudagarPrawira",
	"npc_prawira": "SaudagarPrawira",
	"npc_city_merchant": "PedagangKota",
	"pedagang_kota": "PedagangKota",
	"pedagangkota": "PedagangKota",
	"rektor_seno": "RektorSeno",
	"rektorseno": "RektorSeno",
	"seno": "RektorSeno",
	"npc_seno": "RektorSeno",
	"kang_jati": "KangJati",
	"kangjati": "KangJati",
	"jati": "KangJati",
	"npc_jati": "KangJati",
	"kinanti": "Kinanti",
	"npc_kinanti": "Kinanti",
	"kapten_bratasena": "KaptenBratasena",
	"kaptenbratasena": "KaptenBratasena",
	"bratasena": "KaptenBratasena",
	"npc_bratasena": "KaptenBratasena",
	"ratu_wali_nirmala": "RatuWaliNirmala",
	"ratuwalinirmala": "RatuWaliNirmala",
	"wali_nirmala": "RatuWaliNirmala",
	"nirmala": "RatuWaliNirmala",
	"npc_wali_nirmala": "RatuWaliNirmala",
	"panglima_gandewa": "PanglimaGandewa",
	"panglimagandewa": "PanglimaGandewa",
	"panglima_agung_gandewa": "PanglimaGandewa",
	"gandewa": "PanglimaGandewa",
	"npc_panglima_gandewa": "PanglimaGandewa",
	"bendahara_dananjaya": "BendaharaDananjaya",
	"bendaharadananjaya": "BendaharaDananjaya",
	"bendahara_utama_dananjaya": "BendaharaDananjaya",
	"dananjaya": "BendaharaDananjaya",
	"npc_bendahara_dananjaya": "BendaharaDananjaya",
	"pangeran_cakra": "PangeranCakra",
	"pangerancakra": "PangeranCakra",
	"cakra": "PangeranCakra",
	"npc_pangeran_cakra": "PangeranCakra",
	"duta_soraya": "DutaSoraya",
	"dutasoraya": "DutaSoraya",
	"soraya": "DutaSoraya",
	"npc_duta_soraya": "DutaSoraya",
	"ksatria_wira": "KsatriaWira",
	"ksatriawira": "KsatriaWira",
	"wira": "KsatriaWira",
	"npc_ksatria_wira": "KsatriaWira",
	"pak_darto": "PakDarto",
	"darto": "PakDarto",
	"farmer": "PakDarto",
	"npc_farmer_name": "PakDarto",
	"bu_sari": "BuSari",
	"pak_sardi": "PakSardi",
	"sardi": "PakSardi",
	"npc_sardi": "PakSardi",
	"perekrut_bayaran": "PerekrutBayaran",
	"npc_merc": "PerekrutBayaran",
	"guru_tua_akademi": "GuruTuaAkademi",
	"npc_acad_guru": "GuruTuaAkademi",
	"petugas_dewan": "PetugasDewan",
	"npc_dewan": "PetugasDewan",
	"pengawas_gelanggang": "PengawasGelanggang",
	"npc_arena_master": "PengawasGelanggang",
	"pak_joko": "PakJoko",
	"joko": "PakJoko",
	"npc_joko_name": "PakJoko",
	"wati": "Wati",
	"npc_wati_name": "Wati",
	"pak_teguh": "PakTeguh",
	"teguh": "PakTeguh",
	"npc_teguh_name": "PakTeguh",
	"juru_lelang_bastian": "JuruLelangBastian",
	"bastian": "JuruLelangBastian",
	"npc_bastian": "JuruLelangBastian",
	"pak_gun": "PakGun",
	"gun": "PakGun",
	"npc_gun_name": "PakGun",
	"sambo": "Sambo",
	"nenek_ratih": "NenekRatih",
	"ratih": "NenekRatih",
	"ketua_baskara": "KetuaBaskara",
	"baskara": "KetuaBaskara",
	"juru_kontrak_tantri": "JuruKontrakTantri",
	"tantri": "JuruKontrakTantri",
	"perakit_lingga": "PerakitLingga",
	"lingga": "PerakitLingga",
	"pemburu_dirga": "PemburuDirga",
	"dirga": "PemburuDirga",
	"pengintai_lintang": "PengintaiLintang",
	"lintang": "PengintaiLintang",
	"pemburu_yuda": "PemburuYuda",
	"yuda": "PemburuYuda",
	"ksatria_damar": "KsatriaDamar",
	"damar": "KsatriaDamar",
	"prajurit_anggara": "PrajuritAnggara",
	"anggara": "PrajuritAnggara",
	"pemanah_raka": "PemanahRaka",
	"pandai_besi_kota": "PandaiBesiKota",
	"pedagang_malam": "PedagangMalam",
	"budi_kurir": "BudiKurir",
	"budi": "BudiKurir",
	"darma": "Darma",
	"pedagang_bayu": "PedagangBayu",
	"bayu": "PedagangBayu",
	"kusir_kafilah": "KusirKafilah",
	"arsiparis": "Arsiparis",
	"juru_tulis_dewan": "JuruTulisDewan",
	"pendeta_katedral": "PendetaKatedral",
	"bu_laras": "BuLaras",
	"laras": "BuLaras",
	"bu_wulan": "BuWulan",
	"wulan": "BuWulan",
	"perawat_sari": "PerawatSari",
	"sersan_bima": "SersanBima",
	"bima": "SersanBima",
}

const COL_INK: Color = Color(0.137, 0.110, 0.102, 1.0)
const COL_MUTED: Color = Color(0.353, 0.302, 0.361, 1.0)
const COL_GAIN: Color = Color(0.122, 0.302, 0.361, 1.0)
const COL_LOSS: Color = Color(0.686, 0.212, 0.184, 1.0)
const COL_GOLD_INK: Color = Color(0.478, 0.322, 0.098, 1.0)
const COL_MP_INK: Color = Color(0.16, 0.35, 0.62, 1.0)
const COL_DIM_SIL: Color = Color(0.08, 0.06, 0.08, 0.85)
## Tinta ungu tua untuk catatan lore/ekologi agar beda dari teks mekanik.
const COL_LORE: Color = Color(0.302, 0.243, 0.384, 1.0)
const COL_DIVIDER_WING: Color = Color(0.549, 0.341, 0.153, 0.48)
const COL_QUIET_BTN_NORMAL: Color = Color(0.169, 0.129, 0.157, 1.0)      # #2b2128
const COL_QUIET_BTN_HOVER: Color = Color(0.231, 0.176, 0.212, 1.0)       # #3b2d36
const COL_QUIET_BTN_PRESSED: Color = Color(0.129, 0.098, 0.122, 1.0)     # #21191f
const COL_QUIET_BTN_DISABLED: Color = Color(0.169, 0.129, 0.157, 0.72)
const COL_QUIET_BTN_TEXT: Color = Color(0.969, 0.933, 0.847, 1.0)        # #f7eed8
const COL_QUIET_BTN_TEXT_HOVER: Color = Color(1.000, 0.969, 0.886, 1.0)
const COL_QUIET_BTN_TEXT_PRESSED: Color = Color(0.949, 0.792, 0.455, 1.0)
const COL_QUIET_BTN_TEXT_DISABLED: Color = Color(0.720, 0.670, 0.640, 0.75)

static var ref: JournalMenu = null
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
@onready var _hint_glyph_row: HBoxContainer = get_node_or_null("%HintGlyphRow") as HBoxContainer
@onready var _tab_glyph_group: HBoxContainer = get_node_or_null("%TabGlyphGroup") as HBoxContainer
@onready var scroll_box: ScrollContainer = %Scroll
@onready var list_box: VBoxContainer = %ListBox

var _tab: String = "quests"
var _standalone_skills: bool = false
var _standalone_forge: bool = false
const StyleTab = ComboDatabase.StyleTab
var _style_tab: ComboDatabase.StyleTab = StyleTab.BASIC
var _show_basics: bool:
	get:
		return _style_tab != StyleTab.FINISHER
var _journal_full_preview: bool = false
var _journal_preview: ComboMovePreview = null
var _preview_title: Label
var _preview_desc: Label
var _quest_filter: StringName = &"all"
var _codex_filter: StringName = &"all"
## Slot Rantai Jurus yang sedang dipilih untuk dipasangi jurus (0-based).
var _open_tween: Tween = null
var _btn_style_cache: Dictionary = {}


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


## Memetakan ID sekutu/tokoh/kunci lokalisasi ke kunci kanonik outfits.json["npcs"].
static func _resolve_v2_npc_key(raw_key: String) -> String:
	var clean: String = raw_key.strip_edges()
	if clean.is_empty():
		return ""
	if V2ItemCatalog.has_npc_outfit(clean):
		return clean
	var compact: String = clean.replace(" ", "")
	if compact != clean and V2ItemCatalog.has_npc_outfit(compact):
		return compact
	var low: String = clean.to_lower().replace(" ", "_")
	var aliased: String = str(NPC_PORTRAIT_ALIASES.get(low, ""))
	if not aliased.is_empty() and V2ItemCatalog.has_npc_outfit(aliased):
		return aliased
	var low_compact: String = low.replace("_", "")
	var aliased_compact: String = str(NPC_PORTRAIT_ALIASES.get(low_compact, ""))
	if not aliased_compact.is_empty() and V2ItemCatalog.has_npc_outfit(aliased_compact):
		return aliased_compact
	var pascal: String = ""
	for part: String in low.split("_", false):
		if part == "npc" or part == "name":
			continue
		pascal += part.substr(0, 1).to_upper() + part.substr(1)
	if not pascal.is_empty() and V2ItemCatalog.has_npc_outfit(pascal):
		return pascal
	return ""


## Mengambil & men-cache potret 22x22 V2 untuk ID NPC/tokoh; fallback aman ke skin V2 lalu sprite_path lama.
static func npc_portrait(raw_id: String, skin_id: String = "", sprite_path: String = "") -> Texture2D:
	var clean_id: String = raw_id.strip_edges()
	var clean_skin: String = skin_id.strip_edges()
	var clean_sp: String = sprite_path.strip_edges()
	var cache_key: String = clean_id if not clean_id.is_empty() else (clean_skin if not clean_skin.is_empty() else clean_sp)
	if not cache_key.is_empty() and _portrait_cache.has(cache_key):
		return _portrait_cache[cache_key] as Texture2D

	var portrait: Texture2D = null
	var npc_key: String = _resolve_v2_npc_key(clean_id)
	if not npc_key.is_empty():
		portrait = V2_PORTRAIT.for_npc(npc_key)
	if portrait == null and not clean_skin.is_empty():
		portrait = V2_PORTRAIT.for_skin(clean_skin)
	if portrait == null and not clean_sp.is_empty() and ResourceLoader.exists(clean_sp):
		var sheet: Texture2D = ResourceLoader.load(clean_sp) as Texture2D
		portrait = DialogueBox.portrait_from_sheet(sheet)

	if not cache_key.is_empty() and portrait != null:
		_portrait_cache[cache_key] = portrait
	return portrait


## Mengambil & men-cache tekstur potret 22x22 sekutu (prioritas V2Portrait, fallback ke sprite_path lama).
static func ally_portrait(ally: Dictionary) -> Texture2D:
	var aid_str: String = str(ally.get("id", "")).strip_edges()
	var aid: StringName = StringName(aid_str)
	if aid != &"" and _portrait_cache.has(aid):
		return _portrait_cache[aid] as Texture2D

	var portrait: Texture2D = null
	for cand_key: String in ["id", "npc_key", "name_key", "name"]:
		var raw_cand: String = str(ally.get(cand_key, "")).strip_edges()
		if raw_cand.is_empty():
			continue
		var npc_key: String = _resolve_v2_npc_key(raw_cand)
		if not npc_key.is_empty():
			portrait = V2_PORTRAIT.for_npc(npc_key)
			if portrait != null:
				break

	if portrait == null:
		var skin_id: String = str(ally.get("rig_skin", ally.get("skin", ""))).strip_edges()
		if not skin_id.is_empty():
			portrait = V2_PORTRAIT.for_skin(skin_id)

	if portrait == null:
		var sp_path: String = str(ally.get("sprite_path", "")).strip_edges()
		if not sp_path.is_empty() and ResourceLoader.exists(sp_path):
			var sheet: Texture2D = ResourceLoader.load(sp_path) as Texture2D
			portrait = DialogueBox.portrait_from_sheet(sheet)

	if aid != &"" and portrait != null:
		_portrait_cache[aid] = portrait
	return portrait


func _ready() -> void:
	ref = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	if scroll_box != null:
		scroll_box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll_box.follow_focus = true

	title_label.text = tr("ui_journal")
	close_btn.tooltip_text = tr("ui_close")
	tab_story.text = tr("ui_tab_story")
	tab_quests.text = tr("ui_tab_quests")
	tab_skills.text = tr("ui_tab_skills")
	tab_craft.text = tr("ui_tab_craft")
	tab_bestiary.text = tr("ui_tab_bestiary")

	close_btn.focus_mode = Control.FOCUS_ALL
	tab_story.focus_mode = Control.FOCUS_ALL
	tab_quests.focus_mode = Control.FOCUS_ALL
	tab_skills.focus_mode = Control.FOCUS_ALL
	tab_craft.focus_mode = Control.FOCUS_ALL
	tab_bestiary.focus_mode = Control.FOCUS_ALL
	_setup_close_button_feedback()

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
	if ref == self:
		ref = null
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
	var ui_layer: Node = get_parent()
	if ui_layer != null:
		for other_name: StringName in [&"PauseMenu", &"InventoryMenu", &"WorldMapMenu", &"ShopMenu", &"CookingMenu", &"CaravanModal"]:
			var other: CanvasItem = ui_layer.get_node_or_null(NodePath(other_name)) as CanvasItem
			if other != null and other.visible:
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
		if visible and not _standalone_skills and not _standalone_forge:
			get_viewport().set_input_as_handled()
			_close()
		elif visible and (_standalone_skills or _standalone_forge):
			get_viewport().set_input_as_handled()
			_standalone_skills = false
			_standalone_forge = false
			if _tab == "skills" or _tab == "craft":
				_tab = "quests"
			_rebuild()
		elif _can_open_journal():
			get_viewport().set_input_as_handled()
			_standalone_skills = false
			_standalone_forge = false
			if _tab == "skills" or _tab == "craft":
				_tab = "quests"
			_open()
		return
	if event is InputEventKey and not scene_busy:
		var k_open: InputEventKey = event as InputEventKey
		if k_open.pressed and not k_open.echo and k_open.keycode == KEY_K:
			if _is_title_screen_open():
				return
			var gs_k: GameStateStore = GameStateStore.ref
			if gs_k != null and gs_k.is_prolog_in_progress() and not bool(gs_k.flags.get("prolog_branch", false)):
				return
			if visible and _standalone_skills:
				get_viewport().set_input_as_handled()
				_close()
				return
			elif visible and not _standalone_skills:
				get_viewport().set_input_as_handled()
				open_skills_menu()
				return
			elif _can_open_journal():
				get_viewport().set_input_as_handled()
				open_skills_menu()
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
			if kev.keycode == KEY_E or kev.keycode == KEY_TAB:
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
	HitStop.cancel()
	if _show_basics and GameStateStore.ref != null:
		_style_tab = ComboDatabase.basic_tab(GameStateStore.ref.basic_style_id)
	visible = true
	if get_tree() != null:
		get_tree().paused = true
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if scroll_box != null:
		scroll_box.scroll_vertical = 0
	_update_hint()
	_rebuild()
	_refresh_close_btn_visual()
	_focus_primary_control()
	_play_open_tween()


func _play_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if root_panel == null:
		return
	root_panel.pivot_offset = Vector2.ZERO
	root_panel.pivot_offset_ratio = Vector2(0.5, 0.5)
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		root_panel.scale = Vector2.ONE
		root_panel.modulate.a = 1.0
		return
	root_panel.scale = Vector2(0.95, 0.95)
	root_panel.modulate.a = 0.0
	_open_tween = create_tween()
	_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_open_tween.set_ignore_time_scale(true)
	_open_tween.set_parallel(true)
	_open_tween.tween_property(root_panel, "scale", Vector2.ONE, TWEEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_open_tween.tween_property(root_panel, "modulate:a", 1.0, TWEEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _close() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if root_panel != null:
		root_panel.scale = Vector2.ONE
		root_panel.modulate.a = 1.0
	_refresh_close_btn_visual()
	if not visible:
		return
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	visible = false
	if get_tree() != null:
		get_tree().paused = false


func _setup_close_button_feedback() -> void:
	if close_btn == null:
		return
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.mouse_entered.connect(_refresh_close_btn_visual)
	close_btn.mouse_exited.connect(_refresh_close_btn_visual)
	close_btn.focus_entered.connect(_refresh_close_btn_visual)
	close_btn.focus_exited.connect(_refresh_close_btn_visual)
	close_btn.button_down.connect(_refresh_close_btn_visual)
	close_btn.button_up.connect(_refresh_close_btn_visual)
	_refresh_close_btn_visual()


func _refresh_close_btn_visual() -> void:
	if close_btn == null:
		return
	close_btn.pivot_offset = Vector2.ZERO
	close_btn.pivot_offset_ratio = Vector2(0.5, 0.5)
	if close_btn.button_pressed:
		close_btn.modulate = Color(0.86, 0.82, 0.78, 1.0)
		close_btn.scale = Vector2(0.92, 0.92)
	elif close_btn.is_hovered() or close_btn.has_focus():
		close_btn.modulate = Color(1.14, 1.10, 1.04, 1.0)
		close_btn.scale = Vector2(1.06, 1.06)
	else:
		close_btn.modulate = Color.WHITE
		close_btn.scale = Vector2.ONE


func _find_first_focusable_button(root: Node) -> BaseButton:
	if root == null:
		return null
	for ch: Node in root.get_children():
		if ch is BaseButton:
			var btn: BaseButton = ch as BaseButton
			if btn.visible and not btn.disabled and btn.focus_mode != Control.FOCUS_NONE:
				return btn
		var nested: BaseButton = _find_first_focusable_button(ch)
		if nested != null:
			return nested
	return null


func _focus_primary_control() -> void:
	if not _standalone_skills and not _standalone_forge:
		var active_tab_btn: Button = null
		match _tab:
			"story":
				active_tab_btn = tab_story
			"quests":
				active_tab_btn = tab_quests
			"bestiary":
				active_tab_btn = tab_bestiary
		if active_tab_btn != null and active_tab_btn.visible and active_tab_btn.focus_mode != Control.FOCUS_NONE:
			active_tab_btn.grab_focus()
			return
	var first_btn: BaseButton = _find_first_focusable_button(list_box)
	if first_btn != null:
		first_btn.grab_focus()
		return
	if close_btn != null and close_btn.visible and close_btn.focus_mode != Control.FOCUS_NONE:
		close_btn.grab_focus()


func _switch_tab(t: String) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_tab = t
	if scroll_box != null:
		scroll_box.scroll_vertical = 0
	_rebuild()
	_focus_primary_control()


func open_skills_menu() -> void:
	if visible and _standalone_skills:
		return
	if not visible and not _can_open_journal():
		return
	_standalone_skills = true
	_standalone_forge = false
	_tab = "skills"
	if visible:
		if scroll_box != null:
			scroll_box.scroll_vertical = 0
		_rebuild()
		_focus_primary_control()
	else:
		_open()


func open_forge_menu() -> void:
	if visible and _standalone_forge:
		return
	if not visible and not _can_open_journal():
		return
	_standalone_skills = false
	_standalone_forge = true
	_tab = "craft"
	if visible:
		if scroll_box != null:
			scroll_box.scroll_vertical = 0
		_rebuild()
		_focus_primary_control()
	else:
		_open()


func _cycle_tab(step: int) -> void:
	if _standalone_skills or _standalone_forge:
		return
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
	var show_pc: bool = gs == null or not gs.is_touch_enabled()
	if _standalone_skills or _standalone_forge:
		hint_label.text = "[W/S] Gulir · [Esc] Tutup"
	else:
		hint_label.text = "[Q/E] Tab · [W/S] Gulir"
	if _hint_glyph_row != null:
		_hint_glyph_row.visible = show_pc
		if _tab_glyph_group != null:
			_tab_glyph_group.visible = not (_standalone_skills or _standalone_forge)
		hint_label.visible = false
	else:
		hint_label.visible = show_pc


func _on_forge_craft_requested() -> void:
	open_forge_menu()


func _on_arcane_study_requested() -> void:
	open_skills_menu()


func _rebuild_if_open() -> void:
	if visible:
		_rebuild()


func _apply_integer_button_padding(btn: Button, pad_x: float = 8.0, top_y: float = 3.0, bot_y: float = 5.0, pressed_y: float = 4.0) -> void:
	if btn == null:
		return
	var base_type: String = String(btn.theme_type_variation) if btn.theme_type_variation != &"" else "Button"
	var cache_key: String = "%s_%d_%d_%d_%d" % [base_type, int(pad_x), int(top_y), int(bot_y), int(pressed_y)]
	var styles: Dictionary = _btn_style_cache.get(cache_key, {}) as Dictionary
	if styles.is_empty():
		for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			var base_sb: StyleBox = get_theme_stylebox(st, base_type)
			if base_sb == null and st == "hover_pressed":
				base_sb = get_theme_stylebox("pressed", base_type)
			if base_sb == null:
				base_sb = get_theme_stylebox(st, "Button")
			if base_sb != null:
				var dup_sb: StyleBox = base_sb.duplicate()
				var is_pressed: bool = st == "pressed" or st == "hover_pressed"
				dup_sb.content_margin_left = pad_x
				dup_sb.content_margin_right = pad_x
				dup_sb.content_margin_top = pressed_y if is_pressed else top_y
				dup_sb.content_margin_bottom = pressed_y if is_pressed else bot_y
				styles[st] = dup_sb
		_btn_style_cache[cache_key] = styles
	for st: String in styles.keys():
		btn.add_theme_stylebox_override(st, styles[st] as StyleBox)


func _apply_quiet_filter_button_style(btn: Button, pad_x: float = 8.0, top_y: float = 3.0, bot_y: float = 5.0, pressed_y: float = 4.0) -> void:
	if btn == null:
		return
	var cache_key: String = "quiet_plum_%d_%d_%d_%d" % [int(pad_x), int(top_y), int(bot_y), int(pressed_y)]
	var styles: Dictionary = _btn_style_cache.get(cache_key, {}) as Dictionary
	if styles.is_empty():
		var sb_normal: StorybookStyleBox = StorybookStyleBox.create(&"button", 81, COL_QUIET_BTN_NORMAL)
		sb_normal.content_margin_left = pad_x
		sb_normal.content_margin_right = pad_x
		sb_normal.content_margin_top = top_y
		sb_normal.content_margin_bottom = bot_y

		var sb_hover: StorybookStyleBox = StorybookStyleBox.create(&"button", 82, COL_QUIET_BTN_HOVER)
		sb_hover.content_margin_left = pad_x
		sb_hover.content_margin_right = pad_x
		sb_hover.content_margin_top = top_y
		sb_hover.content_margin_bottom = bot_y

		var sb_pressed: StorybookStyleBox = StorybookStyleBox.create(&"button_pressed", 83, COL_QUIET_BTN_PRESSED)
		sb_pressed.draw_shadow = false
		sb_pressed.content_margin_left = pad_x
		sb_pressed.content_margin_right = pad_x
		sb_pressed.content_margin_top = pressed_y
		sb_pressed.content_margin_bottom = pressed_y

		var sb_disabled: StorybookStyleBox = StorybookStyleBox.create(&"button_disabled", 84, COL_QUIET_BTN_DISABLED)
		sb_disabled.draw_shadow = false
		sb_disabled.content_margin_left = pad_x
		sb_disabled.content_margin_right = pad_x
		sb_disabled.content_margin_top = top_y
		sb_disabled.content_margin_bottom = bot_y

		styles = {
			"normal": sb_normal,
			"hover": sb_hover,
			"pressed": sb_pressed,
			"hover_pressed": sb_pressed,
			"disabled": sb_disabled,
			"focus": StyleBoxEmpty.new(),
		}
		_btn_style_cache[cache_key] = styles
	for st: String in styles.keys():
		btn.add_theme_stylebox_override(st, styles[st] as StyleBox)
	btn.add_theme_color_override(&"font_color", COL_QUIET_BTN_TEXT)
	btn.add_theme_color_override(&"font_hover_color", COL_QUIET_BTN_TEXT_HOVER)
	btn.add_theme_color_override(&"font_focus_color", COL_QUIET_BTN_TEXT_HOVER)
	btn.add_theme_color_override(&"font_pressed_color", COL_QUIET_BTN_TEXT_PRESSED)
	btn.add_theme_color_override(&"font_hover_pressed_color", COL_QUIET_BTN_TEXT_PRESSED)
	btn.add_theme_color_override(&"font_disabled_color", COL_QUIET_BTN_TEXT_DISABLED)


func _apply_active_filter_button_style(btn: Button, pad_x: float = 6.0, top_y: float = 3.0, bot_y: float = 5.0, pressed_y: float = 4.0) -> void:
	if btn == null:
		return
	var cache_key: String = "active_gold_slot_%d_%d_%d_%d" % [int(pad_x), int(top_y), int(bot_y), int(pressed_y)]
	var styles: Dictionary = _btn_style_cache.get(cache_key, {}) as Dictionary
	if styles.is_empty():
		var sb_normal: StorybookStyleBox = StorybookStyleBox.create(&"slot_sel", 91)
		sb_normal.draw_shadow = false
		sb_normal.content_margin_left = pad_x
		sb_normal.content_margin_right = pad_x
		sb_normal.content_margin_top = top_y
		sb_normal.content_margin_bottom = bot_y

		var sb_pressed: StorybookStyleBox = StorybookStyleBox.create(&"slot_sel", 92)
		sb_pressed.draw_shadow = false
		sb_pressed.content_margin_left = pad_x
		sb_pressed.content_margin_right = pad_x
		sb_pressed.content_margin_top = pressed_y
		sb_pressed.content_margin_bottom = pressed_y

		styles = {
			"normal": sb_normal,
			"hover": sb_normal,
			"pressed": sb_pressed,
			"hover_pressed": sb_pressed,
			"disabled": sb_normal,
			"focus": StyleBoxEmpty.new(),
		}
		_btn_style_cache[cache_key] = styles
	for st: String in styles.keys():
		btn.add_theme_stylebox_override(st, styles[st] as StyleBox)
	btn.add_theme_color_override(&"font_color", COL_INK)
	btn.add_theme_color_override(&"font_hover_color", COL_INK)
	btn.add_theme_color_override(&"font_focus_color", COL_INK)
	btn.add_theme_color_override(&"font_pressed_color", COL_INK)
	btn.add_theme_color_override(&"font_hover_pressed_color", COL_INK)
	btn.add_theme_color_override(&"font_disabled_color", COL_MUTED)


func _clear_quiet_button_font_overrides(btn: Button) -> void:
	if btn == null:
		return
	for col_name: StringName in [
		&"font_color",
		&"font_hover_color",
		&"font_focus_color",
		&"font_pressed_color",
		&"font_hover_pressed_color",
		&"font_disabled_color",
	]:
		if btn.has_theme_color_override(col_name):
			btn.remove_theme_color_override(col_name)


func _update_tab_styles() -> void:
	var is_standalone: bool = _standalone_skills or _standalone_forge
	if title_label != null:
		if _standalone_skills:
			title_label.text = tr("ui_tab_skills")
		elif _standalone_forge:
			title_label.text = "Tempa"
		else:
			title_label.text = tr("ui_journal")
	tab_story.visible = not is_standalone
	tab_quests.visible = not is_standalone
	tab_bestiary.visible = not is_standalone
	tab_skills.visible = false
	tab_craft.visible = false
	_update_hint()
	tab_story.theme_type_variation = &"TabOn" if _tab == "story" else &"TabOff"
	tab_quests.theme_type_variation = &"TabOn" if _tab == "quests" else &"TabOff"
	tab_skills.theme_type_variation = &"TabOn" if _tab == "skills" else &"TabOff"
	tab_craft.theme_type_variation = &"TabOn" if _tab == "craft" else &"TabOff"
	tab_bestiary.theme_type_variation = &"TabOn" if _tab == "bestiary" else &"TabOff"
	for tb: Button in [tab_story, tab_quests, tab_skills, tab_craft, tab_bestiary]:
		_apply_integer_button_padding(tb, 8.0, 3.0, 5.0, 4.0)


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

	if is_visible_in_tree():
		var vp: Viewport = get_viewport()
		var cur_f: Control = vp.gui_get_focus_owner() if vp != null else null
		if cur_f == null or not is_ancestor_of(cur_f) or not cur_f.is_visible_in_tree() or cur_f.focus_mode != Control.FOCUS_ALL or (cur_f is BaseButton and (cur_f as BaseButton).disabled):
			_focus_primary_control()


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
		var rank_line: String = BondDatabase.rank_dialogue_for(aid, rnk)
		var branch_line: String = BondDatabase.branch_bond_line(aid, gs)
		var bond_note: String = join_notes([
			lore_brief(BondDatabase.bio_for(aid)),
			("\"%s\"" % rank_line) if not rank_line.is_empty() else "",
			("Kabar Terkini: \"%s\"" % branch_line) if not branch_line.is_empty() else "",
		])
		_add_card_row(title_str, desc_str, {
			"note": bond_note,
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
	_build_pillar_stance_section(gs)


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
	_build_combo_chain_section(gs)
	_add_section_header(tr("ui_tab_skills"))
	for sk: Dictionary in SkillDatabase.SKILLS:
		var sid: StringName = sk["id"] as StringName
		var learned: bool = gs.learned_skills.has(sid)
		var is_act: bool = gs.active_skill_id == sid
		var uses: int = int(gs.skill_uses.get(String(sid), 0))
		var tier: int = gs.skill_tier(sid)
		var mp_cost: int = gs.effective_skill_mp_cost(sid) if gs != null else int(sk.get("mp_cost", 0))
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
		var teacher: String = SkillDatabase.teacher_text(sid)
		var sk_note: String = join_notes([
			("Guru: %s" % teacher) if not teacher.is_empty() else "",
			lore_brief(SkillDatabase.lore_text(sid), is_act) if learned else "",
		])
		_add_card_row(title_txt, sub, {
			"note": sk_note,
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
	_build_combat_mechanics_section()
	_build_tome_study_section(gs)


## Semua daftar gaya dasar memakai satu pilihan tersimpan. Pamungkas dipilih terpisah.
func _build_combo_chain_section(gs: GameStateStore) -> void:
	var tabs: HBoxContainer = HBoxContainer.new()
	tabs.add_theme_constant_override(&"separation", 3)
	var keys: Array[String] = ["base_title", "base_classic_title", "base_v31_tab", "finisher_title"]
	var ratios: Array[float] = [1.28, 1.00, 0.56, 1.16]
	for tab: ComboDatabase.StyleTab in [StyleTab.BASIC, StyleTab.CLASSIC, StyleTab.V31, StyleTab.FINISHER]:
		var button: Button = Button.new()
		var is_active_tab: bool = tab == _style_tab
		button.text = "%s (%d)" % [tr(keys[tab]), ComboDatabase.styles_for(tab).size()]
		button.custom_minimum_size = Vector2(0.0, 19.0)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_stretch_ratio = ratios[tab]
		button.clip_text = true
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		button.toggle_mode = true
		button.button_pressed = is_active_tab
		if is_active_tab:
			button.theme_type_variation = &""
			_apply_active_filter_button_style(button, 6.0, 3.0, 5.0, 4.0)
		else:
			button.theme_type_variation = &""
			_apply_quiet_filter_button_style(button, 8.0, 3.0, 5.0, 4.0)
		button.pressed.connect(_switch_style_list.bind(tab))
		tabs.add_child(button)
	list_box.add_child(tabs)
	_add_combo_preview_banner(gs)
	_preview_journal_style(&"")
	if _show_basics:
		var grid: GridContainer = GridContainer.new()
		grid.columns = 3
		grid.add_theme_constant_override(&"h_separation", 4)
		grid.add_theme_constant_override(&"v_separation", 4)
		list_box.add_child(grid)
		for id: StringName in ComboDatabase.styles_for(_style_tab):
			var button: Button = Button.new()
			var is_cur_style: bool = id == gs.basic_style_id
			button.name = "Style_" + String(id)
			button.text = tr("base_" + String(id))
			button.tooltip_text = tr("base_" + String(id) + "_desc")
			button.icon = ComboDatabase.style_icon(id, _style_tab)
			button.add_theme_constant_override(&"icon_max_width", 12)
			button.custom_minimum_size = Vector2(0.0, 20.0)
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.clip_text = true
			button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			if is_cur_style:
				button.theme_type_variation = &"PrimaryButton"
				_apply_integer_button_padding(button, 14.0, 3.0, 5.0, 4.0)
			else:
				button.theme_type_variation = &""
				_apply_quiet_filter_button_style(button, 8.0, 3.0, 5.0, 4.0)
			button.pressed.connect(_select_style.bind(id, true))
			button.mouse_entered.connect(_preview_journal_style.bind(id))
			button.mouse_exited.connect(_preview_journal_style.bind(&""))
			grid.add_child(button)
		return

	for id: StringName in ComboDatabase.FINISHERS:
		var active: bool = id == gs.finisher_id
		var radius: int = int(ComboDatabase.area_radius(id))
		var area: String = tr("finisher_area") % radius if radius > 0 else tr("finisher_direct")
		var weapon: String = ComboStyleDrawer.weapon_tag(id)
		if not weapon.is_empty():
			area = "%s · %s" % [weapon, area]
		var card: PanelContainer = _add_card_row(tr("combo_" + String(id)), tr("finisher_" + String(id)), {
			"icon": ComboDatabase.style_icon(id, _style_tab), "icon_size": 22,
			"highlight": active, "footer_left": area,
			"tag_text": tr("ui_active_skill") if active else "",
			"action_text": "" if active else tr("ui_equip"),
			"on_press": _select_style.bind(id, false),
		})
		card.name = "Style_" + String(id)
		card.mouse_entered.connect(_preview_journal_style.bind(id))
		card.mouse_exited.connect(_preview_journal_style.bind(&""))


func _add_combo_preview_banner(gs: GameStateStore) -> void:
	var panel: PanelContainer = PanelContainer.new()
	panel.theme_type_variation = &"ParchmentPanel"
	var base_parch: StyleBox = get_theme_stylebox(&"panel", &"ParchmentPanel")
	if base_parch != null:
		var parch_sb: StyleBox = base_parch.duplicate()
		parch_sb.content_margin_left = 16.0
		parch_sb.content_margin_right = 14.0
		parch_sb.content_margin_top = 11.0
		parch_sb.content_margin_bottom = 12.0
		panel.add_theme_stylebox_override(&"panel", parch_sb)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 8)
	panel.add_child(row)

	_journal_preview = ComboMovePreview.new()
	_journal_preview.custom_minimum_size = Vector2(118.0, 82.0)
	var preview_id: StringName = gs.basic_style_id
	if _show_basics and preview_id not in ComboDatabase.styles_for(_style_tab):
		preview_id = ComboDatabase.styles_for(_style_tab)[0]
	_journal_preview.set_preview(preview_id, gs.finisher_id, &"full" if _journal_full_preview else (&"basic" if _show_basics else &"finisher"))
	row.add_child(_journal_preview)

	var col: VBoxContainer = VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override(&"separation", 3)
	row.add_child(col)

	var head: Label = Label.new()
	_preview_title = head
	head.text = tr("finisher_current") % tr("combo_" + String(gs.finisher_id))
	head.theme_type_variation = &"HeadLabel"
	head.add_theme_font_size_override(&"font_size", 9)
	head.add_theme_color_override(&"font_color", COL_INK)
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(head)

	var help: Label = Label.new()
	_preview_desc = help
	help.text = tr("finisher_help")
	help.add_theme_font_size_override(&"font_size", 8)
	help.add_theme_color_override(&"font_color", COL_MUTED)
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(help)

	var ctrls: HBoxContainer = HBoxContainer.new()
	ctrls.add_theme_constant_override(&"separation", 4)
	col.add_child(ctrls)

	var btn_full: Button = Button.new()
	btn_full.text = "4-Hit"
	btn_full.focus_mode = Control.FOCUS_ALL
	btn_full.custom_minimum_size = Vector2(0.0, 18.0)
	btn_full.add_theme_font_size_override(&"font_size", 7)
	if _journal_full_preview:
		btn_full.theme_type_variation = &"TabOn"
		_clear_quiet_button_font_overrides(btn_full)
		_apply_integer_button_padding(btn_full, 8.0, 3.0, 5.0, 4.0)
	else:
		btn_full.theme_type_variation = &""
		_apply_quiet_filter_button_style(btn_full, 8.0, 3.0, 5.0, 4.0)
	btn_full.pressed.connect(func() -> void:
		_journal_full_preview = not _journal_full_preview
		if _journal_full_preview:
			btn_full.theme_type_variation = &"TabOn"
			_clear_quiet_button_font_overrides(btn_full)
			_apply_integer_button_padding(btn_full, 8.0, 3.0, 5.0, 4.0)
		else:
			btn_full.theme_type_variation = &""
			_apply_quiet_filter_button_style(btn_full, 8.0, 3.0, 5.0, 4.0)
		_preview_journal_style(&"")
	)
	ctrls.add_child(btn_full)

	var btn_spd: Button = Button.new()
	btn_spd.text = "1x"
	btn_spd.focus_mode = Control.FOCUS_ALL
	btn_spd.custom_minimum_size = Vector2(0.0, 18.0)
	btn_spd.add_theme_font_size_override(&"font_size", 7)
	_apply_quiet_filter_button_style(btn_spd, 8.0, 3.0, 5.0, 4.0)
	btn_spd.pressed.connect(func() -> void:
		if _journal_preview != null:
			var spd: float = _journal_preview.toggle_speed()
			btn_spd.text = "0.5x" if spd < 0.75 else "1x"
	)
	ctrls.add_child(btn_spd)

	var btn_dir: Button = Button.new()
	btn_dir.text = _journal_preview.direction_label()
	btn_dir.focus_mode = Control.FOCUS_ALL
	btn_dir.custom_minimum_size = Vector2(0.0, 18.0)
	btn_dir.add_theme_font_size_override(&"font_size", 7)
	_apply_quiet_filter_button_style(btn_dir, 8.0, 3.0, 5.0, 4.0)
	btn_dir.pressed.connect(func() -> void:
		if _journal_preview != null:
			_journal_preview.cycle_direction()
			btn_dir.text = _journal_preview.direction_label()
	)
	ctrls.add_child(btn_dir)

	list_box.add_child(panel)


func _preview_journal_style(hover_id: StringName) -> void:
	if _journal_preview == null or not is_instance_valid(_journal_preview):
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var b_id: StringName = hover_id if (_show_basics and hover_id != &"") else gs.basic_style_id
	var f_id: StringName = hover_id if ((not _show_basics) and hover_id != &"") else gs.finisher_id
	if _show_basics:
		var styles: Array[StringName] = ComboDatabase.styles_for(_style_tab)
		if b_id not in styles:
			b_id = styles[0]
		var key: String = "base_" + String(b_id)
		_preview_title.text = tr("base_active" if b_id == gs.basic_style_id else "base_preview") % tr(key)
		var weapon: String = ComboStyleDrawer.weapon_tag(b_id)
		var lead: String = "" if weapon.is_empty() else weapon + " · "
		_preview_desc.text = lead + tr(key + "_desc") + " " + tr("base_v31_help" if _style_tab == StyleTab.V31 else "base_help")
	else:
		var hovering: bool = f_id != gs.finisher_id
		_preview_title.text = tr("base_preview" if hovering else "finisher_current") % tr("combo_" + String(f_id))
		var f_weapon: String = ComboStyleDrawer.weapon_tag(f_id)
		var f_lead: String = "" if f_weapon.is_empty() else f_weapon + " · "
		_preview_desc.text = (f_lead + tr("finisher_" + String(f_id))) if hovering else (f_lead + tr("finisher_help"))
	var mode: StringName = &"full" if _journal_full_preview else (&"basic" if _show_basics else &"finisher")
	_journal_preview.custom_minimum_size.y = 96.0 if mode != &"finisher" and b_id in ComboDatabase.V31_STYLES else 82.0
	_journal_preview.set_preview(b_id, f_id, mode)


func _switch_style_list(tab: ComboDatabase.StyleTab) -> void:
	_style_tab = tab
	scroll_box.scroll_vertical = 0
	_rebuild()


func _select_style(id: StringName, basic: bool) -> void:
	if basic:
		GameStateStore.ref.select_basic_style(id)
	else:
		GameStateStore.ref.select_finisher(id)
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_rebuild()


## Ikon kartu untuk aliran tempur; 3 arketipe Trilogi Kelas memakai ikon khusus 24x24 tajam.
static func archetype_icon(arch_id: StringName) -> Texture2D:
	return ARCHETYPE_CLASS_ICONS.get(arch_id, BOOK_ICON_TEX) as Texture2D


func _build_archetypes_section(gs: GameStateStore) -> void:
	_add_section_header(tr("ui_arch_header"))
	for arch: Dictionary in ArchetypeDatabase.ARCHETYPES:
		var aid: StringName = arch["id"] as StringName
		var unlocked: bool = ArchetypeDatabase.is_unlocked(aid, gs.learned_skills)
		var is_act: bool = gs.active_archetype_id == aid
		var btn_txt: String = "" if (is_act or not unlocked) else tr("ui_equip_skill")
		var title_txt: String = tr(String(arch["name_key"]))
		var has_class_icon: bool = ARCHETYPE_CLASS_ICONS.has(aid)
		_add_card_row(title_txt, tr(String(arch["desc_key"])), {
			"highlight": is_act,
			"icon": archetype_icon(aid),
			"icon_box_size": Vector2(26, 26) if has_class_icon else Vector2(22, 22),
			"icon_size": 24 if has_class_icon else 16,
			"icon_tint": Color.WHITE if unlocked else Color(0.55, 0.5, 0.45, 0.65),
			"title_color": COL_INK,
			"tag_text": "Aktif" if is_act else ("Siap" if unlocked else "Terkunci"),
			"tag_tone": &"sage" if is_act else (&"gold" if unlocked else &"lavender"),
			"action_text": btn_txt,
			"disabled": (not unlocked) or is_act,
			"on_press": func() -> void: _on_select_archetype(aid),
			"card_modulate": Color.WHITE if unlocked else Color(1.0, 1.0, 1.0, 0.78),
		})


## Menampilkan 4 teknik inti tempur (Elak Sempurna, Goyahkan Musuh, Panah Penembus, Ledakan Arkana) dengan ikon 24x24 1:1.
func _build_combat_mechanics_section() -> void:
	_add_section_header("Teknik Tempur Inti")
	var entries: Array[Dictionary] = [
		{
			"id": &"perfect_dodge",
			"title": "Elak Sempurna",
			"desc": "Guling tepat sebelum pukulan musuh mengenai tubuh untuk memperlambat sesaat dan mengisi serangan balik.",
			"tag": "Refleks",
			"tone": &"mist",
		},
		{
			"id": &"stagger",
			"title": "Goyahkan Musuh",
			"desc": "Hantaman berat pedang besar atau serangan beruntun menguras keseimbangan lawan hingga limbung terbuka.",
			"tag": "Keseimbangan",
			"tone": &"gold",
		},
		{
			"id": &"pierce_arrow",
			"title": "Panah Penembus",
			"desc": "Tahan serangan saat memakai busur untuk melepas anak panah angin yang menembus barisan musuh.",
			"tag": "Jarak Jauh",
			"tone": &"sage",
		},
		{
			"id": &"arcane_nova",
			"title": "Ledakan Arkana",
			"desc": "Tahan serangan saat memegang tongkat sihir untuk melepas gelombang arkana memutar di sekeliling Arka.",
			"tag": "Arkana",
			"tone": &"lavender",
		},
	]
	for entry: Dictionary in entries:
		var mid: StringName = entry["id"] as StringName
		_add_card_row(str(entry["title"]), str(entry["desc"]), {
			"icon": IconRegistry.for_combat(mid),
			"icon_size": 24,
			"title_color": COL_INK,
			"tag_text": str(entry["tag"]),
			"tag_tone": entry["tone"] as StringName,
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
		var craft_hint: String = ItemDatabase.missing_ingredients_hint(gs.inventory, need, 2) if (not already_owned and not can_make) else ""
		_add_card_row(tr(String(r["name_key"])), ", ".join(parts), {
			"note": craft_hint,
			"note_color": COL_GOLD_INK,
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
			var w_need: Dictionary = cost.get("ingredients", {}) as Dictionary
			var w_hint: String = ItemDatabase.missing_ingredients_hint(gs.inventory, w_need, 2) if not can_up else ""
			var desc_w: String = "+%d ATK · +2%% Kritis · %s" % [CraftLogic.WEAPON_ATK_PER_LV, CraftLogic.format_upgrade_cost(gs.inventory, cost)]
			_add_card_row(eq_tag + disp, desc_w, {
				"note": w_hint,
				"note_color": COL_GOLD_INK,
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
			var a_need: Dictionary = cost_a.get("ingredients", {}) as Dictionary
			var a_hint: String = ItemDatabase.missing_ingredients_hint(gs.inventory, a_need, 2) if not can_up_a else ""
			var desc_a: String = "+%d DEF · +%d HP · %s" % [CraftLogic.ARMOR_DEF_PER_LV, CraftLogic.ARMOR_HP_PER_LV, CraftLogic.format_upgrade_cost(gs.inventory, cost_a)]
			_add_card_row(eq_tag_a + disp_a, desc_a, {
				"note": a_hint,
				"note_color": COL_GOLD_INK,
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
				"note": _rune_note(rid, is_cur),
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
				"note": _rune_note(arid, is_acur),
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


## Asal bengkel + kisah rune; kisah penuh hanya untuk rune yang sedang terpasang.
func _rune_note(rune_id: StringName, is_current: bool) -> String:
	var origin: String = ForgeRuneDatabase.origin_text(rune_id)
	return join_notes([
		("Asal: %s" % origin) if not origin.is_empty() else "",
		lore_brief(ForgeRuneDatabase.lore_text(rune_id), is_current),
	])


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
		var u_need: Dictionary = u.get("ingredients", {}) as Dictionary
		var u_hint: String = ItemDatabase.missing_ingredients_hint(gs.inventory, u_need, 2) if (not built and not can_b) else ""
		_add_card_row(tr(String(u["name_key"])), desc_u, {
			"note": u_hint,
			"note_color": COL_GOLD_INK,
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
	if is_visible_in_tree():
		var target_cf: Button = list_box.find_child("CodexFilter_" + String(f), true, false) as Button
		if target_cf != null and target_cf.is_visible_in_tree() and not target_cf.disabled:
			target_cf.grab_focus()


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
		cf_btn.custom_minimum_size = Vector2(0.0, 18.0)
		cf_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cf_btn.focus_mode = Control.FOCUS_ALL
		if _codex_filter == cf_id:
			cf_btn.theme_type_variation = &""
			_apply_active_filter_button_style(cf_btn, 8.0, 3.0, 5.0, 4.0)
		else:
			cf_btn.theme_type_variation = &""
			_apply_quiet_filter_button_style(cf_btn, 8.0, 3.0, 5.0, 4.0)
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
		var eco_note: String = ""
		if known:
			var eid: StringName = entry.get("id", &"") as StringName
			var beh: String = BestiaryDatabase.behavior_note_for(eid) if kills >= 3 else ""
			var branch_eco: String = BestiaryDatabase.branch_ecology_note(eid, gs)
			eco_note = join_notes([
				lore_brief(BestiaryDatabase.ecology_note_for(eid), ed.is_boss),
				("Taktik: %s" % beh) if not beh.is_empty() else "",
				("Dampak Benua: %s" % branch_eco) if not branch_eco.is_empty() else "",
			])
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
			"note": eco_note,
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
		var pillar_txt: String = ""
		if known:
			var rid: StringName = entry.get("id", &"") as StringName
			var branch_reg: String = RegionCodexDatabase.branch_region_summary(rid, gs)
			pillar_txt = join_notes([
				RegionCodexDatabase.pillar_note_for(rid),
				("Kabar Terkini: %s" % branch_reg) if not branch_reg.is_empty() else "",
			])
			var badges: String = RegionCodexDatabase.region_badges_summary(gs, entry)
			desc_r = tr(String(entry["lore_key"]))
			if not badges.is_empty():
				desc_r += "\n" + badges
			var trade_info: String = atlas_region_trade_summary(gs, rid)
			if not trade_info.is_empty():
				desc_r += "\n" + trade_info
		else:
			desc_r = "Wilayah belum dijelajahi - temukan jalurnya di Benua Lumina."
		_add_card_row(title_r, desc_r, {
			"note": pillar_txt,
			"icon": MAP_ICON_TEX,
			"icon_box_size": Vector2(24, 24),
			"icon_size": 14,
			"icon_tint": Color.WHITE if known else Color(0.08, 0.08, 0.12, 0.85),
			"title_color": COL_INK if known else COL_MUTED,
			"desc_color": COL_INK if known else COL_MUTED,
			"card_modulate": Color.WHITE if known else Color(1.0, 1.0, 1.0, 0.82),
		})


## Menyusun ringkasan 1 baris padat arus kafilah & pasokan komoditas/hasil alam untuk seluruh 21 wilayah Atlas.
static func atlas_region_trade_summary(gs: GameStateStore, rid: StringName) -> String:
	return RegionCodexDatabase.region_trade_and_supply_line(gs, rid)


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
		var have_fish: int = int(order["have_fish"])
		var need_fish: int = int(order["need_fish"])
		var fresh_q: int = int(order.get("fresh_quota", need_fish))
		var mkt_tag: String = " (+25% Hari Pasar)" if bool(order["market_bonus"]) else ""
		var o_title: String = "%s%s" % [tr(String(o_theme["name_key"])), mkt_tag]
		var need_rod_catch: bool = (not o_done) and have_fish >= need_fish and fresh_q < need_fish
		var rod_tag: String = (" · Tangkapan Joran %d/%d" % [mini(maxi(0, fresh_q), need_fish), need_fish]) if need_rod_catch else ""
		var o_desc: String = "%s\n%s %d/%d%s · +%dG · +%d EXP" % [
			tr(String(o_theme["desc_key"])),
			ItemDatabase.display_name(&"fish"),
			mini(have_fish, need_fish),
			need_fish,
			rod_tag,
			int(order["gold"]),
			int(order["exp"]),
		]
		var rod_lore_note: String = "Pesanan Serikat wajib hasil pancingan joran segar (ikan beli di lapak tidak dihitung)." if need_rod_catch else ""
		_add_card_row(o_title, o_desc, {
			"highlight": o_can,
			"note": rod_lore_note,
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


## Ringkas teks lore panjang menjadi kalimat pertamanya agar kartu 480×270 tetap padat.
static func lore_brief(text: String, full: bool = false) -> String:
	var t: String = text.strip_edges()
	if full or t.is_empty():
		return t
	var cut: int = t.find(". ")
	if cut < 0:
		return t
	return t.substr(0, cut + 1)


## Gabungkan baris catatan yang tidak kosong dengan pemisah baris.
static func join_notes(parts: Array[String]) -> String:
	var kept: PackedStringArray = PackedStringArray()
	for p: String in parts:
		var s: String = p.strip_edges()
		if not s.is_empty():
			kept.append(s)
	return "\n".join(kept)


func _add_card_row(title: String, desc: String, opts: Dictionary = {}) -> PanelContainer:
	var card: GrimoireCard = GrimoireCard.new()
	var is_hi: bool = bool(opts.get("highlight", false))
	card.ink_seed = absi(title.hash()) % 997 + list_box.get_child_count() * 13
	card.highlighted = is_hi
	card.set_card_padding(10.0, 7.0)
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
		var disp_ic: float = clampf(raw_ic, 16.0, 24.0)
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
		lbl_d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if opts.has("desc_color"):
			lbl_d.add_theme_color_override("font_color", opts["desc_color"] as Color)
		col.add_child(lbl_d)

	var note_txt: String = str(opts.get("note", ""))
	if not note_txt.is_empty():
		var lbl_n: Label = Label.new()
		lbl_n.name = "LoreNote"
		lbl_n.text = note_txt
		lbl_n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl_n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_n.add_theme_color_override("font_color", opts.get("note_color", COL_LORE) as Color)
		col.add_child(lbl_n)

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
				btn.focus_mode = Control.FOCUS_NONE if btn.disabled else Control.FOCUS_ALL
				btn.custom_minimum_size = Vector2(74.0, 19.0)
				btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				_apply_integer_button_padding(btn, 14.0, 3.0, 5.0, 4.0)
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
	if is_visible_in_tree():
		var target_qf: Button = list_box.find_child("Filter_" + String(f), true, false) as Button
		if target_qf != null and target_qf.is_visible_in_tree() and not target_qf.disabled:
			target_qf.grab_focus()


func _add_section_header(title: String) -> void:
	var wrap: VBoxContainer = VBoxContainer.new()
	wrap.name = "SectionHeader"
	wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wrap.add_theme_constant_override(&"separation", 1)

	if list_box.get_child_count() > 0:
		var top_gap: Control = Control.new()
		top_gap.custom_minimum_size = Vector2(0.0, 2.0)
		top_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wrap.add_child(top_gap)

	var h: Label = Label.new()
	h.text = title
	h.theme_type_variation = &"TitleLabel"
	h.add_theme_font_size_override(&"font_size", 9)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wrap.add_child(h)

	var div_row: HBoxContainer = HBoxContainer.new()
	div_row.name = "FiligreeDividerRow"
	div_row.custom_minimum_size = Vector2(0.0, 7.0)
	div_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	div_row.add_theme_constant_override(&"separation", 2)
	div_row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var wing_l: ColorRect = ColorRect.new()
	wing_l.custom_minimum_size = Vector2(12.0, 1.0)
	wing_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wing_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wing_l.color = COL_DIVIDER_WING
	wing_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	div_row.add_child(wing_l)

	var filigree: TextureRect = TextureRect.new()
	filigree.name = "FiligreeDivider"
	filigree.texture = DIVIDER_TEX
	filigree.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	filigree.custom_minimum_size = Vector2(48.0, 7.0)
	filigree.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	filigree.mouse_filter = Control.MOUSE_FILTER_IGNORE
	div_row.add_child(filigree)

	var wing_r: ColorRect = ColorRect.new()
	wing_r.custom_minimum_size = Vector2(12.0, 1.0)
	wing_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wing_r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wing_r.color = COL_DIVIDER_WING
	wing_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	div_row.add_child(wing_r)

	wrap.add_child(div_row)
	list_box.add_child(wrap)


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
		fbtn.custom_minimum_size = Vector2(0.0, 18.0)
		fbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fbtn.focus_mode = Control.FOCUS_ALL
		if _quest_filter == fid:
			fbtn.theme_type_variation = &""
			_apply_active_filter_button_style(fbtn, 8.0, 3.0, 5.0, 4.0)
		else:
			fbtn.theme_type_variation = &""
			_apply_quiet_filter_button_style(fbtn, 8.0, 3.0, 5.0, 4.0)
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

	# Kaitan opsional standby-safe Quest Weaver & Jejak Keputusan Hexa-Quest (0 node ekstra saat baseline 0-flag).
	if _quest_filter == &"all" or _quest_filter == &"non_boss" or _quest_filter == &"mystery":
		_append_quest_weaver_section()
		_append_hexa_branch_decisions_section(gs)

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
	var giver_portrait: Texture2D = npc_portrait(giver_key) if not giver_key.is_empty() else null
	var q_icon: Texture2D = giver_portrait if giver_portrait != null else SCROLL_ICON_TEX
	_add_card_row(tr(String(q["name_key"])), desc_txt, {
		"note": QuestDatabase.lore_note_for(qid),
		"highlight": is_ready,
		"icon": q_icon,
		"icon_box_size": Vector2(28, 28) if giver_portrait != null else Vector2(22, 22),
		"icon_size": 22 if giver_portrait != null else 18,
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


## Menampilkan entri misi bercabang Quest Weaver pada tab Misi saat LuminaQuestBridge aktif.
## Menggunakan kartu standar _add_card_row agar layout 480x270 tetap identik dan bebas tumpang tindih.
func _append_quest_weaver_section() -> void:
	if LuminaQuestBridge.ref == null or not LuminaQuestBridge.ref.is_available():
		return
	var entries: Array[Dictionary] = LuminaQuestBridge.ref.get_journal_entries()
	if entries.is_empty():
		return
	var done_count: int = 0
	for e: Dictionary in entries:
		if int(e.get("status", 0)) == QWEnums.QuestState.COMPLETED:
			done_count += 1
	_add_section_header("Misi Bercabang (%d/%d)" % [done_count, entries.size()])
	for entry: Dictionary in entries:
		var title_txt: String = str(entry.get("title", String(entry.get("id", &""))))
		var desc_txt: String = str(entry.get("description", "")).strip_edges()
		var st: int = int(entry.get("status", QWEnums.QuestState.AVAILABLE))
		var is_main: bool = bool(entry.get("is_main", false))
		var is_active: bool = st == QWEnums.QuestState.ACTIVE
		var is_done: bool = st == QWEnums.QuestState.COMPLETED
		var is_failed: bool = st == QWEnums.QuestState.FAILED

		var obj_lines: PackedStringArray = PackedStringArray()
		var objs_raw: Variant = entry.get("objectives", [])
		if objs_raw is Array:
			for raw_o: Variant in objs_raw as Array:
				if raw_o is Dictionary:
					var od: Dictionary = raw_o as Dictionary
					var odesc: String = str(od.get("description", "")).strip_edges()
					if not odesc.is_empty():
						var prefix: String = "(Opsional) " if bool(od.get("optional", false)) else "- "
						obj_lines.append("%s%s" % [prefix, odesc])
		if not obj_lines.is_empty():
			var joined_objs: String = "\n".join(obj_lines)
			desc_txt = ("%s\n%s" % [desc_txt, joined_objs]) if not desc_txt.is_empty() else joined_objs

		var note_txt: String = ""
		var logs_raw: Variant = entry.get("log_entries", [])
		if logs_raw is Array and not (logs_raw as Array).is_empty():
			note_txt = str((logs_raw as Array)[(logs_raw as Array).size() - 1]).strip_edges()

		var tag_pill: String = tr("ui_quest_status_available")
		var tag_tone: StringName = &"lavender"
		var t_col: Color = COL_INK
		if is_done:
			tag_pill = tr("ui_quest_status_claimed")
			tag_tone = &"sage"
			t_col = COL_MUTED
		elif is_failed:
			tag_pill = "Gagal"
			tag_tone = &"mist"
			t_col = COL_MUTED
		elif is_active:
			tag_pill = tr("ui_quest_status_active")
			tag_tone = &"gold"
			t_col = COL_GOLD_INK

		var foot_txt: String = "Benang Merah · %d langkah aktif" % obj_lines.size() if is_active else ("Selesai · Pilihan tercatat" if is_done else "Misi Bercabang")
		_add_card_row(title_txt, desc_txt, {
			"note": note_txt,
			"highlight": is_active,
			"icon": BOOK_ICON_TEX if is_main else SCROLL_ICON_TEX,
			"icon_box_size": Vector2(22, 22),
			"icon_size": 18,
			"title_color": t_col,
			"meta_right": "Utama" if is_main else "Cabang",
			"meta_color": Color(0.345, 0.302, 0.431, 1.0),
			"desc_color": COL_MUTED if (is_done or is_failed) else COL_INK,
			"footer_left": foot_txt,
			"footer_color": COL_MUTED,
			"tag_text": tag_pill,
			"tag_tone": tag_tone,
			"card_modulate": Color(1.0, 1.0, 1.0, 0.80) if (is_done or is_failed) else Color.WHITE,
		})


const HEXA_BRANCH_DECISIONS: Array[Dictionary] = [
	{
		"flag": "bm1_pajak_ditinjau_istana",
		"quest_title": "Karung Tak Bernomor",
		"choice_label": "Audit Pajak Istana",
		"summary": "Timbangan gandum Desa Pertanian diaudit resmi oleh Istana; perkakas desa lancar namun antrean pangan Kota Bawah mengetat.",
		"tag": "BM1 · Opsi A",
		"tone": &"gold",
		"is_main": true,
	},
	{
		"flag": "bm1_kuota_kompromi_aktif",
		"quest_title": "Karung Tak Bernomor",
		"choice_label": "Kuota Kompromi Dewan & Serikat",
		"summary": "Pasokan tepung Pasar Raya dan Distrik Permukiman kembali stabil lewat kuota bergilir tanpa bentrok terbuka.",
		"tag": "BM1 · Opsi B",
		"tone": &"sage",
		"is_main": true,
	},
	{
		"flag": "bm1_jalur_pangan_terbuka",
		"quest_title": "Karung Tak Bernomor",
		"choice_label": "Jalur Pangan Langsung Kota Bawah",
		"summary": "Gandum Bu Prapti mengalir langsung ke Dapur Umum Guru Lestari dan Kang Jati, sementara stok pasar atas menipis.",
		"tag": "BM1 · Opsi C",
		"tone": &"lavender",
		"is_main": true,
	},
	{
		"flag": "bm2_kontrak_galih_aktif",
		"quest_title": "Tapal di Jalan Sunyi",
		"choice_label": "Kontrak Terbatas Galih & Mahesa",
		"summary": "Garam awet dan perkakas mengalir ke Desa Lumina serta Desa Ternak, tetapi pengumpul liar mulai mengintai tepi hutan.",
		"tag": "BM2 · Opsi A",
		"tone": &"gold",
		"is_main": true,
	},
	{
		"flag": "bm2_jalur_tikus_disegel",
		"quest_title": "Tapal di Jalan Sunyi",
		"choice_label": "Segel Jalan Tikus Timur",
		"summary": "Kapten Bratasena menutup rute selundupan timur dan Jalan Raya Lama tenang, namun Desa Ternak menanggung audit ketat.",
		"tag": "BM2 · Opsi B",
		"tone": &"sage",
		"is_main": true,
	},
	{
		"flag": "bm2_peti_bertanda_dilacak",
		"quest_title": "Tapal di Jalan Sunyi",
		"choice_label": "Lacak Peti Bertanda ke Ibu Kota",
		"summary": "Jejak peti kristal bertanda melonggarkan pungutan Serikat di Pasar Raya dan membuka bukti neraca ke ruang perbendaharaan.",
		"tag": "BM2 · Opsi C",
		"tone": &"lavender",
		"is_main": true,
	},
	{
		"flag": "bm3_ekologi_pulih_keras",
		"quest_title": "Akar yang Terlalu Cepat Dipetik",
		"choice_label": "Sita Keras & Lindungi Segel Lokal",
		"summary": "Lereng lumut lumen Nimas dan Teluk Desa Pesisir pulih cepat, sementara kiriman botol kaca serta kayu dari timur tertahan.",
		"tag": "BM3 · Opsi A",
		"tone": &"sage",
		"is_main": true,
	},
	{
		"flag": "bm3_manifes_timur_terbuka",
		"quest_title": "Akar yang Terlalu Cepat Dipetik",
		"choice_label": "Petik Bergilir & Manifes Timur",
		"summary": "Kayu perahu dan catatan sepuluh tahun Benua Timur dari Duta Soraya tiba di Akademi, meski lereng rempah pulih lebih lambat.",
		"tag": "BM3 · Opsi B",
		"tone": &"gold",
		"is_main": true,
	},
	{
		"flag": "bm_nota_widya_diam",
		"quest_title": "Nota di Balik Cap Kuningan",
		"choice_label": "Kembalikan Diam-Diam ke Widya",
		"summary": "Gaji penjaga gerbang dan subsidi gandum Pasar Raya cair tenang, tetapi satu kiriman besar kristal lolos tanpa bongkar.",
		"tag": "Kota · Opsi A",
		"tone": &"gold",
		"is_main": false,
	},
	{
		"flag": "bm_nota_bratasena_buka",
		"quest_title": "Nota di Balik Cap Kuningan",
		"choice_label": "Bongkar Klausul Bersama Bratasena",
		"summary": "Peti kristal gelap disita di Gerbang Kota, namun Serikat membekukan pinjaman darurat sehingga harga gandum kota sempat naik.",
		"tag": "Kota · Opsi B",
		"tone": &"coral",
		"is_main": false,
	},
	{
		"flag": "bm_buku_publikasi_terbuka",
		"quest_title": "Buku Data Tandingan",
		"choice_label": "Publikasi Terbuka Kinanti & Cakra",
		"summary": "Data paku segel dan catatan Benua Timur dibuka luas bagi warga dan Akademi, disertai gejolak kepanikan pasar sementara.",
		"tag": "Akademi · Opsi A",
		"tone": &"lavender",
		"is_main": false,
	},
	{
		"flag": "bm_buku_protokol_terkendali",
		"quest_title": "Buku Data Tandingan",
		"choice_label": "Protokol Terkendali Seno & Nirmala",
		"summary": "Pasar tetap tertib dan riset gabungan Akademi serta Duta Soraya berjalan senyap, meski warga Kota Bawah belum diberi kabar.",
		"tag": "Akademi · Opsi B",
		"tone": &"sage",
		"is_main": false,
	},
	{
		"flag": "bm_sendaru_reformasi_cakra",
		"quest_title": "Beban Gerbang Sendaru",
		"choice_label": "Reformasi Wajib Militer Cakra",
		"summary": "Surat tarik paksa desa dicabut dan anggaran garnisun dibuka transparan, sementara barak perbatasan menipis selama masa peralihan.",
		"tag": "Istana · Opsi A",
		"tone": &"sage",
		"is_main": false,
	},
	{
		"flag": "bm_sendaru_pasokan_gandewa",
		"quest_title": "Beban Gerbang Sendaru",
		"choice_label": "Pasokan Cepat Panglima Gandewa",
		"summary": "Benteng Sendaru dan barisan Garda Surya terisi penuh baja serta ransum, namun beban cukai dan pasokan desa tetap berat.",
		"tag": "Istana · Opsi B",
		"tone": &"coral",
		"is_main": false,
	},
	{
		"flag": "bm_balai_mandiri_koperasi",
		"quest_title": "Sumpah Balai Tapak Senja",
		"choice_label": "Koperasi Mandiri Balai",
		"summary": "Pemburu menjual kulit buruan langsung ke desa dan kafilah, tetapi dana perawatan senjata menipis dan paku langka di Gerbang Kota.",
		"tag": "Balai · Opsi A",
		"tone": &"sage",
		"is_main": false,
	},
	{
		"flag": "bm_balai_piagam_garnisun",
		"quest_title": "Sumpah Balai Tapak Senja",
		"choice_label": "Piagam Garnisun",
		"summary": "Baja dan paku Garnisun mengalir ke Balai dan gaji pemburu lancar, tetapi buruan desa lebih jarang karena pos perbatasan didahulukan.",
		"tag": "Balai · Opsi B",
		"tone": &"gold",
		"is_main": false,
	},
	{
		"flag": "bm_kuil_rawat_warga",
		"quest_title": "Lentera Kuil di Atas Retakan",
		"choice_label": "Perawatan Terbuka Warga",
		"summary": "Panduan perawatan lentera dan segel dibagi ke perajin lima desa bersama Pendeta Elian dan Pertapa Sura; desa kian mandiri, tetapi serpihan luar lebih sulit diawasi dari pengumpul liar.",
		"tag": "Kuil · Opsi A",
		"tone": &"sage",
		"is_main": false,
	},
	{
		"flag": "bm_kuil_jaga_katedral",
		"quest_title": "Lentera Kuil di Atas Retakan",
		"choice_label": "Penjagaan Terpusat Katedral",
		"summary": "Stok serpihan dan pemeliharaan lentera dipusatkan di Katedral Lumina dan Akademi bersama Uskup Vaelen dan Rektor Seno; lentera kota stabil, namun desa luar bergantung pada kuota kiriman.",
		"tag": "Katedral · Opsi B",
		"tone": &"gold",
		"is_main": false,
	},
]

const PILLAR_BOND_META: Array[Dictionary] = [
	{"id": &"npc_prapti", "name": "Bu Prapti", "role": "Kepala Lumbung Barat", "home": "Desa Pertanian"},
	{"id": &"npc_galih", "name": "Galih", "role": "Perantara Pemuda Desa", "home": "Desa Lumina"},
	{"id": &"npc_nimas", "name": "Nimas", "role": "Perawat Kebun Lumut", "home": "Desa Rempah"},
	{"id": &"npc_mahesa", "name": "Juragan Mahesa", "role": "Kepala Kandang & Kafilah", "home": "Desa Ternak"},
	{"id": &"npc_pandu", "name": "Nahkoda Pandu", "role": "Kepala Dermaga Teluk", "home": "Desa Pesisir"},
	{"id": &"npc_dewan_widya", "name": "Wakil Dewan Widya", "role": "Wakil Ketua Dewan Kota", "home": "Distrik Permukiman"},
	{"id": &"npc_prawira", "name": "Saudagar Prawira", "role": "Kepala Cabang Serikat Dagang", "home": "Pasar Raya"},
	{"id": &"npc_seno", "name": "Rektor Seno", "role": "Kepala Akademi Cahaya", "home": "Distrik Akademi"},
	{"id": &"npc_jati", "name": "Kang Jati", "role": "Tabib Lorong & Ketua Paguyuban", "home": "Kota Bawah"},
	{"id": &"npc_kinanti", "name": "Kinanti", "role": "Asisten Peneliti Arsip", "home": "Distrik Akademi"},
	{"id": &"npc_bratasena", "name": "Kapten Bratasena", "role": "Komandan Gerbang Kota", "home": "Gerbang Seribu Lentera"},
	{"id": &"npc_wali_nirmala", "name": "Ratu Wali Nirmala", "role": "Wali Takhta Kerajaan", "home": "Ibu Kota"},
	{"id": &"npc_panglima_gandewa", "name": "Panglima Agung Gandewa", "role": "Panglima Angkatan Bersenjata", "home": "Ibu Kota"},
	{"id": &"npc_bendahara_dananjaya", "name": "Bendahara Utama Dananjaya", "role": "Penasihat Kas Istana", "home": "Ibu Kota"},
	{"id": &"npc_pangeran_cakra", "name": "Pangeran Cakra", "role": "Pewaris Muda Lapangan", "home": "Ibu Kota"},
	{"id": &"npc_duta_soraya", "name": "Duta Soraya", "role": "Utusan Dagang Benua Timur", "home": "Ibu Kota"},
	{"id": &"npc_ksatria_wira", "name": "Ksatria Wira", "role": "Pengawal Utama Garda Surya", "home": "Ibu Kota"},
	{"id": &"npc_ketua_baskara", "name": "Ketua Baskara", "role": "Ketua Balai Pemburu Tapak Senja", "home": "Gerbang Seribu Lentera"},
	{"id": &"npc_pemburu_dirga", "name": "Pemburu Dirga", "role": "Pemburu Senior Balai", "home": "Gerbang Seribu Lentera"},
	{"id": &"npc_juru_tantri", "name": "Juru Kontrak Tantri", "role": "Juru Kontrak Balai Pemburu", "home": "Gerbang Seribu Lentera"},
	{"id": &"npc_perakit_lingga", "name": "Perakit Lingga", "role": "Perakit Senjata Balai Pemburu", "home": "Gerbang Seribu Lentera"},
	{"id": &"npc_uskup_vaelen", "name": "Uskup Vaelen", "role": "Uskup Katedral Lumina", "home": "Distrik Permukiman"},
]


static func active_hexa_decisions(gs: GameStateStore) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if gs == null:
		return out
	for item: Dictionary in HEXA_BRANCH_DECISIONS:
		var flag_key: String = str(item.get("flag", ""))
		if not flag_key.is_empty() and bool(gs.flags.get(flag_key, false)):
			out.append(item)
	return out


static func active_pillar_stances(gs: GameStateStore) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if gs == null:
		return out
	var seen_keys: Dictionary = {}
	for meta: Dictionary in PILLAR_BOND_META:
		var nid: StringName = meta["id"] as StringName
		var fkey: String = "qw_bond_%s" % String(nid)
		if not gs.flags.has(fkey):
			continue
		var val: int = clampi(int(gs.flags.get(fkey, 0)), -100, 100)
		if val == 0:
			continue
		seen_keys[fkey] = true
		out.append({
			"id": nid,
			"name": str(meta["name"]),
			"role": str(meta["role"]),
			"home": str(meta["home"]),
			"value": val,
		})
	var extra_keys: Array[String] = []
	for raw_k: Variant in gs.flags.keys():
		var ks: String = str(raw_k)
		if ks.begins_with("qw_bond_") and not seen_keys.has(ks):
			extra_keys.append(ks)
	extra_keys.sort()
	for ek: String in extra_keys:
		var eval: int = clampi(int(gs.flags.get(ek, 0)), -100, 100)
		if eval == 0:
			continue
		var raw_id: String = ek.substr("qw_bond_".length())
		out.append({
			"id": StringName(raw_id),
			"name": raw_id.replace("npc_", "").replace("_", " ").capitalize(),
			"role": "Tokoh Benua Lumina",
			"home": "Benua Lumina",
			"value": eval,
		})
	return out


## Menampilkan jejak keputusan cabang 16/16 Hepta-Quest pada tab Misi (0 node ekstra saat baseline 0-flag).
func _append_hexa_branch_decisions_section(gs: GameStateStore) -> void:
	var rows: Array[Dictionary] = active_hexa_decisions(gs)
	if rows.is_empty():
		return
	_add_section_header("Jejak Keputusan Benua (%d)" % rows.size())
	for row: Dictionary in rows:
		var is_main: bool = bool(row.get("is_main", false))
		var title_s: String = "%s: %s" % [str(row.get("quest_title", "")), str(row.get("choice_label", ""))]
		var desc_s: String = str(row.get("summary", ""))
		_add_card_row(title_s, desc_s, {
			"highlight": is_main,
			"icon": BOOK_ICON_TEX if is_main else SCROLL_ICON_TEX,
			"icon_box_size": Vector2(22, 22),
			"icon_size": 16,
			"title_color": COL_GOLD_INK if is_main else COL_INK,
			"meta_right": "Utama" if is_main else "Cabang",
			"meta_color": Color(0.345, 0.302, 0.431, 1.0),
			"tag_text": str(row.get("tag", "Pilihan")),
			"tag_tone": row.get("tone", &"gold") as StringName,
		})


## Menampilkan seksi ringkas "Sikap Tokoh Pilar" di tab Ikatan saat ada nilai non-nol di gs.flags["qw_bond_*"].
## Aman di layar 480x270 (di dalam ScrollContainer) dan 0 node ekstra saat baseline 0-flag/0-bond.
func _build_pillar_stance_section(gs: GameStateStore) -> void:
	var rows: Array[Dictionary] = active_pillar_stances(gs)
	if rows.is_empty():
		return
	_add_section_header("Sikap Tokoh Pilar (%d)" % rows.size())
	for row: Dictionary in rows:
		var val: int = int(row.get("value", 0))
		var is_pos: bool = val > 0
		var stance_lbl: String = "Terbuka"
		var stance_tone: StringName = &"gold"
		if val >= 15:
			stance_lbl = "Mendukung"
			stance_tone = &"sage"
		elif val <= -15:
			stance_lbl = "Tegang"
			stance_tone = &"coral"
		elif val < 0:
			stance_lbl = "Waspada"
			stance_tone = &"coral"
		var meta_txt: String = "%+d" % val
		var desc_txt: String = "%s · %s" % [str(row.get("role", "")), str(row.get("home", ""))]
		var ratio: float = clampf(float(val + 100) / 200.0, 0.0, 1.0)
		var pillar_portrait: Texture2D = npc_portrait(str(row.get("id", "")))
		if pillar_portrait == null:
			pillar_portrait = npc_portrait(str(row.get("name", "")))
		_add_card_row(str(row.get("name", "")), desc_txt, {
			"highlight": val >= 15,
			"icon": pillar_portrait if pillar_portrait != null else (BOOK_ICON_TEX if is_pos else SCROLL_ICON_TEX),
			"icon_box_size": Vector2(28, 28) if pillar_portrait != null else Vector2(22, 22),
			"icon_size": 22 if pillar_portrait != null else 16,
			"title_color": COL_GAIN if is_pos else COL_LOSS,
			"meta_right": meta_txt,
			"meta_color": COL_GAIN if is_pos else COL_LOSS,
			"progress": ratio,
			"progress_color": "green" if val >= 15 else ("gold" if is_pos else "rose"),
			"progress_label": "Kepercayaan %+d" % val,
			"tag_text": stance_lbl,
			"tag_tone": stance_tone,
		})
