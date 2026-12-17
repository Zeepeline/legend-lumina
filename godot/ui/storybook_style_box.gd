@tool
class_name StorybookStyleBox
extends StyleBox
## StyleBox bergaya Ivory HUD (Carved Weathered Ivory Stone):
## bingkai batu gading pahat bersudut chamfer 45°, outline gelap tajam (#1d1519),
## bevel cahaya-bayangan (#ded4c0 / #bfb29e / #918186 / #78696e), balok batu sudut,
## celah batu lapuk, interior plum gelap (#3a2d34) atau perkamen gading (#ece2cc),
## serta bevel Aged Gold 5-nada (#fff3cf / #f2ca74 / #cc9341 / #8c5727 / #4f2c16)
## untuk tombol utama, tab aktif, dan slot terpilih.

const PAPER_TEX: CanvasTexture = preload("res://ui/theme/storybook_paper_canvas_tex.tres")
const TEX_PANEL_DARK: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_panel_dark.png")
const TEX_PANEL_PARCHMENT: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_panel_parchment.png")
const TEX_PORTRAIT_FRAME: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_portrait_frame.png")
const TEX_SLOT: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_slot.png")
const TEX_SLOT_SEL: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_slot_selected.png")
const TEX_SLOT_INSET: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_slot_inset.png")
const TEX_CORNER_RETICLE: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_corner_reticle.png")
const TEX_BTN_PARCH: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_btn_parchment.png")
const TEX_BTN_PARCH_H: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_btn_parchment_hover.png")
const TEX_BTN_PARCH_P: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_btn_parchment_pressed.png")
const TEX_BTN_ORNATE: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_btn_ornate.png")
const TEX_BTN_DARK_H: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_btn_hover.png")
const TEX_BTN_DARK_P: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_btn_pressed.png")
const TEX_BTN_ICON: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_btn_icon.png")
const TEX_TAB_ON: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_tab_on.png")
const TEX_TAB_OFF: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_tab_off.png")

# Palet inti Ivory_HUD (disampel langsung dari Ivory_HUD)
const COL_OUTLINE: Color = Color(0.114, 0.082, 0.098, 1.0)        # #1d1519
const COL_INNER_OUTLINE: Color = Color(0.141, 0.106, 0.125, 1.0)  # #241b20
const COL_IVORY_HI: Color = Color(0.871, 0.831, 0.753, 1.0)       # #ded4c0
const COL_IVORY_MID: Color = Color(0.749, 0.698, 0.620, 1.0)      # #bfb29e
const COL_IVORY_TAUPE: Color = Color(0.569, 0.506, 0.525, 1.0)    # #918186
const COL_IVORY_SHADE: Color = Color(0.471, 0.412, 0.431, 1.0)    # #78696e
const COL_IVORY_CRACK: Color = Color(0.365, 0.310, 0.337, 0.90)   # #5d4f56

# Palet Aged Gold 5-nada logam (specular -> hi -> mid -> shade -> crevice)
const COL_GOLD_SPEC: Color = Color(1.000, 0.953, 0.812, 1.0)      # #fff3cf
const COL_GOLD_HI: Color = Color(0.949, 0.792, 0.455, 1.0)        # #f2ca74
const COL_GOLD_MID: Color = Color(0.800, 0.576, 0.255, 1.0)       # #cc9341
const COL_GOLD_SHADE: Color = Color(0.549, 0.341, 0.153, 1.0)     # #8c5727
const COL_GOLD_CREVICE: Color = Color(0.310, 0.173, 0.086, 1.0)   # #4f2c16

const COL_PLUM_DARK: Color = Color(0.227, 0.176, 0.204, 0.97)     # #3a2d34
const COL_PLUM_RECESS: Color = Color(0.169, 0.125, 0.149, 0.85)   # #2b2026
const COL_PARCHMENT: Color = Color(0.925, 0.886, 0.800, 1.0)      # #ece2cc
const COL_PARCHMENT_WARM: Color = Color(0.894, 0.847, 0.749, 1.0) # #e4d8bf
const COL_PRIMARY_PARCH: Color = Color(0.922, 0.878, 0.784, 1.0)  # #ebe0c8
const COL_PRIMARY_PARCH_H: Color = Color(0.961, 0.929, 0.855, 1.0) # #f5edda
const COL_PRIMARY_PARCH_P: Color = Color(0.875, 0.820, 0.706, 1.0) # #dfd1b4
const COL_SHADOW: Color = Color(0.078, 0.051, 0.067, 0.55)        # #140d11 @ 55%

static var _fan_indices_3: PackedInt32Array = PackedInt32Array([0, 1, 2])
static var _fan_indices_4: PackedInt32Array = PackedInt32Array([0, 1, 2, 0, 2, 3])
static var _fan_indices_5: PackedInt32Array = PackedInt32Array([0, 1, 2, 0, 2, 3, 0, 3, 4])
static var _fan_indices_6: PackedInt32Array = PackedInt32Array([0, 1, 2, 0, 2, 3, 0, 3, 4, 0, 4, 5])
static var _fan_indices_7: PackedInt32Array = PackedInt32Array([0, 1, 2, 0, 2, 3, 0, 3, 4, 0, 4, 5, 0, 5, 6])
static var _fan_indices_8: PackedInt32Array = PackedInt32Array([0, 1, 2, 0, 2, 3, 0, 3, 4, 0, 4, 5, 0, 5, 6, 0, 6, 7])

var _poly_cols_buf: PackedColorArray = PackedColorArray()

@export var variant: StringName = &"card":
	set(value):
		if variant == value:
			return
		variant = value
		_apply_default_content_margins()
		emit_changed()
@export var use_custom_colors: bool = false:
	set(value):
		if use_custom_colors == value:
			return
		use_custom_colors = value
		emit_changed()
@export var fill_color: Color = COL_PARCHMENT:
	set(value):
		if fill_color == value:
			return
		fill_color = value
		emit_changed()
@export var rim_color: Color = COL_IVORY_MID:
	set(value):
		if rim_color == value:
			return
		rim_color = value
		emit_changed()
@export var edge_color: Color = COL_IVORY_SHADE:
	set(value):
		if edge_color == value:
			return
		edge_color = value
		emit_changed()
@export var ink_color: Color = COL_OUTLINE:
	set(value):
		if ink_color == value:
			return
		ink_color = value
		emit_changed()
@export var inner_ink_color: Color = COL_INNER_OUTLINE:
	set(value):
		if inner_ink_color == value:
			return
		inner_ink_color = value
		emit_changed()
@export var corner_radius: float = 4.0:
	set(value):
		if is_equal_approx(corner_radius, value):
			return
		corner_radius = value
		emit_changed()
@export var wobble_amp: float = 0.0:
	set(value):
		if is_equal_approx(wobble_amp, value):
			return
		wobble_amp = value
		emit_changed()
@export var ink_seed: int = 17:
	set(value):
		if ink_seed == value:
			return
		ink_seed = value
		emit_changed()
@export var draw_shadow: bool = true:
	set(value):
		if draw_shadow == value:
			return
		draw_shadow = value
		emit_changed()
@export var use_notches: bool = false:
	set(value):
		if use_notches == value:
			return
		use_notches = value
		emit_changed()
