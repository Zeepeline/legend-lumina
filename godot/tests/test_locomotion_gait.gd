extends SceneTree
## Regression: locomotion playback is synced to real velocity so feet do not skate
## (walk anim at 92 px/s used to slide 4.8x; normal movement now uses the jog/run cycle).

const PLAYER_SCENE: PackedScene = preload("res://systems/player/player.tscn")
## Accepted slide ratio (body speed / planted-foot speed) for synced speeds.
const SYNC_TOLERANCE: float = 0.05

var _passed: int = 0
var _failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: ", label)


func _foot_speed(action: String) -> float:
	return Player.GAIT_FOOT_SPEED_WALK if action == "walk" else Player.GAIT_FOOT_SPEED_RUN


func _run() -> void:
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = true
	var player: Player = PLAYER_SCENE.instantiate() as Player
	root.add_child(player)
	await process_frame
	player.set_physics_process(false)
	var rig: PixelKitRig = player._pixel_rig
	_check(rig != null, "Player has a PixelKitRig")
	if rig == null:
		_finish()
		return

	var normal: float = player.move_speed
	var cases: Array[Array] = [
		# [speed, expected action, must be fully synced]
		[20.0, "walk", true],
		[normal * 0.58, "run", true],  # charging attack while moving
		[normal, "run", true],  # normal movement: jog, not a skating walk
		[normal * 1.5, "run", false],  # sprint: capped playback
	]
	for c: Array in cases:
		var spd: float = float(c[0])
		var want: String = str(c[1])
		player.velocity = Vector2.RIGHT * spd
		player.update_facing(Vector2.RIGHT)
		player.play_directional_anim("walk", true)
		_check(rig.current_action == want, "%.0f px/s plays '%s' (got '%s')" % [spd, want, rig.current_action])
		var foot: float = _foot_speed(rig.current_action) * rig.playback_speed
		var slide: float = spd / foot
		if bool(c[2]):
			_check(absf(slide - 1.0) <= SYNC_TOLERANCE, "%.0f px/s feet planted (slide %.2fx)" % [spd, slide])
		else:
			_check(rig.playback_speed <= Player.GAIT_MAX_PLAYBACK + 0.001, "sprint playback capped (%.2f)" % rig.playback_speed)
			_check(slide < 1.3, "sprint slide stays small (%.2fx)" % slide)

	# Sprint request (prefix "run") uses the same velocity-driven choice.
	player.velocity = Vector2.RIGHT * normal
	player.play_directional_anim("run", true)
	_check(rig.current_action == "run" and absf(rig.playback_speed - normal / Player.GAIT_FOOT_SPEED_RUN) < 0.01, "prefix 'run' is velocity-synced too")

	# Footstep sounds land on visible contacts: 2 per cycle of the synced jog (~19 px apart).
	var step_len: float = player.locomotion_step_length(normal)
	var info: Dictionary = rig.get_action_info("run")
	var expected_len: float = normal / (2.0 * float(info["fps"]) * (normal / Player.GAIT_FOOT_SPEED_RUN) / float(info["frames"]))
	_check(absf(step_len - expected_len) < 0.01 and step_len > 15.0 and step_len < 24.0, "footstep spacing matches jog contacts (%.1f px)" % step_len)
	_check(player.locomotion_gait(0.0)["action"] == "run", "first Move frame (velocity 0) assumes normal jog")
	_finish()


func _finish() -> void:
	print("=== test_locomotion_gait: %d lulus, %d gagal ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
