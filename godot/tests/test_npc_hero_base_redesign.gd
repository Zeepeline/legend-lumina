extends SceneTree
## Suite pengujian otomatis headless untuk Fitur 5:
## Redesain 29 skin NPC ramah non-knight ke Base Model Hero Terbaru (`WORLD_SCALE = 0.80`),
## keutuhan penuh 2 skin ksatria (`knight_v7_2` & `brute_knight_v7`), serta muat peta & potret.

const NON_KNIGHT_SKINS: Array[String] = [
	"acad_student_f_v7",
	"acad_student_m_v7",
	"archbishop_v7",
	"archivist_v7",
	"auctioneer_v7",
	"brawler_hulking_v7",
	"city_citizen_f_v7",
	"city_citizen_m_v7",
	"city_smith_v7",
	"city_worker_v7",
	"elder_bram_v7",
	"farmer_v7",
	"frost_warden_v7",
	"healer_sage_v7",
	"hermit_swamp_v7",
	"mage_v7",
	"mercenary_capt_v7",
	"merchant_stout_v7",
	"noble_tall_v7",
	"outlander_f_v7",
	"pengelana_v7",
	"priest_light_v7",
	"ranger_v7",
	"smith_heavy_v7",
	"village_folk_f_v7",
	"village_folk_m_v7",
	"village_guard_v7",
	"village_matron_v7",
	"villager_petite_v7",
]

const COMBAT_NPC_SKINS: Array[String] = [
	"brawler_hulking_v7",
	"farmer_v7",
	"mage_v7",
	"merchant_stout_v7",
	"noble_tall_v7",
	"pengelana_v7",
	"ranger_v7",
	"smith_heavy_v7",
	"villager_petite_v7",
]

const EXPECTED_DIRS: Array[String] = ["S", "SW", "W", "NW", "N", "NE", "E", "SE"]
const CITY_AND_VILLAGE_MAPS: Array[String] = [
	"res://maps/village.tscn",
	"res://maps/kgate.tscn",
	"res://maps/kpasar.tscn",
	"res://maps/kakademi.tscn",
	"res://maps/kbawah.tscn",
	"res://maps/kpermukiman.tscn",
]

var _passed: int = 0
var _failed: int = 0
var _started: bool = false
var _finished: bool = false


func _process(_delta: float) -> bool:
	if _finished:
		return true
	if not _started:
		_started = true
		call_deferred(&"_run_all")
	return false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]NPC_HERO_BASE FAIL: %s[/color]" % msg)


func _load_res(path: String) -> Resource:
	return ResourceLoader.load(path)


func _load_json(path: String) -> Dictionary:
	var fa: FileAccess = FileAccess.open(path, FileAccess.READ)
	if fa == null:
		return {}
	var txt: String = fa.get_as_text()
	fa.close()
	var parsed: Variant = JSON.parse_string(txt)
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await process_frame

	await _test_29_npc_skins_and_knights()
	await _test_live_maps_and_npc_actors()

	print_rich(
		"[color=cyan]TEST_NPC_HERO_BASE_REDESIGN: %d lolos, %d gagal[/color]" % [_passed, _failed]
	)
	_finished = true
	quit(1 if _failed > 0 else 0)


func _count_opaque_in_rect(tex: Texture2D, rect: Rect2) -> int:
	if tex == null:
		return 0
	var img: Image = tex.get_image()
	if img == null:
		return 0
	var rx: int = int(rect.position.x)
	var ry: int = int(rect.position.y)
	var rw: int = int(rect.size.x)
	var rh: int = int(rect.size.y)
	var iw: int = img.get_width()
	var ih: int = img.get_height()
	if rx < 0 or ry < 0 or rx + rw > iw or ry + rh > ih:
		return 0
	var count: int = 0
	for y: int in range(ry, ry + rh):
		for x: int in range(rx, rx + rw):
			if img.get_pixel(x, y).a > 0.1:
				count += 1
	return count


