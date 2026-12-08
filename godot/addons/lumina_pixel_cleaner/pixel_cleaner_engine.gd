@tool
class_name LuminaPixelCleanerEngine
extends RefCounted
## Mesin pembersih pixel-art non-destruktif untuk Godot Editor & headless.
## Mendukung kuantisasi K-Means++ aset AI, kunci palet referensi, unify grout,
## filter mayoritas 3x3, pembersihan noise 1px/pulau mikro, & proteksi NightLightFx.

const DEFAULT_BACKUP_DIR: String = "user://lumina_pixel_cleaner_backups"
const WARM_INK: Vector3i = Vector3i(46, 30, 34)
const WARM_INK_INT: int = (46 << 16) | (30 << 8) | 34

const NEUTRAL_FALLBACKS: Array[int] = [
	(46 << 16) | (30 << 8) | 34,
	(74 << 16) | (70 << 8) | 72,
	(110 << 16) | (104 << 8) | 106,
	(116 << 16) | (87 << 8) | 74,
]

const PRESETS: Array[Dictionary] = [
	{
		"id": "ai_pixel_ketat",
		"label": "AI -> Pixel Art Ketat (16 Warna)",
		"quantize_mode": "kmeans",
		"palette_id": "desa_cozy",
		"reference_png_path": "",
		"merge_threshold": 30.0,
		"max_colors": 16,
		"shading_steps": 4,
		"max_saturation": 0.74,
		"max_island": 4,
		"despeckle_passes": 2,
		"mode_filter_passes": 1,
		"cell_flatten": 2,
		"unify_dark_grout": true,
		"absorb_specks": true,
		"clean_magenta": true,
		"binarize_alpha": true,
		"remove_orphans": true,
		"replace_pure_black": true,
		"protect_outline": true,
		"outline_lum": 46.0,
		"protect_night_glass": false,
		"protect_foliage": false,
	},
	{
		"id": "ai_material_6w",
		"label": "AI -> 1 Material / Atap (4-6 Warna)",
		"quantize_mode": "kmeans",
		"palette_id": "atap_terakota",
		"reference_png_path": "",
		"merge_threshold": 36.0,
		"max_colors": 6,
		"shading_steps": 3,
		"max_saturation": 0.72,
		"max_island": 5,
		"despeckle_passes": 2,
		"mode_filter_passes": 1,
		"cell_flatten": 2,
		"unify_dark_grout": true,
		"absorb_specks": true,
		"clean_magenta": true,
		"binarize_alpha": true,
		"remove_orphans": true,
		"replace_pure_black": true,
		"protect_outline": true,
		"outline_lum": 46.0,
		"protect_night_glass": false,
		"protect_foliage": false,
	},
	{
		"id": "palet_desa",
		"label": "Kunci Palet Desa Lumina (18 Warna)",
		"quantize_mode": "palette_snap",
		"palette_id": "desa_cozy",
		"reference_png_path": "",
		"merge_threshold": 0.0,
		"max_colors": 18,
		"shading_steps": 0,
		"max_saturation": 0.80,
		"max_island": 4,
		"despeckle_passes": 2,
		"mode_filter_passes": 1,
		"cell_flatten": 2,
		"unify_dark_grout": true,
		"absorb_specks": true,
		"clean_magenta": true,
		"binarize_alpha": true,
		"remove_orphans": true,
		"replace_pure_black": true,
		"protect_outline": true,
		"outline_lum": 44.0,
		"protect_night_glass": true,
		"protect_foliage": false,
	},
	{
		"id": "seimbang",
		"label": "Seimbang (Konsolidasi Halus)",
		"quantize_mode": "hue_merge",
		"palette_id": "desa_cozy",
		"reference_png_path": "",
		"merge_threshold": 44.0,
		"max_colors": 36,
		"shading_steps": 5,
		"max_saturation": 0.74,
		"max_island": 3,
		"despeckle_passes": 2,
		"mode_filter_passes": 0,
		"cell_flatten": 0,
		"unify_dark_grout": false,
		"absorb_specks": false,
		"clean_magenta": true,
		"binarize_alpha": true,
		"remove_orphans": true,
		"replace_pure_black": true,
		"protect_outline": true,
		"outline_lum": 42.0,
		"protect_night_glass": true,
		"protect_foliage": true,
	},
	{
		"id": "ringan",
		"label": "Ringan (Denoise Saja)",
		"quantize_mode": "hue_merge",
		"palette_id": "desa_cozy",
		"reference_png_path": "",
		"merge_threshold": 24.0,
		"max_colors": 0,
		"shading_steps": 0,
		"max_saturation": 0.90,
		"max_island": 2,
		"despeckle_passes": 1,
		"mode_filter_passes": 0,
		"cell_flatten": 0,
		"unify_dark_grout": false,
		"absorb_specks": false,
		"clean_magenta": true,
		"binarize_alpha": true,
		"remove_orphans": true,
		"replace_pure_black": true,
		"protect_outline": true,
		"outline_lum": 42.0,
		"protect_night_glass": true,
		"protect_foliage": true,
	},
	{
		"id": "sprite_kecil",
		"label": "Sprite / Prop Kecil (16 Warna)",
		"quantize_mode": "kmeans",
		"palette_id": "desa_cozy",
		"reference_png_path": "",
		"merge_threshold": 24.0,
		"max_colors": 16,
		"shading_steps": 4,
		"max_saturation": 0.78,
		"max_island": 2,
		"despeckle_passes": 2,
		"mode_filter_passes": 1,
		"cell_flatten": 1,
		"unify_dark_grout": true,
		"absorb_specks": true,
		"clean_magenta": true,
		"binarize_alpha": true,
		"remove_orphans": true,
		"replace_pure_black": true,
		"protect_outline": true,
		"outline_lum": 46.0,
		"protect_night_glass": false,
		"protect_foliage": false,
	},
]


static func get_preset_list() -> Array[Dictionary]:
	return PRESETS


static func get_preset_opts(preset_id: String) -> Dictionary:
	for p: Dictionary in PRESETS:
		if str(p["id"]) == preset_id:
			return p.duplicate(true)
	return PRESETS[0].duplicate(true)


