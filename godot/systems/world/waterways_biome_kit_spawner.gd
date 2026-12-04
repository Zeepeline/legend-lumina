class_name WaterwaysBiomeKitSpawner
extends RefCounted
## Kit properti & environmental storytelling 4 bioma perairan & jalur Kerajaan Aurel (Gelombang Kedelapan):
## - Danau Cermin (`lake`): 2 Lentera Cermin Suci ritual + 3 Lentera Ziarah Tepian
## - Jalur Sungai Senja (`river`): 2 Bubu Bambu Nelayan Desa Muara + 3 Rak Jemuran Ikan & Garam Muara
## - Rawa Senja (`swamp`): 2 Totem Segel Pemurnian Rawa + 1 Pilar Tenggelam Aurel + 2 Totem Batas Lumpur
## - Jalan Raya Lama (`road`): 1 Prasasti Piagam Niaga Aurel + 3 Pilar Tonggak Jarak Kerajaan Aurel
## Mematuhi standar performa Android R14 (15 FPS, VisibleOnScreenNotifier2D, 0 draw_circle, 0 alokasi _draw).

const TEX_MIRROR_LANTERN: Texture2D = preload("res://assets/art/props/lake_mirror_lantern.png")
const TEX_FISH_TRAP: Texture2D = preload("res://assets/art/props/river_fish_trap.png")
const TEX_DRYING_RACK: Texture2D = preload("res://assets/art/props/river_drying_rack.png")
const TEX_SWAMP_WARD: Texture2D = preload("res://assets/art/props/swamp_ward_totem.png")
const TEX_AUREL_PILLAR: Texture2D = preload("res://assets/art/props/road_aurel_pillar.png")


class WaterwayRitualAura extends Node2D:
	const REDRAW_STEP: float = 0.066

	var flag_name: String = ""
	var palette_kind: String = "sapphire"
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
		var is_active: bool = gs != null and bool(gs.flags.get(flag_name, false))
		var pulse: float = 0.5 + 0.5 * sin(_t * (4.6 if is_active else 2.5))
		var r_outer: float = roundf((14.0 if is_active else 8.0) + pulse * 2.0)
		var center: Vector2 = Vector2(0.0, -22.0)
		var is_emerald: bool = (palette_kind == "emerald")
		var outer_col: Color = Color(0.26, 0.92, 0.58, (0.15 if is_active else 0.08) + pulse * 0.04) if is_emerald else Color(0.36, 0.82, 1.0, (0.16 if is_active else 0.09) + pulse * 0.04)
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, r_outer, roundf(r_outer * 0.88), outer_col)
		if is_active:
			var core_col: Color = Color(0.72, 1.0, 0.80, 0.34 + pulse * 0.06) if is_emerald else Color(1.0, 0.94, 0.58, 0.34 + pulse * 0.06)
			ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, 5.0 + roundf(pulse), 5.0, core_col)
			for i: int in 3:
				var p: float = fmod(_t * 0.60 + float(i) * 0.33, 1.0)
				var sx: float = roundf(sin(p * TAU + float(i) * 1.9) * 3.0)
				var sy: float = roundf(-24.0 - p * 8.0)
				var mote_c: Color = Color(0.64, 1.0, 0.78, (1.0 - p) * 0.86) if is_emerald else Color(0.82, 0.96, 1.0, (1.0 - p) * 0.86)
				draw_rect(Rect2(sx, sy, 1.0, 1.0), mote_c)


const REGION_ENTRIES: Dictionary = {
	&"lake": [
		{
			"id": "lake_lantern_east",
			"kind": "mirror_lantern",
			"pos": Vector2(1072.0, 520.0),
			"flag": "lake_lantern_east_lit",
			"title_key": "lake_poi_lantern_title",
		},
		{
			"id": "lake_lantern_north",
			"kind": "mirror_lantern",
			"pos": Vector2(690.0, 214.0),
			"flag": "lake_lantern_north_lit",
			"title_key": "lake_poi_lantern_title",
		},
		{"id": "lake_pilgrim_1", "kind": "lake_inspect", "pos": Vector2(360.0, 632.0), "lore_key": "lake_poi_pilgrim_1"},
		{"id": "lake_pilgrim_2", "kind": "lake_inspect", "pos": Vector2(820.0, 780.0), "lore_key": "lake_poi_pilgrim_2"},
		{"id": "lake_pilgrim_3", "kind": "lake_inspect", "pos": Vector2(1140.0, 348.0), "lore_key": "lake_poi_pilgrim_3"},
	],
	&"river": [
		{
			"id": "river_trap_west",
			"kind": "fish_trap",
			"pos": Vector2(514.0, 632.0),
			"title_key": "river_poi_trap_title",
		},
		{
			"id": "river_trap_east",
			"kind": "fish_trap",
			"pos": Vector2(2041.0, 642.0),
			"title_key": "river_poi_trap_title",
		},
		{"id": "river_rack_west", "kind": "drying_rack", "pos": Vector2(465.0, 765.0), "lore_key": "river_poi_rack_1"},
		{"id": "river_rack_mid", "kind": "drying_rack", "pos": Vector2(1332.0, 320.0), "lore_key": "river_poi_rack_2"},
		{"id": "river_rack_east", "kind": "drying_rack", "pos": Vector2(2102.0, 409.0), "lore_key": "river_poi_rack_3"},
	],
	&"swamp": [
		{
			"id": "swamp_ward_west",
			"kind": "swamp_ward",
			"pos": Vector2(328.0, 419.0),
			"flag": "swamp_ward_west_purified",
			"title_key": "swamp_poi_ward_title",
		},
		{
			"id": "swamp_ward_east",
			"kind": "swamp_ward",
			"pos": Vector2(920.0, 528.0),
			"flag": "swamp_ward_east_purified",
			"title_key": "swamp_poi_ward_title",
		},
		{
			"id": "swamp_sunken_arch",
			"kind": "swamp_clue",
			"pos": Vector2(664.0, 680.0),
			"title_key": "swamp_poi_sunken_title",
		},
		{"id": "swamp_border_n", "kind": "swamp_inspect", "pos": Vector2(566.0, 200.0), "lore_key": "swamp_poi_border_1"},
		{"id": "swamp_border_s", "kind": "swamp_inspect", "pos": Vector2(760.0, 780.0), "lore_key": "swamp_poi_border_2"},
	],
	&"road": [
		{
			"id": "road_imperial_edict",
			"kind": "road_clue",
			"pos": Vector2(360.0, 1340.0),
			"title_key": "road_poi_edict_title",
		},
		{"id": "road_pillar_south", "kind": "road_pillar", "pos": Vector2(540.0, 1680.0), "lore_key": "road_poi_pillar_1"},
		{"id": "road_pillar_mid", "kind": "road_pillar", "pos": Vector2(339.0, 832.0), "lore_key": "road_poi_pillar_2"},
		{"id": "road_pillar_north", "kind": "road_pillar", "pos": Vector2(540.0, 340.0), "lore_key": "road_poi_pillar_3"},
	],
}


