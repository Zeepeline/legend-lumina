class_name BuildingGroundPolish
extends RefCounted
## Sistem universal Contact Shadow + Cast Shadow (`z=-2`), Ground Blending (`z=-1` Apron & `z=+1` Rumput Tepi),
## serta Micro-Animations (`4f` screen-culled) untuk `BuildingProp` & `LayeredBuilding` di seluruh peta luar.

const LANTERN_TEX: Texture2D = preload("res://assets/art/fx/building_life/fx_porch_lantern_4f.png")
const BANNER_TEX: Texture2D = preload("res://assets/art/fx/building_life/fx_academy_banner_4f.png")
const CITYWALL_BANNER_TEX: Texture2D = preload("res://assets/art/fx/building_life/fx_citywall_banner_4f.png")
const CITYWALL_TORCH_TEX: Texture2D = preload("res://assets/art/fx/building_life/fx_citywall_torch_4f.png")
const TUFT_SWAY_TEX: Texture2D = preload("res://assets/art/fx/building_life/fx_grass_tuft_sway_4f.png")
const SAKURA_TEX: Texture2D = preload("res://assets/art/fx/building_life/fx_sakura_petal_4f.png")
const BUTTERFLY_TEX: Texture2D = preload("res://assets/art/fx/building_life/fx_butterfly_4f.png")

const GRASS_TIP: Color = Color8(150, 192, 82, 255)
const GRASS_BASE: Color = Color8(124, 168, 69, 255)
const GRASS_MID: Color = Color8(96, 138, 54, 255)
const GRASS_DARK: Color = Color8(75, 113, 47, 255)
const GRASS_AO: Color = Color8(57, 89, 39, 255)

const MOSS_HI: Color = Color8(144, 178, 78, 255)
const MOSS_MID: Color = Color8(102, 142, 62, 255)
const MOSS_DARK: Color = Color8(56, 92, 42, 255)

const DIRT_HI: Color = Color8(206, 165, 124, 255)
const DIRT_BASE: Color = Color8(196, 154, 114, 255)
const DIRT_MID: Color = Color8(184, 142, 104, 255)
const DIRT_SHAD: Color = Color8(164, 122, 86, 255)

const PEBBLE_HI: Color = Color8(212, 188, 162, 255)
const PEBBLE_MID: Color = Color8(164, 140, 118, 255)
const PEBBLE_DARK: Color = Color8(102, 82, 74, 255)

const FLOWER_CREAM: Color = Color8(254, 244, 220, 255)
const FLOWER_GOLD: Color = Color8(252, 212, 98, 255)
const FLOWER_PINK: Color = Color8(234, 146, 168, 255)
const SAKURA_HI: Color = Color8(255, 226, 236, 255)
const SAKURA_MID: Color = Color8(244, 172, 198, 255)
const SAKURA_SHAD: Color = Color8(208, 122, 154, 255)

static var _profile_cache: Dictionary = {}
static var _apron_tex_cache: Dictionary = {}
static var _ground_img_cache: Dictionary = {}


class _ContactShadowNode extends Node2D:
	var shadow_rects: Array[Rect2] = []
	var shadow_cols: Array[Color] = []

	func _draw() -> void:
		var count: int = mini(shadow_rects.size(), shadow_cols.size())
		for i: int in count:
			draw_rect(shadow_rects[i], shadow_cols[i])


class _WindmillShadowRig extends Node2D:
	var rotor_ref: Sprite2D = null
	var shadow_rgb: Color = Color(16.0 / 255.0, 48.0 / 255.0, 22.0 / 255.0, 0.24)
	var base_offset: Vector2 = Vector2(96.0, -24.0)
	var _last_frame: int = -1
	var _vis: VisibleOnScreenNotifier2D = null
	var _quad_buf: PackedVector2Array = PackedVector2Array()

	func _ready() -> void:
		name = "WindmillBladeShadow"
		z_index = -2
		_quad_buf.resize(4)
		_vis = VisibleOnScreenNotifier2D.new()
		_vis.rect = Rect2(-16.0, -88.0, 176.0, 120.0)
		if not _vis.screen_entered.is_connected(_on_screen_entered):
			_vis.screen_entered.connect(_on_screen_entered)
		if not _vis.screen_exited.is_connected(_on_screen_exited):
			_vis.screen_exited.connect(_on_screen_exited)
		add_child(_vis)
		set_process(_vis.is_on_screen())
		queue_redraw()

	func _exit_tree() -> void:
		if _vis != null and is_instance_valid(_vis):
			if _vis.screen_entered.is_connected(_on_screen_entered):
				_vis.screen_entered.disconnect(_on_screen_entered)
			if _vis.screen_exited.is_connected(_on_screen_exited):
				_vis.screen_exited.disconnect(_on_screen_exited)

	func _on_screen_entered() -> void:
		set_process(true)

	func _on_screen_exited() -> void:
		set_process(false)

	func _process(_delta: float) -> void:
		if rotor_ref == null or not is_instance_valid(rotor_ref):
			set_process(false)
			return
		if rotor_ref.frame != _last_frame:
			_last_frame = rotor_ref.frame
			queue_redraw()

	func _draw() -> void:
		if _quad_buf.size() != 4:
			_quad_buf.resize(4)
		var f_idx: int = maxi(0, _last_frame)
		# Selaras dgn 24 frame simetri 90° (3.75° per frame) pada WindmillRotor Full Arch!
		var base_ang: float = (PI * 0.5) * (float(f_idx % 24) / 24.0)
		var col: Color = Color(shadow_rgb.r, shadow_rgb.g, shadow_rgb.b, 0.22)
		_quad_buf[0] = (base_offset + Vector2(0.0, -4.0)).floor()
		_quad_buf[1] = (base_offset + Vector2(6.0, 0.0)).floor()
		_quad_buf[2] = (base_offset + Vector2(0.0, 4.0)).floor()
		_quad_buf[3] = (base_offset + Vector2(-6.0, 0.0)).floor()
		draw_colored_polygon(_quad_buf, col)
		for arm_i: int in 4:
			var ang: float = base_ang + float(arm_i) * (PI * 0.5)
			var dir: Vector2 = Vector2(cos(ang), sin(ang) * 0.44)
			var perp: Vector2 = Vector2(-sin(ang), cos(ang) * 0.44)
			_quad_buf[0] = (base_offset + dir * 7.0 - perp * 2.0).floor()
			_quad_buf[1] = (base_offset + dir * 44.0 - perp * 2.0).floor()
			_quad_buf[2] = (base_offset + dir * 44.0 + perp * 8.0).floor()
			_quad_buf[3] = (base_offset + dir * 7.0 + perp * 8.0).floor()
			draw_colored_polygon(_quad_buf, col)


