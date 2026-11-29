extends SceneTree
## Cek visual rig hewan (QuadRig): tiap arah × animasi → /tmp/gt/quad/<ARAH>_<anim>_<k>.png (pose diterapkan
## langsung dari resource Animation). QUAD_SKIN (bawaan horse), QUAD_OUT.
var _q: Node = null
var _steps: Array = []
var _i: int = 0
var _wait: int = 0
var _out: String = "/tmp/gt/quad"


func _initialize() -> void:
	if OS.get_environment("QUAD_OUT") != "":
		_out = OS.get_environment("QUAD_OUT")
	DirAccess.make_dir_recursive_absolute(_out)
	_q = (ResourceLoader.load("res://systems/animals/quad_rig.gd") as GDScript).new() as Node
	if OS.get_environment("QUAD_SKIN") != "":
		_q.set("skin", OS.get_environment("QUAD_SKIN"))
	root.add_child(_q)
	for item: Array in [["S", Vector2.DOWN], ["SW", Vector2(-1, 1)], ["W", Vector2.LEFT], ["NW", Vector2(-1, -1)], ["N", Vector2.UP]]:
		for spec: Array in [["idle", 4, 0.6], ["walk", 8, 0.1], ["eat", 4, 0.4]]:
			for k: int in int(spec[1]):
				_steps.append({"label": "%s_%s_%d" % [item[0], spec[0], k], "dir": item[1], "base": spec[0], "t": k * float(spec[2])})


func _apply(an_name: String, t: float) -> void:
	var ap: AnimationPlayer = _q.get("anim") as AnimationPlayer
	ap.stop()
	var an: Animation = ap.get_animation(StringName(an_name))
	for ti: int in an.get_track_count():
		var path: NodePath = an.track_get_path(ti)
		var node: Node = _q.get_node(NodePath(String(path).split(":")[0]))
		var prop: String = String(path).substr(String(path).find(":") + 1)
		node.set_indexed(NodePath(prop), an.value_track_interpolate(ti, t))


func _process(_d: float) -> bool:
	if _wait > 0:
		_wait -= 1
		if _wait == 0:
			var st: Dictionary = _steps[_i]
			var img: Image = (_q.get_node("PixelViewport") as SubViewport).get_texture().get_image()
			if bool(_q.get("_flip")):
				img.flip_x()
			img.save_png("%s/%s.png" % [_out, st["label"]])
			_i += 1
		return false
	if _i >= _steps.size():
		return true
	if _i == 0 and _wait == 0 and not _q.is_node_ready():
		return false
	var st: Dictionary = _steps[_i]
	_q.call("face", st["dir"])
	_q.call("play_pose", st["base"], true)
	var ap: AnimationPlayer = _q.get("anim") as AnimationPlayer
	_apply(String(ap.current_animation), float(st["t"]))
	_wait = 3
	return false
