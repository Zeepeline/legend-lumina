extends SceneTree
## Suite tes otomatis integrasi in-game Contact Shadow + Ground Blending + Micro-Animations
## (`BuildingGroundPolish`) pada `BuildingProp` & `LayeredBuilding` lintas bioma.

const FX_FILES: Array[String] = [
	"res://assets/art/fx/building_life/fx_porch_lantern_4f.png",
	"res://assets/art/fx/building_life/fx_academy_banner_4f.png",
	"res://assets/art/fx/building_life/fx_grass_tuft_sway_4f.png",
	"res://assets/art/fx/building_life/fx_sakura_petal_4f.png",
	"res://assets/art/fx/building_life/fx_butterfly_4f.png",
	"res://assets/art/fx/building_life/fx_citywall_banner_4f.png",
	"res://assets/art/fx/building_life/fx_citywall_torch_4f.png",
]

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	_test_fx_textures_crisp()
	_test_village_buildings()
	_test_meadow_windmill_and_cottages()
	_test_academy_layered_and_campus_buildings()
	_test_city_paving_no_false_grass()
	_test_city_walls_and_gatehouse()
	print_rich(
		"[color=%s][b]=== test_building_ground_polish: %d lulus, %d gagal ===[/b][/color]"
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


func _audit_crisp_image(img: Image, label: String) -> void:
	var blk: int = 0
	var semi: int = 0
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a8 > 0 and c.a8 < 255:
				semi += 1
			if c.a8 > 0 and c.r8 == 0 and c.g8 == 0 and c.b8 == 0:
				blk += 1
	_check(blk == 0, "%s bebas piksel #000000 (got %d)" % [label, blk])
	_check(semi == 0, "%s bebas semi-alpha (got %d)" % [label, semi])


func _test_fx_textures_crisp() -> void:
	for p: String in FX_FILES:
		var tex: Texture2D = ResourceLoader.load(p) as Texture2D
		_check(tex != null, "Tekstur FX dapat dimuat: %s" % p)
		if tex == null:
			continue
		var img: Image = tex.get_image()
		if img.is_compressed():
			img.decompress()
		if img.get_format() != Image.FORMAT_RGBA8:
			img.convert(Image.FORMAT_RGBA8)
		_check(img.get_width() % 4 == 0 and img.get_height() >= 12, "Ukuran 4-frame valid: %s" % p)
		_audit_crisp_image(img, p.get_file())


func _test_village_buildings() -> void:
	var eb: EventsBus = EventsBus.ref
	var base_conns: int = eb.time_of_day_changed.get_connections().size() if eb != null else 0

	var ps: PackedScene = ResourceLoader.load("res://maps/village.tscn") as PackedScene
	_check(ps != null, "village.tscn dapat dimuat")
	if ps == null:
		return
	var vmap: Node2D = ps.instantiate() as Node2D
	root.add_child(vmap)
	var ysorted: Node2D = vmap.get_node_or_null(^"YSorted") as Node2D
	_check(ysorted != null, "village.tscn memiliki YSorted")
	if ysorted != null:
		for bname: String in ["VillageRanch", "Inn", "HouseArka"]:
			var b: Node2D = ysorted.get_node_or_null(NodePath(bname)) as Node2D
			_check(b != null, "Bangunan desa ada: %s" % bname)
			if b == null:
				continue
			var sh: Node2D = b.get_node_or_null(^"GroundContactShadow") as Node2D
			_check(sh != null and sh.z_index == -2, "%s punya GroundContactShadow (z=-2)" % bname)
			var tufts: Sprite2D = b.get_node_or_null(^"GroundGrassTufts") as Sprite2D
			_check(tufts != null and tufts.z_index == 1 and tufts.texture != null, "%s punya GroundGrassTufts (z=1)" % bname)
			if tufts != null and tufts.texture != null:
				_audit_crisp_image(tufts.texture.get_image(), bname + "/GroundGrassTufts")
		var arka: Node2D = ysorted.get_node_or_null(^"HouseArka") as Node2D
		if arka != null:
			var mrig: Node2D = arka.get_node_or_null(^"BuildingMicroAnimRig") as Node2D
			_check(mrig != null and mrig.get_child_count() >= 2, "HouseArka punya BuildingMicroAnimRig aktif")
			var apron: Sprite2D = arka.get_node_or_null(^"GroundDirtApron") as Sprite2D
			if apron != null and apron.texture != null:
				_check(apron.z_index == -1, "HouseArka GroundDirtApron z_index == -1")
				_audit_crisp_image(apron.texture.get_image(), "HouseArka/GroundDirtApron")

	root.remove_child(vmap)
	vmap.free()
	if eb != null:
		_check(
			eb.time_of_day_changed.get_connections().size() == base_conns,
			"0 signal leak time_of_day_changed seusai free village.tscn"
		)


func _body_collides_point(body: Node2D, world_pt: Vector2, pad: float = 0.0) -> bool:
	for ch: Node in body.get_children():
		if not (ch is CollisionShape2D):
			continue
		var cs: CollisionShape2D = ch as CollisionShape2D
		if cs.disabled or cs.shape == null:
			continue
		var local_pt: Vector2 = world_pt - cs.global_position
		if cs.shape is RectangleShape2D:
			var half: Vector2 = (cs.shape as RectangleShape2D).size * 0.5 + Vector2(pad, pad)
			if absf(local_pt.x) <= half.x and absf(local_pt.y) <= half.y:
				return true
		elif cs.shape is ConvexPolygonShape2D:
			var pts: PackedVector2Array = (cs.shape as ConvexPolygonShape2D).points
			if Geometry2D.is_point_in_polygon(local_pt, pts):
				return true
			if pad > 0.0 and pts.size() >= 2:
				for j: int in pts.size():
					var seg_a: Vector2 = pts[j]
					var seg_b: Vector2 = pts[(j + 1) % pts.size()]
					if Geometry2D.get_closest_point_to_segment(local_pt, seg_a, seg_b).distance_to(local_pt) <= pad:
						return true
	return false


func _test_meadow_windmill_and_cottages() -> void:
	# 1. Audit kemurnian piksel & ukuran Full Arch menara kincir + bilah rotasi 24-frame
	var wm_tex: Texture2D = ResourceLoader.load("res://assets/art/buildings/sp_b_windmill.png") as Texture2D
	var bl_tex: Texture2D = ResourceLoader.load("res://assets/art/buildings/sp_b_blades_rot.png") as Texture2D
	_check(wm_tex != null and bl_tex != null, "Tekstur kincir Full Arch & bilah rotasi dapat dimuat")
	if wm_tex != null:
		var wimg: Image = wm_tex.get_image()
		if wimg.is_compressed():
			wimg.decompress()
		if wimg.get_format() != Image.FORMAT_RGBA8:
			wimg.convert(Image.FORMAT_RGBA8)
		_check(
			wimg.get_width() == 200 and wimg.get_height() == 258,
			"sp_b_windmill.png berukuran Full Arch 200x258 (got %dx%d)" % [wimg.get_width(), wimg.get_height()]
		)
		_audit_crisp_image(wimg, "sp_b_windmill.png")
		_check(
			NightLightFx.is_lit_building_path("res://assets/art/buildings/sp_b_windmill.png"),
			"NightLightFx mengenali sp_b_windmill.png sebagai bangunan berlampu malam"
		)
		_check(
			NightLightFx.window_glow_for(wm_tex) != null,
			"NightLightFx membangkitkan glow jendela Gotik kincir angin"
		)
	if bl_tex != null:
		var bimg: Image = bl_tex.get_image()
		if bimg.is_compressed():
			bimg.decompress()
		if bimg.get_format() != Image.FORMAT_RGBA8:
			bimg.convert(Image.FORMAT_RGBA8)
		_check(
			bimg.get_width() == 5184 and bimg.get_height() == 216,
			"sp_b_blades_rot.png berukuran 5184x216 (24x216) (got %dx%d)" % [bimg.get_width(), bimg.get_height()]
		)
		_audit_crisp_image(bimg, "sp_b_blades_rot.png")

	# 2. Uji kincir Padang Angin (meadow.tscn): Y-sort oktagonal, kolisi konveks, peek, rotor, & pohon
	var ps: PackedScene = ResourceLoader.load("res://maps/meadow.tscn") as PackedScene
	_check(ps != null, "meadow.tscn dapat dimuat")
	if ps == null:
		return
	var mmap: Node2D = ps.instantiate() as Node2D
	root.add_child(mmap)
	var ysorted: Node2D = mmap.get_node_or_null(^"YSorted") as Node2D
	if ysorted != null:
		var wm: Node2D = ysorted.get_node_or_null(^"Windmill") as Node2D
		_check(wm != null, "Padang Angin memiliki Kincir Angin (Windmill)")
		if wm != null:
			_check(wm.y_sort_enabled, "Windmill mengaktifkan y_sort_enabled untuk irisan oktagonal")
			var base_spr: Sprite2D = wm.get_node_or_null(^"Sprite2D") as Sprite2D
			_check(
				base_spr != null and is_zero_approx(base_spr.self_modulate.a),
				"Sprite2D induk kincir self_modulate.a == 0.0 agar irisan Y-sort menggantikan tanpa matikan WindowGlow"
			)
			var slice_sum_w: float = 0.0
			var slice_cnt: int = 0
			for si: int in 7:
				var sl: Sprite2D = wm.get_node_or_null(NodePath("WindmillYSlice_%d" % si)) as Sprite2D
				if sl != null:
					slice_cnt += 1
					slice_sum_w += sl.region_rect.size.x
			var sl0: Sprite2D = wm.get_node_or_null(^"WindmillYSlice_0") as Sprite2D
			var sl6: Sprite2D = wm.get_node_or_null(^"WindmillYSlice_6") as Sprite2D
			_check(slice_cnt == 7 and is_equal_approx(slice_sum_w, 200.0), "7 WindmillYSlice mencakup lebar 200 px penuh")
			_check(
				sl0 != null and sl6 != null and is_equal_approx(sl0.position.y, -44.0) and is_equal_approx(sl6.position.y, -44.0),
				"WindmillYSlice_0 (gudang kiri) & WindmillYSlice_6 (oktagonal kanan) ber-Y-sort di -44 px"
			)
			_check(
				sl0 != null and sl0.get_node_or_null(^"WindowGlow") != null and base_spr != null and base_spr.get_node_or_null(^"WindowGlow") == null,
				"WindowGlow malam menempel di WindmillYSlice_0 (bukan Sprite2D induk) agar Y-sort konsisten di depan gudang kiri"
			)

			var main_cs: CollisionShape2D = wm.get_node_or_null(^"CollisionShape2D") as CollisionShape2D
			var shed_cs: CollisionShape2D = wm.get_node_or_null(^"CollisionShape2D_Shed") as CollisionShape2D
			_check(
				main_cs != null and main_cs.shape is ConvexPolygonShape2D and shed_cs != null,
				"Windmill memakai ConvexPolygonShape2D oktagonal + CollisionShape2D_Shed"
			)
			_check(
				not _body_collides_point(wm, wm.global_position + Vector2(90.0, -24.0)),
				"Rumput sisi miring kanan kincir (90,-24) bebas diinjak Hero"
			)
			_check(
				_body_collides_point(wm, wm.global_position + Vector2(0.0, -32.0)),
				"Badan tengah menara kincir (0,-32) memblokir Hero dengan benar"
			)

			var rotor: WindmillRotor = wm.get_node_or_null(^"WindmillRotor") as WindmillRotor
			_check(rotor != null, "Windmill memiliki WindmillRotor aktif")
			if rotor != null:
				_check(
					rotor.position.is_equal_approx(Vector2(15.0, -164.0)),
					"Poros WindmillRotor tepat di ujung as menara (15, -164)"
				)
				_check(rotor.hframes == 24 and rotor.z_index == 2, "WindmillRotor memakai 24 frame pada z_index=2")
				var f0: int = rotor.frame
				rotor._process(0.25)
				rotor._process(0.25)
				_check(rotor.frame != f0, "WindmillRotor berputar memajukan frame saat _process berjalan (%d -> %d)" % [f0, rotor.frame])

			wm.call("_set_peek_state", true)
			_check(
				sl0 != null and sl6 != null and rotor != null
				and sl0.material is ShaderMaterial
				and sl6.material is ShaderMaterial
				and rotor.material is ShaderMaterial,
				"_set_peek_state(true) memasang ShaderMaterial peek_through ke seluruh slice & WindmillRotor"
			)
			wm.call("_set_peek_state", false)

			_check(wm.get_node_or_null(^"GroundContactShadow") != null, "Windmill punya GroundContactShadow")
			var bsh: Node2D = wm.get_node_or_null(^"WindmillBladeShadow") as Node2D
			_check(bsh != null and bsh.z_index == -2, "Windmill punya WindmillBladeShadow berputar (z=-2)")
			_check(wm.get_node_or_null(^"GroundDirtApron") != null, "Windmill punya GroundDirtApron di pintu lengkung")
			_check(wm.get_node_or_null(^"GroundGrassTufts") != null, "Windmill punya GroundGrassTufts di atas rumput padang")
			_check(
				not _body_collides_point(wm, Vector2(284.0, 212.0)) and not _body_collides_point(wm, Vector2(316.0, 212.0)),
				"Titik kumpul NPC meadow_windmill (284,212)/(316,212) bebas dari kolisi kincir"
			)

		var trapped_trees: int = 0
		for ch: Node in ysorted.get_children():
			if ch is Node2D and String(ch.name).begins_with("NatTree_"):
				var tp: Vector2 = (ch as Node2D).position
				if tp.x >= 205.0 and tp.x <= 390.0 and tp.y >= 55.0 and tp.y <= 185.0:
					trapped_trees += 1
		_check(trapped_trees == 0, "0 pohon NatTree_ tertimpa/mencuat dari balik menara kincir meadow (got %d)" % trapped_trees)

	root.remove_child(mmap)
	mmap.free()

	# 3. Uji kincir Jalur Sungai Senja (river.tscn): bebas menimpa peti harta RiverChest1
	var rps: PackedScene = ResourceLoader.load("res://maps/river.tscn") as PackedScene
	_check(rps != null, "river.tscn dapat dimuat")
	if rps != null:
		var rmap: Node2D = rps.instantiate() as Node2D
		root.add_child(rmap)
		var rys: Node2D = rmap.get_node_or_null(^"YSorted") as Node2D
		if rys != null:
			var rwm: Node2D = rys.get_node_or_null(^"RiverWindmill") as Node2D
			var chest: Node2D = rys.get_node_or_null(^"RiverChest1") as Node2D
			_check(rwm != null and rwm.get_node_or_null(^"WindmillRotor") != null, "RiverWindmill & rotornya terpasang di river.tscn")
			if rwm != null:
				_check(
					rwm.position.y >= 264.0,
					"RiverWindmill (y=%.1f) berada penuh di dalam batas atas peta (y>=264 bebas void)" % rwm.position.y
				)
			if rwm != null and chest != null:
				_check(
					not _body_collides_point(rwm, chest.global_position, 6.0),
					"RiverChest1 tidak tertutup kolisi RiverWindmill"
				)
		root.remove_child(rmap)
		rmap.free()


func _test_academy_layered_and_campus_buildings() -> void:
	var eb: EventsBus = EventsBus.ref
	var base_conns: int = eb.time_of_day_changed.get_connections().size() if eb != null else 0

	var ps: PackedScene = ResourceLoader.load("res://maps/kakademi.tscn") as PackedScene
	_check(ps != null, "kakademi.tscn dapat dimuat")
	if ps == null:
		return
	var amap: Node2D = ps.instantiate() as Node2D
	root.add_child(amap)
	var ysorted: Node2D = amap.get_node_or_null(^"YSorted") as Node2D
	if ysorted != null:
		var sc: LayeredBuilding = ysorted.get_node_or_null(^"StudentCenter") as LayeredBuilding
		_check(sc != null, "StudentCenter terpasang di kakademi")
		if sc != null:
			_check(sc.get_node_or_null(^"GroundContactShadow") != null, "StudentCenter punya GroundContactShadow")
			_check(sc.get_node_or_null(^"PorchFloor/PorchWallShadow") != null, "StudentCenter punya PorchWallShadow di atas PorchFloor")
			_check(
				sc.get_node_or_null(^"GroundGrassTuftsRear") != null or sc.get_node_or_null(^"GroundGrassTufts") != null,
				"StudentCenter punya GroundGrassTufts di relung/tepi taman"
			)
			_check(sc.get_node_or_null(^"ChimneySmokeRig") != null, "StudentCenter punya ChimneySmokeRig kafe")
			_check(sc.get_node_or_null(^"BuildingMicroAnimRig") != null, "StudentCenter punya BuildingMicroAnimRig sakura/kupu")

		for cname: String in ["AcadGreenhouseW", "AcadDormW", "AcadDormE"]:
			var cb: Node2D = ysorted.get_node_or_null(NodePath(cname)) as Node2D
			_check(cb != null, "Bangunan kampus ada: %s" % cname)
			if cb != null:
				_check(cb.get_node_or_null(^"GroundContactShadow") != null, "%s punya GroundContactShadow" % cname)
				_check(cb.get_node_or_null(^"BuildingMicroAnimRig") != null, "%s punya BuildingMicroAnimRig" % cname)
				if cname.begins_with("AcadDorm"):
					_check(cb.get_node_or_null(^"ChimneySmokeRig") != null, "%s punya ChimneySmokeRig" % cname)

		# Pastikan meja kafe & bangku taman TIDAK dianggap bangunan ber-apron
		var tbl: Node = ysorted.get_node_or_null(^"AcadCafeTable0")
		if tbl != null:
			_check(tbl.get_node_or_null(^"GroundDirtApron") == null, "AcadCafeTable0 tidak dipasangi GroundDirtApron")

	root.remove_child(amap)
	amap.free()
	if eb != null:
		_check(
			eb.time_of_day_changed.get_connections().size() == base_conns,
			"0 signal leak time_of_day_changed seusai free kakademi.tscn"
		)


func _test_city_paving_no_false_grass() -> void:
	var ps: PackedScene = ResourceLoader.load("res://maps/kpasar.tscn") as PackedScene
	_check(ps != null, "kpasar.tscn dapat dimuat")
	if ps == null:
		return
	var cmap: Node2D = ps.instantiate() as Node2D
	root.add_child(cmap)
	var ysorted: Node2D = cmap.get_node_or_null(^"YSorted") as Node2D
	var checked_stone_bld: int = 0
	var false_aprons: int = 0
	if ysorted != null:
		for ch: Node in ysorted.get_children():
			if (ch is BuildingProp or ch is LayeredBuilding) and ch.get_node_or_null(^"GroundContactShadow") != null:
				checked_stone_bld += 1
				if ch.get_node_or_null(^"GroundDirtApron") != null:
					false_aprons += 1
	_check(checked_stone_bld >= 4, "Bangunan pasar kota mendapat GroundContactShadow (%d)" % checked_stone_bld)
	_check(false_aprons == 0, "0 bangunan paving batu kpasar dipasangi GroundDirtApron tanah (got %d)" % false_aprons)
	root.remove_child(cmap)
	cmap.free()


func _test_city_walls_and_gatehouse() -> void:
	var wall_specs: Dictionary = {
		"res://assets/art/buildings/sp_b_gatehouse.png": Vector2i(264, 228),
		"res://assets/art/buildings/sp_b_citywall_h.png": Vector2i(112, 116),
		"res://assets/art/buildings/sp_b_citywall_l.png": Vector2i(488, 116),
		"res://assets/art/buildings/sp_b_citywall_r.png": Vector2i(486, 116),
		"res://assets/art/buildings/sp_b_citywall_tower.png": Vector2i(108, 176),
		"res://assets/art/buildings/sp_b_citywall_v.png": Vector2i(56, 140),
	}
	for wp: String in wall_specs.keys():
		var wtex: Texture2D = ResourceLoader.load(wp) as Texture2D
		_check(wtex != null, "Aset tembok kota dapat dimuat: %s" % wp.get_file())
		if wtex == null:
			continue
		var exp_sz: Vector2i = wall_specs[wp] as Vector2i
		var img: Image = wtex.get_image()
		if img.is_compressed():
			img.decompress()
		if img.get_format() != Image.FORMAT_RGBA8:
			img.convert(Image.FORMAT_RGBA8)
		_check(
			img.get_width() == exp_sz.x and img.get_height() == exp_sz.y,
			"%s ukuran tepat %dx%d (got %dx%d)" % [wp.get_file(), exp_sz.x, exp_sz.y, img.get_width(), img.get_height()]
		)
		_audit_crisp_image(img, wp.get_file())
		var dark_cnt: int = 0
		for py: int in img.get_height():
			for px: int in img.get_width():
				var c: Color = img.get_pixel(px, py)
				if c.a > 0.5 and c.r < 0.08 and c.g < 0.08 and c.b < 0.08:
					dark_cnt += 1
		_check(dark_cnt == 0, "%s 0 piksel hitam ekstrem <0.08 (got %d)" % [wp.get_file(), dark_cnt])

		if wp.ends_with("sp_b_gatehouse.png"):
			var arch_px: int = 0
			for ay: int in range(172, 226):
				for ax: int in range(102, 162):
					if img.get_pixel(ax, ay).a8 > 0:
						arch_px += 1
			_check(arch_px == 0, "Gatehouse lorong gerbang terbuka penuh (got %d px)" % arch_px)

	var gh_tex: Texture2D = ResourceLoader.load("res://assets/art/buildings/sp_b_gatehouse.png") as Texture2D
	var tw_tex: Texture2D = ResourceLoader.load("res://assets/art/buildings/sp_b_citywall_tower.png") as Texture2D
	_check(NightLightFx.classify_building_light_profile("sp_b_gatehouse.png") == "all_night", "Gatehouse profil all_night")
	_check(NightLightFx.classify_building_light_profile("sp_b_citywall_tower.png") == "all_night", "CityWallTower profil all_night")
	var gh_glow: Texture2D = NightLightFx.window_glow_for(gh_tex)
	var tw_glow: Texture2D = NightLightFx.window_glow_for(tw_tex)
	_check(gh_glow != null, "NightLightFx mendeteksi jendela Gotik menara Gatehouse")
	_check(tw_glow != null, "NightLightFx mendeteksi jendela Gotik menara sudut")
	if gh_glow != null:
		var g_img: Image = gh_glow.get_image()
		var shield_lit: int = 0
		for sy: int in range(104, 135):
			for sx: int in range(118, 147):
				if g_img.get_pixel(sx, sy).a8 > 0:
					shield_lit += 1
		_check(shield_lit == 0, "Tameng marun Gatehouse 0 false-glow malam (got %d px)" % shield_lit)

	var eb: EventsBus = EventsBus.ref
	var base_conns: int = eb.time_of_day_changed.get_connections().size() if eb != null else 0
	var g_ps: PackedScene = ResourceLoader.load("res://maps/kgate.tscn") as PackedScene
	_check(g_ps != null, "kgate.tscn dapat dimuat")
	if g_ps == null:
		return
	var gmap: Node2D = g_ps.instantiate() as Node2D
	root.add_child(gmap)
	var ys: Node2D = gmap.get_node_or_null(^"YSorted") as Node2D
	_check(ys != null, "kgate.tscn memiliki YSorted")
	if ys != null:
		for nname: String in ["Gatehouse", "CityWallL", "CityWallR"]:
			var bn: Node2D = ys.get_node_or_null(NodePath(nname)) as Node2D
			_check(bn != null, "Node gerbang ada di kgate: %s" % nname)
			if bn != null:
				_check(bn.get_node_or_null(^"GroundContactShadow") != null, "%s punya GroundContactShadow" % nname)
				_check(bn.get_node_or_null(^"BuildingMicroAnimRig") != null, "%s punya BuildingMicroAnimRig" % nname)
				_check(bn.get_node_or_null(^"FadeArea") != null, "%s punya FadeArea" % nname)
				_check(bn.get_node_or_null(^"GroundDirtApron") == null, "%s bebas GroundDirtApron" % nname)
		var gh_body: StaticBody2D = ys.get_node_or_null(^"Gatehouse") as StaticBody2D
		if gh_body != null:
			var free_center: bool = true
			var probe_pt: Vector2 = Vector2(1300.0, 680.0)
			for child: Node in gh_body.get_children():
				var cs: CollisionShape2D = child as CollisionShape2D
				if cs != null and cs.shape is RectangleShape2D:
					var rect_sh: RectangleShape2D = cs.shape as RectangleShape2D
					var c_pos: Vector2 = gh_body.position + cs.position
					var h_sz: Vector2 = rect_sh.size * 0.5
					var rr: Rect2 = Rect2(c_pos - h_sz, rect_sh.size)
					if rr.has_point(probe_pt):
						free_center = false
			_check(free_center, "Lorong tengah Gatehouse (1300, 680) bebas tumbukan menara")

		var first_add: int = BuildingGroundPolish.attach_to_city_walls(gmap)
		var second_add: int = BuildingGroundPolish.attach_to_city_walls(gmap)
		_check(first_add > 0, "attach_to_city_walls memasang polish tembok/menara (%d)" % first_add)
		_check(second_add == 0, "attach_to_city_walls bersifat idempoten (%d pada panggilan ke-2)" % second_add)
		for tname: String in ["GateWallTowerW", "GateWallTowerE"]:
			var tn: Node2D = ys.get_node_or_null(NodePath(tname)) as Node2D
			_check(tn != null, "Menara sudut kgate ada: %s" % tname)
			if tn != null:
				_check(tn.get_node_or_null(^"GroundContactShadow") != null, "%s punya GroundContactShadow" % tname)
				_check(tn.get_node_or_null(^"BuildingMicroAnimRig") != null, "%s punya BuildingMicroAnimRig" % tname)
				_check(tn.get_node_or_null(^"CityTowerNightRig") != null, "%s punya CityTowerNightRig" % tname)
				_check(tn.get_node_or_null(^"GroundDirtApron") == null, "%s bebas GroundDirtApron" % tname)
		for ext_n: String in ["CityWallLExt", "CityWallRExt"]:
			var exn: Node2D = ys.get_node_or_null(NodePath(ext_n)) as Node2D
			_check(exn != null and exn.get_node_or_null(^"GroundContactShadow") != null, "%s punya GroundContactShadow" % ext_n)

	root.remove_child(gmap)
	gmap.free()
	if eb != null:
		_check(
			eb.time_of_day_changed.get_connections().size() == base_conns,
			"0 signal leak time_of_day_changed seusai free kgate.tscn"
		)

	for gp: String in ["res://assets/art/ground/sprout_grass_pad.png", "res://assets/art/ground/acad_grass_pad.png"]:
		var gtex: Texture2D = ResourceLoader.load(gp) as Texture2D
		_check(gtex != null, "Tekstur alas rumput dapat dimuat: %s" % gp.get_file())
		if gtex != null:
			var gimg: Image = gtex.get_image()
			if gimg.is_compressed():
				gimg.decompress()
			if gimg.get_format() != Image.FORMAT_RGBA8:
				gimg.convert(Image.FORMAT_RGBA8)
			_check(gimg.get_width() == 32 and gimg.get_height() == 32, "%s ukuran 32x32" % gp.get_file())
			_audit_crisp_image(gimg, gp.get_file())

	for mp: String in [
		"res://maps/kgate.tscn", "res://maps/kpasar.tscn", "res://maps/kpermukiman.tscn",
		"res://maps/kakademi.tscn", "res://maps/kbawah.tscn",
	]:
		var mps: PackedScene = ResourceLoader.load(mp) as PackedScene
		_check(mps != null, "Peta kota dapat dimuat pasca-padding: %s" % mp.get_file())
		if mps == null:
			continue
		var mnode: Node2D = mps.instantiate() as Node2D
		root.add_child(mnode)
		var og: Sprite2D = mnode.get_node_or_null(^"OuterWallGrass") as Sprite2D
		_check(og != null and og.z_index == -9, "%s punya OuterWallGrass (z=-9)" % mp.get_file())
		if mp.ends_with("kpasar.tscn"):
			_check(
				BuildingGroundPolish.sample_surface_at_world(mnode, Vector2(52.0, -40.0)) == &"grass",
				"OuterWallGrass kpasar terbaca grass di luar GroundTerrain"
			)
			_check(
				BuildingGroundPolish.sample_surface_at_world(mnode, Vector2(450.0, 500.0)) == &"stone",
				"Paving kpasar tetap terbaca stone di dalam GroundTerrain"
			)
		root.remove_child(mnode)
		mnode.free()
	if eb != null:
		_check(
			eb.time_of_day_changed.get_connections().size() == base_conns,
			"0 signal leak time_of_day_changed seusai cek 5 peta kota"
		)