class _MicroAnimRig extends Node2D:
	const STEP_SEC: float = 0.22
	var anim_sprites: Array[Sprite2D] = []
	var bob_indices: Array[int] = []
	var bob_base_pos: Array[Vector2] = []
	var daytime_only_sprites: Array[Sprite2D] = []
	var lantern_glow_sprites: Array[Sprite2D] = []
	var _accum: float = 0.0
	var _tick: int = 0
	var _on_screen: bool = true
	var _high_quality: bool = true
	var _is_day_clear: bool = true
	var _night_k: float = 0.0
	var _vis: VisibleOnScreenNotifier2D = null

	func _ready() -> void:
		name = "BuildingMicroAnimRig"
		z_index = 2
		_tick = absi(int(roundf(global_position.x * 0.3 + global_position.y * 0.7))) % 4
		_vis = VisibleOnScreenNotifier2D.new()
		_vis.name = "MicroAnimVis"
		_vis.rect = Rect2(-180.0, -240.0, 360.0, 300.0)
		if not _vis.screen_entered.is_connected(_on_screen_entered):
			_vis.screen_entered.connect(_on_screen_entered)
		if not _vis.screen_exited.is_connected(_on_screen_exited):
			_vis.screen_exited.connect(_on_screen_exited)
		add_child(_vis)
		_on_screen = _vis.is_on_screen()
		_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
		if EventsBus.ref != null:
			if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
				EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
			if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
				EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
			if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
				EventsBus.ref.weather_changed.connect(_on_weather_changed)
		_refresh_diurnal()
		_apply_frame()
		_sync_active()

	func _exit_tree() -> void:
		if _vis != null and is_instance_valid(_vis):
			if _vis.screen_entered.is_connected(_on_screen_entered):
				_vis.screen_entered.disconnect(_on_screen_entered)
			if _vis.screen_exited.is_connected(_on_screen_exited):
				_vis.screen_exited.disconnect(_on_screen_exited)
		if EventsBus.ref != null:
			if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
				EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
			if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
				EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
			if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
				EventsBus.ref.weather_changed.disconnect(_on_weather_changed)

	func _process(delta: float) -> void:
		if not is_finite(delta) or delta <= 0.0:
			return
		_accum += delta
		if _accum < STEP_SEC:
			return
		_accum = fmod(_accum, STEP_SEC)
		_tick = (_tick + 1) % 4
		_apply_frame()

	func _on_screen_entered() -> void:
		_on_screen = true
		_sync_active()

	func _on_screen_exited() -> void:
		_on_screen = false
		_sync_active()

	func _on_quality_changed(high: bool) -> void:
		_high_quality = high
		_sync_active()

	func _on_time_changed(_hour: float) -> void:
		_refresh_diurnal()

	func _on_weather_changed(_mode: StringName) -> void:
		_refresh_diurnal()

	func _refresh_diurnal() -> void:
		var hr: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
		var h: float = fposmod(hr, 24.0)
		var raining: bool = WeatherOverlay.ref != null and WeatherOverlay.ref.is_raining_active()
		_is_day_clear = (h >= 6.2 and h <= 18.0) and not raining
		_night_k = 1.0 if (h >= 18.2 or h < 5.6) else (0.45 if raining else 0.0)
		for sp: Sprite2D in daytime_only_sprites:
			if is_instance_valid(sp):
				sp.visible = _is_day_clear and _high_quality
		for gl: Sprite2D in lantern_glow_sprites:
			if is_instance_valid(gl):
				gl.visible = _night_k > 0.02 and _high_quality
				gl.modulate.a = _night_k * 0.34

	func _sync_active() -> void:
		visible = _high_quality
		set_process(_high_quality and _on_screen and not anim_sprites.is_empty())

	func _apply_frame() -> void:
		for i: int in anim_sprites.size():
			var sp: Sprite2D = anim_sprites[i]
			if is_instance_valid(sp):
				sp.frame = (_tick + i) % maxi(1, sp.hframes)
		for bi: int in bob_indices.size():
			var s_idx: int = bob_indices[bi]
			if s_idx >= 0 and s_idx < anim_sprites.size():
				var bsp: Sprite2D = anim_sprites[s_idx]
				if is_instance_valid(bsp):
					var bp: Vector2 = bob_base_pos[bi]
					var ph: int = (_tick + bi) % 4
					var dy_b: float = -2.0 if ph == 1 else (-1.0 if ph == 2 else (1.0 if ph == 3 else 0.0))
					var dx_b: float = 1.0 if ph in [1, 2] else 0.0
					bsp.position = bp + Vector2(dx_b, dy_b)


class _CityTowerNightRig extends Node2D:
	var glow_sprite: Sprite2D = null
	var light_seed: String = ""
	var _weather_mode: StringName = &""

	func _ready() -> void:
		if WeatherOverlay.ref != null:
			_weather_mode = WeatherOverlay.ref.weather_mode
		if EventsBus.ref != null:
			if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
				EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
			if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
				EventsBus.ref.weather_changed.connect(_on_weather_changed)
		var hr: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 12.0
		_apply_hour(hr)

	func _exit_tree() -> void:
		if EventsBus.ref != null:
			if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
				EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
			if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
				EventsBus.ref.weather_changed.disconnect(_on_weather_changed)

	func _on_time_changed(hour: float) -> void:
		_apply_hour(hour)

	func _on_weather_changed(mode: StringName) -> void:
		_weather_mode = mode
		var hr: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 12.0
		_apply_hour(hr)

	func _apply_hour(hour: float) -> void:
		if glow_sprite == null:
			return
		var rain_w: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
		var eff_mode: StringName = WeatherOverlay.ref.weather_mode if WeatherOverlay.ref != null else _weather_mode
		if (eff_mode == &"rain" or _weather_mode == &"rain") and rain_w < 0.25:
			if WeatherOverlay.ref == null or WeatherOverlay.ref.weather_mode == &"rain":
				rain_w = maxf(rain_w, 0.35)
		var intensity: float = NightLightFx.building_light_factor(hour, light_seed, "all_night", rain_w)
		glow_sprite.visible = intensity > 0.02
		glow_sprite.modulate = Color(1.0, 0.92, 0.72, intensity * 0.92)


static func hash2(x: int, y: int, seed_val: int = 17) -> int:
	var n: int = (x * 374761393 + y * 668265263 + seed_val * 1442695041) & 0x7FFFFFFF
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7FFFFFFF
	return (n ^ (n >> 16)) & 0x7FFFFFFF


static func is_polish_target_path(lp: String) -> bool:
	for bad_kw: String in [
		"cafe_table", "cafe_chair", "cafe_umbrella", "bench", "hedge", "lamp",
		"flowerbox", "urn", "topiary", "flowerbed", "city_board", "easel",
		"acad_wall", "acad_gate", "terrace_", "stairs.png", "blades",
	]:
		if lp.contains(bad_kw):
			return false
	for ok_kw: String in [
		"sp_house", "sp_blacksmith", "sp_b_windmill", "sp_b_tavern", "sp_b_well",
		"sp_b_covered_well", "sp_b_i_market", "sp_b_market_pavilion", "sp_b_barak",
		"sp_b_camp_tent", "sp_b_garden_shed", "sp_b_yard_pergola", "sp_b_mausoleum",
		"sp_b_noble_manor", "sp_b_cathedral", "sp_b_balaidewan", "sp_b_arena_hall",
		"sp_b_prison_block", "sp_b_mine_entrance", "sp_b_gar_", "sp_b_cityhouse",
		"sp_b_wide_townhouse", "sp_b_corner_l_house", "sp_b_industrial_row",
		"sp_city_buildings_", "sp_city_academy_", "sp_b_acad_dorm", "sp_b_acad_greenhouse",
		"sp_b_academy", "bld_main", "bld_library", "bld_canteen", "bld_clinic",
		"bld_forge", "bld_house", "bld_greenhouse", "bld_lab", "sp_b_stall_",
		"/fountain.png", "sp_b_acad_fountain", "sp_b_star_pond", "gatehouse", "sp_b_citywall",
	]:
		if lp.contains(ok_kw):
			return true
	return false