func _test_29_npc_skins_and_knights() -> void:
	var pkr_path: String = "res://systems/player/pixel_kit_rig.tscn"
	var pkr_scene: PackedScene = _load_res(pkr_path) as PackedScene
	_assert(pkr_scene != null, "pixel_kit_rig.tscn bisa dimuat")
	if pkr_scene == null:
		return

	var pkr: PixelKitRig = pkr_scene.instantiate() as PixelKitRig
	root.add_child(pkr)
	await process_frame

	for skin_id: String in NON_KNIGHT_SKINS:
		var base_dir: String = "res://assets/rig/%s" % skin_id
		var sheet_path: String = "%s/sheet.png" % base_dir
		var combat_path: String = "%s/combat.png" % base_dir
		var meta_path: String = "%s/anim_meta.json" % base_dir

		_assert(FileAccess.file_exists(sheet_path), "%s: sheet.png ada" % skin_id)
		_assert(FileAccess.file_exists(meta_path), "%s: anim_meta.json ada" % skin_id)

		var meta: Dictionary = _load_json(meta_path)
		_assert(not meta.is_empty(), "%s: anim_meta.json valid" % skin_id)
		var cell: int = int(meta.get("cell", 0))
		var feet_y: int = int(meta.get("feet_y", -1))
		var head_top: int = int(meta.get("head_top", -1))
		var vh: int = feet_y - head_top
		var sit_y: float = float(meta.get("sit_seat_y", -1.0))
		var dirs_raw: Variant = meta.get("dirs", [])
		var dirs_arr: Array = dirs_raw as Array if dirs_raw is Array else []

		_assert(cell == 88, "%s: cell == 88 (dapat %d)" % [skin_id, cell])
		_assert(feet_y >= 70 and feet_y <= 72, "%s: feet_y 70..72 (dapat %d)" % [skin_id, feet_y])
		_assert(vh >= 30 and vh <= 45, "%s: visual_height 30..45 (dapat %d)" % [skin_id, vh])
		_assert(sit_y >= 60.0 and sit_y <= 70.0, "%s: sit_seat_y 60..70 (dapat %.1f)" % [skin_id, sit_y])
		_assert(dirs_arr.size() == 8, "%s: memiliki 8 arah (dapat %d)" % [skin_id, dirs_arr.size()])
		for d_exp: String in EXPECTED_DIRS:
			_assert(dirs_arr.has(d_exp), "%s: memiliki arah %s" % [skin_id, d_exp])

		var sheet_tex: Texture2D = _load_res(sheet_path) as Texture2D
		_assert(sheet_tex != null, "%s: sheet.png termuat" % skin_id)
		if sheet_tex != null:
			var sz: Vector2 = sheet_tex.get_size()
			_assert(sz.x <= 1024.0 and sz.y <= 1024.0, "%s: sheet <= 1024x1024 (%s)" % [skin_id, str(sz)])

		pkr.set_skin(skin_id)
		_assert(pkr.get_cell_size() == 88, "%s: rig cell == 88" % skin_id)
		_assert(pkr.get_visual_height() >= 30.0 and pkr.get_visual_height() <= 45.0, "%s: rig vh 30..45" % skin_id)
		_assert(pkr.get_sit_seat_y() >= 60.0 and pkr.get_sit_seat_y() <= 70.0, "%s: rig sit_seat_y valid" % skin_id)

		var pr: Rect2 = pkr.get_portrait_rect()
		_assert(pr.size == Vector2(22.0, 22.0), "%s: portrait_rect 22x22 (dapat %s)" % [skin_id, str(pr)])
		var p_opaque: int = _count_opaque_in_rect(sheet_tex, pr)
		_assert(p_opaque >= 40, "%s: portrait >= 40 piksel opaque (dapat %d)" % [skin_id, p_opaque])

		for act: String in ["idle", "walk", "run", "chop", "sit"]:
			_assert(pkr.has_action(act), "%s: memiliki aksi %s" % [skin_id, act])

		if COMBAT_NPC_SKINS.has(skin_id):
			_assert(FileAccess.file_exists(combat_path), "%s: combat.png ada" % skin_id)
			var combat_tex: Texture2D = _load_res(combat_path) as Texture2D
			_assert(combat_tex != null, "%s: combat.png termuat" % skin_id)
			if combat_tex != null:
				var csz: Vector2 = combat_tex.get_size()
				_assert(
					csz.x <= 1024.0 and csz.y <= 1024.0,
					"%s: combat.png <= 1024x1024 (%s)" % [skin_id, str(csz)]
				)
			for cact: String in ["jab", "cross", "uppercut", "kick"]:
				_assert(pkr.has_action(cact), "%s: memiliki aksi tempur %s" % [skin_id, cact])

	var knight_heights: Dictionary = {"knight_v7_2": 40.0, "brute_knight_v7": 42.0}
	for kskin: String in knight_heights.keys():
		var expected_vh: float = float(knight_heights[kskin])
		var k_combat: String = "res://assets/rig/%s/combat.png" % kskin
		_assert(FileAccess.file_exists(k_combat), "%s: combat.png utuh" % kskin)
		pkr.set_skin(kskin)
		_assert(
			is_equal_approx(pkr.get_visual_height(), expected_vh),
			"%s: visual_height utuh %.0f (dapat %.0f)" % [kskin, expected_vh, pkr.get_visual_height()]
		)
		for kact: String in ["idle", "walk", "run", "jab", "cross", "uppercut", "kick"]:
			_assert(pkr.has_action(kact), "%s: aksi ksatria %s utuh" % [kskin, kact])

	root.remove_child(pkr)
	pkr.free()


