extends Node2D
## Dua lapis pasir dan sapuan buih, dibatasi pada ubin pantai yang sedang tampil.

const SAND: Texture2D = preload("res://assets/art/ground/lumina_tileset.png")
const SURF: AudioStream = preload("res://assets/audio/ambience/desir_pantai.wav")
const AXES: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
const WET: Color = Color(0.82, 0.78, 0.69)
const FOAM: Color = Color("dce8d7")
const FOAM_INNER: Color = Color(0.86, 0.93, 0.90)
const CLOCK_WRAP_SEC: float = 3600.0
const REDRAW_STEP_HIGH: float = 0.10
const REDRAW_STEP_LOW: float = 0.20

var _world: Node2D = null
var _terrain: ContinentTerrain = null
var _fish: Node2D = null
var _audio: AudioStreamPlayer = null
var _clock: float = 0.0
var _redraw: float = 0.0
var _refresh: float = 1.0
var _scan_low: Vector2i = Vector2i.ZERO
var _scan_cols: int = 0
var _scan_total: int = 0
var _cursor: int = 0
var _cache: Dictionary = {}
var _wet_origins: PackedVector2Array = PackedVector2Array()
var _wet_atlas_px: PackedVector2Array = PackedVector2Array()
var _edge_points: PackedVector2Array = PackedVector2Array()
var _edge_normals: PackedVector2Array = PackedVector2Array()
var _next_wet_origins: PackedVector2Array = PackedVector2Array()
var _next_wet_atlas_px: PackedVector2Array = PackedVector2Array()
var _next_edge_points: PackedVector2Array = PackedVector2Array()
var _next_edge_normals: PackedVector2Array = PackedVector2Array()
var _high_quality: bool = true
var _had_drawn_shore: bool = false
var _redraw_count: int = 0


func _ready() -> void:
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_redraw = 0.0
	if has_active_shore():
		_request_redraw()


func has_active_shore() -> bool:
	return not _wet_origins.is_empty() or not _edge_points.is_empty()


func get_redraw_interval() -> float:
	return REDRAW_STEP_HIGH if _high_quality else REDRAW_STEP_LOW


func _request_redraw() -> void:
	_redraw_count += 1
	queue_redraw()


func configure(world: Node2D) -> void:
	_world = world
	_terrain = world.get("_continent_terrain") as ContinentTerrain
	_fish = world.get_node_or_null("Chunks/IkanPerairan") as Node2D
	name = "PantaiBerombak"
	z_index = -7
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_audio = AudioStreamPlayer.new()
	_audio.name = "DesirOmbak"
	_audio.stream = SURF
	_audio.bus = &"Ambience"
	_audio.volume_db = -60.0
	add_child(_audio)


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_clock = fmod(_clock + delta, CLOCK_WRAP_SEC)
	if _world == null or not is_instance_valid(_world):
		return
	var player: Node2D = _world.get("_player") as Node2D
	if not is_instance_valid(player):
		return
	_refresh += delta
	if _cursor >= _scan_total and _refresh >= 0.75:
		_begin_scan(player.global_position)
	# Pencarian dicicil agar tidak memindai seluruh pantai dalam satu frame.
	for step: int in 64:
		if _cursor >= _scan_total:
			break
		var cell_x: int = _scan_low.x + (_cursor % _scan_cols)
		var cell_y: int = _scan_low.y + int(_cursor / _scan_cols)
		_scan_cell(Vector2i(cell_x, cell_y))
		_cursor += 1
		if _cursor == _scan_total:
			_commit_scan_results()
	if has_active_shore():
		_redraw += delta
		var interval: float = REDRAW_STEP_HIGH if _high_quality else REDRAW_STEP_LOW
		if _redraw >= interval:
			_redraw = 0.0
			_had_drawn_shore = true
			_request_redraw()
	else:
		_redraw = 0.0
		if _had_drawn_shore:
			_had_drawn_shore = false
			_request_redraw()
	_update_audio(player.global_position, delta)


func _commit_scan_results() -> void:
	var was_active: bool = has_active_shore() or _had_drawn_shore
	_wet_origins = _next_wet_origins
	_wet_atlas_px = _next_wet_atlas_px
	_edge_points = _next_edge_points
	_edge_normals = _next_edge_normals
	var now_active: bool = has_active_shore()
	if not now_active and was_active:
		_had_drawn_shore = false
		_redraw = 0.0
		_request_redraw()
	elif now_active and not was_active:
		_had_drawn_shore = true
		_redraw = 0.0
		_request_redraw()


