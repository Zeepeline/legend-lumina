@tool
extends SceneTree
## Memperbaiki pose duduk (`sit`) untuk 7 arah non-S (SW, W, NW, N, NE, E, SE) pada skin PixelKitRig `*_v7`
## agar punggung tegak alami, paha mendatar 90 derajat, betis turun lurus, dan lengan santai (tidak bungkuk/jongkok).
## Arah `S` (menghadap bawah) dipertahankan 100% utuh.
##
## Penggunaan:
##   PREVIEW=1 Godot --headless --path godot --script res://tools/fix_v7_sit_poses.gd
##   APPLY=1   Godot --headless --path godot --script res://tools/fix_v7_sit_poses.gd

const RIG_ROOT: String = "res://assets/rig"
const SKIP_SKINS: Array[String] = ["imagen_doll_v7"]
const NON_S_DIRS: Array[String] = ["SW", "W", "NW", "N", "NE", "E", "SE"]
const MAX_ATLAS_W: int = 640
const PAD_PX: int = 1


func _init() -> void:
	var do_apply: bool = OS.get_environment("APPLY") == "1"
	var do_preview: bool = OS.get_environment("PREVIEW") == "1" or not do_apply
	var only_skin: String = OS.get_environment("SKIN").strip_edges()

	var skins: Array[String] = _list_v7_sit_skins()
	if not only_skin.is_empty():
		var filtered: Array[String] = []
		for s: String in skins:
			if s == only_skin:
				filtered.append(s)
		skins = filtered

	print_rich("[b]fix_v7_sit_poses[/b]: ditemukan %d skin *_v7 dengan aksi sit (apply=%s, preview=%s)" % [
		skins.size(), str(do_apply), str(do_preview)
	])

	if do_preview:
		var sample_skins: Array[String] = ["hero_arka_v7", "farmer_v7", "city_citizen_f_v7", "merchant_stout_v7"]
		if not only_skin.is_empty():
			sample_skins = [only_skin]
		_render_preview_sheet(sample_skins, "/tmp/gt_sit/preview_new_sit.png")

	if do_apply:
		var updated_count: int = 0
		for skin: String in skins:
			if _process_and_save_skin(skin):
				updated_count += 1
		print_rich("[color=green]Selesai memperbarui %d/%d skin *_v7.[/color]" % [updated_count, skins.size()])

	quit(0)


func _list_v7_sit_skins() -> Array[String]:
	var result: Array[String] = []
	var da: DirAccess = DirAccess.open(RIG_ROOT)
	if da == null:
		return result
	da.list_dir_begin()
	var dname: String = da.get_next()
	while not dname.is_empty():
		if da.current_is_dir() and not dname.begins_with(".") and not (dname in SKIP_SKINS):
			var meta_path: String = "%s/%s/anim_meta.json" % [RIG_ROOT, dname]
			if FileAccess.file_exists(meta_path):
				var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
				if parsed is Dictionary:
					var m: Dictionary = parsed as Dictionary
					var anims: Dictionary = m.get("animations", {}) as Dictionary
					if anims.has("sit") and m.has("packed") and m.has("rects"):
						result.append(dname)
		dname = da.get_next()
	da.list_dir_end()
	result.sort()
	return result


func _load_sheet0_image(skin: String) -> Image:
	var path: String = ProjectSettings.globalize_path("%s/%s/sheet.png" % [RIG_ROOT, skin])
	var img: Image = Image.new()
	var err: Error = img.load(path)
	if err != OK:
		push_error("Gagal memuat sheet.png untuk %s: %s" % [skin, str(err)])
		return null
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	return img


func _extract_cell(sheet_img: Image, rect: Array, cell: int) -> Image:
	var ax: int = int(rect[1])
	var ay: int = int(rect[2])
	var w: int = int(rect[3])
	var h: int = int(rect[4])
	var ox: int = int(rect[5])
	var oy: int = int(rect[6])
	var out: Image = Image.create(cell, cell, false, Image.FORMAT_RGBA8)
	out.fill(Color(0.0, 0.0, 0.0, 0.0))
	out.blit_rect(sheet_img, Rect2i(ax, ay, w, h), Vector2i(ox, oy))
	return out