static func find_map_root(node: Node) -> Node2D:
	var cur: Node = node.get_parent()
	while cur != null:
		if cur is Node2D and (cur.get_node_or_null(^"GroundTerrain") != null or cur.get_node_or_null(^"GroundSprite") != null):
			return cur as Node2D
		cur = cur.get_parent()
	return null


static func sample_surface_at_world(map_root: Node2D, world_pt: Vector2) -> StringName:
	if map_root == null:
		return &"stone"
	var water_tm: TileMapLayer = map_root.get_node_or_null(^"GroundWater") as TileMapLayer
	if water_tm != null:
		var wlp: Vector2 = water_tm.to_local(world_pt)
		var wcell: Vector2i = Vector2i(int(floorf(wlp.x / 16.0)), int(floorf(wlp.y / 16.0)))
		if water_tm.get_cell_source_id(wcell) != -1:
			return &"water"
	var farm_tm: TileMapLayer = map_root.get_node_or_null(^"FarmSoil") as TileMapLayer
	if farm_tm != null:
		var flp: Vector2 = farm_tm.to_local(world_pt)
		var fcell: Vector2i = Vector2i(int(floorf(flp.x / 16.0)), int(floorf(flp.y / 16.0)))
		if farm_tm.get_cell_source_id(fcell) != -1:
			return &"dirt"
	var gspr: Sprite2D = map_root.get_node_or_null(^"GroundSprite") as Sprite2D
	if gspr != null and gspr.texture != null:
		var gimg: Image = _get_cached_ground_image(gspr.texture)
		if gimg != null:
			var glp: Vector2 = gspr.to_local(world_pt)
			if gspr.centered:
				glp += Vector2(float(gimg.get_width()), float(gimg.get_height())) * 0.5
			var gx: int = int(floorf(glp.x))
			var gy: int = int(floorf(glp.y))
			if gx >= 0 and gx < gimg.get_width() and gy >= 0 and gy < gimg.get_height():
				var c: Color = gimg.get_pixel(gx, gy)
				if c.g8 > c.r8 + 16 and c.g8 > c.b8 + 20 and c.g8 >= 75:
					return &"grass"
				return &"stone"
	var terrain: TileMapLayer = map_root.get_node_or_null(^"GroundTerrain") as TileMapLayer
	if terrain != null:
		var tlp: Vector2 = terrain.to_local(world_pt)
		var cell: Vector2i = Vector2i(int(floorf(tlp.x / 16.0)), int(floorf(tlp.y / 16.0)))
		if terrain.get_cell_source_id(cell) != -1:
			var ac: Vector2i = terrain.get_cell_atlas_coords(cell)
			if (ac.y == 0 or ac.y == 1) and ac.x >= 12:
				return &"water"
			if ac.y == 0 and ac.x >= 0 and ac.x < 4:
				return &"grass"
			if ac.y == 1 and ac.x >= 4 and ac.x < 8:
				return &"swamp_grass"
			if ac.y == 0 and ac.x >= 4 and ac.x < 8:
				return &"dirt"
			return &"stone"
	var og: Sprite2D = map_root.get_node_or_null(^"OuterWallGrass") as Sprite2D
	if og != null and og.texture != null and og.get_rect().has_point(og.to_local(world_pt)):
		return &"grass"
	return &"stone"


static func attach_to_building_prop(prop: StaticBody2D, spr: Sprite2D) -> void:
	if prop == null or spr == null or spr.texture == null:
		return
	if prop.get_node_or_null(^"GroundContactShadow") != null:
		return
	var lp: String = (_tex_key(spr.texture) + "|" + prop.scene_file_path).to_lower()
	if not is_polish_target_path(lp):
		return
	var prof: Dictionary = _get_foundation_profile(spr.texture, lp)
	if prof.is_empty():
		return

	var map_root: Node2D = find_map_root(prop)
	var is_acad: bool = lp.contains("acad") or lp.contains("bld_") or (map_root != null and String(map_root.name).to_lower().contains("akademi"))
	var biome: StringName = &"academy" if is_acad else &"village"

	var tex_w: int = int(prof["w"])
	var tex_h: int = int(prof["h"])
	var fnd_map: Dictionary = prof["fnd"] as Dictionary
	var x_min: int = int(prof["x_min"])
	var x_max: int = int(prof["x_max"])
	var door_x: int = int(prof["door_x"])
	var door_hw: int = int(prof["door_hw"])
	var has_door_apron: bool = bool(prof["has_apron"])

	var local_tl: Vector2 = spr.offset - (Vector2(float(tex_w), float(tex_h)) * 0.5 if spr.centered else Vector2.ZERO)
	var sc: Vector2 = spr.scale.abs()
	var is_wall_v: bool = lp.contains("sp_b_citywall_v")
	var is_wall_h: bool = lp.contains("sp_b_citywall_h") or lp.contains("sp_b_citywall_l") or lp.contains("sp_b_citywall_r")

	# 1. Surface-Aware Contact AO + Cast Shadow (z = -2)
	var sh_node: _ContactShadowNode = _build_prop_shadow_node(
		prop, map_root, spr, local_tl, sc, tex_w, fnd_map, x_min, x_max, is_wall_h, is_wall_v
	)
	prop.add_child(sh_node)

	if lp.contains("sp_b_windmill"):
		var rotor: Sprite2D = prop.get_node_or_null(^"WindmillRotor") as Sprite2D
		if rotor != null:
			var wm_sh: _WindmillShadowRig = _WindmillShadowRig.new()
			wm_sh.rotor_ref = rotor
			var surf_e: StringName = sample_surface_at_world(map_root, prop.global_position + Vector2(36.0, -4.0))
			if surf_e != &"grass" and surf_e != &"swamp_grass":
				wm_sh.shadow_rgb = Color(42.0 / 255.0, 28.0 / 255.0, 32.0 / 255.0, 0.20)
			prop.add_child(wm_sh)

	# 2. Trampled Dirt Apron + Pebbles (z = -1) di depan pintu bila duduk di atas rumput
	var eff_door_x: int = (tex_w - 1 - door_x) if spr.flip_h else door_x
	var door_y_bot: int = int(fnd_map.get(door_x, int(prof["ymax"])))
	var door_local: Vector2 = Vector2(
		spr.position.x + (local_tl.x + float(eff_door_x) + 0.5) * sc.x,
		spr.position.y + (local_tl.y + float(door_y_bot) + 2.0) * sc.y
	)
	if has_door_apron and map_root != null:
		var door_surf: StringName = sample_surface_at_world(map_root, prop.global_position + door_local + Vector2(0.0, 3.0))
		if door_surf == &"grass" or door_surf == &"swamp_grass":
			var rx_bucket: int = clampi(int(roundf(float(door_hw + 5) * sc.x)), 12, 24)
			var apron_sp: Sprite2D = Sprite2D.new()
			apron_sp.name = "GroundDirtApron"
			apron_sp.texture = _get_cached_apron_texture(rx_bucket, 8)
			apron_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			apron_sp.position = Vector2(roundf(door_local.x), roundf(door_local.y))
			apron_sp.z_index = -1
			prop.add_child(apron_sp)

	# 3. Silhouette-Hugging Grass/Moss/Flower Tufts (z = +1) HANYA pada piksel rumput nyata
	var sway_pts: Array[Vector2] = []
	if map_root != null and not is_wall_v:
		var tuft_sp: Sprite2D = _build_prop_grass_tufts_sprite(
			prop, map_root, spr, local_tl, sc, tex_w, tex_h, fnd_map, x_min, x_max, door_x, door_hw, biome, sway_pts
		)
		if tuft_sp != null:
			prop.add_child(tuft_sp)

	# 4. Micro-Animations (screen-culled, quality-aware, diurnal)
	var mrig: _MicroAnimRig = _build_prop_micro_anim_rig(prop, spr, lp, local_tl, sc, tex_w, biome, sway_pts)
	if mrig != null:
		prop.add_child(mrig)


