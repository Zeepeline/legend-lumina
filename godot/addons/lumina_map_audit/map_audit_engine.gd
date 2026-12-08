@tool
class_name LuminaMapAuditEngine
extends RefCounted
## Mesin audit peta & pengumpul data gizmo 2D untuk Legenda Lumina.
## Aman berjalan di Godot Editor (@tool) maupun headless SceneTree tanpa memodifikasi peta.

const SCHEDULE_DB_PATH: String = "res://core/npc_schedule_database.gd"
const LIFE_SPOT_DB_PATH: String = "res://core/npc_life_spot_database.gd"
const BRIDGES_DATA_PATH: String = "res://core/bridges_data.gd"

const TREE_CANOPY_FRAMES: int = 8
const SIDE_INSET: float = 7.0
const TOP_INSET: float = 5.0
const BOTTOM_INSET: float = 9.0

static var _db_const_cache: Dictionary = {}
static var _scene_link_cache: Dictionary = {}


static func run_audit(scene_root: Node, opts: Dictionary = {}) -> Dictionary:
	var rid: String = str(opts.get("region_id", _detect_region_id(scene_root)))
	var map_path: String = str(opts.get("map_path", _detect_map_path(scene_root, rid)))

	var out: Dictionary = {
		"region_id": rid,
		"map_path": map_path,
		"issues": [] as Array[Dictionary],
		"npc_routes": [] as Array[Dictionary],
		"life_spots": [] as Array[Dictionary],
		"door_links": [] as Array[Dictionary],
		"summary": {
			"stuck": 0,
			"tree": 0,
			"door": 0,
			"schedule": 0,
			"life_spot": 0,
			"total_issues": 0,
		},
	}
	if scene_root == null or not is_instance_valid(scene_root):
		return out

	var data: Dictionary = {
		"solids": [] as Array[Dictionary],
		"entities": [] as Array[Dictionary],
		"trees": [] as Array[Dictionary],
		"targets": [] as Array[Dictionary],
		"portals": [] as Array[Dictionary],
		"spawns": {},
		"bridge_rects": [] as Array[Rect2],
	}
	_collect_nodes(scene_root, scene_root, Transform2D.IDENTITY, data)
	_append_bridges_for_region(rid, data["bridge_rects"] as Array[Rect2])

	var terrain: TileMapLayer = scene_root.get_node_or_null(^"GroundTerrain") as TileMapLayer
	var issues: Array[Dictionary] = out["issues"] as Array[Dictionary]

	_audit_stuck_entities(terrain, data, issues)
	_audit_trees(terrain, rid, data, issues)
	_audit_doors(scene_root, map_path, data, out["door_links"] as Array[Dictionary], issues)
	_audit_npc_schedules(terrain, data, out["npc_routes"] as Array[Dictionary], issues)
	_audit_life_spots(scene_root, terrain, rid, data, out["life_spots"] as Array[Dictionary], issues)

	var summary: Dictionary = out["summary"] as Dictionary
	for iss: Dictionary in issues:
		var cat: String = str(iss.get("category", "stuck"))
		summary[cat] = int(summary.get(cat, 0)) + 1
	summary["total_issues"] = issues.size()
	return out


static func _audit_stuck_entities(
	terrain: TileMapLayer,
	data: Dictionary,
	issues: Array[Dictionary]
) -> void:
	var solids: Array[Dictionary] = data["solids"] as Array[Dictionary]
	var bridge_rects: Array[Rect2] = data["bridge_rects"] as Array[Rect2]
	var entities: Array[Dictionary] = data["entities"] as Array[Dictionary]

	for ent: Dictionary in entities:
		var epos: Vector2 = ent["pos"] as Vector2
		var ename: String = str(ent["name"])
		var ekind: String = str(ent["kind"])
		var npath: NodePath = ent["node_path"] as NodePath

		for sr: Dictionary in solids:
			if sr["owner"] == ent["node"]:
				continue
			var r: Rect2 = sr["rect"] as Rect2
			var inner: Rect2 = r.grow(-1.0)
			if inner.size.x <= 0.0 or inner.size.y <= 0.0:
				continue
			if inner.has_point(epos):
				if ekind == "Portal" and (ename.begins_with("Door") or ename.begins_with("To")):
					continue
				issues.append({
					"severity": "error",
					"category": "stuck",
					"title": "[%s] %s terjebak kolisi" % [ekind, ename],
					"detail": "Berada di dalam %s @ (%.0f, %.0f)" % [str(sr["name"]), epos.x, epos.y],
					"pos": epos,
					"node_path": npath,
					"highlight_rect": r,
				})
				break

		if ekind in ["NPC", "Chest", "Spawn"]:
			if _is_unbridged_water(terrain, epos, bridge_rects):
				issues.append({
					"severity": "error",
					"category": "stuck",
					"title": "[%s] %s di petak air" % [ekind, ename],
					"detail": "Posisi (%.0f, %.0f) berada di atas air tanpa jembatan" % [epos.x, epos.y],
					"pos": epos,
					"node_path": npath,
					"highlight_rect": Rect2(epos - Vector2(8.0, 8.0), Vector2(16.0, 16.0)),
				})