@export var flat_bottom: bool = false:
	set(value):
		if flat_bottom == value:
			return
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
	sb._apply_default_content_margins()
	return sb


## Menyetel content_margin bawaan 100% integer bulat (nol pecahan/mixel di 480x270)
## dengan ruang lega agar teks & keycap tidak pernah menyentuh bingkai border.
## content_margin_bottom dibuat 1-2px lebih besar dari top agar descender
## (g/p/y) dan baseline font piksel duduk tepat di tengah visual interior.
func _apply_default_content_margins() -> void:
	var m_left: float = -1.0
	var m_top: float = -1.0
	var m_right: float = -1.0
	var m_bottom: float = -1.0

	match variant:
		&"button", &"button_hover", &"button_disabled", \
		&"btn_parchment", &"btn_parchment_hover", &"btn_parchment_disabled", \
		&"pill_button":
			m_left = 10.0
			m_top = 3.0
			m_right = 10.0
			m_bottom = 5.0
		&"button_pressed", &"btn_parchment_pressed":
			m_left = 10.0
			m_top = 4.0
			m_right = 10.0
			m_bottom = 4.0
		&"button_primary", &"button_primary_hover", &"button_primary_disabled", \
		&"btn_ornate", &"btn_ornate_hover", &"btn_ornate_disabled", \
		&"pill_primary":
			m_left = 12.0
			m_top = 3.0
			m_right = 12.0
			m_bottom = 5.0
		&"button_primary_pressed", &"btn_ornate_pressed":
			m_left = 12.0
			m_top = 4.0
			m_right = 12.0
			m_bottom = 4.0
		&"tab_on", &"tab_off", &"tab_active", &"tab_inactive":
			m_left = 10.0
			m_top = 3.0
			m_right = 10.0
			m_bottom = 5.0
		&"slot", &"slot_sel", &"slot_plum", &"slot_moss":
			m_left = 7.0
			m_top = 3.0
			m_right = 7.0
			m_bottom = 4.0
		&"slot_inset", &"slot_reticle":
			m_left = 6.0
			m_top = 3.0
			m_right = 6.0
			m_bottom = 4.0
		&"hud_pill", &"pill":
			m_left = 8.0
			m_top = 4.0
			m_right = 8.0
			m_bottom = 5.0
		&"plank":
			m_left = 10.0
			m_top = 6.0
			m_right = 10.0
			m_bottom = 6.0
		&"hud_dark":
			m_left = 10.0
			m_top = 6.0
			m_right = 10.0
			m_bottom = 7.0
		&"card", &"card_warm", &"card_sage":
			m_left = 16.0
			m_top = 11.0
			m_right = 14.0
			m_bottom = 12.0
		&"main_frame":
			m_left = 17.0
			m_top = 12.0
			m_right = 15.0
			m_bottom = 13.0
		&"clock_ivory":
			m_left = 11.0
			m_top = 7.0
			m_right = 9.0
			m_bottom = 7.0
		_:
			return

	if content_margin_left < 0.0:
		content_margin_left = m_left
	if content_margin_top < 0.0:
		content_margin_top = m_top
	if content_margin_right < 0.0:
		content_margin_right = m_right
	if content_margin_bottom < 0.0:
		content_margin_bottom = m_bottom


func _get_draw_rect(rect: Rect2) -> Rect2:
	return rect.grow_individual(2.0, 2.0, 3.0, 3.0)


func _is_gold_rim() -> bool:
	if use_custom_colors:
		return false
	match variant:
		&"card_sage", \
		&"button_hover", &"btn_parchment_hover", \
		&"button_primary", &"btn_ornate", &"pill_primary", \
		&"button_primary_hover", &"btn_ornate_hover", \
		&"button_primary_pressed", &"btn_ornate_pressed", \
		&"button_primary_disabled", &"btn_ornate_disabled", \
		&"tab_on", &"tab_active", \
		&"slot_sel", &"slot_moss", &"slot_reticle":
			return true
		_:
			return false


func _is_dark_inner_fill(base_fill: Color) -> bool:
	if use_custom_colors:
		return (base_fill.r * 0.299 + base_fill.g * 0.587 + base_fill.b * 0.114) < 0.48
	match variant:
		&"plank", &"hud_dark", &"portrait_ivory", \
		&"pill", &"hud_pill", \
		&"slot_plum", &"slot_moss", &"slot_inset", &"slot_reticle", \
		&"scroll_track":
			return true
		_:
			return false


