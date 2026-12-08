extends SceneTree
## Pengujian otomatis integrasi 5 Kios Pasar 4-Layer + Pendopo Pasar Terbuka
## dan penataan ulang properti vignette Pasar Lumina (kpasar.tscn):
## 1) 24 PNG 4-layer bebas #000000 & semi-alpha, ukuran tepat (128x128 & 128x112).
## 2) 6 prefab LayeredBuilding 4-layer lengkap, lorong pedagang walkable, & RoofFadeArea 32%.
## 3) Integrasi kpasar.tscn + WorldEnvBinder: 12 Stall* & 2 PasarPavilion*, MarketStallRig
##    sadar-hari/jam + terpal Y-sorted, PedagangSayurPasar, Kafe 2 set berbangku, spanduk
##    bebas pohon >= 36 px, 0 prop di badan jalan utama, & 0 signal leak.

const PLAYER_SCENE: PackedScene = preload("res://systems/player/player.tscn")
const STALL_KEYS: Array[String] = [
	"stall_food",
	"stall_weapon",
	"stall_butcher",
	"stall_scroll",
	"stall_potion",
]
const LAYER_SUFFIXES: Array[String] = ["floor", "back_body", "front_counter", "roof"]
const KPASAR_STALL_NAMES: Array[String] = [
	"StallNW1", "StallNW2", "StallNW3",
	"StallNE1", "StallNE2", "StallNE3",
	"StallSW1", "StallSW2", "StallSW3",
	"StallSE1", "StallSE2", "StallSE3",
]

var _passed: int = 0
var _failed: int = 0
var _finished: bool = false


func _process(_delta: float) -> bool:
	if _finished:
		return true
	_run_all()
	_finished = true
	if _failed == 0:
		print_rich("[color=green]PASS test_kpasar_market_life: %d passed, 0 failed.[/color]" % _passed)
		quit(0)
	else:
		print_rich("[color=red]FAIL test_kpasar_market_life: %d passed, %d failed.[/color]" % [_passed, _failed])
		quit(1)
	return true


func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL: %s[/color]" % msg)


func _conn_snapshot(eb: EventsBus) -> Dictionary:
	return {
		"tod": eb.time_of_day_changed.get_connections().size(),
		"day": eb.day_changed.get_connections().size() if eb.has_signal(&"day_changed") else 0,
		"qual": eb.visual_quality_changed.get_connections().size() if eb.has_signal(&"visual_quality_changed") else 0,
		"wea": eb.weather_changed.get_connections().size() if eb.has_signal(&"weather_changed") else 0,
	}


func _collect_solids(node: Node, parent_xf: Transform2D, out: Array[Dictionary]) -> void:
	var xf: Transform2D = parent_xf
	if node is Node2D:
		xf = parent_xf * (node as Node2D).transform
	if node is StaticBody2D:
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
						out.append({"name": str(sb.name), "rect": Rect2(cx.origin - sz * 0.5, sz)})
					elif cs.shape is CircleShape2D:
						var rad: float = (cs.shape as CircleShape2D).radius * maxf(absf(cx.get_scale().x), absf(cx.get_scale().y))
						out.append({"name": str(sb.name), "rect": Rect2(cx.origin - Vector2(rad, rad), Vector2(rad * 2.0, rad * 2.0))})
	for ch: Node in node.get_children():
		_collect_solids(ch, xf, out)


func _point_in_solids(pt: Vector2, solids: Array[Dictionary]) -> String:
	for sr: Dictionary in solids:
		var r: Rect2 = (sr["rect"] as Rect2).grow(-0.5)
		if r.size.x > 0.0 and r.size.y > 0.0 and r.has_point(pt):
			return str(sr["name"])
	return ""


func _run_all() -> void:
	_test_layered_textures()
	_test_prefab_contracts()
	_test_kpasar_integration()


