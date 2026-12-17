class_name GalleryController
extends Node2D
## Pengendali Loteng & Rak Koleksi Rumah Arka (R-04 + T-28):
## Merender 17 slot pajangan koleksi (6 Piala Bos, 6 Curio & Ikan Pancing, 5 Prasasti Kuno)
## serta Sudut Pajangan Persenjataan & Zirah di lantai selatan (12 senjata + 10 zirah, termasuk Trilogi 3 Kelas, + bintang tempa +1..+3).

const TROPHY_TEX: Texture2D = preload("res://assets/art/interior/collection_trophies.png")
const ARMORY_STANDS_TEX: Texture2D = preload("res://assets/art/interior/armory_display_stands.png")
const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")

const WEAPON_ICONS: Dictionary = {
	&"starter_sword": preload("res://assets/art/ui/ic_wpn_starter_sword.png"),
	&"iron_sword": preload("res://assets/art/ui/ic_wpn_iron_sword.png"),
	&"iron_spear": preload("res://assets/art/ui/ic_wpn_iron_spear.png"),
	&"steel_sword": preload("res://assets/art/ui/ic_wpn_steel_sword.png"),
	&"battle_axe": preload("res://assets/art/ui/ic_wpn_battle_axe.png"),
	&"iron_hammer": preload("res://assets/art/ui/ic_wpn_iron_hammer.png"),
	&"crystal_sword": preload("res://assets/art/ui/ic_wpn_crystal_sword.png"),
}

const WEAPON_ICON_PATHS: Dictionary = {
	&"knight_greatsword": "res://assets/art/ui/ic_wpn_knight_greatsword.png",
	&"royal_greatsword": "res://assets/art/ui/ic_wpn_royal_greatsword.png",
	&"hunter_bow": "res://assets/art/ui/ic_wpn_hunter_bow.png",
	&"wind_longbow": "res://assets/art/ui/ic_wpn_wind_longbow.png",
	&"academy_staff": "res://assets/art/ui/ic_wpn_academy_staff.png",
	&"archmage_staff": "res://assets/art/ui/ic_wpn_archmage_staff.png",
}

const ARMOR_ICONS: Dictionary = {
	&"cloth_tunic": preload("res://assets/art/ui/ic_arm_cloth_tunic.png"),
	&"leather_vest": preload("res://assets/art/ui/ic_arm_leather_vest.png"),
	&"iron_chainmail": preload("res://assets/art/ui/ic_arm_iron_chainmail.png"),
	&"stone_armor": preload("res://assets/art/ui/ic_arm_stone_armor.png"),
}

const ARMOR_ICON_PATHS: Dictionary = {
	&"knight_plate_armor": "res://assets/art/ui/ic_arm_knight_plate_armor.png",
	&"royal_guard_armor": "res://assets/art/ui/ic_arm_royal_guard_armor.png",
	&"ranger_archer_armor": "res://assets/art/ui/ic_arm_ranger_archer_armor.png",
	&"shadow_archer_armor": "res://assets/art/ui/ic_arm_shadow_archer_armor.png",
	&"academy_mage_robe": "res://assets/art/ui/ic_arm_academy_mage_robe.png",
	&"archmage_lumina_robe": "res://assets/art/ui/ic_arm_archmage_lumina_robe.png",
}

const POS_WEAPON_RACK: Vector2 = Vector2(76.0, 144.0)
const POS_ARMOR_RACK: Vector2 = Vector2(164.0, 144.0)
const REGION_WEAPON_STAND: Rect2 = Rect2(0.0, 0.0, 52.0, 36.0)
const REGION_ARMOR_STAND: Rect2 = Rect2(52.0, 0.0, 52.0, 36.0)
const REDRAW_STEP: float = 0.066

## Kelompok Trilogi 3 Kelas (Ksatria, Pemanah, Penyihir Agung) untuk ringkasan galeri persenjataan.
const TRILOGY_KNIGHT_WEAPONS: Array[StringName] = [&"knight_greatsword", &"royal_greatsword"]
const TRILOGY_ARCHER_WEAPONS: Array[StringName] = [&"hunter_bow", &"wind_longbow"]
const TRILOGY_MAGE_WEAPONS: Array[StringName] = [&"academy_staff", &"archmage_staff"]
const TRILOGY_KNIGHT_ARMORS: Array[StringName] = [&"knight_plate_armor", &"royal_guard_armor"]
const TRILOGY_ARCHER_ARMORS: Array[StringName] = [&"ranger_archer_armor", &"shadow_archer_armor"]
const TRILOGY_MAGE_ARMORS: Array[StringName] = [&"academy_mage_robe", &"archmage_lumina_robe"]