func _begin_scan(point: Vector2) -> void:
	_refresh = 0.0
	_cursor = 0
	_cache.clear()
	_next_wet_origins.clear()
	_next_wet_atlas_px.clear()
	_next_edge_points.clear()
	_next_edge_normals.clear()
	var half: Vector2 = Vector2(400.0, 240.0)
	var vp: Viewport = get_viewport()
	var camera: Camera2D = vp.get_camera_2d() if vp != null else null
	if camera != null:
		point = camera.get_screen_center_position()
		var base: Vector2 = Vector2(480.0, 270.0)
		var aspect: float = get_viewport_rect().size.aspect()
		if aspect > base.aspect():
			base.x = base.y * aspect
		elif aspect > 0.0:
			base.y = base.x / aspect
		half = base / camera.zoom * 0.5 + Vector2(64.0, 64.0)
	var low: Vector2i = Vector2i(((point - half) / 16.0).floor())
	var high: Vector2i = Vector2i(((point + half) / 16.0).ceil())
	_scan_low = low
	_scan_cols = maxi(0, high.x - low.x)
	var rows: int = maxi(0, high.y - low.y)
	_scan_total = _scan_cols * rows
	if _scan_total == 0:
		_commit_scan_results()


func _tile(cell: Vector2i) -> Vector2i:
	if _cache.has(cell):
		return _cache[cell] as Vector2i
	var point: Vector2 = Vector2(cell * 16) + Vector2(8, 8)
	var rid: StringName = WorldLayout.region_at(point)
	var layer: TileMapLayer = null
	var local: Vector2i = cell
	if rid != &"":
		var loaded_v: Variant = _world.get("_loaded_chunks") if _world != null else null
		if loaded_v is Dictionary:
			var region: Node2D = (loaded_v as Dictionary).get(rid) as Node2D
			if is_instance_valid(region) and region.visible:
				layer = region.get_node_or_null("GroundTerrain") as TileMapLayer
				local = Vector2i((region.to_local(point) / 16.0).floor())
	elif _terrain != null:
		var key: Vector2i = Vector2i((point / ContinentTerrain.CHUNK).floor())
		var chunk: Node2D = _terrain._chunks.get(key) as Node2D
		if is_instance_valid(chunk) and chunk.visible:
			layer = chunk.get_node_or_null("GroundTerrain") as TileMapLayer
			local = cell - key * (ContinentTerrain.CHUNK / 16)
	var atlas: Vector2i = Vector2i(-1, -1)
	var has_deck: bool = _terrain != null and _terrain._local_decks.has(cell)
	if layer != null and layer.get_cell_source_id(local) == 0 and not has_deck:
		atlas = layer.get_cell_atlas_coords(local)
	_cache[cell] = atlas
	return atlas


func _scan_cell(cell: Vector2i) -> void:
	var atlas: Vector2i = _tile(cell)
	if atlas.y != 0 or atlas.x < 8 or atlas.x > 11:
		return
	var shore: bool = false
	var origin: Vector2 = Vector2(float(cell.x * 16), float(cell.y * 16))
	var point: Vector2 = origin + Vector2(8.0, 8.0)
	if _terrain != null and _terrain.is_bridge_at(point):
		return
	for axis: Vector2i in AXES:
		var water: Vector2i = _tile(cell + axis)
		if water.x < 12 or water.y < 0 or water.y > 1:
			continue
		var normal: Vector2 = Vector2(float(axis.x), float(axis.y))
		if _fish != null and not bool(_fish.call(&"_water_at", point + normal * 16.0)):
			continue
		shore = true
		_next_edge_points.append(point + normal * 8.0)
		_next_edge_normals.append(normal)
	if shore:
		_next_wet_origins.append(origin)
		_next_wet_atlas_px.append(Vector2(float(atlas.x * 16), float(atlas.y * 16)))


func _update_audio(point: Vector2, delta: float) -> void:
	if _audio == null:
		return
	var distance: float = 320.0
	for i: int in _edge_points.size():
		distance = minf(distance, point.distance_to(_edge_points[i]))
	var strength: float = 1.0 - smoothstep(48.0, 320.0, distance)
	var target: float = lerpf(-60.0, -12.0, strength)
	_audio.volume_db = move_toward(_audio.volume_db, target, delta * 22.0)
	if AudioServer.get_driver_name() == "Dummy":
		return
	if strength > 0.01 and not _audio.playing:
		_audio.play()
	elif strength == 0.0 and _audio.volume_db <= -59.0:
		_audio.stop()


func _draw() -> void:
	var wet_count: int = _wet_origins.size()
	for i: int in wet_count:
		var origin: Vector2 = _wet_origins[i]
		# Periksa ulang agar pasir tidak tertinggal setelah petak dibongkar.
		var point: Vector2 = origin + Vector2(8.0, 8.0)
		if not _ground_visible(point):
			continue
		draw_texture_rect_region(
			SAND,
			Rect2(to_local(origin), Vector2(16.0, 16.0)),
			Rect2(_wet_atlas_px[i], Vector2(16.0, 16.0)),
			WET
		)
	var edge_count: int = _edge_points.size()
	for i: int in edge_count:
		_draw_foam_edge(_edge_points[i], _edge_normals[i])


