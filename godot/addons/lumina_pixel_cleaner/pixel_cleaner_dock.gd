@tool
class_name LuminaPixelCleanerDock
extends VBoxContainer
## Panel UI Godot Editor untuk Lumina Pixel Cleaner (Sebelum/Sesudah, K-Means++,
## Kunci Palet Referensi, strip warna, zoom hingga 8x, & backup/restore).

signal pick_from_node_requested
signal pick_from_filesystem_requested
signal browse_png_requested
signal browse_ref_png_requested
signal apply_paths_requested(paths: Array[String], opts: Dictionary)
signal restore_paths_requested(paths: Array[String])

const QUANTIZE_MODES: Array[Dictionary] = [
	{"id": "kmeans", "label": "Mode: Auto K-Means++ (AI)"},
	{"id": "palette_snap", "label": "Mode: Kunci Palet Referensi"},
	{"id": "hue_merge", "label": "Mode: Konsolidasi Per Rona"},
]

const ZOOM_STEPS: Array[int] = [0, 1, 2, 3, 4, 6, 8]

var _node_btn: Button = null
var _fs_btn: Button = null
var _browse_btn: Button = null
var _target_opt: OptionButton = null
var _batch_lbl: Label = null
var _preset_opt: OptionButton = null
var _zoom_opt: OptionButton = null
var _mode_opt: OptionButton = null
var _flatten_opt: OptionButton = null

var _pal_row: HBoxContainer = null
var _pal_opt: OptionButton = null
var _ref_btn: Button = null

var _before_tex_rect: TextureRect = null
var _after_tex_rect: TextureRect = null
var _before_lbl: Label = null
var _after_lbl: Label = null
var _swatch_rect: TextureRect = null
var _stats_lbl: Label = null

var _merge_spin: SpinBox = null
var _max_col_spin: SpinBox = null
var _shade_spin: SpinBox = null
var _sat_spin: SpinBox = null
var _island_spin: SpinBox = null
var _mode_filt_spin: SpinBox = null

var _prot_out_chk: CheckBox = null
var _prot_nfx_chk: CheckBox = null
var _unify_grout_chk: CheckBox = null
var _absorb_speck_chk: CheckBox = null

var _apply_one_btn: Button = null
var _apply_all_btn: Button = null
var _restore_btn: Button = null

var _target_paths: Array[String] = []
var _preset_ids: Array[String] = []
var _pal_ids: Array[String] = []
var _ref_png_path: String = ""
var _backup_root: String = LuminaPixelCleanerEngine.DEFAULT_BACKUP_DIR
var _syncing_ui: bool = false
var _last_src_img: Image = null


func _init() -> void:
	name = "PixelCleanerDock"
	_build_ui()
	_load_preset_to_ui("ai_pixel_ketat")


func set_targets(
	paths: Array[String],
	backup_root: String = LuminaPixelCleanerEngine.DEFAULT_BACKUP_DIR
) -> void:
	_backup_root = backup_root
	_target_paths.clear()
	for p: String in paths:
		if not p.is_empty() and p.to_lower().ends_with(".png"):
			_target_paths.append(p)

	if _target_opt != null:
		_target_opt.clear()
		for i: int in _target_paths.size():
			var p: String = _target_paths[i]
			var has_bak: bool = LuminaPixelCleanerEngine.has_backup(p, _backup_root)
			var prefix: String = "[Backup] " if has_bak else ""
			_target_opt.add_item("%s%s" % [prefix, p.get_file()])
			_target_opt.set_item_tooltip(i, p)
		_target_opt.disabled = _target_paths.is_empty()

	if _batch_lbl != null:
		_batch_lbl.text = "%d PNG" % _target_paths.size()
	if not _target_paths.is_empty() and _target_opt != null:
		_target_opt.select(0)
	refresh_preview()


func get_target_paths() -> Array[String]:
	return _target_paths.duplicate()


func get_current_target_path() -> String:
	if _target_opt == null or _target_paths.is_empty():
		return ""
	var idx: int = clampi(_target_opt.selected, 0, _target_paths.size() - 1)
	return _target_paths[idx]


