class_name GalleryController
extends Node2D
## Pengendali Loteng & Rak Koleksi Rumah Arka (R-04 + T-28):
## Merender 18 slot pajangan koleksi (7 Piala Bos, 6 Curio & Ikan Pancing, 5 Prasasti Kuno)
## serta Sudut Pajangan Persenjataan & Zirah di lantai selatan (6 senjata + 4 zirah + bintang tempa +1..+3).

const TROPHY_TEX: Texture2D = preload("res://assets/art/interior/collection_trophies.png")
const ARMORY_STANDS_TEX: Texture2D = preload("res://assets/art/interior/armory_display_stands.png")
const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")

const WEAPON_ICONS: Dictionary = {
	&"starter_sword": preload("res://assets/art/ui/ic_wpn_starter_sword.png"),
	&"iron_sword": preload("res://assets/art/ui/ic_wpn_iron_sword.png"),
	&"iron_spear": preload("res://assets/art/ui/ic_wpn_iron_spear.png"),
	&"steel_sword": preload("res://assets/art/ui/ic_wpn_steel_sword.png"),
	&"battle_axe": preload("res://assets/art/ui/ic_wpn_battle_axe.png"),
	&"crystal_sword": preload("res://assets/art/ui/ic_wpn_crystal_sword.png"),
}

const ARMOR_ICONS: Dictionary = {
	&"cloth_tunic": preload("res://assets/art/ui/ic_arm_cloth_tunic.png"),
	&"leather_vest": preload("res://assets/art/ui/ic_arm_leather_vest.png"),
	&"iron_chainmail": preload("res://assets/art/ui/ic_arm_iron_chainmail.png"),
	&"stone_armor": preload("res://assets/art/ui/ic_arm_stone_armor.png"),
}

const POS_WEAPON_RACK: Vector2 = Vector2(76.0, 144.0)
const POS_ARMOR_RACK: Vector2 = Vector2(164.0, 144.0)
const REGION_WEAPON_STAND: Rect2 = Rect2(0.0, 0.0, 52.0, 36.0)
const REGION_ARMOR_STAND: Rect2 = Rect2(52.0, 0.0, 52.0, 36.0)
const REDRAW_STEP: float = 0.066

var _time: float = 0.0
var _redraw_accum: float = 0.0
var _float_sprites: Array[Dictionary] = []
var _unlocked_positions: Array[Vector2] = []
var _forge_star_markers: Array[Dictionary] = []


func _ready() -> void:
	name = "GalleryController"
	y_sort_enabled = false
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


func _on_quality_changed(_high: bool) -> void:
	_update_process_state()
	queue_redraw()


func _update_process_state() -> void:
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	var has_anim: bool = (not _float_sprites.is_empty()) or (not _unlocked_positions.is_empty())
	set_process(high and has_anim)


func _process(delta: float) -> void:
	_time += delta
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	for item: Dictionary in _float_sprites:
		var sp: Sprite2D = item["node"] as Sprite2D
		if sp != null and is_instance_valid(sp):
			var base_y: float = float(item["base_y"])
			var ph: float = float(item["phase"])
			sp.position.y = base_y + roundf(sin(_time * 2.4 + ph) * 1.0)
	if not _unlocked_positions.is_empty() or not _forge_star_markers.is_empty():
		queue_redraw()


