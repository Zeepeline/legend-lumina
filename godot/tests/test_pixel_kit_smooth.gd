extends SceneTree
## Uji rasa gerak PixelKitRig (smooth_motion): belok bertahap lewat arah menghadap kamera, face_dir tetap langsung,
## berhenti menyelesaikan langkah dulu, aksi (restart) mengunci arah tujuan seketika.

var _pass: int = 0
var _fail: int = 0


func _ok(c: bool, msg: String) -> void:
	if c:
		_pass += 1
	else:
		_fail += 1
		printerr("FAIL: ", msg)


var _rig: PixelKitRig = null
var _frames: int = 0


func _initialize() -> void:
	_rig = (ResourceLoader.load("res://systems/player/pixel_kit_rig.tscn") as PackedScene).instantiate() as PixelKitRig
	_rig.skin = "outlander_m_v7"
	_rig.process_mode = Node.PROCESS_MODE_DISABLED   # _process dipanggil manual
	root.add_child(_rig)


func _process(_d: float) -> bool:
	_frames += 1
	if _frames < 5:   # tunggu _ready (skin dimuat)
		return false
	_run(_rig)
	return true


func _run(rig: PixelKitRig) -> void:
	rig.face_dir("W")
	_ok(rig.current_dir == "W", "face_dir langsung")
	rig.play("walk")
	rig.face_vec(Vector2.RIGHT)
	_ok(rig.current_dir == "SW", "belok 180° dari W lewat SW (menghadap kamera), dapat %s" % rig.current_dir)
	var seen: Array[String] = [rig.current_dir]
	for i: int in 12:
		rig._process(1.0 / 30.0)
		if seen[seen.size() - 1] != rig.current_dir:
			seen.append(rig.current_dir)
	_ok(seen == ["SW", "S", "SE", "E"], "urutan belok W→E: %s" % [seen])
	rig.face_vec(Vector2.LEFT)
	rig.snap_face_vec(Vector2.UP)
	_ok(rig.current_dir == "N", "snap_face_vec langsung")
	# berhenti: lanjut ke frame melintas (¼ / ¾ siklus) dulu
	rig.restart("walk")
	rig.hold_frame("walk", 1)
	rig.play("walk")
	rig.current_frame = 1
	rig.play("idle")
	_ok(rig.current_action == "walk", "berhenti di tengah langkah → kaki diselesaikan dulu")
	for i: int in 30:
		rig._process(1.0 / 30.0)
	_ok(rig.current_action == "idle", "lalu diam")
	# aksi mengunci arah tujuan
	rig.play("walk")
	rig.face_dir("S")
	rig.face_vec(Vector2.UP)
	rig.restart("jab")
	_ok(rig.current_dir == "N", "restart() mengunci arah tujuan, dapat %s" % rig.current_dir)
	# smooth_motion = false → perilaku lama
	rig.smooth_motion = false
	rig.restart("walk")
	rig.face_vec(Vector2.LEFT)
	_ok(rig.current_dir == "W", "smooth_motion=false: langsung")
	print_rich("test_pixel_kit_smooth: %d passed, %d failed" % [_pass, _fail])
	quit(1 if _fail > 0 else 0)