static func clean_image(src_img: Image, opts: Dictionary = {}) -> Dictionary:
	var t0: int = Time.get_ticks_msec()
	if src_img == null or src_img.is_empty():
		return {"image": src_img, "stats": {"ok": false}, "palette": PackedInt32Array()}

	var cfg: Dictionary = get_preset_opts("ai_pixel_ketat")
	for k: Variant in opts.keys():
		cfg[k] = opts[k]

	var img: Image = src_img.duplicate() as Image
	if img.is_compressed():
		img.decompress()
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)

	var w: int = img.get_width()
	var h: int = img.get_height()
	var total: int = w * h
	var bytes: PackedByteArray = img.get_data()

	var packed: PackedInt32Array = PackedInt32Array()
	var alpha: PackedByteArray = PackedByteArray()
	packed.resize(total)
	alpha.resize(total)

	var orig_semi_alpha: int = 0
	var orig_pure_black: int = 0
	var orig_color_set: Dictionary = {}

	for i: int in total:
		var bi: int = i << 2
		var r: int = bytes[bi]
		var g: int = bytes[bi + 1]
		var b: int = bytes[bi + 2]
		var a: int = bytes[bi + 3]
		if a > 0 and a < 255:
			orig_semi_alpha += 1
		if a >= 128:
			alpha[i] = 1
			var pcol: int = (r << 16) | (g << 8) | b
			packed[i] = pcol
			orig_color_set[pcol] = true
			if pcol == 0:
				orig_pure_black += 1
		else:
			alpha[i] = 0
			packed[i] = 0

	var orig_opaque: int = _count_nonzero_bytes(alpha)
	var orig_iso: int = _count_iso1px(packed, alpha, w, h)
	var pre_masks: Dictionary = _build_masks(packed, alpha, w, h, cfg)
	var orig_nfx_glass: int = int(pre_masks["nfx_count"])
	var orig_magenta: int = _count_magenta(
		packed, alpha, pre_masks["outline"] as PackedByteArray,
		pre_masks["nfx"] as PackedByteArray,
		pre_masks["flower_zone"] as PackedByteArray
	)

	if bool(cfg.get("clean_magenta", true)):
		_remove_border_chroma_magenta(packed, alpha, w, h)

	if bool(cfg.get("remove_orphans", true)):
		_remove_orphan_pixels(packed, alpha, w, h)

	if bool(cfg.get("replace_pure_black", true)):
		for i: int in total:
			if alpha[i] != 0 and packed[i] == 0:
				packed[i] = WARM_INK_INT

	var masks: Dictionary = _build_masks(packed, alpha, w, h, cfg)
	var outline_mask: PackedByteArray = masks["outline"] as PackedByteArray
	var nfx_mask: PackedByteArray = masks["nfx"] as PackedByteArray
	var flower_zone: PackedByteArray = masks["flower_zone"] as PackedByteArray
	var protected_mask: PackedByteArray = masks["protected"] as PackedByteArray
	var editable: PackedByteArray = masks["editable"] as PackedByteArray

	if bool(cfg.get("absorb_specks", true)):
		_absorb_interior_dark_specks(packed, alpha, outline_mask, editable, w, h)

	var flatten_level: int = clampi(int(cfg.get("cell_flatten", 0)), 0, 3)
	var seam_mask: PackedByteArray = PackedByteArray()
	if flatten_level >= 1:
		var out_lum_cfg: float = float(cfg.get("outline_lum", 46.0))
		seam_mask = _detect_soft_seams(packed, alpha, outline_mask, nfx_mask, w, h, out_lum_cfg)
	else:
		seam_mask.resize(total)

	if bool(cfg.get("clean_magenta", true)):
		_stage_clean_magenta(packed, alpha, outline_mask, nfx_mask, flower_zone, w, h)

	var max_sat: float = float(cfg.get("max_saturation", 0.74))
	if max_sat < 0.99:
		_stage_cap_saturation(packed, editable, max_sat)

	var qmode: String = str(cfg.get("quantize_mode", "kmeans"))
	var target_palette: PackedInt32Array = PackedInt32Array()
	if qmode == "palette_snap":
		target_palette = _resolve_target_palette(cfg)

	if bool(cfg.get("unify_dark_grout", true)) and bool(cfg.get("protect_outline", true)):
		_unify_outline_grout(packed, outline_mask, nfx_mask, target_palette)

	if qmode == "palette_snap" and not target_palette.is_empty():
		LuminaPixelPaletteQuantizer.snap_to_palette(packed, editable, target_palette)
	elif qmode == "kmeans":
		var max_c: int = maxi(2, int(cfg.get("max_colors", 16)))
		var prot_cnt: int = _count_protected_only_colors(packed, alpha, editable, protected_mask)
		var target_k: int = maxi(2, max_c - prot_cnt)
		LuminaPixelPaletteQuantizer.quantize_kmeans(packed, editable, target_k, 10)
	else:
		var shade_steps: int = int(cfg.get("shading_steps", 5))
		if shade_steps >= 2:
			_stage_quantize_shading(packed, editable, shade_steps, cfg)
		var merge_thresh: float = float(cfg.get("merge_threshold", 44.0))
		var max_colors: int = int(cfg.get("max_colors", 36))
		_stage_consolidate_palette(packed, alpha, editable, protected_mask, merge_thresh, max_colors)

	if (qmode == "palette_snap" or qmode == "kmeans") and bool(cfg.get("protect_night_glass", true)):
		_consolidate_noisy_nfx(packed, alpha, nfx_mask)

	if flatten_level >= 1:
		_stage_flatten_cells(packed, editable, seam_mask, w, h, flatten_level)

	var post_editable: PackedByteArray = editable
	if flatten_level >= 1:
		post_editable = editable.duplicate()
		for i: int in total:
			if seam_mask[i] != 0:
				post_editable[i] = 0

	var exclude_src: PackedByteArray = PackedByteArray()
	exclude_src.resize(total)
	for i: int in total:
		if outline_mask[i] != 0 or nfx_mask[i] != 0 or seam_mask[i] != 0:
			exclude_src[i] = 1

	var mode_passes: int = clampi(int(cfg.get("mode_filter_passes", 0)), 0, 3)
	for _mp: int in mode_passes:
		_pass_majority_filter(packed, alpha, post_editable, exclude_src, w, h)

	var absorb_high: bool = bool(cfg.get("absorb_specks", true))
	var d_passes: int = int(cfg.get("despeckle_passes", 2))
	var max_island: int = int(cfg.get("max_island", 3))
	if d_passes >= 1:
		_pass_isolated_1px(packed, alpha, post_editable, exclude_src, w, h, absorb_high)
	if max_island >= 2:
		_pass_micro_islands(packed, alpha, post_editable, exclude_src, w, h, max_island)
	if d_passes >= 2:
		_pass_isolated_1px(packed, alpha, post_editable, exclude_src, w, h, absorb_high)

	if bool(cfg.get("replace_pure_black", true)):
		for i: int in total:
			if alpha[i] != 0 and packed[i] == 0:
				packed[i] = WARM_INK_INT

	var bin_alpha: bool = bool(cfg.get("binarize_alpha", true))
	var out_bytes: PackedByteArray = PackedByteArray()
	out_bytes.resize(total * 4)
	var clean_color_set: Dictionary = {}
	var clean_pure_black: int = 0
	var clean_semi_alpha: int = 0

	for i: int in total:
		var bi: int = i << 2
		if alpha[i] == 0:
			out_bytes[bi] = 0
			out_bytes[bi + 1] = 0
			out_bytes[bi + 2] = 0
			out_bytes[bi + 3] = 0 if bin_alpha else bytes[bi + 3]
			if not bin_alpha and bytes[bi + 3] > 0:
				clean_semi_alpha += 1
			continue
		var pcol: int = packed[i]
		out_bytes[bi] = (pcol >> 16) & 0xFF
		out_bytes[bi + 1] = (pcol >> 8) & 0xFF
		out_bytes[bi + 2] = pcol & 0xFF
		var oa: int = 255 if bin_alpha else maxi(128, bytes[bi + 3])
		out_bytes[bi + 3] = oa
		if oa < 255:
			clean_semi_alpha += 1
		clean_color_set[pcol] = true
		if pcol == 0:
			clean_pure_black += 1

	var out_img: Image = Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, out_bytes)
	var post_masks: Dictionary = _build_masks(packed, alpha, w, h, cfg)
	var clean_iso: int = _count_iso1px(packed, alpha, w, h)
	var clean_opaque: int = _count_nonzero_bytes(alpha)
	var clean_magenta: int = _count_magenta(
		packed, alpha, post_masks["outline"] as PackedByteArray,
		post_masks["nfx"] as PackedByteArray,
		post_masks["flower_zone"] as PackedByteArray
	)
	var drop_pct: float = 0.0
	if orig_iso > 0:
		drop_pct = 100.0 * (1.0 - float(clean_iso) / float(orig_iso))

	var pal_raw: PackedInt32Array = PackedInt32Array()
	for kv: Variant in clean_color_set.keys():
		pal_raw.append(int(kv))
	var sorted_pal: PackedInt32Array = LuminaPixelPaletteQuantizer.sort_palette_by_luma(pal_raw)

	return {
		"image": out_img,
		"palette": sorted_pal,
		"stats": {
			"ok": true,
			"width": w,
			"height": h,
			"orig_opaque": orig_opaque,
			"clean_opaque": clean_opaque,
			"orig_colors": orig_color_set.size(),
			"clean_colors": clean_color_set.size(),
			"orig_iso1px": orig_iso,
			"clean_iso1px": clean_iso,
			"iso_drop_pct": drop_pct,
			"orig_magenta": orig_magenta,
			"clean_magenta": clean_magenta,
			"orig_semi_alpha": orig_semi_alpha,
			"clean_semi_alpha": clean_semi_alpha,
			"orig_pure_black": orig_pure_black,
			"clean_pure_black": clean_pure_black,
			"orig_nfx_glass": orig_nfx_glass,
			"clean_nfx_glass": int(post_masks["nfx_count"]),
			"elapsed_ms": Time.get_ticks_msec() - t0,
		},
	}


static func backup_path_for(
	res_path: String,
	backup_root: String = DEFAULT_BACKUP_DIR
) -> String:
	var rel: String = res_path
	if rel.begins_with("res://"):
		rel = rel.substr(6)
	elif rel.begins_with("user://"):
		rel = rel.substr(7)
	else:
		rel = rel.trim_prefix("/")
	return backup_root.path_join(rel)


static func has_backup(
	res_path: String,
	backup_root: String = DEFAULT_BACKUP_DIR
) -> bool:
	var bpath: String = ProjectSettings.globalize_path(backup_path_for(res_path, backup_root))
	return FileAccess.file_exists(bpath)


static func ensure_backup(
	res_path: String,
	backup_root: String = DEFAULT_BACKUP_DIR
) -> bool:
	var abs_src: String = ProjectSettings.globalize_path(res_path)
	var abs_dst: String = ProjectSettings.globalize_path(backup_path_for(res_path, backup_root))
	if FileAccess.file_exists(abs_dst):
		return true
	if not FileAccess.file_exists(abs_src):
		return false
	var dir_err: Error = DirAccess.make_dir_recursive_absolute(abs_dst.get_base_dir())
	if dir_err != OK and dir_err != ERR_ALREADY_EXISTS:
		return false
	var raw: PackedByteArray = FileAccess.get_file_as_bytes(abs_src)
	if raw.is_empty():
		return false
	var wf: FileAccess = FileAccess.open(abs_dst, FileAccess.WRITE)
	if wf == null:
		return false
	wf.store_buffer(raw)
	wf.close()
	return true


