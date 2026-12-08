extends SceneTree
## Pengujian otomatis aset lumina_cliff_tileset.png (<= 16 warna) & TileSet lumina_cliffs.tres.

const CLIFF_PNG: String = "res://assets/art/ground/lumina_cliff_tileset.png"
const CLIFF_TRES: String = "res://maps/tilesets/lumina_cliffs.tres"

var _passed: int = 0
var _failed: int = 0


func _init() -> void:
	call_deferred(&"_run_tests")


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]CLIFF_TILESET FAIL: %s[/color]" % msg)


func _run_tests() -> void:
	var abs_png: String = ProjectSettings.globalize_path(CLIFF_PNG)
	var img: Image = Image.load_from_file(abs_png)
	_assert(img != null and not img.is_empty(), "lumina_cliff_tileset.png termuat")
	if img != null:
		_assert(
			img.get_width() == 192 and img.get_height() == 112,
			"ukuran atlas 192x112 px (%dx%d)" % [img.get_width(), img.get_height()]
		)
		var colors: Dictionary = {}
		var pure_black: int = 0
		var semi_alpha: int = 0
		for y: int in img.get_height():
			for x: int in img.get_width():
				var c: Color = img.get_pixel(x, y)
				if c.a8 == 0:
					continue
				if c.a8 < 255:
					semi_alpha += 1
				var packed: int = (c.r8 << 16) | (c.g8 << 8) | c.b8
				colors[packed] = true
				if packed == 0:
					pure_black += 1
		_assert(
			colors.size() >= 8 and colors.size() <= 16,
			"jumlah warna ketat <= 16 (%d warna)" % colors.size()
		)
		_assert(pure_black == 0, "0 piksel hitam pekat #000000 (%d)" % pure_black)
		_assert(semi_alpha == 0, "0 piksel semi-alpha (%d)" % semi_alpha)

	var ts: TileSet = ResourceLoader.load(CLIFF_TRES) as TileSet
	_assert(ts != null, "lumina_cliffs.tres termuat sebagai TileSet")
	if ts != null:
		_assert(ts.tile_size == Vector2i(16, 16), "tile_size 16x16")
		_assert(ts.get_physics_layers_count() >= 1, "physics layer 0 tersedia")
		_assert(ts.get_patterns_count() >= 5, "memiliki >= 5 preset TileMapPattern")
		var src: TileSetAtlasSource = ts.get_source(0) as TileSetAtlasSource
		_assert(src != null, "source atlas 0 tersedia")
		if src != null:
			_assert(src.has_tile(Vector2i(1, 3)), "tile wajah tebing (1,3) ada")
			_assert(src.has_tile(Vector2i(7, 0)), "tile tangga batu (7,0) ada")
			_assert(src.has_tile(Vector2i(10, 0)), "tile tangga kayu (10,0) ada")
			_assert(
				src.get_tile_data(Vector2i(1, 3), 0).get_collision_polygons_count(0) >= 1,
				"wajah tebing (1,3) memiliki kolisi"
			)
			_assert(
				src.get_tile_data(Vector2i(1, 4), 0).get_collision_polygons_count(0) >= 1,
				"kaki tebing (1,4) memiliki kolisi"
			)
			_assert(
				src.get_tile_data(Vector2i(1, 1), 0).get_collision_polygons_count(0) == 0,
				"isi rumput dataran atas (1,1) dapat dilalui (0 kolisi)"
			)
			_assert(
				src.get_tile_data(Vector2i(7, 0), 0).get_collision_polygons_count(0) == 0,
				"tangga batu atas (7,0) dapat dilalui (0 kolisi)"
			)
			_assert(
				src.get_tile_data(Vector2i(7, 1), 0).get_collision_polygons_count(0) == 0,
				"tangga batu bawah (7,1) dapat dilalui (0 kolisi)"
			)

		var tml: TileMapLayer = TileMapLayer.new()
		tml.tile_set = ts
		for pi: int in ts.get_patterns_count():
			tml.clear()
			var pat: TileMapPattern = ts.get_pattern(pi)
			tml.set_pattern(Vector2i(1, 1), pat)
			_assert(
				tml.get_used_cells().size() == pat.get_used_cells().size(),
				"pattern %d memasang seluruh %d sel dengan valid" % [
					pi, pat.get_used_cells().size()
				]
			)
		tml.free()

	print_rich(
		"[color=cyan]TEST_LUMINA_CLIFF_TILESET: %d lolos, %d gagal[/color]" % [_passed, _failed]
	)
	quit(1 if _failed > 0 else 0)
