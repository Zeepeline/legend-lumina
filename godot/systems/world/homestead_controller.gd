class_name HomesteadController
extends Node2D
## Pengendali Markas Rumah Arka (Pilar 3 & 4 GAME_DESIGN.md):
## Merender fasilitas pemugaran 1:1 pixel-perfect tanpa scaling pecahan (Bengkel, Dapur Rempah,
## Studi Mantra), cermin ganti pakaian, serta menghadirkan kunjungan Sekutu Setia (Rank >= 2).

const BOX_TEX: Texture2D = preload("res://assets/art/interior/int_box_small.png")
const HONEY_TEX: Texture2D = preload("res://assets/art/ui/ic_item_honey.png")
const SHARD_TEX: Texture2D = preload("res://assets/art/ui/ic_item_shard.png")
const EMBER_CORE_TEX: Texture2D = preload("res://assets/art/ui/ic_item_ember_core.png")
const LOFT_LADDER_TEX: Texture2D = preload("res://assets/art/interior/prop_loft_ladder.png")
const PLANT_TEX: Texture2D = preload("res://assets/art/interior/modular_props/mod_plant.png")
const LANTERN_TEX: Texture2D = preload("res://assets/art/interior/int_lantern.png")
const TROPHY_TEX: Texture2D = preload("res://assets/art/interior/int_lumina_pedestal.png")
const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")
const NPC_SCENE_PATH: String = "res://systems/npc/npc.tscn"
const REDRAW_STEP: float = 0.066
const NOTES_OPTION_ID: String = "home_notes"
const BOARD_SPEAKER: String = "Papan Rumah"
const EMPTY_HOME_NOTE: String = "Belum ada perabot buatan tangan. Pak Besi, Bu Rina, dan Nimas siap membantu begitu kayu tepi Hutan Lumina serta bijih besi lokal terkumpul, ditemani wol domba Desa Ternak untuk Karpet Tenun, herba Desa Rempah untuk Tanaman Pot, dan kaca lentera perapian."
const DECOR_COMMODITY_OVERVIEW: String = "Bahan Dekorasi Komoditas: Karpet Tenun memakai Wol Domba Desa Ternak, Tanaman Pot memakai Herba Desa Rempah, sedangkan Lentera Perapian berbingkai kaca lentera tebal dengan Kayu dan Bijih Besi lokal."
const DECOR_COMMODITY_NOTES: Dictionary = {
	&"cozy_rug": "Benang Wol Domba dari lapak Desa Ternak dipilin rapat agar karpet tenun tetap empuk meredam dinginnya lantai papan.",
	&"potted_plant": "Pucuk Herba segar dari kebun berundak Desa Rempah tumbuh rimbun di pot tanah gembur ladang barat Pak Darto.",
	&"hearth_lantern": "Kaca lentera tebalnya diikat rangka Kayu tepi Hutan Lumina dan tempaan Bijih Besi lokal Pak Besi agar nyala pelita tahan angin malam.",
	&"trophy_rack": "Papan Kayu keras lokal dan kait tempaan Bijih Besi bengkel desa menyangga kristal serta senjata kenangan perjalanan.",
}

static var _ember_shimmer_mat: ShaderMaterial = null
static var _study_shimmer_mat: ShaderMaterial = null

var _time: float = 0.0
var _redraw_accum: float = 0.0
var _ember_lamp_sprite: Sprite2D = null
var _study_crystal: Sprite2D = null
var _glow_overlay: _HomesteadGlowOverlay = null
var _has_kitchen: bool = false
var _has_workshop: bool = false
var _has_study: bool = false
var _has_gallery: bool = false
var _has_ember_lamp: bool = false
var _has_rug: bool = false
var _has_plant: bool = false
var _has_hearth_lantern: bool = false
var _has_trophy_rack: bool = false


class _HomesteadGlowOverlay extends Node2D:
	var owner_controller: HomesteadController = null

	func _draw() -> void:
		if owner_controller != null:
			owner_controller._draw_glow_overlay(self)


func _ready() -> void:
	name = "HomesteadController"
	y_sort_enabled = true
	if EventsBus.ref != null:
		if not EventsBus.ref.homestead_changed.is_connected(_rebuild_homestead):
			EventsBus.ref.homestead_changed.connect(_rebuild_homestead)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_rebuild_homestead()