func _draw() -> void:
	# Kilau lembut 1-px pada pajangan koleksi yang sudah terbuka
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
	# 1) Rak Pajangan Senjata (6 slot dalam 2 baris x 3 kolom, 1:1 piksel tajam)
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
		Vector2(-14.0, -5.0), Vector2(0.0, -5.0), Vector2(14.0, -5.0),
		Vector2(-14.0, 5.0), Vector2(0.0, 5.0), Vector2(14.0, 5.0),
	]
	for i: int in CollectionDatabase.ARMORY_WEAPON_ORDER.size():
		var wid: StringName = CollectionDatabase.ARMORY_WEAPON_ORDER[i]
		var owned: bool = gs != null and gs.owned_weapons.has(wid)
		var equipped: bool = gs != null and gs.equipped_weapon_id == wid
		var forge_lv: int = gs.get_weapon_upgrade_level(wid) if gs != null else 0
		var icon_tex: Texture2D = WEAPON_ICONS.get(wid, null) as Texture2D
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

	# 2) Manekin Pajangan Zirah (4 slot berjajar rapi di atas 4 tiang manekin)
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
		Vector2(-18.0, -6.0), Vector2(-6.0, -6.0), Vector2(6.0, -6.0), Vector2(18.0, -6.0),
	]
	for j: int in CollectionDatabase.ARMORY_ARMOR_ORDER.size():
		var aid: StringName = CollectionDatabase.ARMORY_ARMOR_ORDER[j]
		var a_owned: bool = gs != null and gs.owned_armors.has(aid)
		var a_equipped: bool = gs != null and gs.equipped_armor_id == aid
		var a_lv: int = gs.get_armor_upgrade_level(aid) if gs != null else 0
		var a_tex: Texture2D = ARMOR_ICONS.get(aid, null) as Texture2D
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
	ia.interacted.connect(func(_by: Node) -> void:
		_open_armory_dialogue(is_armor)
	)
	add_child(ia)


func _open_armory_dialogue(is_armor: bool) -> void:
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
		lines.append(head_a)
		var next_a: StringName = summary["next_armor_id"] as StringName
		if next_a != &"":
			lines.append("Target berikutnya: tempa atau beli %s untuk melengkapi seluruh manekin zirah." % ItemDatabase.display_name(next_a))
		else:
			lines.append("Seluruh 4 zirah Benua Lumina telah terpajang gagah di ruang koleksi!")
		var show_aid: StringName = gs.equipped_armor_id if (gs != null and ARMOR_ICONS.has(gs.equipped_armor_id)) else &"cloth_tunic"
		portrait_tex = ARMOR_ICONS.get(show_aid, null) as Texture2D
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
		lines.append(head_w)
		var next_w: StringName = summary["next_weapon_id"] as StringName
		if next_w != &"":
			lines.append("Target berikutnya: lengkapi koleksi dengan %s atau tingkatkan tempa hingga +3 di Bengkel." % ItemDatabase.display_name(next_w))
		else:
			lines.append("Keenam senjata legendaris Benua Lumina kini terpajang lengkap (Total Tempa +%d)!" % int(summary["total_forge_levels"]))
		var show_wid: StringName = gs.equipped_weapon_id if (gs != null and WEAPON_ICONS.has(gs.equipped_weapon_id)) else (summary["best_weapon_id"] as StringName)
		if show_wid == &"":
			show_wid = &"starter_sword"
		portrait_tex = WEAPON_ICONS.get(show_wid, null) as Texture2D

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
	if EventsBus.ref != null:
		EventsBus.ref.dialogue_requested.emit(dlg)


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
	ia.interacted.connect(func(_by: Node) -> void:
		_open_entry_dialogue(entry)
	)
	add_child(ia)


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
	ia.interacted.connect(func(_by: Node) -> void:
		_open_category_dialogue(cat)
	)
	add_child(ia)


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
	ia.interacted.connect(func(_by: Node) -> void:
		_open_curator_summary_dialogue()
	)
	add_child(ia)


