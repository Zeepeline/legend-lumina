extends SceneTree
## Jalankan sesudah perubahan tanah/layout: membangun data atlas tanpa actor _ready atau jendela.

const CACHE: Script = preload("res://ui/map_terrain_cache.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	SaveService.ref.auto_save_suppressed = true
	var records: Dictionary = {}
	var world: BenuaWorld = BenuaWorld.new()
	var terrain: ContinentTerrain = ContinentTerrain.new()
	terrain._build_joins()
	terrain._read_links()
	world._continent_terrain = terrain
	for key: Variant in WorldLayout.REGIONS:
		var rid: StringName = key as StringName
		var path: String = WorldLayout.path_from_id(rid)
		var packed: PackedScene = ResourceLoader.load(path) as PackedScene
		if packed == null:
			push_error("Pratinjau peta tidak dapat dibangun: " + path)
			quit(1)
			return
		var chunk: Node2D = packed.instantiate() as Node2D
		var rect: Rect2i = WorldLayout.get_rect(rid)
		chunk.position = Vector2(rect.position)
		chunk.set_meta("region_id", String(rid))
		world._enforce_ground_z_order(chunk)
		world._clear_continent_bridge_collision(chunk)
		world._paint_road_links(chunk, rid)
		var image: Image = MinimapHud.build_terrain_image(chunk, rect, rid, CACHE.PREVIEW_SIZE)
		var spawns: Dictionary = {}
		var points: Node = chunk.get_node_or_null("SpawnPoints")
		if points != null:
			for child: Node in points.get_children():
				if child is Marker2D:
					var position: Vector2 = (child as Marker2D).position
					spawns[String(child.get("spawn_id"))] = [position.x, position.y]
		records[String(rid)] = {"width": image.get_width(), "height": image.get_height(),
			"rgba_deflate": Marshalls.raw_to_base64(image.get_data().compress(FileAccess.COMPRESSION_DEFLATE)),
			"scene_sha256": FileAccess.get_sha256(path), "spawns": spawns}
		chunk.free()
		print_rich("Pratinjau tanah aktual: %s" % rid)
	world._continent_terrain = null
	terrain.free()
	world.free()
	var file: FileAccess = FileAccess.open(CACHE.DATA_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Tidak dapat menyimpan data pratinjau peta.")
		quit(1)
		return
	file.store_string(JSON.stringify({"version": 1, "regions": records}, "\t") + "\n")
	file.close()
	print_rich("Pratinjau %d wilayah disimpan; tanpa instansiasi gameplay di tree." % records.size())
	quit()
