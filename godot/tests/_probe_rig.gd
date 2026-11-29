extends SceneTree
## Capture rendered PixelViewport frames across all 8 directions (idle, walk, punch).

const OUT_DIR := "/Users/herlambang/.gemini/antigravity/brain/56c469d2-bc4d-434e-9a8d-faa3dfd645f0/scratch/rig_frames"

var _player: Node = null
var _vp: SubViewport = null
var _anim: AnimationPlayer = null
var _steps: Array[Dictionary] = []
var _idx: int = 0
var _wait: int = 0


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var scene_path: String = "res://systems/player/player_rig.tscn"
	var packed: PackedScene = ResourceLoader.load(scene_path) as PackedScene
	_player = packed.instantiate()
	root.add_child(_player)
	_player.set_physics_process(false)
	_vp = _player.get_node("PixelViewport") as SubViewport
	_anim = _player.get_node("AnimationPlayer") as AnimationPlayer
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS

	var dirs: Array[Array] = [
		["0_S",  Vector2(0, 1)],
		["1_SW", Vector2(-1, 1).normalized()],
		["2_W",  Vector2(-1, 0)],
		["3_NW", Vector2(-1, -1).normalized()],
		["4_N",  Vector2(0, -1)],
		["5_NE", Vector2(1, -1).normalized()],
		["6_E",  Vector2(1, 0)],
		["7_SE", Vector2(1, 1).normalized()],
	]

	for item: Array in dirs:
		var dname: String = item[0] as String
		var dvec: Vector2 = item[1] as Vector2
		var walk_anim: String = "walk"
		var punch_anim: String = "punch_side"
		if dname in ["0_S", "4_N"]:
			walk_anim = "walk_front"
			punch_anim = "punch_front" if dname == "0_S" else "punch_back"
		elif dname in ["1_SW", "7_SE"]:
			walk_anim = "walk_diag"
			punch_anim = "punch_diag_down"
		elif dname in ["3_NW", "5_NE"]:
			walk_anim = "walk_diag"
			punch_anim = "punch_diag_up"

		_steps.append({"label": dname + "_idle", "dir": dvec, "anim": "idle", "t": 0.0})
		_steps.append({"label": dname + "_walkA", "dir": dvec, "anim": walk_anim, "t": 0.12})
		_steps.append({"label": dname + "_walkB", "dir": dvec, "anim": walk_anim, "t": 0.36})
		_steps.append({"label": dname + "_punch", "dir": dvec, "anim": punch_anim, "t": 0.12})


func _process(_delta: float) -> bool:
	_player.set_physics_process(false)
	if _idx >= _steps.size():
		return true

	if _wait == 0:
		var st: Dictionary = _steps[_idx]
		var dvec: Vector2 = st["dir"] as Vector2
		var aname: String = st["anim"] as String
		var t: float = st["t"] as float
		_player.call("_update_direction", dvec)
		_player.call("_reset_limb_scale_and_y")
		_anim.stop(true)
		_anim.play(aname)
		_anim.seek(t, true)
		_anim.advance(0.0)
		_anim.pause()
		_wait = 2
		return false

	_wait -= 1
	if _wait == 0:
		var st: Dictionary = _steps[_idx]
		var lbl: String = st["label"] as String
		var arm_f: Sprite2D = _player.get_node("PixelViewport/Rig/Torso/ArmFront") as Sprite2D
		if lbl.ends_with("_punch"):
			print_rich("%s: anim=%s pos=%.3f rot=%.3f" % [lbl, _anim.current_animation, _anim.current_animation_position, arm_f.rotation])
		var img: Image = _vp.get_texture().get_image()
		img.save_png("%s/%s.png" % [OUT_DIR, lbl])
		_idx += 1
	return false