func _test_layered_textures() -> void:
	var asset_specs: Array[Array] = []
	for sk: String in STALL_KEYS:
		asset_specs.append([sk, Vector2i(128, 128)])
	asset_specs.append(["market_pavilion", Vector2i(128, 112)])

	for spec: Array in asset_specs:
		var aid: String = str(spec[0])
		var exp_sz: Vector2i = spec[1] as Vector2i
		for lyr: String in LAYER_SUFFIXES:
			var tpath: String = "res://assets/art/buildings/layered/%s_%s.png" % [aid, lyr]
			var tex: Texture2D = ResourceLoader.load(tpath) as Texture2D
			_check(tex != null, "Tekstur pasar 4-layer dimuat: %s" % tpath.get_file())
			if tex == null:
				continue
			var img: Image = tex.get_image()
			if img.is_compressed():
				img.decompress()
			if img.get_format() != Image.FORMAT_RGBA8:
				img.convert(Image.FORMAT_RGBA8)
			_check(
				img.get_width() == exp_sz.x and img.get_height() == exp_sz.y,
				"%s ukuran %dx%d" % [tpath.get_file(), exp_sz.x, exp_sz.y]
			)
			var blk: int = 0
			var semi: int = 0
			var opaque: int = 0
			for y: int in img.get_height():
				for x: int in img.get_width():
					var c: Color = img.get_pixel(x, y)
					if c.a > 0.02 and c.a < 0.98:
						semi += 1
					elif c.a >= 0.98:
						opaque += 1
						if c.r < 0.02 and c.g < 0.02 and c.b < 0.02:
							blk += 1
			_check(blk == 0 and semi == 0 and opaque > 20, "%s bebas #000000 & semi-alpha (%d px)" % [tpath.get_file(), opaque])


func _test_prefab_contracts() -> void:
	var eb: EventsBus = EventsBus.ref
	var base_tod: int = eb.time_of_day_changed.get_connections().size() if eb != null else 0
	var ids: Array[String] = []
	for sk: String in STALL_KEYS:
		ids.append("layered_%s" % sk)
	ids.append("layered_market_pavilion")

	for pid: String in ids:
		var ppath: String = "res://maps/buildings/%s.tscn" % pid
		var ps: PackedScene = ResourceLoader.load(ppath) as PackedScene
		_check(ps != null, "Prefab 4-layer dimuat: %s" % pid)
		if ps == null:
			continue
		var lb: LayeredBuilding = ps.instantiate() as LayeredBuilding
		_check(lb != null, "%s bertipe LayeredBuilding" % pid)
		if lb == null:
			continue
		_check(lb.get_node_or_null(^"PorchFloor") is Sprite2D, "%s memiliki PorchFloor" % pid)
		_check(lb.get_node_or_null(^"Body/Sprite2D") is Sprite2D, "%s memiliki Body/Sprite2D" % pid)
		_check(lb.get_node_or_null(^"FrontRailing/Sprite2D") is Sprite2D, "%s memiliki FrontRailing/Sprite2D" % pid)
		_check(lb.get_node_or_null(^"Roof") is Sprite2D, "%s memiliki Roof" % pid)
		_check(lb.get_node_or_null(^"RoofFadeArea") is Area2D, "%s memiliki RoofFadeArea" % pid)
		_check(not lb.has_dirt_apron and not lb.enable_window_glow, "%s non-dirt-apron & tanpa false window glow" % pid)

		var solids: Array[Dictionary] = []
		_collect_solids(lb, Transform2D.IDENTITY, solids)
		_check(_point_in_solids(Vector2(0.0, -27.0), solids).is_empty(), "%s lorong pedagang tengah bebas kolider" % pid)
		_check(_point_in_solids(Vector2(-45.0, -27.0), solids).is_empty(), "%s akses sisi kiri bebas kolider" % pid)
		_check(not _point_in_solids(Vector2(0.0, -11.0), solids).is_empty(), "%s meja depan memiliki kolisi solid" % pid)
		if pid == "layered_market_pavilion":
			_check(_point_in_solids(Vector2(0.0, -36.0), solids).is_empty(), "Pendopo celah pilar belakang terbuka tengah")
			_check(not _point_in_solids(Vector2(-31.0, -36.0), solids).is_empty(), "Pendopo pilar kiri solid")
		else:
			_check(not _point_in_solids(Vector2(0.0, -39.0), solids).is_empty(), "%s dinding belakang solid" % pid)

		var pl: Player = PLAYER_SCENE.instantiate() as Player
		var stage: Node2D = Node2D.new()
		stage.add_child(lb)
		stage.add_child(pl)
		root.add_child(stage)
		lb._on_roof_area_entered(pl)
		_check(lb.is_roof_faded() and lb.get_roof_sprite().modulate.a <= 0.35, "%s RoofFadeArea memudarkan atap ke 32%%" % pid)
		lb._on_roof_area_exited(pl)
		_check(not lb.is_roof_faded() and lb.get_roof_sprite().modulate.a >= 0.99, "%s RoofFadeArea mengembalikan atap solid" % pid)
		_check(lb.get_node_or_null(^"GroundDirtApron") == null, "%s tidak membuat GroundDirtApron" % pid)
		root.remove_child(stage)
		stage.free()

	if eb != null:
		_check(eb.time_of_day_changed.get_connections().size() == base_tod, "0 signal leak setelah uji 6 prefab")


