extends SceneTree
## Bangun ulang HANYA Distrik Akademi (res://maps/kakademi.tscn) tanpa menyentuh peta lain.
## Urutan: python3 tools/academy/build_academy.py -> Godot --headless --path godot --import --quit -> skrip ini.

const TILESET_PATH: String = "res://maps/tilesets/sprout_overworld.tres"


func _init() -> void:
	var ts: TileSet = MapBuilderHelper.load_res(TILESET_PATH) as TileSet
	if ts == null:
		push_error("Tileset tidak ditemukan: %s" % TILESET_PATH)
		quit(1)
		return
	CityMapsBuilder._build_kakademi(ts, {})
	print_rich("[color=green]kakademi.tscn dibangun ulang.[/color]")
	quit(0)
