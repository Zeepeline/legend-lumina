@tool
class_name GrimoireDottedRule
extends Control
## Garis pemisah titik tinta tangan (*hand-inked dotted ink divider*) ala buku cerita bergambar.

@export var dot_color: Color = Color(0.137, 0.110, 0.102, 0.80):
	set(value):
		dot_color = value
		queue_redraw()
@export var dot_seed: int = 11:
	set(value):
		dot_seed = value
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(0.0, 5.0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var w: float = size.x
	var cy: float = size.y * 0.5
	if w < 8.0:
		return
	var x: float = 3.0
	var idx: int = 0
	while x <= w - 3.0:
		var jitter: float = sin(float(idx * 17 + dot_seed * 7)) * 0.15
		var alpha_mod: float = 0.68 + 0.27 * absf(cos(float(idx * 13 + dot_seed)))
		var rad: float = 0.41 + 0.08 * absf(sin(float(idx * 19 + dot_seed)))
		var col: Color = Color(dot_color.r, dot_color.g, dot_color.b, dot_color.a * alpha_mod)
		draw_circle(Vector2(x, cy + jitter), rad, col)
		x += 2.15 + 0.12 * sin(float(idx * 23 + dot_seed))
		idx += 1