static func _audit_trees(
	terrain: TileMapLayer,
	rid: String,
	data: Dictionary,
	issues: Array[Dictionary]
) -> void:
	var trees: Array[Dictionary] = data["trees"] as Array[Dictionary]
	var targets: Array[Dictionary] = data["targets"] as Array[Dictionary]
	var is_city: bool = rid.begins_with("k")

	for tr: Dictionary in trees:
		var tpos: Vector2 = tr["pos"] as Vector2
		var tname: String = str(tr["name"])
		var tpath: NodePath = tr["node_path"] as NodePath
		var canopy: Rect2 = tr["canopy_rect"] as Rect2

		for tgt: Dictionary in targets:
			var tg_pos: Vector2 = tgt["pos"] as Vector2
			if tpos.y > tg_pos.y + 3.0 and canopy.has_point(tg_pos):
				issues.append({
					"severity": "warning",
					"category": "tree",
					"title": "Kanopi %s menutup %s" % [tname, str(tgt["name"])],
					"detail": "Pohon di (%.0f, %.0f) menutupi target di (%.0f, %.0f)" % [
						tpos.x, tpos.y, tg_pos.x, tg_pos.y
					],
					"pos": tg_pos,
					"node_path": tpath,
					"highlight_rect": canopy,
				})

		if not is_city and terrain != null:
			var cell: Vector2i = terrain.local_to_map(terrain.to_local(tpos))
			var ac: Vector2i = terrain.get_cell_atlas_coords(cell)
			if ac.y == 0 and ac.x >= 4 and ac.x < 8:
				issues.append({
					"severity": "warning",
					"category": "tree",
					"title": "Batang %s di jalan tanah" % tname,
					"detail": "Pohon berdiri di petak jalan (%d, %d)" % [cell.x, cell.y],
					"pos": tpos,
					"node_path": tpath,
					"highlight_rect": Rect2(tpos - Vector2(10.0, 8.0), Vector2(20.0, 12.0)),
				})


