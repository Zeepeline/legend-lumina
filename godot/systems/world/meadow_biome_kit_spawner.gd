class_name MeadowBiomeKitSpawner
extends RefCounted
## Kit properti & environmental storytelling Lumbung Desa Kincir (Padang Angin)
## serta Gerbang Terowongan Rel Lembah Besi (Gua Batu) — Gelombang Keenam:
## - 2 Tiang Lonceng Angin Sabana (ritual penyelarasan angin & berkat Desa Kincir)
## - 2 Orang-orangan Sawah penjaga ladang Pak Joko & Darma
## - 2 Gerobak Karung Gandum berstempel lumbung Desa Kincir
## - 11 Gulungan Jerami Gandum emas di tepi ladang & sabana
## - 5 Patok Angin penanda jalur kafilah Padang Angin
## - 1 Gerbang Terowongan Rel Lembah Besi bersegel rantai di ruang timur Gua Batu
## Dipasang secara idempoten tanpa menyentuh meadow.tscn maupun cave.tscn.

const TEX_HAY_BALE: Texture2D = preload("res://assets/art/props/meadow_hay_bale.png")
const TEX_SCARECROW: Texture2D = preload("res://assets/art/props/meadow_scarecrow.png")
const TEX_GRAIN_CART: Texture2D = preload("res://assets/art/props/meadow_grain_cart.png")
const TEX_WIND_CHIME: Texture2D = preload("res://assets/art/props/meadow_wind_chime.png")
const TEX_CAVE_GATE: Texture2D = preload("res://assets/art/props/cave_sealed_gate.png")


class WindChimeRibbonAura extends Node2D:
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
		_vis_notifier.rect = Rect2(-24.0, -42.0, 48.0, 48.0)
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
		var is_tuned: bool = gs != null and bool(gs.flags.get(flag_name, false))
		var pulse: float = 0.5 + 0.5 * sin(_t * (4.8 if is_tuned else 2.6))
		var center: Vector2 = Vector2(3.0, -22.0)
		var glow_r: float = roundf((12.0 if is_tuned else 7.0) + pulse * 1.5)
		var glow_col: Color = Color(1.0, 0.86, 0.38, 0.14 + pulse * 0.05) if is_tuned else Color(0.54, 0.90, 0.92, 0.10 + pulse * 0.04)
		# Halo angin piksel berlapis tajam (0 draw_circle buram)
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, glow_r, roundf(glow_r * 0.85), glow_col)
		if is_tuned:
			ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, 6.0, 5.0, Color(1.0, 0.95, 0.62, 0.28 + pulse * 0.08))
			ExplorationJuiceFx.draw_pixel_ellipse(self, center, glow_r + 1.0, roundf(glow_r * 0.85) + 1.0, Color(0.74, 0.98, 0.94, 0.34 + pulse * 0.18), 20)
		# Pita angin & kelopak gandum kecil 1-2 px melayang lembut mengikuti hembusan angin
		var sway: float = roundf(sin(_t * 3.4) * 2.0)
		draw_rect(Rect2(5.0 + sway, -12.0, 2.0, 1.0), Color(0.50, 0.94, 0.92, 0.88))
		draw_rect(Rect2(6.0 + sway, -11.0, 2.0, 1.0), Color(0.74, 0.98, 0.96, 0.65))
		if is_tuned:
			for i: int in 3:
				var p: float = fmod(_t * 0.65 + float(i) * 0.33, 1.0)
				var px_x: float = roundf(3.0 + p * 14.0)
				var px_y: float = roundf(-23.0 + sin(p * TAU + float(i)) * 3.0)
				draw_rect(Rect2(px_x, px_y, 1.0, 1.0), Color(1.0, 0.92, 0.48, (1.0 - p) * 0.88))