func _find_feet_y(img: Image, fallback_feet_y: int) -> int:
	var w: int = img.get_width()
	var h: int = img.get_height()
	for y: int in range(h - 1, -1, -1):
		for x: int in range(w):
			if img.get_pixel(x, y).a > 0.5:
				return y
	return fallback_feet_y - 1


func _detect_outline_color(img: Image) -> Color:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var best_col: Color = Color(0.16, 0.11, 0.10, 1.0)
	var counts: Dictionary = {}
	for y: int in range(h):
		for x: int in range(w):
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.9:
				continue
			var is_edge: bool = false
			for d: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
				var nx: int = x + d.x
				var ny: int = y + d.y
				if nx < 0 or nx >= w or ny < 0 or ny >= h or img.get_pixel(nx, ny).a < 0.5:
					is_edge = true
					break
			if is_edge:
				var luma: float = c.r * 0.299 + c.g * 0.587 + c.b * 0.114
				var sat: float = maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b))
				# Hanya ambil piksel outline gelap rendah saturasi (hindari warna baju/hijau tua)
				if luma < 0.20 and sat < 0.20:
					var key: int = (int(roundf(c.r * 255.0)) << 16) | (int(roundf(c.g * 255.0)) << 8) | int(roundf(c.b * 255.0))
					counts[key] = int(counts.get(key, 0)) + 1
	var max_cnt: int = 0
	for k: Variant in counts.keys():
		var cnt: int = int(counts[k])
		if cnt > max_cnt:
			max_cnt = cnt
			var ki: int = int(k)
			best_col = Color(float((ki >> 16) & 255) / 255.0, float((ki >> 8) & 255) / 255.0, float(ki & 255) / 255.0, 1.0)
	return best_col


func _is_dark_outline(c: Color, outline_col: Color) -> bool:
	if c.a < 0.5:
		return false
	var luma: float = c.r * 0.299 + c.g * 0.587 + c.b * 0.114
	var out_luma: float = outline_col.r * 0.299 + outline_col.g * 0.587 + outline_col.b * 0.114
	return luma <= out_luma + 0.06 and absf(c.r - outline_col.r) + absf(c.g - outline_col.g) + absf(c.b - outline_col.b) < 0.22


func _copy_band(
	src: Image,
	dst: Image,
	y_start: int,
	y_end: int,
	shift_x: int,
	shift_y: int,
	skip_outline: bool,
	outline_col: Color
) -> void:
	var w: int = src.get_width()
	var h: int = src.get_height()
	for y: int in range(maxi(0, y_start), mini(h - 1, y_end) + 1):
		for x: int in range(w):
			var c: Color = src.get_pixel(x, y)
			if c.a < 0.5:
				continue
			if skip_outline and _is_dark_outline(c, outline_col):
				continue
			var tx: int = x + shift_x
			var ty: int = y + shift_y
			if tx >= 0 and tx < w and ty >= 0 and ty < h:
				dst.set_pixel(tx, ty, c)


func _apply_lower_outline(img: Image, y_min: int, outline_col: Color) -> void:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var to_paint: Array[Vector2i] = []
	for y: int in range(maxi(1, y_min), h - 1):
		for x: int in range(1, w - 1):
			if img.get_pixel(x, y).a >= 0.5:
				continue
			var adj: bool = false
			for d: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
				var nc: Color = img.get_pixel(x + d.x, y + d.y)
				if nc.a >= 0.5 and not _is_dark_outline(nc, outline_col):
					adj = true
					break
			if adj:
				to_paint.append(Vector2i(x, y))
	for p: Vector2i in to_paint:
		img.set_pixel(p.x, p.y, outline_col)


