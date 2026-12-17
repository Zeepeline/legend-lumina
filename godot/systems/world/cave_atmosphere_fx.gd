class_name CaveAtmosphereFx
extends Node2D
## Atmosfer Gua Batu (T-22):
## - 7 klaster kristal biru-toska & ungu-lumina berpendar dengan shimmer_glow & cahaya berdenyut
## - 5 genangan air gua dengan tetesan air piksel 1-px jatuh berkala + riak konsentris
## - Partikel debu mineral/spora cahaya mengambang lembut
## - 6 guci kuno & peti kayu penambang yang bisa ditebas (R-03) di ceruk gua
## - Payoff cerita (dunia bereaksi): sebelum `boss_golemk` tumbang urat kristal berdenyut gelisah
##   (cepat, bergetar, ungu-toska dingin). Setelah Golem Kuno ditundukkan denyut melambat; setelah
##   prasasti segel terbaca (`ch2_cave_stele_read`) cahaya kristal stabil, tenang, biru-jernih hangat.

const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")
const CRYSTAL_CYAN_TEX: Texture2D = preload("res://assets/art/props/prop_cave_crystal.png")
const CRYSTAL_VIOLET_TEX: Texture2D = preload("res://assets/art/props/prop_cave_crystal_violet.png")

## Tahap ketenangan kristal: 0 = gelisah, 1 = golem ditundukkan, 2 = prasasti terbaca.
const CALM_TARGET_BY_STAGE: Array[float] = [0.0, 0.55, 1.0]
## Kecepatan transisi denyut per detik (golem tumbang di depan mata -> kristal menenang perlahan).
const CALM_SPEED: float = 0.3
const CALM_GLOW_CYAN: Color = Color(0.62, 0.90, 1.0, 1.0)
const CALM_GLOW_VIOLET: Color = Color(0.68, 0.82, 1.0, 1.0)
const CALM_LIGHT_COLOR: Color = Color(0.72, 0.90, 1.0, 1.0)
const RESTLESS_GLOW_CYAN: Color = Color(0.42, 0.88, 1.0, 1.0)
const RESTLESS_GLOW_VIOLET: Color = Color(0.74, 0.44, 1.0, 1.0)

const CRYSTAL_CLUSTERS: Array[Dictionary] = [
	{"pos": Vector2(140.0, 690.0), "violet": false, "light": false}, # Sudah ada CrystalLight_140 di cave.tscn
	{"pos": Vector2(218.0, 792.0), "violet": true, "light": true},
	{"pos": Vector2(410.0, 620.0), "violet": false, "light": false},
	{"pos": Vector2(300.0, 350.0), "violet": true, "light": false},
	{"pos": Vector2(610.0, 230.0), "violet": false, "light": false},
	{"pos": Vector2(780.0, 748.0), "violet": true, "light": true},
	{"pos": Vector2(890.0, 380.0), "violet": false, "light": false},
]

const DRIP_PUDDLES: Array[Dictionary] = [
	{"pos": Vector2(166.0, 768.0), "rx": 11.0, "ry": 5.0, "phase": 0.2},
	{"pos": Vector2(362.0, 650.0), "rx": 12.0, "ry": 5.5, "phase": 1.4},
	{"pos": Vector2(336.0, 408.0), "rx": 10.0, "ry": 4.5, "phase": 2.7},
	{"pos": Vector2(566.0, 268.0), "rx": 12.0, "ry": 5.5, "phase": 3.5},
	{"pos": Vector2(832.0, 430.0), "rx": 11.0, "ry": 5.0, "phase": 4.9},
]

const CAVE_DESTRUCTIBLES: Array[Dictionary] = [
	{"pos": Vector2(174.0, 822.0), "kind": "pot"},
	{"pos": Vector2(192.0, 818.0), "kind": "crate"},
	{"pos": Vector2(376.0, 698.0), "kind": "pot"},
	{"pos": Vector2(578.0, 286.0), "kind": "crate"},
	{"pos": Vector2(834.0, 782.0), "kind": "pot"},
	{"pos": Vector2(842.0, 444.0), "kind": "crate"},
]


