extends SceneTree
## Tur Kamera Story & UX otomatis: mendukung mode progresi cerita (`TOUR_MAP=story`),
## simulasi malam (`TOUR_NIGHT=1`), titik bos/quest, dan `risk_flags` di tour_manifest.json.
## Jalankan: TOUR_MAP=story /Applications/Godot.app/Contents/MacOS/Godot --path godot --rendering-driver opengl3 --script res://tests/tour_env_ux.gd

const VIEWPORT_SIZE: Vector2 = Vector2(480.0, 270.0)

const STORY_FLOW: Array[Dictionary] = [
	{"id": "river", "context": "Prolog StoryManager: Terdampar di Tepi Sungai & Mata Air Refleksi"},
	{"id": "home", "context": "Awal Desa: Rumah Pemain"},
	{"id": "village", "context": "Desa Lumina: Hub Awal & NPC Warga"},
	{"id": "elderhome", "context": "Rumah Tetua Bram: Arahan Misi Utama"},
	{"id": "forest", "context": "Quest Utama (q_forest_bandits): Hutan Lumina"},
	{"id": "cave", "context": "Quest Utama (q_stone_cave): Gua Batu"},
	{"id": "swamp", "context": "Quest Utama (q_swamp_shadow): Rawa Senja"},
	{"id": "snow", "context": "Quest Utama (q_frozen_peak): Puncak Beku"},
	{"id": "kgate", "context": "Quest Utama (q_city_lumina): Gerbang Kota Lumina"},
	{"id": "kpasar", "context": "Quest Utama (q_city_lumina): Distrik Pasar Kota"},
]

const INTERIOR_PATHS: Dictionary = {
	"home": "res://maps/interiors/home.tscn",
	"inn": "res://maps/interiors/inn.tscn",
	"elderhome": "res://maps/interiors/elderhome.tscn",
	"linahome": "res://maps/interiors/linahome.tscn",
	"temple": "res://maps/interiors/temple.tscn",
	"kinn": "res://maps/interiors/kinn.tscn",
	"arsip": "res://maps/interiors/arsip.tscn",
	"cathedral_hall": "res://maps/interiors/cathedral_hall.tscn",
	"arena": "res://maps/interiors/arena.tscn",
}

var _targets: Array[Dictionary] = []
var _target_idx: int = 0
var _points: Array[Dictionary] = []
var _point_idx: int = 0
var _current_map: Node2D = null
var _camera: Camera2D = null
var _night_mod: CanvasModulate = null
var _wait_frames: int = 0
var _manifest: Array[Dictionary] = []
var _out_dir: String = "/tmp/gt/tour"
var _is_headless: bool = false
var _night_mode: bool = false


func _initialize() -> void:
	_is_headless = DisplayServer.get_name() == "headless"
	_night_mode = OS.get_environment("TOUR_NIGHT") == "1"
	var env_out: String = OS.get_environment("TOUR_OUT")
	if not env_out.is_empty():
		_out_dir = env_out
	DirAccess.make_dir_recursive_absolute(_out_dir)

	var env_map: String = OS.get_environment("TOUR_MAP")
	if env_map.is_empty():
		env_map = "story"

	if env_map == "story":
		for step: Dictionary in STORY_FLOW:
			_append_target(str(step["id"]), str(step["context"]))
	elif env_map == "all":
		for k: Variant in WorldLayout.REGIONS.keys():
			_append_target(str(k), _infer_quest_context(str(k)))
		for marker: Dictionary in WorldLayout.SPECIAL_MARKERS:
			_append_target(str(marker["id"]), _infer_quest_context(str(marker["id"])))
		for ik: Variant in INTERIOR_PATHS.keys():
			_append_target(str(ik), "Interior")
	else:
		for raw_id: String in env_map.split(",", false):
			var mid: String = raw_id.strip_edges()
			_append_target(mid, _infer_quest_context(mid))

	_camera = Camera2D.new()
	_camera.enabled = true
	root.add_child(_camera)
	if _night_mode:
		if GameStateStore.ref != null:
			GameStateStore.ref.world_hour = 22.0
		_night_mod = DayNightController.new()
		root.add_child(_night_mod)


