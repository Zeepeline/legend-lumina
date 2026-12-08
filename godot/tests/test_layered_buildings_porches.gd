extends SceneTree
## Suite tes otomatis integrasi bangunan 4-layer (`LayeredBuilding` & `LayeredHousePolish`)
## serta keteraksesan teras depan (`PorchFloor`, Y-sort `Body`, Y-sort `FrontRailing`, `RoofFadeArea`),
## ekspansi `village.tscn` (64x63), `meadow.tscn`, `lake.tscn`, dan pemeriksaan kondisional Phase 2.

const LAYERED_ASSETS: Array[Array] = [
	["res://assets/art/buildings/layered/acad_main_porch_floor.png", 325, 315],
	["res://assets/art/buildings/layered/acad_main_body.png", 325, 315],
	["res://assets/art/buildings/layered/acad_main_front_railing.png", 325, 315],
	["res://assets/art/buildings/layered/acad_main_roof.png", 325, 315],
	["res://assets/art/buildings/layered/house_arka_porch_floor.png", 294, 277],
	["res://assets/art/buildings/layered/house_arka_body.png", 294, 277],
	["res://assets/art/buildings/layered/house_arka_front_railing.png", 294, 277],
	["res://assets/art/buildings/layered/house_arka_roof.png", 294, 277],
	["res://assets/art/buildings/layered/house_cottage_porch_floor.png", 200, 235],
	["res://assets/art/buildings/layered/house_cottage_body.png", 200, 235],
	["res://assets/art/buildings/layered/house_cottage_front_railing.png", 200, 235],
	["res://assets/art/buildings/layered/house_cottage_roof.png", 200, 235],
	["res://assets/art/buildings/layered/inn_porch_floor.png", 277, 279],
	["res://assets/art/buildings/layered/inn_body.png", 277, 279],
	["res://assets/art/buildings/layered/inn_front_railing.png", 277, 279],
	["res://assets/art/buildings/layered/inn_roof.png", 277, 279],
]

const PREFAB_SPECS: Array[Dictionary] = [
	{
		"path": "res://maps/buildings/layered_house_arka.tscn",
		"gap_center_x": -1.0,
		"porch_y": -42.0,
		"rail_test_y": -31.0,
		"left_rail_x": -73.0,
		"right_rail_x": 82.0,
		"wall_test_pt": Vector2(12.5, -99.0),
		"expect_window_glow": false,
	},
	{
		"path": "res://maps/buildings/layered_house_arka_flip.tscn",
		"gap_center_x": 1.0,
		"porch_y": -42.0,
		"rail_test_y": -31.0,
		"left_rail_x": -82.0,
		"right_rail_x": 73.0,
		"wall_test_pt": Vector2(-12.5, -99.0),
		"expect_window_glow": false,
	},
	{
		"path": "res://maps/buildings/layered_house_cottage.tscn",
		"gap_center_x": 30.5,
		"porch_y": -30.0,
		"rail_test_y": -20.5,
		"left_rail_x": -37.5,
		"right_rail_x": 72.5,
		"wall_test_pt": Vector2(1.0, -70.0),
		"expect_window_glow": false,
	},
	{
		"path": "res://maps/buildings/layered_house_cottage_flip.tscn",
		"gap_center_x": -30.5,
		"porch_y": -30.0,
		"rail_test_y": -20.5,
		"left_rail_x": -72.5,
		"right_rail_x": 37.5,
		"wall_test_pt": Vector2(-1.0, -70.0),
		"expect_window_glow": false,
	},
	{
		"path": "res://maps/buildings/layered_city_inn.tscn",
		"gap_center_x": 0.0,
		"porch_y": -32.0,
		"rail_test_y": -24.0,
		"left_rail_x": -73.5,
		"right_rail_x": 73.5,
		"wall_test_pt": Vector2(0.0, -99.0),
		"expect_window_glow": true,
	},
	{
		"path": "res://maps/buildings/layered_acad_main_hall.tscn",
		"gap_center_x": 0.0,
		"porch_y": -33.0,
		"rail_test_y": -25.0,
		"left_rail_x": -85.5,
		"right_rail_x": 85.5,
		"wall_test_pt": Vector2(0.0, -105.0),
		"expect_window_glow": true,
	},
]

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	TranslationServer.set_locale("id")
	_test_png_integrity()
	_test_all_prefabs()
	_test_village_integration()
	_test_meadow_and_lake_integration()
	_test_conditional_phase2_city_maps()
	print_rich(
		"[color=%s][b]=== test_layered_buildings_porches: %d lulus, %d gagal ===[/b][/color]"
		% ["green" if _failed == 0 else "red", _passed, _failed]
	)
	quit(0 if _failed == 0 else 1)
	return true


