extends SceneTree
## Regression: normal movement plays the walk cycle, only sprinting plays the run cycle, and
## playback follows the real velocity so feet barely slide.
## (Normal speed used to pick the run cycle, 1.5x faster than the sprint itself.)

const PLAYER_SCENE: PackedScene = preload("res://systems/player/player.tscn")
const SYNC_TOLERANCE: float = 0.05
const MAX_SLIDE: float = 1.4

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
		# [speed, prefix, must be fully synced]
		[30.0, "walk", true],
		[normal * 0.58, "walk", true],
		[normal, "walk", false],
		[normal * 1.3, "walk", false],  # speed buff: still a walk
		[normal * 1.5, "run", false],
		[normal, "run", false],  # sprint slowed by stairs: still a run
	]
	for c: Array in cases:
		var spd: float = float(c[0])
		var want: String = str(c[1])
		player.velocity = Vector2.RIGHT * spd
		player.update_facing(Vector2.RIGHT)
		player.play_directional_anim(want, true)
		_check(rig.current_action == want, "%.0f px/s plays '%s' (got '%s')" % [spd, want, rig.current_action])
		_check(rig.get_v2_visual().current_anim == want, "V2 body shows '%s'" % want)
		var foot: float = Player.GAIT_FOOT_SPEED_WALK if want == "walk" else Player.GAIT_FOOT_SPEED_RUN
		var slide: float = spd / (foot * rig.playback_speed)
		if bool(c[2]):
			_check(absf(slide - 1.0) <= SYNC_TOLERANCE, "%.0f px/s feet planted (slide %.2fx)" % [spd, slide])
		elif is_equal_approx(spd, normal) and want == "walk" or is_equal_approx(spd, normal * 1.5):
			_check(slide < MAX_SLIDE, "%s at %.0f px/s slide stays small (%.2fx)" % [want, spd, slide])

	# Footstep sounds land on visible contacts; a run stride is longer than a walk stride.
	var walk_step: float = player.locomotion_step_length(normal)
	var run_step: float = player.locomotion_step_length(normal * 1.5, true)
	_check(walk_step > 15.0 and walk_step < 26.0, "walk footstep spacing (%.1f px)" % walk_step)
	_check(run_step > walk_step * 1.2, "run steps are longer (%.1f vs %.1f px)" % [run_step, walk_step])
	_check(player.locomotion_gait(0.0)["action"] == "walk", "first Move frame (velocity 0) walks")
	_finish()


func _finish() -> void:
	print("=== test_locomotion_gait: %d lulus, %d gagal ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
