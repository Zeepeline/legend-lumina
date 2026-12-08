extends SceneTree
## Render rangkaian frame rig prototipe (jalan 8, pukul 10, pukul2 10, pukul3 12, lari 8 frame) untuk 5 arah → OUT_DIR (bawaan /tmp/gt/riganim).

var _out_dir: String = "/tmp/gt/riganim"
var _player: Node = null
var _vp: SubViewport = null
## Viewport tangkapan: menampilkan PixelViewport lewat material DisplaySprite (shader garis tepi) seperti di game.
var _cap: SubViewport = null
var _anim: AnimationPlayer = null
var _steps: Array[Dictionary] = []
var _idx: int = 0
var _wait: int = 0


func _initialize() -> void:
	if OS.get_environment("RIG_OUT") != "":
		_out_dir = OS.get_environment("RIG_OUT")
	DirAccess.make_dir_recursive_absolute(_out_dir)
	_player = (ResourceLoader.load("res://systems/player/player_rig.tscn") as PackedScene).instantiate()
	if OS.get_environment("RIG_SKIN") != "":   # karakter lain (mis. NPC girl_red)
		_player.set("skin", OS.get_environment("RIG_SKIN"))
	_player.set("controlled", false)   # jangan baca masukan / ubah jejak tebasan di sela pose probe
	if OS.get_environment("RIG_WEAPON") != "":   # senjata (mis. sword): pukulan → tebasan
		_player.set("weapon", OS.get_environment("RIG_WEAPON"))
	root.add_child(_player)
	_player.set_physics_process(false)
	_vp = _player.get_node("PixelViewport") as SubViewport
	_anim = _player.get_node("AnimationPlayer") as AnimationPlayer
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_anim.stop()
	_anim.active = false
	_cap = SubViewport.new()
	_cap.size = _vp.size   # skin besar (cut_tpose.py) memakai viewport lebih besar
	_cap.transparent_bg = true
	_cap.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_cap.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var spr: Sprite2D = Sprite2D.new()
	spr.texture = _vp.get_texture()
	spr.centered = false
	spr.material = (_player.get_node("DisplaySprite") as Sprite2D).material
	_cap.add_child(spr)
	root.add_child(_cap)
	var dirs: Array = [["S", Vector2(0, 1)], ["SW", Vector2(-1, 1).normalized()], ["W", Vector2(-1, 0)],
		["NW", Vector2(-1, -1).normalized()], ["N", Vector2(0, -1)]]
	if OS.get_environment("RIG_DIRS8") != "":   # skin 8 arah: arah timur punya gambar sendiri
		dirs.append_array([["NE", Vector2(1, -1).normalized()], ["E", Vector2(1, 0)], ["SE", Vector2(1, 1).normalized()]])
	for item: Array in dirs:
		var dv: Vector2 = item[1]
		if OS.get_environment("RIG_ONLY") != "":   # hanya animasi dasar tertentu, mis. RIG_ONLY=sit
			for base: String in OS.get_environment("RIG_ONLY").split(","):
				var ab: String = String(_player.call("get_base_anim_for_dir", base, _dir_name(dv)))
				_steps.append({"label": "%s_%s_0" % [item[0], base], "dir": dv, "anim": ab, "t": 0.0})
			continue
		var walk: String = String(_player.call("get_walk_anim_for_dir", _dir_name(dv)))
		var punch: String = String(_player.call("get_punch_anim_for_dir", _dir_name(dv)))
		for k: int in 8:
			_steps.append({"label": "%s_walk_%d" % [item[0], k], "dir": dv, "anim": walk, "t": k * 0.06})
		for k: int in _frames(punch, 10):
			_steps.append({"label": "%s_punch_%d" % [item[0], k], "dir": dv, "anim": punch, "t": k * 0.04})
		var punch2: String = String(_player.call("get_punch_anim_for_dir", _dir_name(dv), 1))
		var punch3: String = String(_player.call("get_punch_anim_for_dir", _dir_name(dv), 2))
		var run: String = String(_player.call("get_run_anim_for_dir", _dir_name(dv)))
		for k: int in _frames(punch2, 10):
			_steps.append({"label": "%s_punch2_%d" % [item[0], k], "dir": dv, "anim": punch2, "t": k * 0.04})
		for k: int in _frames(punch3, 12):
			_steps.append({"label": "%s_punch3_%d" % [item[0], k], "dir": dv, "anim": punch3, "t": k * 0.04})
		for k: int in 8:
			_steps.append({"label": "%s_run_%d" % [item[0], k], "dir": dv, "anim": run, "t": k * 0.06})
		for spec: Array in [["idle", 6, 0.2], ["hurt", 4, 0.08], ["die", 6, 0.16], ["roll", 6, 0.08], ["pickup", 5, 0.1]]:
			var an: String = String(_player.call("get_base_anim_for_dir", spec[0], _dir_name(dv)))
			for k: int in int(spec[1]):
				_steps.append({"label": "%s_%s_%d" % [item[0], spec[0], k], "dir": dv, "anim": an, "t": k * float(spec[2])})


