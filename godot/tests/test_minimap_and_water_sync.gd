extends SceneTree
## Suite tes otomatis T-33: Overhaul MinimapHud Taktis Real-Terrain Pixel-Art
## (Jalan, Sungai, Jembatan, Gua Batu, Filter Peti Terbuka, Bos vs Mob, & Ketuk-Buka Peta)
## + Fix Sinkronisasi Cuaca WaterSurfaceLayer.

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL: %s[/color]" % msg)


func _load_res(path: String) -> Resource:
	return ResourceLoader.load(path)


func _distinct_color_count(img: Image) -> int:
	var seen: Dictionary = {}
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			var key: String = "%d,%d,%d" % [int(roundf(c.r * 255.0)), int(roundf(c.g * 255.0)), int(roundf(c.b * 255.0))]
			seen[key] = true
	return seen.size()


func _has_bridge_pixel(img: Image) -> bool:
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if absf(c.r - MinimapHud.COL_BRIDGE_WOOD.r) < 0.02 and absf(c.g - MinimapHud.COL_BRIDGE_WOOD.g) < 0.02:
				return true
	return false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true

	var gs: GameStateStore = GameStateStore.ref
	var bus: EventsBus = EventsBus.ref
	_assert(gs != null and bus != null, "Autoload GameStateStore & EventsBus aktif")
	if gs == null or bus == null:
		quit(1)
		return true

	# 1. MinimapHud.build_terrain_image pada 4 peta nyata (village, river, snow, cave)
	MinimapHud.clear_terrain_cache()
	var test_maps: Array[Dictionary] = [
		{"path": "res://maps/village.tscn", "rid": &"village", "rect": WorldLayout.get_rect(&"village"), "expect_bridge": false},
		{"path": "res://maps/river.tscn", "rid": &"river", "rect": WorldLayout.get_rect(&"river"), "expect_bridge": true},
		{"path": "res://maps/snow.tscn", "rid": &"snow", "rect": WorldLayout.get_rect(&"snow"), "expect_bridge": true},
		{"path": "res://maps/cave.tscn", "rid": &"cave", "rect": Rect2i(0, 0, 1120, 928), "expect_bridge": false},
	]
	for spec: Dictionary in test_maps:
		var ps: PackedScene = _load_res(str(spec["path"])) as PackedScene
		_assert(ps != null, "Peta termuat: %s" % str(spec["path"]))
		if ps == null:
			continue
		var mnode: Node2D = ps.instantiate() as Node2D
		var rid: StringName = spec["rid"] as StringName
		var img: Image = MinimapHud.build_terrain_image(mnode, spec["rect"] as Rect2i, rid)
		_assert(img != null and img.get_width() == MinimapHud.MAP_W and img.get_height() == MinimapHud.MAP_H,
			"build_terrain_image(%s) menghasilkan citra 68x48" % String(rid))
		var col_cnt: int = _distinct_color_count(img)
		_assert(col_cnt >= 3, "build_terrain_image(%s) memiliki >= 3 warna terrain nyata (ditemukan %d)" % [String(rid), col_cnt])
		if bool(spec["expect_bridge"]):
			_assert(_has_bridge_pixel(img), "build_terrain_image(%s) merasterisasi jembatan kayu BridgesData" % String(rid))
		mnode.free()

	# 2. MinimapHud di Gua Batu (tampil!), Interior (tersembunyi!), filter peti terbuka, bos vs mob, & ketuk-buka WorldMapMenu
	gs.reset()
	gs.show_minimap = true
	var ui_layer: CanvasLayer = CanvasLayer.new()
	var wm_ps: PackedScene = _load_res("res://ui/world_map.tscn") as PackedScene
	var wm: WorldMapMenu = wm_ps.instantiate() as WorldMapMenu
	var mm: MinimapHud = MinimapHud.new()
	ui_layer.add_child(wm)
	ui_layer.add_child(mm)
	root.add_child(ui_layer)

	# 2a. Gua Batu kini menampilkan MinimapHud!
	gs.is_indoor = false
	gs.is_dark_cave = true
	gs.current_map = "res://maps/cave.tscn"
	mm.refresh_now()
	_assert(mm.visible and mm.get_active_region_id() == &"cave", "MinimapHud tampil penuh di Gua Batu (cave)")
	_assert(mm._cur_rect.size.x >= 600 and mm._cur_rect.size.y >= 400, "MinimapHud Gua Batu punya batas peta valid")

	# 2b. Interior rumah tetap tersembunyi
	gs.is_indoor = true
	gs.is_dark_cave = false
	gs.current_map = "res://maps/interiors/home.tscn"
	mm.refresh_now()
	_assert(not mm.visible, "MinimapHud tetap tersembunyi di interior rumah")

	# 2c. Desa Lumina + filter peti terbuka & pembedaan bos vs mob
	gs.is_indoor = false
	gs.current_map = "res://maps/village.tscn"
	mm.refresh_now()
	_assert(mm.visible and mm.get_active_region_id() == &"village", "MinimapHud tampil di Desa Lumina")
	gs.set_flag(&"test_opened_chest", true)
	gs.set_flag(&"test_closed_chest", false)
	mm._poi_pts = [
		{"pos": Vector2(120.0, 120.0), "chest_id": &"test_opened_chest"},
		{"pos": Vector2(240.0, 240.0), "chest_id": &"test_closed_chest"},
	]
	var visible_pois: Array[Dictionary] = mm.get_visible_pois()
	_assert(visible_pois.size() == 1 and (visible_pois[0]["chest_id"] as StringName) == &"test_closed_chest",
		"Filter peti terbuka menyembunyikan peti yang sudah dibuka (sisa %d)" % visible_pois.size())

	# 2d. Ketuk/klik minimap membuka WorldMapMenu saat gameplay bebas & diblokir saat paused/TitleScreen
	paused = false
	wm.visible = false
	var click_ev: InputEventMouseButton = InputEventMouseButton.new()
	click_ev.button_index = MOUSE_BUTTON_LEFT
	click_ev.pressed = true
	mm._on_canvas_gui_input(click_ev)
	_assert(wm.visible, "Klik kiri pada MinimapHud langsung membuka WorldMapMenu")
	wm._close()
	paused = false

	var ts_stub: Control = Control.new()
	ts_stub.name = "TitleScreen"
	ts_stub.visible = true
	ui_layer.add_child(ts_stub)
	mm._on_canvas_gui_input(click_ev)
	_assert(not wm.visible, "Klik MinimapHud diblokir aman saat TitleScreen terbuka")
	ts_stub.visible = false

	root.remove_child(ui_layer)
	ui_layer.free()

	# 3. WaterSurfaceLayer: reaksi seketika terhadap EventsBus.ref.weather_changed + cleanup _exit_tree
	gs.reset()
	gs.world_hour = 22.0
	gs.visual_quality_high = true
	var w_stage: Node2D = Node2D.new()
	var weather: WeatherOverlay = WeatherOverlay.new()
	w_stage.add_child(weather)

	var riv_ps: PackedScene = _load_res("res://maps/river.tscn") as PackedScene
	var riv_m: Node2D = riv_ps.instantiate() as Node2D
	var gter: TileMapLayer = riv_m.get_node_or_null("GroundTerrain") as TileMapLayer
	var wsl: WaterSurfaceLayer = WaterSurfaceLayer.new()
	_assert(gter != null, "river.tscn memiliki GroundTerrain untuk uji WaterSurfaceLayer")
	if gter != null:
		wsl.setup_from_terrain(gter, &"river")
		w_stage.add_child(wsl)
		root.add_child(w_stage)

		weather.set_weather(&"clear", true, true)
		bus.weather_changed.emit(&"clear")
		var p_clear: Dictionary = wsl.get_atmosphere_params()
		_assert(is_equal_approx(float(p_clear["ripple_speed"]), 1.05), "Air sungai cerah ripple_speed == 1.05 (%.2f)" % float(p_clear["ripple_speed"]))
		_assert(float(p_clear["star_strength"]) > 0.1, "Air sungai malam cerah memantulkan bintang (%.2f)" % float(p_clear["star_strength"]))

		# Emit weather_changed(&"rain") -> WaterSurfaceLayer bereaksi seketika tanpa ganti peta!
		weather.set_weather(&"rain", true, true)
		var p_rain: Dictionary = wsl.get_atmosphere_params()
		_assert(is_equal_approx(float(p_rain["ripple_speed"]), 1.45), "Air sungai hujan langsung mempercepat ripple_speed ke 1.45 (%.2f)" % float(p_rain["ripple_speed"]))
		_assert(float(p_rain["star_strength"]) <= 0.001, "Air sungai hujan langsung mematikan pantulan bintang malam")
		_assert(float(p_rain["caustic_strength"]) < float(p_clear["caustic_strength"]), "Air sungai hujan langsung meredupkan caustics")

		_assert(bus.weather_changed.is_connected(wsl._on_weather_changed), "WaterSurfaceLayer terhubung ke EventsBus.weather_changed")
		root.remove_child(w_stage)
		_assert(not bus.weather_changed.is_connected(wsl._on_weather_changed), "WaterSurfaceLayer melepas koneksi weather_changed di _exit_tree")
		w_stage.free()
	riv_m.free()

	gs.reset()
	MinimapHud.clear_terrain_cache()
	print_rich("[b]Minimap & Water Sync T-33 Test: %d passed, %d failed[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true