static func load_source_image(
	res_path: String,
	use_backup_if_available: bool = true,
	backup_root: String = DEFAULT_BACKUP_DIR
) -> Image:
	var target_path: String = res_path
	if use_backup_if_available and has_backup(res_path, backup_root):
		target_path = backup_path_for(res_path, backup_root)
	var abs_path: String = ProjectSettings.globalize_path(target_path)
	if not FileAccess.file_exists(abs_path):
		return null
	var img: Image = Image.load_from_file(abs_path)
	if img != null and not img.is_empty() and img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	return img


static func apply_clean_to_file(
	res_path: String,
	opts: Dictionary,
	backup_root: String = DEFAULT_BACKUP_DIR
) -> Dictionary:
	if not ensure_backup(res_path, backup_root):
		return {"ok": false, "error": "Gagal membuat cadangan: %s" % res_path}
	var src_img: Image = load_source_image(res_path, true, backup_root)
	if src_img == null or src_img.is_empty():
		return {"ok": false, "error": "Gagal memuat gambar: %s" % res_path}
	var res: Dictionary = clean_image(src_img, opts)
	var out_img: Image = res.get("image", null) as Image
	if out_img == null or out_img.is_empty():
		return {"ok": false, "error": "Hasil bersih kosong."}
	var abs_target: String = ProjectSettings.globalize_path(res_path)
	var err: Error = out_img.save_png(abs_target)
	if err != OK:
		return {"ok": false, "error": "Gagal menyimpan PNG (kode %d)" % err}
	var stats: Dictionary = res["stats"] as Dictionary
	stats["path"] = res_path
	return stats


static func restore_from_backup(
	res_path: String,
	backup_root: String = DEFAULT_BACKUP_DIR
) -> bool:
	var abs_bak: String = ProjectSettings.globalize_path(backup_path_for(res_path, backup_root))
	var abs_dst: String = ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_bak):
		return false
	var raw: PackedByteArray = FileAccess.get_file_as_bytes(abs_bak)
	if raw.is_empty():
		return false
	var wf: FileAccess = FileAccess.open(abs_dst, FileAccess.WRITE)
	if wf == null:
		return false
	wf.store_buffer(raw)
	wf.close()
	return true


static func collect_png_paths_from_node(node: Node) -> Array[String]:
	var found: Dictionary = {}
	var out: Array[String] = []
	if node == null:
		return out
	_scan_node_textures(node, found)
	for k: Variant in found.keys():
		out.append(str(k))
	out.sort()
	return out


static func collect_png_paths_from_selection(paths: PackedStringArray) -> Array[String]:
	var found: Dictionary = {}
	for p: String in paths:
		if p.to_lower().ends_with(".png"):
			found[p] = true
		elif DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(p)):
			_scan_dir_pngs(p, found, 0)
	var out: Array[String] = []
	for k: Variant in found.keys():
		out.append(str(k))
	out.sort()
	return out


static func _resolve_target_palette(cfg: Dictionary) -> PackedInt32Array:
	var pid: String = str(cfg.get("palette_id", "desa_cozy"))
	var ref_path: String = str(cfg.get("reference_png_path", ""))
	if pid == "custom_png" and not ref_path.is_empty():
		var ref_img: Image = load_source_image(ref_path, false)
		if ref_img != null and not ref_img.is_empty():
			var max_c: int = int(cfg.get("max_colors", 32))
			return LuminaPixelPaletteQuantizer.extract_palette_from_image(
				ref_img, 32 if max_c <= 0 else maxi(2, max_c)
			)
	return LuminaPixelPaletteQuantizer.get_curated_palette_colors(pid)


static func _count_protected_only_colors(
	packed: PackedInt32Array,
	alpha: PackedByteArray,
	editable: PackedByteArray,
	protected_mask: PackedByteArray
) -> int:
	var prot: Dictionary = {}
	for i: int in packed.size():
		if alpha[i] != 0 and editable[i] == 0 and protected_mask[i] != 0:
			prot[packed[i]] = true
	return prot.size()


static func _unify_outline_grout(
	packed: PackedInt32Array,
	outline_mask: PackedByteArray,
	nfx_mask: PackedByteArray,
	target_palette: PackedInt32Array
) -> void:
	var counts: Dictionary = {}
	for i: int in packed.size():
		if outline_mask[i] != 0 and nfx_mask[i] == 0:
			var c: int = packed[i]
			counts[c] = int(counts.get(c, 0)) + 1
	if counts.is_empty():
		return

	var dom: int = _most_common_key(counts)
	if dom == 0:
		dom = WARM_INK_INT

	if not target_palette.is_empty():
		var best_p: int = dom
		var best_d: float = 1e9
		for pc: int in target_palette:
			if _lum(pc) <= 72.0:
				var d: float = _perceptual_dist(dom, pc)
				if d < best_d:
					best_d = d
					best_p = pc
		dom = best_p

	for i: int in packed.size():
		if outline_mask[i] != 0 and nfx_mask[i] == 0:
			packed[i] = dom


static func _absorb_interior_dark_specks(
	packed: PackedInt32Array,
	alpha: PackedByteArray,
	outline_mask: PackedByteArray,
	editable: PackedByteArray,
	w: int,
	h: int
) -> void:
	var updates: Array[Vector2i] = []
	for y: int in range(1, h - 1):
		var row: int = y * w
		for x: int in range(1, w - 1):
			var idx: int = row + x
			if outline_mask[idx] == 0:
				continue
			if (
				alpha[idx - 1] == 0 or alpha[idx + 1] == 0
				or alpha[idx - w] == 0 or alpha[idx + w] == 0
			):
				continue
			var out_nb: int = 0
			var fill_cols: Dictionary = {}
			var fill_cnt: int = 0
			for ni: int in [idx - 1, idx + 1, idx - w, idx + w]:
				if outline_mask[ni] != 0:
					out_nb += 1
				elif editable[ni] != 0:
					var nc: int = packed[ni]
					fill_cols[nc] = int(fill_cols.get(nc, 0)) + 1
					fill_cnt += 1
			if out_nb == 0 and fill_cnt >= 3:
				updates.append(Vector2i(idx, _most_common_key(fill_cols)))
	for u: Vector2i in updates:
		packed[u.x] = u.y
		outline_mask[u.x] = 0
		editable[u.x] = 1


static func _remove_border_chroma_magenta(
	packed: PackedInt32Array,
	alpha: PackedByteArray,
	w: int,
	h: int
) -> void:
	if w < 2 or h < 2:
		return
	var corners: Array[int] = [0, w - 1, (h - 1) * w, h * w - 1]
	var mag_corners: int = 0
	for ci: int in corners:
		if alpha[ci] == 0:
			continue
		var cp: int = packed[ci]
		var cr: int = (cp >> 16) & 0xFF
		var cg: int = (cp >> 8) & 0xFF
		var cb: int = cp & 0xFF
		if cr >= 175 and cb >= 150 and cg <= 105 and cr > cg + 70 and cb > cg + 55:
			mag_corners += 1
	if mag_corners < 2:
		return

	var total: int = w * h
	var cleared: PackedByteArray = PackedByteArray()
	var queue: PackedInt32Array = PackedInt32Array()
	cleared.resize(total)

	for y: int in h:
		var row: int = y * w
		for x: int in w:
			if x != 0 and x != w - 1 and y != 0 and y != h - 1:
				continue
			var idx: int = row + x
			if alpha[idx] == 0 or cleared[idx] != 0:
				continue
			var p: int = packed[idx]
			var r: int = (p >> 16) & 0xFF
			var g: int = (p >> 8) & 0xFF
			var b: int = p & 0xFF
			if r > g + 35 and b > g + 25 and (r + b) > 2 * g + 95:
				cleared[idx] = 1
				alpha[idx] = 0
				packed[idx] = 0
				queue.append(idx)

	var head: int = 0
	while head < queue.size():
		var cur: int = queue[head]
		head += 1
		@warning_ignore("integer_division")
		var cy: int = cur / w
		var cx: int = cur % w
		for off: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
			var nx: int = cx + off.x
			var ny: int = cy + off.y
			if nx < 0 or nx >= w or ny < 0 or ny >= h:
				continue
			var ni: int = ny * w + nx
			if alpha[ni] == 0 or cleared[ni] != 0:
				continue
			var np: int = packed[ni]
			var nr: int = (np >> 16) & 0xFF
			var ng: int = (np >> 8) & 0xFF
			var nb: int = np & 0xFF
			if nr > ng + 35 and nb > ng + 25 and (nr + nb) > 2 * ng + 95:
				cleared[ni] = 1
				alpha[ni] = 0
				packed[ni] = 0
				queue.append(ni)

	var halo: Array[int] = []
	for y: int in h:
		var row: int = y * w
		for x: int in w:
			var idx: int = row + x
			if alpha[idx] == 0:
				continue
			var has_cleared_nb: bool = (
				(x > 0 and cleared[idx - 1] != 0)
				or (x + 1 < w and cleared[idx + 1] != 0)
				or (y > 0 and cleared[idx - w] != 0)
				or (y + 1 < h and cleared[idx + w] != 0)
			)
			if not has_cleared_nb:
				continue
			var hp: int = packed[idx]
			var hr: int = (hp >> 16) & 0xFF
			var hg: int = (hp >> 8) & 0xFF
			var hb: int = hp & 0xFF
			if hr > hg + 14 and hb > hg + 10 and hg < 95 and (hr + hb) > 2 * hg + 55:
				halo.append(idx)
	for hi: int in halo:
		alpha[hi] = 0
		packed[hi] = 0