## Cadangan nama & deskripsi kanonik untuk piala bos dan label galeri (bebas en-dash & kanon lama).
const GALLERY_FALLBACK_TEXT: Dictionary = {
	"col_boss_squeen_name": "Tudung Spora Ratu Jamur",
	"col_boss_squeen_desc": "Tudung spora ungu mengeras dari Ratu Jamur di kedalaman Hutan Dalam (+2 Maks HP).",
	"col_boss_squeen_hint": "Kalahkan Ratu Jamur di kedalaman Hutan Dalam.",
	"col_boss_slaver_name": "Helm Kapten Bandit",
	"col_boss_slaver_desc": "Ketopong baja berjambul merah milik Kapten Bandit penjarah di markas Hutan Dalam (+2 Maks HP).",
	"col_boss_slaver_hint": "Kalahkan Kapten Bandit di markas Hutan Dalam atau Gelanggang.",
	"col_boss_golemk_name": "Inti Batu Golem Purba",
	"col_boss_golemk_desc": "Bongkahan inti batu berurat mineral dari Golem Purba penjaga tambang tua Ordo di Gua Batu (+2 Maks HP).",
	"col_boss_golemk_hint": "Redam Golem Purba di kedalaman Gua Batu.",
	"col_boss_samurai_name": "Kabuto Bulan Sabit",
	"col_boss_samurai_desc": "Ketopong pendekar kelana penjaga angin sabana Padang Angin sebagai tanda duel terhormat (+2 Maks HP).",
	"col_boss_samurai_hint": "Tandingi pendekar kelana di Padang Angin.",
	"col_boss_witch_name": "Topi Penyihir Rawa",
	"col_boss_witch_desc": "Topi runcing berhias permata giok milik Morgath, mantan murid Akademi Cahaya di Rawa Senja (+2 Maks HP).",
	"col_boss_witch_hint": "Hentikan Morgath di Rawa Senja.",
	"col_boss_kryos_name": "Tanduk Kristal Kryos",
	"col_boss_kryos_desc": "Pecahan tanduk es safir milik Naga Es Kryos dari Puncak Beku (+2 Maks HP).",
	"col_boss_kryos_hint": "Tenangkan Naga Es Kryos di Puncak Beku.",
	"ui_gallery_empty_slot": "Pedestal Kosong",
	"ui_gallery_status_unlocked": "Terpajang",
	"ui_gallery_status_locked": "Kosong",
	"ui_gallery_hint_fmt": "Belum terpajang. Petunjuk: %s",
	"ui_gallery_next_hint_fmt": "Petunjuk koleksi berikutnya: %s",
	"ui_gallery_case_empty": "Belum ada koleksi yang terkumpul pada lemari ini.",
	"ui_gallery_angler_title": "Lemari Curio & Pemancing",
	"ui_gallery_relic_title": "Rak Prasasti Kuno Lumina",
	"ui_gallery_curator_title": "Buku Kurator Loteng",
	"ui_gallery_summary_counts": "Total Koleksi: %d/%d · Piala Bos %d/%d · Curio & Ikan %d/%d · Prasasti Kuno %d/%d.",
	"ui_gallery_summary_bonuses": "Restu Pasif Aktif: %s.",
	"ui_gallery_bonus_none": "Belum ada (kumpulkan piala, curio pancing, atau prasasti untuk mengaktifkan restu)",
}

static var _icon_cache: Dictionary = {}

var _time: float = 0.0
var _redraw_accum: float = 0.0
var _high_quality: bool = true
var _float_sprites: Array[Dictionary] = []
var _unlocked_positions: Array[Vector2] = []
var _forge_star_markers: Array[Dictionary] = []


func _ready() -> void:
	name = "GalleryController"
	y_sort_enabled = false
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if EventsBus.ref != null:
		if not EventsBus.ref.homestead_changed.is_connected(_rebuild_gallery):
			EventsBus.ref.homestead_changed.connect(_rebuild_gallery)
		if not EventsBus.ref.inventory_changed.is_connected(_rebuild_gallery):
			EventsBus.ref.inventory_changed.connect(_rebuild_gallery)
		if not EventsBus.ref.player_stats_changed.is_connected(_rebuild_gallery):
			EventsBus.ref.player_stats_changed.connect(_rebuild_gallery)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_rebuild_gallery()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.homestead_changed.is_connected(_rebuild_gallery):
			EventsBus.ref.homestead_changed.disconnect(_rebuild_gallery)
		if EventsBus.ref.inventory_changed.is_connected(_rebuild_gallery):
			EventsBus.ref.inventory_changed.disconnect(_rebuild_gallery)
		if EventsBus.ref.player_stats_changed.is_connected(_rebuild_gallery):
			EventsBus.ref.player_stats_changed.disconnect(_rebuild_gallery)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func refresh_displays() -> void:
	_rebuild_gallery()


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	if not _high_quality:
		for item: Dictionary in _float_sprites:
			var sp_v: Variant = item["node"]
			if sp_v != null and is_instance_valid(sp_v):
				var sp: Sprite2D = sp_v as Sprite2D
				if sp != null:
					sp.position.y = float(item["base_y"])
	set_process(not _unlocked_positions.is_empty() and _high_quality)
	queue_redraw()


