class_name LayeredHousePolish
extends RefCounted
## Sistem Contact Shadow + Cast Shadow (`z=-2`), Ground Blending (`z=-1` Apron & `z=+1` Rumput Tepi),
## Asap Cerobong, dan Micro-Animations untuk prefab `LayeredBuilding` 4-layer bottom-center (`HouseArka`,
## `HouseCottage`, `CityInn`, `AcadMainHall`). Memakai helper publik `BuildingGroundPolish` secara read-only.

static var _apron_cache: Dictionary = {}
static var _roof_eave_cache: Dictionary = {}


class _ShadowDrawNode extends Node2D:
	var shadow_rects: Array[Rect2] = []
	var shadow_cols: Array[Color] = []

	func _draw() -> void:
		var cnt: int = mini(shadow_rects.size(), shadow_cols.size())
		for i: int in cnt:
			draw_rect(shadow_rects[i], shadow_cols[i])


## Tetesan air hujan mikro (3-5 tetes 1x2 px + percikan 1 px di tanah) dari tepi bawah atap 50°.
## 0% CPU saat cerah, di luar layar, atau Mode Hemat (set_process(false) & visible = false).
class _RoofRainDrips extends Node2D:
	const COL_DROP_TOP: Color = Color(0.74, 0.89, 1.0, 0.80)
	const COL_DROP_TIP: Color = Color(0.92, 0.98, 1.0, 0.92)
	const COL_SPLASH: Color = Color(0.88, 0.96, 1.0, 0.72)

	var _xs: PackedFloat32Array = PackedFloat32Array()
	var _y0s: PackedFloat32Array = PackedFloat32Array()
	var _y1s: PackedFloat32Array = PackedFloat32Array()
	var _phases: PackedFloat32Array = PackedFloat32Array()
	var _rates: PackedFloat32Array = PackedFloat32Array()
	var _active: bool = false

	func configure(eave_x0: float, eave_x1: float, eave_y: float, ground_y: float, seed_v: int) -> void:
		name = "RoofRainDrips"
		z_index = 8
		var span: float = maxf(16.0, eave_x1 - eave_x0)
		var cnt: int = 3 + (absi(seed_v) % 3) # 3..5 tetes per bangunan
		_xs.resize(cnt)
		_y0s.resize(cnt)
		_y1s.resize(cnt)
		_phases.resize(cnt)
		_rates.resize(cnt)
		var fall_dist: float = maxf(18.0, ground_y - eave_y)
		for i: int in cnt:
			var frac: float = (float(i) + 0.5) / float(cnt)
			var h1: int = BuildingGroundPolish.hash2(i * 17, seed_v, 31)
			var h2: int = BuildingGroundPolish.hash2(i * 29, seed_v, 53)
			var jitter_x: float = float((h1 % 7) - 3)
			_xs[i] = roundf(clampf(eave_x0 + span * frac + jitter_x, eave_x0 + 3.0, eave_x1 - 3.0))
			_y0s[i] = roundf(eave_y + float(h2 % 3) - 1.0)
			_y1s[i] = roundf(ground_y + float((h1 >> 3) % 3))
			_phases[i] = float(h2 % 100) / 100.0
			var fall_speed: float = 74.0 + float(h1 % 26)
			_rates[i] = clampf(fall_speed / (fall_dist + 26.0), 0.72, 1.45)
		visible = false
		set_process(false)

	func set_active(on: bool) -> void:
		if _active == on:
			return
		_active = on
		visible = on
		set_process(on)
		if on:
			queue_redraw()

	func _process(delta: float) -> void:
		if not is_finite(delta) or delta <= 0.0:
			return
		if WeatherOverlay.ref == null or not WeatherOverlay.ref.is_raining_active():
			set_active(false)
			return
		var cnt: int = _phases.size()
		for i: int in cnt:
			var p: float = _phases[i] + delta * _rates[i]
			if p >= 1.0:
				p = fposmod(p, 1.0)
			_phases[i] = p
		queue_redraw()

	func _draw() -> void:
		if not _active:
			return
		var cnt: int = _xs.size()
		for i: int in cnt:
			var p: float = _phases[i]
			var x: float = _xs[i]
			var y0: float = _y0s[i]
			var y1: float = _y1s[i]
			if p < 0.12:
				# Butiran kecil menggantung di ujung talang atap sebelum jatuh
				draw_rect(Rect2(x, y0, 1.0, 1.0), COL_DROP_TIP)
			elif p < 0.84:
				# Tetes 1x2 px jatuh vertikal dengan percepatan ringan
				var t: float = (p - 0.12) / 0.72
				var y_cur: float = roundf(lerpf(y0, y1 - 1.0, t * t * 0.55 + t * 0.45))
				draw_rect(Rect2(x, y_cur, 1.0, 1.0), COL_DROP_TOP)
				draw_rect(Rect2(x, y_cur + 1.0, 1.0, 1.0), COL_DROP_TIP)
			else:
				# Percikan mikro 1 px saat menyentuh tanah
				var st: float = (p - 0.84) / 0.16
				var sy: float = y1 - (1.0 if st < 0.55 else 0.0)
				draw_rect(Rect2(x - 1.0, sy, 1.0, 1.0), COL_SPLASH)
				draw_rect(Rect2(x + 1.0, sy, 1.0, 1.0), COL_SPLASH)