class CaveDripLayer extends Node2D:
	const REDRAW_STEP: float = 1.0 / 15.0

	var puddles: Array[Dictionary] = []
	var t_acc: float = 0.0
	var redraw_acc: float = 0.0

	func _ready() -> void:
		name = "CaveDripLayer"
		z_index = -1
		z_as_relative = false
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _process(delta: float) -> void:
		t_acc = fmod(t_acc + delta, 3600.0)
		redraw_acc += delta
		if redraw_acc < REDRAW_STEP:
			return
		redraw_acc = 0.0
		queue_redraw()

	func _camera_cull_rect() -> Rect2:
		if DisplayServer.get_name() == "headless" or not is_inside_tree():
			return Rect2()
		var vp: Viewport = get_viewport()
		if vp == null:
			return Rect2()
		var cam: Camera2D = vp.get_camera_2d()
		if cam == null or cam.zoom.x <= 0.0 or cam.zoom.y <= 0.0:
			return Rect2()
		var half: Vector2 = vp.get_visible_rect().size / cam.zoom * 0.5 + Vector2(20.0, 24.0)
		var center_local: Vector2 = to_local(cam.get_screen_center_position())
		return Rect2(center_local - half, half * 2.0)

	func _draw_pixel_ellipse(center: Vector2, rx: float, ry: float, col: Color, segs: int) -> void:
		var prev: Vector2i = Vector2i(-9999, -9999)
		for i: int in segs:
			var ang: float = (float(i) / float(segs)) * TAU
			var px: int = int(roundf(center.x + cos(ang) * rx))
			var py: int = int(roundf(center.y + sin(ang) * ry))
			var cur: Vector2i = Vector2i(px, py)
			if cur != prev:
				draw_rect(Rect2(float(px), float(py), 1.0, 1.0), col)
				prev = cur

	func _draw() -> void:
		var cam_rect: Rect2 = _camera_cull_rect()
		var has_cam: bool = cam_rect.size.x > 0.0 and cam_rect.size.y > 0.0
		for pd: Dictionary in puddles:
			var c: Vector2 = pd["pos"] as Vector2
			var rx: float = float(pd["rx"])
			var ry: float = float(pd["ry"])
			if has_cam and not cam_rect.intersects(Rect2(c.x - rx - 2.0, c.y - 36.0, (rx + 2.0) * 2.0, ry + 38.0)):
				continue
			var ph: float = float(pd["phase"])
			# Genangan air gua gelap mengilap dengan kilau biru halus
			for row: int in range(-int(ry), int(ry) + 1):
				var frac: float = float(row) / maxf(1.0, ry)
				var span: float = sqrt(maxf(0.0, 1.0 - frac * frac)) * rx
				draw_rect(Rect2(roundf(c.x - span), roundf(c.y + float(row)), roundf(span * 2.0), 1.0), Color(0.09, 0.16, 0.24, 0.72))
			draw_rect(Rect2(roundf(c.x - rx * 0.45), roundf(c.y - ry * 0.4), roundf(rx * 0.6), 1.0), Color(0.46, 0.78, 0.92, 0.34))

			# Siklus 2.8 detik: tetesan jatuh 0.0..0.32 -> riak 1-px mengembang 0.32..1.0
			var cyc: float = fmod(t_acc * 0.36 + ph, 1.0)
			if cyc < 0.28:
				var fp: float = cyc / 0.28
				var dy: float = lerpf(-34.0, 0.0, fp * fp)
				draw_rect(Rect2(roundf(c.x), roundf(c.y + dy), 1.0, 2.0), Color(0.76, 0.96, 1.0, 0.90))
			else:
				var rp: float = (cyc - 0.28) / 0.72
				var r_rx: float = 1.5 + rp * (rx - 1.5)
				var r_ry: float = 0.8 + rp * (ry - 0.8)
				var a: float = (1.0 - rp) * 0.76
				_draw_pixel_ellipse(c, r_rx, r_ry, Color(0.72, 0.94, 1.0, a), 20)
				if rp < 0.18:
					draw_rect(Rect2(roundf(c.x - 1.0), roundf(c.y - 2.0), 1.0, 1.0), Color(0.84, 0.98, 1.0, 0.85))
					draw_rect(Rect2(roundf(c.x + 1.0), roundf(c.y - 2.0), 1.0, 1.0), Color(0.84, 0.98, 1.0, 0.85))