func _ground_visible(point: Vector2) -> bool:
	var rid: StringName = WorldLayout.region_at(point)
	if rid != &"":
		var loaded_v: Variant = _world.get("_loaded_chunks") if _world != null else null
		if not (loaded_v is Dictionary):
			return false
		var region: Node2D = (loaded_v as Dictionary).get(rid) as Node2D
		return is_instance_valid(region) and region.visible
	if _terrain == null:
		return false
	var key: Vector2i = Vector2i((point / ContinentTerrain.CHUNK).floor())
	var chunk: Node2D = _terrain._chunks.get(key) as Node2D
	return is_instance_valid(chunk) and chunk.visible


func _draw_foam_edge(point: Vector2, normal: Vector2) -> void:
	if not _ground_visible(point - normal * 8.0):
		return
	if _fish != null and not bool(_fish.call(&"_water_at", point + normal * 8.0)):
		return
	var tangent: Vector2 = Vector2(-normal.y, normal.x)
	var phase: float = fposmod(_clock / 4.5 + (point.x + point.y) / 700.0, 1.0)
	var wash: float = sin(phase * PI)
	var travel: float = roundf(8.0 - wash * 11.0)
	var tint: Color = FOAM
	tint.a = 0.25 + wash * 0.55
	var sheen_tint: Color = FOAM_INNER
	sheen_tint.a = maxf(0.0, (wash - 0.35) * 0.42)
	var bubble_tint: Color = Color(FOAM, tint.a * 0.6)
	var band_count: int = 8 if _high_quality else 4
	var sample_step: int = 1 if _high_quality else 2
	var base_hash: int = int(point.x + point.y)
	var phase_slot: int = int(phase * 8.0)
	for band_idx: int in band_count:
		var sample_index: int = band_idx * sample_step
		var along: float = float(sample_index * 2 - 7)
		var jag: float = float(posmod(base_hash + sample_index * 7, 3) - 1)
		var base_vec: Vector2 = point + tangent * along
		var at: Vector2 = to_local(base_vec + normal * (travel + jag)).round()
		draw_rect(Rect2(at, Vector2(2.0, 2.0)), tint)
		if sheen_tint.a > 0.05 and band_idx % 2 == 0:
			var sheen_at: Vector2 = to_local(base_vec + normal * (travel - 2.0 + jag)).round()
			draw_rect(Rect2(sheen_at, Vector2(2.0, 1.0)), sheen_tint)
		if posmod(sample_index + phase_slot, 3) == 0:
			var bubble: Vector2 = to_local(base_vec + normal * (travel + 5.0 + jag)).round()
			draw_rect(Rect2(bubble, Vector2.ONE), bubble_tint)


func _draw_foam(edge: Dictionary) -> void:
	_draw_foam_edge(edge["point"] as Vector2, edge["normal"] as Vector2)


func foam_marks(edge: Dictionary) -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	var point: Vector2 = edge["point"] as Vector2
	var normal: Vector2 = edge["normal"] as Vector2
	var tangent: Vector2 = Vector2(-normal.y, normal.x)
	var phase: float = fposmod(_clock / 4.5 + (point.x + point.y) / 700.0, 1.0)
	var wash: float = sin(phase * PI)
	var travel: float = roundf(8.0 - wash * 11.0)
	var tint: Color = FOAM
	tint.a = 0.25 + wash * 0.55
	var sheen_tint: Color = FOAM_INNER
	sheen_tint.a = maxf(0.0, (wash - 0.35) * 0.42)
	var band_count: int = 8 if _high_quality else 4
	var sample_step: int = 1 if _high_quality else 2
	var base_hash: int = int(point.x + point.y)
	var phase_slot: int = int(phase * 8.0)
	for band_idx: int in band_count:
		var sample_index: int = band_idx * sample_step
		var along: float = float(sample_index * 2 - 7)
		var jag: float = float(posmod(base_hash + sample_index * 7, 3) - 1)
		var base_vec: Vector2 = point + tangent * along
		var at: Vector2 = to_local(base_vec + normal * (travel + jag)).round()
		marks.append({"rect": Rect2(at, Vector2(2.0, 2.0)), "color": tint})
		if sheen_tint.a > 0.05 and band_idx % 2 == 0:
			var sheen_at: Vector2 = to_local(base_vec + normal * (travel - 2.0 + jag)).round()
			marks.append({"rect": Rect2(sheen_at, Vector2(2.0, 1.0)), "color": sheen_tint})
		if posmod(sample_index + phase_slot, 3) == 0:
			var bubble: Vector2 = to_local(base_vec + normal * (travel + 5.0 + jag)).round()
			marks.append({"rect": Rect2(bubble, Vector2.ONE), "color": Color(FOAM, tint.a * 0.6)})
	return marks
