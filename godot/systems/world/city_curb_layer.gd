@tool
extends Node2D

@export_tool_button("Perbarui Curb dari GroundTerrain", "TileMapLayer")
var rebuild_curb_action: Callable = rebuild_from_ground_terrain

@export var curb_segments: PackedVector2Array = PackedVector2Array():
	set(value):
		curb_segments = value
		_invalidate_geometry_cache()
		queue_redraw()

@export_group("Curb Manual")
@export var manual_start: Vector2 = Vector2.ZERO
@export var manual_end: Vector2 = Vector2(32.0, 0.0)
@export_tool_button("Tambah Curb Manual")
var add_manual_curb_action: Callable = add_manual_curb
@export_tool_button("Hapus Curb Manual Terakhir")
var remove_manual_curb_action: Callable = remove_last_manual_curb
@export_tool_button("Hapus Semua Curb Manual")
var clear_manual_curbs_action: Callable = clear_manual_curbs
@export var manual_segments: PackedVector2Array = PackedVector2Array():
	set(value):
		manual_segments = value
		_invalidate_geometry_cache()
		queue_redraw()

@export_group("Penghapus Curb")
@export var eraser_center: Vector2 = Vector2.ZERO
@export var eraser_size: Vector2 = Vector2(32.0, 32.0)
@export_tool_button("Tambah Area Penghapus")
var add_eraser_action: Callable = add_eraser_area
@export_tool_button("Hapus Area Penghapus Terakhir")
var remove_eraser_action: Callable = remove_last_eraser_area
@export_tool_button("Hapus Semua Area Penghapus")
var clear_erasers_action: Callable = clear_eraser_areas
@export var eraser_areas: Array[Rect2] = []:
	set(value):
		eraser_areas = value
		_invalidate_geometry_cache()
		queue_redraw()
@export var tampilkan_area_penghapus: bool = true:
	set(value):
		tampilkan_area_penghapus = value
		queue_redraw()

const SHADOW_COLOR: Color = Color("524a42")
const JOINT_COLOR: Color = Color("80776c")
const STONE_COLOR: Color = Color("b6ada0")
const HIGHLIGHT_COLOR: Color = Color("ded6c7")
const MODULE_LENGTH: float = 8.0
const ROAD_ATLAS_ROW: int = 9
const PAVING_ATLAS_ROW: int = 1
const CITY_VARIANT_COUNT: int = 4

var _geometry_cache_dirty: bool = true
var _cached_drawn_segments: PackedVector2Array = PackedVector2Array()
var _cached_corners: Array[Vector2i] = []
var _cached_curb_snapshot: PackedVector2Array = PackedVector2Array()
var _cached_manual_snapshot: PackedVector2Array = PackedVector2Array()
var _cached_eraser_snapshot: Array[Rect2] = []


func _ready() -> void:
	if curb_segments.is_empty():
		rebuild_from_ground_terrain()
	else:
		queue_redraw()