func _append_target(mid: String, context_label: String) -> void:
	var rkey: StringName = StringName(mid)
	if WorldLayout.REGIONS.has(rkey):
		var reg: Dictionary = WorldLayout.REGIONS[rkey]
		var rrect: Rect2i = reg["rect"]
		_targets.append({
			"id": mid,
			"name": str(reg["name"]),
			"path": str(reg["path"]),
			"size": Vector2(rrect.size),
			"default_spawn": reg.get("spawn_default", Vector2.ZERO) as Vector2,
			"context": context_label,
		})
	else:
		var path: String = str(INTERIOR_PATHS.get(mid, ""))
		var map_name: String = mid
		for marker: Dictionary in WorldLayout.SPECIAL_MARKERS:
			if marker["id"] == rkey:
				path = str(marker["path"])
				map_name = str(marker["name"])
		if path.is_empty():
			return
		_targets.append({
			"id": mid,
			"name": map_name,
			"path": path,
			"size": Vector2.ZERO,
			"default_spawn": Vector2.ZERO,
			"context": context_label,
		})


func _infer_quest_context(mid: String) -> String:
	for step: Dictionary in STORY_FLOW:
		if str(step["id"]) == mid:
			return str(step["context"])
	for q: Dictionary in QuestDatabase.QUESTS:
		for k: Variant in (q.get("keys", []) as Array):
			if str(k).contains(mid):
				return "Quest: %s" % str(q.get("id", ""))
	return "Eksplorasi Bebas"


func _process(_delta: float) -> bool:
	if _wait_frames > 0:
		_wait_frames -= 1
		return false

	if _current_map == null:
		if _target_idx >= _targets.size():
			_write_manifest()
			return true
		_load_next_map()
		return false

	if _point_idx >= _points.size():
		_current_map.queue_free()
		_current_map = null
		_target_idx += 1
		_wait_frames = 2
		return false

	var pt: Dictionary = _points[_point_idx]
	var t: Dictionary = _targets[_target_idx]
	var map_size: Vector2 = t["size"] as Vector2
	var raw_pos: Vector2 = pt["pos"] as Vector2
	var cam_pos: Vector2 = _clamp_cam_pos(raw_pos, map_size)
	_camera.global_position = cam_pos
	_camera.reset_smoothing()

	if _wait_frames == 0 and not bool(pt.get("positioned", false)):
		pt["positioned"] = true
		_wait_frames = 3
		return false

	var map_id: String = str(t["id"])
	var label: String = str(pt["label"])
	var suffix: String = "_night" if _night_mode else ""
	var shot_name: String = "tour_%s_%02d_%s%s.png" % [map_id, _point_idx, label, suffix]
	var shot_path: String = _out_dir.path_join(shot_name)
	if not _is_headless:
		_camera.force_update_scroll()
		RenderingServer.force_draw(false)
		var tex: ViewportTexture = root.get_viewport().get_texture()
		if tex != null:
			var img: Image = tex.get_image()
			if img != null:
				img.save_png(shot_path)

	var scan: Dictionary = _scan_frame(_current_map, cam_pos, map_size, raw_pos)
	_manifest.append({
		"map_id": map_id,
		"map_name": str(t["name"]),
		"story_context": str(t["context"]),
		"time_of_day": "night" if _night_mode else "day",
		"point_type": str(pt["type"]),
		"label": label,
		"camera_center": [cam_pos.x, cam_pos.y],
		"screenshot": "" if _is_headless else shot_path,
		"visible_elements": scan["elements"],
		"risk_flags": scan["risk_flags"],
	})

	_point_idx += 1
	return false


func _load_next_map() -> void:
	var t: Dictionary = _targets[_target_idx]
	var packed: PackedScene = ResourceLoader.load(str(t["path"])) as PackedScene
	if packed == null:
		_target_idx += 1
		return
	_current_map = packed.instantiate() as Node2D
	root.add_child(_current_map)
	if _night_mode and _night_mod is DayNightController:
		if GameStateStore.ref != null:
			GameStateStore.ref.world_hour = 22.0
		(_night_mod as DayNightController).call(&"_apply_tint", 22.0, false)
		(_night_mod as DayNightController).call_deferred(&"_scan_street_lamps")
		if EventsBus.ref != null:
			EventsBus.ref.time_of_day_changed.emit(22.0)
	_points.clear()
	_point_idx = 0

	_gather_tour_points(_current_map, Vector2.ZERO)
	var def_spawn: Vector2 = t["default_spawn"] as Vector2
	if def_spawn != Vector2.ZERO and not _points.has({"type": "spawn", "label": "default", "pos": def_spawn}):
		_points.push_front({"type": "spawn", "label": "layout_default", "pos": def_spawn})
	_wait_frames = 4


