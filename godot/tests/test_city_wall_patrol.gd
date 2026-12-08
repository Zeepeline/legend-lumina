extends SceneTree
## Regresi & kontrak visual untuk sistem CityWallPatrolRig di seluruh 5 distrik kota
## (kgate, kpasar, kpermukiman, kakademi, kbawah): penempatan dek tembok horisontal,
## vertikal, dan atas Gatehouse, oklusi merlon depan, pergerakan patroli, lentera
## malam, idempotensi, & nol kebocoran sinyal.

const CITY_DISTRICTS: Array[StringName] = [
	&"kgate",
	&"kpasar",
	&"kpermukiman",
	&"kakademi",
	&"kbawah",
]

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	TranslationServer.set_locale("id")
	_test_merlon_mask_pixel_contract()
	_test_all_city_districts_wall_patrols()
	print_rich("[b]=== test_city_wall_patrol: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _conn_snapshot(eb: EventsBus) -> Dictionary:
	return {
		"tod": eb.time_of_day_changed.get_connections().size(),
		"qual": eb.visual_quality_changed.get_connections().size() if eb.has_signal(&"visual_quality_changed") else 0,
	}


func _test_merlon_mask_pixel_contract() -> void:
	for p: String in [
		"res://assets/art/buildings/sp_b_citywall_h.png",
		"res://assets/art/buildings/sp_b_citywall_l.png",
		"res://assets/art/buildings/sp_b_citywall_r.png",
	]:
		var tex: Texture2D = ResourceLoader.load(p) as Texture2D
		_check(tex != null, "Tekstur tembok dimuat: %s" % p)
		if tex == null:
			continue
		var ov_tex: Texture2D = CityWallPatrolRig._get_front_merlon_texture(tex)
		_check(ov_tex != null, "Overlay merlon dibuat: %s" % p)
		if ov_tex == null:
			continue
		var img: Image = ov_tex.get_image()
		_check(img != null and img.get_width() == tex.get_width() and img.get_height() == 19, "%s overlay berdimensi %dx19" % [p, tex.get_width()])
		if img == null:
			continue
		_check(img.get_pixel(12, 4).a > 0.9, "%s merlon (12,4) solid menutupi kaki" % p)
		_check(img.get_pixel(26, 4).a < 0.05, "%s celah antar-merlon (26,4) transparan" % p)
		_check(img.get_pixel(26, 13).a > 0.9, "%s bibir parapet bawah (26,13) solid" % p)


func _test_all_city_districts_wall_patrols() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var eb: EventsBus = EventsBus.ref
	_check(gs != null and eb != null, "Autoload siap untuk uji patroli tembok kota")
	if gs == null or eb == null:
		return

	gs.reset()
	gs.visual_quality_high = true
	gs.world_hour = 10.0
	var before: Dictionary = _conn_snapshot(eb)

	var expected_min_guards: Dictionary = {
		&"kgate": 7,
		&"kpasar": 2,
		&"kpermukiman": 6,
		&"kakademi": 8,
		&"kbawah": 5,
	}

	for rid: StringName in CITY_DISTRICTS:
		var path: String = "res://maps/%s.tscn" % String(rid)
		var ps: PackedScene = ResourceLoader.load(path) as PackedScene
		_check(ps != null, "%s dapat dimuat" % path)
		if ps == null:
			continue

		var cmap: Node2D = ps.instantiate() as Node2D
		root.add_child(cmap)
		WorldEnvBinder.attach_to_region(cmap, rid)
		var first_count: int = cmap.get_node_or_null(^"CityWallPatrolRig").get_guard_count() if cmap.get_node_or_null(^"CityWallPatrolRig") != null else -1
		WorldEnvBinder.attach_to_region(cmap, rid)

		var rig: CityWallPatrolRig = cmap.get_node_or_null(^"CityWallPatrolRig") as CityWallPatrolRig
		_check(rig != null, "%s terikat CityWallPatrolRig" % String(rid))
		if rig == null:
			root.remove_child(cmap)
			cmap.free()
			continue

		var min_g: int = int(expected_min_guards.get(rid, 2))
		_check(rig.get_guard_count() >= min_g, "%s memiliki >= %d penjaga tembok (got %d)" % [String(rid), min_g, rig.get_guard_count()])
		_check(rig.get_guard_count() == first_count, "%s idempoten saat attach_to_region dipanggil ulang" % String(rid))
		_check(rig.get_merlon_overlay_count() > 0, "%s memasang WallMerlonMask (%d)" % [String(rid), rig.get_merlon_overlay_count()])

		var ysorted: Node2D = cmap.get_node_or_null(^"YSorted") as Node2D
		var towers: Array[Vector2] = []
		var gatehouses: Array[Vector2] = []
		var h_walls: Array[Vector2] = []
		var masks: Array[Node2D] = []
		if ysorted != null:
			for ch: Node in ysorted.get_children():
				if not (ch is Node2D):
					continue
				var n2: Node2D = ch as Node2D
				var nm: String = String(n2.name)
				if nm.begins_with("WallMerlonMask_"):
					masks.append(n2)
					continue
				var spr: Sprite2D = n2.get_node_or_null(^"Sprite2D") as Sprite2D
				if spr == null or spr.texture == null:
					continue
				var tp: String = spr.texture.resource_path.to_lower()
				if tp.contains("sp_b_citywall_tower"):
					towers.append(n2.position)
				elif tp.contains("sp_b_gatehouse"):
					gatehouses.append(n2.position)
				elif tp.contains("sp_b_citywall_h") or tp.contains("sp_b_citywall_l") or tp.contains("sp_b_citywall_r"):
					h_walls.append(n2.position)

		# Uji siang padam, malam menyala
		rig.set_preview_hour(10.0)
		var day_states: Array[Dictionary] = rig.get_guard_states()
		var any_day_lit: bool = false
		for st: Dictionary in day_states:
			if bool(st["lantern_on"]):
				any_day_lit = true
		_check(not any_day_lit, "%s seluruh lentera patroli padam saat siang 10:00" % String(rid))

		rig.set_preview_hour(22.0)
		var night_states: Array[Dictionary] = rig.get_guard_states()
		var all_night_lit: bool = true
		for st: Dictionary in night_states:
			if not bool(st["lantern_on"]):
				all_night_lit = false
		_check(all_night_lit, "%s seluruh lentera patroli menyala saat malam 22:00" % String(rid))

		# Majukan patroli selama 18 dtk & pastikan pergerakan, state walk+watch, tanpa celah gerbang / menara
		var pos_0: Array[Vector2] = []
		for st: Dictionary in night_states:
			pos_0.append(st["feet_world_pos"] as Vector2)

		var saw_walk: bool = false
		var saw_watch: bool = false
		var gate_gap_violation: bool = false
		var tower_violation: bool = false
		var overlay_ysort_bad: bool = false
		var guard_ysort_bad: bool = false

		for _step: int in 120:
			rig.step_patrol(0.15)
			var cur_states: Array[Dictionary] = rig.get_guard_states()
			for st: Dictionary in cur_states:
				var state_nm: String = str(st["state"])
				if state_nm == "walk":
					saw_walk = true
				elif state_nm == "watch":
					saw_watch = true
				var kind: String = str(st["kind"])
				var ap: Vector2 = st["anchor_pos"] as Vector2
				var fp: Vector2 = st["feet_world_pos"] as Vector2
				if rid == &"kakademi" and kind == "h" and ap.y > 950.0:
					if ap.x > 640.0 and ap.x < 768.0:
						gate_gap_violation = true
				if kind == "h":
					var found_pair_mask: bool = false
					for msk: Node2D in masks:
						if absf(msk.position.y - (ap.y + 0.5)) <= 0.2:
							found_pair_mask = true
							if not (ap.y < msk.position.y):
								overlay_ysort_bad = true
					if not found_pair_mask:
						guard_ysort_bad = true
					for hw: Vector2 in h_walls:
						if absf(hw.y - (ap.y - 0.5)) <= 2.0 and not (hw.y < ap.y):
							guard_ysort_bad = true
					for tw: Vector2 in towers:
						if absf(tw.y - (ap.y - 0.5)) <= 36.0 and absf(tw.x - ap.x) < 62.0:
							tower_violation = true
				elif kind == "v":
					for tw: Vector2 in towers:
						if absf(tw.x - fp.x) <= 36.0 and tw.y > fp.y - 12.0 and (tw.y - 176.0) < fp.y:
							tower_violation = true
				elif kind == "gate":
					var matched_gh: bool = false
					for gh: Vector2 in gatehouses:
						if absf(ap.y - (gh.y - 1.0)) <= 0.5 and absf(fp.y - (gh.y - 146.0)) <= 1.0 and absf(ap.x - gh.x) <= 30.0:
							matched_gh = true
					if not matched_gh:
						guard_ysort_bad = true

		var moved_any: bool = false
		var end_states: Array[Dictionary] = rig.get_guard_states()
		for gi: int in mini(pos_0.size(), end_states.size()):
			var fp_end: Vector2 = end_states[gi]["feet_world_pos"] as Vector2
			if fp_end.distance_to(pos_0[gi]) > 8.0:
				moved_any = true
				break

		_check(moved_any, "%s penjaga benar-benar bergerak menyusuri tembok" % String(rid))
		_check(saw_walk and saw_watch, "%s mengalami fase jalan (walk) & berjaga (watch)" % String(rid))
		_check(not gate_gap_violation, "%s 0 penjaga melintasi celah gerbang terbuka" % String(rid))
		_check(not tower_violation, "%s 0 penjaga menabrak menara sudut/gerbang" % String(rid))
		_check(not overlay_ysort_bad and not guard_ysort_bad, "%s urutan Y-sort wall < guard < merlon_mask benar" % String(rid))

		if rid == &"kgate":
			var has_gatehouse_guard: bool = false
			for st: Dictionary in end_states:
				if str(st["kind"]) == "gate":
					has_gatehouse_guard = true
			_check(has_gatehouse_guard, "kgate menempatkan penjaga di benteng atas Gatehouse")

		root.remove_child(cmap)
		cmap.free()

	var after: Dictionary = _conn_snapshot(eb)
	_check(int(after["tod"]) == int(before["tod"]), "0 signal leak time_of_day_changed (%d vs %d)" % [int(after["tod"]), int(before["tod"])])
	_check(int(after["qual"]) == int(before["qual"]), "0 signal leak visual_quality_changed (%d vs %d)" % [int(after["qual"]), int(before["qual"])])