class _HouseMicroAnimRig extends Node2D:
	const STEP_SEC: float = 0.22
	var anim_sprites: Array[Sprite2D] = []
	var bob_indices: Array[int] = []
	var bob_base_pos: Array[Vector2] = []
	var daytime_only_sprites: Array[Sprite2D] = []
	var lantern_glow_sprites: Array[Sprite2D] = []
	var rain_drips: _RoofRainDrips = null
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
		_vis.rect = Rect2(-180.0, -300.0, 360.0, 340.0)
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
		_sync_active()

	func _sync_active() -> void:
		visible = _high_quality
		set_process(_high_quality and _on_screen and not anim_sprites.is_empty())
		if rain_drips != null and is_instance_valid(rain_drips):
			var raining_now: bool = WeatherOverlay.ref != null and WeatherOverlay.ref.is_raining_active()
			rain_drips.set_active(raining_now and _high_quality and _on_screen)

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
					var dx_b: float = 1.0 if (ph == 1 or ph == 2) else 0.0
					bsp.position = bp + Vector2(dx_b, dy_b)


static func attach(lb: LayeredBuilding) -> void:
	if lb == null or lb.get_node_or_null(^"GroundContactShadow") != null:
		return
	var porch_sp: Sprite2D = lb.get_node_or_null(^"PorchFloor") as Sprite2D
	if porch_sp == null or porch_sp.texture == null:
		return
	var map_root: Node2D = BuildingGroundPolish.find_map_root(lb)
	var tex_sz: Vector2 = porch_sp.texture.get_size()
	var pw: int = int(tex_sz.x)
	var ph: int = int(tex_sz.y)
	var local_tl: Vector2 = porch_sp.position + porch_sp.offset - (tex_sz * 0.5 if porch_sp.centered else Vector2.ZERO)

	var pb: Rect2 = lb.polish_bounds
	var x0_img: float = pb.position.x
	var bw_img: float = pb.size.x
	var gx0_img: float = lb.stairs_gap_x.x
	var gx1_img: float = lb.stairs_gap_x.y
	if lb.is_flipped_h:
		x0_img = tex_sz.x - (pb.position.x + pb.size.x)
		gx0_img = tex_sz.x - lb.stairs_gap_x.y
		gx1_img = tex_sz.x - lb.stairs_gap_x.x

	var lx0: float = local_tl.x + x0_img
	var lx1: float = lx0 + bw_img
	var lwy: float = local_tl.y + pb.position.y
	var lay1: float = lwy + pb.size.y
	var lgx0: float = local_tl.x + gx0_img
	var lgx1: float = local_tl.x + gx1_img
	var seed_base: int = absi(int(roundf(lb.position.x + lb.position.y * 3.0))) + 404

	# 1. GroundContactShadow (z = -2) & PorchWallShadow (di atas PorchFloor)
	var sh_node: _ShadowDrawNode = _build_contact_shadows(lb, map_root, lx0, lx1, lwy, lay1, lgx0, lgx1, local_tl.y + tex_sz.y)
	lb.add_child(sh_node)
	var porch_wall_sh: _ShadowDrawNode = _ShadowDrawNode.new()
	porch_wall_sh.name = "PorchWallShadow"
	var p_x0: float = lx0 - porch_sp.position.x + 6.0
	var p_y0: float = lwy - porch_sp.position.y
	var p_w: float = maxf(8.0, bw_img - 12.0)
	porch_wall_sh.shadow_rects.append(Rect2(p_x0, p_y0, p_w, 3.0))
	porch_wall_sh.shadow_cols.append(Color(42.0 / 255.0, 28.0 / 255.0, 32.0 / 255.0, 0.36))
	porch_wall_sh.shadow_rects.append(Rect2(p_x0 + 4.0, p_y0 + 3.0, maxf(4.0, p_w - 4.0), 5.0))
	porch_wall_sh.shadow_cols.append(Color(42.0 / 255.0, 28.0 / 255.0, 32.0 / 255.0, 0.18))
	porch_sp.add_child(porch_wall_sh)

	# 2. GroundDirtApron (z = -1) di dasar tangga bila duduk di atas rumput
	var stairs_mid_x: float = (lgx0 + lgx1) * 0.5
	var stairs_bot_y: float = local_tl.y + tex_sz.y
	if lb.has_dirt_apron and map_root != null:
		var apron_surf: StringName = BuildingGroundPolish.sample_surface_at_world(
			map_root,
			lb.global_position + Vector2(stairs_mid_x, stairs_bot_y + 4.0)
		)
		if _is_grass_surface(apron_surf):
			var rx_bucket: int = clampi(int(roundf((lgx1 - lgx0) * 0.5 + 4.0)), 14, 34)
			var apron_sp: Sprite2D = Sprite2D.new()
			apron_sp.name = "GroundDirtApron"
			apron_sp.texture = _get_apron_texture(rx_bucket, 8)
			apron_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			apron_sp.position = Vector2(roundf(stairs_mid_x), roundf(stairs_bot_y + 2.0))
			apron_sp.z_index = -1
			lb.add_child(apron_sp)

	# 3. GroundGrassTufts (z = +1) hanya pada permukaan rumput nyata
	var sway_pts: Array[Vector2] = []
	if map_root != null:
		var tuft_sp: Sprite2D = _build_tufts_sprite(
			lb, map_root, local_tl, pw, ph, lx0, lx1, lwy, lay1, lgx0, lgx1, seed_base, sway_pts
		)
		if tuft_sp != null:
			lb.add_child(tuft_sp)

	# 4. ChimneySmokeRig (satu rig per cerobong pada atap)
	for ci: int in lb.chimney_positions.size():
		var smk: ChimneySmokeRig = ChimneySmokeRig.new()
		smk.position = lb.chimney_positions[ci]
		smk.configure(false)
		lb.add_child(smk)
		smk.name = "ChimneySmokeRig" if ci == 0 else ("ChimneySmokeRig_%d" % ci)
		smk.z_index = 8

	# 5. BuildingMicroAnimRig (lentera beranda + rumput goyang + kupu-kupu)
	var mrig: _HouseMicroAnimRig = _HouseMicroAnimRig.new()
	for pt_s: Vector2 in sway_pts:
		_add_anim_sprite(mrig, BuildingGroundPolish.TUFT_SWAY_TEX, 4, pt_s, false, false)
	if lb.lantern_pos.x > -9000.0:
		var lsp: Sprite2D = _add_anim_sprite(mrig, BuildingGroundPolish.LANTERN_TEX, 4, lb.lantern_pos, false, false)
		lsp.z_index = 4
		var gl: Sprite2D = Sprite2D.new()
		gl.texture = NightLightFx.radial_light_texture()
		gl.scale = Vector2(0.32, 0.28)
		gl.position = lb.lantern_pos + Vector2(0.0, 2.0)
		gl.z_index = 3
		gl.material = NightLightFx.additive_light_material()
		gl.modulate = Color(1.0, 0.84, 0.48, 0.0)
		gl.visible = false
		mrig.add_child(gl)
		mrig.lantern_glow_sprites.append(gl)
	if not sway_pts.is_empty():
		_add_anim_sprite(mrig, BuildingGroundPolish.BUTTERFLY_TEX, 4, sway_pts[0] + Vector2(6.0, -12.0), true, true)
	var roof_sp: Sprite2D = lb.get_roof_sprite()
	if roof_sp != null and roof_sp.texture != null:
		var eave: Vector3 = _resolve_roof_eave_local(roof_sp, lb.is_flipped_h, lx0, lx1, lwy - 22.0)
		var drips: _RoofRainDrips = _RoofRainDrips.new()
		drips.configure(eave.x, eave.y, eave.z, lay1 + 2.0, seed_base)
		mrig.add_child(drips)
		mrig.rain_drips = drips
	if mrig.get_child_count() > 0 or not mrig.anim_sprites.is_empty():
		lb.add_child(mrig)
	else:
		mrig.free()


