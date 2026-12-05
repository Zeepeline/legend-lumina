@tool
class_name StorybookStyleBox
extends StyleBox
## StyleBox hand-drawn bergaya Cozy Fantasy Storybook / Jurnal Bergambar:
## permukaan kertas perkamen cat air bertekstur, border tinta arang (#231c1a) bergelombang organik,
## takik tepi kertas (*deckled notches*), dan bingkai ganda halaman buku (0 #000000).

const PAPER_TEX: CanvasTexture = preload("res://ui/theme/storybook_paper_canvas_tex.tres")
const COL_INK_DEFAULT: Color = Color(0.137, 0.110, 0.102, 0.94)
const COL_PAPER_OUTER_INK: Color = Color(0.240, 0.180, 0.145, 0.56)
const COL_WARM_SHADOW: Color = Color(0.145, 0.102, 0.086, 1.0)
const COL_CREAM_LINE: Color = Color(0.945, 0.875, 0.735, 1.0)

@export var variant: StringName = &"card":
	set(value):
		variant = value
		emit_changed()
@export var use_custom_colors: bool = false:
	set(value):
		use_custom_colors = value
		emit_changed()
@export var fill_color: Color = Color(0.975, 0.935, 0.865, 1.0):
	set(value):
		fill_color = value
		emit_changed()
@export var rim_color: Color = Color(0.845, 0.725, 0.565, 1.0):
	set(value):
		rim_color = value
		emit_changed()
@export var edge_color: Color = Color(0.620, 0.455, 0.285, 0.20):
	set(value):
		edge_color = value
		emit_changed()
@export var ink_color: Color = COL_INK_DEFAULT:
	set(value):
		ink_color = value
		emit_changed()
@export var inner_ink_color: Color = Color(0.137, 0.110, 0.102, 0.86):
	set(value):
		inner_ink_color = value
		emit_changed()
@export var corner_radius: float = 5.0:
	set(value):
		corner_radius = value
		emit_changed()
@export var wobble_amp: float = 0.54:
	set(value):
		wobble_amp = value
		emit_changed()
@export var ink_seed: int = 17:
	set(value):
		ink_seed = value
		emit_changed()
@export var draw_shadow: bool = true:
	set(value):
		draw_shadow = value
		emit_changed()
@export var use_notches: bool = false:
	set(value):
		use_notches = value
		emit_changed()
@export var flat_bottom: bool = false:
	set(value):
		flat_bottom = value
		emit_changed()


static func create(
	p_variant: StringName,
	p_seed: int = 17,
	p_custom_fill: Color = Color(-1.0, 0.0, 0.0, 1.0),
	p_notches: bool = false
) -> StorybookStyleBox:
	var sb: StorybookStyleBox = StorybookStyleBox.new()
	sb.variant = p_variant
	sb.ink_seed = p_seed
	sb.use_notches = p_notches
	if p_custom_fill.r >= 0.0:
		sb.use_custom_colors = true
		sb.fill_color = p_custom_fill
	return sb


func _get_draw_rect(rect: Rect2) -> Rect2:
	return rect.grow_individual(1.5, 1.5, 3.0, 3.5)


