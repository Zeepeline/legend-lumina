extends SceneTree
## Regresi pemilihan animasi lari melalui Player dan penutupan tangan saat membelakangi.

const PLAYER_SCENE: PackedScene = preload("res://systems/player/player.tscn")

var _failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var player: Player = PLAYER_SCENE.instantiate() as Player
	root.add_child(player)
	player.set_physics_process(false)
	var rig: Node2D = player.get("_rig") as Node2D
	var animator: AnimationPlayer = rig.get_node("AnimationPlayer") as AnimationPlayer
	var directions: Array[Vector2] = [
		Vector2.DOWN, Vector2.UP, Vector2(-1, 1), Vector2(1, 1),
		Vector2(-1, -1), Vector2(1, -1), Vector2.LEFT, Vector2.RIGHT,
	]
	var expected: Array[String] = ["run_front", "run_back", "run_diag", "run_diag",
		"run_diag_up", "run_diag_up", "run", "run"]
	for i: int in directions.size():
		player.update_facing(directions[i])
		player.play_directional_anim("run", true)
		animator.advance(0.0)
		if animator.current_animation != expected[i]:
			_failures.append("Animasi salah pada arah %s" % str(directions[i]))
		var animation: Animation = animator.get_animation(expected[i])
		for track: int in animation.get_track_count():
			var last: int = animation.track_get_key_count(track) - 1
			if animation.track_get_key_value(track, 0) != animation.track_get_key_value(track, last):
				_failures.append("Siklus terputus pada " + expected[i])
		if directions[i].y < 0:
			for time: float in [0.0, 0.06, 0.12, 0.24, 0.36, 0.47]:
				animator.seek(time, true)
				for arm: String in ["ArmFront", "ArmBack"]:
					var limb: RigLimb = rig.get_node("PixelViewport/Rig/Torso/" + arm) as RigLimb
					if not limb.show_behind_parent:
						_failures.append("Tangan tampil di punggung pada " + expected[i])
	var diagonal: Animation = animator.get_animation(&"run_diag")
	var diagonal_legs: Dictionary = {
		"PixelViewport/Rig/Torso/LegFront:position:x": 2.0,
		"PixelViewport/Rig/Torso/LegBack:position:x": 0.0,
	}
	var diagonal_swing_tracks: int = 0
	var diagonal_recovery_tracks: int = 0
	for track: int in diagonal.get_track_count():
		var path: String = str(diagonal.track_get_path(track))
		if diagonal_legs.has(path):
			for key: int in diagonal.track_get_key_count(track):
				if not is_equal_approx(float(diagonal.track_get_key_value(track, key)), float(diagonal_legs[path])):
					_failures.append("Pangkal kaki serong bergeser keluar dari pinggul")
		if path.ends_with("LegFront:pose_angle") or path.ends_with("LegBack:pose_angle"):
			diagonal_swing_tracks += 1
			for key: int in diagonal.track_get_key_count(track):
				if absf(float(diagonal.track_get_key_value(track, key))) > 0.60:
					_failures.append("Ayunan paha serong terlalu lebar")
		if path.ends_with("LegFront/Shin:pose_angle") or path.ends_with("LegBack/Shin:pose_angle"):
			diagonal_recovery_tracks += 1
			var deepest_bend: float = 0.0
			for key: int in diagonal.track_get_key_count(track):
				deepest_bend = minf(deepest_bend, float(diagonal.track_get_key_value(track, key)))
			if deepest_bend > -0.90:
				_failures.append("Lutut recovery serong kurang menekuk")
	if diagonal_swing_tracks != 2:
		_failures.append("Ayunan paha serong tidak lengkap")
	if diagonal_recovery_tracks != 2:
		_failures.append("Tekukan lutut recovery serong tidak lengkap")
	player.free()
	print_rich("Uji lari 8 arah: %s" % ("lulus" if _failures.is_empty() else str(_failures)))
	quit(0 if _failures.is_empty() else 1)