func _resolve_colors() -> Dictionary:
	var base_fill: Color = fill_color
	var rim_spec: Color = COL_IVORY_HI
	var rim_hi: Color = COL_IVORY_HI
	var rim_mid: Color = COL_IVORY_MID
	var rim_taupe: Color = COL_IVORY_TAUPE
	var rim_shade: Color = COL_IVORY_SHADE
	var ink_col: Color = COL_OUTLINE
	var inner_col: Color = COL_INNER_OUTLINE

	if use_custom_colors:
		# Pertahankan warna isi kustom namun tetap bungkus dengan border batu gading Ivory_HUD
		return {
			"fill": base_fill,
			"rim": rim_color,
			"edge": edge_color,
			"rim_spec": rim_spec,
			"rim_hi": rim_hi,
			"rim_mid": rim_mid,
			"rim_taupe": rim_taupe,
			"rim_shade": rim_shade,
			"ink": ink_color,
			"inner": inner_ink_color,
		}

	match variant:
		&"main_frame":
			base_fill = COL_PARCHMENT
		&"clock_ivory":
			base_fill = COL_PARCHMENT
		&"card_warm":
			base_fill = COL_PARCHMENT_WARM
		&"card_sage":
			# Perkamen gading bersemu emas hangat (harmonis dalam spektrum Ivory-Parchment-Plum-Gold)
			base_fill = Color(0.933, 0.894, 0.796, 1.0)
			rim_spec = COL_GOLD_SPEC
			rim_hi = COL_GOLD_HI
			rim_mid = COL_GOLD_MID
			rim_taupe = COL_GOLD_SHADE
			rim_shade = COL_GOLD_SHADE
			inner_col = COL_GOLD_CREVICE
		&"button", &"btn_parchment", &"pill_button":
			base_fill = COL_PARCHMENT_WARM
		&"button_hover", &"btn_parchment_hover":
			base_fill = COL_PRIMARY_PARCH_H
			rim_spec = COL_GOLD_SPEC
			rim_hi = COL_GOLD_HI
			rim_mid = COL_GOLD_MID
			rim_taupe = COL_GOLD_SHADE
			rim_shade = COL_GOLD_SHADE
			inner_col = COL_GOLD_CREVICE
		&"button_pressed", &"btn_parchment_pressed":
			base_fill = COL_PRIMARY_PARCH_P
			rim_hi = COL_IVORY_TAUPE
			rim_mid = COL_IVORY_SHADE
			rim_shade = Color(0.350, 0.298, 0.320, 1.0)
		&"button_disabled", &"btn_parchment_disabled":
			base_fill = Color(0.847, 0.816, 0.761, 0.90)
			rim_hi = Color(0.780, 0.745, 0.695, 0.88)
			rim_mid = Color(0.680, 0.640, 0.600, 0.88)
			rim_shade = Color(0.510, 0.465, 0.470, 0.88)
			ink_col = Color(0.114, 0.082, 0.098, 0.68)
		&"button_primary", &"btn_ornate", &"pill_primary":
			# Konsisten: perkamen gading hangat (#ebe0c8) + Aged Gold 5-nada -> kontras ~13.8:1 dengan tinta #1d1519
			base_fill = COL_PRIMARY_PARCH
			rim_spec = COL_GOLD_SPEC
			rim_hi = COL_GOLD_HI
			rim_mid = COL_GOLD_MID
			rim_taupe = COL_GOLD_SHADE
			rim_shade = COL_GOLD_SHADE
			inner_col = COL_GOLD_CREVICE
		&"button_primary_hover", &"btn_ornate_hover":
			base_fill = COL_PRIMARY_PARCH_H
			rim_spec = COL_GOLD_SPEC
			rim_hi = COL_GOLD_SPEC
			rim_mid = COL_GOLD_HI
			rim_taupe = COL_GOLD_MID
			rim_shade = COL_GOLD_SHADE
			inner_col = COL_GOLD_CREVICE
		&"button_primary_pressed", &"btn_ornate_pressed":
			base_fill = COL_PRIMARY_PARCH_P
			rim_spec = COL_GOLD_HI
			rim_hi = COL_GOLD_MID
			rim_mid = COL_GOLD_SHADE
			rim_taupe = COL_GOLD_CREVICE
			rim_shade = COL_GOLD_CREVICE
			inner_col = COL_GOLD_CREVICE
		&"button_primary_disabled", &"btn_ornate_disabled":
			base_fill = Color(0.863, 0.824, 0.745, 0.90)
			rim_spec = COL_IVORY_HI
			rim_hi = Color(0.835, 0.745, 0.560, 0.88)
			rim_mid = Color(0.700, 0.575, 0.400, 0.88)
			rim_taupe = Color(0.540, 0.430, 0.310, 0.88)
			rim_shade = Color(0.420, 0.320, 0.235, 0.88)
			inner_col = Color(0.310, 0.220, 0.155, 0.88)
			ink_col = Color(0.114, 0.082, 0.098, 0.72)
		&"plank":
			base_fill = COL_PLUM_DARK
		&"hud_dark":
			base_fill = COL_PLUM_DARK
		&"portrait_ivory":
			base_fill = Color(0.208, 0.157, 0.184, 1.0)
		&"tab_on", &"tab_active":
			base_fill = COL_PARCHMENT
			rim_spec = COL_GOLD_SPEC
			rim_hi = COL_GOLD_HI
			rim_mid = COL_GOLD_MID
			rim_taupe = COL_GOLD_SHADE
			rim_shade = COL_GOLD_SHADE
			inner_col = COL_GOLD_CREVICE
		&"tab_off", &"tab_inactive":
			base_fill = Color(0.820, 0.776, 0.710, 1.0)
			rim_hi = COL_IVORY_MID
			rim_mid = COL_IVORY_TAUPE
			rim_shade = COL_IVORY_SHADE
		&"pill", &"hud_pill":
			base_fill = COL_PLUM_DARK
		&"slot":
			base_fill = COL_PARCHMENT_WARM
		&"slot_plum":
			base_fill = COL_PLUM_DARK
		&"slot_sel":
			base_fill = COL_PRIMARY_PARCH_H
			rim_spec = COL_GOLD_SPEC
			rim_hi = COL_GOLD_HI
			rim_mid = COL_GOLD_MID
			rim_taupe = COL_GOLD_SHADE
			rim_shade = COL_GOLD_SHADE
			inner_col = COL_GOLD_CREVICE
		&"slot_moss":
			base_fill = Color(0.267, 0.208, 0.239, 1.0)
			rim_spec = COL_GOLD_SPEC
			rim_hi = COL_GOLD_HI
			rim_mid = COL_GOLD_MID
			rim_taupe = COL_GOLD_SHADE
			rim_shade = COL_GOLD_SHADE
			inner_col = COL_GOLD_CREVICE
		&"slot_inset":
			base_fill = COL_PLUM_RECESS
		&"slot_reticle":
			base_fill = COL_PLUM_RECESS
			rim_spec = COL_GOLD_SPEC
			rim_hi = COL_GOLD_HI
			rim_mid = COL_GOLD_MID
			rim_taupe = COL_GOLD_SHADE
			rim_shade = COL_GOLD_SHADE
			inner_col = COL_GOLD_CREVICE
		&"scroll_track":
			base_fill = Color(0.220, 0.173, 0.196, 0.90)
		&"scroll_grabber":
			base_fill = COL_IVORY_MID
		_:
			# &"card" bawaan
			base_fill = COL_PARCHMENT

	return {
		"fill": base_fill,
		"rim": rim_mid,
		"edge": rim_shade,
		"rim_spec": rim_spec,
		"rim_hi": rim_hi,
		"rim_mid": rim_mid,
		"rim_taupe": rim_taupe,
		"rim_shade": rim_shade,
		"ink": ink_col,
		"inner": inner_col,
	}