func _resolve_colors() -> Dictionary:
	var base_fill: Color = fill_color
	var rim_col: Color = rim_color
	var edge_col: Color = edge_color
	var ink_col: Color = ink_color
	var inner_col: Color = inner_ink_color
	if use_custom_colors:
		return {
			"fill": base_fill,
			"rim": rim_col,
			"edge": edge_col,
			"ink": ink_col,
			"inner": inner_col,
		}
	match variant:
		&"main_frame":
			base_fill = Color(0.995, 0.962, 0.896, 1.0)
			rim_col = Color(0.810, 0.680, 0.510, 1.0)
			edge_col = Color(0.625, 0.455, 0.275, 0.22)
			ink_col = Color(0.137, 0.110, 0.102, 0.94)
			inner_col = Color(0.137, 0.110, 0.102, 0.82)
		&"card_warm":
			base_fill = Color(0.918, 0.858, 0.768, 1.0)
			rim_col = Color(0.820, 0.735, 0.610, 1.0)
			edge_col = Color(0.580, 0.425, 0.255, 0.20)
			ink_col = Color(0.137, 0.110, 0.102, 0.92)
			inner_col = Color(0.137, 0.110, 0.102, 0.86)
		&"card_sage":
			base_fill = Color(0.842, 0.900, 0.688, 1.0)
			rim_col = Color(0.760, 0.825, 0.585, 1.0)
			edge_col = Color(0.420, 0.495, 0.220, 0.22)
			ink_col = Color(0.137, 0.110, 0.102, 0.92)
			inner_col = Color(0.137, 0.110, 0.102, 0.88)
		&"button":
			base_fill = Color(0.898, 0.835, 0.722, 1.0)
			rim_col = Color(0.796, 0.718, 0.592, 1.0)
			edge_col = Color(0.575, 0.440, 0.285, 0.24)
			ink_col = Color(0.137, 0.110, 0.102, 0.94)
			inner_col = Color(0.985, 0.955, 0.890, 0.58)
		&"button_hover":
			base_fill = Color(0.935, 0.890, 0.775, 1.0)
			rim_col = Color(0.760, 0.805, 0.555, 1.0)
			edge_col = Color(0.495, 0.575, 0.285, 0.28)
			ink_col = Color(0.137, 0.110, 0.102, 0.96)
			inner_col = Color(0.985, 0.945, 0.780, 0.72)
		&"button_pressed":
			base_fill = Color(0.804, 0.725, 0.600, 1.0)
			rim_col = Color(0.690, 0.604, 0.478, 1.0)
			edge_col = Color(0.460, 0.345, 0.215, 0.28)
			ink_col = Color(0.137, 0.110, 0.102, 0.96)
			inner_col = Color(0.420, 0.310, 0.200, 0.32)
		&"button_disabled":
			base_fill = Color(0.875, 0.840, 0.775, 0.92)
			rim_col = Color(0.790, 0.750, 0.680, 0.90)
			edge_col = Color(0.550, 0.495, 0.415, 0.14)
			ink_col = Color(0.137, 0.110, 0.102, 0.55)
			inner_col = Color(0.950, 0.920, 0.865, 0.32)
		&"button_primary":
			base_fill = Color(0.298, 0.424, 0.271, 1.0)
			rim_col = Color(0.224, 0.333, 0.204, 1.0)
			edge_col = Color(0.137, 0.224, 0.122, 0.32)
			ink_col = Color(0.137, 0.110, 0.102, 0.95)
			inner_col = Color(0.955, 0.910, 0.765, 0.48)
		&"button_primary_hover":
			base_fill = Color(0.365, 0.506, 0.329, 1.0)
			rim_col = Color(0.275, 0.396, 0.247, 1.0)
			edge_col = Color(0.945, 0.855, 0.540, 0.45)
			ink_col = Color(0.137, 0.110, 0.102, 0.96)
			inner_col = Color(0.975, 0.910, 0.650, 0.72)
		&"button_primary_pressed":
			base_fill = Color(0.231, 0.341, 0.212, 1.0)
			rim_col = Color(0.176, 0.267, 0.161, 1.0)
			edge_col = Color(0.110, 0.180, 0.098, 0.34)
			ink_col = Color(0.137, 0.110, 0.102, 0.96)
			inner_col = Color(0.930, 0.835, 0.520, 0.52)
		&"button_primary_disabled":
			base_fill = Color(0.360, 0.420, 0.355, 0.94)
			rim_col = Color(0.285, 0.340, 0.282, 0.92)
			edge_col = Color(0.180, 0.235, 0.180, 0.20)
			ink_col = Color(0.137, 0.110, 0.102, 0.72)
			inner_col = Color(0.880, 0.870, 0.815, 0.30)
		&"plank":
			base_fill = Color(0.184, 0.286, 0.318, 1.0)
			rim_col = Color(0.137, 0.220, 0.247, 1.0)
			edge_col = Color(0.086, 0.145, 0.172, 0.30)
			ink_col = Color(0.118, 0.102, 0.098, 0.96)
			inner_col = Color(0.945, 0.875, 0.722, 0.68)
		&"tab_on":
			base_fill = Color(0.688, 0.745, 0.460, 1.0)
			rim_col = Color(0.575, 0.635, 0.360, 1.0)
			edge_col = Color(0.415, 0.475, 0.215, 0.24)
			ink_col = Color(0.137, 0.110, 0.102, 0.95)
			inner_col = Color(0.955, 0.910, 0.785, 0.48)
		&"tab_off":
			base_fill = Color(0.735, 0.655, 0.772, 1.0)
			rim_col = Color(0.615, 0.535, 0.655, 1.0)
			edge_col = Color(0.450, 0.365, 0.495, 0.22)
			ink_col = Color(0.137, 0.110, 0.102, 0.93)
			inner_col = Color(0.950, 0.900, 0.835, 0.34)
		&"pill":
			base_fill = Color(0.675, 0.728, 0.445, 1.0)
			rim_col = Color(0.560, 0.615, 0.345, 1.0)
			edge_col = Color(0.380, 0.440, 0.190, 0.22)
			ink_col = Color(0.137, 0.110, 0.102, 0.92)
			inner_col = Color(0.137, 0.110, 0.102, 0.30)
		&"slot":
			base_fill = Color(0.958, 0.908, 0.822, 1.0)
			rim_col = Color(0.840, 0.760, 0.640, 1.0)
			edge_col = Color(0.580, 0.425, 0.255, 0.22)
			ink_col = Color(0.137, 0.110, 0.102, 0.92)
			inner_col = Color(0.137, 0.110, 0.102, 0.42)
		&"slot_sel":
			base_fill = Color(0.818, 0.882, 0.630, 1.0)
			rim_col = Color(0.680, 0.750, 0.480, 1.0)
			edge_col = Color(0.390, 0.480, 0.200, 0.26)
			ink_col = Color(0.137, 0.110, 0.102, 0.94)
			inner_col = Color(0.955, 0.910, 0.750, 0.72)
		&"slot_plum":
			base_fill = Color(0.208, 0.314, 0.345, 1.0)
			rim_col = Color(0.149, 0.235, 0.263, 1.0)
			edge_col = Color(0.094, 0.157, 0.180, 0.30)
			ink_col = Color(0.118, 0.102, 0.098, 0.96)
			inner_col = Color(0.945, 0.875, 0.722, 0.78)
		&"slot_moss":
			base_fill = Color(0.290, 0.405, 0.245, 1.0)
			rim_col = Color(0.220, 0.320, 0.185, 1.0)
			edge_col = Color(0.140, 0.215, 0.105, 0.30)
			ink_col = Color(0.118, 0.102, 0.098, 0.96)
			inner_col = Color(0.965, 0.900, 0.665, 0.88)
		&"hud_dark":
			base_fill = Color(0.153, 0.239, 0.267, 0.97)
			rim_col = Color(0.114, 0.184, 0.208, 0.97)
			edge_col = Color(0.075, 0.130, 0.155, 0.34)
			ink_col = Color(0.118, 0.102, 0.098, 0.96)
			inner_col = Color(0.945, 0.875, 0.722, 0.78)
		&"hud_pill":
			base_fill = Color(0.755, 0.680, 0.790, 1.0)
			rim_col = Color(0.640, 0.560, 0.680, 1.0)
			edge_col = Color(0.450, 0.365, 0.495, 0.24)
			ink_col = Color(0.137, 0.110, 0.102, 0.94)
			inner_col = Color(0.955, 0.905, 0.825, 0.46)
		&"scroll_track":
			base_fill = Color(0.855, 0.780, 0.655, 1.0)
			rim_col = Color(0.780, 0.690, 0.560, 1.0)
			edge_col = Color(0.560, 0.420, 0.260, 0.20)
			ink_col = Color(0.137, 0.110, 0.102, 0.55)
			inner_col = Color(0.137, 0.110, 0.102, 0.30)
		&"scroll_grabber":
			base_fill = Color(0.245, 0.355, 0.382, 1.0)
			rim_col = Color(0.185, 0.275, 0.302, 1.0)
			edge_col = Color(0.110, 0.175, 0.200, 0.28)
			ink_col = Color(0.137, 0.110, 0.102, 0.92)
			inner_col = Color(0.945, 0.875, 0.722, 0.44)
		_:
			# &"card" bawaan
			base_fill = Color(0.975, 0.935, 0.865, 1.0)
			rim_col = Color(0.875, 0.798, 0.675, 1.0)
			edge_col = Color(0.620, 0.455, 0.285, 0.21)
			ink_col = Color(0.137, 0.110, 0.102, 0.92)
			inner_col = Color(0.137, 0.110, 0.102, 0.86)
	return {
		"fill": base_fill,
		"rim": rim_col,
		"edge": edge_col,
		"ink": ink_col,
		"inner": inner_col,
	}


