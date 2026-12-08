class_name MinimapHud
extends PanelContainer
## Minimap sudut layar taktis real-terrain pixel-art (74x62 px) bergaya kayu & perkamen (T-33):
## Merasterisasi peta terrain nyata 68x48 (jalan, sungai, danau, jembatan, paving kota, labirin Gua Batu),
## menampilkan panah pemain berbingkai kontras, bos (wajik emas-merah), musuh dekat, NPC kunci,
## portal/pintu, peti belum dibuka (filter otomatis saat dibuka), pin peta kustom, wayfinder misi,
## serta mendukung ketuk/klik untuk membuka Peta Benua dan toggle [N] / Menu Jeda.

const MAP_W: int = 68
const MAP_H: int = 48
const PAD: int = 2
const REFRESH_INTERVAL: float = 0.14

const COL_OUTLINE: Color = Color(0.137, 0.110, 0.102, 0.96)
const COL_BORDER_GOLD: Color = Color(0.925, 0.855, 0.710, 0.88)
const COL_BRIDGE_WOOD: Color = Color(0.82, 0.58, 0.34, 1.0)
const COL_BRIDGE_EDGE: Color = Color(0.36, 0.22, 0.14, 1.0)

const FLOURISH_TEX: Texture2D = preload("res://assets/art/ui/grimoire_flourish.png")
const VINE_TR_TEX: Texture2D = preload("res://assets/art/ui/grimoire_vine_tr.png")
const VINE_BL_TEX: Texture2D = preload("res://assets/art/ui/grimoire_vine_bl.png")

const SHORT_REGION_NAMES: Dictionary = {
	&"kpasar": "Pasar Kota",
	&"kakademi": "Akademi Sihir",
	&"kpermukiman": "Permukiman",
	&"kbawah": "Kota Bawah",
	&"kgate": "Gerbang Kota",
	&"river": "Sungai Senja",
	&"road": "Jalan Raya",
	&"training_glade": "Arena Latih",
}


static func short_title_for(rid: StringName, fallback: String) -> String:
	if SHORT_REGION_NAMES.has(rid):
		return str(SHORT_REGION_NAMES[rid])
	return fallback

static var _terrain_tex_cache: Dictionary = {}

var _title_lbl: Label = null
var _canvas: Control = null
var _accum: float = 0.0
var _pulse_t: float = 0.0
var _cur_rid: StringName = &""
var _cached_static_rid: StringName = &""
var _cur_rect: Rect2i = Rect2i()
var _cur_terrain_tex: ImageTexture = null
var _player_local: Vector2 = Vector2.ZERO
var _player_facing: Vector2 = Vector2.DOWN
var _npc_pts: Array[Dictionary] = []
var _portal_pts: Array[Vector2] = []
var _enemy_pts: Array[Dictionary] = []
var _poi_pts: Array[Dictionary] = []
var _pin_local: Vector2 = Vector2(-9999.0, -9999.0)
var _wayfinder_dir: Vector2 = Vector2.ZERO


static func clear_terrain_cache() -> void:
	_terrain_tex_cache.clear()


static func _surface_carto_color(surf: StringName, rid: StringName) -> Color:
	match surf:
		&"water":
			if rid == &"swamp":
				return Color(0.18, 0.36, 0.44, 1.0)
			if rid == &"snow":
				return Color(0.28, 0.56, 0.72, 1.0)
			return Color(0.24, 0.58, 0.74, 1.0)
		&"dirt":
			return Color(0.76, 0.62, 0.42, 1.0)
		&"sand":
			return Color(0.84, 0.74, 0.50, 1.0)
		&"stone":
			if rid == &"cave":
				return Color(0.42, 0.38, 0.40, 1.0)
			return Color(0.68, 0.65, 0.60, 1.0)
		&"snow":
			return Color(0.76, 0.85, 0.94, 1.0)
		&"swamp":
			return Color(0.26, 0.38, 0.30, 1.0)
		_:
			# grass
			if rid == &"deepwood":
				return Color(0.20, 0.38, 0.26, 1.0)
			if rid == &"forest":
				return Color(0.26, 0.46, 0.28, 1.0)
			return Color(0.36, 0.58, 0.32, 1.0)