static func _consolidate_noisy_nfx(
	packed: PackedInt32Array,
	alpha: PackedByteArray,
	nfx_mask: PackedByteArray
) -> void:
	var total: int = packed.size()
	var blue_mask: PackedByteArray = PackedByteArray()
	var stain_mask: PackedByteArray = PackedByteArray()
	blue_mask.resize(total)
	stain_mask.resize(total)
	var blue_cols: Dictionary = {}
	var stain_cols: Dictionary = {}

	for i: int in total:
		if alpha[i] == 0 or nfx_mask[i] == 0:
			continue
		var pc: int = packed[i]
		var r: int = (pc >> 16) & 0xFF
		var g: int = (pc >> 8) & 0xFF
		var b: int = pc & 0xFF
		var vmax: int = maxi(r, maxi(g, b))
		if b > r + 10 and b * 100 >= g * 88 and vmax >= 36 and vmax < 220:
			blue_mask[i] = 1
			blue_cols[pc] = true
		elif r > g + 13 and b > g + 8 and vmax >= 30 and vmax <= 72:
			stain_mask[i] = 1
			stain_cols[pc] = true

	if blue_cols.size() > 8:
		LuminaPixelPaletteQuantizer.quantize_kmeans(packed, blue_mask, 3, 8)
		for i: int in total:
			if blue_mask[i] != 0:
				var pc: int = packed[i]
				var r: int = (pc >> 16) & 0xFF
				var g: int = (pc >> 8) & 0xFF
				var b: int = clampi(pc & 0xFF, 36, 219)
				if b <= r + 10:
					r = maxi(0, b - 11)
				if b * 100 < g * 88:
					@warning_ignore("integer_division")
					g = maxi(0, (b * 100) / 88)
				packed[i] = (r << 16) | (g << 8) | b

	if stain_cols.size() > 4:
		LuminaPixelPaletteQuantizer.quantize_kmeans(packed, stain_mask, 2, 8)
		for i: int in total:
			if stain_mask[i] != 0:
				var pc: int = packed[i]
				var r: int = clampi((pc >> 16) & 0xFF, 0, 72)
				var g: int = clampi((pc >> 8) & 0xFF, 0, 58)
				var b: int = clampi(pc & 0xFF, 0, 72)
				var vmax: int = maxi(r, maxi(g, b))
				if vmax < 30:
					r = maxi(r, 30)
				if r <= g + 13:
					r = clampi(g + 14, 30, 72)
				if b <= g + 8:
					b = clampi(g + 9, 30, 72)
				if maxi(r, maxi(g, b)) > 72:
					g = mini(g, 58)
					r = mini(r, 72)
					b = mini(b, 72)
				packed[i] = (r << 16) | (g << 8) | b


static func _pass_majority_filter(
	packed: PackedInt32Array,
	alpha: PackedByteArray,
	editable: PackedByteArray,
	exclude_src: PackedByteArray,
	w: int,
	h: int
) -> void:
	var updates: Array[Vector2i] = []
	for y: int in h:
		var row: int = y * w
		for x: int in w:
			var idx: int = row + x
			if editable[idx] == 0:
				continue
			var cur: int = packed[idx]
			var counts: Dictionary = {}
			var cur_nbr8: int = 0
			var valid_n: int = 0
			for dy: int in range(-1, 2):
				var ny: int = y + dy
				if ny < 0 or ny >= h:
					continue
				var nrow: int = ny * w
				for dx: int in range(-1, 2):
					if dy == 0 and dx == 0:
						continue
					var nx: int = x + dx
					if nx < 0 or nx >= w:
						continue
					var ni: int = nrow + nx
					if alpha[ni] != 0 and exclude_src[ni] == 0:
						var nc: int = packed[ni]
						if nc == cur:
							cur_nbr8 += 1
						counts[nc] = int(counts.get(nc, 0)) + 1
						valid_n += 1
			if valid_n < 5 or cur_nbr8 > 1:
				continue
			var top_col: int = _most_common_key(counts)
			var top_cnt: int = int(counts[top_col])
			if top_col != cur and top_cnt >= 5:
				updates.append(Vector2i(idx, top_col))
	for u: Vector2i in updates:
		packed[u.x] = u.y


static func _scan_node_textures(node: Node, found: Dictionary) -> void:
	if node is Sprite2D:
		_record_texture_path((node as Sprite2D).texture, found)
	elif node is TextureRect:
		_record_texture_path((node as TextureRect).texture, found)
	elif node is NinePatchRect:
		_record_texture_path((node as NinePatchRect).texture, found)
	for ch: Node in node.get_children():
		_scan_node_textures(ch, found)


static func _record_texture_path(tex: Texture2D, found: Dictionary) -> void:
	if tex == null:
		return
	var target: Texture2D = tex
	if tex is AtlasTexture and (tex as AtlasTexture).atlas != null:
		target = (tex as AtlasTexture).atlas
	var rpath: String = target.resource_path
	if rpath.to_lower().ends_with(".png"):
		found[rpath] = true


static func _scan_dir_pngs(dir_path: String, found: Dictionary, depth: int) -> void:
	if depth > 4:
		return
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	for f: String in dir.get_files():
		if f.to_lower().ends_with(".png"):
			found[dir_path.path_join(f)] = true
	for sub: String in dir.get_directories():
		if sub.begins_with("."):
			continue
		_scan_dir_pngs(dir_path.path_join(sub), found, depth + 1)


static func _build_masks(
	packed: PackedInt32Array,
	alpha: PackedByteArray,
	w: int,
	h: int,
	cfg: Dictionary
) -> Dictionary:
	var total: int = w * h
	var outline_mask: PackedByteArray = PackedByteArray()
	var nfx_mask: PackedByteArray = PackedByteArray()
	var green_leaves: PackedByteArray = PackedByteArray()
	var protected_mask: PackedByteArray = PackedByteArray()
	var editable: PackedByteArray = PackedByteArray()
	outline_mask.resize(total)
	nfx_mask.resize(total)
	green_leaves.resize(total)
	protected_mask.resize(total)
	editable.resize(total)

	var prot_out: bool = bool(cfg.get("protect_outline", true))
	var out_lum: float = float(cfg.get("outline_lum", 46.0))
	var prot_nfx: bool = bool(cfg.get("protect_night_glass", true))
	var prot_fol: bool = bool(cfg.get("protect_foliage", true))
	var nfx_count: int = 0

	for i: int in total:
		if alpha[i] == 0:
			continue
		var pcol: int = packed[i]
		var r: int = (pcol >> 16) & 0xFF
		var g: int = (pcol >> 8) & 0xFF
		var b: int = pcol & 0xFF
		var lum: float = 0.299 * float(r) + 0.587 * float(g) + 0.114 * float(b)

		var vmax: int = maxi(r, maxi(g, b))
		var is_nfx_blue: bool = b > r + 10 and b * 100 >= g * 88 and vmax >= 36 and vmax < 220
		var is_nfx_stained: bool = r > g + 13 and b > g + 8 and vmax >= 30 and vmax <= 72
		if prot_nfx and (is_nfx_blue or is_nfx_stained):
			nfx_mask[i] = 1
			nfx_count += 1
		elif prot_out and lum <= out_lum:
			outline_mask[i] = 1

		if prot_fol and g > r + 6 and g >= b and lum >= 45.0:
			green_leaves[i] = 1

	var flower_zone: PackedByteArray = (
		_dilate_circle_5(green_leaves, w, h) if prot_fol else PackedByteArray()
	)
	if flower_zone.is_empty():
		flower_zone.resize(total)

	for i: int in total:
		if alpha[i] == 0:
			continue
		var pcol: int = packed[i]
		var r: int = (pcol >> 16) & 0xFF
		var g: int = (pcol >> 8) & 0xFF
		var b: int = pcol & 0xFF
		var lum: float = 0.299 * float(r) + 0.587 * float(g) + 0.114 * float(b)
		var bright_flw: bool = prot_fol and flower_zone[i] != 0 and lum >= 200.0
		if outline_mask[i] != 0 or nfx_mask[i] != 0 or bright_flw:
			protected_mask[i] = 1
		else:
			editable[i] = 1

	return {
		"outline": outline_mask,
		"nfx": nfx_mask,
		"nfx_count": nfx_count,
		"flower_zone": flower_zone,
		"protected": protected_mask,
		"editable": editable,
	}