func _update_process_state() -> void:
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	set_process(not _unlocked_positions.is_empty() and _high_quality)


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_time = fmod(_time + delta, TAU * 100.0)
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	for item: Dictionary in _float_sprites:
		var sp_v: Variant = item["node"]
		if sp_v != null and is_instance_valid(sp_v):
			var sp: Sprite2D = sp_v as Sprite2D
			if sp != null:
				var base_y: float = float(item["base_y"])
				var ph: float = float(item["phase"])
				sp.position.y = base_y + roundf(sin(_time * 2.4 + ph) * 1.0)
	if not _unlocked_positions.is_empty():
		queue_redraw()


func _draw() -> void:
	# Kilau lembut 1-px pada pajangan koleksi yang sudah terbuka
	if _high_quality:
		for i: int in _unlocked_positions.size():
			var p: Vector2 = _unlocked_positions[i]
			var ph: float = float(i) * 1.37
			var pulse: float = sin(_time * 2.8 + ph)
			if pulse > 0.55:
				var sx: float = roundf(p.x + cos(ph * 2.1) * 5.0)
				var sy: float = roundf(p.y - 5.0 + sin(ph * 1.7) * 2.0)
				var a: float = (pulse - 0.55) / 0.45 * 0.85
				draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(1.0, 0.96, 0.72, a))

	# Bintang emas 1-px penanda tingkat tempa (+1..+3) & titik indikator gear aktif
	for fm: Dictionary in _forge_star_markers:
		var fp: Vector2 = fm["pos"] as Vector2
		var lv: int = int(fm["lv"])
		var eq: bool = bool(fm["equipped"])
		var star_y_off: float = float(fm.get("star_y_off", 5.0))
		if eq:
			draw_rect(Rect2(roundf(fp.x - 1.0), roundf(fp.y - 7.0), 2.0, 1.0), Color(0.68, 0.96, 1.0, 0.95))
		if lv > 0:
			var start_x: float = fp.x - float(lv - 1) * 1.5
			for s_i: int in lv:
				var sx2: float = roundf(start_x + float(s_i) * 3.0)
				var sy2: float = roundf(fp.y + star_y_off)
				draw_rect(Rect2(sx2, sy2 + 1.0, 2.0, 1.0), Color(0.24, 0.14, 0.10, 0.85))
				draw_rect(Rect2(sx2, sy2, 2.0, 1.0), Color(1.0, 0.90, 0.38, 1.0))


func _rebuild_gallery() -> void:
	_float_sprites.clear()
	_unlocked_positions.clear()
	_forge_star_markers.clear()
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()

	var gs: GameStateStore = GameStateStore.ref
	var idx: int = 0
	for entry: Dictionary in CollectionDatabase.ENTRIES:
		var eid: StringName = entry["id"] as StringName
		var cat: StringName = entry["category"] as StringName
		var col: int = int(entry["sheet_col"])
		var row: int = int(entry["sheet_row"])
		var pos: Vector2 = entry["slot_pos"] as Vector2
		var unlocked: bool = CollectionDatabase.is_unlocked(gs, entry)

		var at: AtlasTexture = AtlasTexture.new()
		at.atlas = TROPHY_TEX
		at.region = Rect2(float(col) * 16.0, float(row) * 16.0, 16.0, 16.0)

		var sp: Sprite2D = Sprite2D.new()
		sp.name = "Slot_%s" % String(eid)
		sp.texture = at
		sp.position = pos
		sp.z_index = 2
		if unlocked:
			sp.modulate = Color.WHITE
			_unlocked_positions.append(pos)
			if cat == &"boss" or cat == &"relic" or eid == &"angler_arowana":
				var mat: ShaderMaterial = ShaderMaterial.new()
				mat.shader = SHIMMER_SHADER
				mat.set_shader_parameter(&"shine_color", _shimmer_color_for(cat, eid))
				mat.set_shader_parameter(&"shine_strength", 0.55 if cat == &"boss" else 0.45)
				mat.set_shader_parameter(&"cycle_seconds", 3.4)
				mat.set_shader_parameter(&"band_width", 0.24)
				mat.set_shader_parameter(&"pulse_strength", 0.14)
				mat.set_shader_parameter(&"phase_offset", float(idx) * 0.42)
				sp.material = mat
			if cat == &"relic" or eid == &"trophy_kryos" or eid == &"trophy_witch":
				_float_sprites.append({"node": sp, "base_y": pos.y, "phase": float(idx) * 0.9})
		else:
			sp.modulate = Color(0.10, 0.08, 0.12, 0.30)
		add_child(sp)

		if cat == &"boss":
			_spawn_boss_pedestal_inspect(entry, Vector2(pos.x, 63.0))
		idx += 1

	# Zona interaktif Lemari Pemancing & Curio (barat), Rak Prasasti Kuno (timur), & Meja Kurator (tengah)
	_spawn_cabinet_inspect("GalleryAnglerCabinet", Vector2(54.0, 110.0), "prompt_inspect_angler_case", &"angler")
	_spawn_cabinet_inspect("GalleryRelicCabinet", Vector2(186.0, 110.0), "prompt_inspect_relic_case", &"relic")
	_spawn_curator_desk_inspect()

	# T-28: Sudut Pajangan Senjata (kiri selatan) & Manekin Zirah (kanan selatan)
	_build_armory_racks(gs)
	_update_process_state()
	queue_redraw()