## Merasterisasi peta terrain nyata 68x48 piksel dari chunk aktif (GroundTerrain / GroundSprite / TileMap lama + Jembatan).
static func build_terrain_image(chunk_node: Node, region_rect: Rect2i, rid: StringName) -> Image:
	var img: Image = Image.create(MAP_W, MAP_H, false, Image.FORMAT_RGBA8)
	var reg: Dictionary = WorldLayout.get_region(rid)
	var fallback_col: Color = Color(0.24, 0.22, 0.26, 1.0) if rid == &"cave" else (reg.get("color", Color("#4e7a3a")) as Color).darkened(0.32)
	fallback_col.a = 1.0
	img.fill(fallback_col)

	var rw: float = maxf(16.0, float(region_rect.size.x))
	var rh: float = maxf(16.0, float(region_rect.size.y))
	if chunk_node == null:
		return img

	var gter: TileMapLayer = chunk_node.get_node_or_null("GroundTerrain") as TileMapLayer
	var farm_tml: TileMapLayer = chunk_node.get_node_or_null("FarmSoil") as TileMapLayer
	if farm_tml == null:
		farm_tml = chunk_node.get_node_or_null("GroundFarm") as TileMapLayer
	var gspr: Sprite2D = chunk_node.get_node_or_null("GroundSprite") as Sprite2D
	var gspr_img: Image = null
	var gspr_rect: Rect2 = Rect2()
	if gter == null and gspr != null and gspr.texture != null:
		gspr_img = gspr.texture.get_image()
		if gspr_img != null and not gspr_img.is_empty():
			var bsz: Vector2 = gspr.texture.get_size() * gspr.scale
			var bpos: Vector2 = gspr.position - (bsz * 0.5 if gspr.centered else Vector2.ZERO)
			gspr_rect = Rect2(bpos, bsz)

	var g_water: TileMapLayer = chunk_node.get_node_or_null("GroundWater") as TileMapLayer
	var g_sand: TileMapLayer = chunk_node.get_node_or_null("GroundSand") as TileMapLayer
	var g_grass: TileMapLayer = chunk_node.get_node_or_null("GroundGrass") as TileMapLayer
	var g_dirt: TileMapLayer = chunk_node.get_node_or_null("GroundDirt") as TileMapLayer

	for py: int in MAP_H:
		var wy: float = (float(py) + 0.5) / float(MAP_H) * rh
		var cy: int = floori(wy / 16.0)
		for px: int in MAP_W:
			var wx: float = (float(px) + 0.5) / float(MAP_W) * rw
			var cx: int = floori(wx / 16.0)
			var cell: Vector2i = Vector2i(cx, cy)
			var col: Color = fallback_col

			if gter != null and gter.get_cell_source_id(cell) != -1:
				var ac: Vector2i = gter.get_cell_atlas_coords(cell)
				var surf: StringName = Player.classify_terrain_atlas(ac)
				if rid == &"kakademi" and not (ac.y == 0 and ac.x < 4):
					surf = &"stone"
				if farm_tml != null and farm_tml.get_cell_source_id(cell) != -1:
					col = Color(0.54, 0.38, 0.24, 1.0)
				else:
					col = _surface_carto_color(surf, rid)
			elif gspr_img != null and gspr_rect.size.x > 0.0 and gspr_rect.size.y > 0.0:
				var u: float = clampf((wx - gspr_rect.position.x) / gspr_rect.size.x, 0.0, 0.999)
				var v: float = clampf((wy - gspr_rect.position.y) / gspr_rect.size.y, 0.0, 0.999)
				var sx: int = clampi(int(u * float(gspr_img.get_width())), 0, gspr_img.get_width() - 1)
				var sy: int = clampi(int(v * float(gspr_img.get_height())), 0, gspr_img.get_height() - 1)
				var sc: Color = gspr_img.get_pixel(sx, sy)
				if sc.a > 0.15:
					if rid == &"cave":
						# Gua Batu: bedakan tegas dinding batu ungu-kelabu vs lorong tanah-batu hangat
						var is_floor: bool = (sc.r - sc.g) > 0.04 or (sc.r > 0.44 and sc.b > 0.30)
						col = Color(0.60, 0.52, 0.46, 1.0) if is_floor else Color(0.22, 0.20, 0.26, 1.0)
					else:
						col = Color(sc.r * 0.92, sc.g * 0.92, sc.b * 0.92, 1.0)
				if g_water != null and g_water.get_cell_source_id(cell) != -1:
					col = _surface_carto_color(&"water", rid)
			else:
				if g_water != null and g_water.get_cell_source_id(cell) != -1:
					col = _surface_carto_color(&"water", rid)
				elif g_sand != null and g_sand.get_cell_source_id(cell) != -1:
					col = _surface_carto_color(&"sand", rid)
				elif g_grass != null and g_grass.get_cell_source_id(cell) != -1:
					col = _surface_carto_color(&"grass", rid)
				elif g_dirt != null and g_dirt.get_cell_source_id(cell) != -1:
					col = _surface_carto_color(&"dirt", rid)

			img.set_pixel(px, py, col)

	# Khusus Gua Batu: pertegas dinding kolisi Borders/Wall_* agar labirin gua langsung terbaca tajam
	if rid == &"cave":
		var borders: Node = chunk_node.get_node_or_null("Borders")
		if borders != null:
			var wall_col: Color = Color(0.15, 0.12, 0.17, 1.0)
			for ch_w: Node in borders.get_children():
				var cs: CollisionShape2D = ch_w as CollisionShape2D
				if cs == null or cs.disabled or cs.shape == null:
					continue
				var sr: Rect2 = cs.shape.get_rect()
				var wr: Rect2 = Rect2(cs.position + sr.position, sr.size)
				var x0: int = clampi(floori(wr.position.x / rw * float(MAP_W)), 0, MAP_W - 1)
				var y0: int = clampi(floori(wr.position.y / rh * float(MAP_H)), 0, MAP_H - 1)
				var x1: int = clampi(ceili(wr.end.x / rw * float(MAP_W)) - 1, 0, MAP_W - 1)
				var y1: int = clampi(ceili(wr.end.y / rh * float(MAP_H)) - 1, 0, MAP_H - 1)
				for py2: int in range(y0, y1 + 1):
					for px2: int in range(x0, x1 + 1):
						img.set_pixel(px2, py2, wall_col)
		# Tandai kolam genangan gua dengan titik air sian gelap
		for pd_v: Dictionary in CaveAtmosphereFx.DRIP_PUDDLES:
			var pc: Vector2 = pd_v["pos"] as Vector2
			var px_p: int = clampi(int(pc.x / rw * float(MAP_W)), 0, MAP_W - 1)
			var py_p: int = clampi(int(pc.y / rh * float(MAP_H)), 0, MAP_H - 1)
			img.set_pixel(px_p, py_p, Color(0.32, 0.68, 0.86, 1.0))

	# Rasterisasi jembatan kayu resmi (BridgesData) & node Bridge* agar jalur menyeberang sungai/danau terlihat jelas
	var bridge_rects: Array[Rect2] = []
	if BridgesData.LIST.has(rid):
		for br_v: Variant in BridgesData.LIST[rid] as Array:
			bridge_rects.append(Rect2(br_v as Rect2i))
	var ys_node: Node = chunk_node.get_node_or_null("YSorted")
	for cont: Node in [chunk_node, ys_node]:
		if cont == null:
			continue
		for ch_b: Node in cont.get_children():
			if ch_b is Sprite2D and ch_b.name.begins_with("Bridge"):
				var bspr: Sprite2D = ch_b as Sprite2D
				if bspr.texture != null:
					var bsz2: Vector2 = bspr.texture.get_size() * bspr.scale
					var bpos2: Vector2 = bspr.position - (bsz2 * 0.5 if bspr.centered else Vector2.ZERO)
					bridge_rects.append(Rect2(bpos2, bsz2))

	for br: Rect2 in bridge_rects:
		var bx0: int = clampi(floori(br.position.x / rw * float(MAP_W)), 0, MAP_W - 1)
		var by0: int = clampi(floori(br.position.y / rh * float(MAP_H)), 0, MAP_H - 1)
		var bx1: int = clampi(maxi(bx0 + 1, ceili(br.end.x / rw * float(MAP_W)) - 1), 0, MAP_W - 1)
		var by1: int = clampi(maxi(by0 + 1, ceili(br.end.y / rh * float(MAP_H)) - 1), 0, MAP_H - 1)
		var horiz: bool = (bx1 - bx0) >= (by1 - by0)
		var thick: int = (by1 - by0 + 1) if horiz else (bx1 - bx0 + 1)
		for py_b: int in range(by0, by1 + 1):
			for px_b: int in range(bx0, bx1 + 1):
				var is_edge: bool = false
				if thick >= 3:
					is_edge = (py_b == by0 or py_b == by1) if horiz else (px_b == bx0 or px_b == bx1)
				img.set_pixel(px_b, py_b, COL_BRIDGE_EDGE if is_edge else COL_BRIDGE_WOOD)

	return img


