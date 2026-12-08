extends SceneTree
## Unit & integration test untuk 5 Gedung Ikonik 4-Layer Walkable Porch
## di Distrik Kota Bawah (`kbawah.tscn`).

const KBAWAH_PATH: String = "res://maps/kbawah.tscn"

const SPECS: Array[Dictionary] = [
	{
		"name": "ArenaHall",
		"prefab": "res://maps/buildings/layered_kbw_arena.tscn",
		"prefix": "kbw_arena",
		"w": 160,
		"h": 166,
		"pos": Vector2(404, 688),
		"body_y": -24.0,
		"rail_y": -7.0,
		"cols": 5,
		"window_glow": true,
	},
	{
		"name": "WestBlacksmith",
		"prefab": "res://maps/buildings/layered_kbw_blacksmith.tscn",
		"prefix": "kbw_blacksmith",
		"w": 168,
		"h": 168,
		"pos": Vector2(450, 368),
		"body_y": -24.0,
		"rail_y": -7.0,
		"cols": 5,
		"window_glow": true,
	},
	{
		"name": "WestMineEntrance",
		"prefab": "res://maps/buildings/layered_kbw_mine.tscn",
		"prefix": "kbw_mine",
		"w": 148,
		"h": 136,
		"pos": Vector2(180, 898),
		"body_y": -22.0,
		"rail_y": -7.0,
		"cols": 5,
		"window_glow": false,
	},
	{
		"name": "KbwRowM4",
		"prefab": "res://maps/buildings/layered_kbw_carpenter.tscn",
		"prefix": "kbw_carpenter",
		"w": 156,
		"h": 136,
		"pos": Vector2(205, 426),
		"body_y": -24.0,
		"rail_y": -7.0,
		"cols": 5,
		"window_glow": true,
	},
	{
		"name": "KbwRowM2",
		"prefab": "res://maps/buildings/layered_kbw_warehouse.tscn",
		"prefix": "kbw_warehouse",
		"w": 156,
		"h": 158,
		"pos": Vector2(160, 256),
		"body_y": -23.0,
		"rail_y": -7.0,
		"cols": 5,
		"window_glow": true,
	},
]