func _build_armory_racks(gs: GameStateStore) -> void:
	# 1) Rak Pajangan Senjata (12 slot dalam 2 baris x 6 kolom, termasuk Trilogi 3 Kelas)
	var w_stand: Sprite2D = Sprite2D.new()
	w_stand.name = "ArmoryWeaponRack"
	var w_at: AtlasTexture = AtlasTexture.new()
	w_at.atlas = ARMORY_STANDS_TEX
	w_at.region = REGION_WEAPON_STAND
	w_stand.texture = w_at
	w_stand.position = POS_WEAPON_RACK
	w_stand.z_index = 1
	w_stand.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(w_stand)

	var w_offsets: Array[Vector2] = [
		Vector2(-20.0, -5.0), Vector2(-12.0, -5.0), Vector2(-4.0, -5.0), Vector2(4.0, -5.0), Vector2(12.0, -5.0), Vector2(20.0, -5.0),
		Vector2(-20.0, 5.0), Vector2(-12.0, 5.0), Vector2(-4.0, 5.0), Vector2(4.0, 5.0), Vector2(12.0, 5.0), Vector2(20.0, 5.0),
	]
	for i: int in CollectionDatabase.ARMORY_WEAPON_ORDER.size():
		if i >= w_offsets.size():
			break
		var wid: StringName = CollectionDatabase.ARMORY_WEAPON_ORDER[i]
		var owned: bool = gs != null and gs.owned_weapons.has(wid)
		var equipped: bool = gs != null and gs.equipped_weapon_id == wid
		var forge_lv: int = gs.get_weapon_upgrade_level(wid) if gs != null else 0
		var icon_tex: Texture2D = _weapon_icon(wid)
		if icon_tex == null:
			continue
		var slot_pos: Vector2 = POS_WEAPON_RACK + w_offsets[i]
		var wsp: Sprite2D = Sprite2D.new()
		wsp.name = "ArmoryWpn_%s" % String(wid)
		wsp.texture = icon_tex
		wsp.position = slot_pos
		wsp.z_index = 2
		wsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var max_dim: int = maxi(icon_tex.get_width(), icon_tex.get_height())
		if max_dim > 16:
			var sc: float = 12.0 / float(max_dim)
			wsp.scale = Vector2(sc, sc)
		if owned:
			wsp.modulate = Color.WHITE
			if equipped or forge_lv > 0:
				var mat_w: ShaderMaterial = ShaderMaterial.new()
				mat_w.shader = SHIMMER_SHADER
				mat_w.set_shader_parameter(&"shine_color", Color(0.76, 0.96, 1.0, 1.0) if wid == &"crystal_sword" else Color(1.0, 0.92, 0.56, 1.0))
				mat_w.set_shader_parameter(&"shine_strength", 0.55 if equipped else 0.38)
				mat_w.set_shader_parameter(&"cycle_seconds", 3.0)
				mat_w.set_shader_parameter(&"band_width", 0.25)
				mat_w.set_shader_parameter(&"pulse_strength", 0.14)
				mat_w.set_shader_parameter(&"phase_offset", float(i) * 0.45)
				wsp.material = mat_w
				_forge_star_markers.append({"pos": slot_pos, "lv": forge_lv, "equipped": equipped})
		else:
			wsp.modulate = Color(0.09, 0.06, 0.10, 0.25)
		add_child(wsp)

	_spawn_armory_inspect("InspectArmoryWeapons", POS_WEAPON_RACK + Vector2(0.0, -8.0), "[E] Rak Pajangan Senjata", false)

	# 2) Manekin Pajangan Zirah (10 slot dalam 2 baris x 5 kolom, termasuk set Trilogi 3 Kelas)
	var a_stand: Sprite2D = Sprite2D.new()
	a_stand.name = "ArmoryArmorRack"
	var a_at: AtlasTexture = AtlasTexture.new()
	a_at.atlas = ARMORY_STANDS_TEX
	a_at.region = REGION_ARMOR_STAND
	a_stand.texture = a_at
	a_stand.position = POS_ARMOR_RACK
	a_stand.z_index = 1
	a_stand.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(a_stand)

	var a_offsets: Array[Vector2] = [
		Vector2(-20.0, -7.0), Vector2(-10.0, -7.0), Vector2(0.0, -7.0), Vector2(10.0, -7.0), Vector2(20.0, -7.0),
		Vector2(-20.0, 4.0), Vector2(-10.0, 4.0), Vector2(0.0, 4.0), Vector2(10.0, 4.0), Vector2(20.0, 4.0),
	]
	for j: int in CollectionDatabase.ARMORY_ARMOR_ORDER.size():
		if j >= a_offsets.size():
			break
		var aid: StringName = CollectionDatabase.ARMORY_ARMOR_ORDER[j]
		var a_owned: bool = gs != null and gs.owned_armors.has(aid)
		var a_equipped: bool = gs != null and gs.equipped_armor_id == aid
		var a_lv: int = gs.get_armor_upgrade_level(aid) if gs != null else 0
		var a_tex: Texture2D = _armor_icon(aid)
		if a_tex == null:
			continue
		var a_pos: Vector2 = POS_ARMOR_RACK + a_offsets[j]
		var asp: Sprite2D = Sprite2D.new()
		asp.name = "ArmoryArm_%s" % String(aid)
		asp.texture = a_tex
		asp.position = a_pos
		asp.z_index = 2
		asp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if a_owned:
			asp.modulate = Color.WHITE
			if a_equipped or a_lv > 0:
				var mat_a: ShaderMaterial = ShaderMaterial.new()
				mat_a.shader = SHIMMER_SHADER
				mat_a.set_shader_parameter(&"shine_color", Color(1.0, 0.92, 0.56, 1.0))
				mat_a.set_shader_parameter(&"shine_strength", 0.52 if a_equipped else 0.36)
				mat_a.set_shader_parameter(&"cycle_seconds", 3.2)
				mat_a.set_shader_parameter(&"band_width", 0.25)
				mat_a.set_shader_parameter(&"pulse_strength", 0.14)
				mat_a.set_shader_parameter(&"phase_offset", float(j) * 0.55)
				asp.material = mat_a
				_forge_star_markers.append({"pos": a_pos, "lv": a_lv, "equipped": a_equipped, "star_y_off": 13.0})
		else:
			asp.modulate = Color(0.09, 0.06, 0.10, 0.25)
		add_child(asp)

	_spawn_armory_inspect("InspectArmoryArmors", POS_ARMOR_RACK + Vector2(0.0, -8.0), "[E] Manekin Pajangan Zirah", true)