func _ready() -> void:
	name = "MinimapHud"
	theme_type_variation = &"GrimoireDarkPanel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	anchor_left = 1.0
	anchor_right = 1.0
	anchor_top = 0.0
	anchor_bottom = 0.0
	offset_left = -90.0
	offset_right = -6.0
	offset_top = 30.0
	offset_bottom = 100.0

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override(&"separation", 2)
	vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(vbox)

	var hdr_row: HBoxContainer = HBoxContainer.new()
	hdr_row.name = "HeaderRow"
	hdr_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hdr_row.add_theme_constant_override(&"separation", 2)
	hdr_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(hdr_row)

	var fl_left: TextureRect = TextureRect.new()
	fl_left.name = "FlourishLeft"
	fl_left.texture = FLOURISH_TEX
	fl_left.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	fl_left.custom_minimum_size = Vector2(9.0, 5.0)
	fl_left.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fl_left.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fl_left.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fl_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr_row.add_child(fl_left)

	_title_lbl = Label.new()
	_title_lbl.name = "RegionMiniLabel"
	_title_lbl.theme_type_variation = &"LightLabel"
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.add_theme_font_size_override(&"font_size", 7)
	_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_lbl.text = "Desa Lumina"
	hdr_row.add_child(_title_lbl)

	var fl_right: TextureRect = TextureRect.new()
	fl_right.name = "FlourishRight"
	fl_right.texture = FLOURISH_TEX
	fl_right.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	fl_right.flip_h = true
	fl_right.custom_minimum_size = Vector2(9.0, 5.0)
	fl_right.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fl_right.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fl_right.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fl_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr_row.add_child(fl_right)

	_canvas = Control.new()
	_canvas.name = "MinimapCanvas"
	_canvas.custom_minimum_size = Vector2(float(MAP_W), float(MAP_H))
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	_canvas.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_canvas.draw.connect(_on_canvas_draw)
	_canvas.gui_input.connect(_on_canvas_gui_input)
	vbox.add_child(_canvas)

	_setup_corner_vines()

	if EventsBus.ref != null:
		EventsBus.ref.minimap_toggled.connect(_on_minimap_toggled)
		EventsBus.ref.map_changed.connect(_on_map_changed)
		EventsBus.ref.quest_updated.connect(refresh_now)
	refresh_now()