static func _dilate_circle_5(src: PackedByteArray, w: int, h: int) -> PackedByteArray:
	var tmp: PackedByteArray = PackedByteArray()
	var out: PackedByteArray = PackedByteArray()
	tmp.resize(w * h)
	out.resize(w * h)
	for y: int in h:
		var row: int = y * w
		for x: int in w:
			if src[row + x] == 0:
				continue
			for nx: int in range(maxi(0, x - 5), mini(w - 1, x + 5) + 1):
				tmp[row + nx] = 1
	for y: int in h:
		var y0: int = maxi(0, y - 5)
		var y1: int = mini(h - 1, y + 5)
		for x: int in w:
			if tmp[y * w + x] == 0:
				continue
			for ny: int in range(y0, y1 + 1):
				out[ny * w + x] = 1
	return out


static func _remove_orphan_pixels(
	packed: PackedInt32Array,
	alpha: PackedByteArray,
	w: int,
	h: int
) -> void:
	var to_clear: Array[int] = []
	for y: int in h:
		var row: int = y * w
		for x: int in w:
			var idx: int = row + x
			if alpha[idx] == 0:
				continue
			var n8: int = 0
			for dy: int in range(-1, 2):
				var ny: int = y + dy
				if ny < 0 or ny >= h:
					continue
				var nrow: int = ny * w
				for dx: int in range(-1, 2):
					if dy == 0 and dx == 0:
						continue
					var nx: int = x + dx
					if nx >= 0 and nx < w and alpha[nrow + nx] != 0:
						n8 += 1
			if n8 <= 1:
				to_clear.append(idx)
	for idx: int in to_clear:
		alpha[idx] = 0
		packed[idx] = 0


static func _count_iso1px(
	packed: PackedInt32Array,
	alpha: PackedByteArray,
	w: int,
	h: int
) -> int:
	var iso: int = 0
	for y: int in h:
		var row: int = y * w
		for x: int in w:
			var idx: int = row + x
			if alpha[idx] == 0:
				continue
			var c: int = packed[idx]
			var same: bool = false
			if x > 0 and alpha[idx - 1] != 0 and packed[idx - 1] == c:
				same = true
			elif x + 1 < w and alpha[idx + 1] != 0 and packed[idx + 1] == c:
				same = true
			elif y > 0 and alpha[idx - w] != 0 and packed[idx - w] == c:
				same = true
			elif y + 1 < h and alpha[idx + w] != 0 and packed[idx + w] == c:
				same = true
			if not same:
				iso += 1
	return iso


static func _count_nonzero_bytes(arr: PackedByteArray) -> int:
	var cnt: int = 0
	for b: int in arr:
		if b != 0:
			cnt += 1
	return cnt


static func _is_magenta_col(pcol: int) -> bool:
	var r: int = (pcol >> 16) & 0xFF
	var g: int = (pcol >> 8) & 0xFF
	var b: int = pcol & 0xFF
	var lum: float = 0.299 * float(r) + 0.587 * float(g) + 0.114 * float(b)
	return r > g + 14 and b > g + 6 and lum < 165.0


static func _count_magenta(
	packed: PackedInt32Array,
	alpha: PackedByteArray,
	outline_mask: PackedByteArray,
	nfx_mask: PackedByteArray,
	flower_zone: PackedByteArray
) -> int:
	var cnt: int = 0
	for i: int in alpha.size():
		if alpha[i] != 0 and outline_mask[i] == 0 and nfx_mask[i] == 0 and flower_zone[i] == 0:
			if _is_magenta_col(packed[i]):
				cnt += 1
	return cnt


static func _stage_clean_magenta(
	packed: PackedInt32Array,
	alpha: PackedByteArray,
	outline_mask: PackedByteArray,
	nfx_mask: PackedByteArray,
	flower_zone: PackedByteArray,
	w: int,
	h: int
) -> void:
	var mag_idx: Array[int] = []
	var mag_flag: PackedByteArray = PackedByteArray()
	mag_flag.resize(w * h)
	for i: int in w * h:
		if alpha[i] != 0 and outline_mask[i] == 0 and nfx_mask[i] == 0 and flower_zone[i] == 0:
			if _is_magenta_col(packed[i]):
				mag_flag[i] = 1
				mag_idx.append(i)
	if mag_idx.is_empty():
		return

	var updates: Dictionary = {}
	for idx: int in mag_idx:
		@warning_ignore("integer_division")
		var y: int = idx / w
		var x: int = idx % w
		var counts: Dictionary = {}
		for dy: int in range(-2, 3):
			var ny: int = y + dy
			if ny < 0 or ny >= h:
				continue
			var nrow: int = ny * w
			for dx: int in range(-2, 3):
				var nx: int = x + dx
				if nx < 0 or nx >= w:
					continue
				var ni: int = nrow + nx
				if alpha[ni] != 0 and outline_mask[ni] == 0 and nfx_mask[ni] == 0 and mag_flag[ni] == 0:
					var nc: int = packed[ni]
					counts[nc] = int(counts.get(nc, 0)) + 1
		if not counts.is_empty():
			updates[idx] = _most_common_key(counts)
		else:
			var cur: int = packed[idx]
			var best_fb: int = NEUTRAL_FALLBACKS[0]
			var best_d: float = 1e9
			for fb: int in NEUTRAL_FALLBACKS:
				var d: float = _perceptual_dist(cur, fb)
				if d < best_d:
					best_d = d
					best_fb = fb
			updates[idx] = best_fb
	for k: Variant in updates.keys():
		packed[int(k)] = int(updates[k])


static func _stage_cap_saturation(
	packed: PackedInt32Array,
	editable: PackedByteArray,
	max_sat: float
) -> void:
	var remap: Dictionary = {}
	for i: int in packed.size():
		if editable[i] == 0:
			continue
		var c: int = packed[i]
		if remap.has(c):
			packed[i] = int(remap[c])
			continue
		var col: Color = Color(
			float((c >> 16) & 0xFF) / 255.0,
			float((c >> 8) & 0xFF) / 255.0,
			float(c & 0xFF) / 255.0,
			1.0
		)
		var nc: int = c
		if col.s > max_sat:
			var capped: Color = Color.from_hsv(col.h, max_sat, col.v, 1.0)
			nc = (
				(clampi(int(roundf(capped.r * 255.0)), 0, 255) << 16)
				| (clampi(int(roundf(capped.g * 255.0)), 0, 255) << 8)
				| clampi(int(roundf(capped.b * 255.0)), 0, 255)
			)
		remap[c] = nc
		packed[i] = nc


static func _stage_quantize_shading(
	packed: PackedInt32Array,
	editable: PackedByteArray,
	steps: int,
	cfg: Dictionary
) -> void:
	var counts: Dictionary = {}
	for i: int in packed.size():
		if editable[i] != 0:
			var c: int = packed[i]
			counts[c] = int(counts.get(c, 0)) + 1
	if counts.size() <= steps:
		return

	var buckets: Dictionary = {}
	for cv: Variant in counts.keys():
		var c: int = int(cv)
		var r: float = float((c >> 16) & 0xFF)
		var g: float = float((c >> 8) & 0xFF)
		var b: float = float(c & 0xFF)
		var lum: float = 0.299 * r + 0.587 * g + 0.114 * b
		var col: Color = Color(r / 255.0, g / 255.0, b / 255.0, 1.0)
		var b_id: int = 0
		if col.s >= 0.12:
			b_id = 1 + posmod(int(floorf(col.h * 12.0)), 12)
		if not buckets.has(b_id):
			buckets[b_id] = []
		(buckets[b_id] as Array).append({"col": c, "w": int(counts[c]), "lum": lum})

	var out_lum_min: float = float(cfg.get("outline_lum", 46.0)) + 2.0
	var prot_out: bool = bool(cfg.get("protect_outline", true))
	var remap: Dictionary = {}

	for bv: Variant in buckets.keys():
		var items: Array = buckets[bv] as Array
		var lmin: float = 255.0
		var lmax: float = 0.0
		for it_v: Variant in items:
			var l: float = float((it_v as Dictionary)["lum"])
			lmin = minf(lmin, l)
			lmax = maxf(lmax, l)
		var span: float = lmax - lmin
		if span < 8.0:
			continue

		var band_sum: Dictionary = {}
		for it_v: Variant in items:
			var it: Dictionary = it_v as Dictionary
			var l: float = float(it["lum"])
			var bidx: int = clampi(
				int(floorf((l - lmin) / (span + 0.001) * float(steps))), 0, steps - 1
			)
			var wgt: int = int(it["w"])
			var c: int = int(it["col"])
			var acc: Array = band_sum.get(bidx, [0.0, 0.0, 0.0, 0]) as Array
			acc[0] = float(acc[0]) + float((c >> 16) & 0xFF) * float(wgt)
			acc[1] = float(acc[1]) + float((c >> 8) & 0xFF) * float(wgt)
			acc[2] = float(acc[2]) + float(c & 0xFF) * float(wgt)
			acc[3] = int(acc[3]) + wgt
			band_sum[bidx] = acc

		var band_col: Dictionary = {}
		for bidx_v: Variant in band_sum.keys():
			var acc: Array = band_sum[bidx_v] as Array
			var tot_w: float = maxf(1.0, float(acc[3]))
			var cr: int = clampi(int(roundf(float(acc[0]) / tot_w)), 0, 255)
			var cg: int = clampi(int(roundf(float(acc[1]) / tot_w)), 0, 255)
			var cb: int = clampi(int(roundf(float(acc[2]) / tot_w)), 0, 255)
			var clum: float = 0.299 * float(cr) + 0.587 * float(cg) + 0.114 * float(cb)
			if prot_out and clum <= out_lum_min:
				if cr + cg + cb == 0:
					cr = WARM_INK.x
					cg = WARM_INK.y
					cb = WARM_INK.z
				else:
					var scale_up: float = (out_lum_min + 2.0) / maxf(1.0, clum)
					cr = clampi(int(roundf(float(cr) * scale_up)), 0, 255)
					cg = clampi(int(roundf(float(cg) * scale_up)), 0, 255)
					cb = clampi(int(roundf(float(cb) * scale_up)), 0, 255)
			band_col[int(bidx_v)] = (cr << 16) | (cg << 8) | cb

		for it_v: Variant in items:
			var it: Dictionary = it_v as Dictionary
			var l: float = float(it["lum"])
			var bidx: int = clampi(
				int(floorf((l - lmin) / (span + 0.001) * float(steps))), 0, steps - 1
			)
			remap[int(it["col"])] = int(band_col[bidx])

	for i: int in packed.size():
		if editable[i] != 0:
			var c: int = packed[i]
			if remap.has(c):
				packed[i] = int(remap[c])


