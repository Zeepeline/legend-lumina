extends SceneTree
## Bangun ulang interior kota (kinn, arsip, cathedral_hall, arena) serta kpermukiman.tscn yang terhubung ke Katedral.

const TILESET_PATH: String = "res://maps/tilesets/sprout_overworld.tres"


func _init() -> void:
	var ts: TileSet = MapBuilderHelper.load_res(TILESET_PATH) as TileSet
	if ts == null:
		push_error("Tileset tidak ditemukan: %s" % TILESET_PATH)
		quit(1)
		return
	var buildings: Dictionary = {}
	var dir: DirAccess = DirAccess.open("res://maps/buildings")
	if dir != null:
		dir.list_dir_begin()
		var fn: String = dir.get_next()
		while not fn.is_empty():
			if not dir.current_is_dir() and fn.ends_with(".tscn"):
				var bid: String = fn.get_basename()
				buildings[bid] = MapBuilderHelper.load_res("res://maps/buildings/" + fn) as PackedScene
			fn = dir.get_next()
		dir.list_dir_end()
	CityMapsBuilder._build_arsip(ts)
	CityMapsBuilder._build_cathedral_hall(ts)
	print_rich("[color=green]arsip dan cathedral_hall selesai dibangun.[/color]")
	quit(0)
