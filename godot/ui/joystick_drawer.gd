class_name JoystickDrawer
extends Control
## Joystick sentuh kompas kayu & perkamen bergaya Art Bible:
## meredup lembut saat diam, menyala emas dengan 4 takik arah kompas (U/S/B/T) & pencahayaan kiri-atas saat aktif.

const COL_OUTLINE: Color = Color(0.137, 0.110, 0.102, 1.0)
const COL_WOOD_BASE: Color = Color(0.318, 0.259, 0.333, 1.0)
const COL_WOOD_HI: Color = Color(0.569, 0.486, 0.573, 1.0)
const COL_WOOD_SH: Color = Color(0.227, 0.180, 0.251, 1.0)
const COL_PARCH: Color = Color(0.910, 0.835, 0.710, 1.0)
const COL_PARCH_HI: Color = Color(0.969, 0.933, 0.847, 1.0)
const COL_BRASS: Color = Color(0.91, 0.725, 0.431, 1.0)
const COL_NOTCH_ON: Color = Color(1.0, 0.90, 0.56, 1.0)
const NOTCH_DIRS: PackedVector2Array = [
	Vector2(0.0, -1.0),
	Vector2(0.0, 1.0),
	Vector2(-1.0, 0.0),
	Vector2(1.0, 0.0),
]
const NOTCH_SIZES: PackedVector2Array = [
	Vector2(2.0, 3.0),
	Vector2(2.0, 3.0),
	Vector2(3.0, 2.0),
	Vector2(3.0, 2.0),
]


func _with_alpha(col: Color, mult: float) -> Color:
	return Color(col.r, col.g, col.b, clampf(col.a * mult, 0.0, 1.0))


func _draw() -> void:
	var center: Vector2 = (size * 0.5).floor()
	var parent_tc: TouchControls = get_parent() as TouchControls
	var active: bool = parent_tc != null and parent_tc.is_joystick_active()
	var a_mult: float = 1.0 if active else 0.72
	var knob_off: Vector2 = parent_tc._knob_offset if parent_tc != null else Vector2.ZERO

	# Dasar kompas semi-transparan & cincin bezel kayu dengan sorot kiri-atas (Art Bible).
	draw_circle(center, 28.0, _with_alpha(COL_OUTLINE, 0.30 * a_mult))
	draw_arc(center, 29.0, 0.0, TAU, 32, _with_alpha(COL_OUTLINE, 0.88 * a_mult), 1.0)
	draw_arc(center, 27.0, 0.0, TAU, 32, _with_alpha(COL_WOOD_BASE, 0.92 * a_mult), 3.0)
	draw_arc(center, 27.5, PI * 0.80, PI * 1.70, 18, _with_alpha(COL_WOOD_HI, 0.90 * a_mult), 1.0)
	draw_arc(center, 26.5, -PI * 0.20, PI * 0.70, 18, _with_alpha(COL_WOOD_SH, 0.90 * a_mult), 1.0)
	draw_arc(center, 25.0, 0.0, TAU, 32, _with_alpha(COL_OUTLINE, 0.68 * a_mult), 1.0)

	if active:
		draw_arc(center, 24.0, 0.0, TAU, 32, Color(0.94, 0.76, 0.443, 0.90), 1.0)

	# 4 takik kompas (Utara, Selatan, Barat, Timur) di radius 21..23 px.
	var norm: Vector2 = knob_off / maxf(1.0, TouchControls.JOY_RADIUS)
	var dim_col: Color = _with_alpha(COL_PARCH, 0.55 * a_mult)
	for i: int in 4:
		var dv: Vector2 = NOTCH_DIRS[i]
		var rsz: Vector2 = NOTCH_SIZES[i]
		var lit: bool = false
		if active:
			if i == 0:
				lit = norm.y < -TouchControls.DEADZONE
			elif i == 1:
				lit = norm.y > TouchControls.DEADZONE
			elif i == 2:
				lit = norm.x < -TouchControls.DEADZONE
			else:
				lit = norm.x > TouchControls.DEADZONE
		var n_pos: Vector2 = (center + dv * 22.0 - rsz * 0.5).floor()
		draw_rect(Rect2(n_pos, rsz), COL_NOTCH_ON if lit else dim_col)

	var knob_pos: Vector2 = (center + knob_off).floor()
	if active and knob_off.length() > 3.0:
		draw_line(center, knob_pos, Color(0.94, 0.76, 0.443, 0.45), 1.0)

	# Kenop perkamen berbingkai gelap + sorot kiri-atas + paku kuningan di tengah.
	draw_circle(knob_pos, 11.0, _with_alpha(COL_OUTLINE, 0.92 * a_mult))
	draw_circle(knob_pos, 10.0, _with_alpha(COL_PARCH, 0.96 * a_mult))
	draw_circle(knob_pos + Vector2(-2.0, -2.0), 3.0, _with_alpha(COL_PARCH_HI, 0.94 * a_mult))
	draw_rect(Rect2(knob_pos.x - 1.0, knob_pos.y - 1.0, 2.0, 2.0), _with_alpha(COL_BRASS, a_mult))