static func _audit_doors(
	_scene_root: Node,
	cur_map_path: String,
	data: Dictionary,
	door_links: Array[Dictionary],
	issues: Array[Dictionary]
) -> void:
	var portals: Array[Dictionary] = data["portals"] as Array[Dictionary]
	var spawns: Dictionary = data["spawns"] as Dictionary
	var solids: Array[Dictionary] = data["solids"] as Array[Dictionary]

	for p_info: Dictionary in portals:
		var pname: String = str(p_info["name"])
		var ppos: Vector2 = p_info["pos"] as Vector2
		var prect: Rect2 = p_info["rect"] as Rect2
		var tmap: String = str(p_info["target_map"])
		var tspid: StringName = p_info["target_spawn_id"] as StringName
		var npath: NodePath = p_info["node_path"] as NodePath

		if tmap.is_empty():
			issues.append({
				"severity": "error",
				"category": "door",
				"title": "Portal %s tanpa target_map" % pname,
				"detail": "Isi properti target_map pada Portal di (%.0f, %.0f)" % [ppos.x, ppos.y],
				"pos": ppos,
				"node_path": npath,
				"highlight_rect": prect,
			})
			door_links.append({
				"name": pname,
				"portal_pos": ppos,
				"portal_rect": prect,
				"return_pos": Vector2.ZERO,
				"has_return": false,
				"target_label": "(kosong)",
				"ok": false,
			})
			continue

		var is_interior_door: bool = tmap.contains("/interiors/") or tmap.ends_with("/cave.tscn")
		var door_ok: bool = true
		var ret_spawn_id: StringName = &""
		var ret_pos: Vector2 = Vector2.ZERO
		var has_return: bool = false

		var target_meta: Dictionary = _inspect_target_scene(tmap)
		if not bool(target_meta.get("valid", false)):
			door_ok = false
			issues.append({
				"severity": "error",
				"category": "door",
				"title": "Target %s hilang: %s" % [pname, tmap.get_file()],
				"detail": "Scene tujuan tidak ditemukan: %s" % tmap,
				"pos": ppos,
				"node_path": npath,
				"highlight_rect": prect,
			})
		else:
			var t_spawns: Dictionary = target_meta["spawns"] as Dictionary
			if not t_spawns.has(tspid):
				door_ok = false
				issues.append({
					"severity": "error",
					"category": "door",
					"title": "%s: spawn '%s' tidak ada" % [pname, str(tspid)],
					"detail": "%s tidak memiliki SpawnPoint '%s'" % [tmap.get_file(), str(tspid)],
					"pos": ppos,
					"node_path": npath,
					"highlight_rect": prect,
				})
			if not cur_map_path.is_empty():
				for tp_v: Variant in target_meta["portals"] as Array:
					var tp: Dictionary = tp_v as Dictionary
					if str(tp["target_map"]) == cur_map_path:
						ret_spawn_id = tp["target_spawn_id"] as StringName
						break
				if is_interior_door and String(ret_spawn_id).is_empty():
					door_ok = false
					issues.append({
						"severity": "warning",
						"category": "door",
						"title": "%s tanpa portal kembali" % tmap.get_file(),
						"detail": "Interior %s tidak punya portal balik ke %s" % [
							tmap.get_file(), cur_map_path.get_file()
						],
						"pos": ppos,
						"node_path": npath,
						"highlight_rect": prect,
					})

		if not String(ret_spawn_id).is_empty():
			if not spawns.has(ret_spawn_id):
				door_ok = false
				issues.append({
					"severity": "error",
					"category": "door",
					"title": "Spawn kembali '%s' hilang" % str(ret_spawn_id),
					"detail": "Portal %s menunjuk balik ke SpawnPoint yang tidak ada" % pname,
					"pos": ppos,
					"node_path": npath,
					"highlight_rect": prect,
				})
			else:
				has_return = true
				ret_pos = spawns[ret_spawn_id] as Vector2
				var foot_ret: Rect2 = Rect2(ret_pos.x - 6.0, ret_pos.y - 6.0, 12.0, 6.0)
				for sr: Dictionary in solids:
					if (sr["rect"] as Rect2).intersects(foot_ret):
						door_ok = false
						issues.append({
							"severity": "error",
							"category": "door",
							"title": "Spawn '%s' terjebak kolisi" % str(ret_spawn_id),
							"detail": "Bertabrakan dengan %s" % str(sr["name"]),
							"pos": ret_pos,
							"node_path": npath,
							"highlight_rect": sr["rect"] as Rect2,
						})
						break
				if prect.intersects(foot_ret):
					door_ok = false
					issues.append({
						"severity": "error",
						"category": "door",
						"title": "Loop pintu: %s & '%s'" % [pname, str(ret_spawn_id)],
						"detail": "Titik kembali tumpang-tindih dengan area portal",
						"pos": ret_pos,
						"node_path": npath,
						"highlight_rect": prect,
					})
				if is_interior_door:
					var dx: float = absf(ret_pos.x - ppos.x)
					var dy: float = ret_pos.y - ppos.y
					if dx > 12.0:
						door_ok = false
						issues.append({
							"severity": "warning",
							"category": "door",
							"title": "Spawn '%s' meleset X (dx=%.0f)" % [str(ret_spawn_id), dx],
							"detail": "Pintu x=%.0f, spawn x=%.0f" % [ppos.x, ret_pos.x],
							"pos": ret_pos,
							"node_path": npath,
							"highlight_rect": prect,
						})
					if dy < 8.0 or dy > 52.0:
						door_ok = false
						issues.append({
							"severity": "warning",
							"category": "door",
							"title": "Spawn '%s' jarak Y tak wajar" % str(ret_spawn_id),
							"detail": "dy=%.0f px dari pintu %s" % [dy, pname],
							"pos": ret_pos,
							"node_path": npath,
							"highlight_rect": prect,
						})

		if is_interior_door and not _is_door_reachable(ppos, prect, solids):
			door_ok = false
			issues.append({
				"severity": "error",
				"category": "door",
				"title": "Pintu %s terhalang kolisi" % pname,
				"detail": "Pemain tidak bisa menjangkau trigger pintu",
				"pos": ppos,
				"node_path": npath,
				"highlight_rect": prect,
			})

		door_links.append({
			"name": pname,
			"portal_pos": ppos,
			"portal_rect": prect,
			"return_pos": ret_pos,
			"has_return": has_return,
			"target_label": tmap.get_file(),
			"ok": door_ok,
		})