func _gather_tour_points(node: Node, parent_pos: Vector2) -> void:
	var cur_pos: Vector2 = parent_pos
	if node is Node2D:
		cur_pos = parent_pos + (node as Node2D).position

	if node is SpawnPoint:
		var sp: SpawnPoint = node as SpawnPoint
		if sp.spawn_id == &"default" or sp.spawn_id == &"from_home":
			_points.append({"type": "spawn", "label": str(sp.spawn_id), "pos": cur_pos})
	elif node is NpcActor:
		_points.append({"type": "npc", "label": str(node.name).to_lower(), "pos": cur_pos})
	elif node is EnemyBase:
		var en: EnemyBase = node as EnemyBase
		if en.data != null and en.data.is_boss:
			_points.append({"type": "boss", "label": str(node.name).to_lower(), "pos": cur_pos})

	for child: Node in node.get_children():
		_gather_tour_points(child, cur_pos)


func _clamp_cam_pos(pos: Vector2, map_size: Vector2) -> Vector2:
	if map_size == Vector2.ZERO:
		return pos
	var half: Vector2 = VIEWPORT_SIZE * 0.5
	return Vector2(
		clampf(pos.x, half.x, maxf(half.x, map_size.x - half.x)),
		clampf(pos.y, half.y, maxf(half.y, map_size.y - half.y))
	)


func _scan_frame(node: Node, cam_center: Vector2, map_size: Vector2, raw_pos: Vector2) -> Dictionary:
	var view_rect: Rect2 = Rect2(cam_center - VIEWPORT_SIZE * 0.5, VIEWPORT_SIZE)
	var out: Array[String] = []
	var counts: Dictionary = {"npc": [], "enemy": [], "tree": 0, "landmark": 0}
	_scan_visible_rec(node, Vector2.ZERO, view_rect, out, counts)

	var risks: Array[String] = []
	for npc_pos: Vector2 in counts["npc"]:
		for enemy_pos: Vector2 in counts["enemy"]:
			if npc_pos.distance_to(enemy_pos) < 120.0:
				risks.append("enemy_near_npc")
				break
		if not risks.is_empty():
			break
	if int(counts["tree"]) > 10:
		risks.append("dense_trees")
	if int(counts["landmark"]) == 0:
		risks.append("no_landmark")
	if map_size != Vector2.ZERO and cam_center.distance_to(raw_pos) > 80.0:
		risks.append("edge_of_map")

	return {"elements": out, "risk_flags": risks}


func _scan_visible_rec(
	node: Node,
	parent_pos: Vector2,
	view_rect: Rect2,
	out: Array[String],
	counts: Dictionary
) -> void:
	var cur_pos: Vector2 = parent_pos
	if node is Node2D:
		cur_pos = parent_pos + (node as Node2D).position
	if view_rect.has_point(cur_pos):
		if node is NpcActor:
			out.append("npc:" + str(node.name))
			(counts["npc"] as Array).append(cur_pos)
			counts["landmark"] = int(counts["landmark"]) + 1
		elif node is Portal:
			out.append("portal:" + str(node.name))
			counts["landmark"] = int(counts["landmark"]) + 1
		elif node is ChestProp:
			out.append("chest:" + str(node.name))
			counts["landmark"] = int(counts["landmark"]) + 1
		elif node is EnemyBase:
			out.append("enemy:" + str(node.name))
			(counts["enemy"] as Array).append(cur_pos)
		elif node is SproutTree:
			counts["tree"] = int(counts["tree"]) + 1
		elif node is BuildingProp:
			out.append("building:" + str(node.name))
			counts["landmark"] = int(counts["landmark"]) + 1
	for child: Node in node.get_children():
		_scan_visible_rec(child, cur_pos, view_rect, out, counts)


func _write_manifest() -> void:
	var manifest_path: String = _out_dir.path_join("tour_manifest.json")
	var f: FileAccess = FileAccess.open(manifest_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_manifest, "\t"))
		f.close()
	print_rich("[b]Camera tour selesai: %d titik -> %s[/b]" % [_manifest.size(), manifest_path])