func _exit_tree() -> void:
	HitStop.cancel()
	if EventsBus.ref != null:
		if EventsBus.ref.homestead_changed.is_connected(_rebuild_homestead):
			EventsBus.ref.homestead_changed.disconnect(_rebuild_homestead)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


static func _get_ember_shimmer_material() -> ShaderMaterial:
	if _ember_shimmer_mat == null:
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = SHIMMER_SHADER
		mat.set_shader_parameter(&"shine_color", Color(1.0, 0.86, 0.44, 1.0))
		mat.set_shader_parameter(&"shine_strength", 0.72)
		mat.set_shader_parameter(&"cycle_seconds", 2.4)
		mat.set_shader_parameter(&"band_width", 0.24)
		mat.set_shader_parameter(&"pulse_strength", 0.20)
		_ember_shimmer_mat = mat
	return _ember_shimmer_mat


static func _get_study_shimmer_material() -> ShaderMaterial:
	if _study_shimmer_mat == null:
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = SHIMMER_SHADER
		mat.set_shader_parameter(&"shine_color", Color(0.85, 0.99, 1.0, 1.0))
		mat.set_shader_parameter(&"shine_strength", 0.78)
		mat.set_shader_parameter(&"cycle_seconds", 2.6)
		mat.set_shader_parameter(&"band_width", 0.22)
		mat.set_shader_parameter(&"pulse_strength", 0.18)
		_study_shimmer_mat = mat
	return _study_shimmer_mat


func _on_quality_changed(high: bool) -> void:
	if _ember_lamp_sprite != null and is_instance_valid(_ember_lamp_sprite):
		_ember_lamp_sprite.material = _get_ember_shimmer_material() if high else null
	if _study_crystal != null and is_instance_valid(_study_crystal):
		_study_crystal.material = _get_study_shimmer_material() if high else null
	_update_process_state()
	queue_redraw()
	if _glow_overlay != null and is_instance_valid(_glow_overlay):
		_glow_overlay.queue_redraw()


func _update_process_state() -> void:
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	set_process(high and (_has_kitchen or _has_workshop or _has_study or _has_gallery or _has_ember_lamp or _has_hearth_lantern))


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_time = fmod(_time + delta, 3600.0)
	var next_accum: float = _redraw_accum + delta
	if next_accum < REDRAW_STEP:
		_redraw_accum = next_accum
		return
	_redraw_accum = fmod(next_accum, REDRAW_STEP)
	if _study_crystal != null and is_instance_valid(_study_crystal):
		_study_crystal.position.y = 30.0 + roundf(sin(_time * 2.4) * 1.0)
	if _has_kitchen or _has_workshop or _has_study or _has_gallery or _has_ember_lamp or _has_hearth_lantern:
		if _glow_overlay != null and is_instance_valid(_glow_overlay):
			_glow_overlay.queue_redraw()


func _draw() -> void:
	if _has_rug:
		# Karpet Tenun Hangat pixel-perfect di tengah ruang rumah Arka (tetap shaded alami)
		draw_rect(Rect2(130.0, 118.0, 60.0, 34.0), Color(0.32, 0.12, 0.10, 0.96))
		draw_rect(Rect2(132.0, 120.0, 56.0, 30.0), Color(0.64, 0.22, 0.18, 0.96))
		draw_rect(Rect2(135.0, 123.0, 50.0, 24.0), Color(0.86, 0.68, 0.34, 0.85), false, 1.0)
		draw_rect(Rect2(154.0, 130.0, 12.0, 10.0), Color(0.92, 0.78, 0.44, 0.72), false, 1.0)
		for fx: int in range(132, 189, 4):
			draw_rect(Rect2(float(fx), 116.0, 2.0, 2.0), Color(0.92, 0.82, 0.56, 0.85))
			draw_rect(Rect2(float(fx), 152.0, 2.0, 2.0), Color(0.92, 0.82, 0.56, 0.85))