func select_preset(preset_id: String) -> void:
	_load_preset_to_ui(preset_id)
	refresh_preview()


func set_reference_png(res_path: String) -> void:
	_ref_png_path = res_path
	_syncing_ui = true
	if _mode_opt != null:
		_mode_opt.select(1)
	if _pal_opt != null:
		var custom_idx: int = _pal_ids.find("custom_png")
		if custom_idx >= 0:
			_pal_opt.select(custom_idx)
			if not res_path.is_empty():
				_pal_opt.set_item_text(custom_idx, "Ref: %s" % res_path.get_file())
	if _pal_row != null:
		_pal_row.visible = true
	_syncing_ui = false
	refresh_preview()


func get_options() -> Dictionary:
	var pid: String = "ai_pixel_ketat"
	if _preset_opt != null and not _preset_ids.is_empty():
		pid = _preset_ids[clampi(_preset_opt.selected, 0, _preset_ids.size() - 1)]
	var base: Dictionary = LuminaPixelCleanerEngine.get_preset_opts(pid)
	if _mode_opt != null:
		var m_idx: int = clampi(_mode_opt.selected, 0, QUANTIZE_MODES.size() - 1)
		base["quantize_mode"] = str(QUANTIZE_MODES[m_idx]["id"])
	if _flatten_opt != null:
		base["cell_flatten"] = clampi(_flatten_opt.selected, 0, 3)
	if _pal_opt != null and not _pal_ids.is_empty():
		var pal_idx: int = clampi(_pal_opt.selected, 0, _pal_ids.size() - 1)
		base["palette_id"] = _pal_ids[pal_idx]
	base["reference_png_path"] = _ref_png_path
	base["merge_threshold"] = _merge_spin.value if _merge_spin != null else 30.0
	base["max_colors"] = int(_max_col_spin.value) if _max_col_spin != null else 16
	base["shading_steps"] = int(_shade_spin.value) if _shade_spin != null else 4
	base["max_saturation"] = (_sat_spin.value / 100.0) if _sat_spin != null else 0.74
	base["max_island"] = int(_island_spin.value) if _island_spin != null else 4
	base["mode_filter_passes"] = int(_mode_filt_spin.value) if _mode_filt_spin != null else 1
	base["protect_outline"] = _prot_out_chk == null or _prot_out_chk.button_pressed
	base["protect_night_glass"] = _prot_nfx_chk == null or _prot_nfx_chk.button_pressed
	base["protect_foliage"] = _prot_nfx_chk == null or _prot_nfx_chk.button_pressed
	base["unify_dark_grout"] = _unify_grout_chk == null or _unify_grout_chk.button_pressed
	base["absorb_specks"] = _absorb_speck_chk == null or _absorb_speck_chk.button_pressed
	return base