func _build_natural_sit_frame(idle_cell: Image, dir_name: String, meta_feet_y: int) -> Image:
	var cell: int = idle_cell.get_width()
	var out: Image = Image.create(cell, cell, false, Image.FORMAT_RGBA8)
	out.fill(Color(0.0, 0.0, 0.0, 0.0))

	var feet_y: int = _find_feet_y(idle_cell, meta_feet_y)
	var hip_y: int = feet_y - 10
	var outline_col: Color = _detect_outline_color(idle_cell)

	var dx: int = 0
	if dir_name in ["W", "SW", "NW"]:
		dx = -1
	elif dir_name in ["E", "SE", "NE"]:
		dx = 1

	match dir_name:
		"W", "E":
			# Duduk tampak samping tegak alami:
			# 1) Betis & sepatu turun vertikal di bawah lutut (maju 3 px ke depan)
			_copy_band(idle_cell, out, hip_y + 5, feet_y, dx * 3, 0, true, outline_col)
			# 2) Paha murni dari pita celana (hip_y+3..hip_y+5, bebas piksel lengan/tangan!)
			#    membentang horizontal dari pinggul (0) sampai lutut (dx*3) pada y = hip_y+4..hip_y+6
			for step: int in range(4):
				_copy_band(idle_cell, out, hip_y + 3, hip_y + 5, dx * step, 1, true, outline_col)
			# Isi tipis sambungan atas paha ke pinggul (y = hip_y+3) tanpa smear tangan
			for step: int in range(3):
				_copy_band(idle_cell, out, hip_y + 3, hip_y + 4, dx * step, 0, true, outline_col)
			# Rapikan outline kaki & paha sebelum menutup bagian atas badan
			_apply_lower_outline(out, hip_y + 2, outline_col)
			# 3) Badan atas (kepala, bahu, torso, lengan santai) TEGAK turun 4 px
			_copy_band(idle_cell, out, 0, hip_y + 1, 0, 4, false, outline_col)

		"SW", "SE":
			# Duduk serong depan 3/4:
			# 1) Betis & sepatu maju serong (dx*2, +1)
			_copy_band(idle_cell, out, hip_y + 5, feet_y, dx * 2, 1, true, outline_col)
			# 2) Paha murni (hip_y+3..hip_y+5) menyambung dari pinggul ke lutut
			_copy_band(idle_cell, out, hip_y + 3, hip_y + 5, 0, 1, true, outline_col)
			_copy_band(idle_cell, out, hip_y + 3, hip_y + 5, dx * 1, 1, true, outline_col)
			_copy_band(idle_cell, out, hip_y + 3, hip_y + 5, dx * 2, 2, true, outline_col)
			_apply_lower_outline(out, hip_y + 2, outline_col)
			# 3) Badan atas tegak turun 4 px
			_copy_band(idle_cell, out, 0, hip_y + 1, 0, 4, false, outline_col)

		"NW", "NE":
			# Duduk serong belakang 3/4:
			# 1) Betis & sepatu menjauh sedikit & memendek (dx*2, -1)
			_copy_band(idle_cell, out, hip_y + 5, feet_y, dx * 2, -1, true, outline_col)
			# 2) Paha/dudukan pendek dari pita celana murni
			_copy_band(idle_cell, out, hip_y + 3, hip_y + 5, dx * 1, 0, true, outline_col)
			_copy_band(idle_cell, out, hip_y + 3, hip_y + 5, 0, 1, true, outline_col)
			_apply_lower_outline(out, hip_y + 2, outline_col)
			# 3) Badan atas (punggung tegak) turun 4 px
			_copy_band(idle_cell, out, 0, hip_y + 1, 0, 4, false, outline_col)

		"N":
			# Duduk tampak belakang (mis. stool konter menghadap kasir):
			# 1) Betis & sepatu memendek rapi di bawah kursi (y bergeser -1 px)
			_copy_band(idle_cell, out, hip_y + 4, feet_y, 0, -1, true, outline_col)
			_apply_lower_outline(out, hip_y + 2, outline_col)
			# 2) Badan atas (punggung tegak) turun 4 px
			_copy_band(idle_cell, out, 0, hip_y + 1, 0, 4, false, outline_col)

		_:
			out.blit_rect(idle_cell, Rect2i(0, 0, cell, cell), Vector2i.ZERO)

	return out


func _tight_bbox(img: Image) -> Rect2i:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var min_x: int = w
	var min_y: int = h
	var max_x: int = -1
	var max_y: int = -1
	for y: int in range(h):
		for x: int in range(w):
			if img.get_pixel(x, y).a > 0.05:
				if x < min_x:
					min_x = x
				if x > max_x:
					max_x = x
				if y < min_y:
					min_y = y
				if y > max_y:
					max_y = y
	if max_x < min_x:
		return Rect2i(0, 0, 1, 1)
	return Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1)