func _draw_glow_overlay(canvas: Node2D) -> void:
	if _has_hearth_lantern:
		var pulse_hl: float = 0.5 + 0.5 * sin(_time * 2.6)
		ExplorationJuiceFx.draw_pixel_filled_ellipse(canvas, Vector2(216.0, 74.0), 14.0, 10.0, Color(1.0, 0.74, 0.32, 0.16 + pulse_hl * 0.08))
	if _has_kitchen:
		# Kepulan uap hangat piksel 1-px dari perapian & hidangan meja
		for i: int in 3:
			var p: float = fmod(_time * 0.55 + float(i) * 0.33, 1.0)
			var sx: float = roundf(36.0 + sin(p * TAU + float(i)) * 2.0)
			var sy: float = roundf(36.0 - p * 8.0)
			canvas.draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(1.0, 0.96, 0.88, (1.0 - p) * 0.55))
	if _has_workshop:
		var pulse_w: float = 0.5 + 0.5 * sin(_time * 3.2)
		canvas.draw_rect(Rect2(21.0, 54.0, 2.0, 1.0), Color(1.0, 0.88, 0.44, 0.50 + pulse_w * 0.40))
	if _has_study:
		var cy: float = _study_crystal.position.y if _study_crystal != null else 30.0
		ExplorationJuiceFx.draw_pixel_filled_ellipse(canvas, Vector2(68.0, cy), 7.0, 7.0, Color(0.45, 0.92, 1.0, 0.18 + 0.08 * sin(_time * 2.8)))
	if _has_gallery:
		var pulse_g: float = 0.5 + 0.5 * sin(_time * 2.4)
		canvas.draw_rect(Rect2(250.0, 22.0, 10.0, 4.0), Color(1.0, 0.88, 0.52, 0.28 + pulse_g * 0.22))
	if _has_ember_lamp:
		var pulse_e: float = 0.5 + 0.5 * sin(_time * 3.0)
		ExplorationJuiceFx.draw_pixel_filled_ellipse(canvas, Vector2(62.0, 61.0), 8.0, 6.0, Color(1.0, 0.66, 0.22, 0.16 + pulse_e * 0.08))
		for e_i: int in 2:
			var ep: float = fmod(_time * 0.65 + float(e_i) * 0.5, 1.0)
			var ex: float = roundf(62.0 + sin(ep * TAU + float(e_i)) * 1.5)
			var ey: float = roundf(56.0 - ep * 6.0)
			canvas.draw_rect(Rect2(ex, ey, 1.0, 1.0), Color(1.0, 0.84, 0.42, (1.0 - ep) * 0.72))


func _spawn_glow_overlay() -> void:
	var ov: _HomesteadGlowOverlay = _HomesteadGlowOverlay.new()
	ov.name = "_HomesteadGlowOverlay"
	ov.z_index = 2
	ov.material = NightLightFx.unshaded_material()
	ov.owner_controller = self
	add_child(ov)
	_glow_overlay = ov


func _rebuild_homestead() -> void:
	_ember_lamp_sprite = null
	_study_crystal = null
	_glow_overlay = null
	var old_children: Array[Node] = []
	for ch: Node in get_children():
		old_children.append(ch)
	for ch: Node in old_children:
		remove_child(ch)
		ch.queue_free()

	_spawn_glow_overlay()

	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		set_process(false)
		return

	_has_workshop = gs.has_homestead_upgrade(&"workshop")
	_has_kitchen = gs.has_homestead_upgrade(&"kitchen")
	_has_study = gs.has_homestead_upgrade(&"arcane_study")
	_has_gallery = gs.has_homestead_upgrade(&"gallery_wing")
	_has_ember_lamp = bool(gs.flags.get("ember_lantern_crafted", false))
	_has_rug = gs.has_homestead_upgrade(&"cozy_rug")
	_has_plant = gs.has_homestead_upgrade(&"potted_plant")
	_has_hearth_lantern = gs.has_homestead_upgrade(&"hearth_lantern")
	_has_trophy_rack = gs.has_homestead_upgrade(&"trophy_rack")
	_update_process_state()

	_spawn_wardrobe_spot()
	_spawn_home_build_spot()
	_spawn_ember_lamp_spot()
	if _has_workshop:
		_spawn_workshop_station()
	if _has_kitchen:
		_spawn_kitchen_decor()
	if _has_study:
		_spawn_study_station()
	if _has_gallery:
		_spawn_gallery_ladder()
	if _has_plant:
		_spawn_decor_sprite("DecorPottedPlant", PLANT_TEX, Vector2(214.0, 174.0))
	if _has_hearth_lantern:
		_spawn_decor_sprite("DecorHearthLantern", LANTERN_TEX, Vector2(216.0, 74.0))
	if _has_trophy_rack:
		_spawn_decor_sprite("DecorTrophyRack", TROPHY_TEX, Vector2(182.0, 76.0))
	_spawn_visiting_ally(gs)
	queue_redraw()
	if _glow_overlay != null and is_instance_valid(_glow_overlay):
		_glow_overlay.queue_redraw()