func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	if rect.size.x < 4.0 or rect.size.y < 4.0:
		return

	# Fast-path 9-patch bebas alokasi Dictionary (_resolve_colors() tidak dipanggil di sini).
	if not use_custom_colors:
		if variant == &"clock_ivory" and rect.size.x >= 22.0 and rect.size.y >= 16.0:
			_draw_nine_patch_asset(to_canvas_item, rect, TEX_PANEL_PARCHMENT, Vector2(11.0, 7.0), Vector2(7.0, 7.0))
			return
		if variant == &"main_frame" and rect.size.x >= 24.0 and rect.size.y >= 18.0:
			_draw_nine_patch_asset(to_canvas_item, rect, TEX_PANEL_PARCHMENT, Vector2(11.0, 7.0), Vector2(7.0, 7.0))
			return
		if (variant == &"hud_dark" or variant == &"plank") and rect.size.x >= 20.0 and rect.size.y >= 16.0:
			_draw_nine_patch_asset(to_canvas_item, rect, TEX_PANEL_DARK, Vector2(8.0, 8.0), Vector2(8.0, 8.0))
			return
		if (variant == &"card" or variant == &"card_warm") and rect.size.x >= 22.0 and rect.size.y >= 16.0:
			var tint: Color = Color(0.96, 0.94, 0.90, 1.0) if variant == &"card_warm" else Color.WHITE
			_draw_nine_patch_asset(to_canvas_item, rect, TEX_PANEL_PARCHMENT, Vector2(11.0, 7.0), Vector2(7.0, 7.0), tint)
			return
		if variant == &"slot_plum" and rect.size.x >= 14.0 and rect.size.y >= 14.0:
			_draw_nine_patch_asset(to_canvas_item, rect, TEX_SLOT, Vector2(5.0, 5.0), Vector2(5.0, 5.0))
			return
		if (variant == &"slot_moss" or variant == &"slot_sel") and rect.size.x >= 14.0 and rect.size.y >= 14.0:
			var inner_bg: Color = COL_PLUM_DARK if variant == &"slot_moss" else COL_PARCHMENT
			var snapped: Rect2 = _snap_rect(rect)
			RenderingServer.canvas_item_add_rect(to_canvas_item, _inset_rect(snapped, 3.0), inner_bg)
			_draw_nine_patch_asset(to_canvas_item, snapped, TEX_SLOT_SEL, Vector2(6.0, 6.0), Vector2(6.0, 6.0))
			return
		if variant == &"slot_inset" and rect.size.x >= 12.0 and rect.size.y >= 12.0:
			_draw_nine_patch_asset(to_canvas_item, rect, TEX_SLOT_INSET, Vector2(5.0, 5.0), Vector2(5.0, 5.0))
			return
		if variant == &"slot_reticle" and rect.size.x >= 14.0 and rect.size.y >= 14.0:
			var snapped_ret: Rect2 = _snap_rect(rect)
			_draw_nine_patch_asset(to_canvas_item, snapped_ret, TEX_SLOT_INSET, Vector2(5.0, 5.0), Vector2(5.0, 5.0))
			_draw_nine_patch_asset(to_canvas_item, snapped_ret, TEX_CORNER_RETICLE, Vector2(7.0, 7.0), Vector2(7.0, 7.0))
			return
		if (variant == &"tab_on" or variant == &"tab_active") and rect.size.x >= 16.0 and rect.size.y >= 12.0:
			_draw_nine_patch_asset(to_canvas_item, rect, TEX_TAB_ON, Vector2(6.0, 5.0), Vector2(6.0, 3.0))
			return
		if (variant == &"tab_off" or variant == &"tab_inactive") and rect.size.x >= 16.0 and rect.size.y >= 12.0:
			_draw_nine_patch_asset(to_canvas_item, rect, TEX_TAB_OFF, Vector2(6.0, 5.0), Vector2(6.0, 3.0))
			return
		if (variant == &"button" or variant == &"btn_parchment" or variant == &"pill_button") and rect.size.x >= 16.0 and rect.size.y >= 12.0:
			_draw_nine_patch_asset(to_canvas_item, rect, TEX_BTN_PARCH, Vector2(6.0, 5.0), Vector2(6.0, 6.0))
			return
		if (variant == &"button_hover" or variant == &"btn_parchment_hover") and rect.size.x >= 16.0 and rect.size.y >= 12.0:
			_draw_nine_patch_asset(to_canvas_item, rect, TEX_BTN_PARCH_H, Vector2(6.0, 5.0), Vector2(6.0, 6.0))
			return
		if (variant == &"button_pressed" or variant == &"btn_parchment_pressed") and rect.size.x >= 16.0 and rect.size.y >= 12.0:
			_draw_nine_patch_asset(to_canvas_item, rect, TEX_BTN_PARCH_P, Vector2(6.0, 5.0), Vector2(6.0, 6.0))
			return
		if (variant == &"button_disabled" or variant == &"btn_parchment_disabled") and rect.size.x >= 16.0 and rect.size.y >= 12.0:
			_draw_nine_patch_asset(to_canvas_item, rect, TEX_BTN_PARCH, Vector2(6.0, 5.0), Vector2(6.0, 6.0), Color(0.84, 0.82, 0.78, 0.75))
			return
		if (variant == &"button_primary" or variant == &"btn_ornate" or variant == &"pill_primary") and rect.size.x >= 22.0 and rect.size.y >= 14.0:
			_draw_nine_patch_asset(to_canvas_item, rect, TEX_BTN_ORNATE, Vector2(9.0, 5.0), Vector2(9.0, 6.0))
			return
		if (variant == &"button_primary_hover" or variant == &"btn_ornate_hover") and rect.size.x >= 22.0 and rect.size.y >= 14.0:
			var hover_r: Rect2 = _snap_rect(rect)
			_draw_nine_patch_asset(to_canvas_item, hover_r, TEX_BTN_ORNATE, Vector2(9.0, 5.0), Vector2(9.0, 6.0), Color(1.042, 1.058, 1.090, 1.0))
			if hover_r.size.x >= 24.0:
				RenderingServer.canvas_item_add_rect(
					to_canvas_item,
					Rect2(hover_r.position.x + 8.0, hover_r.position.y + 1.0, maxf(2.0, hover_r.size.x - 16.0), 1.0),
					Color(COL_GOLD_SPEC.r, COL_GOLD_SPEC.g, COL_GOLD_SPEC.b, 0.50)
				)
			return
		if (variant == &"button_primary_pressed" or variant == &"btn_ornate_pressed") and rect.size.x >= 22.0 and rect.size.y >= 14.0:
			var pressed_r: Rect2 = _snap_rect(Rect2(rect.position + Vector2(0.0, 1.0), Vector2(rect.size.x, maxf(12.0, rect.size.y - 1.0))))
			_draw_nine_patch_asset(to_canvas_item, pressed_r, TEX_BTN_ORNATE, Vector2(9.0, 5.0), Vector2(9.0, 6.0), Color(0.949, 0.934, 0.901, 1.0))
			return
		if (variant == &"button_primary_disabled" or variant == &"btn_ornate_disabled") and rect.size.x >= 22.0 and rect.size.y >= 14.0:
			_draw_nine_patch_asset(to_canvas_item, rect, TEX_BTN_ORNATE, Vector2(9.0, 5.0), Vector2(9.0, 6.0), Color(0.84, 0.82, 0.78, 0.78))
			return
		if variant == &"hud_pill" and rect.size.x >= 14.0 and rect.size.y >= 14.0:
			_draw_nine_patch_asset(to_canvas_item, rect, TEX_BTN_ICON, Vector2(5.0, 5.0), Vector2(5.0, 6.0))
			return

	var cols: Dictionary = _resolve_colors()
	var seed_val: int = absi(ink_seed * 31 + int(rect.size.x) * 7 + int(rect.size.y) * 13)
	var min_dim: float = minf(rect.size.x, rect.size.y)

	if variant == &"scroll_track" or variant == &"scroll_grabber":
		_draw_scroll_piece(to_canvas_item, rect, cols, min_dim)
		return

	if variant == &"portrait_ivory":
		_draw_portrait_frame(to_canvas_item, rect, cols, seed_val)
		return

	if variant == &"clock_ivory":
		_draw_ivory_frame(to_canvas_item, rect, cols, seed_val, min_dim, 2.0, 3.0, true, true)
		return

	if variant == &"main_frame":
		_draw_ivory_frame(to_canvas_item, rect, cols, seed_val, min_dim, 3.0, 4.0, true, false)
		return

	if variant == &"hud_dark" or variant == &"plank":
		var with_blocks: bool = rect.size.x >= 46.0 and rect.size.y >= 18.0
		_draw_ivory_frame(to_canvas_item, rect, cols, seed_val, min_dim, 2.0, 3.0, with_blocks, false)
		return

	if variant == &"card" or variant == &"card_warm" or variant == &"card_sage":
		var with_blocks: bool = rect.size.x >= 60.0 and rect.size.y >= 26.0
		_draw_ivory_frame(to_canvas_item, rect, cols, seed_val, min_dim, 2.0, 2.0, with_blocks, false)
		return

	if variant == &"tab_on" or variant == &"tab_off" or variant == &"tab_active" or variant == &"tab_inactive":
		_draw_tab_frame(to_canvas_item, rect, cols, min_dim)
		return

	if variant == &"slot" or variant == &"slot_sel" or variant == &"slot_plum" or variant == &"slot_moss" or variant == &"slot_inset" or variant == &"slot_reticle":
		_draw_slot_frame(to_canvas_item, rect, cols, seed_val, min_dim)
		return

	# &"button"*, &"pill", &"hud_pill", &"pill_button", &"pill_primary"
	_draw_button_frame(to_canvas_item, rect, cols, seed_val, min_dim)


