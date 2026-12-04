extends SceneTree
## Audit otomatis lintas 24 peta & interior: mendeteksi NPC, peti, musuh, titik spawn,
## atau portal yang terjebak di dalam kolisi bangunan/dinding (StaticBody2D).
## Jalankan: /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/audit_stuck_entities.gd

const MAP_LIST: Array[String] = [
	"res://maps/village.tscn",
	"res://maps/training_glade.tscn",
	"res://maps/forest.tscn",
	"res://maps/deepwood.tscn",
	"res://maps/river.tscn",
	"res://maps/meadow.tscn",
	"res://maps/cave.tscn",
	"res://maps/swamp.tscn",
	"res://maps/snow.tscn",
	"res://maps/lake.tscn",
	"res://maps/road.tscn",
	"res://maps/kgate.tscn",
	"res://maps/kpasar.tscn",
	"res://maps/kpermukiman.tscn",
	"res://maps/kakademi.tscn",
	"res://maps/kbawah.tscn",
	"res://maps/interiors/home.tscn",
	"res://maps/interiors/home_gallery.tscn",
	"res://maps/interiors/inn.tscn",
	"res://maps/interiors/elderhome.tscn",
	"res://maps/interiors/linahome.tscn",
	"res://maps/interiors/temple.tscn",
	"res://maps/interiors/kinn.tscn",
	"res://maps/interiors/arsip.tscn",
	"res://maps/interiors/cathedral_hall.tscn",
	"res://maps/interiors/arena.tscn",
	"res://maps/interiors/balai_dewan.tscn",
	"res://maps/interiors/garnisun_hall.tscn",
	"res://maps/interiors/clinic_kitchen.tscn",
]


func _init() -> void:
	var total_issues: int = 0
	for map_path: String in MAP_LIST:
		var ps: PackedScene = ResourceLoader.load(map_path) as PackedScene
		if ps == null:
			continue
		var map_root: Node2D = ps.instantiate() as Node2D
		if map_root == null:
			continue
		var solid_rects: Array[Dictionary] = []
		var entities: Array[Dictionary] = []
		_collect_nodes(map_root, Transform2D.IDENTITY, solid_rects, entities)

		var map_hits: Array[String] = []
		for ent: Dictionary in entities:
			var epos: Vector2 = ent["pos"] as Vector2
			var ename: String = String(ent["name"])
			var ekind: String = String(ent["kind"])
			var enode: Node = ent["node"] as Node
			# Cek kolisi fisik (StaticBody2D)
			for sr: Dictionary in solid_rects:
				var snode: Node = sr["owner"] as Node
				if snode == enode:
					continue
				var r: Rect2 = sr["rect"] as Rect2
				var inner: Rect2 = r.grow(-1.0)
				if inner.size.x <= 0.0 or inner.size.y <= 0.0:
					continue
				if inner.has_point(epos):
					var sname: String = String(sr["name"])
					if ekind == "Portal" and (ename.begins_with("Door") or ename.begins_with("To")):
						continue
					map_hits.append("  [%s] %s @ (%.0f, %.0f) TERJEBAK di %s rect=(%.0f,%.0f %.0fx%.0f)" % [
						ekind, ename, epos.x, epos.y, sname, r.position.x, r.position.y, r.size.x, r.size.y
					])
					break
			# Cek apakah NPC/Chest/Spawn berada di atas petak air tanpa jembatan
			if ekind in ["NPC", "Chest", "Spawn"]:
				var gter: TileMapLayer = map_root.get_node_or_null("GroundTerrain") as TileMapLayer
				if gter != null:
					var cell: Vector2i = Vector2i(floori(epos.x / 16.0), floori(epos.y / 16.0))
					if gter.get_cell_source_id(cell) != -1:
						var ac: Vector2i = gter.get_cell_atlas_coords(cell)
						if ac.x >= 12 and (ac.y == 0 or ac.y == 1):
							map_hits.append("  [%s] %s @ (%.0f, %.0f) TERJEBAK di PETAK AIR (%d,%d)" % [ekind, ename, epos.x, epos.y, cell.x, cell.y])
		if not map_hits.is_empty():
			print_rich("[color=yellow]== %s (%d temuan) ==[/color]" % [map_path.get_file(), map_hits.size()])
			for line: String in map_hits:
				print_rich(line)
			total_issues += map_hits.size()
		map_root.free()

	if total_issues == 0:
		print_rich("[color=green]AUDIT %d PETA BERSIH: 0 entitas terjebak dalam kolisi.[/color]" % MAP_LIST.size())
	else:
		print_rich("[color=orange]Total temuan lintas %d peta: %d[/color]" % [MAP_LIST.size(), total_issues])
	quit(0)


func _collect_nodes(node: Node, parent_xform: Transform2D, solids: Array[Dictionary], entities: Array[Dictionary]) -> void:
	var cur_xform: Transform2D = parent_xform
	if node is Node2D:
		cur_xform = parent_xform * (node as Node2D).transform

	if node is NpcActor:
		entities.append({"kind": "NPC", "name": node.name, "pos": cur_xform.origin, "node": node})
	elif node is EnemyBase:
		entities.append({"kind": "Enemy", "name": node.name, "pos": cur_xform.origin, "node": node})
	elif node.get("chest_id") != null:
		entities.append({"kind": "Chest", "name": node.name, "pos": cur_xform.origin, "node": node})
	elif node is Marker2D and node.get_parent() != null and node.get_parent().name == &"SpawnPoints":
		entities.append({"kind": "Spawn", "name": node.name, "pos": cur_xform.origin, "node": node})
	elif node is Portal:
		entities.append({"kind": "Portal", "name": node.name, "pos": cur_xform.origin, "node": node})
	elif node is StaticBody2D:
		var sb: StaticBody2D = node as StaticBody2D
		if (sb.collision_layer & 1) != 0 and node.get("chest_id") == null:
			for ch: Node in sb.get_children():
				if ch is CollisionShape2D:
					var cs: CollisionShape2D = ch as CollisionShape2D
					if cs.disabled or cs.shape == null:
						continue
					var cx: Transform2D = cur_xform * cs.transform
					if cs.shape is RectangleShape2D:
						var sz: Vector2 = (cs.shape as RectangleShape2D).size * cx.get_scale().abs()
						solids.append({
							"owner": sb,
							"name": "%s/%s" % [sb.name, cs.name],
							"rect": Rect2(cx.origin - sz * 0.5, sz),
						})
					elif cs.shape is CircleShape2D:
						var rad: float = (cs.shape as CircleShape2D).radius * maxf(absf(cx.get_scale().x), absf(cx.get_scale().y))
						solids.append({
							"owner": sb,
							"name": "%s/%s" % [sb.name, cs.name],
							"rect": Rect2(cx.origin - Vector2(rad, rad), Vector2(rad * 2.0, rad * 2.0)),
						})

	for ch: Node in node.get_children():
		_collect_nodes(ch, cur_xform, solids, entities)