func _spawn_decor_sprite(node_name: String, tex: Texture2D, pos: Vector2) -> void:
	var spr: Sprite2D = Sprite2D.new()
	spr.name = node_name
	spr.texture = tex
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.position = pos
	add_child(spr)


func _spawn_home_build_spot() -> void:
	var ia: Interactable = Interactable.new()
	ia.name = "HomeBuildSpot"
	ia.position = Vector2(194.0, 188.0)
	ia.prompt_key = "Bangun & Dekorasi Rumah [E]"
	ia.collision_layer = 64
	ia.collision_mask = 0
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 16.0
	cs.shape = sh
	ia.add_child(cs)
	var board_spr: Sprite2D = Sprite2D.new()
	board_spr.texture = BOX_TEX
	board_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	board_spr.position = Vector2(0.0, -4.0)
	ia.add_child(board_spr)
	ia.interacted.connect(_on_open_home_build)
	add_child(ia)


func _on_open_home_build(_by: Node) -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sm: StoryManager = StoryManager.ref
	if gs == null or sm == null or sm._busy:
		return
	HitStop.cancel()
	var comfort_lv: int = gs.home_comfort_level()
	var all_opts: Array[Dictionary] = []
	for u: Dictionary in HomesteadDatabase.UPGRADES:
		var uid: StringName = u["id"] as StringName
		if gs.has_homestead_upgrade(uid):
			continue
		var can_b: bool = HomesteadDatabase.can_build(gs.inventory, gs.gold, gs.homestead_upgrades, uid)
		var mark: String = "[Siap] " if can_b else ""
		var cost_txt: String = HomesteadDatabase.format_cost(gs.inventory, u)
		all_opts.append({
			"id": String(uid),
			"label": "%s%s (+%d Nyaman) - %s" % [mark, HomesteadDatabase.display_name(u), int(u.get("comfort", 1)), cost_txt],
		})
	if all_opts.is_empty():
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Rumah Arka sudah lengkap. Level Kenyamanan: Lv.%d." % comfort_lv)
		_show_home_notes(gs, comfort_lv, "Semua perabot sudah terpasang. Tidak ada lagi yang perlu dibeli, tinggal dirawat dan ditinggali.")
		return
	const PAGE_SIZE: int = 3
	var total_pages: int = maxi(1, ceili(float(all_opts.size()) / float(PAGE_SIZE)))
	var page: int = 0
	var picked: String = ""
	while true:
		var start_i: int = page * PAGE_SIZE
		var end_i: int = mini(all_opts.size(), start_i + PAGE_SIZE)
		var page_opts: Array[Dictionary] = []
		for idx: int in range(start_i, end_i):
			page_opts.append(all_opts[idx])
		if total_pages > 1:
			if page + 1 < total_pages:
				page_opts.append({"id": "__next__", "label": "Halaman Berikutnya (%d/%d) ->" % [page + 2, total_pages]})
			else:
				page_opts.append({"id": "__prev__", "label": "<- Kembali ke Halaman 1"})
		page_opts.append({"id": NOTES_OPTION_ID, "label": "Catatan Rumah & Pengrajin"})
		page_opts.append({"id": "cancel", "label": "Tutup"})
		var title_page: String = (
			"Bangun & Dekorasi Rumah (Lv.%d · Hal %d/%d)" % [comfort_lv, page + 1, total_pages]
			if total_pages > 1
			else "Bangun & Dekorasi Rumah (Nyaman Lv.%d)" % comfort_lv
		)
		picked = await sm.prompt_story_choice(title_page, page_opts)
		if picked == "__next__":
			page = mini(total_pages - 1, page + 1)
			continue
		if picked == "__prev__":
			page = 0
			continue
		break
	if picked.is_empty() or picked == "cancel":
		return
	if picked == NOTES_OPTION_ID:
		_show_home_notes(gs, comfort_lv, "")
		return
	var picked_id: StringName = StringName(picked)
	if gs.build_homestead_upgrade(picked_id):
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"forge_hit")
		var new_lv: int = gs.home_comfort_level()
		var built_u: Dictionary = HomesteadDatabase.get_upgrade(picked_id)
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(
				"%s terpasang! Kenyamanan Rumah naik ke Lv.%d, tidur untuk Rested Buff baru." % [
					HomesteadDatabase.display_name(built_u),
					new_lv,
				]
			)
		_show_build_story(built_u, new_lv)
	else:
		var u_fail: Dictionary = HomesteadDatabase.get_upgrade(picked_id)
		var toast_fail: String = format_missing_upgrade_toast(gs.inventory, u_fail)
		if EventsBus.ref != null and not toast_fail.is_empty():
			EventsBus.ref.notification_requested.emit(toast_fail)
		_open_board_dialogue(
			StringName("home_missing_%s" % String(picked_id)),
			build_missing_upgrade_lines(gs.inventory, u_fail)
		)