func _snap_rect(r: Rect2) -> Rect2:
	var x0: float = floorf(r.position.x)
	var y0: float = floorf(r.position.y)
	var x1: float = floorf(r.end.x)
	var y1: float = floorf(r.end.y)
	return Rect2(x0, y0, maxf(4.0, x1 - x0), maxf(4.0, y1 - y0))


func _draw_ivory_frame(
	rid: RID,
	rect: Rect2,
	cols: Dictionary,
	seed_val: int,
	min_dim: float,
	rim_w: float,
	chamfer_pref: float,
	add_corner_blocks: bool,
	asymmetric_clock: bool
) -> void:
	var outer: Rect2 = _snap_rect(rect)
	var max_ch: float = maxf(1.0, floorf(minf(min_dim * 0.28, 5.0)))
	var ch: float = clampf(floorf(chamfer_pref), 1.0, max_ch)
	var max_rw: float = maxf(1.0, floorf(min_dim * 0.24))
	var rw: float = clampf(floorf(rim_w), 2.0 if max_rw >= 2.0 else 1.0, max_rw)
	var c_tl: float = ch
	var c_tr: float = ch
	var c_br: float = ch
	var c_bl: float = ch
	if asymmetric_clock:
		c_tl = maxf(1.0, ch - 1.0)
		c_tr = ch + 1.0
		c_br = maxf(1.0, ch - 1.0)
		c_bl = maxf(1.0, ch - 1.0)

	if draw_shadow:
		var sh_rect: Rect2 = Rect2(outer.position + Vector2(0.0, 2.0), outer.size)
		_fill_poly(rid, _chamfer_poly(sh_rect, c_tl, c_tr, c_br, c_bl), COL_SHADOW)

	# 1. Siluet bingkai batu gading luar + outline gelap tajam
	var outer_pts: PackedVector2Array = _chamfer_poly(outer, c_tl, c_tr, c_br, c_bl)
	_fill_poly(rid, outer_pts, cols["ink"] as Color)

	# 2. Badan batu gading / logam emas (1 px di dalam outline gelap)
	var stone_rect: Rect2 = _inset_rect(outer, 1.0)
	var sc_tl: float = maxf(1.0, c_tl - 1.0)
	var sc_tr: float = maxf(1.0, c_tr - 1.0)
	var sc_br: float = maxf(1.0, c_br - 1.0)
	var sc_bl: float = maxf(1.0, c_bl - 1.0)
	var stone_pts: PackedVector2Array = _chamfer_poly(stone_rect, sc_tl, sc_tr, sc_br, sc_bl)
	_fill_poly(rid, stone_pts, cols["rim_mid"] as Color)

	# 3. Bevel 3D batu pahat / Aged Gold: sisi atas & kiri terang, sisi bawah & kanan teduh
	var rim_hi: Color = cols["rim_hi"] as Color
	var rim_shade: Color = cols["rim_shade"] as Color
	var rim_taupe: Color = cols["rim_taupe"] as Color
	var is_gold: bool = _is_gold_rim()
	_draw_bevel_edges(rid, stone_rect, sc_tl, sc_tr, sc_br, sc_bl, rim_hi, rim_shade, 1.0)

	# Kilau spekular 1px sudut atas untuk Aged Gold 5-nada
	if is_gold and stone_rect.size.x >= 8.0 and stone_rect.size.y >= 8.0:
		var spec_col: Color = cols["rim_spec"] as Color
		RenderingServer.canvas_item_add_rect(rid, Rect2(stone_rect.position.x + sc_tl, stone_rect.position.y, 1.0, 1.0), spec_col)
		RenderingServer.canvas_item_add_rect(rid, Rect2(stone_rect.end.x - sc_tr - 1.0, stone_rect.position.y, 1.0, 1.0), spec_col)

	# 4. Bercak batu lapuk (taupe) & garis sambungan pahatan di sepanjang bingkai
	if not is_gold:
		_draw_weathered_rim_details(rid, stone_rect, rw, seed_val, rim_taupe, COL_IVORY_CRACK)

	# 5. Garis lubang dalam gelap (#241b20 atau #4f2c16 gold crevice) + isi interior
	var hole_rect: Rect2 = _inset_rect(outer, rw)
	var hc_step: float = maxf(1.0, rw - 1.0)
	var hc_tl: float = maxf(0.0, c_tl - hc_step)
	var hc_tr: float = maxf(0.0, c_tr - hc_step)
	var hc_br: float = maxf(0.0, c_br - hc_step)
	var hc_bl: float = maxf(0.0, c_bl - hc_step)
	if hole_rect.size.x >= 3.0 and hole_rect.size.y >= 3.0:
		var hole_pts: PackedVector2Array = _chamfer_poly(hole_rect, hc_tl, hc_tr, hc_br, hc_bl)
		_fill_poly(rid, hole_pts, cols["inner"] as Color)

		var fill_rect: Rect2 = _inset_rect(hole_rect, 1.0)
		if fill_rect.size.x >= 2.0 and fill_rect.size.y >= 2.0:
			var fc_tl: float = maxf(0.0, hc_tl - 1.0)
			var fc_tr: float = maxf(0.0, hc_tr - 1.0)
			var fc_br: float = maxf(0.0, hc_br - 1.0)
			var fc_bl: float = maxf(0.0, hc_bl - 1.0)
			var fill_pts: PackedVector2Array = _chamfer_poly(fill_rect, fc_tl, fc_tr, fc_br, fc_bl)
			var fill_col: Color = cols["fill"] as Color
			if _is_dark_inner_fill(fill_col):
				_fill_poly(rid, fill_pts, fill_col)
				# Bayangan celah atas halus di interior gelap
				RenderingServer.canvas_item_add_rect(
					rid,
					Rect2(fill_rect.position.x + fc_tl, fill_rect.position.y, maxf(1.0, fill_rect.size.x - fc_tl - fc_tr), 1.0),
					COL_PLUM_RECESS
				)
			else:
				_draw_textured_poly(rid, fill_pts, fill_col, 1.0 / 260.0, Vector2(0.07, 0.11), fill_rect.position)
				# Garis tepi hangat lembut di bawah bingkai dalam perkamen
				RenderingServer.canvas_item_add_rect(
					rid,
					Rect2(fill_rect.position.x + fc_tl, fill_rect.position.y, maxf(1.0, fill_rect.size.x - fc_tl - fc_tr), 1.0),
					Color(0.76, 0.70, 0.61, 0.35)
				)

	# 6. Balok batu sudut asimetris khas Ivory_HUD (seperti Clock/Parchment.png & Portrait_frame.png)
	if add_corner_blocks and not is_gold:
		_draw_corner_stone_blocks(rid, outer, cols, asymmetric_clock)


