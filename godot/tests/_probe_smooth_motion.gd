extends SceneTree
## Bandingkan rasa gerak PixelKitRig: kiri = perilaku lama (langsung ganti arah, kecepatan seketika, langsung
## diam), kanan = smooth_motion (belok bertahap, percepatan PlayerMoveState.ACCEL_TIME, kaki ikut kecepatan,
## langkah diselesaikan sebelum diam). Urutan gerak sama persis. Jalankan dengan --fixed-fps 30.
## SM_SKIN (bawaan outlander_m_v7), SM_OUT (bawaan /tmp/gt/sm) → <frame>.png berisi dua panel.

const W: int = 200
const H: int = 110
const SPEED: float = 70.0
## [detik mulai, arah gerak (ZERO = berhenti)]
const PLAN: Array = [
	[0.0, Vector2.ZERO], [0.4, Vector2.LEFT], [1.5, Vector2.RIGHT], [2.6, Vector2.UP], [3.3, Vector2.ZERO],
	[3.9, Vector2.DOWN], [4.5, Vector2.ZERO], [5.2, Vector2(-1, 1)], [5.9, Vector2.ZERO], [6.6, Vector2.ZERO]]

var _out: String = "/tmp/gt/sm"
var _vps: Array[SubViewport] = []
var _bodies: Array[Node2D] = []
var _rigs: Array[PixelKitRig] = []
var _vel: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var _f: int = 0


func _initialize() -> void:
	if OS.get_environment("SM_OUT") != "":
		_out = OS.get_environment("SM_OUT")
	DirAccess.make_dir_recursive_absolute(_out)
	var skin: String = OS.get_environment("SM_SKIN") if OS.get_environment("SM_SKIN") != "" else "outlander_m_v7"
	for i: int in 2:
		var vp: SubViewport = SubViewport.new()
		vp.size = Vector2i(W, H)
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		root.add_child(vp)
		var ground: Node2D = Ground.new()
		vp.add_child(ground)
		var body: Node2D = Node2D.new()
		body.position = Vector2(W * 0.5, H * 0.62)
		vp.add_child(body)
		var rig: PixelKitRig = (ResourceLoader.load("res://systems/player/pixel_kit_rig.tscn") as PackedScene).instantiate() as PixelKitRig
		rig.skin = skin
		rig.smooth_motion = i == 1
		body.add_child(rig)
		_vps.append(vp)
		_bodies.append(body)
		_rigs.append(rig)


func _dir_at(t: float) -> Vector2:
	var d: Vector2 = Vector2.ZERO
	for e: Array in PLAN:
		if float(e[0]) <= t:
			d = e[1] as Vector2
	return d


func _process(delta: float) -> bool:
	var t: float = float(_f) / 30.0
	if t > float((PLAN[PLAN.size() - 1] as Array)[0]):
		return true
	var d: Vector2 = _dir_at(t).normalized()
	for i: int in 2:
		var rig: PixelKitRig = _rigs[i]
		if d == Vector2.ZERO:
			_vel[i] = Vector2.ZERO
			rig.playback_speed = 1.0
			rig.play("idle")
		else:
			if i == 0:
				_vel[i] = d * SPEED
			else:
				_vel[i] = _vel[i].move_toward(d * SPEED, SPEED / PlayerMoveState.ACCEL_TIME * delta)
			rig.face_vec(d)
			rig.play("walk")
			rig.playback_speed = 1.0 if i == 0 else clampf(_vel[i].length() / SPEED, 0.55, 1.0)
		var b: Node2D = _bodies[i]
		b.position += _vel[i] * delta
		b.position.x = wrapf(b.position.x, 20.0, float(W) - 20.0)
		b.position.y = clampf(b.position.y, 45.0, float(H) - 8.0)
	if _f >= 2:
		var a: Image = _vps[0].get_texture().get_image()
		var b2: Image = _vps[1].get_texture().get_image()
		var out: Image = Image.create(W * 2 + 4, H, false, Image.FORMAT_RGBA8)
		out.fill(Color8(30, 30, 30))
		out.blit_rect(a, Rect2i(0, 0, W, H), Vector2i(0, 0))
		out.blit_rect(b2, Rect2i(0, 0, W, H), Vector2i(W + 4, 0))
		out.save_png("%s/%03d.png" % [_out, _f - 2])
	_f += 1
	return false


## Tanah kotak-kotak 8 px supaya telapak yang meluncur terlihat.
class Ground:
	extends Node2D

	func _draw() -> void:
		for y: int in range(0, 120, 8):
			for x: int in range(0, 220, 8):
				var c: Color = Color8(120, 165, 95) if ((x + y) / 8) % 2 == 0 else Color8(110, 154, 86)
				draw_rect(Rect2(x, y, 8, 8), c)