func _render_preview_sheet(skins: Array[String], out_path: String) -> void:
	DirAccess.make_dir_recursive_absolute(out_path.get_base_dir())
	var dirs: Array[String] = ["S", "SW", "W", "NW", "N", "NE", "E", "SE"]
	var cw: int = 36
	var ch: int = 48
	var out: Image = Image.create(dirs.size() * cw, skins.size() * ch, false, Image.FORMAT_RGBA8)
	out.fill(Color(0.14, 0.16, 0.20, 1.0))

	for si: int in range(skins.size()):
		var skin: String = skins[si]
		var meta_path: String = "%s/%s/anim_meta.json" % [RIG_ROOT, skin]
		var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(meta_path)) as Dictionary
		var sheet_img: Image = _load_sheet0_image(skin)
		if sheet_img == null:
			continue
		var cell: int = int(m.get("cell", 88))
		var feet_y: int = int(m.get("feet_y", 71))
		var rects: Array = m["rects"] as Array
		var packed: Dictionary = m["packed"] as Dictionary
		for di: int in range(dirs.size()):
			var d: String = dirs[di]
			var frame_img: Image
			if d == "S":
				var sit_idxs: Array = packed["S_sit"] as Array
				frame_img = _extract_cell(sheet_img, rects[int(sit_idxs[0])] as Array, cell)
			else:
				var idle_idxs: Array = packed["%s_idle" % d] as Array
				var idle_cell: Image = _extract_cell(sheet_img, rects[int(idle_idxs[0])] as Array, cell)
				frame_img = _build_natural_sit_frame(idle_cell, d, feet_y)
			# Crop (x=26..62, y=28..76)
			for y: int in range(ch):
				for x: int in range(cw):
					var c: Color = frame_img.get_pixel(26 + x, 28 + y)
					if c.a > 0.05:
						out.set_pixel(di * cw + x, si * ch + y, c)

	var zoomed: Image = out.duplicate() as Image
	zoomed.resize(out.get_width() * 5, out.get_height() * 5, Image.INTERPOLATE_NEAREST)
	zoomed.save_png(out_path)
	print_rich("Preview tersimpan di: %s" % out_path)