static func _stage_consolidate_palette(
	packed: PackedInt32Array,
	alpha: PackedByteArray,
	editable: PackedByteArray,
	protected_mask: PackedByteArray,
	merge_thresh: float,
	max_colors: int
) -> void:
	var counts: Dictionary = {}
	var prot_only: Dictionary = {}
	for i: int in packed.size():
		if alpha[i] == 0:
			continue
		var c: int = packed[i]
		if editable[i] != 0:
			counts[c] = int(counts.get(c, 0)) + 1
		elif protected_mask[i] != 0:
			prot_only[c] = true
	if counts.is_empty():
		return

	var order: Array[int] = []
	for cv: Variant in counts.keys():
		order.append(int(cv))
	order.sort_custom(func(a: int, b: int) -> bool: return int(counts[a]) > int(counts[b]))

	var kept: Array[int] = []
	var remap: Dictionary = {}
	if merge_thresh > 0.0:
		var lum_guard: float = maxf(24.0, merge_thresh * 0.65)
		var warm_guard: float = maxf(34.0, merge_thresh * 0.95)
		var sat_guard: float = maxf(32.0, merge_thresh * 0.90)
		for c: int in order:
			if prot_only.has(c):
				kept.append(c)
				remap[c] = c
				continue
			var best_k: int = -1
			var best_d: float = 1e9
			for kc: int in kept:
				if prot_only.has(kc):
					continue
				var d: float = _perceptual_dist(c, kc)
				if d > merge_thresh:
					continue
				if absf(_lum(c) - _lum(kc)) > lum_guard:
					continue
				if absf(_warmth(c) - _warmth(kc)) > warm_guard:
					continue
				if absf(_sat_span(c) - _sat_span(kc)) > sat_guard:
					continue
				if d < best_d:
					best_d = d
					best_k = kc
			if best_k != -1:
				remap[c] = best_k
			else:
				kept.append(c)
				remap[c] = c
		for i: int in packed.size():
			if editable[i] != 0 and remap.has(packed[i]):
				packed[i] = int(remap[packed[i]])

	if max_colors <= 0:
		return

	var ed_counts: Dictionary = {}
	for i: int in packed.size():
		if editable[i] != 0:
			var c: int = packed[i]
			ed_counts[c] = int(ed_counts.get(c, 0)) + 1

	var target_ed: int = maxi(2, max_colors - prot_only.size())
	if ed_counts.size() <= target_ed:
		return

	var ed_order: Array[int] = []
	for cv: Variant in ed_counts.keys():
		ed_order.append(int(cv))
	ed_order.sort_custom(func(a: int, b: int) -> bool: return int(ed_counts[a]) > int(ed_counts[b]))

	var anchors: Array[int] = ed_order.slice(0, target_ed)
	var cap_map: Dictionary = {}
	for i: int in range(target_ed, ed_order.size()):
		var rc: int = ed_order[i]
		var best_a: int = anchors[0]
		var best_ad: float = 1e9
		for ac: int in anchors:
			var d: float = _perceptual_dist(rc, ac)
			if d < best_ad:
				best_ad = d
				best_a = ac
		cap_map[rc] = best_a

	for i: int in packed.size():
		if editable[i] != 0 and cap_map.has(packed[i]):
			packed[i] = int(cap_map[packed[i]])


static func _pass_isolated_1px(
	packed: PackedInt32Array,
	alpha: PackedByteArray,
	editable: PackedByteArray,
	exclude_src: PackedByteArray,
	w: int,
	h: int,
	absorb_high_contrast: bool = false
) -> void:
	var updates: Array[Vector2i] = []
	for y: int in h:
		var row: int = y * w
		for x: int in w:
			var idx: int = row + x
			if editable[idx] == 0:
				continue
			var cur: int = packed[idx]
			var has_same: bool = false
			var nbr4: Dictionary = {}
			var nbr4_total: int = 0
			for off: Vector2i in [
				Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)
			]:
				var nx: int = x + off.x
				var ny: int = y + off.y
				if nx < 0 or nx >= w or ny < 0 or ny >= h:
					continue
				var ni: int = ny * w + nx
				if alpha[ni] == 0:
					continue
				var nc: int = packed[ni]
				if nc == cur:
					has_same = true
					break
				if exclude_src[ni] == 0:
					nbr4[nc] = int(nbr4.get(nc, 0)) + 1
					nbr4_total += 1
			if has_same:
				continue
			var used_fallback8: bool = false
			if nbr4.is_empty():
				used_fallback8 = true
				for dy: int in range(-1, 2):
					for dx: int in range(-1, 2):
						if dy == 0 and dx == 0:
							continue
						var nx: int = x + dx
						var ny: int = y + dy
						if nx >= 0 and nx < w and ny >= 0 and ny < h:
							var ni: int = ny * w + nx
							if alpha[ni] != 0 and exclude_src[ni] == 0:
								var nc: int = packed[ni]
								nbr4[nc] = int(nbr4.get(nc, 0)) + 1
			if nbr4.is_empty():
				continue
			var top_col: int = _most_common_key(nbr4)
			var top_cnt: int = int(nbr4[top_col])
			var unanimous_box: bool = absorb_high_contrast and not used_fallback8 and top_cnt >= 3
			if unanimous_box or _perceptual_dist(cur, top_col) <= 135.0:
				updates.append(Vector2i(idx, top_col))
	for u: Vector2i in updates:
		packed[u.x] = u.y


static func _pass_micro_islands(
	packed: PackedInt32Array,
	alpha: PackedByteArray,
	editable: PackedByteArray,
	exclude_src: PackedByteArray,
	w: int,
	h: int,
	max_island: int
) -> void:
	var total: int = w * h
	var visited: PackedByteArray = PackedByteArray()
	visited.resize(total)
	var updates: Array[Vector2i] = []

	for start: int in total:
		if editable[start] == 0 or visited[start] != 0:
			continue
		var cur: int = packed[start]
		var comp: Array[int] = []
		var queue: Array[int] = [start]
		visited[start] = 1
		var head: int = 0
		var too_big: bool = false

		while head < queue.size():
			var idx: int = queue[head]
			head += 1
			comp.append(idx)
			if comp.size() > max_island:
				too_big = true
			@warning_ignore("integer_division")
			var cy: int = idx / w
			var cx: int = idx % w
			for off: Vector2i in [
				Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)
			]:
				var nx: int = cx + off.x
				var ny: int = cy + off.y
				if nx < 0 or nx >= w or ny < 0 or ny >= h:
					continue
				var ni: int = ny * w + nx
				if visited[ni] == 0 and editable[ni] != 0 and packed[ni] == cur:
					visited[ni] = 1
					queue.append(ni)

		if too_big or comp.size() < 2:
			continue

		var comp_set: Dictionary = {}
		for ci: int in comp:
			comp_set[ci] = true
		var border: Dictionary = {}
		var b_total: int = 0
		for ci: int in comp:
			@warning_ignore("integer_division")
			var cy: int = ci / w
			var cx: int = ci % w
			for off: Vector2i in [
				Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)
			]:
				var nx: int = cx + off.x
				var ny: int = cy + off.y
				if nx < 0 or nx >= w or ny < 0 or ny >= h:
					continue
				var ni: int = ny * w + nx
				if not comp_set.has(ni) and alpha[ni] != 0 and exclude_src[ni] == 0:
					var nc: int = packed[ni]
					border[nc] = int(border.get(nc, 0)) + 1
					b_total += 1

		if b_total == 0:
			continue
		var top_col: int = _most_common_key(border)
		var top_cnt: int = int(border[top_col])
		if float(top_cnt) / float(b_total) >= 0.55 and _perceptual_dist(cur, top_col) <= 130.0:
			for ci: int in comp:
				updates.append(Vector2i(ci, top_col))

	for u: Vector2i in updates:
		packed[u.x] = u.y