static func _audit_npc_schedules(
	terrain: TileMapLayer,
	data: Dictionary,
	npc_routes: Array[Dictionary],
	issues: Array[Dictionary]
) -> void:
	var sched_var: Variant = _get_db_const(SCHEDULE_DB_PATH, "SCHEDULES")
	if not (sched_var is Dictionary):
		return
	var schedules: Dictionary = sched_var as Dictionary
	var solids: Array[Dictionary] = data["solids"] as Array[Dictionary]
	var bridge_rects: Array[Rect2] = data["bridge_rects"] as Array[Rect2]

	for ent: Dictionary in data["entities"] as Array[Dictionary]:
		if str(ent["kind"]) != "NPC":
			continue
		var npc_name: String = str(ent["name"])
		if not schedules.has(npc_name):
			continue
		var npath: NodePath = ent["node_path"] as NodePath
		var slots_arr: Array = schedules[npc_name] as Array
		var pts: Array[Vector2] = []
		var labels: Array[String] = []
		var bad_indices: Array[int] = []

		for raw_v: Variant in slots_arr:
			if not (raw_v is Dictionary):
				continue
			var slot: Dictionary = raw_v as Dictionary
			var pose: String = str(slot.get("pose", "idle"))
			var act: String = str(slot.get("activity", pose))
			var slot_pts: Array[Vector2] = []
			if slot.has("pos"):
				slot_pts.append(slot["pos"] as Vector2)
			for wp_v: Variant in slot.get("waypoints", []) as Array:
				slot_pts.append(wp_v as Vector2)

			for sp: Vector2 in slot_pts:
				var pt_idx: int = pts.size()
				pts.append(sp)
				labels.append(act)
				if pose == "sit":
					continue
				var hit_name: String = _find_body_collision_at(sp, solids)
				var in_water: bool = _is_unbridged_water(terrain, sp, bridge_rects)
				if not hit_name.is_empty() or in_water:
					bad_indices.append(pt_idx)
					var reason: String = (
						"di petak air" if in_water else ("menabrak " + hit_name)
					)
					issues.append({
						"severity": "error",
						"category": "schedule",
						"title": "Jadwal %s bentrok" % npc_name,
						"detail": "%s @ (%.0f, %.0f) %s" % [act, sp.x, sp.y, reason],
						"pos": sp,
						"node_path": npath,
						"highlight_rect": Rect2(sp - Vector2(6.0, 6.0), Vector2(12.0, 6.0)),
					})

		npc_routes.append({
			"npc_name": npc_name,
			"points": pts,
			"labels": labels,
			"bad_indices": bad_indices,
		})


