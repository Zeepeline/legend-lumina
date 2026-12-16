class_name DamageNumber
extends Node2D
## Angka damage/heal/MP/crit/level-up piksel tajam dengan anti-tumpuk horizontal otomatis.
## 100% kompatibel mundur dengan `DamageNumber.spawn(parent, world_pos, text_val, color)`.

const STAGGER_OFFSETS: Array[Vector2] = [
	Vector2(0.0, 0.0),
	Vector2(-12.0, -6.0),
	Vector2(14.0, -4.0),
	Vector2(-16.0, -16.0),
	Vector2(18.0, -14.0),
	Vector2(0.0, -18.0),
]

static var _recent_slots: Array[Dictionary] = []

var _style: StringName = &"normal"
var _accent_color: Color = Color(1.0, 0.94, 0.42, 1.0)
var _star_span_x: float = 16.0


static func _allocate_stagger_offset(world_pos: Vector2) -> Vector2:
	var now_ms: int = Time.get_ticks_msec()
	var i: int = _recent_slots.size() - 1
	while i >= 0:
		if now_ms - int(_recent_slots[i]["t"]) > 340:
			_recent_slots.remove_at(i)
		i -= 1
	var used_mask: int = 0
	for rec: Dictionary in _recent_slots:
		var rp: Vector2 = rec["pos"] as Vector2
		if rp.distance_squared_to(world_pos) <= 26.0 * 26.0:
			used_mask |= (1 << int(rec["slot"]))
	var chosen_slot: int = 0
	for s_i: int in STAGGER_OFFSETS.size():
		if (used_mask & (1 << s_i)) == 0:
			chosen_slot = s_i
			break
	_recent_slots.append({"pos": world_pos, "t": now_ms, "slot": chosen_slot})
	if _recent_slots.size() > 12:
		_recent_slots.pop_front()
	return STAGGER_OFFSETS[chosen_slot]


static func clear_recent_slots() -> void:
	_recent_slots.clear()


static func spawn(parent: Node, world_pos: Vector2, text_val: String, color: Color = Color.WHITE) -> void:
	spawn_styled(parent, world_pos, text_val, &"normal", color)