func _spawn_armory_inspect(node_name: String, spot_pos: Vector2, prompt_txt: String, is_armor: bool) -> void:
	var ia: Interactable = Interactable.new()
	ia.name = node_name
	ia.position = spot_pos
	ia.dynamic_prompt = prompt_txt
	ia.collision_layer = 64
	ia.collision_mask = 0
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 20.0
	cs.shape = sh
	ia.add_child(cs)
	ia.interacted.connect(_on_armory_interacted.bind(is_armor))
	add_child(ia)


func _on_armory_interacted(_by: Node, is_armor: bool) -> void:
	_open_armory_dialogue(is_armor)


static func _clean_text(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-")


static func _clean_tr(key: String, fallback: String = "") -> String:
	var localized: String = TranslationServer.translate(key)
	if localized.is_empty() or localized == key:
		if not fallback.is_empty():
			localized = fallback
		elif GALLERY_FALLBACK_TEXT.has(key):
			localized = str(GALLERY_FALLBACK_TEXT[key])
	return _clean_text(localized)


func _can_open_gallery_dialogue() -> bool:
	if get_tree() != null and get_tree().paused:
		return false
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return false
	if StoryManager.ref != null and StoryManager.ref.is_in_cutscene():
		return false
	return EventsBus.ref != null


func _emit_gallery_dialogue(dlg: DialogueData) -> void:
	if EventsBus.ref == null:
		return
	dlg.speaker_key = _clean_text(dlg.speaker_key)
	var cleaned_lines: PackedStringArray = PackedStringArray()
	for ln: String in dlg.line_keys:
		cleaned_lines.append(_clean_text(ln))
	dlg.line_keys = cleaned_lines
	HitStop.cancel()
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"ui_open")
	EventsBus.ref.dialogue_requested.emit(dlg)


static func _count_owned(owned_list: Array, subset: Array[StringName]) -> int:
	var cnt: int = 0
	for id: StringName in subset:
		if owned_list.has(id):
			cnt += 1
	return cnt