func _draw_nine_patch_asset(
	rid: RID,
	rect: Rect2,
	tex: Texture2D,
	tl: Vector2,
	br: Vector2,
	modulate: Color = Color.WHITE
) -> void:
	if tex == null:
		return
	var r: Rect2 = _snap_rect(rect)
	var is_flat_state: bool = (
		variant == &"button_pressed"
		or variant == &"button_disabled"
		or variant == &"btn_parchment_pressed"
		or variant == &"btn_parchment_disabled"
		or variant == &"button_primary_pressed"
		or variant == &"button_primary_disabled"
		or variant == &"btn_ornate_pressed"
		or variant == &"btn_ornate_disabled"
		or variant == &"slot_inset"
		or variant == &"slot_reticle"
	)
	if draw_shadow and not is_flat_state:
		var sx: float = r.position.x
		var sy: float = r.position.y + 2.0
		var sw: float = r.size.x
		var sh: float = r.size.y
		if sw > 4.0 and sh > 4.0:
			RenderingServer.canvas_item_add_rect(rid, Rect2(sx + 2.0, sy, sw - 4.0, 2.0), COL_SHADOW)
			RenderingServer.canvas_item_add_rect(rid, Rect2(sx, sy + 2.0, sw, sh - 4.0), COL_SHADOW)
			RenderingServer.canvas_item_add_rect(rid, Rect2(sx + 2.0, sy + sh - 2.0, sw - 4.0, 2.0), COL_SHADOW)
		else:
			RenderingServer.canvas_item_add_rect(rid, Rect2(sx, sy, sw, sh), COL_SHADOW)
	var src: Rect2 = Rect2(Vector2.ZERO, tex.get_size())
	RenderingServer.canvas_item_add_nine_patch(
		rid,
		r,
		src,
		tex.get_rid(),
		tl,
		br,
		RenderingServer.NINE_PATCH_STRETCH,
		RenderingServer.NINE_PATCH_STRETCH,
		true,
		modulate
	)


func _draw_portrait_frame(rid: RID, rect: Rect2, cols: Dictionary, _seed_val: int) -> void:
	var outer: Rect2 = _snap_rect(rect)
	if TEX_PORTRAIT_FRAME != null:
		var inner_r: Rect2 = _inset_rect(outer, 4.0)
		var ch_in: float = clampf(floorf(minf(inner_r.size.x, inner_r.size.y) * 0.28), 3.0, 8.0)
		_fill_poly(rid, _chamfer_poly(inner_r, ch_in, ch_in, ch_in, ch_in), cols["fill"] as Color)
		RenderingServer.canvas_item_add_texture_rect(rid, outer, TEX_PORTRAIT_FRAME.get_rid(), false, Color.WHITE)
		return
	var ch: float = clampf(floorf(minf(outer.size.x, outer.size.y) * 0.22), 3.0, 6.0)
	_draw_ivory_frame(rid, outer, cols, _seed_val, minf(outer.size.x, outer.size.y), 2.0, ch, false, false)


func _draw_slot_frame(rid: RID, rect: Rect2, cols: Dictionary, seed_val: int, min_dim: float) -> void:
	var outer: Rect2 = _snap_rect(rect)
	var ch: float = 2.0 if min_dim >= 18.0 else 1.0
	var rw: float = 2.0 if min_dim >= 14.0 else 1.0
	var is_gold: bool = _is_gold_rim()

	var outer_pts: PackedVector2Array = _chamfer_poly(outer, ch, ch, ch, ch)
	_fill_poly(rid, outer_pts, cols["ink"] as Color)

	var stone_rect: Rect2 = _inset_rect(outer, 1.0)
	var sc: float = maxf(0.0, ch - 1.0)
	_fill_poly(rid, _chamfer_poly(stone_rect, sc, sc, sc, sc), cols["rim_mid"] as Color)
	_draw_bevel_edges(rid, stone_rect, sc, sc, sc, sc, cols["rim_hi"] as Color, cols["rim_shade"] as Color, 1.0)

	var hole_rect: Rect2 = _inset_rect(outer, rw)
	if hole_rect.size.x >= 3.0 and hole_rect.size.y >= 3.0:
		var hc: float = maxf(0.0, ch - 1.0)
		_fill_poly(rid, _chamfer_poly(hole_rect, hc, hc, hc, hc), cols["inner"] as Color)
		var fill_rect: Rect2 = _inset_rect(hole_rect, 1.0)
		if fill_rect.size.x >= 2.0 and fill_rect.size.y >= 2.0:
			var fill_col: Color = cols["fill"] as Color
			RenderingServer.canvas_item_add_rect(rid, fill_rect, fill_col)
			if _is_dark_inner_fill(fill_col):
				RenderingServer.canvas_item_add_rect(rid, Rect2(fill_rect.position.x, fill_rect.position.y, fill_rect.size.x, 1.0), COL_PLUM_RECESS)

	# Paku sudut emas kecil untuk slot terpilih (Aged Gold 5-nada)
	if is_gold and min_dim >= 16.0:
		var gx0: float = stone_rect.position.x + 1.0
		var gy0: float = stone_rect.position.y + 1.0
		var gx1: float = stone_rect.end.x - 2.0
		var gy1: float = stone_rect.end.y - 2.0
		var spec_col: Color = cols["rim_spec"] as Color
		RenderingServer.canvas_item_add_rect(rid, Rect2(gx0, gy0, 1.0, 1.0), spec_col)
		RenderingServer.canvas_item_add_rect(rid, Rect2(gx1, gy0, 1.0, 1.0), spec_col)
		RenderingServer.canvas_item_add_rect(rid, Rect2(gx0, gy1, 1.0, 1.0), COL_GOLD_HI)
		RenderingServer.canvas_item_add_rect(rid, Rect2(gx1, gy1, 1.0, 1.0), COL_GOLD_HI)
	elif not is_gold and min_dim >= 20.0:
		_draw_weathered_rim_details(rid, stone_rect, rw, seed_val, cols["rim_taupe"] as Color, COL_IVORY_CRACK)


func _draw_tab_frame(rid: RID, rect: Rect2, cols: Dictionary, min_dim: float) -> void:
	var outer: Rect2 = _snap_rect(rect)
	var ct: float = clampf(2.0, 1.0, maxf(1.0, floorf(min_dim * 0.30)))
	var cb: float = 0.0 if flat_bottom else floorf(ct * 0.5)
	var outer_pts: PackedVector2Array = _chamfer_poly(outer, ct, ct, cb, cb)
	_fill_poly(rid, outer_pts, cols["ink"] as Color)

	var stone_rect: Rect2 = _inset_rect(outer, 1.0)
	var sct: float = maxf(0.0, ct - 1.0)
	var scb: float = maxf(0.0, cb - 1.0)
	_fill_poly(rid, _chamfer_poly(stone_rect, sct, sct, scb, scb), cols["rim_mid"] as Color)
	_draw_bevel_edges(rid, stone_rect, sct, sct, scb, scb, cols["rim_hi"] as Color, cols["rim_shade"] as Color, 1.0)
	if _is_gold_rim() and stone_rect.size.x >= 8.0 and stone_rect.size.y >= 6.0:
		var spec_col: Color = cols["rim_spec"] as Color
		RenderingServer.canvas_item_add_rect(rid, Rect2(stone_rect.position.x + sct, stone_rect.position.y, 1.0, 1.0), spec_col)
		RenderingServer.canvas_item_add_rect(rid, Rect2(stone_rect.end.x - sct - 1.0, stone_rect.position.y, 1.0, 1.0), spec_col)

	var inner_rect: Rect2 = Rect2(
		outer.position.x + 2.0,
		outer.position.y + 2.0,
		maxf(2.0, outer.size.x - 4.0),
		maxf(2.0, outer.size.y - (2.0 if flat_bottom else 4.0))
	)
	if inner_rect.size.x >= 3.0 and inner_rect.size.y >= 3.0:
		var ict: float = maxf(0.0, ct - 2.0)
		_fill_poly(rid, _chamfer_poly(inner_rect, ict, ict, 0.0, 0.0), cols["fill"] as Color)