func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	if rect.size.x < 4.0 or rect.size.y < 4.0:
		return

	var cols: Dictionary = _resolve_colors()
	var seed_val: int = absi(ink_seed * 31 + int(rect.size.x) * 7 + int(rect.size.y) * 13)
	var uv_off: Vector2 = Vector2(
		fmod(float(seed_val % 97) * 0.0137, 1.0),
		fmod(float((seed_val * 3) % 89) * 0.0173, 1.0)
	)
	var min_dim: float = minf(rect.size.x, rect.size.y)

	if variant == &"scroll_track" or variant == &"scroll_grabber":
		_draw_simple_organic_rect(to_canvas_item, rect, cols, seed_val, uv_off, min_dim)
		return

	if variant == &"main_frame":
		_draw_main_frame(to_canvas_item, rect, cols, seed_val, uv_off, min_dim)
		return

	if variant == &"card" or variant == &"card_warm" or variant == &"card_sage":
		_draw_card_frame(to_canvas_item, rect, cols, seed_val, uv_off, min_dim)
		return

	if variant == &"tab_on" or variant == &"tab_off":
		_draw_tab_frame(to_canvas_item, rect, cols, seed_val, uv_off, min_dim)
		return

	if variant == &"hud_dark" or variant == &"plank":
		_draw_bookplate_frame(to_canvas_item, rect, cols, seed_val, uv_off, min_dim)
		return

	if variant == &"slot" or variant == &"slot_sel" or variant == &"slot_plum" or variant == &"slot_moss":
		_draw_slot_frame(to_canvas_item, rect, cols, seed_val, uv_off, min_dim)
		return

	# &"button", &"button_hover", &"button_pressed", &"button_disabled", &"pill", &"hud_pill"
	_draw_tag_or_button(to_canvas_item, rect, cols, seed_val, uv_off, min_dim)