func _open_armory_dialogue(is_armor: bool) -> void:
	if not _can_open_gallery_dialogue():
		return
	var gs: GameStateStore = GameStateStore.ref
	var summary: Dictionary = CollectionDatabase.armory_summary(gs)
	var lines: PackedStringArray = PackedStringArray()
	var owned_names: PackedStringArray = PackedStringArray()
	var portrait_tex: Texture2D = null

	if is_armor:
		for aid: StringName in CollectionDatabase.ARMORY_ARMOR_ORDER:
			if gs != null and gs.owned_armors.has(aid):
				var alv: int = gs.get_armor_upgrade_level(aid)
				var nm: String = CraftLogic.format_name_with_level(ItemDatabase.display_name(aid), alv)
				if gs.equipped_armor_id == aid:
					nm = "%s [Dipakai]" % nm
				owned_names.append(nm)
		var head_a: String = "Manekin Zirah (%d/%d): %s." % [
			int(summary["armors_owned"]),
			int(summary["armors_total"]),
			", ".join(owned_names) if not owned_names.is_empty() else "Belum ada zirah",
		]
		lines.append(_clean_text(head_a))
		var owned_a_list: Array = gs.owned_armors if gs != null else []
		var k_a: int = _count_owned(owned_a_list, TRILOGY_KNIGHT_ARMORS)
		var r_a: int = _count_owned(owned_a_list, TRILOGY_ARCHER_ARMORS)
		var m_a: int = _count_owned(owned_a_list, TRILOGY_MAGE_ARMORS)
		lines.append("Set Trilogi 3 Kelas - Ksatria %d/2 · Pemanah %d/2 · Penyihir Agung %d/2." % [k_a, r_a, m_a])
		var next_a: StringName = summary["next_armor_id"] as StringName
		if next_a != &"":
			if int(summary["armors_owned"]) <= 1:
				lines.append("Dari Pakaian Lusuh saat terdampar hingga zirah tempaan: kamu bisa melengkapi manekin dengan %s." % _clean_text(ItemDatabase.display_name(next_a)))
			else:
				lines.append("Target berikutnya: tempa atau beli %s untuk melengkapi koleksi zirah dan set Trilogi 3 Kelas." % _clean_text(ItemDatabase.display_name(next_a)))
		else:
			lines.append("Seluruh %d zirah Benua Lumina - dari pelindung awal selepas Pakaian Lusuh hingga set Ksatria, Pemanah, dan Penyihir Agung - sudah terpajang lengkap." % int(summary["armors_total"]))
		var show_aid: StringName = gs.equipped_armor_id if (gs != null and _armor_icon(gs.equipped_armor_id) != null) else &"cloth_tunic"
		portrait_tex = _armor_icon(show_aid)
	else:
		for wid: StringName in CollectionDatabase.ARMORY_WEAPON_ORDER:
			if gs != null and gs.owned_weapons.has(wid):
				var wlv: int = gs.get_weapon_upgrade_level(wid)
				var nm_w: String = CraftLogic.format_name_with_level(ItemDatabase.display_name(wid), wlv)
				if gs.equipped_weapon_id == wid:
					nm_w = "%s [Dipakai]" % nm_w
				owned_names.append(nm_w)
		var head_w: String = "Rak Senjata (%d/%d): %s." % [
			int(summary["weapons_owned"]),
			int(summary["weapons_total"]),
			", ".join(owned_names) if not owned_names.is_empty() else "Belum ada senjata",
		]
		lines.append(_clean_text(head_w))
		var owned_w_list: Array = gs.owned_weapons if gs != null else []
		var k_w: int = _count_owned(owned_w_list, TRILOGY_KNIGHT_WEAPONS)
		var r_w: int = _count_owned(owned_w_list, TRILOGY_ARCHER_WEAPONS)
		var m_w: int = _count_owned(owned_w_list, TRILOGY_MAGE_WEAPONS)
		lines.append("Senjata Trilogi 3 Kelas - Ksatria %d/2 · Pemanah %d/2 · Penyihir Agung %d/2." % [k_w, r_w, m_w])
		var next_w: StringName = summary["next_weapon_id"] as StringName
		if next_w != &"":
			lines.append("Target berikutnya: lengkapi rak dengan %s atau tingkatkan tempa hingga +3 di bengkel pandai besi." % _clean_text(ItemDatabase.display_name(next_w)))
		else:
			lines.append("Seluruh %d senjata Benua Lumina - dari bilah latihan hingga persenjataan Ksatria, Pemanah, dan Penyihir Agung - kini terpajang lengkap (Total Tempa +%d)." % [int(summary["weapons_total"]), int(summary["total_forge_levels"])])
		var show_wid: StringName = gs.equipped_weapon_id if (gs != null and _weapon_icon(gs.equipped_weapon_id) != null) else (summary["best_weapon_id"] as StringName)
		if show_wid == &"":
			show_wid = &"starter_sword"
		portrait_tex = _weapon_icon(show_wid)

	var dlg: DialogueData = DialogueData.new()
	dlg.id = &"gallery_armory_armor" if is_armor else &"gallery_armory_weapon"
	dlg.speaker_key = "Manekin Pajangan Zirah" if is_armor else "Rak Pajangan Senjata"
	dlg.line_keys = lines
	if portrait_tex != null:
		DialogueBox.pending_sheet = portrait_tex
		DialogueBox.pending_portrait_rect = Rect2(0.0, 0.0, float(portrait_tex.get_width()), float(portrait_tex.get_height()))
	else:
		DialogueBox.pending_sheet = null
		DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ("%d / %d" % [int(summary["armors_owned"]), int(summary["armors_total"])]) if is_armor else ("%d / %d" % [int(summary["weapons_owned"]), int(summary["weapons_total"])])
	_emit_gallery_dialogue(dlg)


