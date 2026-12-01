@tool
extends Node2D

@export_tool_button("Perbarui Curb dari GroundTerrain", "TileMapLayer")
var rebuild_curb_action: Callable = rebuild_from_ground_terrain

@export var curb_segments: PackedVector2Array = PackedVector2Array():
	set(value):
		curb_segments = value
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
		queue_redraw()
@export var tampilkan_area_penghapus: bool = true:
	set(value):
		tampilkan_area_penghapus = value
		queue_redraw()

const SHADOW_COLOR: Color = Color("514a43")
const STONE_COLOR: Color = Color("aaa297")
const HIGHLIGHT_COLOR: Color = Color("d5cbb8")
const STONE_LENGTH: float = 9.0
const MODULE_LENGTH: float = 10.0
const ROAD_ATLAS_ROW: int = 9
const PAVING_ATLAS_ROW: int = 1
const CITY_VARIANT_COUNT: int = 4


func _ready() -> void:
	# Scene lama sudah menyimpan segmennya. Scene baru (mis. Akademi) boleh
	# membangun preview pertamanya langsung dari GroundTerrain.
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
		push_warning("CityCurbs membutuhkan sibling GroundTerrain")
		return

	var used_rect: Rect2i = ground.get_used_rect()
	if used_rect.size.x <= 0 or used_rect.size.y <= 0:
		curb_segments = PackedVector2Array()
		return
	var tile_size: Vector2i = ground.tile_set.tile_size
	var rebuilt: PackedVector2Array = PackedVector2Array()

	# Batas horizontal antara baris paving jalan putih dan trotoar abu-abu.
	for row: int in range(used_rect.position.y + 1, used_rect.end.y):
		var run_start: int = -1
		for col: int in range(used_rect.position.x, used_rect.end.x + 1):
			var is_boundary: bool = false
			if col < used_rect.end.x:
				var above: int = _ground_kind(ground, Vector2i(col, row - 1))
				var below: int = _ground_kind(ground, Vector2i(col, row))
				is_boundary = (above == 2 and below == 1) or (above == 1 and below == 2)
			if is_boundary and run_start < 0:
				run_start = col
			elif not is_boundary and run_start >= 0:
				rebuilt.append(ground.position + Vector2(run_start * tile_size.x, row * tile_size.y))
				rebuilt.append(ground.position + Vector2(col * tile_size.x, row * tile_size.y))
				run_start = -1

	# Batas vertikal antara kolom paving jalan putih dan trotoar abu-abu.
	for col: int in range(used_rect.position.x + 1, used_rect.end.x):
		var run_start: int = -1
		for row: int in range(used_rect.position.y, used_rect.end.y + 1):
			var is_boundary: bool = false
			if row < used_rect.end.y:
				var left: int = _ground_kind(ground, Vector2i(col - 1, row))
				var right: int = _ground_kind(ground, Vector2i(col, row))
				is_boundary = (left == 2 and right == 1) or (left == 1 and right == 2)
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


func _draw() -> void:
	for idx: int in range(0, curb_segments.size() - 1, 2):
		var fragments: PackedVector2Array = _subtract_eraser_areas(curb_segments[idx], curb_segments[idx + 1])
		for fragment_idx: int in range(0, fragments.size() - 1, 2):
			_draw_curb_segment(fragments[fragment_idx], fragments[fragment_idx + 1])
	# Curb manual digambar terakhir sehingga bisa dipakai untuk mengembalikan
	# potongan tertentu setelah area penghapus dibuat.
	for idx: int in range(0, manual_segments.size() - 1, 2):
		_draw_curb_segment(manual_segments[idx], manual_segments[idx + 1])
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
	# Liang-Barsky: menghasilkan interval t pada garis yang berada di dalam area.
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


func _draw_curb_segment(start: Vector2, finish: Vector2) -> void:
	var delta: Vector2 = finish - start
	var length: float = delta.length()
	if length < 2.0:
		return
	var direction: Vector2 = delta / length
	draw_line(start + Vector2(0.0, 2.0), finish + Vector2(0.0, 2.0), SHADOW_COLOR, 6.0, false)
	var cursor: float = 0.0
	while cursor < length:
		var stone_end: float = minf(cursor + STONE_LENGTH, length)
		if stone_end - cursor >= 2.0:
			var stone_start: Vector2 = start + direction * cursor
			var stone_finish: Vector2 = start + direction * stone_end
			draw_line(stone_start, stone_finish, STONE_COLOR, 4.0, false)
			draw_line(
				stone_start + Vector2(0.0, -1.0),
				stone_finish + Vector2(0.0, -1.0),
				HIGHLIGHT_COLOR,
				1.0,
				false
			)
		cursor += MODULE_LENGTH