func refresh_preview() -> void:
	var path: String = get_current_target_path()
	if path.is_empty():
		_last_src_img = null
		if _before_tex_rect != null:
			_before_tex_rect.texture = null
		if _after_tex_rect != null:
			_after_tex_rect.texture = null
		if _swatch_rect != null:
			_swatch_rect.texture = null
		if _stats_lbl != null:
			_stats_lbl.text = "Pilih node Sprite2D, FileSystem, atau browse PNG untuk pratinjau."
		_update_action_buttons("")
		return

	var src_img: Image = LuminaPixelCleanerEngine.load_source_image(path, true, _backup_root)
	if src_img == null or src_img.is_empty():
		if _stats_lbl != null:
			_stats_lbl.text = "Gagal membaca gambar: %s" % path
		_update_action_buttons(path)
		return

	var opts: Dictionary = get_options()
	var res: Dictionary = LuminaPixelCleanerEngine.clean_image(src_img, opts)
	var clean_img: Image = res.get("image", null) as Image
	var st: Dictionary = res.get("stats", {}) as Dictionary
	var pal: PackedInt32Array = res.get("palette", PackedInt32Array()) as PackedInt32Array

	_last_src_img = src_img
	if _before_tex_rect != null:
		_before_tex_rect.texture = ImageTexture.create_from_image(src_img)
	if _after_tex_rect != null and clean_img != null:
		_after_tex_rect.texture = ImageTexture.create_from_image(clean_img)
	if _swatch_rect != null:
		var sw_img: Image = LuminaPixelPaletteQuantizer.build_palette_swatch_image(pal, 12)
		_swatch_rect.texture = ImageTexture.create_from_image(sw_img)
		_swatch_rect.custom_minimum_size = Vector2(float(sw_img.get_width()), float(sw_img.get_height()))

	_apply_preview_zoom()

	if _before_lbl != null:
		_before_lbl.text = "Sebelum (%dw)" % int(st.get("orig_colors", 0))
	if _after_lbl != null:
		_after_lbl.text = "Sesudah (%dw)" % int(st.get("clean_colors", 0))
	if _stats_lbl != null:
		_stats_lbl.text = (
			"%dx%d | Warna: %d->%d | Noise 1px: %d->%d (-%.0f%%)\n"
			+ "Magenta: %d->%d | Hitam#000: %d | Kaca Malam: %d px (%d ms)"
		) % [
			int(st.get("width", 0)),
			int(st.get("height", 0)),
			int(st.get("orig_colors", 0)),
			int(st.get("clean_colors", 0)),
			int(st.get("orig_iso1px", 0)),
			int(st.get("clean_iso1px", 0)),
			float(st.get("iso_drop_pct", 0.0)),
			int(st.get("orig_magenta", 0)),
			int(st.get("clean_magenta", 0)),
			int(st.get("orig_pure_black", 0)),
			int(st.get("clean_nfx_glass", 0)),
			int(st.get("elapsed_ms", 0)),
		]
	_update_action_buttons(path)


func set_status_message(msg: String) -> void:
	if _stats_lbl != null:
		_stats_lbl.text = msg