static func spawn_styled(
	parent: Node,
	world_pos: Vector2,
	text_val: String,
	style: StringName = &"normal",
	custom_color: Color = Color.TRANSPARENT
) -> DamageNumber:
	if parent == null:
		return null
	var popup: DamageNumber = DamageNumber.new()
	popup._style = style
	popup.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	popup.z_index = 32 if (style == &"crit" or style == &"level_up") else 30

	var stagger: Vector2 = _allocate_stagger_offset(world_pos)
	var style_bias: Vector2 = Vector2(10.0, -4.0) if style == &"mp" else (Vector2(0.0, -6.0) if style == &"level_up" else Vector2.ZERO)
	popup.position = Vector2(roundf(world_pos.x + stagger.x + style_bias.x), roundf(world_pos.y - 24.0 + stagger.y + style_bias.y))

	var col: Color = custom_color
	if col.a <= 0.01:
		match style:
			&"crit":
				col = Color(1.0, 0.90, 0.28, 1.0)
			&"heal":
				col = Color(0.68, 1.0, 0.72, 1.0)
			&"mp":
				col = Color(0.62, 0.94, 1.0, 1.0)
			&"player_hit":
				col = Color(1.0, 0.42, 0.38, 1.0)
			&"level_up":
				col = Color(1.0, 0.96, 0.56, 1.0)
			_:
				col = Color.WHITE
	else:
		# Pastikan teks melayang (termasuk jurus/charge) selalu terbaca kontras di atas rumput terang.
		var lum: float = col.r * 0.299 + col.g * 0.587 + col.b * 0.114
		if lum < 0.72:
			col = col.lightened(clampf((0.78 - lum) * 1.15, 0.22, 0.55))
	popup._accent_color = col
	popup._star_span_x = maxf(16.0, float(text_val.length()) * 3.6 + 6.0)

	var outline_col: Color = Color(0.06, 0.03, 0.05, 0.96)
	var min_w: float = maxf(72.0, float(text_val.length()) * 7.5 + 16.0)
	var half_w: float = floorf(min_w * 0.5)
	for off: Vector2 in [Vector2(-1.0, 0.0), Vector2(1.0, 0.0), Vector2(0.0, -1.0), Vector2(0.0, 1.0), Vector2(1.0, 1.0)]:
		var olbl: Label = Label.new()
		olbl.text = text_val
		olbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		olbl.position = Vector2(-half_w, -8.0) + off
		olbl.custom_minimum_size = Vector2(min_w, 16.0)
		olbl.add_theme_font_size_override(&"font_size", 10)
		olbl.add_theme_color_override(&"font_color", outline_col)
		popup.add_child(olbl)

	var lbl: Label = Label.new()
	lbl.name = "NumLabel"
	lbl.text = text_val
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.position = Vector2(-half_w, -8.0)
	lbl.custom_minimum_size = Vector2(min_w, 16.0)
	lbl.add_theme_font_size_override(&"font_size", 10)
	lbl.add_theme_color_override(&"font_color", col)
	popup.add_child(lbl)
	parent.add_child(popup)
	popup.queue_redraw()

	var dur: float = 0.85 if style == &"level_up" else (0.68 if style == &"crit" else 0.56)
	var rise_px: float = 28.0 if style == &"level_up" else (24.0 if (style == &"heal" or style == &"crit") else 20.0)
	var fade_delay: float = 0.36 if style == &"level_up" else (0.26 if style == &"crit" else 0.18)

	var tw: Tween = popup.create_tween().set_parallel(true)
	tw.set_ignore_time_scale(true)
	tw.tween_property(popup, "position:y", popup.position.y - rise_px, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(popup, "modulate:a", 0.0, dur - fade_delay).set_delay(fade_delay)

	if style == &"crit":
		popup.scale = Vector2(1.42, 1.42)
		tw.tween_property(popup, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	elif style == &"level_up":
		popup.scale = Vector2(1.50, 1.50)
		tw.tween_property(popup, "scale", Vector2(1.15, 1.15), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	elif style == &"player_hit":
		var base_x: float = popup.position.x
		var shake_tw: Tween = popup.create_tween()
		shake_tw.set_ignore_time_scale(true)
		shake_tw.tween_property(popup, "position:x", base_x - 2.5, 0.03)
		shake_tw.tween_property(popup, "position:x", base_x + 2.5, 0.04)
		shake_tw.tween_property(popup, "position:x", base_x - 1.5, 0.03)
		shake_tw.tween_property(popup, "position:x", base_x, 0.03)
	else:
		popup.scale = Vector2(1.12, 1.12)
		tw.tween_property(popup, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	tw.chain().tween_callback(popup.queue_free)
	return popup


func _draw() -> void:
	if _style == &"crit":
		# Kilau bintang 4-ujung piksel tajam mengapit sisi luar angka Kritikal (adaptif panjang teks)
		ExplorationJuiceFx.draw_pixel_star(self, Vector2(_star_span_x, -6.0), 2, Color(1.0, 0.94, 0.44, 0.96), Color.WHITE)
		ExplorationJuiceFx.draw_pixel_star(self, Vector2(-_star_span_x, -4.0), 1, Color(1.0, 0.88, 0.34, 0.88), Color.WHITE)
	elif _style == &"level_up":
		var lx: float = maxf(22.0, _star_span_x)
		ExplorationJuiceFx.draw_pixel_star(self, Vector2(-lx, -5.0), 2, Color(1.0, 0.96, 0.56, 0.98), Color.WHITE)
		ExplorationJuiceFx.draw_pixel_star(self, Vector2(lx, -5.0), 2, Color(1.0, 0.96, 0.56, 0.98), Color.WHITE)