const LAYER_SUFFIXES: Array[String] = ["porch_floor", "body", "front_railing", "roof"]

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	TranslationServer.set_locale("id")
	_test_textures_audit()
	_test_prefabs_structure_and_fade()
	_test_kbawah_installation_and_clearance()
	print_rich("[b]=== test_kbawah_landmarks: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _test_textures_audit() -> void:
	for sp: Dictionary in SPECS:
		var prefix: String = str(sp["prefix"])
		var exp_w: int = int(sp["w"])
		var exp_h: int = int(sp["h"])
		var imgs: Dictionary = {}
		for suf: String in LAYER_SUFFIXES:
			var path: String = "res://assets/art/buildings/layered/%s_%s.png" % [prefix, suf]
			var tex: Texture2D = ResourceLoader.load(path) as Texture2D
			_check(tex != null, "Tekstur dapat dimuat: %s" % path)
			if tex == null:
				continue
			var img: Image = tex.get_image()
			_check(img != null and img.get_width() == exp_w and img.get_height() == exp_h, "%s berukuran %dx%d" % [path, exp_w, exp_h])
			if img == null:
				continue
			if img.get_format() != Image.FORMAT_RGBA8:
				img.convert(Image.FORMAT_RGBA8)
			imgs[suf] = img
			var black_px: int = 0
			var semi_px: int = 0
			for y: int in img.get_height():
				for x: int in img.get_width():
					var c: Color = img.get_pixel(x, y)
					if c.a > 0.0 and c.a < 1.0:
						semi_px += 1
					elif c.a >= 1.0 and c.r8 == 0 and c.g8 == 0 and c.b8 == 0:
						black_px += 1
			_check(black_px == 0, "%s bebas piksel #000000 (got %d)" % [path, black_px])
			_check(semi_px == 0, "%s bebas semi-alpha (got %d)" % [path, semi_px])

		if imgs.has("body") and imgs.has("roof"):
			var bimg: Image = imgs["body"] as Image
			var rimg: Image = imgs["roof"] as Image
			var overlap_px: int = 0
			for y: int in exp_h:
				for x: int in exp_w:
					if bimg.get_pixel(x, y).a > 0.5 and rimg.get_pixel(x, y).a > 0.5:
						overlap_px += 1
			_check(overlap_px == 0, "%s Body & Roof 0 piksel tumpang tindih (got %d)" % [prefix, overlap_px])


func _test_prefabs_structure_and_fade() -> void:
	var eb: EventsBus = EventsBus.ref
	_check(eb != null, "Autoload EventsBus tersedia")
	if eb == null:
		return

	var base_tod: int = eb.time_of_day_changed.get_connections().size()
	var base_wth: int = eb.weather_changed.get_connections().size()

	for sp: Dictionary in SPECS:
		var nm: String = str(sp["name"])
		var ps: PackedScene = ResourceLoader.load(str(sp["prefab"])) as PackedScene
		_check(ps != null, "Prefab %s dapat dimuat" % nm)
		if ps == null:
			continue
		var lb: LayeredBuilding = ps.instantiate() as LayeredBuilding
		_check(lb != null and lb.y_sort_enabled, "%s adalah LayeredBuilding ber-y_sort" % nm)
		if lb == null:
			continue
		root.add_child(lb)

		var porch: Sprite2D = lb.get_node_or_null(^"PorchFloor") as Sprite2D
		var body: StaticBody2D = lb.get_node_or_null(^"Body") as StaticBody2D
		var rail: StaticBody2D = lb.get_node_or_null(^"FrontRailing") as StaticBody2D
		var roof: Sprite2D = lb.get_node_or_null(^"Roof") as Sprite2D
		var rfa: Area2D = lb.get_node_or_null(^"RoofFadeArea") as Area2D
		_check(porch != null and porch.z_index == -1, "%s PorchFloor di z_index = -1" % nm)
		_check(body != null and rail != null, "%s memiliki Body & FrontRailing" % nm)
		_check(roof != null and roof.z_index == 5, "%s Roof di z_index = 5" % nm)
		_check(rfa != null and (rfa.collision_mask & 2) != 0, "%s RoofFadeArea memantau player mask 2" % nm)
		if body != null and rail != null:
			_check(is_equal_approx(body.position.y, float(sp["body_y"])), "%s Body.position.y == %.1f" % [nm, float(sp["body_y"])])
			_check(is_equal_approx(rail.position.y, float(sp["rail_y"])), "%s FrontRailing.position.y == %.1f" % [nm, float(sp["rail_y"])])
			_check(body.position.y < rail.position.y, "%s urutan Y-sort: Body < FrontRailing" % nm)

		if bool(sp["window_glow"]):
			var bspr: Sprite2D = lb.get_body_sprite()
			var wg_tex: Texture2D = NightLightFx.window_glow_for(bspr.texture) if bspr != null else null
			_check(wg_tex != null, "%s punya WindowGlow malam terdeteksi NightLightFx" % nm)
		if nm == "WestBlacksmith":
			_check(lb.get_node_or_null(^"ChimneySmokeRig") != null, "WestBlacksmith punya ChimneySmokeRig")

		var fake_player: Node2D = Node2D.new()
		fake_player.add_to_group(&"player")
		lb.add_child(fake_player)
		lb.call(&"_on_roof_area_entered", fake_player)
		_check(lb.is_roof_faded() and roof != null and is_equal_approx(roof.modulate.a, 0.32), "%s RoofFade aktif memudar ke 0.32" % nm)
		lb.call(&"_on_roof_area_exited", fake_player)
		_check(not lb.is_roof_faded() and roof != null and is_equal_approx(roof.modulate.a, 1.0), "%s RoofFade pulih ke 1.0" % nm)

		root.remove_child(lb)
		lb.free()

	_check(eb.time_of_day_changed.get_connections().size() == base_tod, "0 signal leak time_of_day_changed setelah free semua prefab")
	_check(eb.weather_changed.get_connections().size() == base_wth, "0 signal leak weather_changed setelah free semua prefab")


func _collect_solid_rects(node: Node, xf: Transform2D, out: Array[Rect2]) -> void:
	var nxf: Transform2D = xf * (node as Node2D).transform if node is Node2D else xf
	for ch: Node in node.get_children():
		if ch is CollisionShape2D and ch.shape is RectangleShape2D and not ch.disabled:
			var rshape: RectangleShape2D = ch.shape as RectangleShape2D
			var cxf: Transform2D = nxf * (ch as Node2D).transform
			out.append(Rect2(cxf.origin - rshape.size * 0.5, rshape.size))
		elif ch is Node2D and not (ch is Area2D):
			_collect_solid_rects(ch, nxf, out)


func _test_kbawah_installation_and_clearance() -> void:
	var eb: EventsBus = EventsBus.ref
	var base_tod: int = eb.time_of_day_changed.get_connections().size() if eb != null else 0

	var ps: PackedScene = ResourceLoader.load(KBAWAH_PATH) as PackedScene
	_check(ps != null, "kbawah.tscn dapat dimuat")
	if ps == null:
		return
	var map_root: Node2D = ps.instantiate() as Node2D
	root.add_child(map_root)
	WorldEnvBinder.attach_to_region(map_root, &"kbawah")

	var ysorted: Node2D = map_root.get_node_or_null(^"YSorted") as Node2D
	_check(ysorted != null, "kbawah.tscn memiliki YSorted")
	if ysorted == null:
		root.remove_child(map_root)
		map_root.free()
		return

	var solids: Array[Rect2] = []
	for sp: Dictionary in SPECS:
		var nm: String = str(sp["name"])
		var exp_pos: Vector2 = sp["pos"] as Vector2
		var lb: LayeredBuilding = ysorted.get_node_or_null(NodePath(nm)) as LayeredBuilding
		_check(lb != null and lb.position.is_equal_approx(exp_pos), "%s terpasang sebagai LayeredBuilding di %s" % [nm, str(exp_pos)])
		if lb == null:
			continue
		var lb_solids: Array[Rect2] = []
		_collect_solid_rects(lb, lb.transform, lb_solids)
		_check(lb_solids.size() == int(sp["cols"]), "%s punya %d kotak kolisi solid (aktual %d)" % [nm, int(sp["cols"]), lb_solids.size()])
		solids.append_array(lb_solids)

	var clear_pts: Array[Array] = [
		["ArenaPorchWalk", Vector2(366, 678)],
		["DoorArena", Vector2(404, 668)],
		["BreakableCrateNW", Vector2(132, 278)],
		["BreakablePotNW", Vector2(148, 282)],
		["KBawahChest1", Vector2(110, 700)],
	]
	for n_info: Array in [
		["PenambangKota", "YSorted/PenambangKota"],
		["PekerjaBawah1", "YSorted/PekerjaBawah1"],
		["TukangKayuBawah", "YSorted/TukangKayuBawah"],
		["PedagangMalam", "YSorted/PedagangMalam"],
		["ArenaRecordBoard", "YSorted/ArenaRecordBoard"],
		["FromArena", "SpawnPoints/FromArena"],
		["DoorArenaNode", "DoorArena"],
	]:
		var nd: Node2D = map_root.get_node_or_null(NodePath(str(n_info[1]))) as Node2D
		_check(nd != null, "Node %s ada di kbawah" % str(n_info[0]))
		if nd != null:
			clear_pts.append([str(n_info[0]), nd.position])

	for pt_item: Array in clear_pts:
		var lbl: String = str(pt_item[0])
		var pt: Vector2 = pt_item[1] as Vector2
		var hit: bool = false
		for sr: Rect2 in solids:
			if sr.grow(-1.0).has_point(pt):
				hit = true
				break
		_check(not hit, "%s @ %s bebas dari kolisi 5 landmark" % [lbl, str(pt)])

	root.remove_child(map_root)
	map_root.free()
	if eb != null:
		_check(eb.time_of_day_changed.get_connections().size() == base_tod, "0 signal leak time_of_day_changed setelah free kbawah")