var _spawned_ysorted: Array[Node] = []
var _pulse_lights: Array[Dictionary] = []
var _drip_layer: CaveDripLayer = null
var _add_mat: CanvasItemMaterial = null
var _high_quality: bool = true
var _calm_stage: int = 0
var _calm_k: float = 0.0
var _pulse_phase: float = 0.0
var _flicker_phase: float = 0.0
var _stage_poll: float = 0.0


func _ready() -> void:
	name = "CaveAtmosphereFx"
	_add_mat = NightLightFx.additive_light_material()
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_calm_stage = _read_calm_stage()
	_calm_k = CALM_TARGET_BY_STAGE[_calm_stage]
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	set_process(_high_quality)
	call_deferred(&"_populate_cave")


## Tahap cerita Gua Batu dari bendera simpanan (aman terhadap GameStateStore null).
static func _read_calm_stage() -> int:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or not bool(gs.flags.get("boss_golemk", false)):
		return 0
	return 2 if bool(gs.flags.get("ch2_cave_stele_read", false)) else 1


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
	for n: Node in _spawned_ysorted:
		if is_instance_valid(n):
			n.queue_free()
	_spawned_ysorted.clear()
	_pulse_lights.clear()
	_drip_layer = null


func _on_quality_changed(high: bool) -> void:
	_apply_visual_quality(high)


func _apply_visual_quality(high: bool) -> void:
	_high_quality = high
	if not high:
		_calm_stage = _read_calm_stage()
		_calm_k = CALM_TARGET_BY_STAGE[_calm_stage]
	set_process(high and not _pulse_lights.is_empty())
	if _drip_layer != null and is_instance_valid(_drip_layer):
		_drip_layer.visible = high
		_drip_layer.set_process(high)
		if high:
			_drip_layer.queue_redraw()
	var extra_motes: CPUParticles2D = get_node_or_null("CaveMotes") as CPUParticles2D
	if extra_motes != null and is_instance_valid(extra_motes):
		extra_motes.emitting = high
		extra_motes.visible = high
	if SceneService.ref != null:
		var cmap: Node = SceneService.ref.get_current_map()
		if cmap != null:
			var map_motes: CPUParticles2D = cmap.get_node_or_null("CaveMotes") as CPUParticles2D
			if map_motes != null and is_instance_valid(map_motes):
				map_motes.emitting = high
				map_motes.visible = high
	for entry: Dictionary in _pulse_lights:
		var sp: Sprite2D = entry["sprite"] as Sprite2D
		var smat: ShaderMaterial = entry["shimmer"] as ShaderMaterial
		if sp != null and is_instance_valid(sp):
			sp.material = smat if high else null
		var gl: Sprite2D = entry["glow"] as Sprite2D
		if gl != null and is_instance_valid(gl):
			gl.visible = high
		var lt: PointLight2D = entry["light"] as PointLight2D
		if lt != null and is_instance_valid(lt):
			lt.enabled = high
		var spores: CPUParticles2D = entry["spores"] as CPUParticles2D
		if spores != null and is_instance_valid(spores):
			spores.emitting = high
			spores.visible = high


func _find_cave_ysorted() -> Node2D:
	var p: Node = get_parent()
	if p != null:
		var pys: Node2D = p.get_node_or_null("YSorted") as Node2D
		if pys != null:
			return pys
	if SceneService.ref == null:
		return null
	var cmap: Node = SceneService.ref.get_current_map()
	if cmap == null:
		return null
	var ys: Node2D = cmap.get_node_or_null("YSorted") as Node2D
	return ys if ys != null else (cmap as Node2D)


