extends SceneTree
## Pengujian otomatis bangunan & properti kota baru di seluruh 5 distrik Kota Lumina.
## Memverifikasi:
## 1) 8 aset bangunan/struktur baru + 3 varian flip dapat dimuat, memiliki tekstur & kolisi valid,
##    serta jendela bercahaya malam otomatis (NightLightFx) terdeteksi pada bangunan berjendela.
## 2) Seluruh 40 properti kota hasil potongan (assets/art/props/city/) valid dan tidak kosong.
## 3) ArenaHall di kbawah memakai sp_b_arena_hall.png (bukan baling-baling kincir).
## 4) 0 NPC, peti, titik spawn, jadwal NPC, dan titik berhenti NpcLifeSpot terjebak kolisi di 5 distrik kota.

const NEW_BUILDINGS: Array[String] = [
	"wide_townhouse", "wide_townhouse_flip",
	"corner_l_house", "corner_l_house_flip",
	"industrial_row", "industrial_row_flip",
	"arena_hall", "garden_shed", "market_pavilion", "yard_pergola", "covered_well",
]

const LIT_WINDOW_BUILDINGS: Array[String] = [
	"wide_townhouse", "corner_l_house", "industrial_row", "garden_shed",
]

const CITY_DISTRICTS: Array[String] = ["kgate", "kpasar", "kpermukiman", "kakademi", "kbawah"]

const EXPECTED_CITY_PROPS: Array[String] = [
	"barrel", "basket_bread", "basket_empty", "basket_veg", "brass_scales",
	"broom_bucket", "bucket", "butcher_board", "chop_stump", "clay_pots",
	"crate_apples", "crate_closed", "crate_empty", "crate_fruit_open", "crate_veggies",
	"fabric_bolts", "feed_trough", "flowerbox_pink", "flowerbox_white", "flowerbox_yellow",
	"handcart", "hay_bale", "hay_stack", "herb_box", "hitch_post",
	"linen_stack", "meat_rack", "pottery_set", "rope_coil", "sack_closed",
	"sack_grain", "sack_stack", "spice_shelf", "stone_bollard", "tray_bread",
	"tray_fish", "wall_lantern", "water_barrel", "watering_can", "wood_shed",
]

var _passed: int = 0
var _failed: int = 0
var _finished: bool = false


func _process(_delta: float) -> bool:
	if _finished:
		return true
	_run_all()
	_finished = true
	return true


func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL: %s[/color]" % msg)


func _run_all() -> void:
	_test_new_building_prefabs()
	_test_city_prop_textures()
	_test_city_district_integrity()
	if _failed == 0:
		print_rich("[color=green]PASS test_city_buildings_and_props: %d passed, 0 failed.[/color]" % _passed)
		quit(0)
	else:
		print_rich("[color=red]FAIL test_city_buildings_and_props: %d passed, %d failed.[/color]" % [_passed, _failed])
		quit(1)


func _test_new_building_prefabs() -> void:
	for bid: String in NEW_BUILDINGS:
		var path: String = "res://maps/buildings/%s.tscn" % bid
		var ps: PackedScene = ResourceLoader.load(path) as PackedScene
		_check(ps != null, "Prefab bangunan baru dapat dimuat: %s" % path)
		if ps == null:
			continue
		var inst: StaticBody2D = ps.instantiate() as StaticBody2D
		_check(inst != null, "Instansiasi StaticBody2D: %s" % bid)
		if inst == null:
			continue
		var spr: Sprite2D = inst.get_node_or_null("Sprite2D") as Sprite2D
		var col: CollisionShape2D = inst.get_node_or_null("CollisionShape2D") as CollisionShape2D
		_check(spr != null and spr.texture != null, "Tekstur Sprite2D valid: %s" % bid)
		_check(col != null and col.shape != null, "CollisionShape2D valid: %s" % bid)
		if bid in LIT_WINDOW_BUILDINGS and spr != null and spr.texture != null:
			_check(
				NightLightFx.is_lit_building_path(spr.texture.resource_path),
				"NightLightFx mengenali bangunan berjendela malam: %s" % bid
			)
			var wglow: Texture2D = NightLightFx.window_glow_for(spr.texture)
			_check(wglow != null, "NightLightFx mendeteksi kaca jendela malam pada %s" % bid)
		inst.free()


func _test_city_prop_textures() -> void:
	for pid: String in EXPECTED_CITY_PROPS:
		var tpath: String = "res://assets/art/props/city/city_%s.png" % pid
		var tex: Texture2D = ResourceLoader.load(tpath) as Texture2D
		_check(tex != null and tex.get_width() >= 16 and tex.get_height() >= 16, "Tekstur properti kota valid: %s" % pid)