static func attach_to_region(target: Node2D, rid: StringName) -> int:
	if target == null or not REGION_ENTRIES.has(rid):
		return 0
	var spawned: int = 0
	var entries: Array = REGION_ENTRIES[rid] as Array
	for spec_v: Variant in entries:
		var spec: Dictionary = spec_v as Dictionary
		var sid: String = str(spec["id"])
		var nname: String = "WaterKit_%s" % sid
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
		"mirror_lantern":
			spr.texture = TEX_MIRROR_LANTERN
			spr.offset = Vector2(0.0, -16.0)
			_add_rect_col(body, Vector2(12.0, 7.0), Vector2(0.0, -2.0))
			var aura_l: WaterwayRitualAura = WaterwayRitualAura.new()
			aura_l.name = "WaterwayRitualAura"
			aura_l.flag_name = str(spec.get("flag", ""))
			aura_l.palette_kind = "sapphire"
			body.add_child(aura_l)
			ia.configure(
				"mirror_lantern",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				25.0
			)
		"lake_inspect":
			spr.texture = TEX_MIRROR_LANTERN
			spr.offset = Vector2(0.0, -16.0)
			_add_rect_col(body, Vector2(12.0, 7.0), Vector2(0.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate("lake_poi_pilgrim_title"),
				TranslationServer.translate(str(spec["lore_key"])),
				23.0
			)
		"fish_trap":
			spr.texture = TEX_FISH_TRAP
			spr.offset = Vector2(0.0, -9.0)
			_add_rect_col(body, Vector2(20.0, 9.0), Vector2(0.0, -2.0))
			ia.configure(
				"fish_trap",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				25.0
			)
		"drying_rack":
			spr.texture = TEX_DRYING_RACK
			spr.offset = Vector2(0.0, -13.0)
			_add_rect_col(body, Vector2(24.0, 10.0), Vector2(0.0, -3.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate("river_poi_rack_title"),
				TranslationServer.translate(str(spec["lore_key"])),
				25.0
			)
		"swamp_ward":
			spr.texture = TEX_SWAMP_WARD
			spr.offset = Vector2(0.0, -17.0)
			_add_rect_col(body, Vector2(14.0, 8.0), Vector2(0.0, -2.0))
			var aura_s: WaterwayRitualAura = WaterwayRitualAura.new()
			aura_s.name = "WaterwayRitualAura"
			aura_s.flag_name = str(spec.get("flag", ""))
			aura_s.palette_kind = "emerald"
			body.add_child(aura_s)
			ia.configure(
				"swamp_ward",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				25.0
			)
		"swamp_clue":
			spr.texture = TEX_AUREL_PILLAR
			spr.offset = Vector2(0.0, -18.0)
			spr.modulate = Color(0.78, 0.88, 0.82, 1.0)
			_add_rect_col(body, Vector2(16.0, 8.0), Vector2(0.0, -2.0))
			ia.configure(
				"clue",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				26.0
			)
		"swamp_inspect":
			spr.texture = TEX_SWAMP_WARD
			spr.offset = Vector2(0.0, -17.0)
			_add_rect_col(body, Vector2(14.0, 8.0), Vector2(0.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate("swamp_poi_border_title"),
				TranslationServer.translate(str(spec["lore_key"])),
				23.0
			)
		"road_clue":
			spr.texture = TEX_AUREL_PILLAR
			spr.offset = Vector2(0.0, -18.0)
			_add_rect_col(body, Vector2(16.0, 8.0), Vector2(0.0, -2.0))
			ia.configure(
				"clue",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				26.0
			)
		_:
			spr.texture = TEX_AUREL_PILLAR
			spr.offset = Vector2(0.0, -18.0)
			_add_rect_col(body, Vector2(16.0, 8.0), Vector2(0.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate("road_poi_pillar_title"),
				TranslationServer.translate(str(spec["lore_key"])),
				24.0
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