func _populate_cave() -> void:
	if not is_inside_tree():
		return
	var ys: Node2D = _find_cave_ysorted()
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high

	# 1. Genangan air + tetesan berkala
	var drip_layer: CaveDripLayer = CaveDripLayer.new()
	drip_layer.puddles = DRIP_PUDDLES.duplicate()
	add_child(drip_layer)
	_drip_layer = drip_layer

	# 2. Klaster kristal gua bercahaya (masuk YSorted agar kedalaman dengan pemain akurat!)
	for i: int in CRYSTAL_CLUSTERS.size():
		var cfg: Dictionary = CRYSTAL_CLUSTERS[i]
		var pos: Vector2 = cfg["pos"] as Vector2
		var is_violet: bool = bool(cfg["violet"])
		var add_light: bool = bool(cfg["light"])
		var holder: Node2D = Node2D.new()
		holder.name = "CaveCrystal_%d" % i
		holder.position = pos

		var sp: Sprite2D = Sprite2D.new()
		sp.texture = CRYSTAL_VIOLET_TEX if is_violet else CRYSTAL_CYAN_TEX
		sp.offset = Vector2(0.0, -11.0)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var smat: ShaderMaterial = ShaderMaterial.new()
		smat.shader = SHIMMER_SHADER
		smat.set_shader_parameter(&"phase_offset", float(i) * 1.1)
		_apply_shimmer_stage(smat, is_violet, i)
		sp.material = smat if high else null
		holder.add_child(sp)

		var glow: Sprite2D = Sprite2D.new()
		glow.position = Vector2(0.0, -10.0)
		glow.texture = NightLightFx.radial_light_texture()
		glow.scale = Vector2(0.42, 0.36)
		glow.material = _add_mat
		var gcol: Color = _glow_color(is_violet, _calm_k)
		gcol.a = 0.24
		glow.modulate = gcol
		glow.visible = high
		holder.add_child(glow)

		var lt: PointLight2D = null
		if add_light:
			lt = PointLight2D.new()
			lt.position = Vector2(0.0, -10.0)
			lt.color = _light_color(is_violet, _calm_k)
			lt.texture = NightLightFx.radial_light_texture()
			lt.texture_scale = 1.45
			lt.energy = 0.78
			lt.enabled = high
			holder.add_child(lt)

		# Spora mineral bercahaya naik pelan dari klaster kristal
		var spores: CPUParticles2D = CPUParticles2D.new()
		spores.name = "CaveMotes"
		spores.position = Vector2(0.0, -12.0)
		spores.z_index = 2
		spores.amount = 4
		spores.lifetime = 2.4
		spores.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		spores.emission_rect_extents = Vector2(10.0, 6.0)
		spores.direction = Vector2(0.0, -1.0)
		spores.spread = 35.0
		spores.gravity = Vector2(0.0, -4.0)
		spores.initial_velocity_min = 3.0
		spores.initial_velocity_max = 8.0
		spores.scale_amount_min = 1.0
		spores.scale_amount_max = 1.8
		_apply_spore_stage(spores, is_violet)
		spores.emitting = high
		spores.visible = high
		holder.add_child(spores)

		_pulse_lights.append({
			"sprite": sp, "light": lt, "glow": glow, "phase": float(i) * 1.35, "base_a": 0.24,
			"violet": is_violet, "shimmer": smat, "index": i, "spores": spores,
		})

		if ys != null:
			ys.add_child(holder)
			_spawned_ysorted.append(holder)
		else:
			add_child(holder)

	# 3. Guci kuno & peti kayu penambang yang bisa ditebas di ceruk gua (R-03)
	if ys != null:
		for di: int in CAVE_DESTRUCTIBLES.size():
			var dcfg: Dictionary = CAVE_DESTRUCTIBLES[di]
			var dp: DestructibleProp = DestructibleProp.new()
			dp.name = "CaveDestructible_%d" % di
			dp.position = dcfg["pos"] as Vector2
			dp.configure(str(dcfg["kind"]), true)
			ys.add_child(dp)
			_spawned_ysorted.append(dp)

	_apply_visual_quality(high)