static func _most_common_key(counts: Dictionary) -> int:
	var best_k: int = 0
	var best_v: int = -1
	for kv: Variant in counts.keys():
		var v: int = int(counts[kv])
		if v > best_v:
			best_v = v
			best_k = int(kv)
	return best_k


static func _perceptual_dist(c1: int, c2: int) -> float:
	var dr: float = float(((c1 >> 16) & 0xFF) - ((c2 >> 16) & 0xFF))
	var dg: float = float(((c1 >> 8) & 0xFF) - ((c2 >> 8) & 0xFF))
	var db: float = float((c1 & 0xFF) - (c2 & 0xFF))
	return sqrt(2.0 * dr * dr + 4.0 * dg * dg + 3.0 * db * db)


static func _lum(c: int) -> float:
	return (
		0.299 * float((c >> 16) & 0xFF)
		+ 0.587 * float((c >> 8) & 0xFF)
		+ 0.114 * float(c & 0xFF)
	)


static func _warmth(c: int) -> float:
	return float(((c >> 16) & 0xFF) - (c & 0xFF))


static func _sat_span(c: int) -> float:
	var r: int = (c >> 16) & 0xFF
	var g: int = (c >> 8) & 0xFF
	var b: int = c & 0xFF
	return float(maxi(r, maxi(g, b)) - mini(r, mini(g, b)))


static func _is_same_material(c1: int, c2: int, chroma_tol: float, lum_tol: float) -> bool:
	var dr: float = float(((c1 >> 16) & 0xFF) - ((c2 >> 16) & 0xFF))
	var dg: float = float(((c1 >> 8) & 0xFF) - ((c2 >> 8) & 0xFF))
	var db: float = float((c1 & 0xFF) - (c2 & 0xFF))
	if 2.0 * dr * dr + 4.0 * dg * dg + 3.0 * db * db <= 95.0 * 95.0:
		return true
	if absf(_lum(c1) - _lum(c2)) > lum_tol:
		return false
	var dm: float = (dr + dg + db) / 3.0
	var cr: float = dr - dm
	var cg: float = dg - dm
	var cb: float = db - dm
	return (2.0 * cr * cr + 4.0 * cg * cg + 3.0 * cb * cb) <= chroma_tol * chroma_tol


static func _detect_soft_seams(
	packed: PackedInt32Array,
	alpha: PackedByteArray,
	outline_mask: PackedByteArray,
	nfx_mask: PackedByteArray,
	w: int,
	h: int,
	outline_lum: float
) -> PackedByteArray:
	var total: int = w * h
	var seam: PackedByteArray = PackedByteArray()
	seam.resize(total)
	if w < 3 or h < 3:
		return seam

	var lums: PackedFloat32Array = PackedFloat32Array()
	lums.resize(total)
	for i: int in total:
		lums[i] = _lum(packed[i]) if alpha[i] != 0 else 255.0

	var max_seam_lum: float = outline_lum + 40.0
	for y: int in range(1, h - 1):
		var row: int = y * w
		for x: int in range(1, w - 1):
			var idx: int = row + x
			if alpha[idx] == 0 or outline_mask[idx] != 0 or nfx_mask[idx] != 0:
				continue
			var lc: float = lums[idx]
			if lc > max_seam_lum:
				continue
			var v_flank: bool = (
				alpha[idx - 1] != 0 and alpha[idx + 1] != 0
				and lums[idx - 1] >= lc + 15.0 and lums[idx + 1] >= lc + 15.0
			)
			var v_cont: bool = (
				outline_mask[idx - w] != 0 or outline_mask[idx + w] != 0
				or (alpha[idx - w] != 0 and lums[idx - w] <= lc + 12.0)
				or (alpha[idx + w] != 0 and lums[idx + w] <= lc + 12.0)
			)
			var h_flank: bool = (
				alpha[idx - w] != 0 and alpha[idx + w] != 0
				and lums[idx - w] >= lc + 15.0 and lums[idx + w] >= lc + 15.0
			)
			var h_cont: bool = (
				outline_mask[idx - 1] != 0 or outline_mask[idx + 1] != 0
				or (alpha[idx - 1] != 0 and lums[idx - 1] <= lc + 12.0)
				or (alpha[idx + 1] != 0 and lums[idx + 1] <= lc + 12.0)
			)
			if (v_flank and v_cont) or (h_flank and h_cont):
				seam[idx] = 1
	return seam


static func _stage_flatten_cells(
	packed: PackedInt32Array,
	editable: PackedByteArray,
	seam_mask: PackedByteArray,
	w: int,
	h: int,
	level: int
) -> void:
	var total: int = w * h
	var cell_open: PackedByteArray = PackedByteArray()
	cell_open.resize(total)
	for i: int in total:
		if editable[i] != 0 and seam_mask[i] == 0:
			cell_open[i] = 1

	var chroma_tol: float = 44.0 if level == 1 else (56.0 if level == 2 else 72.0)
	var lum_tol: float = 80.0 if level == 1 else (105.0 if level == 2 else 135.0)
	var max_cell_area: int = 320 if level == 1 else (520 if level == 2 else 800)
	var blob_max: int = 8 if level == 1 else (16 if level == 2 else 28)
	var pre_passes: int = 1 if level == 1 else 2

	_flatten_same_material_majority(packed, cell_open, w, h, pre_passes, chroma_tol, lum_tol)

	var vis: PackedByteArray = PackedByteArray()
	vis.resize(total)
	var in_rim: PackedByteArray = PackedByteArray()
	var in_rim2: PackedByteArray = PackedByteArray()
	var hi_r2: PackedByteArray = PackedByteArray()
	var vis_r2: PackedByteArray = PackedByteArray()
	var in_keep_r2: PackedByteArray = PackedByteArray()
	in_rim.resize(total)
	in_rim2.resize(total)
	hi_r2.resize(total)
	vis_r2.resize(total)
	in_keep_r2.resize(total)

	var scratch: Dictionary = {
		"in_rim": in_rim,
		"in_rim2": in_rim2,
		"hi_r2": hi_r2,
		"vis_r2": vis_r2,
		"in_keep_r2": in_keep_r2,
	}

	for start: int in total:
		if cell_open[start] == 0 or vis[start] != 0:
			continue
		var cell: PackedInt32Array = PackedInt32Array()
		cell.append(start)
		vis[start] = 1
		var head: int = 0
		var minx: int = w
		var maxx: int = 0
		var miny: int = h
		var maxy: int = 0
		while head < cell.size():
			var u: int = cell[head]
			head += 1
			@warning_ignore("integer_division")
			var uy: int = u / w
			var ux: int = u % w
			minx = mini(minx, ux)
			maxx = maxi(maxx, ux)
			miny = mini(miny, uy)
			maxy = maxi(maxy, uy)
			if ux > 0 and cell_open[u - 1] != 0 and vis[u - 1] == 0:
				vis[u - 1] = 1
				cell.append(u - 1)
			if ux + 1 < w and cell_open[u + 1] != 0 and vis[u + 1] == 0:
				vis[u + 1] = 1
				cell.append(u + 1)
			if uy > 0 and cell_open[u - w] != 0 and vis[u - w] == 0:
				vis[u - w] = 1
				cell.append(u - w)
			if uy + 1 < h and cell_open[u + w] != 0 and vis[u + w] == 0:
				vis[u + w] = 1
				cell.append(u + w)

		var area: int = cell.size()
		var bw: int = maxx - minx + 1
		var bh: int = maxy - miny + 1
		var is_compact: bool = (area <= max_cell_area) or (mini(bw, bh) <= 12 and area <= 1400)
		if not is_compact or area < 4:
			continue
		_flatten_single_cell(packed, cell_open, cell, w, h, level, chroma_tol, lum_tol, scratch)

	_absorb_material_blobs(packed, cell_open, w, h, blob_max, chroma_tol, lum_tol)