func _draw_button_frame(rid: RID, rect: Rect2, cols: Dictionary, seed_val: int, min_dim: float) -> void:
	var is_pressed: bool = (
		variant == &"button_pressed"
		or variant == &"button_primary_pressed"
		or variant == &"btn_parchment_pressed"
		or variant == &"btn_ornate_pressed"
	)
	var is_disabled: bool = (
		variant == &"button_disabled"
		or variant == &"button_primary_disabled"
		or variant == &"btn_parchment_disabled"
		or variant == &"btn_ornate_disabled"
	)
	var off_y: float = 1.0 if is_pressed else 0.0
	var outer: Rect2 = _snap_rect(Rect2(rect.position + Vector2(0.0, off_y), rect.size - Vector2(0.0, off_y)))
	var ch: float = clampf(2.0, 1.0, maxf(1.0, floorf(min_dim * 0.28)))
	var rw: float = 2.0 if min_dim >= 12.0 else 1.0
	var is_gold: bool = _is_gold_rim()

	if draw_shadow and not is_pressed and not is_disabled:
		var sh_rect: Rect2 = Rect2(outer.position + Vector2(0.0, 2.0), outer.size)
		_fill_poly(rid, _chamfer_poly(sh_rect, ch, ch, ch, ch), COL_SHADOW)

	_fill_poly(rid, _chamfer_poly(outer, ch, ch, ch, ch), cols["ink"] as Color)

	var stone_rect: Rect2 = _inset_rect(outer, 1.0)
	var sc: float = maxf(0.0, ch - 1.0)
	_fill_poly(rid, _chamfer_poly(stone_rect, sc, sc, sc, sc), cols["rim_mid"] as Color)
	_draw_bevel_edges(rid, stone_rect, sc, sc, sc, sc, cols["rim_hi"] as Color, cols["rim_shade"] as Color, 1.0)

	if is_gold and stone_rect.size.x >= 6.0 and stone_rect.size.y >= 6.0:
		var spec_col: Color = cols["rim_spec"] as Color
		RenderingServer.canvas_item_add_rect(rid, Rect2(stone_rect.position.x + sc, stone_rect.position.y, 1.0, 1.0), spec_col)
		RenderingServer.canvas_item_add_rect(rid, Rect2(stone_rect.end.x - sc - 1.0, stone_rect.position.y, 1.0, 1.0), spec_col)

	var hole_rect: Rect2 = _inset_rect(outer, rw)
	var fill_rect: Rect2 = hole_rect
	var fc: float = maxf(0.0, ch - 1.0)
	if is_gold and hole_rect.size.x >= 8.0 and hole_rect.size.y >= 8.0:
		_fill_poly(rid, _chamfer_poly(hole_rect, fc, fc, fc, fc), cols["inner"] as Color)
		fill_rect = _inset_rect(hole_rect, 1.0)
		fc = maxf(0.0, fc - 1.0)

	if fill_rect.size.x >= 2.0 and fill_rect.size.y >= 2.0:
		var fill_col: Color = cols["fill"] as Color
		_fill_poly(rid, _chamfer_poly(fill_rect, fc, fc, fc, fc), fill_col)
		if not is_pressed and fill_rect.size.y >= 5.0:
			var hi_col: Color = Color(1.0, 0.96, 0.88, 0.30) if not _is_dark_inner_fill(fill_col) else Color(0.95, 0.85, 0.65, 0.16)
			RenderingServer.canvas_item_add_rect(
				rid,
				Rect2(fill_rect.position.x + fc, fill_rect.position.y, maxf(1.0, fill_rect.size.x - fc * 2.0), 1.0),
				hi_col
			)
	if not is_gold and outer.size.x >= 32.0:
		_draw_weathered_rim_details(rid, stone_rect, rw, seed_val, cols["rim_taupe"] as Color, COL_IVORY_CRACK)


func _draw_scroll_piece(rid: RID, rect: Rect2, cols: Dictionary, min_dim: float) -> void:
	var outer: Rect2 = _snap_rect(rect)
	var ch: float = clampf(floorf(min_dim * 0.25), 1.0, 2.0)
	_fill_poly(rid, _chamfer_poly(outer, ch, ch, ch, ch), cols["ink"] as Color)
	var inner: Rect2 = _inset_rect(outer, 1.0)
	if inner.size.x >= 1.0 and inner.size.y >= 1.0:
		RenderingServer.canvas_item_add_rect(rid, inner, cols["fill"] as Color)


func _draw_corner_stone_blocks(rid: RID, outer: Rect2, cols: Dictionary, asymmetric_clock: bool) -> void:
	# Balok batu pahat di sisi kiri seperti Clock/Parchment.png (100% koordinat integer)
	if asymmetric_clock:
		var top_blk: Rect2 = Rect2(outer.position.x - 1.0, outer.position.y + 3.0, 3.0, clampf(floorf(outer.size.y * 0.34), 4.0, 9.0))
		var bot_blk: Rect2 = Rect2(outer.position.x - 1.0, outer.end.y - 6.0, 4.0, 5.0)
		_draw_stone_block(rid, top_blk, cols)
		_draw_stone_block(rid, bot_blk, cols)
		# Balok kecil kanan bawah
		var rb_blk: Rect2 = Rect2(outer.end.x - 3.0, outer.end.y - 5.0, 3.0, 4.0)
		_draw_stone_block(rid, rb_blk, cols)
	else:
		# Aksen balok sudut kecil kiri-atas & kanan-bawah pada panel besar
		var tl_blk: Rect2 = Rect2(outer.position.x - 1.0, outer.position.y + 2.0, 3.0, 5.0)
		_draw_stone_block(rid, tl_blk, cols)
		if outer.size.x >= 80.0 and outer.size.y >= 24.0:
			var br_blk: Rect2 = Rect2(outer.end.x - 2.0, outer.end.y - 6.0, 3.0, 4.0)
			_draw_stone_block(rid, br_blk, cols)


