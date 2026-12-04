class_name SnowBiomeKitSpawner
extends RefCounted
## Kit properti & environmental storytelling unik bioma salju Puncak Beku (Tugas T5):
## Menambahkan gapura Fosil Rusuk Tulang Naga, Tungku Obor Kuno Penjaga Cahaya (berelief Selene),
## Kereta Luncur Kafilah Tapal Salju, Tumpukan Batu Penunjuk Pendaki (Cairn), & Rumpun Kristal Es
## secara idempoten tanpa menyentuh snow.tscn langsung.

const TEX_BRAZIER: Texture2D = preload("res://assets/art/props/snow_ancient_brazier.png")
const TEX_RIB_ARCH: Texture2D = preload("res://assets/art/props/snow_dragon_rib_arch.png")
const TEX_SLED: Texture2D = preload("res://assets/art/props/snow_tapal_sled.png")
const TEX_CAIRN: Texture2D = preload("res://assets/art/props/snow_wayfinder_cairn.png")
const TEX_ICE: Texture2D = preload("res://assets/art/props/snow_ice_cluster.png")
const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")


class BrazierFlameAura extends Node2D:
	const REDRAW_STEP: float = 0.066

	var flag_name: String = ""
	var _t: float = 0.0
	var _redraw_accum: float = 0.0
	var _on_screen: bool = true
	var _boot_frames: int = 0
	var _vis_notifier: VisibleOnScreenNotifier2D = null

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_vis_notifier = VisibleOnScreenNotifier2D.new()
		_vis_notifier.name = "VisNotifier"
		_vis_notifier.rect = Rect2(-24.0, -48.0, 48.0, 52.0)
		_vis_notifier.screen_entered.connect(_on_screen_entered)
		_vis_notifier.screen_exited.connect(_on_screen_exited)
		add_child(_vis_notifier)
		if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
			if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
				EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
		_refresh_process_state()
		queue_redraw()

	func _exit_tree() -> void:
		if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
			if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
				EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)

	func _on_screen_entered() -> void:
		_on_screen = true
		_refresh_process_state()
		queue_redraw()

	func _on_screen_exited() -> void:
		_on_screen = false
		_refresh_process_state()

	func _on_quality_changed(_high: bool) -> void:
		_refresh_process_state()
		queue_redraw()

	func _refresh_process_state() -> void:
		var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
		set_process(high and _on_screen)

	func _process(delta: float) -> void:
		if DisplayServer.get_name() != "headless" and _boot_frames < 2:
			_boot_frames += 1
			if _boot_frames == 2 and _vis_notifier != null and not _vis_notifier.is_on_screen():
				_on_screen = false
				_refresh_process_state()
				return
		_t += delta
		_redraw_accum += delta
		if _redraw_accum < REDRAW_STEP:
			return
		_redraw_accum = 0.0
		queue_redraw()

	func _draw() -> void:
		var gs: GameStateStore = GameStateStore.ref
		var is_lit: bool = gs != null and bool(gs.flags.get(flag_name, false))
		var pulse: float = 0.5 + 0.5 * sin(_t * (6.2 if is_lit else 3.0))
		var r_outer: float = roundf((15.0 if is_lit else 8.0) + pulse * 2.0)
		var a_outer: float = (0.14 if is_lit else 0.09) + pulse * 0.04
		var center: Vector2 = Vector2(0.0, -28.0)
		# Pendar cahaya api piksel bertingkat tajam (0 draw_circle buram)
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, r_outer, roundf(r_outer * 0.88), Color(1.0, 0.64, 0.20, a_outer))
		if is_lit:
			var r_mid: float = roundf(10.0 + pulse * 1.5)
			ExplorationJuiceFx.draw_pixel_filled_ellipse(self, Vector2(0.0, -29.0), r_mid, roundf(r_mid * 0.9), Color(1.0, 0.78, 0.28, 0.20 + pulse * 0.05))
			ExplorationJuiceFx.draw_pixel_filled_ellipse(self, Vector2(0.0, -29.0), 5.0 + roundf(pulse), 5.0, Color(1.0, 0.94, 0.58, 0.42))
			# Lidah api piksel di mulut tungku + bara naik 1-px
			var sway: float = roundf(sin(_t * 9.0) * 1.0)
			draw_rect(Rect2(-2.0, -31.0, 5.0, 3.0), Color(1.0, 0.72, 0.22, 0.92))
			draw_rect(Rect2(-1.0 + sway, -33.0, 3.0, 3.0), Color(1.0, 0.94, 0.56, 0.96))
			draw_rect(Rect2(sway, -34.0, 1.0, 1.0), Color(1.0, 0.99, 0.86, 0.96))
			for i: int in 3:
				var p: float = fmod(_t * 0.9 + float(i) * 0.33, 1.0)
				var sx: float = roundf(sin(p * TAU + float(i) * 1.7) * 3.0)
				var sy: float = roundf(-32.0 - p * 10.0)
				draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(1.0, 0.90, 0.48, (1.0 - p) * 0.88))