func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % msg)


func _test_png_integrity() -> void:
	for entry: Array in LAYERED_ASSETS:
		var path: String = String(entry[0])
		var exp_w: int = int(entry[1])
		var exp_h: int = int(entry[2])
		var abs_path: String = ProjectSettings.globalize_path(path)
		var img: Image = Image.load_from_file(abs_path)
		_check(img != null, "PNG termuat langsung: %s" % path)
		if img == null:
			continue
		if img.get_format() != Image.FORMAT_RGBA8:
			img.convert(Image.FORMAT_RGBA8)
		_check(
			img.get_width() == exp_w and img.get_height() == exp_h,
			"%s ukuran tepat %dx%d (dapat %dx%d)" % [path.get_file(), exp_w, exp_h, img.get_width(), img.get_height()]
		)
		var blk: int = 0
		var semi: int = 0
		for y: int in img.get_height():
			for x: int in img.get_width():
				var c: Color = img.get_pixel(x, y)
				if c.a8 > 0 and c.a8 < 255:
					semi += 1
				if c.a8 > 0 and c.r8 == 0 and c.g8 == 0 and c.b8 == 0:
					blk += 1
		_check(blk == 0, "%s bebas piksel #000000 (got %d)" % [path.get_file(), blk])
		_check(semi == 0, "%s bebas piksel semi-alpha (got %d)" % [path.get_file(), semi])