## Menyusun pesan toast ringkas beserta hingga 2 petunjuk asal bahan saat pembangunan perabot gagal.
static func format_missing_upgrade_toast(inv: Dictionary, u: Dictionary) -> String:
	if u.is_empty():
		return ""
	var base_msg: String = "Bahan/Emas kurang untuk %s (%s)." % [
		HomesteadDatabase.display_name(u),
		HomesteadDatabase.format_cost(inv, u),
	]
	var need: Dictionary = u.get("ingredients", {}) as Dictionary
	var hint_txt: String = ItemDatabase.missing_ingredients_hint(inv, need, 2)
	if hint_txt.is_empty():
		return base_msg
	return "%s %s" % [base_msg, hint_txt.replace("\n", " · ")]


static func decor_commodity_note(uid: StringName) -> String:
	return str(DECOR_COMMODITY_NOTES.get(uid, ""))


## Menyusun baris dialog Papan Rumah berisi rincian biaya & petunjuk lokasi bahan yang masih kurang.
static func build_missing_upgrade_lines(inv: Dictionary, u: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	if u.is_empty():
		return lines
	lines.append(
		"Bahan/Emas kurang untuk %s (%s)." % [
			HomesteadDatabase.display_name(u),
			HomesteadDatabase.format_cost(inv, u),
		]
	)
	var need: Dictionary = u.get("ingredients", {}) as Dictionary
	var hint_txt: String = ItemDatabase.missing_ingredients_hint(inv, need, 2)
	if not hint_txt.is_empty():
		for h_line: String in hint_txt.split("\n", false):
			var clean_line: String = h_line.strip_edges()
			if not clean_line.is_empty():
				lines.append(clean_line)
	var uid: StringName = u.get("id", &"") as StringName
	var decor_hint: String = decor_commodity_note(uid)
	if not decor_hint.is_empty():
		lines.append(decor_hint)
	return lines


## Baris catatan rumah: suasana kenyamanan + catatan pengrajin setiap perabot yang sudah terpasang.
static func home_note_lines(built: Array[StringName], comfort_lv: int, opening: String = "") -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	if not opening.is_empty():
		lines.append(opening)
	lines.append("%s (Kenyamanan Lv.%d)" % [HomesteadDatabase.comfort_mood_text(comfort_lv), comfort_lv])
	var noted: int = 0
	var decor_built: int = 0
	for u: Dictionary in HomesteadDatabase.UPGRADES:
		var uid: StringName = u["id"] as StringName
		if not built.has(uid):
			continue
		var note: String = HomesteadDatabase.craftsman_note(u)
		if note.is_empty():
			continue
		var extra_decor: String = decor_commodity_note(uid)
		if not extra_decor.is_empty():
			decor_built += 1
			lines.append("%s: %s %s" % [HomesteadDatabase.display_name(u), note, extra_decor])
		else:
			lines.append("%s: %s" % [HomesteadDatabase.display_name(u), note])
		noted += 1
	if noted == 0:
		lines.append(EMPTY_HOME_NOTE)
	elif decor_built < DECOR_COMMODITY_NOTES.size():
		lines.append(DECOR_COMMODITY_OVERVIEW)
	return lines


## Baris cerita saat satu perabot selesai dipasang: catatan pengrajin + suasana rumah terbaru.
static func build_story_lines(u: Dictionary, comfort_lv: int) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	var note: String = HomesteadDatabase.craftsman_note(u)
	if not note.is_empty():
		lines.append(note)
	var uid: StringName = u.get("id", &"") as StringName
	var extra_decor: String = decor_commodity_note(uid)
	if not extra_decor.is_empty():
		lines.append(extra_decor)
	lines.append("%s (Kenyamanan Lv.%d)" % [HomesteadDatabase.comfort_mood_text(comfort_lv), comfort_lv])
	return lines


func _show_home_notes(gs: GameStateStore, comfort_lv: int, opening: String) -> void:
	_open_board_dialogue(&"home_build_notes", home_note_lines(gs.homestead_upgrades, comfort_lv, opening))


func _show_build_story(u: Dictionary, comfort_lv: int) -> void:
	if u.is_empty():
		return
	_open_board_dialogue(StringName("home_built_%s" % String(u.get("id", &""))), build_story_lines(u, comfort_lv))


func _open_board_dialogue(dlg_id: StringName, lines: PackedStringArray) -> void:
	if lines.is_empty() or EventsBus.ref == null:
		return
	if DialogueBox.ref == null or DialogueBox.ref.is_open():
		return
	var sm: StoryManager = StoryManager.ref
	if sm != null and sm.headless_fast_mode:
		return
	HitStop.cancel()
	var dlg: DialogueData = DialogueData.new()
	dlg.id = dlg_id
	dlg.speaker_key = BOARD_SPEAKER
	dlg.line_keys = lines
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = "Nyaman Lv.%d" % GameStateStore.ref.home_comfort_level() if GameStateStore.ref != null else ""
	EventsBus.ref.dialogue_requested.emit(dlg)


func _spawn_wardrobe_spot() -> void:
	var ia: Interactable = Interactable.new()
	ia.name = "HomeWardrobeSpot"
	ia.position = Vector2(98.0, 71.0)
	ia.prompt_key = "prompt_home_wardrobe"
	ia.collision_layer = 64
	ia.collision_mask = 0
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 12.0
	cs.shape = sh
	ia.add_child(cs)
	ia.interacted.connect(_on_toggle_outfit)
	add_child(ia)


func _on_toggle_outfit(_by: Node) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var presets: Array[Dictionary] = GameStateStore.HERO_PRESETS
	var cur_idx: int = 0
	for i: int in presets.size():
		if (presets[i]["id"] as StringName) == gs.hero_preset_id:
			cur_idx = i
			break
	var next_idx: int = (cur_idx + 1) % maxi(1, presets.size())
	var next_preset: Dictionary = presets[next_idx]
	var next_id: StringName = next_preset["id"] as StringName
	if next_id == GameStateStore.DEFAULT_HERO_PRESET:
		gs.skin_id = &"mc2"
	gs.set_hero_preset(next_id)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"heal")
	var hero_name: String = str(next_preset.get("name", "Arka Asli"))
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_outfit_changed") % hero_name)