func _build_ui() -> void:
	add_theme_constant_override(&"separation", 4)

	var header: Label = Label.new()
	header.text = "Lumina Pixel Cleaner (AI -> Pixel Art)"
	add_child(header)

	var src_row: HBoxContainer = HBoxContainer.new()
	_node_btn = _make_btn("Dari Node", _on_pick_node_pressed)
	_fs_btn = _make_btn("FileSystem", _on_pick_fs_pressed)
	_browse_btn = _make_btn("Pilih PNG...", _on_browse_pressed)
	src_row.add_child(_node_btn)
	src_row.add_child(_fs_btn)
	src_row.add_child(_browse_btn)
	add_child(src_row)

	var tgt_row: HBoxContainer = HBoxContainer.new()
	_target_opt = OptionButton.new()
	_target_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_target_opt.clip_text = true
	_target_opt.disabled = true
	_target_opt.item_selected.connect(_on_target_selected)
	tgt_row.add_child(_target_opt)

	_batch_lbl = Label.new()
	_batch_lbl.text = "0 PNG"
	tgt_row.add_child(_batch_lbl)
	add_child(tgt_row)

	var preset_row: HBoxContainer = HBoxContainer.new()
	_preset_opt = OptionButton.new()
	_preset_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for p: Dictionary in LuminaPixelCleanerEngine.get_preset_list():
		_preset_ids.append(str(p["id"]))
		_preset_opt.add_item(str(p["label"]))
	_preset_opt.item_selected.connect(_on_preset_selected)
	preset_row.add_child(_preset_opt)

	_zoom_opt = OptionButton.new()
	for z: int in ZOOM_STEPS:
		_zoom_opt.add_item("Zoom Auto" if z == 0 else "%dx" % z)
	_zoom_opt.item_selected.connect(_on_zoom_selected)
	preset_row.add_child(_zoom_opt)
	add_child(preset_row)

	_mode_opt = OptionButton.new()
	for m: Dictionary in QUANTIZE_MODES:
		_mode_opt.add_item(str(m["label"]))
	_mode_opt.item_selected.connect(_on_mode_selected)
	add_child(_mode_opt)

	_flatten_opt = OptionButton.new()
	_flatten_opt.add_item("Rata Bidang: Mati (0)")
	_flatten_opt.add_item("Rata Bidang: Halus - Jaga Bevel (1)")
	_flatten_opt.add_item("Rata Bidang: Rapi Blok / Edit Manual (2)")
	_flatten_opt.add_item("Rata Bidang: Super Rata / Cel Flat (3)")
	_flatten_opt.item_selected.connect(_on_param_changed_idx)
	add_child(_flatten_opt)

	_pal_row = HBoxContainer.new()
	_pal_row.visible = false
	_pal_opt = OptionButton.new()
	_pal_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for cp: Dictionary in LuminaPixelPaletteQuantizer.get_curated_palette_list():
		_pal_ids.append(str(cp["id"]))
		_pal_opt.add_item(str(cp["label"]))
	_pal_ids.append("custom_png")
	_pal_opt.add_item("PNG Referensi Custom...")
	_pal_opt.item_selected.connect(_on_palette_selected)
	_pal_row.add_child(_pal_opt)

	_ref_btn = _make_btn("Ambil Ref", _on_browse_ref_pressed)
	_ref_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	_pal_row.add_child(_ref_btn)
	add_child(_pal_row)

	var prev_box: PanelContainer = PanelContainer.new()
	var prev_sb: StyleBoxFlat = StyleBoxFlat.new()
	prev_sb.bg_color = Color(0.11, 0.12, 0.15, 1.0)
	prev_sb.content_margin_left = 6.0
	prev_sb.content_margin_right = 6.0
	prev_sb.content_margin_top = 4.0
	prev_sb.content_margin_bottom = 4.0
	prev_box.add_theme_stylebox_override(&"panel", prev_sb)
	prev_box.custom_minimum_size = Vector2(0.0, 128.0)
	prev_box.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	prev_box.add_child(scroll)

	var cols: HBoxContainer = HBoxContainer.new()
	cols.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override(&"separation", 8)
	scroll.add_child(cols)

	var left_v: VBoxContainer = VBoxContainer.new()
	left_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_before_lbl = Label.new()
	_before_lbl.text = "Sebelum"
	_before_tex_rect = _make_preview_rect()
	left_v.add_child(_before_lbl)
	left_v.add_child(_before_tex_rect)

	var right_v: VBoxContainer = VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_after_lbl = Label.new()
	_after_lbl.text = "Sesudah"
	_after_tex_rect = _make_preview_rect()
	right_v.add_child(_after_lbl)
	right_v.add_child(_after_tex_rect)

	cols.add_child(left_v)
	cols.add_child(right_v)
	add_child(prev_box)

	var sw_scroll: ScrollContainer = ScrollContainer.new()
	sw_scroll.custom_minimum_size = Vector2(0.0, 22.0)
	sw_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	sw_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_swatch_rect = TextureRect.new()
	_swatch_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_swatch_rect.stretch_mode = TextureRect.STRETCH_KEEP
	sw_scroll.add_child(_swatch_rect)
	add_child(sw_scroll)

	_stats_lbl = Label.new()
	_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stats_lbl.text = "Pilih node Sprite2D, FileSystem, atau browse PNG."
	add_child(_stats_lbl)

	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override(&"h_separation", 8)
	grid.add_theme_constant_override(&"v_separation", 3)
	_max_col_spin = _make_labeled_spin(grid, "Warna Maks", 2.0, 128.0, 2.0, 16.0, "")
	_merge_spin = _make_labeled_spin(grid, "Gabung Warna", 0.0, 80.0, 2.0, 30.0, "")
	_shade_spin = _make_labeled_spin(grid, "Tingkat Shading", 0.0, 8.0, 1.0, 4.0, "")
	_sat_spin = _make_labeled_spin(grid, "Maks Saturasi", 20.0, 100.0, 2.0, 74.0, "%")
	_island_spin = _make_labeled_spin(grid, "Pulau Mikro", 0.0, 8.0, 1.0, 4.0, "px")
	_mode_filt_spin = _make_labeled_spin(grid, "Filter Mayoritas", 0.0, 3.0, 1.0, 1.0, "")
	add_child(grid)

	var chk_grid: GridContainer = GridContainer.new()
	chk_grid.columns = 2
	_prot_out_chk = _make_check(chk_grid, "Kunci Outline", true)
	_prot_nfx_chk = _make_check(chk_grid, "Kunci Kaca/Daun", true)
	_unify_grout_chk = _make_check(chk_grid, "Satukan Sela Gelap", true)
	_absorb_speck_chk = _make_check(chk_grid, "Serap Bintik Sudut", true)
	add_child(chk_grid)

	var act_row: HBoxContainer = HBoxContainer.new()
	_apply_one_btn = _make_btn("Terapkan PNG", _on_apply_one_pressed)
	_apply_all_btn = _make_btn("Terapkan Semua", _on_apply_all_pressed)
	_restore_btn = _make_btn("Pulihkan Asli", _on_restore_pressed)
	act_row.add_child(_apply_one_btn)
	act_row.add_child(_apply_all_btn)
	act_row.add_child(_restore_btn)
	add_child(act_row)
	_update_action_buttons("")