func _setup_corner_vines() -> void:
	var decor: Control = Control.new()
	decor.name = "VineDecor"
	decor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	decor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(decor)

	var v_tr: TextureRect = TextureRect.new()
	v_tr.name = "VineTR"
	v_tr.texture = VINE_TR_TEX
	v_tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	v_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	v_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	v_tr.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	v_tr.offset_left = -15.0
	v_tr.offset_top = -4.0
	v_tr.offset_right = 4.0
	v_tr.offset_bottom = 15.0
	decor.add_child(v_tr)

	var v_bl: TextureRect = TextureRect.new()
	v_bl.name = "VineBL"
	v_bl.texture = VINE_BL_TEX
	v_bl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	v_bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v_bl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	v_bl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	v_bl.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	v_bl.offset_left = -4.0
	v_bl.offset_top = -15.0
	v_bl.offset_right = 15.0
	v_bl.offset_bottom = 4.0
	decor.add_child(v_bl)


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.minimap_toggled.is_connected(_on_minimap_toggled):
			EventsBus.ref.minimap_toggled.disconnect(_on_minimap_toggled)
		if EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.disconnect(_on_map_changed)
		if EventsBus.ref.quest_updated.is_connected(refresh_now):
			EventsBus.ref.quest_updated.disconnect(refresh_now)


func _on_map_changed(_map_path: String, _spawn_id: StringName) -> void:
	_cached_static_rid = &""
	_cur_terrain_tex = null
	refresh_now()


func _gui_input(event: InputEvent) -> void:
	_handle_click_open_map(event)


func _on_canvas_gui_input(event: InputEvent) -> void:
	_handle_click_open_map(event)


func _handle_click_open_map(event: InputEvent) -> void:
	if not visible or _is_input_blocked():
		return
	var clicked: bool = false
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		clicked = mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		clicked = st.pressed
	if not clicked:
		return
	if _open_world_map_menu():
		accept_event()


func _open_world_map_menu() -> bool:
	var ancestor: Node = get_parent()
	while ancestor != null:
		var wm: Node = ancestor.get_node_or_null(^"WorldMapMenu")
		if wm == null:
			for ch: Node in ancestor.get_children():
				if ch is WorldMapMenu:
					wm = ch
					break
		if wm is WorldMapMenu:
			var wmm: WorldMapMenu = wm as WorldMapMenu
			if not wmm.visible:
				wmm._open()
			return true
		if ancestor is CanvasLayer:
			break
		ancestor = ancestor.get_parent()
	return false