func _draw_main_frame(rid: RID, rect: Rect2, cols: Dictionary, seed_val: int, uv_off: Vector2, min_dim: float) -> void:
	var outer: Rect2 = Rect2(rect.position + Vector2(0.8, 0.8), rect.size - Vector2(2.2, 2.4))
	var r_out: float = clampf(corner_radius + 1.0, 2.5, minf(outer.size.x, outer.size.y) * 0.36)
	var w_amp: float = minf(wobble_amp * 1.08, min_dim * 0.05)

	if draw_shadow:
		_draw_shadow_poly(rid, outer, r_out, r_out, Vector2(0.9, 1.7), Color(0.145, 0.102, 0.086, 0.22), seed_val)
		_draw_shadow_poly(rid, outer, r_out, r_out, Vector2(1.7, 2.7), Color(0.145, 0.102, 0.086, 0.10), seed_val)

	# 1. Lapisan bibir kertas luar (warm tan deckled rim) + takik kertas halus di sisi atas/bawah
	var outer_pts: PackedVector2Array = _build_organic_contour(outer, r_out, r_out, w_amp, seed_val, true)
	_draw_textured_poly(rid, outer_pts, cols["rim"] as Color, 1.0 / 280.0, uv_off, outer.position)

	# 2. Lembar perkamen cat-air bagian dalam
	var inset: float = clampf(2.4, 1.2, min_dim * 0.16)
	var inner_rect: Rect2 = _inset_rect(outer, inset)
	var r_in: float = clampf(maxf(1.5, r_out - inset * 0.8), 1.5, minf(inner_rect.size.x, inner_rect.size.y) * 0.38)
	var inner_pts: PackedVector2Array = _build_organic_contour(inner_rect, r_in, r_in, w_amp * 0.92, seed_val + 97, false)
	_draw_textured_poly(rid, inner_pts, cols["fill"] as Color, 1.0 / 260.0, uv_off + Vector2(0.11, 0.07), inner_rect.position)

	# 3. Sapuan noda teh hangat di tepi dalam + bintik patina buku tua
	var edge_col: Color = cols["edge"] as Color
	var wash1: PackedVector2Array = _build_organic_contour(_inset_rect(inner_rect, 1.5), maxf(1.2, r_in - 1.2), maxf(1.2, r_in - 1.2), w_amp * 0.45, seed_val + 17, false)
	_draw_closed_stroke(rid, wash1, Color(edge_col.r, edge_col.g, edge_col.b, edge_col.a * 0.72), 4.0)
	_draw_closed_stroke(rid, wash1, Color(edge_col.r, edge_col.g, edge_col.b, edge_col.a * 0.95), 1.7)
	_draw_patina_flecks(rid, inner_rect, seed_val, 9, Color(0.32, 0.22, 0.15, 0.24))

	# 4. Garis tinta ganda tangan: garis luar sedikit lebih tebal + garis rambut dalam dengan wobble terpisah
	_draw_hand_ink_loop(rid, outer_pts, cols["ink"] as Color, 0.95, seed_val)
	_draw_hand_ink_loop(rid, inner_pts, cols["inner"] as Color, 0.72, seed_val + 97)


