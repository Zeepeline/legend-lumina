extends SceneTree
## Unit & integration test untuk Pos Kafilah & Stasiun Angkutan 4-Layer (`layered_caravan_station.tscn`)
## di Distrik Gerbang Kota (`kgate.tscn`).

const PREFAB_PATH: String = "res://maps/buildings/layered_caravan_station.tscn"
const KGATE_PATH: String = "res://maps/kgate.tscn"
const TEX_PATHS: Array[String] = [
	"res://assets/art/buildings/layered/caravan_station_porch_floor.png",
	"res://assets/art/buildings/layered/caravan_station_body.png",
	"res://assets/art/buildings/layered/caravan_station_bay_posts.png",
	"res://assets/art/buildings/layered/caravan_station_front_railing.png",
	"res://assets/art/buildings/layered/caravan_station_roof.png",
]

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false
var _last_dialogue: DialogueData = null


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	TranslationServer.set_locale("id")
	_test_textures_audit()
	_test_prefab_structure_fade_counter_and_seats()
	_test_kgate_installation_and_padding()
	print_rich("[b]=== test_caravan_station: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _on_dialogue_captured(dlg: DialogueData) -> void:
	_last_dialogue = dlg


func _test_textures_audit() -> void:
	for p: String in TEX_PATHS:
		var tex: Texture2D = ResourceLoader.load(p) as Texture2D
		_check(tex != null, "Tekstur Pos Kafilah dapat dimuat: %s" % p)
		if tex == null:
			continue
		var img: Image = tex.get_image()
		_check(img != null and img.get_width() == 464 and img.get_height() == 352, "%s berukuran 464x352" % p)
		if img == null:
			continue
		var black_px: int = 0
		var semi_px: int = 0
		for y: int in img.get_height():
			for x: int in img.get_width():
				var c: Color = img.get_pixel(x, y)
				if c.a > 0.0 and c.a < 1.0:
					semi_px += 1
				elif c.a >= 1.0 and c.r8 == 0 and c.g8 == 0 and c.b8 == 0:
					black_px += 1
		_check(black_px == 0, "%s bebas piksel #000000 (got %d)" % [p, black_px])
		_check(semi_px == 0, "%s bebas semi-alpha (got %d)" % [p, semi_px])


func _test_prefab_structure_fade_counter_and_seats() -> void:
	var eb: EventsBus = EventsBus.ref
	_check(eb != null, "Autoload EventsBus tersedia")
	if eb == null:
		return

	var base_tod: int = eb.time_of_day_changed.get_connections().size()
	var base_wth: int = eb.weather_changed.get_connections().size()
	var base_dlg: int = eb.dialogue_requested.get_connections().size()

	var ps: PackedScene = ResourceLoader.load(PREFAB_PATH) as PackedScene
	_check(ps != null, "Prefab layered_caravan_station.tscn dapat dimuat")
	if ps == null:
		return

	var station: LayeredBuilding = ps.instantiate() as LayeredBuilding
	_check(station != null and station.y_sort_enabled, "Root LayeredCaravanStation adalah LayeredBuilding ber-y_sort")
	if station == null:
		return

	root.add_child(station)

	var porch: Sprite2D = station.get_node_or_null(^"PorchFloor") as Sprite2D
	var body: StaticBody2D = station.get_node_or_null(^"Body") as StaticBody2D
	var posts: StaticBody2D = station.get_node_or_null(^"BayPosts") as StaticBody2D
	var rail: StaticBody2D = station.get_node_or_null(^"FrontRailing") as StaticBody2D
	var bench: StaticBody2D = station.get_node_or_null(^"CaravanWaitBench") as StaticBody2D
	var roof: Sprite2D = station.get_node_or_null(^"Roof") as Sprite2D
	var counter: CaravanStationCounter = station.get_node_or_null(^"Body/CaravanCounterInteractable") as CaravanStationCounter
	var seat_l: SeatInteractable = station.get_node_or_null(^"CaravanWaitBench/SeatLeft") as SeatInteractable
	var seat_r: SeatInteractable = station.get_node_or_null(^"CaravanWaitBench/SeatRight") as SeatInteractable

	_check(porch != null and porch.z_index == -1, "PorchFloor ada pada z_index = -1")
	_check(body != null and posts != null and rail != null and bench != null, "Layer Body, BayPosts, FrontRailing, & CaravanWaitBench ada")
	_check(roof != null and roof.z_index == 5, "Roof ada pada z_index = 5")
	if body != null and posts != null and bench != null and rail != null:
		_check(
			body.position.y < posts.position.y and posts.position.y < bench.position.y and bench.position.y < rail.position.y,
			"Urutan Y-sort benar: Body(-122) < BayPosts(-119) < Bench(-58) < FrontRailing(-16)"
		)

	_check(counter != null and (counter.collision_layer & 64) != 0, "CaravanCounterInteractable aktif di layer 64")
	if counter != null:
		_check(counter.dynamic_prompt == "[E] Loket & Gudang Kafilah", "Prompt loket tepat '[E] Loket & Gudang Kafilah'")
		_last_dialogue = null
		eb.dialogue_requested.connect(_on_dialogue_captured)
		counter.interact(null)
		eb.dialogue_requested.disconnect(_on_dialogue_captured)
		_check(
			_last_dialogue != null and _last_dialogue.id == &"caravan_station_counter" and _last_dialogue.line_keys.size() == 3,
			"Interaksi loket memancarkan 3 baris dialog kafilah"
		)

	_check(
		seat_l != null and seat_r != null and (seat_l.collision_layer & 64) != 0 and (seat_r.collision_layer & 64) != 0,
		"SeatLeft & SeatRight aktif sebagai SeatInteractable pada layer 64"
	)

	var fake_player: Node2D = Node2D.new()
	fake_player.add_to_group(&"player")
	station.add_child(fake_player)
	station.call(&"_on_roof_area_entered", fake_player)
	_check(station.is_roof_faded() and is_equal_approx(roof.modulate.a, 0.32), "Masuk RoofFadeArea memudarkan atap menjadi 0.32")
	station.call(&"_on_roof_area_exited", fake_player)
	_check(not station.is_roof_faded() and is_equal_approx(roof.modulate.a, 1.0), "Keluar RoofFadeArea memulihkan atap ke 1.0")

	root.remove_child(station)
	station.free()
	_check(eb.time_of_day_changed.get_connections().size() == base_tod, "0 signal leak time_of_day_changed setelah free prefab")
	_check(eb.weather_changed.get_connections().size() == base_wth, "0 signal leak weather_changed setelah free prefab")
	_check(eb.dialogue_requested.get_connections().size() == base_dlg, "0 signal leak dialogue_requested setelah free prefab")


func _collect_solid_rects(node: Node, xf: Transform2D, prefix: String, out: Array[Rect2]) -> void:
	var nxf: Transform2D = xf * (node as Node2D).transform if node is Node2D else xf
	if node is CollisionShape2D and String(node.get_parent().get_parent().name if node.get_parent().get_parent() != null else "") == prefix:
		pass
	for ch: Node in node.get_children():
		if ch is CollisionShape2D and ch.shape is RectangleShape2D and not ch.disabled:
			var rshape: RectangleShape2D = ch.shape as RectangleShape2D
			var cxf: Transform2D = nxf * (ch as Node2D).transform
			out.append(Rect2(cxf.origin - rshape.size * 0.5, rshape.size))
		elif ch is Node2D and not (ch is Area2D):
			_collect_solid_rects(ch, nxf, prefix, out)


func _test_kgate_installation_and_padding() -> void:
	var ps: PackedScene = ResourceLoader.load(KGATE_PATH) as PackedScene
	_check(ps != null, "kgate.tscn dapat dimuat")
	if ps == null:
		return
	var map_root: Node2D = ps.instantiate() as Node2D
	root.add_child(map_root)

	var ysorted: Node2D = map_root.get_node_or_null(^"YSorted") as Node2D
	_check(ysorted != null, "kgate.tscn memiliki YSorted")
	if ysorted == null:
		root.remove_child(map_root)
		map_root.free()
		return

	var station: LayeredBuilding = ysorted.get_node_or_null(^"CaravanStation") as LayeredBuilding
	_check(station != null and station.position.is_equal_approx(Vector2(1668.0, 562.0)), "CaravanStation terpasang di (1668, 562)")

	for old_name: String in [
		"SouthCottageE1", "GarStable", "GateTent1", "GateTent2", "GateTent3",
		"SouthHouseE2", "GarPen", "ParkFenceS1", "ParkFenceS2", "StableHayE", "GateCart",
	]:
		_check(ysorted.get_node_or_null(NodePath(old_name)) == null, "Node lama '%s' sudah dibersihkan" % old_name)

	var solids: Array[Rect2] = []
	if station != null:
		_collect_solid_rects(station, station.transform, "CaravanStation", solids)
	_check(solids.size() == 10, "CaravanStation memiliki 10 kotak kolisi solid (aktual %d)" % solids.size())

	var chest: Node2D = ysorted.get_node_or_null(^"KGateChest1") as Node2D
	var kusir: Node2D = ysorted.get_node_or_null(^"KusirGerbang") as Node2D
	var sardi: Node2D = ysorted.get_node_or_null(^"PakSardi") as Node2D
	var cart: Node2D = ysorted.get_node_or_null(^"CityHorseCart") as Node2D
	_check(chest != null and chest.position.is_equal_approx(Vector2(1514.0, 468.0)), "KGateChest1 berada di (1514, 468)")
	_check(cart != null and cart.position.is_equal_approx(Vector2(1668.0, 572.0)), "CityHorseCart berada di (1668, 572)")

	var clear_pts: Array[Array] = []
	if chest != null:
		clear_pts.append(["KGateChest1", chest.position])
	if kusir != null:
		clear_pts.append(["KusirGerbang", kusir.position])
	if sardi != null:
		clear_pts.append(["PakSardi", sardi.position])
	if cart != null:
		clear_pts.append(["CityHorseCart", cart.position])
		var rp: Variant = cart.get(&"route_points")
		if rp is Array:
			for idx: int in (rp as Array).size():
				clear_pts.append(["CityHorseCart_wp_%d" % idx, (rp as Array)[idx]])

	for item: Array in clear_pts:
		var lbl: String = str(item[0])
		var pt: Vector2 = item[1] as Vector2
		var hit: bool = false
		for sr: Rect2 in solids:
			if sr.grow(-1.0).has_point(pt):
				hit = true
				break
		_check(not hit, "%s @ %s bebas dari kolisi CaravanStation" % [lbl, str(pt)])

	# Verifikasi padding >= 15 px dari CityWallR (merlon top y=580) & GateWallSideEV (left x=1924)
	if station != null:
		var porch_bottom: float = station.position.y - 3.0  # bbox y_max=349 -> -3 dari anchor 352 => 559
		var porch_right: float = station.position.x + 218.0  # bbox x_max=450 -> +218 dari anchor 232 => 1886
		_check(580.0 - porch_bottom >= 15.0, "Padding selatan ke merlon CityWallR (y=580) >= 15 px (aktual %.1f)" % (580.0 - porch_bottom))
		_check(1924.0 - porch_right >= 15.0, "Padding timur ke GateWallSideEV (x=1924) >= 15 px (aktual %.1f)" % (1924.0 - porch_right))

	root.remove_child(map_root)
	map_root.free()