static func _audit_life_spots(
	scene_root: Node,
	terrain: TileMapLayer,
	rid: String,
	data: Dictionary,
	life_spots: Array[Dictionary],
	issues: Array[Dictionary]
) -> void:
	var spots_map_var: Variant = _get_db_const(LIFE_SPOT_DB_PATH, "SPOTS")
	if not (spots_map_var is Dictionary):
		return
	var spots_map: Dictionary = spots_map_var as Dictionary
	if not spots_map.has(rid):
		return

	var solids: Array[Dictionary] = data["solids"] as Array[Dictionary]
	var bridge_rects: Array[Rect2] = data["bridge_rects"] as Array[Rect2]

	for raw_v: Variant in spots_map[rid] as Array:
		if not (raw_v is Dictionary):
			continue
		var spot: Dictionary = raw_v as Dictionary
		var sid: String = str(spot.get("id", ""))
		var skind: String = str(spot.get("kind", ""))
		var slabel: String = str(spot.get("label", sid))
		var pts: Array[Vector2] = []
		var seat_pts: Array[Vector2] = []
		var bad_pts: Array[Vector2] = []

		for key: String in ["slots", "approach", "points"]:
			for pv: Variant in spot.get(key, []) as Array:
				pts.append(pv as Vector2)
		if spot.has("door"):
			pts.append(spot["door"] as Vector2)
		for sv: Variant in spot.get("seats", []) as Array:
			seat_pts.append(sv as Vector2)

		for p: Vector2 in pts:
			var hit_name: String = _find_body_collision_at(p, solids)
			var in_water: bool = _is_unbridged_water(terrain, p, bridge_rects)
			if not hit_name.is_empty() or in_water:
				bad_pts.append(p)
				var reason: String = (
					"di petak air" if in_water else ("menabrak " + hit_name)
				)
				issues.append({
					"severity": "error",
					"category": "life_spot",
					"title": "Spot '%s' bentrok" % sid,
					"detail": "Titik (%.0f, %.0f) %s" % [p.x, p.y, reason],
					"pos": p,
					"node_path": NodePath(""),
					"highlight_rect": Rect2(p - Vector2(6.0, 6.0), Vector2(12.0, 6.0)),
				})

		if spot.has("seat_node"):
			var seat_path: String = str(spot["seat_node"])
			var seat_node: Node = scene_root.get_node_or_null(NodePath(seat_path))
			if seat_node == null:
				var fpos: Vector2 = seat_pts[0] if not seat_pts.is_empty() else Vector2.ZERO
				issues.append({
					"severity": "error",
					"category": "life_spot",
					"title": "Spot '%s': SeatInteractable hilang" % sid,
					"detail": "Node '%s' tidak ditemukan di peta" % seat_path,
					"pos": fpos,
					"node_path": NodePath(""),
					"highlight_rect": Rect2(fpos - Vector2(8.0, 8.0), Vector2(16.0, 16.0)),
				})

		life_spots.append({
			"id": sid,
			"kind": skind,
			"label": slabel,
			"points": pts,
			"seat_points": seat_pts,
			"bad_points": bad_pts,
		})


static func _collect_nodes(
	root_node: Node,
	node: Node,
	parent_xform: Transform2D,
	data: Dictionary
) -> void:
	var cur_xform: Transform2D = parent_xform
	if node is Node2D:
		cur_xform = parent_xform * (node as Node2D).transform
	var pos: Vector2 = cur_xform.origin
	var npath: NodePath = root_node.get_path_to(node) if node != root_node else NodePath(".")

	var is_npc: bool = _node_has_script_suffix(node, ["npc.gd"])
	var is_enemy: bool = _node_has_script_suffix(node, ["enemy_base.gd"])
	var is_portal: bool = _node_has_script_suffix(node, ["portal.gd"])
	var is_spawn: bool = _node_has_script_suffix(node, ["spawn_point.gd"]) or (
		node is Marker2D and node.get_parent() != null and node.get_parent().name == &"SpawnPoints"
	)
	var is_tree: bool = _node_has_script_suffix(node, ["sprout_tree.gd"])
	var has_chest: bool = node.get("chest_id") != null

	var entities: Array[Dictionary] = data["entities"] as Array[Dictionary]
	var targets: Array[Dictionary] = data["targets"] as Array[Dictionary]

	if is_npc:
		entities.append({"kind": "NPC", "name": node.name, "pos": pos, "node": node, "node_path": npath})
		targets.append({"name": node.name, "pos": pos})
	elif is_enemy:
		entities.append({"kind": "Enemy", "name": node.name, "pos": pos, "node": node, "node_path": npath})
	elif has_chest:
		entities.append({"kind": "Chest", "name": node.name, "pos": pos, "node": node, "node_path": npath})
	elif is_spawn:
		entities.append({"kind": "Spawn", "name": node.name, "pos": pos, "node": node, "node_path": npath})
		targets.append({"name": node.name, "pos": pos})
		var spid: Variant = node.get(&"spawn_id")
		if spid != null:
			(data["spawns"] as Dictionary)[StringName(spid)] = pos
	elif is_portal:
		var prect: Rect2 = _area_rect(node as Area2D, cur_xform) if node is Area2D else Rect2(
			pos - Vector2(12.0, 6.0), Vector2(24.0, 12.0)
		)
		entities.append({"kind": "Portal", "name": node.name, "pos": pos, "node": node, "node_path": npath})
		targets.append({"name": node.name, "pos": pos})
		(data["portals"] as Array[Dictionary]).append({
			"name": node.name,
			"pos": pos,
			"rect": prect,
			"target_map": str(node.get(&"target_map")),
			"target_spawn_id": StringName(node.get(&"target_spawn_id")),
			"node_path": npath,
		})
	elif is_tree:
		(data["trees"] as Array[Dictionary]).append({
			"name": node.name,
			"pos": pos,
			"node_path": npath,
			"canopy_rect": _tree_canopy_rect(node, pos),
		})
	elif node is Sprite2D and node.name.begins_with("Bridge"):
		var bspr: Sprite2D = node as Sprite2D
		var bsz: Vector2 = Vector2(80.0, 80.0)
		if bspr.texture != null:
			bsz = bspr.texture.get_size() * cur_xform.get_scale().abs()
		var tl: Vector2 = pos - (bsz * 0.5 if bspr.centered else Vector2.ZERO)
		(data["bridge_rects"] as Array[Rect2]).append(Rect2(tl, bsz).grow(4.0))

	if node is StaticBody2D and not has_chest:
		var sb: StaticBody2D = node as StaticBody2D
		if (sb.collision_layer & 1) != 0:
			var solids: Array[Dictionary] = data["solids"] as Array[Dictionary]
			for ch: Node in sb.get_children():
				if not (ch is CollisionShape2D):
					continue
				var cs: CollisionShape2D = ch as CollisionShape2D
				if cs.disabled or cs.shape == null:
					continue
				var cx: Transform2D = cur_xform * cs.transform
				var rect: Rect2 = _shape_rect(cs.shape, cx)
				if rect.size.x > 0.0 and rect.size.y > 0.0:
					solids.append({
						"owner": sb,
						"name": "%s/%s" % [sb.name, cs.name],
						"rect": rect,
					})

	for ch2: Node in node.get_children():
		_collect_nodes(root_node, ch2, cur_xform, data)