func _draw_card_frame(rid: RID, rect: Rect2, cols: Dictionary, seed_val: int, uv_off: Vector2, min_dim: float) -> void:
	var outer: Rect2 = Rect2(rect.position + Vector2(0.8, 0.8), rect.size - Vector2(2.0, 2.2))
	var r_out: float = clampf(corner_radius, 2.0, minf(outer.size.x, outer.size.y) * 0.42)
	var w_amp: float = minf(wobble_amp, min_dim * 0.05)

	if draw_shadow:
		_draw_shadow_poly(rid, outer, r_out, r_out, Vector2(0.75, 1.35), Color(0.145, 0.102, 0.086, 0.19), seed_val)

	# 1. Tepi luar kertas bertekstur (dengan takik kecil ala kartu referensi) + bingkai luar sepia sangat tipis
	var outer_pts: PackedVector2Array = _build_organic_contour(outer, r_out, r_out, w_amp * 0.85, seed_val, use_notches)
	_draw_textured_poly(rid, outer_pts, cols["rim"] as Color, 1.0 / 220.0, uv_off, outer.position)

	# 2. Bingkai tinta arang bergelombang khas di BAGIAN DALAM tepi kertas (meniru tepat media_1796417174950_44f84862.jpg)
	var has_dual_lip: bool = min_dim >= 22.0 and outer.size.x >= 30.0
	var inset: float = 2.05 if has_dual_lip else 0.85
	var inner_rect: Rect2 = _inset_rect(outer, inset)
	var r_in: float = clampf(maxf(1.5, r_out - inset * 0.65), 1.5, minf(inner_rect.size.x, inner_rect.size.y) * 0.42)
	var inner_pts: PackedVector2Array = _build_organic_contour(inner_rect, r_in, r_in, w_amp * 1.05, seed_val + 61, false)
	_draw_textured_poly(rid, inner_pts, cols["fill"] as Color, 1.0 / 195.0, uv_off + Vector2(0.05, 0.09), inner_rect.position)

	# 3. Sapuan noda cat air lembut di sekeliling tepi dalam + bintik patina tua
	var edge_col: Color = cols["edge"] as Color
	var wash_rect: Rect2 = _inset_rect(inner_rect, 1.1)
	if wash_rect.size.x > 6.0 and wash_rect.size.y > 6.0:
		var wash_pts: PackedVector2Array = _build_organic_contour(wash_rect, maxf(1.2, r_in - 1.0), maxf(1.2, r_in - 1.0), w_amp * 0.45, seed_val + 19, false)
		_draw_closed_stroke(rid, wash_pts, Color(edge_col.r, edge_col.g, edge_col.b, edge_col.a * 0.78), 2.5)
	_draw_patina_flecks(rid, inner_rect, seed_val + 3, 5 if min_dim >= 28.0 else 2, Color(0.28, 0.20, 0.15, 0.28))

	# 4. Garis luar lip kertas tipis + garis tinta pena tangan utama di sisi dalam
	if has_dual_lip:
		_draw_closed_stroke(rid, outer_pts, COL_PAPER_OUTER_INK, 0.56)
		_draw_hand_ink_loop(rid, inner_pts, cols["inner"] as Color, 0.94, seed_val + 61)
	else:
		_draw_hand_ink_loop(rid, outer_pts, cols["ink"] as Color, 0.90, seed_val)


func _draw_tab_frame(rid: RID, rect: Rect2, cols: Dictionary, seed_val: int, uv_off: Vector2, min_dim: float) -> void:
	var outer: Rect2 = Rect2(rect.position + Vector2(0.7, 0.7), rect.size - Vector2(1.4, 1.4))
	var r_top: float = clampf(corner_radius, 2.5, minf(outer.size.x, outer.size.y) * 0.45)
	var r_bot: float = 1.0 if flat_bottom else r_top * 0.5
	var w_amp: float = minf(wobble_amp * 0.78, min_dim * 0.04)

	var pts: PackedVector2Array = _build_organic_contour(outer, r_top, r_bot, w_amp, seed_val, false)
	_draw_textured_poly(rid, pts, cols["fill"] as Color, 1.0 / 180.0, uv_off, outer.position)

	# Sapuan bayangan lembut di tepi bawah & lipatan tab kertas
	var shade_rect: Rect2 = _inset_rect(outer, 1.0)
	if shade_rect.size.x > 6.0 and shade_rect.size.y > 4.0:
		var edge_col: Color = cols["edge"] as Color
		var shade_pts: PackedVector2Array = _build_organic_contour(shade_rect, maxf(1.5, r_top - 1.0), r_bot, w_amp * 0.4, seed_val + 11, false)
		_draw_closed_stroke(rid, shade_pts, Color(edge_col.r, edge_col.g, edge_col.b, edge_col.a), 1.6)

	var inner_hi: Color = cols["inner"] as Color
	if shade_rect.size.x > 10.0 and shade_rect.size.y > 6.0:
		_draw_top_highlight(rid, shade_rect, maxf(1.5, r_top - 1.0), inner_hi, 0.58)

	_draw_hand_ink_loop(rid, pts, cols["ink"] as Color, 0.90, seed_val)


func _draw_bookplate_frame(rid: RID, rect: Rect2, cols: Dictionary, seed_val: int, uv_off: Vector2, min_dim: float) -> void:
	var outer: Rect2 = Rect2(rect.position + Vector2(0.8, 0.8), rect.size - Vector2(2.0, 2.2))
	var r_out: float = clampf(corner_radius * 0.88, 2.2, minf(outer.size.x, outer.size.y) * 0.36)
	var w_amp: float = minf(wobble_amp * 0.80, min_dim * 0.045)

	if draw_shadow:
		_draw_shadow_poly(rid, outer, r_out, r_out, Vector2(0.8, 1.35), Color(0.110, 0.078, 0.118, 0.30), seed_val)

	var pts: PackedVector2Array = _build_organic_contour(outer, r_out, r_out, w_amp, seed_val, false)
	_draw_textured_poly(rid, pts, cols["fill"] as Color, 1.0 / 210.0, uv_off, outer.position)

	# Garis rambut krem hangat di dalam bookplate
	var in_rect: Rect2 = _inset_rect(outer, 1.85)
	if in_rect.size.x > 8.0 and in_rect.size.y > 8.0:
		var r_in: float = maxf(1.4, r_out - 1.5)
		var in_pts: PackedVector2Array = _build_organic_contour(in_rect, r_in, r_in, w_amp * 0.65, seed_val + 41, false)
		_draw_closed_stroke(rid, in_pts, cols["inner"] as Color, 0.62)

	_draw_hand_ink_loop(rid, pts, cols["ink"] as Color, 0.94, seed_val)