static func attach_to_layered_building(lb: Node2D) -> void:
	if lb == null or lb.get_node_or_null(^"GroundContactShadow") != null:
		return
	var porch_sp: Sprite2D = lb.get_node_or_null(^"PorchFloor") as Sprite2D
	var body_sp: Sprite2D = lb.get_node_or_null(^"Body/Sprite2D") as Sprite2D
	if porch_sp == null or porch_sp.texture == null or body_sp == null or body_sp.texture == null:
		return

	var map_root: Node2D = find_map_root(lb)
	var pw: int = porch_sp.texture.get_width()
	var ph: int = porch_sp.texture.get_height()
	var seed_base: int = absi(int(roundf(lb.position.x + lb.position.y * 3.0))) + 404

	# 1. Perimeter Contact AO + Cast Shadow (z = -2) & Serambi Wall Shadow (di atas PorchFloor)
	var perim_sh: _ContactShadowNode = _ContactShadowNode.new()
	perim_sh.name = "GroundContactShadow"
	perim_sh.z_index = -2
	var is_sc: bool = String(lb.name).to_lower().contains("studentcenter") or pw >= 480
	var ax0: int = 18 if is_sc else 8
	var ax1: int = pw - 18 if is_sc else pw - 8
	var wy0: int = 236 if is_sc else int(float(ph) * 0.55)
	var ay1: int = 456 if is_sc else ph - 10
	var gx0: int = 204 if is_sc else pw / 2 - 36
	var gx1: int = 308 if is_sc else pw / 2 + 36

	for seg: Vector2i in [Vector2i(ax0, gx0), Vector2i(gx1, ax1)]:
		var mid_w: Vector2 = lb.global_position + Vector2(float(seg.x + seg.y) * 0.5, float(ay1 + 4))
		var g_surf: bool = _is_grass_surf(sample_surface_at_world(map_root, mid_w))
		var ao_c: Color = _shadow_col(g_surf, 0.44)
		var cast_c: Color = _shadow_col(g_surf, 0.22)
		perim_sh.shadow_rects.append(Rect2(float(seg.x), float(ay1 - 1), float(seg.y - seg.x), 4.0))
		perim_sh.shadow_cols.append(ao_c)
		perim_sh.shadow_rects.append(Rect2(float(seg.x + 6), float(ay1 + 3), float(seg.y - seg.x + 6), 5.0))
		perim_sh.shadow_cols.append(cast_c)

	# Sisi timur teras & dinding bangunan menjatuhkan bayangan ke kanan-bawah
	var east_surf: bool = _is_grass_surf(sample_surface_at_world(map_root, lb.global_position + Vector2(float(ax1 + 8), float(wy0 + 80))))
	perim_sh.shadow_rects.append(Rect2(float(ax1), float(wy0 + 4), 12.0, float(ay1 - wy0)))
	perim_sh.shadow_cols.append(_shadow_col(east_surf, 0.24))
	perim_sh.shadow_rects.append(Rect2(float(ax1 - 1), float(wy0 + 2), 4.0, float(ay1 - wy0)))
	perim_sh.shadow_cols.append(_shadow_col(east_surf, 0.40))
	lb.add_child(perim_sh)

	# Bayangan dinding utama jatuh ke lantai teras batu (anak PorchFloor agar di bawah Y-Sort karakter)
	var porch_wall_sh: _ContactShadowNode = _ContactShadowNode.new()
	porch_wall_sh.name = "PorchWallShadow"
	porch_wall_sh.shadow_rects.append(Rect2(float(ax0 + 6), float(wy0), float(ax1 - ax0 - 12), 3.0))
	porch_wall_sh.shadow_cols.append(Color(42.0 / 255.0, 28.0 / 255.0, 32.0 / 255.0, 0.36))
	porch_wall_sh.shadow_rects.append(Rect2(float(ax0 + 10), float(wy0 + 3), float(ax1 - ax0 - 16), 5.0))
	porch_wall_sh.shadow_cols.append(Color(42.0 / 255.0, 28.0 / 255.0, 32.0 / 255.0, 0.18))
	porch_sp.add_child(porch_wall_sh)

	# 2. Ground Blending:
	#    - Relung taman utara (`wy0 - 2`, `z_index = -2` di balik pagar sayap, TIDAK di atas lantai batu teras!)
	#    - Bibir selatan teras (`ay1 + 1`, `z_index = 1` di depan pagar, HANYA bila luar pagar adalah rumput!)
	var sway_pts: Array[Vector2] = []
	if map_root != null:
		var pad: int = 8
		var rear_img: Image = Image.create(pw + 16, ph + 16, false, Image.FORMAT_RGBA8)
		var front_img: Image = Image.create(pw + 16, ph + 16, false, Image.FORMAT_RGBA8)
		var any_rear: bool = false
		var any_front: bool = false
		var xs_check: Array[int] = []
		var cx_i: int = ax0 + 6
		while cx_i <= ax1 - 6:
			if cx_i < gx0 - 12 or cx_i > gx1 + 12:
				xs_check.append(cx_i)
			cx_i += 9 + (hash2(cx_i, seed_base, 13) % 4)
		for x_c: int in xs_check:
			# Utara pagar sayap (hanya di sayap kiri/kanan luar dinding utama: x < 96 atau x > pw - 96)
			if x_c < 96 or x_c > pw - 96:
				var wpt_n: Vector2 = lb.global_position + Vector2(float(x_c), float(wy0) - 6.0)
				if sample_surface_at_world(map_root, wpt_n) == &"grass":
					var fl_n: bool = (hash2(x_c, wy0, seed_base) % 2 == 0)
					_paint_tuft_on_image(rear_img, x_c + pad, wy0 - 2 + pad, seed_base + x_c, &"academy" if fl_n else &"none")
					any_rear = true
					if sway_pts.size() < 2 and fl_n:
						sway_pts.append(Vector2(float(x_c), float(wy0 - 6)))
			# Selatan pagar depan teras
			var wpt_s: Vector2 = lb.global_position + Vector2(float(x_c), float(ay1) + 6.0)
			if sample_surface_at_world(map_root, wpt_s) == &"grass":
				var fl_s: bool = (hash2(x_c, ay1, seed_base) % 2 == 0)
				_paint_tuft_on_image(front_img, x_c + pad, ay1 + 1 + pad, seed_base + x_c + 7, &"academy" if fl_s else &"none")
				if hash2(x_c, ay1, seed_base + 5) % 3 == 0:
					_paint_moss_on_image(front_img, x_c + pad + 4, ay1 + 1 + pad, seed_base + x_c)
				any_front = true
				if sway_pts.size() < 3 and fl_s:
					sway_pts.append(Vector2(float(x_c), float(ay1 - 2)))
		if any_rear:
			var rsp: Sprite2D = Sprite2D.new()
			rsp.name = "GroundGrassTuftsRear"
			rsp.centered = false
			rsp.position = Vector2(-float(pad), -float(pad))
			rsp.z_index = -2
			rsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			rsp.texture = ImageTexture.create_from_image(rear_img)
			lb.add_child(rsp)
		if any_front:
			var fsp: Sprite2D = Sprite2D.new()
			fsp.name = "GroundGrassTufts"
			fsp.centered = false
			fsp.position = Vector2(-float(pad), -float(pad))
			fsp.z_index = 1
			fsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			fsp.texture = ImageTexture.create_from_image(front_img)
			lb.add_child(fsp)

	# 3. Asap Cerobong Kafe + Micro-Animations (Kelopak Sakura & Kupu-Kupu Taman)
	if is_sc and lb.get_node_or_null(^"ChimneySmokeRig") == null:
		var smk: ChimneySmokeRig = ChimneySmokeRig.new()
		smk.position = Vector2(361.0, 4.0)
		smk.configure(false)
		lb.add_child(smk)

	var mrig: _MicroAnimRig = _MicroAnimRig.new()
	for pt_s: Vector2 in sway_pts:
		_add_anim_sprite(mrig, TUFT_SWAY_TEX, 4, pt_s, false, false)
	if is_sc:
		for pet_pt: Vector2 in [Vector2(54.0, 188.0), Vector2(458.0, 192.0), Vector2(72.0, 452.0)]:
			_add_anim_sprite(mrig, SAKURA_TEX, 4, pet_pt, true, true)
		_add_anim_sprite(mrig, BUTTERFLY_TEX, 4, Vector2(64.0, 208.0), true, true)
	if not mrig.anim_sprites.is_empty():
		lb.add_child(mrig)
	else:
		mrig.free()