func _process_and_save_skin(skin: String) -> bool:
	var meta_res: String = "%s/%s/anim_meta.json" % [RIG_ROOT, skin]
	var meta_abs: String = ProjectSettings.globalize_path(meta_res)
	var sheet_abs: String = ProjectSettings.globalize_path("%s/%s/sheet.png" % [RIG_ROOT, skin])

	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(meta_res)) as Dictionary
	var sheet_img: Image = _load_sheet0_image(skin)
	if sheet_img == null:
		return false

	var cell: int = int(m.get("cell", 88))
	var feet_y: int = int(m.get("feet_y", 71))
	var rects: Array = m["rects"] as Array
	var packed: Dictionary = m["packed"] as Dictionary
	var anims: Dictionary = m["animations"] as Dictionary
	var sit_frames: int = int((anims["sit"] as Dictionary).get("frames", 4))

	# 1. Ekstrak semua gambar unik untuk rect sheet_id == 0 yang dipakai aksi selain non-S sit
	var kept_rect_imgs: Dictionary = {} # old_idx -> {"img": Image, "ox": int, "oy": int}
	var sit_keys_to_replace: Dictionary = {}
	for d: String in NON_S_DIRS:
		sit_keys_to_replace["%s_sit" % d] = true

	var new_rects: Array = []
	var old_to_new: Dictionary = {}

	# Salin dulu semua rect yang dipakai oleh sheet_id != 0 ATAU oleh aksi selain non-S sit
	var used_by_other: Dictionary = {}
	for pk: Variant in packed.keys():
		var key: String = str(pk)
		if sit_keys_to_replace.has(key):
			continue
		var idxs: Array = packed[key] as Array
		for iv: Variant in idxs:
			used_by_other[int(iv)] = true

	var sheet0_items: Array[Dictionary] = [] # {"rect_idx": int, "img": Image, "ox": int, "oy": int}

	for old_idx: int in range(rects.size()):
		var r: Array = rects[old_idx] as Array
		var s_id: int = int(r[0])
		if s_id != 0:
			old_to_new[old_idx] = new_rects.size()
			new_rects.append(r.duplicate())
		elif used_by_other.has(old_idx):
			var crop: Image = Image.create(int(r[3]), int(r[4]), false, Image.FORMAT_RGBA8)
			crop.blit_rect(sheet_img, Rect2i(int(r[1]), int(r[2]), int(r[3]), int(r[4])), Vector2i.ZERO)
			var n_idx: int = new_rects.size()
			old_to_new[old_idx] = n_idx
			new_rects.append([0, 0, 0, int(r[3]), int(r[4]), int(r[5]), int(r[6])])
			sheet0_items.append({"rect_idx": n_idx, "img": crop})

	# Remap semua packed selain non-S sit
	var new_packed: Dictionary = {}
	for pk: Variant in packed.keys():
		var key: String = str(pk)
		if sit_keys_to_replace.has(key):
			continue
		var old_list: Array = packed[key] as Array
		var mapped: Array = []
		for iv: Variant in old_list:
			mapped.append(int(old_to_new[int(iv)]))
		new_packed[key] = mapped

	# 2. Generate frame sit baru untuk semua arah non-S
	for d: String in NON_S_DIRS:
		var idle_key: String = "%s_idle" % d
		if not packed.has(idle_key):
			continue
		var idle_idxs: Array = packed[idle_key] as Array
		if idle_idxs.is_empty():
			continue
		var new_sit_idxs: Array = []
		for fi: int in range(sit_frames):
			var src_r: Array = rects[int(idle_idxs[fi % idle_idxs.size()])] as Array
			var idle_cell: Image = _extract_cell(sheet_img, src_r, cell)
			var sit_cell: Image = _build_natural_sit_frame(idle_cell, d, feet_y)
			var bb: Rect2i = _tight_bbox(sit_cell)
			var crop: Image = Image.create(bb.size.x, bb.size.y, false, Image.FORMAT_RGBA8)
			crop.blit_rect(sit_cell, bb, Vector2i.ZERO)
			var n_idx: int = new_rects.size()
			new_rects.append([0, 0, 0, bb.size.x, bb.size.y, bb.position.x, bb.position.y])
			sheet0_items.append({"rect_idx": n_idx, "img": crop})
			new_sit_idxs.append(n_idx)
		new_packed["%s_sit" % d] = new_sit_idxs

	# 3. Shelf-pack semua item sheet0 (urutkan tinggi menurun agar padat)
	sheet0_items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ia: Image = a["img"] as Image
		var ib: Image = b["img"] as Image
		if ia.get_height() != ib.get_height():
			return ia.get_height() > ib.get_height()
		return ia.get_width() > ib.get_width()
	)

	var cur_x: int = 0
	var cur_y: int = 0
	var row_h: int = 0
	var atlas_w: int = 0
	var placements: Array[Dictionary] = []
	for item: Dictionary in sheet0_items:
		var im: Image = item["img"] as Image
		var iw: int = im.get_width()
		var ih: int = im.get_height()
		if cur_x > 0 and cur_x + iw + PAD_PX > MAX_ATLAS_W:
			cur_x = 0
			cur_y += row_h + PAD_PX
			row_h = 0
		placements.append({"rect_idx": int(item["rect_idx"]), "img": im, "x": cur_x, "y": cur_y})
		cur_x += iw + PAD_PX
		if cur_x > atlas_w:
			atlas_w = cur_x
		if ih > row_h:
			row_h = ih
	var atlas_h: int = maxi(1, cur_y + row_h)
	atlas_w = maxi(1, atlas_w)

	var new_sheet: Image = Image.create(atlas_w, atlas_h, false, Image.FORMAT_RGBA8)
	new_sheet.fill(Color(0.0, 0.0, 0.0, 0.0))
	for pl: Dictionary in placements:
		var im: Image = pl["img"] as Image
		var px: int = int(pl["x"])
		var py: int = int(pl["y"])
		var ridx: int = int(pl["rect_idx"])
		new_sheet.blit_rect(im, Rect2i(0, 0, im.get_width(), im.get_height()), Vector2i(px, py))
		var r: Array = new_rects[ridx] as Array
		r[1] = px
		r[2] = py
		new_rects[ridx] = r

	var save_err: Error = new_sheet.save_png(sheet_abs)
	if save_err != OK:
		push_error("Gagal menyimpan sheet.png untuk %s" % skin)
		return false

	m["rects"] = new_rects
	m["packed"] = new_packed
	var f: FileAccess = FileAccess.open(meta_abs, FileAccess.WRITE)
	if f == null:
		push_error("Gagal menulis anim_meta.json untuk %s" % skin)
		return false
	f.store_string(JSON.stringify(m))
	f.close()
	return true