func _draw_slot_frame(rid: RID, rect: Rect2, cols: Dictionary, seed_val: int, uv_off: Vector2, min_dim: float) -> void:
	var outer: Rect2 = Rect2(rect.position + Vector2(0.6, 0.6), rect.size - Vector2(1.2, 1.2))
	var r_out: float = clampf(minf(corner_radius * 0.65, 3.2), 1.5, minf(outer.size.x, outer.size.y) * 0.34)
	var w_amp: float = minf(wobble_amp * 0.64, min_dim * 0.04)

	var pts: PackedVector2Array = _build_organic_contour(outer, r_out, r_out, w_amp, seed_val, false)
	_draw_textured_poly(rid, pts, cols["fill"] as Color, 1.0 / 160.0, uv_off, outer.position)

	var in_rect: Rect2 = _inset_rect(outer, 1.55)
	if in_rect.size.x > 6.0 and in_rect.size.y > 6.0:
		var edge_col: Color = cols["edge"] as Color
		var in_pts: PackedVector2Array = _build_organic_contour(in_rect, maxf(1.0, r_out - 1.2), maxf(1.0, r_out - 1.2), w_amp * 0.5, seed_val + 29, false)
		_draw_closed_stroke(rid, in_pts, edge_col, 1.6)
		_draw_closed_stroke(rid, in_pts, cols["inner"] as Color, 0.56)

	_draw_hand_ink_loop(rid, pts, cols["ink"] as Color, 0.88, seed_val)


func _draw_tag_or_button(rid: RID, rect: Rect2, cols: Dictionary, seed_val: int, uv_off: Vector2, min_dim: float) -> void:
	var is_pressed: bool = variant == &"button_pressed" or variant == &"button_primary_pressed"
	var is_disabled: bool = variant == &"button_disabled" or variant == &"button_primary_disabled"
	var off_y: float = 0.55 if is_pressed else 0.0
	var outer: Rect2 = Rect2(rect.position + Vector2(0.7, 0.7 + off_y), rect.size - Vector2(1.8, 2.0))
	var r_cap: float = 3.4 if (variant == &"pill" or variant == &"hud_pill") else 3.8
	var r_out: float = clampf(minf(corner_radius * 0.8, r_cap), 1.8, minf(outer.size.x, outer.size.y) * 0.44)
	var w_amp: float = minf(wobble_amp * 0.72, min_dim * 0.045)

	if draw_shadow and not is_pressed and not is_disabled:
		var sh_col: Color = Color(0.110, 0.078, 0.118, 0.24) if variant != &"pill" else Color(0.145, 0.102, 0.086, 0.16)
		_draw_shadow_poly(rid, outer, r_out, r_out, Vector2(0.65, 1.15), sh_col, seed_val)

	var pts: PackedVector2Array = _build_organic_contour(outer, r_out, r_out, w_amp, seed_val, false)
	_draw_textured_poly(rid, pts, cols["fill"] as Color, 1.0 / 170.0, uv_off, outer.position)

	# Sapuan watercolor tepi dalam + garis sorot atas halus
	var in_rect: Rect2 = _inset_rect(outer, 1.2)
	if in_rect.size.x > 6.0 and in_rect.size.y > 5.0:
		var edge_col: Color = cols["edge"] as Color
		var in_pts: PackedVector2Array = _build_organic_contour(in_rect, maxf(1.2, r_out - 1.0), maxf(1.2, r_out - 1.0), w_amp * 0.5, seed_val + 23, false)
		_draw_closed_stroke(rid, in_pts, edge_col, 1.5)
		if variant == &"button_hover" or variant == &"button_primary_hover":
			_draw_closed_stroke(rid, in_pts, cols["inner"] as Color, 0.62)
		elif variant == &"button" or variant == &"button_primary" or variant == &"hud_pill":
			_draw_top_highlight(rid, in_rect, maxf(1.2, r_out - 1.0), cols["inner"] as Color, 0.52)

	var stroke_w: float = 0.84 if variant == &"pill" else 0.90
	_draw_hand_ink_loop(rid, pts, cols["ink"] as Color, stroke_w, seed_val)


func _draw_simple_organic_rect(rid: RID, rect: Rect2, cols: Dictionary, seed_val: int, uv_off: Vector2, min_dim: float) -> void:
	var outer: Rect2 = Rect2(rect.position + Vector2(0.4, 0.4), rect.size - Vector2(0.8, 0.8))
	var r_out: float = clampf(min_dim * 0.42, 1.2, 3.0)
	var pts: PackedVector2Array = _build_organic_contour(outer, r_out, r_out, 0.18, seed_val, false)
	_draw_textured_poly(rid, pts, cols["fill"] as Color, 1.0 / 180.0, uv_off, outer.position)
	_draw_closed_stroke(rid, pts, cols["ink"] as Color, 0.72)