static func _shape_rect(shape: Shape2D, cx: Transform2D) -> Rect2:
	var sc: Vector2 = cx.get_scale().abs()
	if shape is RectangleShape2D:
		var sz: Vector2 = (shape as RectangleShape2D).size * sc
		return Rect2(cx.origin - sz * 0.5, sz)
	if shape is CircleShape2D:
		var r: float = (shape as CircleShape2D).radius * maxf(sc.x, sc.y)
		return Rect2(cx.origin - Vector2(r, r), Vector2(r * 2.0, r * 2.0))
	if shape is CapsuleShape2D:
		var cap: CapsuleShape2D = shape as CapsuleShape2D
		var sz_c: Vector2 = Vector2(cap.radius * 2.0, cap.height) * sc
		return Rect2(cx.origin - sz_c * 0.5, sz_c)
	return Rect2()


static func _area_rect(area: Area2D, area_xform: Transform2D) -> Rect2:
	for ch: Node in area.get_children():
		if ch is CollisionShape2D:
			var cs: CollisionShape2D = ch as CollisionShape2D
			if cs.shape != null and not cs.disabled:
				var r: Rect2 = _shape_rect(cs.shape, area_xform * cs.transform)
				if r.size.x > 0.0:
					return r
	return Rect2(area_xform.origin - Vector2(12.0, 6.0), Vector2(24.0, 12.0))


static func _tree_canopy_rect(tree_node: Node, tree_pos: Vector2) -> Rect2:
	var frame_sz: Vector2 = Vector2(64.0, 96.0)
	var spr: Sprite2D = tree_node.get_node_or_null(^"Sprite2D") as Sprite2D
	if spr != null and spr.texture != null:
		var hf: int = maxi(1, spr.hframes)
		frame_sz = Vector2(float(spr.texture.get_width()) / float(hf), float(spr.texture.get_height()))
	elif bool(tree_node.get(&"young")):
		frame_sz = Vector2(48.0, 72.0)
	return Rect2(
		tree_pos + Vector2(-frame_sz.x * 0.5 + SIDE_INSET, -frame_sz.y + TOP_INSET),
		Vector2(frame_sz.x - SIDE_INSET * 2.0, frame_sz.y - TOP_INSET - BOTTOM_INSET)
	)


static func _find_body_collision_at(pt: Vector2, solids: Array[Dictionary]) -> String:
	var body_rect: Rect2 = Rect2(pt + Vector2(-5.5, -5.5), Vector2(11.0, 5.0))
	for sr: Dictionary in solids:
		var r: Rect2 = sr["rect"] as Rect2
		if r.intersects(body_rect):
			return str(sr["name"])
	return ""