func rebuild_from_ground_terrain() -> void:
	var parent_node: Node = get_parent()
	if parent_node == null:
		return
	var ground: TileMapLayer = parent_node.get_node_or_null("GroundTerrain") as TileMapLayer
	if ground == null or ground.tile_set == null:
		if curb_segments.is_empty():
			push_warning("CityCurbs membutuhkan GroundTerrain atau curb_segments tersimpan")
		return

	var used_rect: Rect2i = ground.get_used_rect()
	if used_rect.size.x <= 0 or used_rect.size.y <= 0:
		curb_segments = PackedVector2Array()
		return
	var tile_size: Vector2i = ground.tile_set.tile_size
	var rebuilt: PackedVector2Array = PackedVector2Array()

	# Batas horizontal semua permukaan kota tepat pada grid 16x16 GroundTerrain.
	for row: int in range(used_rect.position.y + 1, used_rect.end.y):
		var run_start: int = -1
		for col: int in range(used_rect.position.x, used_rect.end.x + 1):
			var is_boundary: bool = false
			if col < used_rect.end.x:
				var above: int = _ground_kind(ground, Vector2i(col, row - 1))
				var below: int = _ground_kind(ground, Vector2i(col, row))
				is_boundary = _is_curb_boundary(above, below)
			if is_boundary and run_start < 0:
				run_start = col
			elif not is_boundary and run_start >= 0:
				rebuilt.append(ground.position + Vector2(run_start * tile_size.x, row * tile_size.y))
				rebuilt.append(ground.position + Vector2(col * tile_size.x, row * tile_size.y))
				run_start = -1

	# Batas vertikal semua permukaan kota tepat pada grid 16x16 GroundTerrain.
	for col: int in range(used_rect.position.x + 1, used_rect.end.x):
		var run_start: int = -1
		for row: int in range(used_rect.position.y, used_rect.end.y + 1):
			var is_boundary: bool = false
			if row < used_rect.end.y:
				var left: int = _ground_kind(ground, Vector2i(col - 1, row))
				var right: int = _ground_kind(ground, Vector2i(col, row))
				is_boundary = _is_curb_boundary(left, right)
			if is_boundary and run_start < 0:
				run_start = row
			elif not is_boundary and run_start >= 0:
				rebuilt.append(ground.position + Vector2(col * tile_size.x, run_start * tile_size.y))
				rebuilt.append(ground.position + Vector2(col * tile_size.x, row * tile_size.y))
				run_start = -1

	curb_segments = rebuilt
	print_verbose("CityCurbs diperbarui dari GroundTerrain: %d segmen" % (rebuilt.size() / 2))


func add_manual_curb() -> void:
	if manual_start.distance_to(manual_end) < 2.0:
		push_warning("Curb manual membutuhkan dua titik yang berbeda")
		return
	var updated: PackedVector2Array = manual_segments.duplicate()
	updated.append(manual_start)
	updated.append(manual_end)
	manual_segments = updated
	print_verbose("Curb manual ditambahkan: %s -> %s" % [manual_start, manual_end])


func remove_last_manual_curb() -> void:
	if manual_segments.size() < 2:
		return
	var updated: PackedVector2Array = manual_segments.duplicate()
	updated.resize(updated.size() - 2)
	manual_segments = updated


func clear_manual_curbs() -> void:
	manual_segments = PackedVector2Array()


func add_eraser_area() -> void:
	var safe_size: Vector2 = Vector2(maxf(absf(eraser_size.x), 2.0), maxf(absf(eraser_size.y), 2.0))
	var area: Rect2 = Rect2(eraser_center - safe_size * 0.5, safe_size)
	var updated: Array[Rect2] = eraser_areas.duplicate()
	updated.append(area)
	eraser_areas = updated
	print_verbose("Area penghapus curb ditambahkan: %s" % area)


func remove_last_eraser_area() -> void:
	if eraser_areas.is_empty():
		return
	var updated: Array[Rect2] = eraser_areas.duplicate()
	updated.resize(updated.size() - 1)
	eraser_areas = updated


func clear_eraser_areas() -> void:
	eraser_areas = []


func _ground_kind(ground: TileMapLayer, cell: Vector2i) -> int:
	var atlas: Vector2i = ground.get_cell_atlas_coords(cell)
	if atlas.y == ROAD_ATLAS_ROW and atlas.x >= 0 and atlas.x < CITY_VARIANT_COUNT:
		return 2
	if atlas.y == PAVING_ATLAS_ROW and atlas.x >= 0 and atlas.x < CITY_VARIANT_COUNT:
		return 1
	return 0


func _is_curb_boundary(first: int, second: int) -> bool:
	return first != second and (first > 0 or second > 0)


func _invalidate_geometry_cache() -> void:
	_geometry_cache_dirty = true