func _process(delta: float) -> void:
	if not _high_quality or _pulse_lights.is_empty():
		return
	# Pantau bendera cerita 4x/dtk (golem tumbang / prasasti terbaca di dalam gua)
	_stage_poll += delta
	if _stage_poll >= 0.25:
		_stage_poll = 0.0
		var stage: int = _read_calm_stage()
		if stage != _calm_stage:
			_calm_stage = stage
			_refresh_stage_materials()
	var target_k: float = CALM_TARGET_BY_STAGE[_calm_stage]
	_calm_k = move_toward(_calm_k, target_k, delta * CALM_SPEED)
	var restless_w: float = 1.0 - _calm_k
	# Fase terakumulasi: frekuensi melambat mulus tanpa lompatan denyut
	_pulse_phase = fmod(_pulse_phase + delta * lerpf(5.4, 1.1, _calm_k), TAU * 100.0)
	_flicker_phase = fmod(_flicker_phase + delta * 13.0, TAU)
	var amp: float = lerpf(0.11, 0.035, _calm_k)
	var base_energy: float = lerpf(0.80, 0.86, _calm_k)
	for entry: Dictionary in _pulse_lights:
		var ph: float = float(entry["phase"])
		var is_violet: bool = bool(entry["violet"])
		# Gelisah: denyut cepat + getar kedip tak beraturan. Tenang: napas lambat & stabil.
		var wave: float = amp * (
			sin(_pulse_phase + ph)
			+ restless_w * 0.55 * sin(_flicker_phase + ph * 2.3) * sin(_pulse_phase * 0.37 + ph)
		)
		var lt: PointLight2D = entry["light"] as PointLight2D
		var gl: Sprite2D = entry["glow"] as Sprite2D
		if lt != null and is_instance_valid(lt):
			lt.energy = base_energy + wave * 1.6
			lt.color = _light_color(is_violet, _calm_k)
		if gl != null and is_instance_valid(gl):
			var gc: Color = _glow_color(is_violet, _calm_k)
			gc.a = clampf(float(entry["base_a"]) + lerpf(0.0, 0.03, _calm_k) + wave, 0.10, 0.38)
			gl.modulate = gc


static func _glow_color(is_violet: bool, calm_k: float) -> Color:
	if is_violet:
		return RESTLESS_GLOW_VIOLET.lerp(CALM_GLOW_VIOLET, calm_k)
	return RESTLESS_GLOW_CYAN.lerp(CALM_GLOW_CYAN, calm_k)


static func _light_color(is_violet: bool, calm_k: float) -> Color:
	var restless: Color = Color(0.76, 0.50, 1.0, 1.0) if is_violet else Color(0.45, 0.88, 1.0, 1.0)
	return restless.lerp(CALM_LIGHT_COLOR, calm_k)


## Parameter kilau shader per tahap (hanya diganti saat tahap berubah agar siklus tidak melompat tiap frame).
func _apply_shimmer_stage(smat: ShaderMaterial, is_violet: bool, index: int) -> void:
	if smat == null:
		return
	var ck: float = CALM_TARGET_BY_STAGE[_calm_stage]
	var restless_shine: Color = Color(0.92, 0.72, 1.0, 1.0) if is_violet else Color(0.72, 0.98, 1.0, 1.0)
	smat.set_shader_parameter(&"shine_color", restless_shine.lerp(Color(0.80, 0.94, 1.0, 1.0), ck))
	smat.set_shader_parameter(&"shine_strength", lerpf(0.46, 0.38, ck))
	smat.set_shader_parameter(&"cycle_seconds", lerpf(2.4, 5.2, ck) + float(index) * 0.4)
	smat.set_shader_parameter(&"pulse_strength", lerpf(0.24, 0.08, ck))


## Spora mineral: gelisah = naik cepat & banyak getar arah; tenang = melayang pelan, biru jernih.
func _apply_spore_stage(spores: CPUParticles2D, is_violet: bool) -> void:
	if spores == null:
		return
	var ck: float = CALM_TARGET_BY_STAGE[_calm_stage]
	var restless_col: Color = Color(0.86, 0.72, 1.0, 0.70) if is_violet else Color(0.66, 0.96, 1.0, 0.72)
	spores.color = restless_col.lerp(Color(0.74, 0.92, 1.0, 0.66), ck)
	spores.spread = lerpf(50.0, 25.0, ck)
	spores.initial_velocity_min = lerpf(4.0, 2.0, ck)
	spores.initial_velocity_max = lerpf(10.0, 5.0, ck)


func _refresh_stage_materials() -> void:
	for entry: Dictionary in _pulse_lights:
		var is_violet: bool = bool(entry["violet"])
		var smat: ShaderMaterial = entry["shimmer"] as ShaderMaterial
		if smat != null:
			_apply_shimmer_stage(smat, is_violet, int(entry["index"]))
		var spores: CPUParticles2D = entry["spores"] as CPUParticles2D
		if spores != null and is_instance_valid(spores):
			_apply_spore_stage(spores, is_violet)
