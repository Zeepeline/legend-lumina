extends SceneTree
## Unit & integration test untuk 5 Landmark Wilayah Alam Liar 4-Layer Walkable Porch
## (`deepwood.tscn`, `meadow.tscn`, `lake.tscn`) + 3 prop kemah bandit crisp 1:1.

const SPECS: Array[Dictionary] = [
	{
		"map": "res://maps/deepwood.tscn",
		"rid": &"deepwood",
		"name": "CampBandit_LeaderTent",
		"prefab": "res://maps/buildings/layered_bandit_leader_tent.tscn",
		"prefix": "wild_bandit_leader_tent",
		"w": 148,
		"h": 158,
		"pos": Vector2(1020, 1254),
		"body_y": -20.0,
		"rail_y": -7.0,
		"cols": 5,
		"window_glow": true,
	},
	{
		"map": "res://maps/deepwood.tscn",
		"rid": &"deepwood",
		"name": "CampBandit_HutW",
		"prefab": "res://maps/buildings/layered_bandit_hut.tscn",
		"prefix": "wild_bandit_hut",
		"w": 104,
		"h": 124,
		"pos": Vector2(922, 1326),
		"body_y": -19.0,
		"rail_y": -7.0,
		"cols": 5,
		"window_glow": true,
	},
	{
		"map": "res://maps/deepwood.tscn",
		"rid": &"deepwood",
		"name": "CampBandit_HutE",
		"prefab": "res://maps/buildings/layered_bandit_hut.tscn",
		"prefix": "wild_bandit_hut",
		"w": 104,
		"h": 124,
		"pos": Vector2(1118, 1326),
		"body_y": -19.0,
		"rail_y": -7.0,
		"cols": 5,
		"window_glow": true,
	},
	{
		"map": "res://maps/deepwood.tscn",
		"rid": &"deepwood",
		"name": "CampBandit_TowerW",
		"prefab": "res://maps/buildings/layered_bandit_tower.tscn",
		"prefix": "wild_bandit_tower",
		"w": 80,
		"h": 140,
		"pos": Vector2(960, 1448),
		"body_y": -16.0,
		"rail_y": -6.0,
		"cols": 5,
		"window_glow": true,
	},
	{
		"map": "res://maps/deepwood.tscn",
		"rid": &"deepwood",
		"name": "CampBandit_TowerE",
		"prefab": "res://maps/buildings/layered_bandit_tower.tscn",
		"prefix": "wild_bandit_tower",
		"w": 80,
		"h": 140,
		"pos": Vector2(1080, 1448),
		"body_y": -16.0,
		"rail_y": -6.0,
		"cols": 5,
		"window_glow": true,
	},
	{
		"map": "res://maps/meadow.tscn",
		"rid": &"meadow",
		"name": "CaveEntrance",
		"prefab": "res://maps/buildings/layered_meadow_cave_entrance.tscn",
		"prefix": "wild_meadow_cave_entrance",
		"w": 160,
		"h": 160,
		"pos": Vector2(1200, 208),
		"body_y": -16.0,
		"rail_y": -8.0,
		"cols": 5,
		"window_glow": true,
	},
	{
		"map": "res://maps/lake.tscn",
		"rid": &"lake",
		"name": "LakeTempleShrine",
		"prefab": "res://maps/buildings/layered_lake_temple_shrine.tscn",
		"prefix": "wild_lake_temple_shrine",
		"w": 104,
		"h": 128,
		"pos": Vector2(945, 512),
		"body_y": -22.0,
		"rail_y": -7.0,
		"cols": 5,
		"window_glow": true,
	},
]