static func _weapon_icon(wid: StringName) -> Texture2D:
	if WEAPON_ICONS.has(wid):
		return WEAPON_ICONS[wid] as Texture2D
	if _icon_cache.has(wid):
		return _icon_cache[wid] as Texture2D
	if WEAPON_ICON_PATHS.has(wid):
		var icon_path: String = String(WEAPON_ICON_PATHS[wid])
		if ResourceLoader.exists(icon_path):
			var tex: Texture2D = ResourceLoader.load(icon_path) as Texture2D
			if tex != null:
				_icon_cache[wid] = tex
			return tex
	return null


static func _armor_icon(aid: StringName) -> Texture2D:
	if ARMOR_ICONS.has(aid):
		return ARMOR_ICONS[aid] as Texture2D
	if _icon_cache.has(aid):
		return _icon_cache[aid] as Texture2D
	if ARMOR_ICON_PATHS.has(aid):
		var icon_path: String = String(ARMOR_ICON_PATHS[aid])
		if ResourceLoader.exists(icon_path):
			var tex: Texture2D = ResourceLoader.load(icon_path) as Texture2D
			if tex != null:
				_icon_cache[aid] = tex
			return tex
	return null


func _shimmer_color_for(cat: StringName, eid: StringName) -> Color:
	if eid == &"trophy_kryos":
		return Color(0.75, 0.96, 1.0, 1.0)
	if eid == &"angler_arowana" or cat == &"boss":
		return Color(1.0, 0.92, 0.54, 1.0)
	return Color(0.78, 0.94, 1.0, 1.0)


func _spawn_boss_pedestal_inspect(entry: Dictionary, spot_pos: Vector2) -> void:
	var eid: StringName = entry["id"] as StringName
	var ia: Interactable = Interactable.new()
	ia.name = "Inspect_%s" % String(eid)
	ia.position = spot_pos
	ia.prompt_key = "prompt_inspect_trophy"
	ia.collision_layer = 64
	ia.collision_mask = 0
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 12.0
	cs.shape = sh
	ia.add_child(cs)
	ia.interacted.connect(_on_entry_interacted.bind(entry))
	add_child(ia)


func _on_entry_interacted(_by: Node, entry: Dictionary) -> void:
	_open_entry_dialogue(entry)


func _spawn_cabinet_inspect(node_name: String, spot_pos: Vector2, p_key: String, cat: StringName) -> void:
	var ia: Interactable = Interactable.new()
	ia.name = node_name
	ia.position = spot_pos
	ia.prompt_key = p_key
	ia.collision_layer = 64
	ia.collision_mask = 0
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 18.0
	cs.shape = sh
	ia.add_child(cs)
	ia.interacted.connect(_on_category_interacted.bind(cat))
	add_child(ia)


func _on_category_interacted(_by: Node, cat: StringName) -> void:
	_open_category_dialogue(cat)


func _spawn_curator_desk_inspect() -> void:
	var ia: Interactable = Interactable.new()
	ia.name = "GalleryCuratorDesk"
	ia.position = Vector2(120.0, 114.0)
	ia.prompt_key = "prompt_inspect_curator"
	ia.collision_layer = 64
	ia.collision_mask = 0
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 18.0
	cs.shape = sh
	ia.add_child(cs)
	ia.interacted.connect(_on_curator_interacted)
	add_child(ia)


func _on_curator_interacted(_by: Node) -> void:
	_open_curator_summary_dialogue()


func _open_entry_dialogue(entry: Dictionary) -> void:
	if not _can_open_gallery_dialogue():
		return
	var gs: GameStateStore = GameStateStore.ref
	var eid: StringName = entry["id"] as StringName
	var unlocked: bool = CollectionDatabase.is_unlocked(gs, entry)
	var col: int = int(entry["sheet_col"])
	var row: int = int(entry["sheet_row"])
	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("gallery_" + String(eid))
	if unlocked:
		dlg.speaker_key = _clean_tr(String(entry["name_key"]))
		var entry_lines: PackedStringArray = PackedStringArray([_clean_tr(String(entry["desc_key"]))])
		var note: String = _clean_text(CollectionDatabase.curator_note_for(eid))
		if not note.is_empty():
			entry_lines.append(note)
		dlg.line_keys = entry_lines
		DialogueBox.pending_sheet = TROPHY_TEX
		DialogueBox.pending_portrait_rect = Rect2(float(col) * 16.0, float(row) * 16.0, 16.0, 16.0)
		DialogueBox.pending_activity = _clean_tr("ui_gallery_status_unlocked", "Terpajang")
	else:
		dlg.speaker_key = _clean_tr("ui_gallery_empty_slot", "Pedestal Kosong")
		dlg.line_keys = PackedStringArray([
			_clean_tr("ui_gallery_hint_fmt", "Belum terpajang. Petunjuk: %s") % _clean_tr(String(entry["hint_key"]))
		])
		DialogueBox.pending_sheet = null
		DialogueBox.pending_portrait_rect = Rect2()
		DialogueBox.pending_activity = _clean_tr("ui_gallery_status_locked", "Kosong")
	_emit_gallery_dialogue(dlg)