const ENTRIES: Array[Dictionary] = [
	# 2 Gapura Fosil Rusuk Tulang Naga (pemain dapat berjalan melewati tengah gapura)
	{
		"id": "rib_gate_south",
		"kind": "rib_arch",
		"pos": Vector2(576.0, 920.0),
		"title_key": "snow_poi_rib_title",
		"lore_key": "snow_poi_rib_south_lore",
	},
	{
		"id": "rib_gate_north",
		"kind": "rib_arch",
		"pos": Vector2(612.0, 304.0),
		"title_key": "snow_poi_rib_title",
		"lore_key": "snow_poi_rib_north_lore",
	},
	# 2 Tungku Obor Kuno Penjaga Cahaya (ritual obor & relief tanda cahaya Selene)
	{
		"id": "snow_south",
		"kind": "brazier",
		"pos": Vector2(488.0, 1016.0),
		"flag": "snow_brazier_south_lit",
		"title_key": "snow_poi_brazier_title",
	},
	{
		"id": "snow_north",
		"kind": "brazier",
		"pos": Vector2(864.0, 528.0),
		"flag": "snow_brazier_north_lit",
		"title_key": "snow_poi_brazier_title",
	},
	# 2 Kereta Luncur Kafilah Tapal Salju (1 petunjuk lore investigasi, 1 cerita jalur Lembah Besi)
	{
		"id": "tapal_sled",
		"kind": "sled_clue",
		"pos": Vector2(208.0, 576.0),
		"title_key": "snow_poi_sled_title",
	},
	{
		"id": "sled_supply_east",
		"kind": "sled_inspect",
		"pos": Vector2(1064.0, 624.0),
		"title_key": "snow_poi_sled_east_title",
		"lore_key": "snow_poi_sled_east_lore",
	},
	# 8 Tumpukan Batu Penunjuk Pendaki (Wayfinder Cairn berpita merah)
	{"id": "cairn_s_west", "kind": "cairn", "pos": Vector2(424.0, 1056.0), "lore_key": "snow_poi_cairn_1"},
	{"id": "cairn_se", "kind": "cairn", "pos": Vector2(912.0, 984.0), "lore_key": "snow_poi_cairn_2"},
	{"id": "cairn_bridge_w", "kind": "cairn", "pos": Vector2(596.0, 828.0), "lore_key": "snow_poi_cairn_1"},
	{"id": "cairn_bridge_e", "kind": "cairn", "pos": Vector2(896.0, 816.0), "lore_key": "snow_poi_cairn_2"},
	{"id": "cairn_mid_w", "kind": "cairn", "pos": Vector2(448.0, 664.0), "lore_key": "snow_poi_cairn_3"},
	{"id": "cairn_mid_e", "kind": "cairn", "pos": Vector2(944.0, 664.0), "lore_key": "snow_poi_cairn_3"},
	{"id": "cairn_upper_e", "kind": "cairn", "pos": Vector2(1012.0, 336.0), "lore_key": "snow_poi_cairn_4"},
	{"id": "cairn_summit_w", "kind": "cairn", "pos": Vector2(580.0, 196.0), "lore_key": "snow_poi_cairn_4"},
	# 6 Rumpun Kristal Es Puncak berkilau
	{"id": "ice_sw", "kind": "ice", "pos": Vector2(264.0, 920.0)},
	{"id": "ice_se", "kind": "ice", "pos": Vector2(984.0, 1056.0)},
	{"id": "ice_mid_w", "kind": "ice", "pos": Vector2(352.0, 744.0)},
	{"id": "ice_nw", "kind": "ice", "pos": Vector2(248.0, 448.0)},
	{"id": "ice_ne", "kind": "ice", "pos": Vector2(1080.0, 264.0)},
	{"id": "ice_summit_e", "kind": "ice", "pos": Vector2(820.0, 196.0)},
]