func _is_input_blocked() -> bool:
	if get_tree() != null and get_tree().paused:
		return true
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return true
	if SceneService.ref != null and SceneService.ref.is_busy():
		return true
	var parent_ci: CanvasItem = get_parent() as CanvasItem
	if parent_ci != null and not parent_ci.visible:
		return true
	var ancestor: Node = get_parent()
	while ancestor != null:
		var ts: CanvasItem = ancestor.get_node_or_null(^"TitleScreen") as CanvasItem
		if ts != null and ts.visible:
			return true
		if ancestor is CanvasLayer:
			break
		ancestor = ancestor.get_parent()
	return false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo and kev.keycode == KEY_N:
			if _is_input_blocked():
				return
			if GameStateStore.ref != null:
				var next_state: bool = GameStateStore.ref.toggle_minimap()
				if EventsBus.ref != null:
					EventsBus.ref.notification_requested.emit(
						tr("msg_minimap_on") if next_state else tr("msg_minimap_off")
					)
				get_viewport().set_input_as_handled()


func set_vertical_offset(top_y: float) -> void:
	offset_top = top_y
	offset_bottom = top_y + 70.0


func get_active_region_id() -> StringName:
	return _cur_rid


func _on_minimap_toggled(_enabled: bool) -> void:
	refresh_now()


func _process(delta: float) -> void:
	_pulse_t += delta
	_accum += delta
	if _accum < REFRESH_INTERVAL:
		return
	_accum = 0.0
	refresh_now()


func _resolve_standalone_rect(chunk_node: Node, rid: StringName) -> Rect2i:
	if chunk_node != null:
		var mb: Variant = chunk_node.get_meta("map_bounds", Rect2i())
		if mb is Rect2i and (mb as Rect2i).size.x > 0 and (mb as Rect2i).size.y > 0:
			return mb as Rect2i
		var gspr: Sprite2D = chunk_node.get_node_or_null("GroundSprite") as Sprite2D
		if gspr != null and gspr.texture != null:
			var sz: Vector2 = gspr.texture.get_size() * gspr.scale
			return Rect2i(0, 0, int(sz.x), int(sz.y))
		for lname: String in ["GroundTerrain", "GroundDirt", "GroundGrass"]:
			var tml: TileMapLayer = chunk_node.get_node_or_null(lname) as TileMapLayer
			if tml != null:
				var ur: Rect2i = tml.get_used_rect()
				if ur.size.x > 0 and ur.size.y > 0:
					return Rect2i(0, 0, ur.end.x * 16, ur.end.y * 16)
	if rid == &"cave":
		return Rect2i(0, 0, 1120, 928)
	if rid == &"training_glade":
		return Rect2i(0, 0, 640, 480)
	return Rect2i(0, 0, 1024, 720)