## Mengembalikan (eave_x0, eave_x1, eave_y) tepi bawah atap 50° dalam koordinat lokal LayeredBuilding.
static func _resolve_roof_eave_local(
	roof_sp: Sprite2D,
	flipped_h: bool,
	fallback_x0: float,
	fallback_x1: float,
	fallback_y: float
) -> Vector3:
	var tex: Texture2D = roof_sp.texture
	if tex == null:
		return Vector3(fallback_x0, fallback_x1, fallback_y)
	var tex_sz: Vector2 = tex.get_size()
	var key: String = tex.resource_path
	var used: Rect2i = Rect2i()
	if not key.is_empty() and _roof_eave_cache.has(key):
		used = _roof_eave_cache[key] as Rect2i
	else:
		var img: Image = tex.get_image()
		if img != null:
			if img.is_compressed():
				img.decompress()
			used = img.get_used_rect()
		if not key.is_empty():
			_roof_eave_cache[key] = used
	if used.size.x <= 4 or used.size.y <= 4:
		return Vector3(fallback_x0, fallback_x1, fallback_y)
	var sx: float = absf(roof_sp.scale.x)
	var sy: float = absf(roof_sp.scale.y)
	var tl: Vector2 = roof_sp.position + roof_sp.offset * Vector2(sx, sy) - (tex_sz * 0.5 * Vector2(sx, sy) if roof_sp.centered else Vector2.ZERO)
	var ux0: float = float(used.position.x)
	var ux1: float = float(used.end.x)
	if flipped_h:
		ux0 = tex_sz.x - float(used.end.x)
		ux1 = tex_sz.x - float(used.position.x)
	var ex0: float = tl.x + ux0 * sx + 4.0
	var ex1: float = tl.x + ux1 * sx - 4.0
	var ey: float = tl.y + float(used.end.y - 2) * sy
	if ex1 <= ex0 + 8.0:
		return Vector3(fallback_x0, fallback_x1, fallback_y)
	return Vector3(ex0, ex1, ey)