static func _is_grass_surf(s: StringName) -> bool:
	return s == &"grass" or s == &"swamp_grass"


static func _shadow_col(on_grass: bool, alpha: float) -> Color:
	if on_grass:
		return Color(16.0 / 255.0, 48.0 / 255.0, 22.0 / 255.0, alpha)
	return Color(42.0 / 255.0, 28.0 / 255.0, 32.0 / 255.0, alpha * 0.85)


static func _tex_key(tex: Texture2D) -> String:
	if tex is AtlasTexture and (tex as AtlasTexture).atlas != null:
		var at: AtlasTexture = tex as AtlasTexture
		return "%s@%s" % [at.atlas.resource_path, str(at.region)]
	return tex.resource_path


static func _get_cached_ground_image(tex: Texture2D) -> Image:
	var key: String = tex.resource_path
	if not key.is_empty() and _ground_img_cache.has(key):
		return _ground_img_cache[key] as Image
	var img: Image = tex.get_image()
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	if not key.is_empty():
		_ground_img_cache[key] = img
	return img


static func _get_foundation_profile(tex: Texture2D, lp: String) -> Dictionary:
	var key: String = _tex_key(tex)
	if not key.is_empty() and _profile_cache.has(key):
		return _profile_cache[key] as Dictionary
	var img: Image = tex.get_image()
	if img == null:
		return {}
	if img.is_compressed():
		img.decompress()
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	var w: int = img.get_width()
	var h: int = img.get_height()
	var raw_bot: Dictionary = {}
	var ymax: int = -1
	for x: int in w:
		for y_rev: int in h:
			var y: int = h - 1 - y_rev
			if img.get_pixel(x, y).a8 > 128:
				raw_bot[x] = y
				if y > ymax:
					ymax = y
				break
	if ymax < 0:
		return {}
	var fnd_tol: int = 9 if (h <= 85) else 13
	var fnd: Dictionary = {}
	var x_min: int = w
	var x_max: int = -1
	for x_k: Variant in raw_bot.keys():
		var xi: int = int(x_k)
		var yi: int = int(raw_bot[xi])
		if yi >= ymax - fnd_tol:
			fnd[xi] = yi
			if xi < x_min:
				x_min = xi
			if xi > x_max:
				x_max = xi
	if x_max < x_min:
		return {}

	var door_x: int = (x_min + x_max) / 2
	var door_hw: int = maxi(10, (x_max - x_min) / 7)
	if lp.contains("sp_house_thatch_l"):
		door_x = 70
		door_hw = 16
	elif lp.contains("sp_house_thatch"):
		door_x = 56
		door_hw = 14
	elif lp.contains("sp_housea"):
		door_x = 46
		door_hw = 13
	elif lp.contains("sp_houseb"):
		door_x = 55
		door_hw = 13
	elif lp.contains("sp_housec"):
		door_x = 52
		door_hw = 13
	elif lp.contains("sp_b_tavern"):
		door_x = 102
		door_hw = 16
	elif lp.contains("sp_b_windmill"):
		door_x = 108
		door_hw = 22
	elif lp.contains("bld_greenhouse"):
		door_x = 59
		door_hw = 13
	elif lp.contains("bld_house"):
		door_x = 95
		door_hw = 15
	elif lp.contains("sp_b_gatehouse"):
		door_x = 132
		door_hw = 34

	var no_apron: bool = (
		lp.contains("fountain") or lp.contains("star_pond") or lp.contains("mausoleum")
		or lp.contains("pergola") or lp.contains("citywall") or lp.contains("gatehouse")
	)
	var prof: Dictionary = {
		"w": w,
		"h": h,
		"ymax": ymax,
		"fnd": fnd,
		"x_min": x_min,
		"x_max": x_max,
		"door_x": door_x,
		"door_hw": door_hw,
		"has_apron": not no_apron,
	}
	if not key.is_empty():
		_profile_cache[key] = prof
	return prof


