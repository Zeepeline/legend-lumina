class_name HudVectorIcon
extends Control
## Ikon piksel HUD kanan atas (matahari, bulan, kompas, koin emas, botol ramuan) dari tekstur assets/art/ui/ic_*.png.
## Kompas menggambar jarum 2 px yang menunjuk ke salah satu dari 8 arah hadap pemain.

const TEX: Dictionary = {
	"sun": preload("res://assets/art/ui/ivory_hud/ic_hud_sun.png"),
	"moon": preload("res://assets/art/ui/ivory_hud/ic_hud_moon.png"),
	"compass": preload("res://assets/art/ui/ic_compass.png"),
	"coin": preload("res://assets/art/ui/ivory_hud/ic_hud_coin.png"),
	"potion": preload("res://assets/art/ui/ivory_hud/ic_hud_potion.png"),
}

const ARROW_DARK_COL: Color = Color(0.14, 0.08, 0.04, 0.95)
const ARROW_GOLD_COL: Color = Color(1.0, 0.86, 0.32, 1.0)
const ARROW_TIP_COL: Color = Color(1.0, 0.98, 0.84, 1.0)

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

var _arrow_outer: PackedVector2Array = PackedVector2Array()
var _arrow_inner: PackedVector2Array = PackedVector2Array()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_arrow_outer.resize(3)
	_arrow_inner.resize(3)
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(12.0, 12.0)


func _draw() -> void:
	if icon_kind == "quest_arrow":
		if _arrow_outer.size() != 3:
			_arrow_outer.resize(3)
		if _arrow_inner.size() != 3:
			_arrow_inner.resize(3)
		var c_q: Vector2 = (size * 0.5).floor()
		var step_q: float = PI / 4.0
		var aq: float = roundf(needle_angle / step_q) * step_q
		var dir_q: Vector2 = Vector2(cos(aq), sin(aq))
		var perp_q: Vector2 = Vector2(-dir_q.y, dir_q.x)
		var tip: Vector2 = (c_q + dir_q * 3.0).round()
		var w_l: Vector2 = (c_q - dir_q * 2.0 + perp_q * 2.0).round()
		var w_r: Vector2 = (c_q - dir_q * 2.0 - perp_q * 2.0).round()
		_arrow_outer[0] = (tip + dir_q).round()
		_arrow_outer[1] = (w_l - dir_q + perp_q).round()
		_arrow_outer[2] = (w_r - dir_q - perp_q).round()
		_arrow_inner[0] = tip
		_arrow_inner[1] = w_l
		_arrow_inner[2] = w_r
		draw_colored_polygon(_arrow_outer, ARROW_DARK_COL)
		draw_colored_polygon(_arrow_inner, ARROW_GOLD_COL)
		draw_rect(Rect2(tip, Vector2.ONE), ARROW_TIP_COL)
		return
	var tex: Texture2D = TEX.get(icon_kind, null) as Texture2D
	if tex == null:
		tex = IconRegistry.for_hud(StringName(icon_kind))
	if tex == null:
		return
	var pos: Vector2 = ((size - tex.get_size()) * 0.5).floor()
	draw_texture(tex, pos)
	if icon_kind == "compass":
		var c: Vector2 = pos + (tex.get_size() * 0.5).floor()
		var step: float = PI / 4.0
		var a: float = roundf(needle_angle / step) * step
		var d: Vector2 = Vector2(roundf(cos(a) * 3.0), roundf(sin(a) * 3.0))
		draw_rect(Rect2(c.x + d.x, c.y + d.y, 1.0, 1.0), Color(0.820, 0.180, 0.180, 1.0))
		draw_rect(Rect2(c.x + roundf(d.x * 0.5), c.y + roundf(d.y * 0.5), 1.0, 1.0), Color(0.820, 0.180, 0.180, 1.0))
		draw_rect(Rect2(c.x, c.y, 1.0, 1.0), Color(0.114, 0.082, 0.098, 1.0))