static func _is_unbridged_water(
	terrain: TileMapLayer,
	pos: Vector2,
	bridge_rects: Array[Rect2]
) -> bool:
	if terrain == null:
		return false
	for br: Rect2 in bridge_rects:
		if br.has_point(pos):
			return false
	var cell: Vector2i = terrain.local_to_map(terrain.to_local(pos))
	if terrain.get_cell_source_id(cell) == -1:
		return false
	var ac: Vector2i = terrain.get_cell_atlas_coords(cell)
	return ac.x >= 12 and (ac.y == 0 or ac.y == 1)


static func _is_door_reachable(
	ppos: Vector2,
	prect: Rect2,
	solids: Array[Dictionary]
) -> bool:
	for ty: int in range(int(prect.position.y), int(prect.end.y) + 12, 2):
		var foot_try: Rect2 = Rect2(ppos.x - 6.0, float(ty) - 6.0, 12.0, 6.0)
		if not prect.intersects(foot_try):
			continue
		var blocked: bool = false
		for sr: Dictionary in solids:
			if (sr["rect"] as Rect2).intersects(foot_try):
				blocked = true
				break
		if not blocked:
			return true
	return false


static func _inspect_target_scene(tmap_path: String) -> Dictionary:
	if not ResourceLoader.exists(tmap_path):
		return {"valid": false}
	var mtime: int = int(FileAccess.get_modified_time(tmap_path))
	var key: String = "%s::%d" % [tmap_path, mtime]
	if _scene_link_cache.has(key):
		return _scene_link_cache[key] as Dictionary

	var ps: PackedScene = ResourceLoader.load(tmap_path) as PackedScene
	if ps == null:
		return {"valid": false}
	var inst: Node2D = ps.instantiate() as Node2D
	if inst == null:
		return {"valid": false}

	var tdata: Dictionary = {
		"solids": [] as Array[Dictionary],
		"entities": [] as Array[Dictionary],
		"trees": [] as Array[Dictionary],
		"targets": [] as Array[Dictionary],
		"portals": [] as Array[Dictionary],
		"spawns": {},
		"bridge_rects": [] as Array[Rect2],
	}
	_collect_nodes(inst, inst, Transform2D.IDENTITY, tdata)
	inst.free()

	var cached: Dictionary = {
		"valid": true,
		"spawns": tdata["spawns"],
		"portals": tdata["portals"],
	}
	_scene_link_cache[key] = cached
	return cached


static func _append_bridges_for_region(rid: String, bridge_rects: Array[Rect2]) -> void:
	var br_var: Variant = _get_db_const(BRIDGES_DATA_PATH, "LIST")
	var rid_sn: StringName = StringName(rid)
	if br_var is Dictionary and (br_var as Dictionary).has(rid_sn):
		for bv: Variant in (br_var as Dictionary)[rid_sn] as Array:
			var bi: Rect2i = bv as Rect2i
			bridge_rects.append(Rect2(Vector2(bi.position), Vector2(bi.size)).grow(4.0))


static func _get_db_const(path: String, const_name: String) -> Variant:
	var key: String = "%s::%s" % [path, const_name]
	if _db_const_cache.has(key):
		return _db_const_cache[key]
	var scr: Script = ResourceLoader.load(path) as Script
	if scr == null:
		return null
	var cmap: Dictionary = scr.get_script_constant_map()
	var val: Variant = cmap.get(const_name, null)
	_db_const_cache[key] = val
	return val


static func _node_has_script_suffix(node: Node, suffixes: PackedStringArray) -> bool:
	var scr: Script = node.get_script() as Script
	while scr != null:
		var rpath: String = scr.resource_path
		for sfx: String in suffixes:
			if rpath.ends_with(sfx):
				return true
		scr = scr.get_base_script()
	return false


static func _detect_region_id(scene_root: Node) -> String:
	if scene_root == null:
		return ""
	if not scene_root.scene_file_path.is_empty():
		return scene_root.scene_file_path.get_file().get_basename().to_lower()
	return str(scene_root.name).to_lower()


static func _detect_map_path(scene_root: Node, rid: String) -> String:
	if scene_root != null and not scene_root.scene_file_path.is_empty():
		return scene_root.scene_file_path
	if not rid.is_empty():
		var p_out: String = "res://maps/%s.tscn" % rid
		if ResourceLoader.exists(p_out):
			return p_out
		var p_int: String = "res://maps/interiors/%s.tscn" % rid
		if ResourceLoader.exists(p_int):
			return p_int
	return ""