## Jumlah frame (tiap 0,04 dtk) untuk animasi serang: pukulan memakai bawaan, tebasan mengikuti panjangnya.
func _frames(anim_name: String, fallback: int) -> int:
	if not anim_name.begins_with("slash"):
		return fallback
	return int(ceil(_anim.get_animation(StringName(anim_name)).length / 0.04)) + 1


func _dir_name(d: Vector2) -> String:
	var ax: float = absf(d.x)
	if d.y > 0.5 and ax < 0.3:
		return "south"
	if d.y > 0.3 and ax >= 0.3:
		return "south_west"
	if absf(d.y) <= 0.3:
		return "west"
	if d.y < -0.3 and ax >= 0.3:
		return "north_west"
	return "north"


## Terapkan pose animasi pada waktu t langsung dari resource (tanpa memutar AnimationPlayer).
func _apply_pose(anim_name: StringName, t: float) -> void:
	var a: Animation = _anim.get_animation(anim_name)
	var base: Node = _anim.get_node(_anim.root_node)
	for i: int in a.get_track_count():
		var np: NodePath = a.track_get_path(i)
		var node: Node = base.get_node_or_null(NodePath(np.get_concatenated_names()))
		if node == null:
			continue
		var v: Variant = a.value_track_interpolate(i, t)
		node.set_indexed(NodePath(np.get_concatenated_subnames()), v)
	_player.call("apply_skin_offsets", String(anim_name))


func _process(_delta: float) -> bool:
	if _idx >= _steps.size():
		return true
	var st: Dictionary = _steps[_idx]
	if _wait == 0:
		_player.call("_update_direction", st["dir"])
		_player.call("_reset_limb_scale_and_y")
		_apply_pose(StringName(st["anim"]), float(st["t"]))
		var trail: Node = _player.get("_trail") as Node
		if trail != null and String(st["label"]).contains("punch"):
			# jejak tebasan: putar ulang 0,04 dtk terakhir dalam 4 sub-langkah supaya jejaknya seperti di game (60 fps)
			if String(st["label"]).ends_with("_0"):
				trail.call("clear")
			var an: String = String(st["anim"])
			var arm_f: Node = _player.get_node("PixelViewport/Rig/Torso/ArmFront")
			for sub: int in range(4, -1, -1):
				var ts: float = maxf(0.0, float(st["t"]) - float(sub) * 0.01)
				_apply_pose(StringName(an), ts)
				trail.set("z_index", -1 if bool(arm_f.get("show_behind_parent")) else 5)
				trail.call("push", _player.get("_weapon_node"), bool(_player.call("is_slash_active", an, ts)), 0.01)
		elif trail != null:
			trail.call("clear")
		_wait = 3
		return false
	_wait -= 1
	if _wait == 0:
		if OS.get_environment("RIG_DEBUG") != "":
			printerr("%s t=%.2f pos=%.2f armF=%.2f armB=%.2f" % [st["label"], st["t"], float(st["t"]), (_player.get_node("PixelViewport/Rig/Torso/ArmFront") as Node2D).rotation, (_player.get_node("PixelViewport/Rig/Torso/ArmBack") as Node2D).rotation])
		_cap.get_texture().get_image().save_png("%s/%s.png" % [_out_dir, st["label"]])
		_idx += 1
	return false