static func _build_prop_shadow_node(
	prop: StaticBody2D,
	map_root: Node2D,
	spr: Sprite2D,
	local_tl: Vector2,
	sc: Vector2,
	tex_w: int,
	fnd_map: Dictionary,
	x_min: int,
	x_max: int,
	skip_east_shadow: bool = false,
	wall_v_only: bool = false
) -> _ContactShadowNode:
	var sh: _ContactShadowNode = _ContactShadowNode.new()
	sh.name = "GroundContactShadow"
	sh.z_index = -2

	if wall_v_only:
		var ve_ix: int = (tex_w - 1 - x_min) if spr.flip_h else x_max
		var vx: float = spr.position.x + (local_tl.x + float(ve_ix)) * sc.x
		var vy_top: float = spr.position.y + local_tl.y * sc.y
		var v_surf: bool = _is_grass_surf(sample_surface_at_world(map_root, prop.global_position + Vector2(vx + 6.0, vy_top + 58.0 * sc.y)))
		var vh: float = ceilf(116.0 * sc.y)
		sh.shadow_rects.append(Rect2(floorf(vx), floorf(vy_top), 8.0, vh))
		sh.shadow_cols.append(_shadow_col(v_surf, 0.20))
		sh.shadow_rects.append(Rect2(floorf(vx), floorf(vy_top), 3.0, vh))
		sh.shadow_cols.append(_shadow_col(v_surf, 0.36))
		return sh

	# Cast shadow miring kanan-bawah per segmen 6 px agar bentuk kontur akurat & celah gerbang tidak terblokir
	var step: int = 6
	var cur_x: int = x_min
	while cur_x <= x_max:
		var seg_end: int = mini(x_max, cur_x + step - 1)
		var mid_x: int = (cur_x + seg_end) / 2
		if not fnd_map.has(cur_x) and not fnd_map.has(mid_x) and not fnd_map.has(seg_end):
			cur_x += step
			continue
		var y_b: int = int(fnd_map.get(cur_x, fnd_map.get(mid_x, int(fnd_map.get(seg_end, 0)))))
		var eff_x0: int = (tex_w - 1 - seg_end) if spr.flip_h else cur_x
		var eff_x1: int = (tex_w - 1 - cur_x) if spr.flip_h else seg_end
		var lx0: float = spr.position.x + (local_tl.x + float(eff_x0)) * sc.x
		var lw: float = maxi(2.0, float(eff_x1 - eff_x0 + 1) * sc.x)
		var ly: float = spr.position.y + (local_tl.y + float(y_b)) * sc.y
		var surf: StringName = sample_surface_at_world(map_root, prop.global_position + Vector2(lx0 + lw * 0.5, ly + 4.0))
		var on_g: bool = _is_grass_surf(surf)

		# Cast penumbra kanan-bawah + Contact AO rapat di bawah batu fondasi
		sh.shadow_rects.append(Rect2(floorf(lx0 + 6.0), floorf(ly + 2.0), ceilf(lw + 4.0), 5.0))
		sh.shadow_cols.append(_shadow_col(on_g, 0.22))
		sh.shadow_rects.append(Rect2(floorf(lx0), floorf(ly - 1.0), ceilf(lw), 3.0))
		sh.shadow_cols.append(_shadow_col(on_g, 0.46))
		sh.shadow_rects.append(Rect2(floorf(lx0 + 1.0), floorf(ly + 2.0), ceilf(lw), 2.0))
		sh.shadow_cols.append(_shadow_col(on_g, 0.26))
		cur_x += step

	# Sisi timur dinding menjatuhkan bayangan samping ke kanan-bawah
	if not skip_east_shadow:
		var east_ix: int = (tex_w - 1 - x_min) if spr.flip_h else x_max
		var east_y: int = int(fnd_map.get(x_min if spr.flip_h else x_max, 0))
		var ex: float = spr.position.x + (local_tl.x + float(east_ix)) * sc.x
		var ey: float = spr.position.y + (local_tl.y + float(east_y)) * sc.y
		var e_surf: bool = _is_grass_surf(sample_surface_at_world(map_root, prop.global_position + Vector2(ex + 6.0, ey - 4.0)))
		sh.shadow_rects.append(Rect2(floorf(ex), floorf(ey - 18.0 * sc.y), 9.0, ceilf(21.0 * sc.y)))
		sh.shadow_cols.append(_shadow_col(e_surf, 0.22))
		sh.shadow_rects.append(Rect2(floorf(ex), floorf(ey - 14.0 * sc.y), 4.0, ceilf(16.0 * sc.y)))
		sh.shadow_cols.append(_shadow_col(e_surf, 0.38))
	return sh


static func _get_cached_apron_texture(rx: int, ry: int) -> Texture2D:
	var key: String = "%dx%d" % [rx, ry]
	if _apron_tex_cache.has(key):
		return _apron_tex_cache[key] as Texture2D
	var w: int = rx * 2 + 8
	var h: int = ry * 2 + 6
	var cx: int = w / 2
	var cy: int = h / 2
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y: int in h:
		for x: int in w:
			var dx_n: float = float(x - cx) / float(maxi(1, rx))
			var dy_n: float = float(y - cy) / float(maxi(1, ry))
			var d2: float = dx_n * dx_n + dy_n * dy_n
			var hv: int = hash2(x, y, 71 + rx) % 100
			if d2 <= 0.58:
				img.set_pixel(x, y, DIRT_HI if hv < 28 else (DIRT_BASE if hv < 76 else DIRT_MID))
			elif d2 <= 0.92 and hv < int((1.06 - d2) * 190.0):
				img.set_pixel(x, y, DIRT_BASE if hv < 46 else (DIRT_MID if hv < 82 else DIRT_SHAD))
			elif d2 <= 1.14 and hv < 20 and y >= cy:
				img.set_pixel(x, y, GRASS_MID if hv < 12 else DIRT_SHAD)
	_paint_pebble_on_image(img, cx - rx + 4, cy + 2, 1)
	_paint_pebble_on_image(img, cx - rx / 2, cy + ry - 2, 2)
	_paint_pebble_on_image(img, cx + rx / 2 - 1, cy + ry - 1, 3)
	_paint_pebble_on_image(img, cx + rx - 5, cy + 2, 4)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_apron_tex_cache[key] = tex
	return tex


static func _build_prop_grass_tufts_sprite(
	prop: StaticBody2D,
	map_root: Node2D,
	spr: Sprite2D,
	local_tl: Vector2,
	sc: Vector2,
	tex_w: int,
	tex_h: int,
	fnd_map: Dictionary,
	x_min: int,
	x_max: int,
	door_x: int,
	door_hw: int,
	biome: StringName,
	out_sway_pts: Array[Vector2]
) -> Sprite2D:
	var pad: int = 10
	var cw: int = int(ceilf(float(tex_w) * sc.x)) + pad * 2
	var ch: int = int(ceilf(float(tex_h) * sc.y)) + pad * 2
	var img: Image = Image.create(cw, ch, false, Image.FORMAT_RGBA8)
	var origin_local: Vector2 = Vector2(
		floorf(spr.position.x + local_tl.x * sc.x) - float(pad),
		floorf(spr.position.y + local_tl.y * sc.y) - float(pad)
	)
	var seed_b: int = absi(int(roundf(prop.position.x * 0.7 + prop.position.y * 1.3))) + 101
	var any_drawn: bool = false

	# Bantalan lumut sudut kiri & kanan fondasi bila duduk di atas rumput
	for side_i: int in 2:
		var xc: int = (x_min + 2) if side_i == 0 else (x_max - 2)
		if fnd_map.has(xc):
			var eff_xc: int = (tex_w - 1 - xc) if spr.flip_h else xc
			var lpt_c: Vector2 = Vector2(
				spr.position.x + (local_tl.x + float(eff_xc)) * sc.x,
				spr.position.y + (local_tl.y + float(int(fnd_map[xc]))) * sc.y
			)
			if sample_surface_at_world(map_root, prop.global_position + lpt_c + Vector2(0.0, 3.0)) == &"grass":
				var px_c: int = int(roundf(lpt_c.x - origin_local.x))
				var py_c: int = int(roundf(lpt_c.y - origin_local.y))
				_paint_moss_on_image(img, px_c, py_c, seed_b + side_i)
				_paint_pebble_on_image(img, px_c + (-4 if side_i == 0 else 3), py_c + 1, seed_b + side_i)
				any_drawn = true

	var cursor: int = x_min + 3
	var idx: int = 0
	while cursor <= x_max - 3:
		if absi(cursor - door_x) <= door_hw:
			cursor += 5
			continue
		if fnd_map.has(cursor):
			var eff_x: int = (tex_w - 1 - cursor) if spr.flip_h else cursor
			var lpt: Vector2 = Vector2(
				spr.position.x + (local_tl.x + float(eff_x)) * sc.x,
				spr.position.y + (local_tl.y + float(int(fnd_map[cursor]))) * sc.y
			)
			if sample_surface_at_world(map_root, prop.global_position + lpt + Vector2(0.0, 3.5)) == &"grass":
				var px: int = int(roundf(lpt.x - origin_local.x))
				var py: int = int(roundf(lpt.y - origin_local.y))
				var has_fl: bool = (hash2(px, py, seed_b + idx) % 3 == 0)
				_paint_tuft_on_image(img, px, py, seed_b + idx, biome if has_fl else &"none")
				if idx % 3 == 1:
					_paint_pebble_on_image(img, px + 5, py + 1, seed_b + idx)
				any_drawn = true
				if out_sway_pts.size() < 2 and idx % 2 == 0:
					out_sway_pts.append(lpt + Vector2(0.0, -3.0))
		cursor += 8 + (hash2(cursor, seed_b, 19) % 4)
		idx += 1

	if not any_drawn:
		return null
	var out_sp: Sprite2D = Sprite2D.new()
	out_sp.name = "GroundGrassTufts"
	out_sp.centered = false
	out_sp.position = origin_local
	out_sp.z_index = 1
	out_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	out_sp.texture = ImageTexture.create_from_image(img)
	return out_sp