const MEADOW_ENTRIES: Array[Dictionary] = [
	# 2 Tiang Lonceng Angin Sabana (ritual penyelarasan angin Desa Kincir)
	{
		"id": "meadow_chime_west",
		"kind": "wind_chime_ritual",
		"pos": Vector2(438.0, 470.0),
		"flag": "meadow_chime_west_tuned",
		"title_key": "meadow_poi_chime_title",
	},
	{
		"id": "meadow_chime_east",
		"kind": "wind_chime_ritual",
		"pos": Vector2(1081.0, 360.0),
		"flag": "meadow_chime_east_tuned",
		"title_key": "meadow_poi_chime_title",
	},
	# 2 Orang-orangan Sawah penjaga ladang Desa Kincir
	{
		"id": "scarecrow_west",
		"kind": "scarecrow",
		"pos": Vector2(238.0, 439.0),
		"title_key": "meadow_poi_scarecrow_title",
		"lore_key": "meadow_poi_scarecrow_w_lore",
	},
	{
		"id": "scarecrow_east",
		"kind": "scarecrow",
		"pos": Vector2(592.0, 280.0),
		"title_key": "meadow_poi_scarecrow_title",
		"lore_key": "meadow_poi_scarecrow_e_lore",
	},
	# 2 Gerobak Karung Gandum lumbung Desa Kincir
	{
		"id": "cart_kincir_south",
		"kind": "grain_cart",
		"pos": Vector2(464.0, 560.0),
		"title_key": "meadow_poi_cart_title",
		"lore_key": "meadow_poi_cart_s_lore",
	},
	{
		"id": "cart_east_road",
		"kind": "grain_cart",
		"pos": Vector2(964.0, 380.0),
		"title_key": "meadow_poi_cart_title",
		"lore_key": "meadow_poi_cart_e_lore",
	},
	# 5 Patok Angin penanda jalur kafilah Padang Angin
	{"id": "post_n1", "kind": "wind_post", "pos": Vector2(627.0, 188.0), "lore_key": "meadow_poi_post_1"},
	{"id": "post_ne1", "kind": "wind_post", "pos": Vector2(1136.0, 224.0), "lore_key": "meadow_poi_post_2"},
	{"id": "post_mid1", "kind": "wind_post", "pos": Vector2(896.0, 624.0), "lore_key": "meadow_poi_post_1"},
	{"id": "post_sw1", "kind": "wind_post", "pos": Vector2(460.0, 836.0), "lore_key": "meadow_poi_post_3"},
	{"id": "post_se1", "kind": "wind_post", "pos": Vector2(1038.0, 825.0), "lore_key": "meadow_poi_post_3"},
	# 12 Gulungan Jerami Gandum emas ladang Desa Kincir & sabana
	{"id": "bale_w1", "kind": "hay_bale", "pos": Vector2(152.0, 442.0)},
	{"id": "bale_w2", "kind": "hay_bale", "pos": Vector2(257.0, 553.0)},
	{"id": "bale_w3", "kind": "hay_bale", "pos": Vector2(384.0, 532.0)},
	{"id": "bale_e1", "kind": "hay_bale", "pos": Vector2(560.0, 368.0)},
	{"id": "bale_e2", "kind": "hay_bale", "pos": Vector2(640.0, 248.0)},
	{"id": "bale_e3", "kind": "hay_bale", "pos": Vector2(823.0, 439.0)},
	{"id": "bale_m1", "kind": "hay_bale", "pos": Vector2(544.0, 640.0)},
	{"id": "bale_m2", "kind": "hay_bale", "pos": Vector2(815.0, 609.0)},
	{"id": "bale_s1", "kind": "hay_bale", "pos": Vector2(528.0, 758.0)},
	{"id": "bale_s2", "kind": "hay_bale", "pos": Vector2(874.0, 673.0)},
	{"id": "bale_se1", "kind": "hay_bale", "pos": Vector2(994.0, 779.0)},
	{"id": "bale_fe1", "kind": "hay_bale", "pos": Vector2(1168.0, 640.0)},
]

const CAVE_GATE_SPEC: Dictionary = {
	"id": "cave_iron_valley_gate",
	"kind": "cave_gate",
	"pos": Vector2(828.0, 392.0),
	"title_key": "cave_poi_iron_gate_title",
}


static func attach_to_meadow(target: Node2D) -> int:
	if target == null:
		return 0
	var spawned: int = 0
	for spec: Dictionary in MEADOW_ENTRIES:
		var sid: String = str(spec["id"])
		var nname: String = "MeadowKit_%s" % sid
		if target.get_node_or_null(nname) != null:
			continue
		var node: StaticBody2D = _build_prop_node(nname, spec)
		if node != null:
			target.add_child(node)
			spawned += 1
	return spawned


static func attach_to_cave(target: Node2D) -> int:
	if target == null:
		return 0
	var nname: String = "CaveKit_iron_valley_gate"
	if target.get_node_or_null(nname) != null:
		return 0
	var node: StaticBody2D = _build_prop_node(nname, CAVE_GATE_SPEC)
	if node != null:
		target.add_child(node)
		return 1
	return 0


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
		"wind_chime_ritual":
			spr.texture = TEX_WIND_CHIME
			spr.offset = Vector2(0.0, -16.0)
			_add_rect_col(body, Vector2(10.0, 6.0), Vector2(-1.0, -2.0))
			var aura: WindChimeRibbonAura = WindChimeRibbonAura.new()
			aura.name = "WindChimeRibbonAura"
			aura.flag_name = str(spec.get("flag", ""))
			body.add_child(aura)
			ia.configure(
				"wind_shrine_chime",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				25.0
			)
		"wind_post":
			spr.texture = TEX_WIND_CHIME
			spr.offset = Vector2(0.0, -16.0)
			_add_rect_col(body, Vector2(10.0, 6.0), Vector2(-1.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate("meadow_poi_post_title"),
				TranslationServer.translate(str(spec["lore_key"])),
				22.0
			)
		"scarecrow":
			spr.texture = TEX_SCARECROW
			spr.offset = Vector2(0.0, -15.0)
			_add_rect_col(body, Vector2(12.0, 7.0), Vector2(0.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				TranslationServer.translate(str(spec["lore_key"])),
				24.0
			)
		"grain_cart":
			spr.texture = TEX_GRAIN_CART
			spr.offset = Vector2(0.0, -11.0)
			_add_rect_col(body, Vector2(26.0, 10.0), Vector2(0.0, -3.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				TranslationServer.translate(str(spec["lore_key"])),
				26.0
			)
		"cave_gate":
			spr.texture = TEX_CAVE_GATE
			spr.offset = Vector2(0.0, -18.0)
			_add_rect_col(body, Vector2(36.0, 12.0), Vector2(0.0, -4.0))
			ia.configure(
				"clue",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				30.0
			)
		_:
			spr.texture = TEX_HAY_BALE
			spr.offset = Vector2(0.0, -9.0)
			_add_rect_col(body, Vector2(20.0, 9.0), Vector2(0.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate("meadow_poi_bale_title"),
				TranslationServer.translate("meadow_poi_bale_lore"),
				21.0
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
