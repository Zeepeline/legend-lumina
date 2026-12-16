@tool
class_name GrimoireCard
extends PanelContainer
## Kartu perkamen cat-air bergaya Cozy Fantasy Storybook:
## tepi kertas bertakik (*deckled notches*), border tinta arang bergelombang di sisi dalam,
## serat kertas cat air hangat, serta helper ikon mengambang & pil kategori botani.

@export var highlighted: bool = false:
	set(value):
		if highlighted != value:
			highlighted = value
			_sync_card_style()
			queue_redraw()
@export var card_tone: StringName = &"vellum":
	set(value):
		if card_tone != value:
			card_tone = value
			_sync_card_style()
			queue_redraw()
@export var ink_seed: int = 17:
	set(value):
		if ink_seed != value:
			ink_seed = value
			_sync_card_style()
			queue_redraw()
@export var corner_radius: float = 4.5:
	set(value):
		if not is_equal_approx(corner_radius, value):
			corner_radius = value
			_sync_card_style()
			queue_redraw()

var _pad_sb: StyleBoxEmpty = null
var _sb_card: StorybookStyleBox = null


func _init() -> void:
	_pad_sb = StyleBoxEmpty.new()
	_pad_sb.content_margin_left = 11.0
	_pad_sb.content_margin_right = 9.0
	_pad_sb.content_margin_top = 7.0
	_pad_sb.content_margin_bottom = 7.0
	add_theme_stylebox_override(&"panel", _pad_sb)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sb_card = StorybookStyleBox.create(&"card", ink_seed, Color(-1.0, 0.0, 0.0, 1.0), true)
	_sync_card_style()


func _sync_card_style() -> void:
	if _sb_card == null:
		return
	if highlighted or card_tone == &"sage":
		_sb_card.variant = &"card_sage"
	elif card_tone == &"warm":
		_sb_card.variant = &"card_warm"
	else:
		_sb_card.variant = &"card"
	_sb_card.ink_seed = ink_seed
	_sb_card.corner_radius = corner_radius
	_sb_card.use_notches = true


func set_card_padding(pad_x: float, pad_y: float) -> void:
	if _pad_sb == null:
		return
	_pad_sb.content_margin_left = maxf(pad_x, 11.0)
	_pad_sb.content_margin_right = maxf(pad_x, 8.5)
	_pad_sb.content_margin_top = maxf(pad_y, 6.5)
	_pad_sb.content_margin_bottom = maxf(pad_y, 6.5)


func set_highlighted(on: bool) -> void:
	highlighted = on


func _draw() -> void:
	if size.x < 8.0 or size.y < 8.0:
		return
	if _sb_card == null:
		_sb_card = StorybookStyleBox.create(&"card", ink_seed, Color(-1.0, 0.0, 0.0, 1.0), true)
	_sync_card_style()
	draw_style_box(_sb_card, Rect2(Vector2.ZERO, size))


## Membuat pil kategori membulat bertepi tinta tangan ala tag buku cerita pada referensi.
static func make_tag_pill(text: String, tone: StringName = &"sage") -> PanelContainer:
	var pill: PanelContainer = PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var pill_col: Color = Color(0.675, 0.728, 0.445, 1.0)
	var edge_col: Color = Color(0.390, 0.450, 0.195, 0.24)
	var txt_col: Color = Color(0.137, 0.110, 0.102, 1.0)
	match tone:
		&"sage":
			pill_col = Color(0.675, 0.728, 0.445, 1.0)
			edge_col = Color(0.390, 0.450, 0.195, 0.24)
		&"lavender":
			pill_col = Color(0.755, 0.675, 0.790, 1.0)
			edge_col = Color(0.450, 0.365, 0.495, 0.24)
		&"coral":
			pill_col = Color(0.865, 0.560, 0.485, 1.0)
			edge_col = Color(0.560, 0.280, 0.220, 0.24)
		&"gold":
			pill_col = Color(0.905, 0.795, 0.520, 1.0)
			edge_col = Color(0.580, 0.445, 0.195, 0.24)
		&"mist":
			pill_col = Color(0.655, 0.768, 0.832, 1.0)
			edge_col = Color(0.340, 0.470, 0.560, 0.24)
		&"plum":
			pill_col = Color(0.215, 0.325, 0.355, 1.0)
			edge_col = Color(0.105, 0.180, 0.205, 0.30)
			txt_col = Color(0.969, 0.933, 0.847, 1.0)
		_:
			pass

	var sb: StorybookStyleBox = StorybookStyleBox.create(&"pill", absi(text.hash()) % 97 + 13, pill_col, false)
	sb.edge_color = edge_col
	sb.rim_color = pill_col.darkened(0.12)
	sb.ink_color = Color(0.137, 0.110, 0.102, 0.92)
	sb.inner_ink_color = Color(0.955, 0.910, 0.825, 0.36) if tone == &"plum" else Color(0.137, 0.110, 0.102, 0.26)
	sb.corner_radius = 3.6
	sb.wobble_amp = 0.38
	sb.draw_shadow = false
	sb.content_margin_left = 6.5
	sb.content_margin_right = 6.5
	sb.content_margin_top = 1.5
	sb.content_margin_bottom = 1.5
	pill.add_theme_stylebox_override(&"panel", sb)

	var lbl: Label = Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.theme_type_variation = &"HeadLabel"
	lbl.add_theme_font_size_override(&"font_size", 7)
	lbl.add_theme_color_override(&"font_color", txt_col)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(lbl)
	return pill


## Membuat wadah ikon mengambang langsung di atas kertas tanpa bingkai kotak.
static func make_floating_icon(tex: Texture2D, icon_size: Vector2 = Vector2(20, 20), tint: Color = Color.WHITE) -> Control:
	var holder: CenterContainer = CenterContainer.new()
	holder.custom_minimum_size = icon_size + Vector2(6.0, 4.0)
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var ic: TextureRect = TextureRect.new()
	ic.texture = tex
	ic.modulate = tint
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = icon_size
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(ic)
	return holder