static func _tex_to_local(spr: Sprite2D, local_tl: Vector2, sc: Vector2, tex_w: int, rel: Vector2) -> Vector2:
	var eff_x: float = (float(tex_w - 1) - rel.x) if spr.flip_h else rel.x
	return Vector2(spr.position.x + (local_tl.x + eff_x) * sc.x, spr.position.y + (local_tl.y + rel.y) * sc.y)


static func _add_wall_torch(
	mrig: _MicroAnimRig,
	spr: Sprite2D,
	local_tl: Vector2,
	sc: Vector2,
	tex_w: int,
	rel: Vector2,
	glow_scale: Vector2
) -> void:
	var tpos: Vector2 = _tex_to_local(spr, local_tl, sc, tex_w, rel)
	var tsp: Sprite2D = _add_anim_sprite(mrig, CITYWALL_TORCH_TEX, 4, tpos, false, false)
	tsp.z_index = 1
	var gl: Sprite2D = Sprite2D.new()
	gl.texture = NightLightFx.radial_light_texture()
	gl.scale = glow_scale
	gl.position = tpos + Vector2(0.0, -3.0)
	gl.material = NightLightFx.additive_light_material()
	gl.modulate = Color(1.0, 0.78, 0.38, 0.0)
	gl.visible = false
	mrig.add_child(gl)
	mrig.lantern_glow_sprites.append(gl)


static func _add_wall_banner(
	mrig: _MicroAnimRig,
	spr: Sprite2D,
	local_tl: Vector2,
	sc: Vector2,
	tex_w: int,
	rel: Vector2
) -> void:
	var bpos: Vector2 = _tex_to_local(spr, local_tl, sc, tex_w, rel)
	var bsp: Sprite2D = _add_anim_sprite(mrig, CITYWALL_BANNER_TEX, 4, bpos, false, false)
	bsp.z_index = 1


static func _build_prop_micro_anim_rig(
	prop: StaticBody2D,
	spr: Sprite2D,
	lp: String,
	local_tl: Vector2,
	sc: Vector2,
	tex_w: int,
	biome: StringName,
	sway_pts: Array[Vector2]
) -> _MicroAnimRig:
	var mrig: _MicroAnimRig = _MicroAnimRig.new()
	for pt_s: Vector2 in sway_pts:
		_add_anim_sprite(mrig, TUFT_SWAY_TEX, 4, pt_s, false, false)

	# Lentera beranda gantung berayun +-1 px pada rumah desa, pondok, penginapan, & aula
	var lan_rel: Vector2 = Vector2(-1.0, -1.0)
	if lp.contains("sp_house_thatch_l"):
		lan_rel = Vector2(92.0, 90.0)
	elif lp.contains("sp_house_thatch"):
		lan_rel = Vector2(74.0, 80.0)
	elif lp.contains("sp_b_tavern"):
		lan_rel = Vector2(82.0, 110.0)
	elif lp.contains("sp_housea") or lp.contains("sp_houseb") or lp.contains("sp_housec"):
		lan_rel = Vector2(70.0, 86.0)
	elif lp.contains("sp_b_acad_dorm"):
		lan_rel = Vector2(70.0, 106.0)
	elif lp.contains("sp_b_windmill"):
		lan_rel = Vector2(86.0, 224.0)
	if lan_rel.x >= 0.0:
		var lpos: Vector2 = _tex_to_local(spr, local_tl, sc, tex_w, lan_rel)
		var lsp: Sprite2D = _add_anim_sprite(mrig, LANTERN_TEX, 4, lpos, false, false)
		var gl: Sprite2D = Sprite2D.new()
		gl.texture = NightLightFx.radial_light_texture()
		gl.scale = Vector2(0.32, 0.28)
		gl.position = lpos + Vector2(0.0, 2.0)
		gl.material = NightLightFx.additive_light_material()
		gl.modulate = Color(1.0, 0.84, 0.48, 0.0)
		gl.visible = false
		mrig.add_child(gl)
		mrig.lantern_glow_sprites.append(gl)
		lsp.z_index = 1

	# Panji biru-emas Akademi berkibar di kolom dinding Asrama/Gedung Kampus
	if lp.contains("bld_house"):
		for bx_rel: float in [76.0, 116.0]:
			var bpos: Vector2 = _tex_to_local(spr, local_tl, sc, tex_w, Vector2(bx_rel, 146.0))
			_add_anim_sprite(mrig, BANNER_TEX, 4, bpos, false, false)

	# Panji Bintang Surya Lumina & Obor Dinding pada Gerbang + Tembok Kota
	var is_fort: bool = lp.contains("citywall") or lp.contains("gatehouse")
	if lp.contains("sp_b_gatehouse"):
		for bx_g: float in [56.0, 208.0]:
			_add_wall_banner(mrig, spr, local_tl, sc, tex_w, Vector2(bx_g, 152.0))
		for tx_g: float in [92.0, 172.0]:
			_add_wall_torch(mrig, spr, local_tl, sc, tex_w, Vector2(tx_g, 184.0), Vector2(0.42, 0.36))
	elif lp.contains("sp_b_citywall_tower"):
		_add_wall_banner(mrig, spr, local_tl, sc, tex_w, Vector2(54.0, 125.0))
		_add_wall_torch(mrig, spr, local_tl, sc, tex_w, Vector2(34.0, 140.0), Vector2(0.36, 0.30))
	elif lp.contains("sp_b_citywall_l") or lp.contains("sp_b_citywall_r"):
		for tx_lr: float in [188.0, 300.0]:
			_add_wall_torch(mrig, spr, local_tl, sc, tex_w, Vector2(tx_lr, 76.0), Vector2(0.34, 0.28))
	elif lp.contains("sp_b_citywall_h"):
		if hash2(int(prop.position.x), int(prop.position.y), 83) % 3 == 0:
			_add_wall_banner(mrig, spr, local_tl, sc, tex_w, Vector2(56.0, 74.0))

	# Kupu-kupu siang & kelopak sakura di sekitar rumah kaca, taman kampus, & pondok di atas rumput
	if not is_fort and (lp.contains("greenhouse") or (not sway_pts.is_empty() and hash2(int(prop.position.x), int(prop.position.y), 61) % 2 == 0)):
		var b_pt: Vector2 = sway_pts[0] + Vector2(6.0, -10.0) if not sway_pts.is_empty() else Vector2(-24.0, -14.0)
		_add_anim_sprite(mrig, BUTTERFLY_TEX, 4, b_pt, true, true)
	if not is_fort and biome == &"academy" and not sway_pts.is_empty():
		_add_anim_sprite(mrig, SAKURA_TEX, 4, sway_pts[0] + Vector2(-8.0, -18.0), true, true)

	if mrig.anim_sprites.is_empty():
		mrig.free()
		return null
	return mrig