func _test_all_prefabs() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var eb: EventsBus = EventsBus.ref
	var saved_hour: float = gs.world_hour if gs != null else 10.0
	if gs != null:
		gs.world_hour = 21.0

	for spec: Dictionary in PREFAB_SPECS:
		var p: String = String(spec["path"])
		var label: String = p.get_file()
		var base_time_conns: int = eb.time_of_day_changed.get_connections().size() if eb != null else 0
		var base_weather_conns: int = eb.weather_changed.get_connections().size() if eb != null and eb.has_signal(&"weather_changed") else 0

		var ps: PackedScene = ResourceLoader.load(p) as PackedScene
		_check(ps != null, "%s dapat dimuat" % label)
		if ps == null:
			continue
		var inst: Node = ps.instantiate()
		_check(inst is LayeredBuilding, "%s root adalah LayeredBuilding" % label)
		if not (inst is LayeredBuilding):
			inst.free()
			continue
		var lb: LayeredBuilding = inst as LayeredBuilding
		root.add_child(lb)

		_check(lb.y_sort_enabled, "%s y_sort_enabled == true" % label)
		var porch_sp: Sprite2D = lb.get_node_or_null(^"PorchFloor") as Sprite2D
		var body: StaticBody2D = lb.get_node_or_null(^"Body") as StaticBody2D
		var body_sp: Sprite2D = lb.get_node_or_null(^"Body/Sprite2D") as Sprite2D
		var rail: StaticBody2D = lb.get_node_or_null(^"FrontRailing") as StaticBody2D
		var rail_sp: Sprite2D = lb.get_node_or_null(^"FrontRailing/Sprite2D") as Sprite2D
		var roof_sp: Sprite2D = lb.get_node_or_null(^"Roof") as Sprite2D
		var fade_area: Area2D = lb.get_node_or_null(^"RoofFadeArea") as Area2D
		var fade_col: CollisionShape2D = lb.get_node_or_null(^"RoofFadeArea/CollisionShape2D") as CollisionShape2D
		_check(porch_sp != null and porch_sp.texture != null, "%s punya PorchFloor" % label)
		_check(body != null and body_sp != null and body_sp.texture != null, "%s punya Body + Sprite2D" % label)
		_check(rail != null and rail_sp != null and rail_sp.texture != null, "%s punya FrontRailing + Sprite2D" % label)
		_check(roof_sp != null and roof_sp.texture != null, "%s punya Roof" % label)
		_check(fade_area != null and fade_col != null, "%s punya RoofFadeArea + CollisionShape2D" % label)

		_check(not _has_negative_scale_static_body(lb), "%s tidak punya StaticBody2D berskala negatif" % label)

		# Geometri keteraksesan teras & Y-sort: Body.y < porch_y < FrontRailing.y
		var body_rects: Array[Rect2] = _collect_local_rects(body, lb) if body != null else []
		var rail_rects: Array[Rect2] = _collect_local_rects(rail, lb) if rail != null else []
		var all_rects: Array[Rect2] = []
		all_rects.append_array(body_rects)
		all_rects.append_array(rail_rects)

		var gap_x: float = float(spec["gap_center_x"])
		var porch_y: float = float(spec["porch_y"])
		var rail_y: float = float(spec["rail_test_y"])
		_check(
			not _point_in_any_rect(Vector2(gap_x, rail_y), all_rects),
			"%s celah tangga teras (%.1f, %.1f) bebas kolider" % [label, gap_x, rail_y]
		)
		_check(
			not _point_in_any_rect(Vector2(gap_x, porch_y), all_rects),
			"%s dek teras (%.1f, %.1f) bebas kolider" % [label, gap_x, porch_y]
		)
		if body != null and rail != null:
			_check(
				body.position.y < porch_y and porch_y < rail.position.y,
				"%s urutan Y-sort teras valid (Body %.1f < Hero %.1f < Railing %.1f)" % [label, body.position.y, porch_y, rail.position.y]
			)
		_check(
			_point_in_any_rect(Vector2(float(spec["left_rail_x"]), rail_y), rail_rects),
			"%s railing depan kiri menutup kolider" % label
		)
		_check(
			_point_in_any_rect(Vector2(float(spec["right_rail_x"]), rail_y), rail_rects),
			"%s railing depan kanan menutup kolider" % label
		)
		_check(
			_point_in_any_rect(spec["wall_test_pt"] as Vector2, body_rects),
			"%s dinding Body memblokir jalan tembus" % label
		)

		# RoofFadeArea & perubahan opasitas atap 32%
		if fade_area != null:
			_check(fade_area.collision_mask == 2, "%s RoofFadeArea collision_mask == 2" % label)
			_check(fade_area.body_entered.is_connected(lb._on_roof_area_entered), "%s RoofFadeArea body_entered terhubung" % label)
			_check(fade_area.body_exited.is_connected(lb._on_roof_area_exited), "%s RoofFadeArea body_exited terhubung" % label)
		var mock_player: CharacterBody2D = CharacterBody2D.new()
		mock_player.add_to_group(&"player")
		lb._on_roof_area_entered(mock_player)
		_check(lb.is_roof_faded() and roof_sp != null and is_equal_approx(roof_sp.modulate.a, 0.32), "%s atap memudar ke 0.32 saat pemain di belakang" % label)
		lb._on_roof_area_exited(mock_player)
		_check(not lb.is_roof_faded() and roof_sp != null and is_equal_approx(roof_sp.modulate.a, 1.0), "%s atap kembali 1.0 saat pemain keluar" % label)
		mock_player.free()

		# Polish dasar & Night glow alignment (termasuk varian flip)
		_check(lb.get_node_or_null(^"GroundContactShadow") != null, "%s punya GroundContactShadow dari LayeredHousePolish" % label)
		_check(porch_sp != null and porch_sp.get_node_or_null(^"PorchWallShadow") != null, "%s punya PorchWallShadow di atas PorchFloor" % label)
		_check(lb._porch_light != null and lb._porch_light.visible, "%s PorchLight menyala saat jam 21.0" % label)
		if bool(spec["expect_window_glow"]):
			_check(lb._window_glow != null and lb._window_glow.visible, "%s WindowGlow menyala saat jam 21.0" % label)
		if lb._window_glow != null and body_sp != null:
			_check(
				lb._window_glow.flip_h == body_sp.flip_h,
				"%s WindowGlow.flip_h (%s) == Body/Sprite2D.flip_h (%s)" % [label, str(lb._window_glow.flip_h), str(body_sp.flip_h)]
			)
		if lb._curtain_overlay != null and body_sp != null:
			_check(
				lb._curtain_overlay.flip_h == body_sp.flip_h,
				"%s CurtainSway.flip_h == Body/Sprite2D.flip_h" % label
			)

		root.remove_child(lb)
		lb.free()
		if eb != null:
			_check(
				eb.time_of_day_changed.get_connections().size() == base_time_conns,
				"%s 0 kebocoran koneksi time_of_day_changed setelah free()" % label
			)
			if eb.has_signal(&"weather_changed"):
				_check(
					eb.weather_changed.get_connections().size() == base_weather_conns,
					"%s 0 kebocoran koneksi weather_changed setelah free()" % label
				)

	if gs != null:
		gs.world_hour = saved_hour