func _draw_stone_block(rid: RID, r: Rect2, cols: Dictionary) -> void:
	var b: Rect2 = _snap_rect(r)
	RenderingServer.canvas_item_add_rect(rid, b, cols["ink"] as Color)
	var ins: Rect2 = _inset_rect(b, 1.0)
	if ins.size.x >= 1.0 and ins.size.y >= 1.0:
		RenderingServer.canvas_item_add_rect(rid, ins, cols["rim_mid"] as Color)
		RenderingServer.canvas_item_add_rect(rid, Rect2(ins.position.x, ins.position.y, ins.size.x, 1.0), cols["rim_hi"] as Color)
		if ins.size.y >= 2.0:
			RenderingServer.canvas_item_add_rect(rid, Rect2(ins.position.x, ins.end.y - 1.0, ins.size.x, 1.0), cols["rim_shade"] as Color)


func _draw_bevel_edges(
	rid: RID,
	r: Rect2,
	c_tl: float,
	c_tr: float,
	c_br: float,
	c_bl: float,
	hi_col: Color,
	sh_col: Color,
	thick: float
) -> void:
	var x0: float = floorf(r.position.x)
	var y0: float = floorf(r.position.y)
	var x1: float = floorf(r.end.x)
	var y1: float = floorf(r.end.y)
	var t: float = maxf(1.0, floorf(thick))
	var tl: float = floorf(c_tl)
	var tr: float = floorf(c_tr)
	var br: float = floorf(c_br)
	var bl: float = floorf(c_bl)
	# Atas & kiri terkena cahaya
	var top_w: float = maxf(1.0, (x1 - tr) - (x0 + tl))
	var left_h: float = maxf(1.0, (y1 - bl) - (y0 + tl))
	RenderingServer.canvas_item_add_rect(rid, Rect2(x0 + tl, y0, top_w, t), hi_col)
	RenderingServer.canvas_item_add_rect(rid, Rect2(x0, y0 + tl, t, left_h), hi_col)
	# Bawah & kanan berbayang
	var bot_w: float = maxf(1.0, (x1 - br) - (x0 + bl))
	var right_h: float = maxf(1.0, (y1 - br) - (y0 + tr))
	RenderingServer.canvas_item_add_rect(rid, Rect2(x0 + bl, y1 - t, bot_w, t), sh_col)
	RenderingServer.canvas_item_add_rect(rid, Rect2(x1 - t, y0 + tr, t, right_h), sh_col)


func _draw_weathered_rim_details(
	rid: RID,
	r: Rect2,
	rw: float,
	seed_val: int,
	taupe_col: Color,
	crack_col: Color
) -> void:
	var span_x: float = r.size.x - 10.0
	if span_x >= 16.0:
		# Bercak taupe lapuk di bingkai atas & bawah
		var t1: float = 0.24 + float(seed_val % 19) * 0.015
		var t2: float = 0.66 + float((seed_val * 3) % 17) * 0.012
		var wx1: float = floorf(r.position.x + 5.0 + span_x * t1)
		var wx2: float = floorf(r.position.x + 5.0 + span_x * t2)
		RenderingServer.canvas_item_add_rect(rid, Rect2(wx1, r.position.y, 4.0, 1.0), taupe_col)
		RenderingServer.canvas_item_add_rect(rid, Rect2(wx2, r.end.y - 1.0, 5.0, 1.0), taupe_col)
		# Celah pahatan vertikal tipis 1px di tepi bingkai (integer penuh)
		if rw >= 2.0:
			var cx_top: float = floorf(r.position.x + 5.0 + span_x * (0.45 + float(seed_val % 11) * 0.02))
			RenderingServer.canvas_item_add_rect(rid, Rect2(cx_top, r.position.y, 1.0, 2.0), crack_col)


func _inset_rect(r: Rect2, amt: float) -> Rect2:
	var a: float = floorf(amt)
	return Rect2(
		r.position + Vector2(a, a),
		Vector2(maxf(1.0, r.size.x - a * 2.0), maxf(1.0, r.size.y - a * 2.0))
	)


func _chamfer_poly(rect: Rect2, c_tl: float, c_tr: float, c_br: float, c_bl: float) -> PackedVector2Array:
	var x0: float = floorf(rect.position.x)
	var y0: float = floorf(rect.position.y)
	var x1: float = floorf(rect.end.x)
	var y1: float = floorf(rect.end.y)
	var cap: float = floorf(minf(x1 - x0, y1 - y0) * 0.48)
	var tl: float = clampf(floorf(c_tl), 0.0, cap)
	var tr: float = clampf(floorf(c_tr), 0.0, cap)
	var br: float = clampf(floorf(c_br), 0.0, cap)
	var bl: float = clampf(floorf(c_bl), 0.0, cap)

	var pts: PackedVector2Array = PackedVector2Array()
	pts.append(Vector2(x0 + tl, y0))
	if tr > 0.0:
		pts.append(Vector2(x1 - tr, y0))
		pts.append(Vector2(x1, y0 + tr))
	else:
		pts.append(Vector2(x1, y0))
	if br > 0.0:
		pts.append(Vector2(x1, y1 - br))
		pts.append(Vector2(x1 - br, y1))
	else:
		pts.append(Vector2(x1, y1))
	if bl > 0.0:
		pts.append(Vector2(x0 + bl, y1))
		pts.append(Vector2(x0, y1 - bl))
	else:
		pts.append(Vector2(x0, y1))
	if tl > 0.0:
		pts.append(Vector2(x0, y0 + tl))
	return pts


static func _is_convex_polygon(pts: PackedVector2Array) -> bool:
	var n: int = pts.size()
	if n < 3:
		return false
	var sign_dir: int = 0
	var max_abs_cross: float = 0.0
	for i: int in n:
		var p0: Vector2 = pts[i]
		var p1: Vector2 = pts[(i + 1) % n]
		var p2: Vector2 = pts[(i + 2) % n]
		var cross: float = (p1.x - p0.x) * (p2.y - p1.y) - (p1.y - p0.y) * (p2.x - p1.x)
		var abs_c: float = absf(cross)
		if abs_c > max_abs_cross:
			max_abs_cross = abs_c
		if cross > 0.0001:
			if sign_dir < 0:
				return false
			sign_dir = 1
		elif cross < -0.0001:
			if sign_dir > 0:
				return false
			sign_dir = -1
	return sign_dir != 0 and max_abs_cross > 0.001


static func _convex_fan_indices(n: int) -> PackedInt32Array:
	match n:
		3:
			return _fan_indices_3
		4:
			return _fan_indices_4
		5:
			return _fan_indices_5
		6:
			return _fan_indices_6
		7:
			return _fan_indices_7
		_:
			return _fan_indices_8


func _fill_poly(rid: RID, pts: PackedVector2Array, col: Color) -> void:
	var n: int = pts.size()
	if n < 3 or col.a <= 0.005:
		return
	if _poly_cols_buf.size() != n:
		_poly_cols_buf.resize(n)
	_poly_cols_buf.fill(col)
	if n <= 8 and _is_convex_polygon(pts):
		RenderingServer.canvas_item_add_triangle_array(rid, _convex_fan_indices(n), pts, _poly_cols_buf)
		return
	if Geometry2D.triangulate_polygon(pts).is_empty():
		var bounds: Rect2 = Rect2(pts[0], Vector2.ZERO)
		for p: Vector2 in pts:
			bounds = bounds.expand(p)
		RenderingServer.canvas_item_add_rect(rid, bounds, col)
		return
	RenderingServer.canvas_item_add_polygon(rid, pts, _poly_cols_buf)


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