func _spawn_ember_lamp_spot() -> void:
	if _has_ember_lamp:
		var high_q: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
		var lamp: Sprite2D = Sprite2D.new()
		lamp.name = "EmberJarLamp"
		lamp.texture = EMBER_CORE_TEX
		lamp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		lamp.position = Vector2(62.0, 61.0)
		lamp.material = _get_ember_shimmer_material() if high_q else null
		_ember_lamp_sprite = lamp
		add_child(lamp)

	var ia: Interactable = Interactable.new()
	ia.name = "HomeEmberLampSpot"
	ia.position = Vector2(62.0, 68.0)
	ia.prompt_key = "prompt_home_ember_lamp_lit" if _has_ember_lamp else "prompt_home_ember_lamp"
	if not _has_ember_lamp:
		var gs_cur: GameStateStore = GameStateStore.ref
		var has_core: bool = gs_cur != null and InventoryLogic.count_item(gs_cur.inventory, &"ember_core") >= 1
		var core_hint: String = ItemDatabase.source_hint_for(&"ember_core")
		if not has_core and not core_hint.is_empty():
			ia.dynamic_prompt = "[E] Rakit Lampu Bara (Cari %s: %s)" % [
				ItemDatabase.display_name(&"ember_core"),
				core_hint,
			]
	ia.collision_layer = 64
	ia.collision_mask = 0
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 12.0
	cs.shape = sh
	ia.add_child(cs)
	ia.interacted.connect(_on_interact_ember_lamp)
	add_child(ia)