func _inset_rect(r: Rect2, amt: float) -> Rect2:
	return Rect2(
		r.position + Vector2(amt, amt),
		Vector2(maxf(2.0, r.size.x - amt * 2.0), maxf(2.0, r.size.y - amt * 2.0))
	)


func _build_organic_contour(
	rect: Rect2,
	r_top: float,
	r_bot: float,
	amp: float,
	seed_v: int,
	add_notches: bool
) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	var x0: float = rect.position.x
	var y0: float = rect.position.y
	var x1: float = x0 + rect.size.x
	var y1: float = y0 + rect.size.y
	var max_r: float = minf(rect.size.x, rect.size.y) * 0.46
	var rt: float = clampf(r_top, 1.0, max_r)
	var rb: float = clampf(r_bot, 0.8, max_r)

	var centers: Array[Vector2] = [
		Vector2(x0 + rt, y0 + rt),
		Vector2(x1 - rt, y0 + rt),
		Vector2(x1 - rb, y1 - rb),
		Vector2(x0 + rb, y1 - rb),
	]
	var radii: Array[float] = [rt, rt, rb, rb]
	var starts: Array[float] = [PI, -PI * 0.5, 0.0, PI * 0.5]
	var normals: Array[Vector2] = [
		Vector2(0.0, -1.0),
		Vector2(1.0, 0.0),
		Vector2(0.0, 1.0),
		Vector2(-1.0, 0.0),
	]
	var span_starts: Array[Vector2] = [
		Vector2(x0 + rt, y0),
		Vector2(x1, y0 + rt),
		Vector2(x1 - rb, y1),
		Vector2(x0, y1 - rb),
	]
	var span_ends: Array[Vector2] = [
		Vector2(x1 - rt, y0),
		Vector2(x1, y1 - rb),
		Vector2(x0 + rb, y1),
		Vector2(x0, y0 + rt),
	]

	var do_notch: bool = add_notches and rect.size.x >= 46.0 and rect.size.y >= 18.0
	var top_notch_t: float = 0.72 + float(seed_v % 9) * 0.008
	var bot_notch_t: float = 0.22 + float((seed_v * 3) % 9) * 0.008
	var sample_i: int = 0

	for c_idx: int in 4:
		var c: Vector2 = centers[c_idx]
		var rad: float = radii[c_idx]
		var a0: float = starts[c_idx]
		var c_segs: int = 4 if rad <= 2.2 else 5
		for s: int in range(c_segs + 1):
			var frac: float = float(s) / float(c_segs)
			var ang: float = a0 + (PI * 0.5) * frac
			var c_jit: float = sin(float(c_idx * 13 + s * 7 + seed_v)) * amp * 0.22 * sin(frac * PI)
			pts.append(c + Vector2(cos(ang), sin(ang)) * (rad + c_jit))

		var p_a: Vector2 = span_starts[c_idx]
		var p_b: Vector2 = span_ends[c_idx]
		var span_len: float = p_a.distance_to(p_b)
		if span_len <= 5.0:
			continue

		var nrm: Vector2 = normals[c_idx]
		var n_steps: int = clampi(int(span_len / 6.5), 2, 48)
		var notch_t: float = -1.0
		if do_notch and c_idx == 0:
			notch_t = top_notch_t
		elif do_notch and c_idx == 2:
			notch_t = bot_notch_t
		var notch_half_t: float = minf(0.06, 2.1 / maxf(span_len, 12.0))
		var notch_inserted: bool = false

		for step_i: int in range(1, n_steps):
			var t: float = float(step_i) / float(n_steps)
			if notch_t > 0.0 and not notch_inserted and t > notch_t:
				if t > notch_t + notch_half_t * 1.15:
					_append_notch(pts, p_a, p_b, nrm, notch_t, notch_half_t, 1.48)
				notch_inserted = true
			if notch_t > 0.0 and absf(t - notch_t) <= notch_half_t * 1.15:
				if not notch_inserted:
					_append_notch(pts, p_a, p_b, nrm, notch_t, notch_half_t, 1.48)
					notch_inserted = true
				sample_i += 1
				continue
			var env: float = sin(t * PI)
			var ph: float = float(seed_v % 31) * 0.37
			var trem: float = sin(t * 6.28 + ph + float(c_idx) * 1.7) * 0.58 + sin(float(sample_i) * 2.3 + ph * 1.9) * 0.42
			pts.append(p_a.lerp(p_b, t) + nrm * (trem * amp * env))
			sample_i += 1

	return pts


