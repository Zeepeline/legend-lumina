class_name HudVectorIcon
extends Control
## Ikon piksel HUD kanan atas (matahari, bulan, kompas, koin emas, botol ramuan) dari tekstur assets/art/ui/ic_*.png.
## Kompas menggambar jarum 2 px yang menunjuk ke salah satu dari 8 arah hadap pemain.

const TEX: Dictionary = {
	"sun": preload("res://assets/art/ui/ic_sun.png"),
	"moon": preload("res://assets/art/ui/ic_moon.png"),
	"compass": preload("res://assets/art/ui/ic_compass.png"),
	"coin": preload("res://assets/art/ui/ic_coin.png"),
	"potion": preload("res://assets/art/ui/ic_potion.png"),
}

@export_enum("sun", "moon", "compass", "coin", "potion", "quest_arrow") var icon_kind: String = "coin":
	set(v):
		if icon_kind != v:
			icon_kind = v
			queue_redraw()

var needle_angle: float = -PI * 0.5:
	set(v):
		if not is_equal_approx(needle_angle, v):
			needle_angle = v
			queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(7.0, 7.0)


func _draw() -> void:
	if icon_kind == "quest_arrow":
		var c_q: Vector2 = (size * 0.5).floor()
		var step_q: float = PI / 4.0
		var aq: float = roundf(needle_angle / step_q) * step_q
		var dir_q: Vector2 = Vector2(cos(aq), sin(aq))
		var perp_q: Vector2 = Vector2(-dir_q.y, dir_q.x)
		var tip: Vector2 = (c_q + dir_q * 3.0).round()
		var base_c: Vector2 = (c_q - dir_q * 2.0).round()
		var w_l: Vector2 = (c_q - dir_q * 1.0 + perp_q * 2.0).round()
		var w_r: Vector2 = (c_q - dir_q * 1.0 - perp_q * 2.0).round()
		var dark_col: Color = Color(0.14, 0.08, 0.04, 0.95)
		var gold_col: Color = Color(1.0, 0.86, 0.32, 1.0)
		draw_colored_polygon(PackedVector2Array([tip + dir_q, w_l + perp_q, base_c - dir_q, w_r - perp_q]), dark_col)
		draw_colored_polygon(PackedVector2Array([tip, w_l, base_c, w_r]), gold_col)
		draw_rect(Rect2(tip, Vector2.ONE), Color(1.0, 0.98, 0.84, 1.0))
		return
	var tex: Texture2D = TEX.get(icon_kind, null) as Texture2D
	if tex == null:
		return
	var pos: Vector2 = ((size - tex.get_size()) * 0.5).floor()
	draw_texture(tex, pos)
	if icon_kind == "compass":
		var c: Vector2 = pos + Vector2(3.0, 3.0)
		var step: float = PI / 4.0
		var a: float = roundf(needle_angle / step) * step
		var d: Vector2 = Vector2(roundf(cos(a) * 2.0), roundf(sin(a) * 2.0))
		draw_rect(Rect2(c.x + d.x, c.y + d.y, 1.0, 1.0), Color(0.639, 0.161, 0.11, 1.0))
		draw_rect(Rect2(c.x + roundf(d.x * 0.5), c.y + roundf(d.y * 0.5), 1.0, 1.0), Color(0.639, 0.161, 0.11, 1.0))
		draw_rect(Rect2(c.x, c.y, 1.0, 1.0), Color(0.024, 0.004, 0.02, 1.0))