func _make_btn(title: String, cb: Callable) -> Button:
	var btn: Button = Button.new()
	btn.text = title
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.pressed.connect(cb)
	return btn


func _make_preview_rect() -> TextureRect:
	var tr: TextureRect = TextureRect.new()
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(120.0, 120.0)
	return tr


func _make_labeled_spin(
	grid: GridContainer,
	title: String,
	min_v: float,
	max_v: float,
	step_v: float,
	init_v: float,
	sfx: String
) -> SpinBox:
	var cell: HBoxContainer = HBoxContainer.new()
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lbl: Label = Label.new()
	lbl.text = title
	lbl.custom_minimum_size = Vector2(88.0, 0.0)
	var sb: SpinBox = SpinBox.new()
	sb.min_value = min_v
	sb.max_value = max_v
	sb.step = step_v
	sb.value = init_v
	sb.suffix = sfx
	sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sb.value_changed.connect(_on_param_changed_float)
	cell.add_child(lbl)
	cell.add_child(sb)
	grid.add_child(cell)
	return sb


func _make_check(grid: GridContainer, title: String, init_val: bool) -> CheckBox:
	var cb: CheckBox = CheckBox.new()
	cb.text = title
	cb.button_pressed = init_val
	cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cb.toggled.connect(_on_param_changed_bool)
	grid.add_child(cb)
	return cb


func _load_preset_to_ui(preset_id: String) -> void:
	_syncing_ui = true
	var pidx: int = _preset_ids.find(preset_id)
	if pidx >= 0 and _preset_opt != null:
		_preset_opt.select(pidx)
	var p: Dictionary = LuminaPixelCleanerEngine.get_preset_opts(preset_id)
	var qmode: String = str(p.get("quantize_mode", "kmeans"))
	if _mode_opt != null:
		for mi: int in QUANTIZE_MODES.size():
			if str(QUANTIZE_MODES[mi]["id"]) == qmode:
				_mode_opt.select(mi)
				break
	if _pal_opt != null:
		var pal_idx: int = _pal_ids.find(str(p.get("palette_id", "desa_cozy")))
		if pal_idx >= 0:
			_pal_opt.select(pal_idx)
	if _pal_row != null:
		_pal_row.visible = (qmode == "palette_snap")
	if _merge_spin != null:
		_merge_spin.set_value_no_signal(float(p["merge_threshold"]))
	if _max_col_spin != null:
		_max_col_spin.set_value_no_signal(float(p["max_colors"]))
	if _shade_spin != null:
		_shade_spin.set_value_no_signal(float(p["shading_steps"]))
	if _sat_spin != null:
		_sat_spin.set_value_no_signal(roundf(float(p["max_saturation"]) * 100.0))
	if _island_spin != null:
		_island_spin.set_value_no_signal(float(p["max_island"]))
	if _mode_filt_spin != null:
		_mode_filt_spin.set_value_no_signal(float(p.get("mode_filter_passes", 1)))
	if _flatten_opt != null:
		_flatten_opt.select(clampi(int(p.get("cell_flatten", 0)), 0, 3))
	if _prot_out_chk != null:
		_prot_out_chk.set_pressed_no_signal(bool(p["protect_outline"]))
	if _prot_nfx_chk != null:
		_prot_nfx_chk.set_pressed_no_signal(bool(p["protect_night_glass"]))
	if _unify_grout_chk != null:
		_unify_grout_chk.set_pressed_no_signal(bool(p.get("unify_dark_grout", true)))
	if _absorb_speck_chk != null:
		_absorb_speck_chk.set_pressed_no_signal(bool(p.get("absorb_specks", true)))
	_syncing_ui = false