func _on_interact_ember_lamp(_by: Node) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if bool(gs.flags.get("ember_lantern_crafted", false)):
		gs.stamina = minf(gs.max_stamina, gs.stamina + 25.0)
		if gs.has_status(&"freeze"):
			gs.clear_status(&"freeze")
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"heal")
		if EventsBus.ref != null:
			EventsBus.ref.player_stats_changed.emit()
			EventsBus.ref.notification_requested.emit(tr("msg_ember_lamp_warmth"))
		return
	if InventoryLogic.count_item(gs.inventory, &"ember_core") < 1:
		var core_name: String = ItemDatabase.display_name(&"ember_core")
		var core_hint: String = ItemDatabase.source_hint_for(&"ember_core")
		var msg: String = "Butuh 1 %s untuk merakit Lampu Toples Bara." % core_name
		if not core_hint.is_empty():
			msg = "%s Cari %s: %s." % [msg, core_name, core_hint]
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(msg)
		return
	if not InventoryLogic.remove_item(gs.inventory, &"ember_core", 1):
		return
	gs.craft_count += 1
	gs.set_flag(&"ember_lantern_crafted", true)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"chest")
	if EventsBus.ref != null:
		EventsBus.ref.inventory_changed.emit()
		EventsBus.ref.homestead_changed.emit()
		EventsBus.ref.notification_requested.emit(tr("msg_ember_lantern_built"))


func _spawn_workshop_station() -> void:
	var box_spr: Sprite2D = Sprite2D.new()
	box_spr.name = "WorkshopToolbox"
	box_spr.texture = BOX_TEX
	box_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	box_spr.position = Vector2(22.0, 61.0)
	add_child(box_spr)

	var ia: Interactable = Interactable.new()
	ia.name = "HomeWorkshopSpot"
	ia.position = Vector2(28.0, 62.0)
	ia.prompt_key = "prompt_home_workshop"
	ia.collision_layer = 64
	ia.collision_mask = 0
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 13.0
	cs.shape = sh
	ia.add_child(cs)
	ia.interacted.connect(func(_by: Node) -> void:
		HitStop.cancel()
		if EventsBus.ref != null:
			EventsBus.ref.forge_craft_requested.emit()
	)
	add_child(ia)


func _spawn_kitchen_decor() -> void:
	var jar: Sprite2D = Sprite2D.new()
	jar.name = "KitchenSpiceRack"
	jar.texture = HONEY_TEX
	jar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	jar.position = Vector2(44.0, 61.0)
	add_child(jar)


func _spawn_study_station() -> void:
	var high_q: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_study_crystal = Sprite2D.new()
	_study_crystal.name = "StudyFocusCrystal"
	_study_crystal.texture = SHARD_TEX
	_study_crystal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_study_crystal.position = Vector2(68.0, 30.0)
	_study_crystal.material = _get_study_shimmer_material() if high_q else null
	add_child(_study_crystal)

	var ia: Interactable = Interactable.new()
	ia.name = "HomeArcaneStudySpot"
	ia.position = Vector2(68.0, 48.0)
	ia.prompt_key = "prompt_home_study"
	ia.collision_layer = 64
	ia.collision_mask = 0
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 13.0
	cs.shape = sh
	ia.add_child(cs)
	ia.interacted.connect(func(_by: Node) -> void:
		HitStop.cancel()
		if EventsBus.ref != null:
			EventsBus.ref.arcane_study_requested.emit()
	)
	add_child(ia)