func _open_entry_dialogue(entry: Dictionary) -> void:
	var gs: GameStateStore = GameStateStore.ref
	var unlocked: bool = CollectionDatabase.is_unlocked(gs, entry)
	var col: int = int(entry["sheet_col"])
	var row: int = int(entry["sheet_row"])
	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("gallery_" + String(entry["id"]))
	if unlocked:
		dlg.speaker_key = String(entry["name_key"])
		dlg.line_keys = PackedStringArray([tr(String(entry["desc_key"]))])
		DialogueBox.pending_sheet = TROPHY_TEX
		DialogueBox.pending_portrait_rect = Rect2(float(col) * 16.0, float(row) * 16.0, 16.0, 16.0)
		DialogueBox.pending_activity = tr("ui_gallery_status_unlocked")
	else:
		dlg.speaker_key = "ui_gallery_empty_slot"
		dlg.line_keys = PackedStringArray([tr("ui_gallery_hint_fmt") % tr(String(entry["hint_key"]))])
		DialogueBox.pending_sheet = null
		DialogueBox.pending_portrait_rect = Rect2()
		DialogueBox.pending_activity = tr("ui_gallery_status_locked")
	if EventsBus.ref != null:
		EventsBus.ref.dialogue_requested.emit(dlg)


func _open_category_dialogue(cat: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	var lines: PackedStringArray = PackedStringArray()
	var unlocked_cnt: int = 0
	var total_cnt: int = 0
	var first_hint: String = ""
	for entry: Dictionary in CollectionDatabase.ENTRIES:
		if (entry["category"] as StringName) != cat:
			continue
		total_cnt += 1
		if CollectionDatabase.is_unlocked(gs, entry):
			unlocked_cnt += 1
			lines.append("[*] %s — %s" % [tr(String(entry["name_key"])), tr(String(entry["desc_key"]))])
		elif first_hint.is_empty():
			first_hint = tr(String(entry["hint_key"]))
	if lines.is_empty():
		lines.append(tr("ui_gallery_case_empty"))
	if not first_hint.is_empty():
		lines.append(tr("ui_gallery_next_hint_fmt") % first_hint)
	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("gallery_case_" + String(cat))
	dlg.speaker_key = "ui_gallery_angler_title" if cat == &"angler" else "ui_gallery_relic_title"
	dlg.line_keys = lines
	var icon_col: int = 5 if cat == &"angler" else 4
	var icon_row: int = 1 if cat == &"angler" else 2
	DialogueBox.pending_sheet = TROPHY_TEX
	DialogueBox.pending_portrait_rect = Rect2(float(icon_col) * 16.0, float(icon_row) * 16.0, 16.0, 16.0)
	DialogueBox.pending_activity = "%d / %d" % [unlocked_cnt, total_cnt]
	if EventsBus.ref != null:
		EventsBus.ref.dialogue_requested.emit(dlg)


func _open_curator_summary_dialogue() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var c: Dictionary = CollectionDatabase.counts_by_category(gs)
	var b: Dictionary = CollectionDatabase.compute_bonuses(gs)
	var arm: Dictionary = CollectionDatabase.armory_summary(gs)
	var line1: String = tr("ui_gallery_summary_counts") % [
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
	var bonus_str: String = ", ".join(parts) if not parts.is_empty() else tr("ui_gallery_bonus_none")
	var line2: String = tr("ui_gallery_summary_bonuses") % bonus_str
	var line3: String = "Galeri Persenjataan: Senjata %d/%d · Zirah %d/%d · Total Tempa +%d." % [
		int(arm["weapons_owned"]),
		int(arm["weapons_total"]),
		int(arm["armors_owned"]),
		int(arm["armors_total"]),
		int(arm["total_forge_levels"]),
	]
	var dlg: DialogueData = DialogueData.new()
	dlg.id = &"gallery_curator_summary"
	dlg.speaker_key = "ui_gallery_curator_title"
	dlg.line_keys = PackedStringArray([line1, line2, line3])
	DialogueBox.pending_sheet = TROPHY_TEX
	DialogueBox.pending_portrait_rect = Rect2(112.0, 0.0, 16.0, 16.0)
	DialogueBox.pending_activity = "%d / %d" % [int(c["total"]), int(c["max_total"])]
	if EventsBus.ref != null:
		EventsBus.ref.dialogue_requested.emit(dlg)