func _test_kpasar_integration() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var eb: EventsBus = EventsBus.ref
	_check(gs != null and eb != null, "Autoload siap untuk integrasi kpasar")
	if gs == null or eb == null:
		return

	_check(NightLightFx.classify_building_light_profile("res://assets/art/buildings/layered/stall_food_back_body.png", "StallNW1") == "shop", "Profil malam stall = shop")
	_check(NightLightFx.classify_building_light_profile("res://assets/art/buildings/layered/market_pavilion_back_body.png", "PasarPavilionNW") == "all_night", "Profil malam pavilion = all_night")

	gs.reset()
	gs.set_world_day(7)
	gs.world_hour = 10.0
	var before: Dictionary = _conn_snapshot(eb)

	var kp_ps: PackedScene = ResourceLoader.load("res://maps/kpasar.tscn") as PackedScene
	_check(kp_ps != null, "kpasar.tscn dimuat")
	if kp_ps == null:
		return
	var kpasar: Node2D = kp_ps.instantiate() as Node2D
	root.add_child(kpasar)
	WorldEnvBinder.attach_to_region(kpasar, &"kpasar")

	var ysorted: Node2D = kpasar.get_node_or_null(^"YSorted") as Node2D
	_check(ysorted != null, "kpasar memiliki YSorted")
	if ysorted != null:
		var solids: Array[Dictionary] = []
		_collect_solids(kpasar, Transform2D.IDENTITY, solids)

		_check(ysorted.get_node_or_null(^"PasarFounderStatue") != null, "PasarFounderStatue tetap terpasang")
		_check(ysorted.get_node_or_null(^"PasarInnBldg") is LayeredBuilding, "PasarInnBldg tetap LayeredBuilding")

		var stall_rigs: Array[MarketStallRig] = []
		for sname: String in KPASAR_STALL_NAMES:
			var st: LayeredBuilding = ysorted.get_node_or_null(NodePath(sname)) as LayeredBuilding
			_check(st != null, "%s adalah LayeredBuilding" % sname)
			if st == null:
				continue
			var rig: MarketStallRig = st.get_node_or_null(^"MarketStallRig") as MarketStallRig
			_check(rig != null, "%s terikat MarketStallRig" % sname)
			if rig != null:
				stall_rigs.append(rig)
				_check(rig.is_stall_open() and rig.is_market_banner_active(), "%s siang Hari Pasar aktif" % sname)
			_check(st.get_node_or_null(^"FrontRailing/LayeredTarpOverlay") != null, "%s memiliki LayeredTarpOverlay Y-sorted di FrontRailing" % sname)

		for pv_name: String in ["PasarPavilionNW", "PasarPavilionNE"]:
			var pv: LayeredBuilding = ysorted.get_node_or_null(NodePath(pv_name)) as LayeredBuilding
			_check(pv != null, "%s adalah LayeredBuilding" % pv_name)
			if pv != null:
				_check(pv.get_node_or_null(^"MarketStallRig") == null, "%s tidak salah dianggap kios" % pv_name)

		# Uji transisi malam pada MarketStallRig kios
		gs.world_hour = 22.0
		eb.time_of_day_changed.emit(22.0)
		for sr: MarketStallRig in stall_rigs:
			_check(not sr.is_stall_open(), "%s tutup saat malam 22:00" % str(sr.get_parent().name))

		# Uji PedagangSayurPasar di lorong StallSW2 bebas kolider
		var sayur: Node2D = ysorted.get_node_or_null(^"PedagangSayurPasar") as Node2D
		_check(sayur != null and sayur.position.is_equal_approx(Vector2(506.0, 770.0)), "PedagangSayurPasar berada di lorong StallSW2 (506, 770)")
		if sayur != null:
			_check(_point_in_solids(sayur.position, solids).is_empty(), "PedagangSayurPasar bebas kolider")

		# Uji 2 set meja kafe berbangku (4 kursi + 4 SeatInteractable bebas kolider exit_offset)
		for side_zone: String in ["SW", "SE"]:
			_check(ysorted.get_node_or_null(NodePath("PasarCafeTable%s" % side_zone)) != null, "PasarCafeTable%s ada" % side_zone)
			for lr_up: String in ["L", "R"]:
				_check(ysorted.get_node_or_null(NodePath("PasarCafeChair%s_%s" % [side_zone, lr_up])) != null, "PasarCafeChair%s_%s ada" % [side_zone, lr_up])
			var zl: String = side_zone.to_lower()
			for lr_lo: String in ["l", "r"]:
				var seat: SeatInteractable = ysorted.get_node_or_null(NodePath("Seat_pasar_cafe_%s_%s" % [zl, lr_lo])) as SeatInteractable
				_check(seat != null, "Seat_pasar_cafe_%s_%s adalah SeatInteractable" % [zl, lr_lo])
				if seat != null:
					_check(_point_in_solids(seat.position + seat.exit_offset, solids).is_empty(), "exit_offset Seat_pasar_cafe_%s_%s bebas kolider" % [zl, lr_lo])

		# Uji 4 spanduk boulevard bebas semua PasarDecoTree >= 36 px & 0 prop di jalan utama Inn / samping
		var trees: Array[Vector2] = []
		var banners: Array[Node2D] = []
		var city_props: Array[Node2D] = []
		for ch: Node in ysorted.get_children():
			if not (ch is Node2D):
				continue
			var n2: Node2D = ch as Node2D
			var nm: String = String(ch.name)
			if nm.begins_with("PasarDecoTree_"):
				trees.append(n2.position)
			elif nm.begins_with("Banner_"):
				banners.append(n2)
			elif nm.begins_with("PasarCityProp_") or nm.begins_with("PasarCafeTable"):
				city_props.append(n2)

		_check(banners.size() == 4, "Tepat 4 spanduk boulevard di kpasar (got %d)" % banners.size())
		for bn: Node2D in banners:
			var min_d: float = 9999.0
			for tp: Vector2 in trees:
				min_d = minf(min_d, bn.position.distance_to(tp))
			_check(min_d >= 36.0, "%s berjarak >= 36 px dari seluruh pohon (min=%.1f)" % [String(bn.name), min_d])

		_check(city_props.size() >= 55, "Total PasarCityProp + PasarCafeTable terpasang rapi (%d)" % city_props.size())
		_check(ysorted.get_node_or_null(^"PasarInnTableW") == null, "PasarInnTableW lama terhapus")
		_check(ysorted.get_node_or_null(^"PasarCratesW") == null and ysorted.get_node_or_null(^"PasarCratesE") == null, "PasarCratesW/E menyendiri terhapus")

		for cp: Node2D in city_props:
			var p: Vector2 = cp.position
			var on_inn_road: bool = p.y >= 282.0 and p.y <= 316.0 and p.x >= 68.0 and p.x <= 1532.0
			var on_side_lane_w: bool = p.x >= 302.0 and p.x <= 332.0 and p.y >= 130.0 and p.y <= 1110.0
			var on_side_lane_e: bool = p.x >= 1268.0 and p.x <= 1298.0 and p.y >= 130.0 and p.y <= 1110.0
			_check(not on_inn_road and not on_side_lane_w and not on_side_lane_e, "%s @ %s tidak menghalangi badan jalan" % [String(cp.name), str(p)])

	root.remove_child(kpasar)
	kpasar.free()

	var after: Dictionary = _conn_snapshot(eb)
	_check(int(after["tod"]) == int(before["tod"]), "0 signal leak time_of_day_changed (%d vs %d)" % [int(after["tod"]), int(before["tod"])])
	_check(int(after["day"]) == int(before["day"]), "0 signal leak day_changed (%d vs %d)" % [int(after["day"]), int(before["day"])])
	_check(int(after["qual"]) == int(before["qual"]), "0 signal leak visual_quality_changed (%d vs %d)" % [int(after["qual"]), int(before["qual"])])
	_check(int(after["wea"]) == int(before["wea"]), "0 signal leak weather_changed (%d vs %d)" % [int(after["wea"]), int(before["wea"])])