static func attach_to_snow(target: Node2D) -> int:
	if target == null:
		return 0
	var spawned: int = 0
	for spec: Dictionary in ENTRIES:
		var sid: String = str(spec["id"])
		var nname: String = "SnowKit_%s" % sid
		if target.get_node_or_null(nname) != null:
			continue
		var node: StaticBody2D = _build_prop_node(nname, spec)
		if node != null:
			target.add_child(node)
			spawned += 1
	return spawned


static func _build_prop_node(nname: String, spec: Dictionary) -> StaticBody2D:
	var kind: String = str(spec["kind"])
	var sid: String = str(spec["id"])
	var body: StaticBody2D = StaticBody2D.new()
	body.name = nname
	body.position = spec["pos"] as Vector2
	body.collision_layer = 1
	body.collision_mask = 0

	var spr: Sprite2D = Sprite2D.new()
	spr.name = "Sprite"
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var ia: WorldPropInteractable = WorldPropInteractable.new()
	ia.name = "EnvInteractable"

	match kind:
		"rib_arch":
			spr.texture = TEX_RIB_ARCH
			spr.offset = Vector2(0.0, -19.0)
			# Dua kolisi pangkal kiri & kanan agar celah tengah 20 px bisa dilewati pemain
			for side_x: float in [-15.0, 15.0]:
				var cs_r: CollisionShape2D = CollisionShape2D.new()
				var sh_r: RectangleShape2D = RectangleShape2D.new()
				sh_r.size = Vector2(12.0, 8.0)
				cs_r.shape = sh_r
				cs_r.position = Vector2(side_x, -2.0)
				body.add_child(cs_r)
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				TranslationServer.translate(str(spec["lore_key"])),
				26.0
			)
		"brazier":
			spr.texture = TEX_BRAZIER
			spr.offset = Vector2(0.0, -18.0)
			_add_rect_col(body, Vector2(14.0, 8.0), Vector2(0.0, -2.0))
			var aura: BrazierFlameAura = BrazierFlameAura.new()
			aura.name = "BrazierFlameAura"
			aura.flag_name = str(spec.get("flag", ""))
			body.add_child(aura)
			ia.configure(
				"ancient_brazier",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				25.0
			)
		"sled_clue":
			spr.texture = TEX_SLED
			spr.offset = Vector2(0.0, -10.0)
			_add_rect_col(body, Vector2(26.0, 10.0), Vector2(0.0, -3.0))
			ia.configure(
				"clue",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				26.0
			)
		"sled_inspect":
			spr.texture = TEX_SLED
			spr.offset = Vector2(0.0, -10.0)
			_add_rect_col(body, Vector2(26.0, 10.0), Vector2(0.0, -3.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				TranslationServer.translate(str(spec["lore_key"])),
				26.0
			)
		"cairn":
			spr.texture = TEX_CAIRN
			spr.offset = Vector2(0.0, -12.0)
			_add_rect_col(body, Vector2(12.0, 7.0), Vector2(0.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate("snow_poi_cairn_title"),
				TranslationServer.translate(str(spec["lore_key"])),
				22.0
			)
		_:
			spr.texture = TEX_ICE
			spr.offset = Vector2(0.0, -13.0)
			var mat: ShaderMaterial = ShaderMaterial.new()
			mat.shader = SHIMMER_SHADER
			mat.set_shader_parameter(&"shine_color", Color(0.88, 0.99, 1.0, 1.0))
			mat.set_shader_parameter(&"shine_strength", 0.55)
			mat.set_shader_parameter(&"cycle_seconds", 3.6)
			mat.set_shader_parameter(&"band_width", 0.18)
			mat.set_shader_parameter(&"pulse_strength", 0.10)
			spr.material = mat
			_add_rect_col(body, Vector2(14.0, 8.0), Vector2(0.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate("snow_poi_ice_title"),
				TranslationServer.translate("snow_poi_ice_lore"),
				22.0
			)

	body.add_child(spr)
	body.add_child(ia)
	return body


static func _add_rect_col(body: StaticBody2D, sz: Vector2, off: Vector2) -> void:
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: RectangleShape2D = RectangleShape2D.new()
	sh.size = sz
	cs.shape = sh
	cs.position = off
	body.add_child(cs)