func refresh_now() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var in_narrative: bool = (
		(DialogueBox.ref != null and DialogueBox.ref.visible)
		or (StoryManager.ref != null and bool(StoryManager.ref.get("_in_cutscene")))
	)
	if gs == null or not gs.show_minimap or gs.is_indoor or gs.story_stage == 1 or in_narrative:
		visible = false
		return

	var rid: StringName = WorldLayout.id_from_path(gs.current_map)
	var player: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	var is_benua: bool = SceneService.ref != null and SceneService.ref.get_benua_world() != null
	if player != null and is_instance_valid(player) and is_benua:
		var at_rid: StringName = WorldLayout.region_at(player.global_position)
		if at_rid != &"":
			rid = at_rid

	var reg: Dictionary = WorldLayout.get_region(rid)
	var chunk_node: Node = _find_active_chunk(rid)
	var title_txt: String = ""
	if not reg.is_empty():
		_cur_rect = reg["rect"] as Rect2i
		title_txt = str(reg.get("name", String(rid)))
	elif rid == &"cave" or rid == &"training_glade" or not gs.is_indoor:
		# T-33: Dukungan penuh peta non-benua (Gua Batu, Arena Latihan, dsb.)
		_cur_rect = _resolve_standalone_rect(chunk_node, rid)
		title_txt = SaveService.map_display_name(gs.current_map)
	else:
		visible = false
		return

	visible = true
	_cur_rid = rid
	if _title_lbl != null:
		_title_lbl.text = short_title_for(rid, title_txt)

	var origin: Vector2 = Vector2(_cur_rect.position)
	var reg_sz: Vector2 = Vector2(_cur_rect.size)

	if player != null and is_instance_valid(player):
		_player_local = (player.global_position - origin) if is_benua else player.position
		var f_var: Variant = player.get("facing")
		if f_var is Vector2 and (f_var as Vector2).length_squared() > 0.01:
			_player_facing = (f_var as Vector2).normalized()
	else:
		_player_local = reg.get("spawn_default", reg_sz * 0.5) as Vector2

	_npc_pts.clear()
	_enemy_pts.clear()
	var static_dirty: bool = _cached_static_rid != rid
	if static_dirty:
		_portal_pts.clear()
		_poi_pts.clear()
		_cur_terrain_tex = _terrain_tex_cache.get(rid, null) as ImageTexture

	if is_inside_tree():
		for n: Node in get_tree().get_nodes_in_group(&"npcs"):
			if not (n is NpcActor) or not is_instance_valid(n):
				continue
			var npc: NpcActor = n as NpcActor
			if not npc.visible:
				continue
			var lp: Vector2 = (npc.global_position - origin) if is_benua else npc.position
			if lp.x < 0.0 or lp.y < 0.0 or lp.x > reg_sz.x or lp.y > reg_sz.y:
				continue
			var badge: String = str(npc.call("_get_role_badge_text")) if npc.has_method("_get_role_badge_text") else ""
			var is_key: bool = not badge.is_empty() or npc.shop_id != &"" or npc.npc_name_key == "npc_kafilah_name"
			_npc_pts.append({"pos": lp, "key": is_key})

		for e: Node in get_tree().get_nodes_in_group(&"enemies"):
			if not (e is EnemyBase) or not is_instance_valid(e):
				continue
			var en: EnemyBase = e as EnemyBase
			if en.hp <= 0:
				continue
			var ep: Vector2 = (en.global_position - origin) if is_benua else en.position
			if ep.x < 0.0 or ep.y < 0.0 or ep.x > reg_sz.x or ep.y > reg_sz.y:
				continue
			var is_boss: bool = en.data != null and en.data.is_boss
			if is_boss or ep.distance_squared_to(_player_local) <= 360.0 * 360.0:
				_enemy_pts.append({"pos": ep, "boss": is_boss})

		if static_dirty:
			if chunk_node != null:
				_cached_static_rid = rid
				if _cur_terrain_tex == null:
					var img: Image = build_terrain_image(chunk_node, _cur_rect, rid)
					var tex: ImageTexture = ImageTexture.create_from_image(img)
					_terrain_tex_cache[rid] = tex
					_cur_terrain_tex = tex
				for ch: Node in chunk_node.get_children():
					if ch is Portal and is_instance_valid(ch):
						_portal_pts.append((ch as Node2D).position)
				var ys: Node = chunk_node.get_node_or_null("YSorted")
				if ys != null:
					for ych: Node in ys.get_children():
						if not (ych is Node2D):
							continue
						var yname: String = String(ych.name)
						var raw_cid: Variant = ych.get("chest_id")
						var cid: StringName = StringName(str(raw_cid)) if raw_cid != null and not str(raw_cid).is_empty() else &""
						if cid != &"" or ych is MiningNode or yname.begins_with("AncientRunestone_") or yname.begins_with("CaravanPost_") or yname.begins_with("TravelCamp_") or ych.get_node_or_null("ReadableProp") != null:
							_poi_pts.append({"pos": (ych as Node2D).position, "chest_id": cid})

	if gs.map_pin_active:
		var ploc: Vector2 = gs.map_pin_world_pos - origin
		_pin_local = ploc if (ploc.x >= 0.0 and ploc.y >= 0.0 and ploc.x <= reg_sz.x and ploc.y <= reg_sz.y) else Vector2(-9999.0, -9999.0)
	else:
		_pin_local = Vector2(-9999.0, -9999.0)

	_wayfinder_dir = Vector2.ZERO
	var hud_owner: HudOverlay = get_parent() as HudOverlay
	if gs.quest_compass and hud_owner != null and player != null and is_instance_valid(player):
		var p_world: Vector2 = player.global_position if is_benua else (origin + _player_local)
		var wf: Dictionary = hud_owner.compute_quest_wayfinder_for(p_world)
		if not wf.is_empty():
			var tpos: Vector2 = wf["target_pos"] as Vector2
			var diff: Vector2 = tpos - p_world
			if diff.length() > 48.0:
				_wayfinder_dir = diff.normalized()

	if _canvas != null:
		_canvas.queue_redraw()


func _find_active_chunk(rid: StringName) -> Node:
	if SceneService.ref == null:
		return null
	var bw: BenuaWorld = SceneService.ref.get_benua_world()
	if bw != null and is_instance_valid(bw):
		var chunks: Node = bw.get_node_or_null("Chunks")
		if chunks != null:
			for ch: Node in chunks.get_children():
				if str(ch.get_meta("region_id", "")) == str(rid):
					return ch
	return SceneService.ref.get_current_map()


