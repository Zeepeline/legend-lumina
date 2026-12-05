extends SceneTree
## Probe visual OpenGL3 untuk Self-Review Gate StairZone:
## Memotret Arka sedang meniti tangga kayu Desa & tangga batu Kota/Akademi
## (memperlihatkan step-hop, bayangan kaki mengecil, debu pijakan piksel, & bayangan kedalaman kaki tangga).

const OUT_DIR: String = "/tmp/gt/stair_climb"
const PLAYER_SCENE: PackedScene = preload("res://systems/player/player.tscn")


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	call_deferred("_capture_all")


func _capture_all() -> void:
	# 1) Desa Lumina — Tangga Teras Timur Laut (846, 178)
	await _capture_stair_sequence(
		"res://maps/village.tscn",
		Vector2(846.0, 184.0),
		Vector2(0.0, -3.2),
		5,
		Vector2(846.0, 162.0),
		"01_village_climb_midhop"
	)
	# 2) Desa Lumina — Tangga Tenggara Pak Besi (824, 588)
	await _capture_stair_sequence(
		"res://maps/village.tscn",
		Vector2(824.0, 592.0),
		Vector2(0.0, -3.2),
		4,
		Vector2(834.0, 572.0),
		"02_village_se_climb"
	)
	# 3) Kota / Akademi — Gerbang Tangga Masuk Selatan (704, 977)
	await _capture_stair_sequence(
		"res://maps/kakademi.tscn",
		Vector2(704.0, 974.0),
		Vector2(0.0, -4.0),
		7,
		Vector2(704.0, 936.0),
		"03_city_entry_climb"
	)
	# 4) Kota / Akademi — Tangga Teras Tengah Menuruni Tangga (704, 710)
	await _capture_stair_sequence(
		"res://maps/kakademi.tscn",
		Vector2(704.0, 614.0),
		Vector2(0.0, 4.2),
		9,
		Vector2(704.0, 654.0),
		"04_academy_terrace_descend"
	)
	quit(0)


func _capture_stair_sequence(
	map_path: String,
	start_pos: Vector2,
	step_delta: Vector2,
	steps: int,
	cam_pos: Vector2,
	shot_name: String
) -> void:
	var ps: PackedScene = ResourceLoader.load(map_path) as PackedScene
	if ps == null:
		return
	var mroot: Node2D = ps.instantiate() as Node2D
	root.add_child(mroot)
	var ys: Node2D = mroot.get_node_or_null("YSorted") as Node2D

	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = start_pos
	if player.camera != null:
		player.camera.enabled = false
	(ys if ys != null else mroot).add_child(player)

	var cam: Camera2D = Camera2D.new()
	cam.zoom = Vector2(2.0, 2.0)
	cam.position = cam_pos
	mroot.add_child(cam)
	cam.make_current()

	for _w: int in 3:
		await physics_frame

	var dir_v: Vector2 = step_delta.normalized()
	player.update_facing(dir_v)
	player.play_directional_anim("walk", true)
	for _s: int in steps:
		player.velocity = dir_v * 74.0
		player.global_position += step_delta
		await physics_frame
		await process_frame

	RenderingServer.force_draw(false)
	var img: Image = root.get_viewport().get_texture().get_image()
	var out_path: String = "%s/%s.png" % [OUT_DIR, shot_name]
	img.save_png(out_path)
	print_rich("Saved: " + out_path)

	mroot.queue_free()
	for _c: int in 2:
		await process_frame