func _append_notch(
	pts: PackedVector2Array,
	p_a: Vector2,
	p_b: Vector2,
	out_nrm: Vector2,
	center_t: float,
	half_t: float,
	depth: float
) -> void:
	var t_l: float = maxf(0.06, center_t - half_t)
	var t_r: float = minf(0.94, center_t + half_t)
	pts.append(p_a.lerp(p_b, t_l))
	pts.append(p_a.lerp(p_b, center_t) - out_nrm * depth)
	pts.append(p_a.lerp(p_b, t_r))


func _draw_shadow_poly(
	rid: RID,
	outer: Rect2,
	r_t: float,
	r_b: float,
	offset: Vector2,
	col: Color,
	seed_v: int
) -> void:
	var sh_rect: Rect2 = Rect2(outer.position + offset, outer.size)
	var sh_pts: PackedVector2Array = _build_organic_contour(sh_rect, r_t, r_b, wobble_amp * 0.45, seed_v, false)
	var cols: PackedColorArray = PackedColorArray()
	cols.resize(sh_pts.size())
	cols.fill(col)
	RenderingServer.canvas_item_add_polygon(rid, sh_pts, cols)


func _draw_textured_poly(
	rid: RID,
	pts: PackedVector2Array,
	tint: Color,
	uv_scale: float,
	uv_off: Vector2,
	origin: Vector2
) -> void:
	if pts.size() < 3:
		return
	var cols: PackedColorArray = PackedColorArray()
	cols.resize(pts.size())
	cols.fill(tint)

	var uvs: PackedVector2Array = PackedVector2Array()
	uvs.resize(pts.size())
	for i: int in pts.size():
		uvs[i] = (pts[i] - origin) * uv_scale + uv_off

	var tex_rid: RID = PAPER_TEX.get_rid() if PAPER_TEX != null else RID()
	if Geometry2D.triangulate_polygon(pts).is_empty():
		var safe_rect: Rect2 = Rect2(origin, Vector2(8.0, 8.0))
		for p: Vector2 in pts:
			safe_rect = safe_rect.expand(p)
		RenderingServer.canvas_item_add_rect(rid, safe_rect, tint)
		return
	RenderingServer.canvas_item_add_polygon(rid, pts, cols, uvs, tex_rid)


func _draw_closed_stroke(rid: RID, pts: PackedVector2Array, col: Color, width: float) -> void:
	if pts.size() < 3 or col.a <= 0.005:
		return
	var loop: PackedVector2Array = pts.duplicate()
	loop.append(pts[0])
	RenderingServer.canvas_item_add_polyline(rid, loop, PackedColorArray([col]), width, true)


func _draw_top_highlight(rid: RID, rect: Rect2, r: float, col: Color, width: float) -> void:
	if rect.size.x < r * 2.0 + 4.0 or col.a <= 0.005:
		return
	var pts: PackedVector2Array = PackedVector2Array([
		Vector2(rect.position.x + r, rect.position.y + 0.35),
		Vector2(rect.position.x + rect.size.x * 0.5, rect.position.y + 0.15),
		Vector2(rect.end.x - r, rect.position.y + 0.35),
	])
	RenderingServer.canvas_item_add_polyline(rid, pts, PackedColorArray([col]), width, true)


func _draw_hand_ink_loop(rid: RID, pts: PackedVector2Array, col: Color, width: float, seed_v: int) -> void:
	if pts.size() < 3 or col.a <= 0.005:
		return
	var loop: PackedVector2Array = pts.duplicate()
	loop.append(pts[0])
	RenderingServer.canvas_item_add_polyline(rid, loop, PackedColorArray([col]), width, true)

	# Sapuan pena kedua lembut untuk variasi tekanan tinta (tebal-tipis alami)
	var acc_col: Color = Color(col.r, col.g, col.b, col.a * 0.34)
	var acc_loop: PackedVector2Array = PackedVector2Array()
	acc_loop.resize(loop.size())
	var off: Vector2 = Vector2(0.24, 0.28)
	for i: int in loop.size():
		var j: float = sin(float(i * 11 + seed_v * 5)) * 0.12
		acc_loop[i] = loop[i] + off + Vector2(j, -j * 0.7)
	RenderingServer.canvas_item_add_polyline(rid, acc_loop, PackedColorArray([acc_col]), width * 0.58, true)


func _draw_patina_flecks(rid: RID, rect: Rect2, seed_v: int, count: int, col: Color) -> void:
	if rect.size.x < 18.0 or rect.size.y < 14.0:
		return
	for i: int in count:
		var fx: float = rect.position.x + 5.0 + fmod(float(absi(seed_v) * 31 + i * 67), maxf(4.0, rect.size.x - 10.0))
		var fy: float = rect.position.y + 4.0 + fmod(float(absi(seed_v) * 47 + i * 41), maxf(4.0, rect.size.y - 8.0))
		var fr: float = 0.28 + 0.14 * float((i + seed_v) % 2)
		RenderingServer.canvas_item_add_circle(rid, Vector2(fx, fy), fr, col)
