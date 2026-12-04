extends Node2D
## Demo & Uji PixelKitRig bersama untuk semua karakter (pengelana_v7, knight_v7_2, mage_v7).
## Kontrol: Tab: ganti karakter | Panah/WASD+Shift: jalan/lari | Drag: putar | 1-8: arah | Q/E/R/F/C: serang/tebang

const SKINS: Array[String] = ["pengelana_v7", "knight_v7_2", "mage_v7"]

var _skin_idx: int = 0
var _rig: PixelKitRig = PixelKitRig.new()
var _hud: Label = Label.new()
var _dragging: bool = false
var _drag_accum: float = 0.0


func _ready() -> void:
	_rig.position = Vector2(240.0, 152.0)
	_rig.scale = Vector2(2.2, 2.2)
	_rig.skin = SKINS[_skin_idx]
	add_child(_rig)
	_hud.position = Vector2(8.0, 6.0)
	_hud.add_theme_font_size_override("font_size", 8)
	add_child(_hud)
	_update_hud()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging = mb.pressed
			_drag_accum = 0.0
	elif event is InputEventMouseMotion and _dragging:
		_handle_drag((event as InputEventMouseMotion).relative.x)
	elif event is InputEventScreenDrag:
		_handle_drag((event as InputEventScreenDrag).relative.x)
	elif event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if not ke.pressed or ke.echo:
			return
		var k: int = ke.keycode
		if k == KEY_TAB:
			_skin_idx = (_skin_idx + 1) % SKINS.size()
			_rig.set_skin(SKINS[_skin_idx])
		elif k >= KEY_1 and k <= KEY_8:
			_rig.face_dir(PixelKitRig.DIRS[k - KEY_1])
		elif k == KEY_MINUS:
			_rig.playback_speed = maxf(0.25, _rig.playback_speed - 0.25)
		elif k == KEY_EQUAL:
			_rig.playback_speed = minf(2.0, _rig.playback_speed + 0.25)
		elif k == KEY_SPACE:
			_rig.play("idle")
		elif k == KEY_Q:
			_rig.play("jab")
		elif k == KEY_E:
			_rig.play("cross")
		elif k == KEY_R:
			_rig.play("uppercut")
		elif k == KEY_F:
			_rig.play("kick")
		elif k == KEY_C:
			_rig.play("chop")
		_update_hud()


func _handle_drag(dx: float) -> void:
	_drag_accum += dx
	if absf(_drag_accum) >= 24.0:
		_rig.rotate_step(-1 if _drag_accum > 0.0 else 1)
		_drag_accum = 0.0
		_update_hud()


func _process(_delta: float) -> void:
	if _rig.is_action_looping():
		var v: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		if v.length() > 0.1:
			_rig.face_vec(v)
			_rig.play("run" if Input.is_physical_key_pressed(KEY_SHIFT) else "walk")
		elif _rig.current_action != "idle":
			_rig.play("idle")
	_update_hud()


func _update_hud() -> void:
	_hud.text = "PixelKitRig | %s | %s / %s / f%d | %.2fx\nTab: ganti karakter | Panah+Shift: jalan/lari | Drag: putar | Q/E/R/F/C: jab/cross/upper/kick/chop" % [_rig.skin.to_upper(), _rig.current_dir, _rig.current_action, _rig.current_frame, _rig.playback_speed]