func _open_category_dialogue(cat: StringName) -> void:
	if not _can_open_gallery_dialogue():
		return
	var gs: GameStateStore = GameStateStore.ref
	var lines: PackedStringArray = PackedStringArray()
	var blurb: String = _clean_text(CollectionDatabase.category_lore_blurb(cat))
	if not blurb.is_empty():
		lines.append(blurb)
	var unlocked_cnt: int = 0
	var total_cnt: int = 0
	var first_hint: String = ""
	for entry: Dictionary in CollectionDatabase.ENTRIES:
		if (entry["category"] as StringName) != cat:
			continue
		total_cnt += 1
		if CollectionDatabase.is_unlocked(gs, entry):
			unlocked_cnt += 1
			lines.append("[*] %s - %s" % [_clean_tr(String(entry["name_key"])), _clean_tr(String(entry["desc_key"]))])
		elif first_hint.is_empty():
			first_hint = _clean_tr(String(entry["hint_key"]))
	if unlocked_cnt == 0:
		lines.append(_clean_tr("ui_gallery_case_empty", "Belum ada koleksi yang terkumpul pada lemari ini."))
	if not first_hint.is_empty():
		lines.append(_clean_tr("ui_gallery_next_hint_fmt", "Petunjuk koleksi berikutnya: %s") % first_hint)
	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("gallery_case_" + String(cat))
	dlg.speaker_key = _clean_tr("ui_gallery_angler_title", "Lemari Curio & Pemancing") if cat == &"angler" else _clean_tr("ui_gallery_relic_title", "Rak Prasasti Kuno Lumina")
	dlg.line_keys = lines
	var icon_col: int = 5 if cat == &"angler" else 4
	var icon_row: int = 1 if cat == &"angler" else 2
	DialogueBox.pending_sheet = TROPHY_TEX
	DialogueBox.pending_portrait_rect = Rect2(float(icon_col) * 16.0, float(icon_row) * 16.0, 16.0, 16.0)
	DialogueBox.pending_activity = "%d / %d" % [unlocked_cnt, total_cnt]
	_emit_gallery_dialogue(dlg)


func _open_curator_summary_dialogue() -> void:
	if not _can_open_gallery_dialogue():
		return
	var gs: GameStateStore = GameStateStore.ref
	var c: Dictionary = CollectionDatabase.counts_by_category(gs)
	var b: Dictionary = CollectionDatabase.compute_bonuses(gs)
	var arm: Dictionary = CollectionDatabase.armory_summary(gs)
	var line1: String = _clean_tr("ui_gallery_summary_counts", "Total Koleksi: %d/%d · Piala Bos %d/%d · Curio & Ikan %d/%d · Prasasti Kuno %d/%d.") % [
		int(c["total"]), int(c["max_total"]),
		int(c["boss"]), int(c["boss_total"]),
		int(c["angler"]), int(c["angler_total"]),
		int(c["relic"]), int(c["relic_total"]),
	]
	var parts: PackedStringArray = PackedStringArray()
	if int(b["max_hp"]) > 0:
		parts.append("+%d Max HP" % int(b["max_hp"]))
	if int(b["max_mp"]) > 0:
		parts.append("+%d Max MP" % int(b["max_mp"]))
	if int(b["atk"]) > 0:
		parts.append("+%d ATK" % int(b["atk"]))
	if int(b["def"]) > 0:
		parts.append("+%d DEF" % int(b["def"]))
	if int(b["mag"]) > 0:
		parts.append("+%d MAG" % int(b["mag"]))
	if float(b["crit_bonus"]) > 0.0:
		parts.append("+%d%% Krit" % int(roundf(float(b["crit_bonus"]) * 100.0)))
	var bonus_str: String = ", ".join(parts) if not parts.is_empty() else _clean_tr("ui_gallery_bonus_none", "Belum ada")
	var line2: String = _clean_tr("ui_gallery_summary_bonuses", "Restu Pasif Aktif: %s.") % bonus_str
	var line3: String = "Galeri Persenjataan: Senjata %d/%d · Zirah %d/%d · Total Tempa +%d." % [
		int(arm["weapons_owned"]),
		int(arm["weapons_total"]),
		int(arm["armors_owned"]),
		int(arm["armors_total"]),
		int(arm["total_forge_levels"]),
	]
	var line4: String = "Katalog mencatat piala Ratu Jamur, Kapten Bandit, Golem Purba, Pendekar Kelana, Morgath, dan Naga Es Kryos, serta persenjataan Trilogi 3 Kelas."
	var dlg: DialogueData = DialogueData.new()
	dlg.id = &"gallery_curator_summary"
	dlg.speaker_key = _clean_tr("ui_gallery_curator_title", "Buku Kurator Loteng")
	dlg.line_keys = PackedStringArray([line1, line2, line3, line4])
	DialogueBox.pending_sheet = TROPHY_TEX
	DialogueBox.pending_portrait_rect = Rect2(112.0, 0.0, 16.0, 16.0)
	DialogueBox.pending_activity = "%d / %d" % [int(c["total"]), int(c["max_total"])]
	_emit_gallery_dialogue(dlg)
