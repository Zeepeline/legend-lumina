class_name CaveAtmosphereFx
extends Node2D
## Atmosfer Gua Batu (T-22):
## - 7 klaster kristal biru-toska & ungu-lumina berpendar dengan shimmer_glow & cahaya berdenyut
## - 5 genangan air gua dengan tetesan air piksel 1-px jatuh berkala + riak konsentris
## - Partikel debu mineral/spora cahaya mengambang lembut
## - 6 guci kuno & peti kayu penambang yang bisa ditebas (R-03) di ceruk gua

const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")
const CRYSTAL_CYAN_TEX: Texture2D = preload("res://assets/art/props/prop_cave_crystal.png")
const CRYSTAL_VIOLET_TEX: Texture2D = preload("res://assets/art/props/prop_cave_crystal_violet.png")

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
	var puddles: Array[Dictionary] = []
	var t_acc: float = 0.0

	func _ready() -> void:
		name = "CaveDripLayer"
		z_index = -1
		z_as_relative = false
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _process(delta: float) -> void:
		t_acc += delta
		queue_redraw()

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
		for pd: Dictionary in puddles:
			var c: Vector2 = pd["pos"] as Vector2
			var rx: float = float(pd["rx"])
			var ry: float = float(pd["ry"])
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
var _add_mat: CanvasItemMaterial = null


func _ready() -> void:
	name = "CaveAtmosphereFx"
	_add_mat = CanvasItemMaterial.new()
	_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_add_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	call_deferred(&"_populate_cave")


func _exit_tree() -> void:
	for n: Node in _spawned_ysorted:
		if is_instance_valid(n):
			n.queue_free()
	_spawned_ysorted.clear()
	_pulse_lights.clear()


func _find_cave_ysorted() -> Node2D:
	if SceneService.ref == null:
		return null
	var cmap: Node = SceneService.ref.get_current_map()
	if cmap == null:
		return null
	var ys: Node2D = cmap.get_node_or_null("YSorted") as Node2D
	return ys if ys != null else (cmap as Node2D)


func _populate_cave() -> void:
	var ys: Node2D = _find_cave_ysorted()
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high

	# 1. Genangan air + tetesan berkala
	var drip_layer: CaveDripLayer = CaveDripLayer.new()
	drip_layer.puddles = DRIP_PUDDLES.duplicate()
	add_child(drip_layer)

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
		if high:
			var smat: ShaderMaterial = ShaderMaterial.new()
			smat.shader = SHIMMER_SHADER
			smat.set_shader_parameter(&"shine_color", Color(0.92, 0.72, 1.0, 1.0) if is_violet else Color(0.72, 0.98, 1.0, 1.0))
			smat.set_shader_parameter(&"shine_strength", 0.42)
			smat.set_shader_parameter(&"cycle_seconds", 3.6 + float(i) * 0.4)
			smat.set_shader_parameter(&"pulse_strength", 0.16)
			smat.set_shader_parameter(&"phase_offset", float(i) * 1.1)
			sp.material = smat
		holder.add_child(sp)

		if high:
			var glow: Sprite2D = Sprite2D.new()
			glow.position = Vector2(0.0, -10.0)
			glow.texture = NightLightFx.radial_light_texture()
			glow.scale = Vector2(0.42, 0.36)
			glow.material = _add_mat
			var gcol: Color = Color(0.74, 0.44, 1.0, 0.24) if is_violet else Color(0.42, 0.88, 1.0, 0.24)
			glow.modulate = gcol
			holder.add_child(glow)

			var lt: PointLight2D = null
			if add_light:
				lt = PointLight2D.new()
				lt.position = Vector2(0.0, -10.0)
				lt.color = Color(0.76, 0.50, 1.0, 1.0) if is_violet else Color(0.45, 0.88, 1.0, 1.0)
				lt.texture = NightLightFx.radial_light_texture()
				lt.texture_scale = 1.45
				lt.energy = 0.78
				holder.add_child(lt)
			_pulse_lights.append({"light": lt, "glow": glow, "phase": float(i) * 1.35, "base_a": 0.24})

			# Spora mineral bercahaya naik pelan dari klaster kristal
			var spores: CPUParticles2D = CPUParticles2D.new()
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
			spores.color = Color(0.86, 0.72, 1.0, 0.70) if is_violet else Color(0.66, 0.96, 1.0, 0.72)
			holder.add_child(spores)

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


func _process(_delta: float) -> void:
	if _pulse_lights.is_empty():
		return
	var t: float = float(Time.get_ticks_msec()) * 0.0025
	for entry: Dictionary in _pulse_lights:
		var ph: float = float(entry["phase"])
		var wave: float = 0.06 * sin(t + ph)
		var lt: PointLight2D = entry["light"] as PointLight2D
		var gl: Sprite2D = entry["glow"] as Sprite2D
		if lt != null and is_instance_valid(lt):
			lt.energy = 0.78 + wave * 1.6
		if gl != null and is_instance_valid(gl):
			gl.modulate.a = clampf(float(entry["base_a"]) + wave, 0.14, 0.34)