func _to_canvas(local_pos: Vector2, csize: Vector2) -> Vector2:
	var rw: float = maxf(1.0, float(_cur_rect.size.x))
	var rh: float = maxf(1.0, float(_cur_rect.size.y))
	var pad: float = float(PAD)
	var sx: float = clampf(local_pos.x / rw, 0.0, 1.0)
	var sy: float = clampf(local_pos.y / rh, 0.0, 1.0)
	return Vector2(floorf(pad + sx * (csize.x - pad * 2.0)), floorf(pad + sy * (csize.y - pad * 2.0)))


func _draw_framed_px(pos: Vector2, sz_px: int, fill_col: Color) -> void:
	var x0: float = floorf(pos.x - float(sz_px) * 0.5)
	var y0: float = floorf(pos.y - float(sz_px) * 0.5)
	_canvas.draw_rect(Rect2(x0 - 1.0, y0 - 1.0, float(sz_px) + 2.0, float(sz_px) + 2.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(x0, y0, float(sz_px), float(sz_px)), fill_col)


func _draw_pixel_diamond(pos: Vector2, fill_col: Color, core_col: Color) -> void:
	var cx: float = floorf(pos.x)
	var cy: float = floorf(pos.y)
	# Outline gelap 1-px berbentuk wajik
	_canvas.draw_rect(Rect2(cx - 1.0, cy - 3.0, 3.0, 7.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(cx - 3.0, cy - 1.0, 7.0, 3.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(cx - 2.0, cy - 2.0, 5.0, 5.0), COL_OUTLINE)
	# Isi wajik 5x5
	_canvas.draw_rect(Rect2(cx, cy - 2.0, 1.0, 5.0), fill_col)
	_canvas.draw_rect(Rect2(cx - 2.0, cy, 5.0, 1.0), fill_col)
	_canvas.draw_rect(Rect2(cx - 1.0, cy - 1.0, 3.0, 3.0), fill_col)
	_canvas.draw_rect(Rect2(cx, cy, 1.0, 1.0), core_col)


func _draw_player_marker(pc: Vector2) -> void:
	var cx: float = floorf(pc.x)
	var cy: float = floorf(pc.y)
	var fx: int = roundi(clampf(_player_facing.x, -1.0, 1.0))
	var fy: int = roundi(clampf(_player_facing.y, -1.0, 1.0))
	if fx == 0 and fy == 0:
		fy = 1
	# Dasar panah 3x3 + hidung arah hadap 2 px dengan bingkai #1f1410 kontras di salju & hutan
	var nose_x: float = cx + float(fx) * 2.0
	var nose_y: float = cy + float(fy) * 2.0
	_canvas.draw_rect(Rect2(cx - 2.0, cy - 2.0, 5.0, 5.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(nose_x - 1.0, nose_y - 1.0, 3.0, 3.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(cx - 1.0, cy - 1.0, 3.0, 3.0), Color(1.0, 0.98, 0.90, 1.0))
	_canvas.draw_rect(Rect2(nose_x, nose_y, 1.0, 1.0), Color(1.0, 0.86, 0.34, 1.0))


func get_visible_pois() -> Array[Dictionary]:
	var gs: GameStateStore = GameStateStore.ref
	var out: Array[Dictionary] = []
	for pp_d: Dictionary in _poi_pts:
		var cid: StringName = pp_d.get("chest_id", &"") as StringName
		if cid != &"" and gs != null and bool(gs.get_flag(cid, false)):
			continue
		out.append(pp_d)
	return out


func _on_canvas_draw() -> void:
	if _canvas == null or _cur_rect.size == Vector2i.ZERO:
		return
	var sz: Vector2 = _canvas.size
	if sz.x < 10.0 or sz.y < 10.0:
		sz = Vector2(float(MAP_W), float(MAP_H))

	# 1. Latar Real-Terrain Pixel-Art (cached per wilayah) atau fallback warna bioma
	if _cur_terrain_tex != null:
		_canvas.draw_texture_rect(_cur_terrain_tex, Rect2(Vector2.ZERO, sz), false)
	else:
		var reg: Dictionary = WorldLayout.get_region(_cur_rid)
		var base_col: Color = Color(0.24, 0.22, 0.26, 1.0) if _cur_rid == &"cave" else (reg.get("color", Color("#558b3e")) as Color).darkened(0.36)
		base_col.a = 0.95
		_canvas.draw_rect(Rect2(Vector2.ZERO, sz), base_col)

	# 2. Peti belum dibuka, papan misi, pos kafilah, & prasasti (otomatis filter peti sudah dibuka!)
	for pp_d: Dictionary in get_visible_pois():
		var cp: Vector2 = _to_canvas(pp_d["pos"] as Vector2, sz)
		_draw_framed_px(cp, 2, Color(0.45, 0.94, 1.0, 1.0))

	# 3. Portal / Pintu bangunan (biru terang berbingkai gelap)
	for ptl: Vector2 in _portal_pts:
		var cp2: Vector2 = _to_canvas(ptl, sz)
		_draw_framed_px(cp2, 2, Color(0.34, 0.72, 1.0, 1.0))

	# 4. NPC (emas untuk pemberi misi/toko/kafilah, hijau muda untuk warga)
	for np: Dictionary in _npc_pts:
		var cnp: Vector2 = _to_canvas(np["pos"] as Vector2, sz)
		var col: Color = Color(1.0, 0.84, 0.28, 1.0) if bool(np["key"]) else Color(0.68, 0.96, 0.56, 1.0)
		_draw_framed_px(cnp, 2, col)

	# 5. Musuh (kotak merah 2x2) & Bos (wajik merah-emas 5x5 berdenyut)
	var boss_pulse: float = 0.5 + 0.5 * sin(_pulse_t * 5.0)
	for ep_d: Dictionary in _enemy_pts:
		var cep: Vector2 = _to_canvas(ep_d["pos"] as Vector2, sz)
		if bool(ep_d.get("boss", false)):
			var bcol: Color = Color(0.96, 0.24, 0.22, 1.0).lerp(Color(1.0, 0.72, 0.24, 1.0), boss_pulse * 0.45)
			_draw_pixel_diamond(cep, bcol, Color(1.0, 0.94, 0.62, 1.0))
		else:
			_draw_framed_px(cep, 2, Color(0.95, 0.28, 0.24, 1.0))

	# 6. Pin peta kustom (wajik piksel magenta-putih berbingkai gelap)
	if _pin_local.x > -1000.0:
		var cpin: Vector2 = _to_canvas(_pin_local, sz)
		_draw_pixel_diamond(cpin, Color(1.0, 0.42, 0.82, 1.0), Color(1.0, 1.0, 1.0, 1.0))

	# 7. Penunjuk arah target misi di tepi minimap (wajik piksel emas berbingkai)
	if _wayfinder_dir.length_squared() > 0.01:
		var center: Vector2 = sz * 0.5
		var edge_pt: Vector2 = center + _wayfinder_dir * (minf(sz.x, sz.y) * 0.44)
		edge_pt.x = clampf(edge_pt.x, 4.0, sz.x - 4.0)
		edge_pt.y = clampf(edge_pt.y, 4.0, sz.y - 4.0)
		_draw_pixel_diamond(edge_pt, Color(1.0, 0.86, 0.24, 1.0), Color(1.0, 0.98, 0.82, 1.0))

	# 8. Penunjuk posisi & arah Pemain (kontras tajam berbingkai #1f1410)
	var pc: Vector2 = _to_canvas(_player_local, sz)
	_draw_player_marker(pc)

	# 9. Bingkai kartografi ganda hand-drawn krem hangat + tinta arang
	var frame_pts: PackedVector2Array = PackedVector2Array([
		Vector2(0.8, 0.8),
		Vector2(sz.x * 0.5, 0.55),
		Vector2(sz.x - 0.8, 0.8),
		Vector2(sz.x - 0.55, sz.y * 0.5),
		Vector2(sz.x - 0.8, sz.y - 0.8),
		Vector2(sz.x * 0.5, sz.y - 0.55),
		Vector2(0.8, sz.y - 0.8),
		Vector2(0.55, sz.y * 0.5),
		Vector2(0.8, 0.8),
	])
	_canvas.draw_polyline(frame_pts, COL_BORDER_GOLD, 0.85, true)
	var inner_pts: PackedVector2Array = PackedVector2Array([
		Vector2(2.0, 2.0),
		Vector2(sz.x - 2.0, 2.0),
		Vector2(sz.x - 2.0, sz.y - 2.0),
		Vector2(2.0, sz.y - 2.0),
		Vector2(2.0, 2.0),
	])
	_canvas.draw_polyline(inner_pts, Color(COL_OUTLINE.r, COL_OUTLINE.g, COL_OUTLINE.b, 0.45), 0.55, true)
