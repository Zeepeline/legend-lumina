extends SceneTree
## Regresi: CityCurbs dapat dibangun dari TileMap dan tersedia di seluruh distrik kota.

const CITY_MAPS: Array[String] = [
	"res://maps/kgate.tscn",
	"res://maps/kpasar.tscn",
	"res://maps/kpermukiman.tscn",
	"res://maps/kbawah.tscn",
	"res://maps/kakademi.tscn",
]


func _init() -> void:
	for scene_path: String in CITY_MAPS:
		var packed: PackedScene = ResourceLoader.load(scene_path) as PackedScene
		if packed == null:
			_fail("Tidak dapat memuat %s" % scene_path)
			return
		var map: Node2D = packed.instantiate() as Node2D
		var curb: Node2D = map.get_node_or_null("CityCurbs") as Node2D
		if curb == null:
			map.free()
			_fail("%s belum memiliki CityCurbs" % scene_path)
			return
		curb.call("rebuild_from_ground_terrain")
		var segments: PackedVector2Array = curb.get("curb_segments") as PackedVector2Array
		if segments.size() < 2 or segments.size() % 2 != 0:
			map.free()
			_fail("%s menghasilkan data curb tidak valid" % scene_path)
			return
		var original_start: Vector2 = segments[0]
		var original_finish: Vector2 = segments[1]
		var midpoint: Vector2 = original_start.lerp(original_finish, 0.5)
		curb.set("eraser_center", midpoint)
		curb.set("eraser_size", Vector2(8.0, 8.0))
		curb.call("add_eraser_area")
		var fragments: PackedVector2Array = curb.call("_subtract_eraser_areas", original_start, original_finish) as PackedVector2Array
		if fragments.size() >= 2 and fragments[0] == original_start and fragments[1] == original_finish:
			map.free()
			_fail("%s tidak memotong curb pada area penghapus" % scene_path)
			return
		curb.set("manual_start", Vector2(16.0, 16.0))
		curb.set("manual_end", Vector2(48.0, 16.0))
		curb.call("add_manual_curb")
		var manual: PackedVector2Array = curb.get("manual_segments") as PackedVector2Array
		if manual.size() != 2:
			map.free()
			_fail("%s gagal menambah curb manual" % scene_path)
			return
		map.free()

	print_rich("[color=green]PASS: preview curb editor tersedia di 5 distrik kota.[/color]")
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