func _ensure_geometry_cache() -> void:
	if (
		not _geometry_cache_dirty
		and _cached_curb_snapshot == curb_segments
		and _cached_manual_snapshot == manual_segments
		and _cached_eraser_snapshot == eraser_areas
	):
		return
	_cached_drawn_segments.clear()
	_cached_corners.clear()
	var corners: Dictionary = {}
	for idx: int in range(0, curb_segments.size() - 1, 2):
		var fragments: PackedVector2Array = _subtract_eraser_areas(curb_segments[idx], curb_segments[idx + 1])
		for f_idx: int in range(0, fragments.size() - 1, 2):
			_cached_drawn_segments.append(fragments[f_idx])
			_cached_drawn_segments.append(fragments[f_idx + 1])
	for idx: int in range(0, manual_segments.size() - 1, 2):
		_cached_drawn_segments.append(manual_segments[idx])
		_cached_drawn_segments.append(manual_segments[idx + 1])
	for idx: int in range(0, _cached_drawn_segments.size() - 1, 2):
		var p0: Vector2 = _cached_drawn_segments[idx]
		var p1: Vector2 = _cached_drawn_segments[idx + 1]
		corners[Vector2i(roundi(p0.x), roundi(p0.y))] = true
		corners[Vector2i(roundi(p1.x), roundi(p1.y))] = true
	for k: Variant in corners.keys():
		_cached_corners.append(k as Vector2i)
	_cached_curb_snapshot = curb_segments.duplicate()
	_cached_manual_snapshot = manual_segments.duplicate()
	_cached_eraser_snapshot = eraser_areas.duplicate()
	_geometry_cache_dirty = false


func _draw() -> void:
	_ensure_geometry_cache()

	# Pass 1: Bayangan dasar tipis di sisi bawah/kanan agar tidak menimpa badan batu tetangga
	for idx: int in range(0, _cached_drawn_segments.size() - 1, 2):
		_draw_curb_shadow(_cached_drawn_segments[idx], _cached_drawn_segments[idx + 1])

	# Pass 2: Badan batu kapur hangat + sorotan tepi kiri/atas + nat setiap 8 px (2 batu per ubin 16 px)
	for idx: int in range(0, _cached_drawn_segments.size() - 1, 2):
		_draw_curb_body(_cached_drawn_segments[idx], _cached_drawn_segments[idx + 1])

	# Pass 3: Batu penutup sudut 4x4 rapi di setiap pertemuan sudut L / T
	for pt: Vector2i in _cached_corners:
		draw_rect(Rect2(float(pt.x - 1), float(pt.y - 1), 3.0, 3.0), STONE_COLOR)
		draw_rect(Rect2(float(pt.x - 1), float(pt.y - 1), 2.0, 1.0), HIGHLIGHT_COLOR)
		draw_rect(Rect2(float(pt.x - 1), float(pt.y), 1.0, 1.0), HIGHLIGHT_COLOR)

	if Engine.is_editor_hint() and tampilkan_area_penghapus:
		for area: Rect2 in eraser_areas:
			draw_rect(area, Color(0.9, 0.18, 0.16, 0.18), true)
			draw_rect(area, Color(1.0, 0.35, 0.28, 0.9), false, 1.0)


func _subtract_eraser_areas(start: Vector2, finish: Vector2) -> PackedVector2Array:
	var fragments: PackedVector2Array = PackedVector2Array([start, finish])
	for area: Rect2 in eraser_areas:
		var next_fragments: PackedVector2Array = PackedVector2Array()
		for idx: int in range(0, fragments.size() - 1, 2):
			var piece_start: Vector2 = fragments[idx]
			var piece_finish: Vector2 = fragments[idx + 1]
			var cut: Vector2 = _segment_rect_interval(piece_start, piece_finish, area.grow(1.0))
			if cut.x < 0.0:
				next_fragments.append(piece_start)
				next_fragments.append(piece_finish)
				continue
			if cut.x > 0.001:
				next_fragments.append(piece_start)
				next_fragments.append(piece_start.lerp(piece_finish, cut.x))
			if cut.y < 0.999:
				next_fragments.append(piece_start.lerp(piece_finish, cut.y))
				next_fragments.append(piece_finish)
		fragments = next_fragments
	return fragments