const PROP_SPECS: Array[Dictionary] = [
	{"path": "res://assets/art/buildings/bandit_camp/bandit_palisade_h.png", "w": 64, "h": 54},
	{"path": "res://assets/art/buildings/bandit_camp/bandit_palisade_v.png", "w": 18, "h": 72},
	{"path": "res://assets/art/buildings/bandit_camp/bandit_campfire.png", "w": 36, "h": 30},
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
	_test_deepwood_installation_and_clearance()
	_test_meadow_cave_walkthrough_and_clearance()
	_test_lake_temple_shrine_and_water_clearance()
	print_rich("[b]=== test_wild_landmarks: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _audit_image_pixels(img: Image, label: String, exp_w: int, exp_h: int) -> void:
	_check(img.get_width() == exp_w and img.get_height() == exp_h, "%s berukuran %dx%d (got %dx%d)" % [label, exp_w, exp_h, img.get_width(), img.get_height()])
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	var black_px: int = 0
	var semi_px: int = 0
	var mag_px: int = 0
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a > 0.0 and c.a < 1.0:
				semi_px += 1
			elif c.a >= 1.0:
				if c.r8 == 0 and c.g8 == 0 and c.b8 == 0:
					black_px += 1
				elif c.r8 >= 230 and c.b8 >= 230 and c.g8 <= 30:
					mag_px += 1
	_check(black_px == 0, "%s bebas piksel #000000 (got %d)" % [label, black_px])
	_check(semi_px == 0, "%s bebas semi-alpha (got %d)" % [label, semi_px])
	_check(mag_px == 0, "%s bebas piksel magenta #FF00FF (got %d)" % [label, mag_px])


func _test_textures_audit() -> void:
	var seen_prefix: Dictionary = {}
	for sp: Dictionary in SPECS:
		var prefix: String = str(sp["prefix"])
		if seen_prefix.has(prefix):
			continue
		seen_prefix[prefix] = true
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
			_check(img != null, "%s punya data Image" % path)
			if img == null:
				continue
			_audit_image_pixels(img, path, exp_w, exp_h)
			imgs[suf] = img
		if imgs.has("body") and imgs.has("roof"):
			var bimg: Image = imgs["body"] as Image
			var rimg: Image = imgs["roof"] as Image
			var overlap_px: int = 0
			for y: int in exp_h:
				for x: int in exp_w:
					if bimg.get_pixel(x, y).a > 0.5 and rimg.get_pixel(x, y).a > 0.5:
						overlap_px += 1
			_check(overlap_px == 0, "%s Body & Roof 0 piksel tumpang tindih (got %d)" % [prefix, overlap_px])

	for pp: Dictionary in PROP_SPECS:
		var path: String = str(pp["path"])
		var tex: Texture2D = ResourceLoader.load(path) as Texture2D
		_check(tex != null, "Prop dapat dimuat: %s" % path)
		if tex != null:
			var img: Image = tex.get_image()
			_check(img != null, "%s punya data Image" % path)
			if img != null:
				_audit_image_pixels(img, path, int(pp["w"]), int(pp["h"]))


func _test_prefabs_structure_and_fade() -> void:
	var eb: EventsBus = EventsBus.ref
	_check(eb != null, "Autoload EventsBus tersedia")
	if eb == null:
		return

	var base_tod: int = eb.time_of_day_changed.get_connections().size()
	var base_wth: int = eb.weather_changed.get_connections().size()
	var seen_prefab: Dictionary = {}

	for sp: Dictionary in SPECS:
		var prefab_path: String = str(sp["prefab"])
		if seen_prefab.has(prefab_path):
			continue
		seen_prefab[prefab_path] = true
		var nm: String = str(sp["prefix"])
		var ps: PackedScene = ResourceLoader.load(prefab_path) as PackedScene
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


func _pt_in_solids(pt: Vector2, solids: Array[Rect2], pad_half: Vector2 = Vector2(5.0, 3.0)) -> bool:
	var box: Rect2 = Rect2(pt - pad_half, pad_half * 2.0)
	for r: Rect2 in solids:
		if r.intersects(box):
			return true
	return false


func _test_deepwood_installation_and_clearance() -> void:
	var eb: EventsBus = EventsBus.ref
	var base_tod: int = eb.time_of_day_changed.get_connections().size() if eb != null else 0
	var ps: PackedScene = ResourceLoader.load("res://maps/deepwood.tscn") as PackedScene
	_check(ps != null, "deepwood.tscn dapat dimuat")
	if ps == null:
		return
	var map_root: Node2D = ps.instantiate() as Node2D
	root.add_child(map_root)
	WorldEnvBinder.attach_to_region(map_root, &"deepwood")
	WorldSecretsSpawner.attach_to_region(map_root, &"deepwood")

	var ysorted: Node2D = map_root.get_node_or_null(^"YSorted") as Node2D
	_check(ysorted != null, "deepwood.tscn memiliki YSorted")
	if ysorted != null:
		var solids: Array[Rect2] = []
		for sp: Dictionary in SPECS:
			if str(sp["map"]) != "res://maps/deepwood.tscn":
				continue
			var nm: String = str(sp["name"])
			var lb: LayeredBuilding = ysorted.get_node_or_null(NodePath(nm)) as LayeredBuilding
			_check(lb != null and lb.position.is_equal_approx(sp["pos"] as Vector2), "%s terpasang sebagai LayeredBuilding" % nm)
			if lb != null:
				var lb_solids: Array[Rect2] = []
				_collect_solid_rects(lb, Transform2D.IDENTITY, lb_solids)
				_check(lb_solids.size() == int(sp["cols"]), "%s punya %d kolisi solid" % [nm, int(sp["cols"])])
				solids.append_array(lb_solids)

		_check(_pt_in_solids(Vector2(1020.0, 1212.0), solids), "CampBandit_LeaderTent memblokir badan utama dengan benar")
		_check(_pt_in_solids(Vector2(922.0, 1290.0), solids), "CampBandit_HutW memblokir dinding kabin dengan benar")
		_check(_pt_in_solids(Vector2(1118.0, 1290.0), solids), "CampBandit_HutE memblokir dinding kabin dengan benar")

		for en_name: String in ["BossBanditCaptain", "BanditCampW", "BanditCampE", "BanditCampGate", "BanditArcher", "ShroomDw3", "CampBandit_Campfire"]:
			var nd: Node2D = ysorted.get_node_or_null(NodePath(en_name)) as Node2D
			_check(nd != null, "deepwood/%s ada" % en_name)
			if nd != null:
				_check(not _pt_in_solids(nd.position, solids), "deepwood/%s (%s) bebas dari kolisi 5 bangunan kemah" % [en_name, str(nd.position)])

		var tr147: Node2D = ysorted.get_node_or_null(^"NatTree_147") as Node2D
		if tr147 != null:
			var tent_rect: Rect2 = Rect2(944.0, 1096.0, 152.0, 160.0)
			_check(not tent_rect.has_point(tr147.position), "NatTree_147 (%s) tidak mencuat di balik CampBandit_LeaderTent" % str(tr147.position))

	root.remove_child(map_root)
	map_root.free()
	if eb != null:
		_check(eb.time_of_day_changed.get_connections().size() == base_tod, "0 signal leak setelah free deepwood")


func _test_meadow_cave_walkthrough_and_clearance() -> void:
	var eb: EventsBus = EventsBus.ref
	var base_tod: int = eb.time_of_day_changed.get_connections().size() if eb != null else 0
	var ps: PackedScene = ResourceLoader.load("res://maps/meadow.tscn") as PackedScene
	_check(ps != null, "meadow.tscn dapat dimuat")
	if ps == null:
		return
	var map_root: Node2D = ps.instantiate() as Node2D
	root.add_child(map_root)
	WorldEnvBinder.attach_to_region(map_root, &"meadow")

	var ysorted: Node2D = map_root.get_node_or_null(^"YSorted") as Node2D
	_check(ysorted != null, "meadow.tscn memiliki YSorted")
	if ysorted != null:
		var ce: LayeredBuilding = ysorted.get_node_or_null(^"CaveEntrance") as LayeredBuilding
		_check(ce != null and ce.position.is_equal_approx(Vector2(1200.0, 208.0)), "CaveEntrance terpasang sebagai LayeredBuilding di (1200,208)")
		if ce != null:
			var body_node: StaticBody2D = ce.get_node_or_null(^"Body") as StaticBody2D
			_check(
				body_node != null
				and body_node.get_node_or_null(^"LeftRockCol") != null
				and body_node.get_node_or_null(^"RightRockCol") != null
				and body_node.get_node_or_null(^"BackWallCol") != null,
				"CaveEntrance memiliki 3 kolisi terpisah agar mulut gua terbuka lebar"
			)
			var solids: Array[Rect2] = []
			_collect_solid_rects(ce, Transform2D.IDENTITY, solids)
			_check(solids.size() == 5, "CaveEntrance total 5 kotak kolisi solid (3 tebing + 2 batu samping)")
			# Pastikan jalur lurus Hero menuju portal ToCave (1200, 192) & FromCave (1200, 224) bebas total!
			for wy: float in [172.0, 182.0, 192.0, 204.0, 214.0, 224.0]:
				_check(not _pt_in_solids(Vector2(1200.0, wy), solids), "Lorong masuk CaveEntrance x=1200, y=%.0f bebas dilalui Hero" % wy)
			_check(_pt_in_solids(Vector2(1154.0, 176.0), solids), "Tebing batu kiri CaveEntrance memblokir dengan benar")
			_check(_pt_in_solids(Vector2(1246.0, 176.0), solids), "Tebing batu kanan CaveEntrance memblokir dengan benar")
			_check(_pt_in_solids(Vector2(1200.0, 158.0), solids), "Dinding belakang gua memblokir tebing utara dengan benar")

	root.remove_child(map_root)
	map_root.free()
	if eb != null:
		_check(eb.time_of_day_changed.get_connections().size() == base_tod, "0 signal leak setelah free meadow")


func _test_lake_temple_shrine_and_water_clearance() -> void:
	var eb: EventsBus = EventsBus.ref
	var base_tod: int = eb.time_of_day_changed.get_connections().size() if eb != null else 0
	var ps: PackedScene = ResourceLoader.load("res://maps/lake.tscn") as PackedScene
	_check(ps != null, "lake.tscn dapat dimuat")
	if ps == null:
		return
	var map_root: Node2D = ps.instantiate() as Node2D
	root.add_child(map_root)
	WorldEnvBinder.attach_to_region(map_root, &"lake")
	WorldSecretsSpawner.attach_to_region(map_root, &"lake")

	var ysorted: Node2D = map_root.get_node_or_null(^"YSorted") as Node2D
	_check(ysorted != null, "lake.tscn memiliki YSorted")
	if ysorted != null:
		var ts_node: LayeredBuilding = ysorted.get_node_or_null(^"LakeTempleShrine") as LayeredBuilding
		_check(ts_node != null and ts_node.position.is_equal_approx(Vector2(945.0, 512.0)), "LakeTempleShrine terpasang di (945, 512)")
		if ts_node != null:
			var solids: Array[Rect2] = []
			_collect_solid_rects(ts_node, Transform2D.IDENTITY, solids)
			_check(solids.size() == 5, "LakeTempleShrine memiliki 5 kotak kolisi solid")
			_check(_pt_in_solids(Vector2(945.0, 468.0), solids), "LakeTempleShrine memblokir dinding kuil dengan benar")
			for pt_info: Array in [
				["ToTemple", Vector2(945.0, 500.0)],
				["FromTemple", Vector2(945.0, 524.0)],
				["Runestone", Vector2(994.0, 466.0)],
				["NenekRatih", Vector2(1045.0, 560.0)],
			]:
				var pt: Vector2 = pt_info[1] as Vector2
				_check(not _pt_in_solids(pt, solids), "lake/%s bebas dari kolisi LakeTempleShrine" % str(pt_info[0]))

			# Pastikan seluruh kolisi Body LakeTempleShrine 100% di daratan (0 petak air physics_layer 1)
			var gnd: TileMapLayer = map_root.get_node_or_null(^"GroundTerrain") as TileMapLayer
			var water_hits: int = 0
			if gnd != null:
				for rect: Rect2 in solids:
					var c0: int = int(floorf(rect.position.x / 16.0))
					var c1: int = int(floorf(rect.end.x / 16.0))
					var r0: int = int(floorf(rect.position.y / 16.0))
					var r1: int = int(floorf(rect.end.y / 16.0))
					for r: int in range(r0, r1 + 1):
						for c: int in range(c0, c1 + 1):
							var td: TileData = gnd.get_cell_tile_data(Vector2i(c, r))
							if td != null and td.get_collision_polygons_count(1) > 0:
								water_hits += 1
			_check(water_hits == 0, "Kolisi LakeTempleShrine 100%% di atas daratan (0 petak air, got %d)" % water_hits)

	root.remove_child(map_root)
	map_root.free()
	if eb != null:
		_check(eb.time_of_day_changed.get_connections().size() == base_tod, "0 signal leak setelah free lake")