func _test_city_district_integrity() -> void:
	for rid: String in CITY_DISTRICTS:
		var path: String = "res://maps/%s.tscn" % rid
		var ps: PackedScene = ResourceLoader.load(path) as PackedScene
		_check(ps != null, "Peta kota dimuat: %s" % rid)
		if ps == null:
			continue
		var map_root: Node2D = ps.instantiate() as Node2D
		var ysorted: Node2D = map_root.get_node_or_null("YSorted") as Node2D
		_check(ysorted != null, "%s memiliki YSorted" % rid)

		if rid == "kbawah" and ysorted != null:
			var arena: Node = ysorted.get_node_or_null("ArenaHall")
			_check(arena != null, "kbawah memiliki ArenaHall")
			if arena != null:
				var aspr: Sprite2D = arena.get_node_or_null(^"Body/Sprite2D") as Sprite2D
				if aspr == null:
					aspr = arena.get_node_or_null(^"Sprite2D") as Sprite2D
				_check(
					aspr != null and aspr.texture != null and (aspr.texture.resource_path.ends_with("kbw_arena_body.png") or aspr.texture.resource_path.ends_with("sp_b_arena_hall.png")),
					"ArenaHall memakai aset arena resmi (bukan baling-baling kincir)"
				)

		if rid in ["kgate", "kpasar", "kpermukiman", "kbawah"] and ysorted != null:
			var new_prop_cnt: int = 0
			for ch: Node in ysorted.get_children():
				var nm: String = String(ch.name)
				if nm.contains("CityProp_") or nm.contains("Pavilion") or nm.contains("Pergola") or nm.contains("CourtyardWell") or nm.contains("Shed") or nm.contains("CommunityWell"):
					new_prop_cnt += 1
			_check(new_prop_cnt >= 25, "%s terisi >= 25 properti/struktur kota baru (aktual %d)" % [rid, new_prop_cnt])

		var solids: Array[Dictionary] = []
		var entities: Array[Dictionary] = []
		_collect_nodes(map_root, Transform2D.IDENTITY, solids, entities)

		# 1) Cek seluruh entitas scene (NPC, Chest, Spawn)
		for ent: Dictionary in entities:
			var ep: Vector2 = ent["pos"] as Vector2
			var hit: String = _hit_solid(ep, solids, ent["node"] as Node)
			_check(hit.is_empty(), "%s: [%s] %s @ %s menabrak %s" % [rid, str(ent["kind"]), str(ent["name"]), str(ep), hit])

		# 2) Cek seluruh titik berdiri NpcLifeSpot (slots / approach / points / door)
		for raw_spot: Variant in NpcLifeSpotDatabase.get_spots(rid):
			var spot: Dictionary = raw_spot as Dictionary
			var sid: String = str(spot.get("id", ""))
			for key: String in ["slots", "approach", "points"]:
				if not spot.has(key):
					continue
				for pt_v: Variant in (spot[key] as Array):
					var pt: Vector2 = pt_v as Vector2
					var hit2: String = _hit_solid(pt, solids, null)
					_check(hit2.is_empty(), "%s: life spot %s.%s @ %s menabrak %s" % [rid, sid, key, str(pt), hit2])

		# 3) Cek seluruh pos & waypoint jadwal NPC yang berada di peta ini
		for ent2: Dictionary in entities:
			if str(ent2["kind"]) != "NPC":
				continue
			var nname: String = str(ent2["name"])
			if not NpcScheduleDatabase.SCHEDULES.has(nname):
				continue
			for raw_slot: Variant in (NpcScheduleDatabase.SCHEDULES[nname] as Array):
				var sl: Dictionary = raw_slot as Dictionary
				var sp_pos: Vector2 = sl.get("pos", Vector2.ZERO) as Vector2
				var hit3: String = _hit_solid(sp_pos, solids, ent2["node"] as Node)
				_check(hit3.is_empty(), "%s: jadwal %s pos @ %s menabrak %s" % [rid, nname, str(sp_pos), hit3])
				for wp_v: Variant in (sl.get("waypoints", []) as Array):
					var wp: Vector2 = wp_v as Vector2
					var hit4: String = _hit_solid(wp, solids, ent2["node"] as Node)
					_check(hit4.is_empty(), "%s: jadwal %s wp @ %s menabrak %s" % [rid, nname, str(wp), hit4])

		map_root.free()


func _hit_solid(pt: Vector2, solids: Array[Dictionary], self_node: Node) -> String:
	for sr: Dictionary in solids:
		if sr["owner"] == self_node:
			continue
		var r: Rect2 = (sr["rect"] as Rect2).grow(-1.0)
		if r.size.x > 0.0 and r.size.y > 0.0 and r.has_point(pt):
			return str(sr["name"])
	return ""


func _collect_nodes(node: Node, parent_xf: Transform2D, solids: Array[Dictionary], entities: Array[Dictionary]) -> void:
	var xf: Transform2D = parent_xf
	if node is Node2D:
		xf = parent_xf * (node as Node2D).transform
	if node is NpcActor:
		entities.append({"kind": "NPC", "name": node.name, "pos": xf.origin, "node": node})
	elif node.get("chest_id") != null:
		entities.append({"kind": "Chest", "name": node.name, "pos": xf.origin, "node": node})
	elif node is Marker2D and node.get_parent() != null and node.get_parent().name == &"SpawnPoints":
		entities.append({"kind": "Spawn", "name": node.name, "pos": xf.origin, "node": node})
	elif node is StaticBody2D:
		var sb: StaticBody2D = node as StaticBody2D
		if (sb.collision_layer & 1) != 0 and node.get("chest_id") == null:
			for ch: Node in sb.get_children():
				if ch is CollisionShape2D:
					var cs: CollisionShape2D = ch as CollisionShape2D
					if cs.disabled or cs.shape == null:
						continue
					var cx: Transform2D = xf * cs.transform
					if cs.shape is RectangleShape2D:
						var sz: Vector2 = (cs.shape as RectangleShape2D).size * cx.get_scale().abs()
						solids.append({"owner": sb, "name": str(sb.name), "rect": Rect2(cx.origin - sz * 0.5, sz)})
					elif cs.shape is CircleShape2D:
						var rad: float = (cs.shape as CircleShape2D).radius * maxf(absf(cx.get_scale().x), absf(cx.get_scale().y))
						solids.append({"owner": sb, "name": str(sb.name), "rect": Rect2(cx.origin - Vector2(rad, rad), Vector2(rad * 2.0, rad * 2.0))})
	for ch: Node in node.get_children():
		_collect_nodes(ch, xf, solids, entities)