static func _build_contact_shadows(
	lb: LayeredBuilding,
	map_root: Node2D,
	lx0: float,
	lx1: float,
	lwy: float,
	lay1: float,
	lgx0: float,
	lgx1: float,
	stairs_bot_y: float
) -> _ShadowDrawNode:
	var sh: _ShadowDrawNode = _ShadowDrawNode.new()
	sh.name = "GroundContactShadow"
	sh.z_index = -2
	var has_stairs_gap: bool = lgx1 > lgx0 + 2.0
	var front_segs: Array[Vector2] = []
	if has_stairs_gap:
		front_segs.append(Vector2(lx0, lgx0))
		front_segs.append(Vector2(lgx1, lx1))
	else:
		front_segs.append(Vector2(lx0, lx1))
	for seg: Vector2 in front_segs:
		if seg.y <= seg.x + 2.0:
			continue
		var mid_w: Vector2 = lb.global_position + Vector2((seg.x + seg.y) * 0.5, lay1 + 4.0)
		var g_surf: bool = _is_grass_surface(BuildingGroundPolish.sample_surface_at_world(map_root, mid_w))
		sh.shadow_rects.append(Rect2(seg.x, lay1 - 1.0, seg.y - seg.x, 4.0))
		sh.shadow_cols.append(_shadow_col(g_surf, 0.44))
		sh.shadow_rects.append(Rect2(seg.x + 5.0, lay1 + 3.0, seg.y - seg.x + 3.0, 5.0))
		sh.shadow_cols.append(_shadow_col(g_surf, 0.22))
	if has_stairs_gap:
		var st_surf: bool = _is_grass_surface(
			BuildingGroundPolish.sample_surface_at_world(map_root, lb.global_position + Vector2((lgx0 + lgx1) * 0.5, stairs_bot_y + 3.0))
		)
		sh.shadow_rects.append(Rect2(lgx0 + 2.0, stairs_bot_y - 1.0, (lgx1 - lgx0) - 4.0, 3.0))
		sh.shadow_cols.append(_shadow_col(st_surf, 0.36))
	var east_surf: bool = _is_grass_surface(
		BuildingGroundPolish.sample_surface_at_world(map_root, lb.global_position + Vector2(lx1 + 6.0, (lwy + lay1) * 0.5))
	)
	sh.shadow_rects.append(Rect2(lx1 - 1.0, lwy + 2.0, 4.0, maxf(6.0, lay1 - lwy)))
	sh.shadow_cols.append(_shadow_col(east_surf, 0.40))
	sh.shadow_rects.append(Rect2(lx1, lwy + 4.0, 11.0, maxf(6.0, lay1 - lwy)))
	sh.shadow_cols.append(_shadow_col(east_surf, 0.22))
	return sh


