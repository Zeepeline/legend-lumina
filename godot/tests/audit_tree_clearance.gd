extends SceneTree
## Audit headless khusus sightline pohon. Tidak merender viewport dan tidak membuka jendela Godot.

const REGIONS: Array[String] = [
	"village", "lake", "meadow", "forest", "deepwood", "river", "swamp", "snow", "road",
	"kgate", "kpasar", "kakademi", "kbawah", "kpermukiman",
]
const TREE_FRAMES: int = 8
const SIDE_INSET: float = 7.0
const TOP_INSET: float = 5.0
const BOTTOM_INSET: float = 9.0


func _init() -> void:
	var total_conflicts: int = 0
	for region_id: String in REGIONS:
		total_conflicts += _audit_region(region_id)
	print_rich("[b]Audit clearance pohon selesai: %d konflik visual.[/b]" % total_conflicts)
	quit(0 if total_conflicts == 0 else 2)


func _audit_region(region_id: String) -> int:
	var scene_path: String = "res://maps/%s.tscn" % region_id
	var packed: PackedScene = ResourceLoader.load(scene_path) as PackedScene
	if packed == null:
		print_rich("[color=red]%s gagal dimuat.[/color]" % scene_path)
		return 1
	var root: Node2D = packed.instantiate() as Node2D
	var terrain: TileMapLayer = root.get_node_or_null("GroundTerrain") as TileMapLayer
	var trees: Array[SproutTree] = []
	var targets: Array[Dictionary] = []
	_collect(root, Vector2.ZERO, trees, targets)
	var conflicts: int = 0
	var young_count: int = 0
	for tree: SproutTree in trees:
		if tree.young:
			young_count += 1
		var tree_pos: Vector2 = tree.position
		var texture: Texture2D = SproutTree.SHEET_MAP.get(tree.variant, SproutTree.SHEET_MAP["big"]) as Texture2D
		if tree.young and SproutTree.YOUNG_SHEET_MAP.has(tree.variant):
			texture = SproutTree.YOUNG_SHEET_MAP[tree.variant] as Texture2D
		if texture == null:
			continue
		var frame_size: Vector2 = Vector2(float(texture.get_width()) / float(TREE_FRAMES), float(texture.get_height()))
		var canopy: Rect2 = Rect2(
			tree_pos + Vector2(-frame_size.x * 0.5 + SIDE_INSET, -frame_size.y + TOP_INSET),
			Vector2(frame_size.x - SIDE_INSET * 2.0, frame_size.y - TOP_INSET - BOTTOM_INSET)
		)
		for target: Dictionary in targets:
			var target_pos: Vector2 = target["pos"] as Vector2
			# YSort: pohon hanya menutup target jika pangkal pohon berada di depannya.
			if tree_pos.y <= target_pos.y + 3.0 or not canopy.has_point(target_pos):
				continue
			conflicts += 1
			print_rich("[color=yellow]%s[/color] %s (%s) menutup %s di %s" % [
				region_id, tree.name, str(tree_pos.round()), str(target["name"]), str(target_pos.round()),
			])
		if terrain != null and _trunk_touches_road(terrain, tree_pos, region_id.begins_with("k")):
			conflicts += 1
			print_rich("[color=yellow]%s[/color] batang %s (%s) terlalu dekat koridor jalan" % [
				region_id, tree.name, str(tree_pos.round()),
			])
	root.free()
	if conflicts == 0:
		var young_pct: float = 100.0 * float(young_count) / float(maxi(1, trees.size()))
		print_rich("  [color=green]%s: aman, %d/%d pohon muda (%.1f%%)[/color]" % [region_id, young_count, trees.size(), young_pct])
	return conflicts


func _trunk_touches_road(terrain: TileMapLayer, tree_pos: Vector2, is_city: bool) -> bool:
	# Kota memakai paving hampir di seluruh permukaan; pohonnya berada dalam planter terencana,
	# sehingga klasifikasi paving bukan koridor jalan yang perlu dikosongkan.
	if is_city:
		return false
	var center: Vector2i = terrain.local_to_map(terrain.to_local(tree_pos))
	var atlas: Vector2i = terrain.get_cell_atlas_coords(center)
	return atlas.y == 0 and atlas.x >= 4 and atlas.x < 8


func _collect(
	node: Node,
	parent_pos: Vector2,
	trees: Array[SproutTree],
	targets: Array[Dictionary]
) -> void:
	var world_pos: Vector2 = parent_pos
	if node is Node2D:
		world_pos += (node as Node2D).position
	if node is SproutTree:
		trees.append(node as SproutTree)
	elif node is NpcActor or node is Portal or node is SpawnPoint:
		targets.append({"name": node.name, "pos": world_pos})
	for child: Node in node.get_children():
		_collect(child, world_pos, trees, targets)