func _test_live_maps_and_npc_actors() -> void:
	for map_path: String in CITY_AND_VILLAGE_MAPS:
		var packed: PackedScene = _load_res(map_path) as PackedScene
		_assert(packed != null, "Peta %s bisa dimuat" % map_path)
		if packed == null:
			continue
		var inst: Node2D = packed.instantiate() as Node2D
		root.add_child(inst)
		await process_frame

		var ysorted: Node = inst.get_node_or_null(^"YSorted")
		_assert(ysorted != null, "%s: node YSorted ada" % map_path)
		var npc_count: int = 0
		if ysorted != null:
			for child: Node in ysorted.get_children():
				if child is NpcActor:
					npc_count += 1
					var npc: NpcActor = child as NpcActor
					var nlabel: String = "%s/%s" % [map_path.get_file(), String(npc.name)]
					_assert(npc.rig_skin != "", "%s: rig_skin tidak kosong" % nlabel)
					_assert(npc._pixel_rig != null, "%s: _pixel_rig terpasang" % nlabel)
					if npc._pixel_rig != null:
						_assert(npc._pixel_rig.get_visual_height() >= 30.0, "%s: vh >= 30" % nlabel)
						var rig_pr: Rect2 = npc._pixel_rig.get_portrait_rect()
						_assert(
							rig_pr.size == Vector2(22.0, 22.0),
							"%s: _pixel_rig.get_portrait_rect() 22x22 (%s)" % [nlabel, str(rig_pr)]
						)
						var ps: Texture2D = npc._get_portrait_sheet()
						var pr: Rect2 = npc._get_portrait_rect()
						_assert(ps != null, "%s: _get_portrait_sheet() valid" % nlabel)
						var dlg_p: AtlasTexture = (
							DialogueBox.portrait_from_sheet(ps, pr) as AtlasTexture
						)
						_assert(
							dlg_p != null and dlg_p.region.size == Vector2(22.0, 22.0),
							"%s: DialogueBox.portrait_from_sheet() 22x22 valid" % nlabel
						)
						if NpcActor.EXCLUSIVE_STORY_SKINS.has(String(npc.name)):
							_assert(
								pr == rig_pr,
								"%s: tokoh eksklusif memakai portrait rig (%s)" % [nlabel, str(pr)]
							)
		_assert(npc_count > 0, "%s: minimal 1 NpcActor aktif (%d)" % [map_path, npc_count])

		root.remove_child(inst)
		inst.free()
		await process_frame