static func _build_tufts_sprite(
	lb: LayeredBuilding,
	map_root: Node2D,
	local_tl: Vector2,
	pw: int,
	ph: int,
	lx0: float,
	lx1: float,
	lwy: float,
	lay1: float,
	lgx0: float,
	lgx1: float,
	seed_base: int,
	out_sway_pts: Array[Vector2]
) -> Sprite2D:
	var pad: int = 8
	var img: Image = Image.create(pw + pad * 2, ph + pad * 2, false, Image.FORMAT_RGBA8)
	var origin: Vector2 = local_tl - Vector2(float(pad), float(pad))
	var any_drawn: bool = false

	for side_i: int in 2:
		var c_pt: Vector2 = Vector2((lx0 + 2.0) if side_i == 0 else (lx1 - 2.0), lay1 + 1.0)
		if BuildingGroundPolish.sample_surface_at_world(map_root, lb.global_position + c_pt + Vector2(0.0, 3.0)) == &"grass":
			var px_c: int = int(roundf(c_pt.x - origin.x))
			var py_c: int = int(roundf(c_pt.y - origin.y))
			_paint_moss(img, px_c, py_c, seed_base + side_i)
			_paint_pebble(img, px_c + (-4 if side_i == 0 else 3), py_c + 1, seed_base + side_i)
			any_drawn = true

	var cur: int = int(roundf(lx0)) + 4
	var end_x: int = int(roundf(lx1)) - 4
	var idx: int = 0
	var has_stairs_gap: bool = lgx1 > lgx0 + 2.0
	while cur <= end_x:
		var fc: float = float(cur)
		if has_stairs_gap and fc >= lgx0 - 5.0 and fc <= lgx1 + 5.0:
			cur += 6
			continue
		var lpt: Vector2 = Vector2(fc, lay1 + 1.0)
		if BuildingGroundPolish.sample_surface_at_world(map_root, lb.global_position + lpt + Vector2(0.0, 3.5)) == &"grass":
			var px: int = int(roundf(lpt.x - origin.x))
			var py: int = int(roundf(lpt.y - origin.y))
			var has_fl: bool = (BuildingGroundPolish.hash2(px, py, seed_base + idx) % 3 == 0)
			_paint_tuft(img, px, py, seed_base + idx, has_fl)
			if idx % 3 == 1:
				_paint_pebble(img, px + 5, py + 1, seed_base + idx)
			any_drawn = true
			if out_sway_pts.size() < 2 and idx % 2 == 0:
				out_sway_pts.append(lpt + Vector2(0.0, -3.0))
		cur += 9 + (BuildingGroundPolish.hash2(cur, seed_base, 19) % 4)
		idx += 1

	for sx: float in [lx0 - 1.0, lx1 + 1.0]:
		var spt: Vector2 = Vector2(sx, (lwy + lay1) * 0.5)
		if BuildingGroundPolish.sample_surface_at_world(map_root, lb.global_position + spt + Vector2(0.0, 2.0)) == &"grass":
			_paint_tuft(img, int(roundf(spt.x - origin.x)), int(roundf(spt.y - origin.y)), seed_base + int(absf(sx)), false)
			any_drawn = true

	if not any_drawn:
		return null
	var sp: Sprite2D = Sprite2D.new()
	sp.name = "GroundGrassTufts"
	sp.centered = false
	sp.position = origin
	sp.z_index = 1
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.texture = ImageTexture.create_from_image(img)
	return sp