static func _flatten_same_material_majority(
	packed: PackedInt32Array,
	cell_open: PackedByteArray,
	w: int,
	h: int,
	passes: int,
	chroma_tol: float,
	lum_tol: float
) -> void:
	for _p: int in passes:
		var updates: Array[Vector2i] = []
		for y: int in h:
			var row: int = y * w
			for x: int in w:
				var idx: int = row + x
				if cell_open[idx] == 0:
					continue
				var cur: int = packed[idx]
				var nb: Dictionary = {}
				var same_n: int = 0
				for dy: int in range(-1, 2):
					var ny: int = y + dy
					if ny < 0 or ny >= h:
						continue
					var nrow: int = ny * w
					for dx: int in range(-1, 2):
						if dy == 0 and dx == 0:
							continue
						var nx: int = x + dx
						if nx < 0 or nx >= w:
							continue
						var ni: int = nrow + nx
						if cell_open[ni] != 0:
							var nc: int = packed[ni]
							if nc == cur:
								same_n += 1
							if _is_same_material(cur, nc, chroma_tol, lum_tol):
								nb[nc] = int(nb.get(nc, 0)) + 1
				if not nb.is_empty() and same_n <= 2:
					var top_c: int = _most_common_key(nb)
					if top_c != cur and int(nb[top_c]) >= 4:
						updates.append(Vector2i(idx, top_c))
		for u: Vector2i in updates:
			packed[u.x] = u.y


static func _flatten_single_cell(
	packed: PackedInt32Array,
	cell_open: PackedByteArray,
	cell: PackedInt32Array,
	w: int,
	h: int,
	level: int,
	chroma_tol: float,
	lum_tol: float,
	scratch: Dictionary
) -> void:
	var in_rim: PackedByteArray = scratch["in_rim"] as PackedByteArray
	var in_rim2: PackedByteArray = scratch["in_rim2"] as PackedByteArray
	var hi_r2: PackedByteArray = scratch["hi_r2"] as PackedByteArray
	var vis_r2: PackedByteArray = scratch["vis_r2"] as PackedByteArray
	var in_keep_r2: PackedByteArray = scratch["in_keep_r2"] as PackedByteArray

	var rim: PackedInt32Array = PackedInt32Array()
	var core: PackedInt32Array = PackedInt32Array()
	for u: int in cell:
		@warning_ignore("integer_division")
		var uy: int = u / w
		var ux: int = u % w
		var on_edge: bool = (
			ux == 0 or ux + 1 >= w or uy == 0 or uy + 1 >= h
			or cell_open[u - 1] == 0 or cell_open[u + 1] == 0
			or cell_open[u - w] == 0 or cell_open[u + w] == 0
		)
		if on_edge:
			in_rim[u] = 1
			rim.append(u)
		else:
			core.append(u)

	var base_counts: Dictionary = {}
	var src_base: PackedInt32Array = core if core.size() >= 6 else cell
	for u: int in src_base:
		var c: int = packed[u]
		base_counts[c] = int(base_counts.get(c, 0)) + 1
	var base_col: int = _most_common_key(base_counts)
	var base_lum: float = _lum(base_col)

	var coh: int = 0
	for u: int in cell:
		if _is_same_material(packed[u], base_col, chroma_tol, lum_tol):
			coh += 1
	if float(coh) < 0.65 * float(cell.size()):
		for u: int in cell:
			in_rim[u] = 0
		return

	var rim2: PackedInt32Array = PackedInt32Array()
	for u: int in core:
		if (
			in_rim[u - 1] != 0 or in_rim[u + 1] != 0
			or in_rim[u - w] != 0 or in_rim[u + w] != 0
		):
			in_rim2[u] = 1
			rim2.append(u)

	var hi_cnt: Dictionary = {}
	var lo_cnt: Dictionary = {}
	for u: int in rim:
		var c: int = packed[u]
		if _is_same_material(c, base_col, chroma_tol, lum_tol):
			var lc: float = _lum(c)
			if lc >= base_lum + 8.0:
				hi_cnt[c] = int(hi_cnt.get(c, 0)) + 1
			elif lc <= base_lum - 12.0:
				lo_cnt[c] = int(lo_cnt.get(c, 0)) + 1
	if level <= 2:
		for u: int in rim2:
			var c: int = packed[u]
			if _is_same_material(c, base_col, chroma_tol, lum_tol) and _lum(c) >= base_lum + 8.0:
				hi_cnt[c] = int(hi_cnt.get(c, 0)) + 1

	var hi_col: int = _most_common_key(hi_cnt) if not hi_cnt.is_empty() else -1
	if hi_col != -1 and int(hi_cnt[hi_col]) < 2:
		hi_col = -1
	var lo_col: int = _most_common_key(lo_cnt) if not lo_cnt.is_empty() else -1
	if lo_col != -1 and int(lo_cnt[lo_col]) < 2:
		lo_col = -1

	if level <= 2 and hi_col != -1 and not rim2.is_empty():
		var hi_r2_list: PackedInt32Array = PackedInt32Array()
		for u: int in rim2:
			var c: int = packed[u]
			if _is_same_material(c, base_col, chroma_tol, lum_tol) and _lum(c) >= base_lum + 8.0:
				hi_r2[u] = 1
				hi_r2_list.append(u)
		for s: int in hi_r2_list:
			if vis_r2[s] != 0:
				continue
			var comp: PackedInt32Array = PackedInt32Array()
			comp.append(s)
			vis_r2[s] = 1
			var h2: int = 0
			while h2 < comp.size():
				var cu: int = comp[h2]
				h2 += 1
				for ni: int in [cu - 1, cu + 1, cu - w, cu + w]:
					if ni >= 0 and ni < hi_r2.size() and hi_r2[ni] != 0 and vis_r2[ni] == 0:
						vis_r2[ni] = 1
						comp.append(ni)
			if comp.size() >= 4:
				for ku: int in comp:
					in_keep_r2[ku] = 1

	for u: int in core:
		if in_keep_r2[u] != 0 and hi_col != -1:
			packed[u] = hi_col
		elif _is_same_material(packed[u], base_col, chroma_tol, lum_tol):
			packed[u] = base_col

	var rim_class: Dictionary = {}
	for u: int in rim:
		var c: int = packed[u]
		if not _is_same_material(c, base_col, chroma_tol, lum_tol):
			rim_class[u] = c
			continue
		var lc: float = _lum(c)
		if hi_col != -1 and lc >= base_lum + 8.0:
			rim_class[u] = hi_col
		elif lo_col != -1 and lc <= base_lum - 12.0 and level <= 2:
			rim_class[u] = lo_col
		else:
			rim_class[u] = base_col

	for u: int in rim:
		var rc: int = int(rim_class[u])
		if rc != base_col and (rc == hi_col or rc == lo_col):
			@warning_ignore("integer_division")
			var uy: int = u / w
			var ux: int = u % w
			var orth_partners: int = 0
			for off: Vector2i in [
				Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)
			]:
				var nx: int = ux + off.x
				var ny: int = uy + off.y
				if nx < 0 or nx >= w or ny < 0 or ny >= h:
					continue
				var ni: int = ny * w + nx
				if in_rim[ni] != 0 and int(rim_class.get(ni, -1)) == rc:
					orth_partners += 1
				elif rc == hi_col and in_keep_r2[ni] != 0:
					orth_partners += 1
			if orth_partners == 0:
				rc = base_col
		packed[u] = rc

	for u: int in cell:
		in_rim[u] = 0
		in_rim2[u] = 0
		hi_r2[u] = 0
		vis_r2[u] = 0
		in_keep_r2[u] = 0


static func _absorb_material_blobs(
	packed: PackedInt32Array,
	cell_open: PackedByteArray,
	w: int,
	h: int,
	blob_max: int,
	chroma_tol: float,
	lum_tol: float
) -> void:
	var total: int = w * h
	var bvis: PackedByteArray = PackedByteArray()
	bvis.resize(total)
	var updates: Array[Vector2i] = []

	for start: int in total:
		if cell_open[start] == 0 or bvis[start] != 0:
			continue
		var sc: int = packed[start]
		var comp: PackedInt32Array = PackedInt32Array()
		comp.append(start)
		bvis[start] = 1
		var head: int = 0
		var nbr: Dictionary = {}
		while head < comp.size():
			var u: int = comp[head]
			head += 1
			@warning_ignore("integer_division")
			var uy: int = u / w
			var ux: int = u % w
			for off: Vector2i in [
				Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)
			]:
				var nx: int = ux + off.x
				var ny: int = uy + off.y
				if nx < 0 or nx >= w or ny < 0 or ny >= h:
					continue
				var ni: int = ny * w + nx
				if cell_open[ni] == 0:
					continue
				var nc: int = packed[ni]
				if nc == sc:
					if bvis[ni] == 0:
						bvis[ni] = 1
						comp.append(ni)
				elif _is_same_material(sc, nc, chroma_tol, lum_tol):
					nbr[nc] = int(nbr.get(nc, 0)) + 1

		if comp.size() <= blob_max and not nbr.is_empty():
			var top_c: int = _most_common_key(nbr)
			if int(nbr[top_c]) >= maxi(3, comp.size()):
				for cu: int in comp:
					updates.append(Vector2i(cu, top_c))

	for u: Vector2i in updates:
		packed[u.x] = u.y