func _test_village_integration() -> void:
	var eb: EventsBus = EventsBus.ref
	var base_conns: int = eb.time_of_day_changed.get_connections().size() if eb != null else 0

	var ps: PackedScene = ResourceLoader.load("res://maps/village.tscn") as PackedScene
	_check(ps != null, "village.tscn dapat dimuat")
	if ps == null:
		return
	var vmap: Node2D = ps.instantiate() as Node2D
	root.add_child(vmap)

	var ground: TileMapLayer = vmap.get_node_or_null(^"GroundTerrain") as TileMapLayer
	_check(ground != null, "village.tscn punya GroundTerrain")
	if ground != null:
		var used: Rect2i = ground.get_used_rect()
		_check(used.size == Vector2i(64, 63), "village GroundTerrain berukuran 64x63 (dapat %s)" % str(used.size))

	var ysorted: Node2D = vmap.get_node_or_null(^"YSorted") as Node2D
	_check(ysorted != null, "village.tscn punya YSorted")
	if ysorted == null:
		root.remove_child(vmap)
		vmap.free()
		return

	var houses: Array[String] = ["HouseArka", "VillageRanch", "HouseSouth", "HouseLastri", "Inn"]
	var v_wm: Node2D = ysorted.get_node_or_null(^"Windmill") as Node2D
	_check(v_wm != null, "village.tscn memiliki Windmill di sisi ladang gandum timur")
	var building_solids: Array[Rect2] = []
	for hname: String in houses:
		var node: Node = ysorted.get_node_or_null(NodePath(hname))
		_check(node is LayeredBuilding, "village/YSorted/%s adalah LayeredBuilding" % hname)
		if node is LayeredBuilding:
			var lb: LayeredBuilding = node as LayeredBuilding
			_check(lb.get_node_or_null(^"GroundContactShadow") != null, "village/%s punya GroundContactShadow" % hname)
			_check(lb.get_node_or_null(^"GroundGrassTufts") != null, "village/%s punya GroundGrassTufts" % hname)
			_check(lb.get_node_or_null(^"BuildingMicroAnimRig") != null, "village/%s punya BuildingMicroAnimRig" % hname)
			for child_n: String in ["Body", "FrontRailing"]:
				var col_parent: Node2D = lb.get_node_or_null(NodePath(child_n)) as Node2D
				if col_parent != null:
					building_solids.append_array(_collect_local_rects(col_parent, vmap))

	for mark_name: String in ["DoorHome", "DoorInn", "DoorLinaHome", "SpawnPoints/FromHome", "SpawnPoints/FromInn", "SpawnPoints/FromLinaHome"]:
		var mk: Node2D = vmap.get_node_or_null(NodePath(mark_name)) as Node2D
		_check(mk != null, "village punya marker %s" % mark_name)
		if mk != null:
			_check(
				not _point_in_any_rect(mk.position, building_solids),
				"village %s @ %s bebas kolider bangunan" % [mark_name, str(mk.position)]
			)

	root.remove_child(vmap)
	vmap.free()
	if eb != null:
		_check(eb.time_of_day_changed.get_connections().size() == base_conns, "village.tscn bebas kebocoran koneksi EventsBus setelah free()")


func _test_meadow_and_lake_integration() -> void:
	var m_ps: PackedScene = ResourceLoader.load("res://maps/meadow.tscn") as PackedScene
	_check(m_ps != null, "meadow.tscn dapat dimuat")
	if m_ps != null:
		var mmap: Node2D = m_ps.instantiate() as Node2D
		root.add_child(mmap)
		var mys: Node2D = mmap.get_node_or_null(^"YSorted") as Node2D
		_check(mys != null, "meadow punya YSorted")
		if mys != null:
			_check(mys.get_node_or_null(^"HouseMeadowW") is LayeredBuilding, "meadow/HouseMeadowW adalah LayeredBuilding")
			_check(mys.get_node_or_null(^"HouseMeadowE") is LayeredBuilding, "meadow/HouseMeadowE adalah LayeredBuilding")
			_check(mys.get_node_or_null(^"Windmill") != null, "meadow/Windmill tetap utuh")
		_check(mmap.get_node_or_null(^"Bridge_0") != null, "meadow/Bridge_0 tetap utuh")
		root.remove_child(mmap)
		mmap.free()

	var l_ps: PackedScene = ResourceLoader.load("res://maps/lake.tscn") as PackedScene
	_check(l_ps != null, "lake.tscn dapat dimuat")
	if l_ps != null:
		var lmap: Node2D = l_ps.instantiate() as Node2D
		root.add_child(lmap)
		var lys: Node2D = lmap.get_node_or_null(^"YSorted") as Node2D
		_check(lys != null and lys.get_node_or_null(^"HouseLake") is LayeredBuilding, "lake/HouseLake adalah LayeredBuilding")
		root.remove_child(lmap)
		lmap.free()