static func _add_anim_sprite(
	mrig: _HouseMicroAnimRig,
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


static func _is_grass_surface(s: StringName) -> bool:
	return s == &"grass" or s == &"swamp_grass"


static func _shadow_col(on_grass: bool, alpha: float) -> Color:
	if on_grass:
		return Color(16.0 / 255.0, 48.0 / 255.0, 22.0 / 255.0, alpha)
	return Color(42.0 / 255.0, 28.0 / 255.0, 32.0 / 255.0, alpha * 0.85)


static func _get_apron_texture(rx: int, ry: int) -> Texture2D:
	var key: String = "%dx%d" % [rx, ry]
	if _apron_cache.has(key):
		return _apron_cache[key] as Texture2D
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
			var hv: int = BuildingGroundPolish.hash2(x, y, 71 + rx) % 100
			if d2 <= 0.58:
				img.set_pixel(x, y, BuildingGroundPolish.DIRT_HI if hv < 28 else (BuildingGroundPolish.DIRT_BASE if hv < 76 else BuildingGroundPolish.DIRT_MID))
			elif d2 <= 0.92 and hv < int((1.06 - d2) * 190.0):
				img.set_pixel(x, y, BuildingGroundPolish.DIRT_BASE if hv < 46 else (BuildingGroundPolish.DIRT_MID if hv < 82 else BuildingGroundPolish.DIRT_SHAD))
			elif d2 <= 1.14 and hv < 20 and y >= cy:
				img.set_pixel(x, y, BuildingGroundPolish.GRASS_MID if hv < 12 else BuildingGroundPolish.DIRT_SHAD)
	_paint_pebble(img, cx - rx + 4, cy + 2, 1)
	_paint_pebble(img, cx - rx / 2, cy + ry - 2, 2)
	_paint_pebble(img, cx + rx / 2 - 1, cy + ry - 1, 3)
	_paint_pebble(img, cx + rx - 5, cy + 2, 4)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_apron_cache[key] = tex
	return tex


static func _put_px(img: Image, px: int, py: int, col: Color) -> void:
	if px >= 0 and px < img.get_width() and py >= 0 and py < img.get_height():
		img.set_pixel(px, py, col)


static func _paint_tuft(img: Image, cx: int, cy: int, seed_v: int, with_flower: bool) -> void:
	for ox: int in range(-3, 4):
		if BuildingGroundPolish.hash2(cx + ox, cy, seed_v) % 3 != 0:
			_put_px(img, cx + ox, cy + 1, BuildingGroundPolish.GRASS_AO if absi(ox) <= 2 else BuildingGroundPolish.GRASS_DARK)
			_put_px(img, cx + ox, cy, BuildingGroundPolish.GRASS_DARK)
	var variant: int = seed_v % 3
	var blades: Array[Vector2i] = [Vector2i(-3, 2), Vector2i(-1, 4), Vector2i(1, 5), Vector2i(3, 3)]
	if variant == 0:
		blades = [Vector2i(-3, 3), Vector2i(-1, 5), Vector2i(1, 4), Vector2i(3, 3)]
	elif variant == 1:
		blades = [Vector2i(-2, 4), Vector2i(0, 6), Vector2i(2, 3)]
	for bl: Vector2i in blades:
		for k: int in range(1, bl.y + 1):
			var col: Color = (
				BuildingGroundPolish.GRASS_MID
				if k < bl.y - 1
				else (BuildingGroundPolish.GRASS_BASE if k == bl.y - 1 else (BuildingGroundPolish.GRASS_TIP if ((seed_v + bl.x) % 2 == 0) else BuildingGroundPolish.GRASS_BASE))
			)
			_put_px(img, cx + bl.x, cy - k, col)
	if with_flower:
		var fcols: Array[Color] = [
			BuildingGroundPolish.FLOWER_CREAM,
			BuildingGroundPolish.FLOWER_GOLD,
			BuildingGroundPolish.FLOWER_PINK,
		]
		var fcol: Color = fcols[seed_v % 3]
		var fx: int = cx + (1 if seed_v % 2 == 0 else -1)
		_put_px(img, fx, cy - 4, fcol)
		_put_px(img, fx + 1, cy - 4, BuildingGroundPolish.FLOWER_CREAM if fcol != BuildingGroundPolish.FLOWER_CREAM else BuildingGroundPolish.FLOWER_GOLD)


static func _paint_moss(img: Image, cx: int, cy: int, seed_v: int) -> void:
	for oy: int in range(-1, 2):
		for ox: int in range(-2, 3):
			if absi(ox) == 2 and oy == -1:
				continue
			var col: Color = BuildingGroundPolish.MOSS_HI if oy == -1 else (BuildingGroundPolish.MOSS_MID if oy == 0 else BuildingGroundPolish.MOSS_DARK)
			if (ox + seed_v) % 3 == 0 and oy == 0:
				col = BuildingGroundPolish.MOSS_HI
			_put_px(img, cx + ox, cy + oy, col)


static func _paint_pebble(img: Image, cx: int, cy: int, seed_v: int) -> void:
	_put_px(img, cx, cy, BuildingGroundPolish.PEBBLE_HI)
	_put_px(img, cx + 1, cy, BuildingGroundPolish.PEBBLE_MID)
	_put_px(img, cx, cy + 1, BuildingGroundPolish.PEBBLE_MID)
	_put_px(img, cx + 1, cy + 1, BuildingGroundPolish.PEBBLE_DARK)
	if seed_v % 2 == 0:
		_put_px(img, cx + 2, cy + 1, BuildingGroundPolish.PEBBLE_DARK)