func _apply_preview_zoom() -> void:
	if _last_src_img == null or _before_tex_rect == null or _after_tex_rect == null:
		return
	var iw: float = float(maxi(1, _last_src_img.get_width()))
	var ih: float = float(maxi(1, _last_src_img.get_height()))
	var z_idx: int = clampi(_zoom_opt.selected if _zoom_opt != null else 0, 0, ZOOM_STEPS.size() - 1)
	var z_val: int = ZOOM_STEPS[z_idx]
	var scale_f: float = 1.0
	if z_val == 0:
		var max_dim: float = maxf(iw, ih)
		if max_dim <= 140.0:
			scale_f = clampf(floorf(140.0 / max_dim), 1.0, 4.0)
		else:
			scale_f = clampf(145.0 / max_dim, 0.35, 1.0)
	else:
		scale_f = float(z_val)
	var disp: Vector2 = Vector2(maxf(48.0, roundf(iw * scale_f)), maxf(48.0, roundf(ih * scale_f)))
	_before_tex_rect.custom_minimum_size = disp
	_after_tex_rect.custom_minimum_size = disp


func _update_action_buttons(cur_path: String) -> void:
	var has_one: bool = not cur_path.is_empty()
	var has_many: bool = _target_paths.size() > 1
	var has_bak: bool = has_one and LuminaPixelCleanerEngine.has_backup(cur_path, _backup_root)
	if _apply_one_btn != null:
		_apply_one_btn.disabled = not has_one
	if _apply_all_btn != null:
		_apply_all_btn.disabled = not has_many
		_apply_all_btn.text = "Terapkan Semua (%d)" % _target_paths.size()
	if _restore_btn != null:
		_restore_btn.disabled = not has_bak


func _on_pick_node_pressed() -> void:
	pick_from_node_requested.emit()


func _on_pick_fs_pressed() -> void:
	pick_from_filesystem_requested.emit()


func _on_browse_pressed() -> void:
	browse_png_requested.emit()


func _on_browse_ref_pressed() -> void:
	browse_ref_png_requested.emit()


func _on_target_selected(_idx: int) -> void:
	refresh_preview()


func _on_preset_selected(idx: int) -> void:
	if idx >= 0 and idx < _preset_ids.size():
		_load_preset_to_ui(_preset_ids[idx])
		refresh_preview()


func _on_mode_selected(idx: int) -> void:
	if _pal_row != null:
		var is_snap: bool = idx >= 0 and idx < QUANTIZE_MODES.size() and str(QUANTIZE_MODES[idx]["id"]) == "palette_snap"
		_pal_row.visible = is_snap
	if not _syncing_ui:
		refresh_preview()


func _on_palette_selected(idx: int) -> void:
	if idx >= 0 and idx < _pal_ids.size() and _pal_ids[idx] == "custom_png" and _ref_png_path.is_empty():
		browse_ref_png_requested.emit()
		return
	if not _syncing_ui:
		refresh_preview()


func _on_zoom_selected(_idx: int) -> void:
	_apply_preview_zoom()


func _on_param_changed_idx(_idx: int) -> void:
	if not _syncing_ui:
		refresh_preview()


func _on_param_changed_float(_val: float) -> void:
	if not _syncing_ui:
		refresh_preview()


func _on_param_changed_bool(_pressed: bool) -> void:
	if not _syncing_ui:
		refresh_preview()


func _on_apply_one_pressed() -> void:
	var cur: String = get_current_target_path()
	if not cur.is_empty():
		var batch: Array[String] = [cur]
		apply_paths_requested.emit(batch, get_options())


func _on_apply_all_pressed() -> void:
	if not _target_paths.is_empty():
		apply_paths_requested.emit(get_target_paths(), get_options())


func _on_restore_pressed() -> void:
	var cur: String = get_current_target_path()
	if not cur.is_empty():
		var batch: Array[String] = [cur]
		restore_paths_requested.emit(batch)