func _test_conditional_phase2_city_maps() -> void:
	var kp_ps: PackedScene = ResourceLoader.load("res://maps/kpasar.tscn") as PackedScene
	if kp_ps != null:
		var kp: Node2D = kp_ps.instantiate() as Node2D
		root.add_child(kp)
		var kinn: Node = kp.get_node_or_null(^"YSorted/PasarInnBldg")
		if kinn is LayeredBuilding:
			var solids: Array[Rect2] = _collect_local_rects(kinn, kp)
			for mpath: String in ["DoorKInn", "SpawnPoints/FromKInn"]:
				var mk: Node2D = kp.get_node_or_null(NodePath(mpath)) as Node2D
				_check(mk != null and not _point_in_any_rect(mk.position, solids), "kpasar %s bebas kolider PasarInnBldg" % mpath)
		root.remove_child(kp)
		kp.free()

	var ka_ps: PackedScene = ResourceLoader.load("res://maps/kakademi.tscn") as PackedScene
	if ka_ps != null:
		var ka: Node2D = ka_ps.instantiate() as Node2D
		root.add_child(ka)
		var sc: Node = ka.get_node_or_null(^"YSorted/StudentCenter")
		_check(sc is LayeredBuilding, "kakademi/StudentCenter tetap LayeredBuilding")
		if sc != null:
			_check(sc.get_node_or_null(^"FrontRailing/Sprite2D") == null, "kakademi/StudentCenter tetap utuh sesuai edit pemilik (tanpa FrontRailing/Sprite2D)")
		var hall: Node = ka.get_node_or_null(^"YSorted/AcadMainHall")
		if hall is LayeredBuilding:
			var solids_a: Array[Rect2] = _collect_local_rects(hall, ka)
			for mpath_a: String in ["DoorArsip", "SpawnPoints/FromArsip"]:
				var mka: Node2D = ka.get_node_or_null(NodePath(mpath_a)) as Node2D
				_check(mka != null and not _point_in_any_rect(mka.position, solids_a), "kakademi %s bebas kolider AcadMainHall" % mpath_a)
		root.remove_child(ka)
		ka.free()


func _has_negative_scale_static_body(node: Node) -> bool:
	if node is StaticBody2D:
		var sb: StaticBody2D = node as StaticBody2D
		if sb.scale.x < 0.0 or sb.scale.y < 0.0:
			return true
	for ch: Node in node.get_children():
		if _has_negative_scale_static_body(ch):
			return true
	return false


func _collect_local_rects(node: Node, rel_root: Node2D) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var root_xf_inv: Transform2D = rel_root.global_transform.affine_inverse()
	_collect_rects_rec(node, root_xf_inv, out)
	return out


func _collect_rects_rec(node: Node, root_xf_inv: Transform2D, out: Array[Rect2]) -> void:
	if node is CollisionShape2D:
		var cs: CollisionShape2D = node as CollisionShape2D
		if not cs.disabled and cs.shape is RectangleShape2D:
			var par: Node = cs.get_parent()
			if par is StaticBody2D:
				var xf: Transform2D = root_xf_inv * cs.global_transform
				var sz: Vector2 = (cs.shape as RectangleShape2D).size * xf.get_scale().abs()
				out.append(Rect2(xf.origin - sz * 0.5, sz))
	for ch: Node in node.get_children():
		_collect_rects_rec(ch, root_xf_inv, out)


func _point_in_any_rect(pt: Vector2, rects: Array[Rect2]) -> bool:
	for r: Rect2 in rects:
		if r.has_point(pt):
			return true
	return false