static func attach_to_city_walls(chunk_root: Node) -> int:
	if chunk_root == null:
		return 0
	var root_list: Node = chunk_root.get_node_or_null(^"YSorted")
	if root_list == null:
		root_list = chunk_root
	var attached: int = 0
	for ch: Node in root_list.get_children():
		var body: StaticBody2D = ch as StaticBody2D
		if body == null or body is BuildingProp:
			continue
		var spr: Sprite2D = body.get_node_or_null(^"Sprite2D") as Sprite2D
		if spr == null or spr.texture == null:
			continue
		var lp: String = _tex_key(spr.texture).to_lower()
		if not lp.contains("sp_b_citywall_"):
			continue
		if body.get_node_or_null(^"GroundContactShadow") == null:
			attach_to_building_prop(body, spr)
			attached += 1
		if lp.contains("sp_b_citywall_tower") and body.get_node_or_null(^"CityTowerNightRig") == null:
			var gtex: Texture2D = NightLightFx.window_glow_for(spr.texture)
			if gtex != null:
				var trig: _CityTowerNightRig = _CityTowerNightRig.new()
				trig.name = "CityTowerNightRig"
				trig.light_seed = "%s_%d_%d" % [body.name, int(body.position.x), int(body.position.y)]
				var gsp: Sprite2D = Sprite2D.new()
				gsp.texture = gtex
				gsp.centered = spr.centered
				gsp.offset = spr.offset
				gsp.position = spr.position
				gsp.flip_h = spr.flip_h
				gsp.scale = spr.scale
				gsp.z_index = 1
				gsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				gsp.material = NightLightFx.unshaded_material()
				gsp.visible = false
				trig.add_child(gsp)
				trig.glow_sprite = gsp
				body.add_child(trig)
				attached += 1
	return attached


static func _add_anim_sprite(
	mrig: _MicroAnimRig,
	tex: Texture2D,
	hframes_cnt: int,
	pos: Vector2,
	daytime_only: bool,
	with_bob: bool
) -> Sprite2D:
	var sp: Sprite2D = Sprite2D.new()
	sp.texture = tex
	sp.hframes = hframes_cnt
	sp.vframes = 1
	sp.centered = true
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = Vector2(roundf(pos.x), roundf(pos.y))
	mrig.add_child(sp)
	var idx: int = mrig.anim_sprites.size()
	mrig.anim_sprites.append(sp)
	if daytime_only:
		mrig.daytime_only_sprites.append(sp)
	if with_bob:
		mrig.bob_indices.append(idx)
		mrig.bob_base_pos.append(sp.position)
	return sp


static func _put_px(img: Image, px: int, py: int, col: Color) -> void:
	if px >= 0 and px < img.get_width() and py >= 0 and py < img.get_height():
		img.set_pixel(px, py, col)


static func _paint_tuft_on_image(img: Image, cx: int, cy: int, seed_v: int, flower_biome: StringName) -> void:
	for ox: int in range(-3, 4):
		if hash2(cx + ox, cy, seed_v) % 3 != 0:
			_put_px(img, cx + ox, cy + 1, GRASS_AO if absi(ox) <= 2 else GRASS_DARK)
			_put_px(img, cx + ox, cy, GRASS_DARK)
	var variant: int = seed_v % 3
	var blades: Array[Vector2i] = []
	if variant == 0:
		blades = [Vector2i(-3, 3), Vector2i(-1, 5), Vector2i(1, 4), Vector2i(3, 3)]
	elif variant == 1:
		blades = [Vector2i(-2, 4), Vector2i(0, 6), Vector2i(2, 3)]
	else:
		blades = [Vector2i(-3, 2), Vector2i(-1, 4), Vector2i(1, 5), Vector2i(3, 3)]
	for bl: Vector2i in blades:
		for k: int in range(1, bl.y + 1):
			var col: Color = (
				GRASS_MID
				if k < bl.y - 1
				else (GRASS_BASE if k == bl.y - 1 else (GRASS_TIP if ((seed_v + bl.x) % 2 == 0) else GRASS_BASE))
			)
			_put_px(img, cx + bl.x, cy - k, col)
	if flower_biome == &"village":
		var fcol: Color = [FLOWER_CREAM, FLOWER_GOLD, FLOWER_PINK][seed_v % 3]
		var fx: int = cx + (1 if seed_v % 2 == 0 else -1)
		_put_px(img, fx, cy - 4, fcol)
		_put_px(img, fx + 1, cy - 4, FLOWER_CREAM if fcol != FLOWER_CREAM else FLOWER_GOLD)
	elif flower_biome == &"academy":
		var acol: Color = [SAKURA_HI, SAKURA_MID, FLOWER_CREAM, FLOWER_GOLD][seed_v % 4]
		var ax: int = cx + (1 if seed_v % 2 == 0 else -1)
		_put_px(img, ax, cy - 4, acol)
		if acol == SAKURA_HI or acol == SAKURA_MID:
			_put_px(img, ax + 1, cy - 3, SAKURA_SHAD)
		else:
			_put_px(img, ax + 1, cy - 4, FLOWER_GOLD)


static func _paint_moss_on_image(img: Image, cx: int, cy: int, seed_v: int) -> void:
	for oy: int in range(-1, 2):
		for ox: int in range(-2, 3):
			if absi(ox) == 2 and oy == -1:
				continue
			var col: Color = MOSS_HI if oy == -1 else (MOSS_MID if oy == 0 else MOSS_DARK)
			if (ox + seed_v) % 3 == 0 and oy == 0:
				col = MOSS_HI
			_put_px(img, cx + ox, cy + oy, col)


static func _paint_pebble_on_image(img: Image, cx: int, cy: int, seed_v: int) -> void:
	_put_px(img, cx, cy, PEBBLE_HI)
	_put_px(img, cx + 1, cy, PEBBLE_MID)
	_put_px(img, cx, cy + 1, PEBBLE_MID)
	_put_px(img, cx + 1, cy + 1, PEBBLE_DARK)
	if seed_v % 2 == 0:
		_put_px(img, cx + 2, cy + 1, PEBBLE_DARK)