func _spawn_gallery_ladder() -> void:
	# Tangga loteng asli sudah tergambar pada home_bg.png (pojok kanan atas, x~247..262, y~24..62).
	# Sprite lama prop_loft_ladder.png (tata letak lama di x=81 menimpa jendela kiri) tetap ada sebagai node
	# kompatibilitas tes tetapi disembunyikan agar tidak menggandakan tangga.
	var lad: Sprite2D = Sprite2D.new()
	lad.name = "HomeLoftLadder"
	lad.texture = LOFT_LADDER_TEX
	lad.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lad.centered = false
	lad.position = Vector2(81.0, 10.0)
	lad.z_index = -1
	lad.visible = false
	add_child(lad)

	# Portal di kaki tangga (menempel dinding utara y=62, tepat di atas spawn from_gallery (254,72):
	# jarak aman 2 px agar kembali dari loteng tidak langsung memicu portal lagi).
	var p: Portal = Portal.new()
	p.name = "ToGallery"
	p.position = Vector2(254.0, 60.0)
	p.collision_layer = 0
	p.collision_mask = 2
	p.target_map = "res://maps/interiors/home_gallery.tscn"
	p.target_spawn_id = &"default"
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: RectangleShape2D = RectangleShape2D.new()
	sh.size = Vector2(14.0, 8.0)
	cs.shape = sh
	p.add_child(cs)
	var fx: DoorThresholdFx = DoorThresholdFx.new()
	p.add_child(fx)
	add_child(p)


static func _canonical_ally_outfit_key(aid_str: String) -> String:
	if aid_str.is_empty():
		return ""
	if not aid_str.contains("_") and aid_str[0] == aid_str[0].to_upper():
		return aid_str
	var parts: PackedStringArray = aid_str.split("_", false)
	var out: String = ""
	for part: String in parts:
		if part.is_empty():
			continue
		out += part[0].to_upper() + part.substr(1)
	return out


func _spawn_visiting_ally(gs: GameStateStore) -> void:
	var ally: Dictionary = BondDatabase.best_visiting_ally(gs.npc_bonds)
	if ally.is_empty():
		return
	var ps: PackedScene = ResourceLoader.load(NPC_SCENE_PATH) as PackedScene
	if ps == null:
		return
	var guest: NpcActor = ps.instantiate() as NpcActor
	if guest == null:
		return
	var aid_str: String = String(ally["id"])
	guest.name = "HomeAllyVisitor"
	guest.v2_outfit_key_override = _canonical_ally_outfit_key(aid_str)
	guest.position = Vector2(84.0, 76.0)
	guest.facing_dir = "left"
	guest.is_tavern_guest = true
	guest.npc_name_key = str(ally["name_key"])
	guest.rig_skin = str(ally.get("rig_skin", ""))
	var sp_path: String = str(ally.get("sprite_path", ""))
	if not sp_path.is_empty() and ResourceLoader.exists(sp_path):
		guest.sprite_sheet = ResourceLoader.load(sp_path) as Texture2D
	gs.flags["met_" + guest.npc_name_key] = true

	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("home_visit_" + aid_str.to_lower())
	dlg.speaker_key = guest.npc_name_key
	dlg.line_keys = PackedStringArray([str(ally["visit_line_key"])])
	guest.dialogue = dlg
	add_child(guest)

	if guest.interactable != null:
		var gift_id: StringName = ally["daily_gift"] as StringName
		var name_k: String = guest.npc_name_key
		guest.interactable.interacted.connect(func(_by: Node) -> void:
			_try_grant_visitor_care_pack(aid_str, name_k, gift_id)
		)


static func compute_care_pack_window(world_day: int, world_hour: float, play_time_sec: float) -> int:
	var safe_hour: float = world_hour if is_finite(world_hour) else 0.0
	var safe_play_sec: float = play_time_sec if is_finite(play_time_sec) else 0.0
	var day_idx: int = maxi(1, world_day)
	var block_idx: int = clampi(int(floorf(fposmod(safe_hour, 24.0) / 8.0)), 0, 2)
	var rt_slot: int = int(floorf(maxf(0.0, safe_play_sec) / 300.0))
	return (day_idx * 3 + block_idx) * 10000 + rt_slot


func _try_grant_visitor_care_pack(aid_str: String, name_key: String, gift_id: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var slot_key: String = "home_pack_%s" % aid_str
	var cur_window: int = compute_care_pack_window(gs.world_day, gs.world_hour, gs.play_time_sec)
	var prev_window: int = int(gs.flags.get(slot_key, -999))
	if cur_window == prev_window:
		return
	gs.flags[slot_key] = cur_window
	gs.add_item(gift_id, 1)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"chest")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(
			tr("msg_ally_home_gift") % [tr(name_key), ItemDatabase.display_name(gift_id)]
		)