func _segment_rect_interval(start: Vector2, finish: Vector2, area: Rect2) -> Vector2:
	var delta: Vector2 = finish - start
	var enter: float = 0.0
	var exit: float = 1.0
	var checks: Array[Vector2] = [
		Vector2(-delta.x, start.x - area.position.x),
		Vector2(delta.x, area.end.x - start.x),
		Vector2(-delta.y, start.y - area.position.y),
		Vector2(delta.y, area.end.y - start.y),
	]
	for check: Vector2 in checks:
		var p: float = check.x
		var q: float = check.y
		if is_zero_approx(p):
			if q < 0.0:
				return Vector2(-1.0, -1.0)
			continue
		var ratio: float = q / p
		if p < 0.0:
			enter = maxf(enter, ratio)
		else:
			exit = minf(exit, ratio)
		if enter > exit:
			return Vector2(-1.0, -1.0)
	return Vector2(clampf(enter, 0.0, 1.0), clampf(exit, 0.0, 1.0))


func _draw_curb_shadow(start: Vector2, finish: Vector2) -> void:
	if start.distance_to(finish) < 2.0:
		return
	var is_horiz: bool = absf(finish.y - start.y) <= absf(finish.x - start.x)
	if is_horiz:
		var x0: float = roundf(minf(start.x, finish.x)) - 1.0
		var x1: float = roundf(maxf(start.x, finish.x)) + 2.0
		var y: float = roundf(start.y)
		draw_rect(Rect2(x0, y - 2.0, x1 - x0, 5.0), SHADOW_COLOR)
	else:
		var y0: float = roundf(minf(start.y, finish.y)) - 1.0
		var y1: float = roundf(maxf(start.y, finish.y)) + 2.0
		var x: float = roundf(start.x)
		draw_rect(Rect2(x - 2.0, y0, 5.0, y1 - y0), SHADOW_COLOR)


func _draw_curb_body(start: Vector2, finish: Vector2) -> void:
	var length: float = start.distance_to(finish)
	if length < 2.0:
		return
	var is_horiz: bool = absf(finish.y - start.y) <= absf(finish.x - start.x)
	if is_horiz:
		var x0: float = roundf(minf(start.x, finish.x)) - 1.0
		var x1: float = roundf(maxf(start.x, finish.x)) + 1.0
		var y: float = roundf(start.y)
		draw_rect(Rect2(x0, y - 1.0, x1 - x0, 3.0), STONE_COLOR)
		draw_rect(Rect2(x0, y - 1.0, x1 - x0, 1.0), HIGHLIGHT_COLOR)
		var jx: float = ceilf((x0 + 2.0) / MODULE_LENGTH) * MODULE_LENGTH
		while jx < x1 - 2.0:
			draw_rect(Rect2(jx, y - 1.0, 1.0, 3.0), JOINT_COLOR)
			jx += MODULE_LENGTH
	else:
		var y0: float = roundf(minf(start.y, finish.y)) - 1.0
		var y1: float = roundf(maxf(start.y, finish.y)) + 1.0
		var x: float = roundf(start.x)
		draw_rect(Rect2(x - 1.0, y0, 3.0, y1 - y0), STONE_COLOR)
		draw_rect(Rect2(x - 1.0, y0, 1.0, y1 - y0), HIGHLIGHT_COLOR)
		var jy: float = ceilf((y0 + 2.0) / MODULE_LENGTH) * MODULE_LENGTH
		while jy < y1 - 2.0:
			draw_rect(Rect2(x - 1.0, jy, 3.0, 1.0), JOINT_COLOR)
			jy += MODULE_LENGTH
