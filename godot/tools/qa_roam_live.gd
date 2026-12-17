extends SceneTree
## QA Auto-Pilot Live Roaming:
## Mengendalikan pemain secara langsung di jendela game agar pemilik bisa melihat
## pergerakan, interaksi [E] di medan antarwilayah, serta sambungan 5 distrik Kota Lumina.

var _world: BenuaWorld = null
var _player: Node2D = null
var _elapsed: float = 0.0
var _stage: int = 0
var _stage_t: float = 0.0
var _stage_shot_taken: bool = false
var _interacted_count: int = 0
var _waypoints: Array[Dictionary] = []


func _init() -> void:
	call_deferred(&"_boot")


func _boot() -> void:
	_world = BenuaWorld.new()
	_world.name = "BenuaWorld"
	root.add_child(_world)
	_player = _world.start_at(&"village", &"default")
	if _player == null:
		push_error("QA Roam: gagal spawn pemain di village")
		quit(1)
		return

	# Siapkan rute roaming QA:
	# 1. Jalan keluar Desa Lumina ke timur menuju medan antarwilayah (uji gatherables, satwa, encounter)
	# 2. Masuk ke Kota Lumina (kgate -> kpasar -> kakademi) untuk uji 5 distrik yang disatukan
	# 3. Jalan ke barat & timur kpasar (kbawah & kpermukiman)
	# 4. Roaming di medan liar antara road dan desa_rempah (uji reruntuhan & perkemahan)
	var village_pos: Vector2 = _player.global_position
	var kgate_rect: Rect2i = WorldLayout.get_rect(&"kgate")
	var kpasar_rect: Rect2i = WorldLayout.get_rect(&"kpasar")
	var wild_mid: Vector2 = (ContinentGeography.region_center("road") + ContinentGeography.region_center("new-central")) * 0.5

	_waypoints = [
		{"name": "Keluar Desa Lumina ke Medan Liar", "teleport": false, "target": village_pos + Vector2(680.0, 0.0), "dur": 5.5},
		{"name": "Eksplorasi Medan Antarwilayah", "teleport": false, "target": village_pos + Vector2(1150.0, -320.0), "dur": 5.5},
		{"name": "Kota Lumina: Gerbang -> Pasar", "teleport": true, "tp_pos": Vector2(kgate_rect.position) + Vector2(900.0, 120.0), "target": Vector2(kpasar_rect.position) + Vector2(800.0, 820.0), "dur": 5.0},
		{"name": "Kota Lumina: Pasar -> Akademi", "teleport": false, "target": Vector2(kpasar_rect.position) + Vector2(800.0, -140.0), "dur": 5.5},
		{"name": "Kota Lumina: Pasar -> Distrik Bawah", "teleport": true, "tp_pos": Vector2(kpasar_rect.position) + Vector2(220.0, 620.0), "target": Vector2(kpasar_rect.position) + Vector2(-260.0, 620.0), "dur": 4.5},
		{"name": "Medan Liar: Cari Reruntuhan & Perkemahan", "teleport": true, "tp_pos": wild_mid, "target": wild_mid + Vector2(520.0, -280.0), "dur": 6.0},
	]
	print_rich("[color=cyan][QA ROAM][/color] Mulai tur otomatis 6 tahap di Benua Lumina...")
	_start_stage(0)


func _start_stage(idx: int) -> void:
	_stage = idx
	_stage_t = 0.0
	_stage_shot_taken = false
	if _stage >= _waypoints.size():
		print_rich("[color=green][QA ROAM SELESAI][/color] Total interaksi [E] berhasil dipicu: %d" % _interacted_count)
		if _world != null and is_instance_valid(_world):
			_world.cleanup()
			_world.queue_free()
		call_deferred(&"quit", 0)
		return
	var wp: Dictionary = _waypoints[_stage]
	print_rich("[color=yellow][QA TAHAP %d/%d][/color] %s" % [_stage + 1, _waypoints.size(), str(wp["name"])])
	if bool(wp.get("teleport", false)):
		var tp: Vector2 = wp["tp_pos"] as Vector2
		_player.global_position = tp
		_world.update_streaming_at(tp)
		var terrain: ContinentTerrain = _world.get("_continent_terrain") as ContinentTerrain
		if terrain != null:
			terrain.warm_up(tp)
		if _player.has_method(&"reset_physics_interpolation"):
			_player.call(&"reset_physics_interpolation")


func _process(delta: float) -> bool:
	if _player == null or not is_instance_valid(_player) or _stage >= _waypoints.size():
		return false
	_elapsed += delta
	_stage_t += delta
	var wp: Dictionary = _waypoints[_stage]
	var target: Vector2 = wp["target"] as Vector2
	var to_target: Vector2 = target - _player.global_position

	# Kendalikan pergerakan pemain menuju target
	if to_target.length() > 14.0:
		var dir: Vector2 = to_target.normalized()
		_player.global_position += dir * 135.0 * delta
		if _player.has_method(&"set_facing_dir"):
			_player.call(&"set_facing_dir", dir)

	# Ambil screenshot tampilan live di pertengahan tahap untuk audit visual QA
	if not _stage_shot_taken and _stage_t >= 2.2:
		_stage_shot_taken = true
		var img: Image = root.get_texture().get_image()
		if img != null:
			var shot_path: String = "/tmp/qa_roam_%d.png" % (_stage + 1)
			img.save_png(shot_path)
			print_rich("[color=magenta][QA VISUAL][/color] Screenshot disimpan: %s" % shot_path)

	# Cek otomatis Interactable terdekat di sekitar pemain dan picu interaksi [E]
	if fmod(_stage_t, 0.75) < delta:
		_try_auto_interact()

	if to_target.length() <= 16.0 or _stage_t >= float(wp["dur"]):
		_start_stage(_stage + 1)
	return false


func _try_auto_interact() -> void:
	var best: Interactable = null
	var best_d: float = 54.0
	var stack: Array[Node] = [_world]
	while not stack.is_empty():
		var n: Node = stack.pop_back() as Node
		if n is Interactable:
			var inter: Interactable = n as Interactable
			var d: float = inter.global_position.distance_to(_player.global_position)
			if d < best_d:
				best_d = d
				best = inter
		for child: Node in n.get_children():
			stack.append(child)
	if best != null:
		best.interact(_player)
		_interacted_count += 1
		print_rich("[color=lime][QA INTERAKSI][/color] Memicu '%s' pada jarak %.1f px" % [best.get_prompt_text(), best_d])
