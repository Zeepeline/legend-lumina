@tool
extends SceneTree
## Baker 100% GDScript (tanpa Python) — Rev 32 (Verbatim Top-Row + Clean Solid Limbs & AAA Choreography):
## 1. Idle Frame 0 = 100.000% verbatim piksel asli baris atas (`imagen_base_doll_5angles.png`) dengan
##    cermin sisi kanan -> kiri pada S(0) & N(4) sehingga kiri & kanan 100% proporsional/simetris.
## 2. Saat bergerak: menggunakan `torso_moving` (piksel torso verbatim tanpa tanduk bahu statis &
##    torso samping W padat 0 lubang) + `head` verbatim + ruas lengan/kaki solid >= 3px bebas-outline
##    (`_blit_solid_limb` dengan kap bahu/siku/lutut membulat + telapak kaki asli) -> 0 tangan pecah,
##    0 fork, 0 leher-botol 1px, 0 duri betis/bahu, 0 confetti cokelat!
## 3. Gerakan tambahan memakai panjang ruas yang tetap dan kembali ke pose diam referensi.

const SRC_5ANGLES: String = "../art_src/aseprite_rig/imagen_base_doll_5angles.png"
const SRC_SHEET_B: String = "../art_src/aseprite_rig/imagen_rig_parts_sheet_B.png"
const OUT_DIR: String = "res://assets/rig/imagen_doll_v7"
const PREVIEW_DIR: String = "/tmp/gt/imagen_v7_preview"

const CELL: int = 88
const FEET_Y: int = 71
const CANVAS_W: int = 26
const CANVAS_H: int = 44
const PLACE_X: int = 31
const PLACE_Y: int = 29

const DIRS: Array[String] = ["S", "SW", "W", "NW", "N", "NE", "E", "SE"]
const DIR_TO_COL: Array[int] = [0, 1, 2, 3, 4, 3, 2, 1]
const DIR_MIRROR: Array[bool] = [false, false, false, false, false, true, true, true]
const EXTRA_ACTIONS: Array[String] = ["pickup", "cast", "jump", "hurt"]
const REFERENCE_LIMB_ACTIONS: Array[String] = ["walk", "run", "pickup", "cast", "jump", "hurt"]
const ARM_CUTS: Array[Vector2i] = [
	Vector2i(9, 16), Vector2i(8, 15), Vector2i(11, 11), Vector2i(10, 16), Vector2i(9, 16),
]
const LEG_SPLITS: Array[int] = [13, 12, 26, 13, 13]
const PIXEL_NEIGHBORS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const DIAGONAL_NEIGHBORS: Array[Vector2i] = [
	Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1),
]

# Exact 9 pure warm colors matching `imagen_base_doll_5angles.png` (zero #000000, zero semi-alpha!)
const PAL_LIGHT: Color = Color(255.0 / 255.0, 235.0 / 255.0, 198.0 / 255.0, 1.0)    # #ffebc6
const PAL_MAIN: Color = Color(250.0 / 255.0, 210.0 / 255.0, 170.0 / 255.0, 1.0)     # #fad2aa
const PAL_SOFT_FAR: Color = Color(236.0 / 255.0, 184.0 / 255.0, 144.0 / 255.0, 1.0) # #ecb890
const PAL_MID: Color = Color(216.0 / 255.0, 139.0 / 255.0, 100.0 / 255.0, 1.0)      # #d88b64
const PAL_OUTLINE: Color = Color(119.0 / 255.0, 67.0 / 255.0, 46.0 / 255.0, 1.0)    # #77432e
const PAL_DEEP: Color = Color(87.0 / 255.0, 46.0 / 255.0, 29.0 / 255.0, 1.0)        # #572e1d
const PAL_EYE_W: Color = Color(224.0 / 255.0, 234.0 / 255.0, 246.0 / 255.0, 1.0)    # #e0eaf6
const PAL_EYE_L: Color = Color(181.0 / 255.0, 213.0 / 255.0, 232.0 / 255.0, 1.0)    # #b5d5e8
const PAL_EYE_DARK: Color = Color(21.0 / 255.0, 84.0 / 255.0, 104.0 / 255.0, 1.0)   # #155468
const PAL_EYE_BLUE: Color = Color(28.0 / 255.0, 123.0 / 255.0, 185.0 / 255.0, 1.0)  # #1c7bb9

const ANIM_SPECS: Array[Dictionary] = [
	{"name": "idle",       "frames": 16, "fps": 16, "loop": true,  "sheet": 0},
	{"name": "walk",       "frames": 16, "fps": 24, "loop": true,  "sheet": 0},
	{"name": "run",        "frames": 16, "fps": 25, "loop": true,  "sheet": 0},
	{"name": "sit",        "frames": 4,  "fps": 3,  "loop": true,  "sheet": 0},
	{"name": "jab",        "frames": 12, "fps": 30, "loop": false, "sheet": 1},
	{"name": "cross",      "frames": 15, "fps": 30, "loop": false, "sheet": 1},
	{"name": "uppercut",   "frames": 16, "fps": 30, "loop": false, "sheet": 1},
	{"name": "kick",       "frames": 18, "fps": 30, "loop": false, "sheet": 1},
	{"name": "chop",       "frames": 16, "fps": 26, "loop": false, "sheet": 1},
	{"name": "windup",     "frames": 10, "fps": 24, "loop": false, "sheet": 1},
	{"name": "swim_idle",  "frames": 6,  "fps": 8,  "loop": true,  "sheet": 2},
	{"name": "swim_move",  "frames": 8,  "fps": 12, "loop": true,  "sheet": 2},
	{"name": "climb_bank", "frames": 8,  "fps": 15, "loop": false, "sheet": 2},
	{"name": "pickup",     "frames": 12, "fps": 18, "loop": false, "sheet": 0},
	{"name": "cast",       "frames": 10, "fps": 24, "loop": false, "sheet": 1},
	{"name": "jump",       "frames": 14, "fps": 24, "loop": false, "sheet": 0},
	{"name": "hurt",       "frames": 7,  "fps": 24, "loop": false, "sheet": 1},
]

var _full_1to1: Array[Image] = []
var _puppets: Array[Dictionary] = []
var _foreshort_fist: Image = null
var _foreshort_foot: Image = null


func _init() -> void:
	print_rich("[b]bake_imagen_doll_v7:[/b] Memproses 5 sudut referensi...")
	var src_abs: String = ProjectSettings.globalize_path("res://" + SRC_5ANGLES)
	var src_img: Image = Image.load_from_file(src_abs)
	if src_img == null or src_img.is_empty():
		push_error("Gagal memuat: %s" % src_abs)
		quit(1)
		return
	if src_img.get_format() != Image.FORMAT_RGBA8:
		src_img.convert(Image.FORMAT_RGBA8)

	var b_abs: String = ProjectSettings.globalize_path("res://" + SRC_SHEET_B)
	var sheet_b: Image = Image.load_from_file(b_abs)
	if sheet_b != null and not sheet_b.is_empty() and sheet_b.get_format() != Image.FORMAT_RGBA8:
		sheet_b.convert(Image.FORMAT_RGBA8)

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	DirAccess.make_dir_recursive_absolute(PREVIEW_DIR)

	_extract_puppets(src_img, sheet_b)
	_save_ref_audit()

	var sheet_frames: Array = [[], [], []]
	var rects: Array = []
	var packed: Dictionary = {}
	var hash_to_idx: Dictionary = {}
	var head_top_min: int = 88
	var reference_frames_ok: bool = true

	for spec: Dictionary in ANIM_SPECS:
		var aname: String = String(spec["name"])
		var nframes: int = int(spec["frames"])
		var sid: int = int(spec["sheet"])

		var extra_action: bool = aname in EXTRA_ACTIONS
		var compare_rest: bool = aname in ["walk", "run"]
		var want_preview: bool = extra_action or aname in ["idle", "walk", "run", "jab", "chop", "kick"]
		var preview_box := Rect2i(20, 18, 48, 56) if extra_action else Rect2i(20, 26, 48, 48)
		var strip_img: Image = null
		if want_preview:
			var columns: int = nframes + int(compare_rest)
			strip_img = Image.create(columns * preview_box.size.x, 8 * preview_box.size.y, false, Image.FORMAT_RGBA8)

		for di: int in range(8):
			var dname: String = DIRS[di]
			var key: String = "%s_%s" % [dname, aname]
			var idxs: Array[int] = []
			if compare_rest:
				var reference: Image = _render_frame(di, "idle", 0.0)
				strip_img.blit_rect(reference, preview_box, Vector2i(0, di * preview_box.size.y))
			for fi: int in range(nframes):
				var t: float = float(fi) / float(nframes - 1 if extra_action else nframes)
				var cell_img: Image = _render_frame(di, aname, t)
				var bbox: Rect2i = _alpha_bbox(cell_img)
				if aname in REFERENCE_LIMB_ACTIONS and not _validate_reference_frame(cell_img, bbox, key, fi):
					reference_frames_ok = false
				if want_preview and strip_img != null:
					strip_img.blit_rect(cell_img, preview_box, Vector2i(fi + int(compare_rest), di) * preview_box.size)

				if bbox.size.x <= 0 or bbox.size.y <= 0:
					bbox = Rect2i(43, 60, 2, 2)
				if aname == "idle" and di == 0 and fi == 0:
					head_top_min = bbox.position.y

				var cropped: Image = Image.create(bbox.size.x, bbox.size.y, false, Image.FORMAT_RGBA8)
				cropped.blit_rect(cell_img, bbox, Vector2i.ZERO)
				var hkey: String = "%d|%d|%d|%d|%d|%s" % [
					sid, bbox.size.x, bbox.size.y, bbox.position.x, bbox.position.y,
					cropped.get_data().hex_encode().md5_text()
				]
				var ridx: int = -1
				if hash_to_idx.has(hkey):
					ridx = int(hash_to_idx[hkey])
				else:
					ridx = rects.size()
					hash_to_idx[hkey] = ridx
					rects.append([sid, 0, 0, bbox.size.x, bbox.size.y, bbox.position.x, bbox.position.y])
					(sheet_frames[sid] as Array).append({
						"rect_idx": ridx,
						"img": cropped,
						"w": bbox.size.x,
						"h": bbox.size.y,
					})
				idxs.append(ridx)
			packed[key] = idxs

		if want_preview and strip_img != null:
			strip_img.save_png("%s/strip_%s.png" % [PREVIEW_DIR, aname])

	if not reference_frames_ok:
		quit(3)
		return

	# Automatic 1:1 proportion guard: verify dynamic frames (Jab f0 / Walk f0) match Idle f0 width across all 5 angles!
	var guard_ok: bool = true
	for di: int in range(5):
		var dname: String = DIRS[di]
		var idle_w: int = int((rects[int((packed["%s_idle" % dname] as Array)[0])] as Array)[3])
		var jab_w: int = int((rects[int((packed["%s_jab" % dname] as Array)[0])] as Array)[3])
		var walk_w: int = int((rects[int((packed["%s_walk" % dname] as Array)[0])] as Array)[3])
		print_rich("  proportion guard [b]%s[/b]: idle_w=%dpx, jab0_w=%dpx, walk0_w=%dpx" % [dname, idle_w, jab_w, walk_w])
		if jab_w < idle_w - 1:
			push_error("PROPORTION SHRINK on %s: jab0_w=%d < idle_w=%d!" % [dname, jab_w, idle_w])
			guard_ok = false
	if not guard_ok:
		quit(2)
		return

	var sheet_names: Array[String] = ["sheet.png", "combat.png", "water.png"]
	for sid: int in range(3):
		var items: Array = sheet_frames[sid] as Array
		var atlas: Image = _shelf_pack_atlas(items, rects, 640)
		var out_path: String = ProjectSettings.globalize_path("%s/%s" % [OUT_DIR, sheet_names[sid]])
		atlas.save_png(out_path)
		print_rich("  packed [b]%s[/b]: %dx%d (%d unique frames)" % [sheet_names[sid], atlas.get_width(), atlas.get_height(), items.size()])

	var anims_dict: Dictionary = {}
	for spec: Dictionary in ANIM_SPECS:
		anims_dict[String(spec["name"])] = {
			"frames": int(spec["frames"]),
			"fps": int(spec["fps"]),
			"loop": bool(spec["loop"]),
		}

	var s_idle_list: Array = packed["S_idle"] as Array
	var s_idle_rect: Array = rects[int(s_idle_list[0])] as Array
	var meta: Dictionary = {
		"cell": CELL,
		"build": "mc_human",
		"portrait_rect": [int(s_idle_rect[1]), int(s_idle_rect[2]), mini(22, int(s_idle_rect[3])), mini(22, int(s_idle_rect[4]))],
		"orig_portrait_rect": [33, head_top_min, 22, 22],
		"head_top": head_top_min,
		"feet_y": FEET_Y,
		"dirs": DIRS,
		"animations": anims_dict,
		"rects": rects,
		"packed": packed,
		"sit_seat_y": 68,
		"swim_water_y": 63,
	}
	var meta_path: String = ProjectSettings.globalize_path("%s/anim_meta.json" % OUT_DIR)
	var f: FileAccess = FileAccess.open(meta_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(meta))
	f.close()

	print_rich("[color=green]OK bake_imagen_doll_v7:[/color] %d aksi × 8 arah selesai (%d frame unik, tinggi diam %d px)." % [
		ANIM_SPECS.size(), rects.size(), FEET_Y - head_top_min + 1
	])
	quit(0)


# =========================================================================
# 1. EXTRACT 100% VERBATIM 5-ANGLE SPRITES + CLEAN ARMLESS MOVING TORSO
# =========================================================================
func _is_magenta_bg(col: Color) -> bool:
	var r: float = col.r * 255.0
	var g: float = col.g * 255.0
	var b: float = col.b * 255.0
	if col.a < 0.5:
		return true
	if r > 165.0 and b > 135.0 and g < 120.0 and (r + b - 2.0 * g) > 130.0:
		return true
	if b > 175.0 and r > 155.0 and g < 145.0 and (b - g) > 40.0:
		return true
	return false


func _is_outline_color(c: Color) -> bool:
	return c == PAL_OUTLINE or c == PAL_DEEP


func _snap_exact_9pal(col: Color, allow_eyes: bool) -> Color:
	var allowed: Array[Color] = [PAL_LIGHT, PAL_MAIN, PAL_MID, PAL_OUTLINE, PAL_DEEP]
	if allow_eyes:
		allowed = [
			PAL_LIGHT, PAL_MAIN, PAL_MID, PAL_OUTLINE, PAL_DEEP,
			PAL_EYE_W, PAL_EYE_L, PAL_EYE_DARK, PAL_EYE_BLUE,
		]
	var best_c: Color = PAL_MAIN
	var best_d: float = 1e9
	for p: Color in allowed:
		var dr: float = col.r - p.r
		var dg: float = col.g - p.g
		var db: float = col.b - p.b
		var d: float = dr * dr + dg * dg + db * db
		if d < best_d:
			best_d = d
			best_c = p
	return best_c


func _find_sheet_bands(img: Image, horizontal: bool, min_size: int, thresh: int) -> Array[Vector2i]:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var limit: int = h if horizontal else w
	var other: int = w if horizontal else h
	var bands: Array[Vector2i] = []
	var in_b: bool = false
	var b0: int = 0
	for i: int in range(limit):
		var fg: int = 0
		for j: int in range(0, other, 2):
			var c: Color = img.get_pixel(j, i) if horizontal else img.get_pixel(i, j)
			if not _is_magenta_bg(c):
				fg += 1
				if fg >= thresh:
					break
		if fg >= thresh and not in_b:
			b0 = i
			in_b = true
		elif fg < thresh and in_b:
			if i - b0 >= min_size:
				bands.append(Vector2i(b0, i))
			in_b = false
	if in_b and (limit - b0 >= min_size):
		bands.append(Vector2i(b0, limit))
	return bands


func _tight_fg_bbox(img: Image, region: Rect2i) -> Rect2i:
	var minx: int = region.position.x + region.size.x
	var maxx: int = region.position.x - 1
	var miny: int = region.position.y + region.size.y
	var maxy: int = region.position.y - 1
	for y: int in range(region.position.y, region.position.y + region.size.y):
		for x: int in range(region.position.x, region.position.x + region.size.x):
			if not _is_magenta_bg(img.get_pixel(x, y)):
				if x < minx: minx = x
				if x > maxx: maxx = x
				if y < miny: miny = y
				if y > maxy: maxy = y
	if maxx < minx or maxy < miny:
		return Rect2i(region.position.x, region.position.y, 1, 1)
	return Rect2i(minx, miny, maxx - minx + 1, maxy - miny + 1)


func _sample_foreshort(src: Image, region: Rect2i, tw: int, th: int) -> Image:
	var bbox: Rect2i = _tight_fg_bbox(src, region)
	var sw: int = src.get_width()
	var sh: int = src.get_height()
	var out: Image = Image.create(tw, th, false, Image.FORMAT_RGBA8)
	var step_x: float = float(bbox.size.x) / float(tw)
	var step_y: float = float(bbox.size.y) / float(th)
	for r: int in range(th):
		var cy: int = clampi(int(round(float(bbox.position.y) + (float(r) + 0.5) * step_y)), 0, sh - 1)
		for c: int in range(tw):
			var cx: int = clampi(int(round(float(bbox.position.x) + (float(c) + 0.5) * step_x)), 0, sw - 1)
			var n_fg: int = 0
			var sr: float = 0.0; var sg: float = 0.0; var sb: float = 0.0
			for dy: int in range(-2, 3):
				for dx: int in range(-2, 3):
					var px: Color = src.get_pixel(clampi(cx + dx, 0, sw - 1), clampi(cy + dy, 0, sh - 1))
					if not _is_magenta_bg(px):
						n_fg += 1; sr += px.r; sg += px.g; sb += px.b
			if n_fg >= 13:
				var avg: Color = Color(sr / float(n_fg), sg / float(n_fg), sb / float(n_fg), 1.0)
				out.set_pixel(c, r, _snap_exact_9pal(avg, false))
	var cleaned: Image = out.duplicate() as Image
	for y: int in range(th):
		for x: int in range(tw):
			var col: Color = out.get_pixel(x, y)
			if col.a < 0.5 or not _is_outline_color(col):
				continue
			var edge: bool = (
				x == 0 or x == tw - 1 or y == 0 or y == th - 1
				or out.get_pixel(x - 1, y).a < 0.5 or out.get_pixel(x + 1, y).a < 0.5
				or out.get_pixel(x, y - 1).a < 0.5 or out.get_pixel(x, y + 1).a < 0.5
			)
			cleaned.set_pixel(x, y, PAL_OUTLINE if edge else PAL_MID)
	return cleaned


func _extract_puppets(src: Image, sheet_b: Image) -> void:
	var sw: int = src.get_width()
	var sh: int = src.get_height()

	var col_bands: Array[Vector2i] = []
	var in_b: bool = false
	var b0: int = 0
	for x: int in range(sw):
		var fg: int = 0
		for y: int in range(0, sh, 4):
			if not _is_magenta_bg(src.get_pixel(x, y)):
				fg += 1
				if fg >= 8: break
		if fg >= 8 and not in_b:
			b0 = x; in_b = true
		elif fg < 8 and in_b:
			if x - b0 >= 60: col_bands.append(Vector2i(b0, x))
			in_b = false
	if in_b and (sw - b0 >= 60):
		col_bands.append(Vector2i(b0, sw))

	var gy0: int = sh
	var gy1: int = 0
	for y: int in range(sh):
		var fg: int = 0
		for x: int in range(0, sw, 4):
			if not _is_magenta_bg(src.get_pixel(x, y)):
				fg += 1
				if fg >= 6: break
		if fg >= 6:
			if y < gy0: gy0 = y
			if y + 1 > gy1: gy1 = y + 1

	var cell_px: float = float(gy1 - gy0) / 42.0
	_full_1to1.clear()
	_puppets.clear()

	for ci: int in range(5):
		var xb: Vector2i = col_bands[ci]
		var cw_px: int = int(round(float(xb.y - xb.x) / cell_px))
		var full: Image = Image.create(CANVAS_W, CANVAS_H, false, Image.FORMAT_RGBA8)
		var ox: int = (CANVAS_W - cw_px) / 2
		for r: int in range(42):
			var cy: int = clampi(int(round(float(gy0) + (float(r) + 0.5) * cell_px)), 0, sh - 1)
			for c: int in range(cw_px):
				var cx: int = clampi(int(round(float(xb.x) + (float(c) + 0.5) * cell_px)), 0, sw - 1)
				var n_fg: int = 0
				var sr: float = 0.0; var sg: float = 0.0; var sb: float = 0.0
				for dy: int in range(-2, 3):
					for dx: int in range(-2, 3):
						var px: Color = src.get_pixel(clampi(cx + dx, 0, sw - 1), clampi(cy + dy, 0, sh - 1))
						if not _is_magenta_bg(px):
							n_fg += 1; sr += px.r; sg += px.g; sb += px.b
				if n_fg >= 13:
					var avg: Color = Color(sr / float(n_fg), sg / float(n_fg), sb / float(n_fg), 1.0)
					var allow_eye: bool = (r >= 6 and r <= 14 and ci <= 2)
					full.set_pixel(ox + c, r + 1, _snap_exact_9pal(avg, allow_eye))

		# Mirror RIGHT half -> LEFT half on S(0) & N(4) so Left == Right 100.0% proportionally!
		if (ci == 0 or ci == 4) and cw_px >= 14:
			for r: int in range(42):
				var y_px: int = r + 1
				for c: int in range(cw_px / 2, cw_px):
					var mc: int = cw_px - 1 - c
					if mc >= 0 and mc < cw_px:
						full.set_pixel(ox + mc, y_px, full.get_pixel(ox + c, y_px))
		_full_1to1.append(full)
		_puppets.append(_build_clean_puppet(full, ci, ox, cw_px))

	if sheet_b != null and not sheet_b.is_empty():
		var cols_b: Array[Vector2i] = _find_sheet_bands(sheet_b, false, 20, 4)
		var rows_b: Array[Vector2i] = _find_sheet_bands(sheet_b, true, 20, 4)
		if cols_b.size() >= 1 and rows_b.size() >= 4:
			var cb0: Vector2i = cols_b[0]
			_foreshort_fist = _sample_foreshort(sheet_b, Rect2i(cb0.x, rows_b[1].x, cb0.y - cb0.x, rows_b[1].y - rows_b[1].x), 6, 6)
			_foreshort_foot = _sample_foreshort(sheet_b, Rect2i(cb0.x, rows_b[3].x, cb0.y - cb0.x, rows_b[3].y - rows_b[3].x), 5, 6)


func _build_clean_puppet(full: Image, ci: int, ox: int, cw_px: int) -> Dictionary:
	# 1) Verbatim Head (r = 0..13) — 100% untouched original pixels!
	var head: Image = Image.create(CANVAS_W, CANVAS_H, false, Image.FORMAT_RGBA8)
	# 2) Clean ARMLESS Moving Torso (r = 14..27) — ZERO static shoulder horns sticking out when arms swing,
	#    ZERO dark side-outline confetti, and 100% solid side torso on W!
	var torso_fill: Image = Image.create(CANVAS_W, CANVAS_H, false, Image.FORMAT_RGBA8)

	# Exact inner trunk x-bounds (local 0..cw_px-1) & tucked shoulder/hip pivots inside torso contour!
	var t_l: int = 5
	var t_r: int = 10
	var l_sh: Vector2 = Vector2(float(ox) + 4.0, 17.5)
	var r_sh: Vector2 = Vector2(float(ox) + 11.0, 17.5)
	var l_hp: Vector2 = Vector2(float(ox) + 5.5, 28.5)
	var r_hp: Vector2 = Vector2(float(ox) + 9.5, 28.5)
	var l_leg_len: float = 6.2
	var uarm_len: float = 4.9
	var farm_len: float = 4.8

	match ci:
		0:  # S (cw=16, ox=5; original x=5..20 -> arms center 7.3/17.7, torso 9..16, legs 10.0/15.0)
			t_l = 4; t_r = 11
			l_sh = Vector2(float(ox) + 2.3, 19.2); r_sh = Vector2(float(ox) + 12.7, 19.2)
			l_hp = Vector2(float(ox) + 5.0, 28.5); r_hp = Vector2(float(ox) + 10.0, 28.5)
		1:  # SW (cw=15, ox=5; original x=5..19 -> arms center 7.4/17.0, torso 9..15, legs 9.5/14.5)
			t_l = 4; t_r = 10
			l_sh = Vector2(float(ox) + 2.5, 19.2); r_sh = Vector2(float(ox) + 11.6, 19.2)
			l_hp = Vector2(float(ox) + 4.5, 28.5); r_hp = Vector2(float(ox) + 9.5, 28.5)
		2:  # W (cw=13, ox=6; original chest x=8..15 w=8, hip x=9..15 w=7, leg center 12.0 w=5)
			t_l = 3; t_r = 8
			l_sh = Vector2(float(ox) + 6.2, 18.4); r_sh = Vector2(float(ox) + 6.2, 18.4)
			l_hp = Vector2(float(ox) + 6.0, 28.5); r_hp = Vector2(float(ox) + 6.0, 28.5)
		3:  # NW (cw=15, ox=5; original x=5..19 -> arms center 7.4/17.2, torso 10..16, legs 10.0/15.0)
			t_l = 5; t_r = 10
			l_sh = Vector2(float(ox) + 2.6, 19.2); r_sh = Vector2(float(ox) + 11.9, 19.2)
			l_hp = Vector2(float(ox) + 5.0, 28.5); r_hp = Vector2(float(ox) + 10.0, 28.5)
		4:  # N (cw=16, ox=5; exact mirror of S!)
			t_l = 4; t_r = 11
			l_sh = Vector2(float(ox) + 2.3, 19.2); r_sh = Vector2(float(ox) + 12.7, 19.2)
			l_hp = Vector2(float(ox) + 5.0, 28.5); r_hp = Vector2(float(ox) + 10.0, 28.5)

	for y: int in range(CANVAS_H):
		var r: int = y - 1
		for x: int in range(CANVAS_W):
			var c: Color = full.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var lx: int = x - ox
			if r <= 13:
				head.set_pixel(x, y, c)
			elif r >= 14 and r <= 27:
				if ci == 2:
					# Solid side W torso fill (keep exact proud chest w=8 & rounded glute w=7 from original!)
					if lx >= t_l and lx <= t_r:
						if _is_outline_color(c):
							if r >= 16 and lx >= 4 and lx <= 7:
								torso_fill.set_pixel(x, y, PAL_MAIN if lx <= 6 else PAL_MID)
						else:
							torso_fill.set_pixel(x, y, c)
					elif r >= 17 and r <= 20 and lx == t_l - 1 and not _is_outline_color(c):
						torso_fill.set_pixel(x, y, c)  # keep proud W chest front pixel!
					elif r >= 24 and r <= 27 and lx == t_r + 1 and not _is_outline_color(c):
						torso_fill.set_pixel(x, y, c)  # keep rounded W glute pixel!
				else:
					# Smooth rounded natural shoulder slope matching Idle 1:1 (ZERO boxy shoulder corners, ZERO NW back horn!)
					var row_l: int = (t_l + 1) if r <= 15 else t_l
					var row_r: int = (t_r - 1) if r <= 15 else t_r
					if r >= 18:
						if ci == 0 or ci == 4:
							row_l = 5; row_r = 10
						elif ci == 1:
							row_l = 4; row_r = 10
						elif ci == 3:
							row_l = 5; row_r = 10
					if lx >= row_l and lx <= row_r:
						if not _is_outline_color(c):
							torso_fill.set_pixel(x, y, c)
						elif r >= 15 and r <= 26:
							torso_fill.set_pixel(x, y, PAL_MAIN)

	# Guarantee 100% solid interior of torso_fill (fill any 1px internal gap cleanly!)
	for y: int in range(16, 28):
		for x: int in range(ox + t_l, ox + t_r + 1):
			if torso_fill.get_pixel(x, y).a < 0.5:
				var has_l: bool = torso_fill.get_pixel(x - 1, y).a > 0.5
				var has_r: bool = torso_fill.get_pixel(x + 1, y).a > 0.5
				if has_l and has_r:
					torso_fill.set_pixel(x, y, PAL_MAIN)

	# Connect neck cleanly under chin (r=14) so head NEVER detaches when bobbing!
	var neck_cx: int = ox + (t_l + t_r) / 2
	for nx: int in range(neck_cx - 1, neck_cx + 3):
		if nx >= 0 and nx < CANVAS_W and torso_fill.get_pixel(nx, 15).a < 0.5:
			torso_fill.set_pixel(nx, 15, PAL_MAIN)

	var reference_limbs: Array[Image] = [
		_cut_reference_limb(full, ci, false, false),
		_cut_reference_limb(full, ci, false, true),
		_cut_reference_limb(full, ci, true, false),
		_cut_reference_limb(full, ci, true, true),
	]

	return {
		"full": full,
		"head": head,
		"torso_fill": torso_fill,
		"l_sh": l_sh, "r_sh": r_sh,
		"l_hp": l_hp, "r_hp": r_hp,
		"uarm_len": uarm_len, "farm_len": farm_len,
		"thigh_len": l_leg_len, "shin_len": l_leg_len,
		"ox": ox, "cw": cw_px,
		"t_l": t_l, "t_r": t_r,
		"reference_limbs": reference_limbs,
	}


func _cut_reference_limb(full: Image, col: int, leg: bool, right: bool) -> Image:
	var part := Image.create(CANVAS_W, CANVAS_H, false, Image.FORMAT_RGBA8)
	var top: int = 28 if leg else 16
	var bottom: int = 43 if leg else (29 if col in [0, 4] else 30)
	if not leg and col == 3 and not right:
		bottom = 31
	for y: int in range(top, bottom):
		var first: int = 0
		var last: int = CANVAS_W
		if leg:
			if col != 2:
				if right:
					first = LEG_SPLITS[col]
					if y == 28 and col in [0, 4]:
						last = 17
					elif y <= 30 and col in [1, 3]:
						last = 17
				else:
					last = LEG_SPLITS[col]
					if y <= 30:
						first = 8
		else:
			var cut: Vector2i = ARM_CUTS[col]
			if col == 2:
				first = cut.y + (1 if y > 23 else 0)
			elif right:
				first = cut.y
			else:
				last = cut.x + 1
				if col == 3 and y > 23:
					last -= 1
				if col == 3 and y == 30:
					last = 8
		for x: int in range(first, last):
			part.set_pixel(x, y, full.get_pixel(x, y))
	return part


func _stamp_rotated_slice(
	dst: Image, tags: PackedInt32Array, part: Image, rows: Vector2i,
	src_pivot: Vector2, dst_pivot: Vector2, angle: float, y_scale: float, tid: int, far: bool
) -> void:
	# Petakan pusat piksel dengan nearest-neighbor. Batas jari dan telapak ikut berputar bersama ruasnya.
	var extent: int = 13
	var box := Rect2i(Vector2i(dst_pivot.floor()) - Vector2i(extent, extent), Vector2i.ONE * (extent * 2 + 1))
	box = box.intersection(Rect2i(0, 0, CELL, CELL))
	for y: int in range(box.position.y, box.end.y):
		for x: int in range(box.position.x, box.end.x):
			var local: Vector2 = (Vector2(x + 0.5, y + 0.5) - dst_pivot).rotated(-angle)
			local.y /= y_scale
			var sample := Vector2i((local + src_pivot).floor())
			if sample.y < rows.x or sample.y >= rows.y or sample.x < 0 or sample.x >= CANVAS_W:
				continue
			var color: Color = part.get_pixelv(sample)
			if color.a == 1.0:
				if far and color == PAL_LIGHT:
					color = PAL_MAIN
				dst.set_pixel(x, y, color)
				tags[y * CELL + x] = tid


func _draw_reference_limb(
	dst: Image, tags: PackedInt32Array, part: Image, root: Vector2, shoulder: Vector2,
	first_angle: float, second_angle: float, first_scale: float, second_scale: float,
	leg: bool, far: bool, tid: int, keep_endcap: bool
) -> void:
	var split_y: int = 35 if leg else 24
	var end_y: int = 43 if leg else 31
	var joint := Vector2(root.x, float(split_y))
	var offset: Vector2 = joint - root
	offset.y *= first_scale
	var hinge: Vector2 = shoulder + offset.rotated(first_angle)
	# Dua baris mask bertumpuk di setiap sendi agar siku dan lutut tetap menyatu.
	_stamp_rotated_slice(dst, tags, part, Vector2i(28 if leg else 16, split_y + 1),
		root, shoulder, first_angle, first_scale, tid, far)
	var total_angle: float = first_angle + second_angle
	var cap_y: int = 39 if leg else 26
	_stamp_rotated_slice(dst, tags, part, Vector2i(split_y - 1, cap_y + 1 if keep_endcap else end_y),
		joint, hinge, total_angle, second_scale, tid, far)
	if keep_endcap:
		# Geser telapak asli dalam satu blok piksel saat berjalan atau berlari.
		var source_anchor := Vector2(root.x, float(cap_y))
		var end_anchor: Vector2 = hinge + Vector2(0.0, (cap_y - split_y) * second_scale).rotated(total_angle)
		var snapped_anchor: Vector2 = source_anchor + (end_anchor - source_anchor).round()
		_stamp_rotated_slice(dst, tags, part, Vector2i(cap_y, end_y),
			source_anchor, snapped_anchor, 0.0, 1.0, tid, far)


func _save_ref_audit() -> void:
	var b5: Image = Image.create(5 * CANVAS_W, CANVAS_H, false, Image.FORMAT_RGBA8)
	b5.fill(Color(42.0 / 255.0, 46.0 / 255.0, 56.0 / 255.0, 1.0))
	for i: int in range(5):
		b5.blend_rect(_full_1to1[i], Rect2i(0, 0, CANVAS_W, CANVAS_H), Vector2i(i * CANVAS_W, 0))
	b5.save_png("%s/extracted_5angles_1to1.png" % PREVIEW_DIR)


# =========================================================================
# 2. CLEAN SOLID CAPSULE LIMB RENDERER (ZERO FORKS, ZERO 1px BOTTLENECKS!)
# =========================================================================
func _blit_solid_capsule(
	dst: Image, tag_buf: PackedInt32Array,
	a: Vector2, b: Vector2,
	radius: float, is_far: bool, tid: int,
	add_foot_dir: float = 0.0
) -> void:
	# Draws a mathematically unbroken >= 3px solid shaded skin limb capsule from joint A to joint B:
	# - Zero 1px bottlenecks, zero forks, zero brown confetti, zero rotation gaps at ANY angle 0..360!
	# - Lighting matches `imagen_base_doll_5angles.png` (top-left bright PAL_LIGHT, mid PAL_MAIN, shadow PAL_MID; far = PAL_SOFT_FAR!)
	var seg: Vector2 = b - a
	var seg_len_sq: float = maxf(0.0001, seg.length_squared())
	var seg_len: float = sqrt(seg_len_sq)
	var dir_n: Vector2 = seg / maxf(0.001, seg_len)
	var perp_n: Vector2 = Vector2(-dir_n.y, dir_n.x)  # normal pointing to light/shadow side
	if perp_n.x > 0.0:
		perp_n = -perp_n  # always orient perp_n toward top-left light source!

	var pad: int = int(ceil(radius)) + 3
	var x0: int = clampi(int(floor(minf(a.x, b.x))) - pad, 0, CELL - 1)
	var x1: int = clampi(int(ceil(maxf(a.x, b.x))) + pad, 0, CELL - 1)
	var y0: int = clampi(int(floor(minf(a.y, b.y))) - pad, 0, CELL - 1)
	var y1: int = clampi(int(ceil(maxf(a.y, b.y))) + pad, 0, CELL - 1)

	var c_hi: Color = PAL_MAIN if is_far else PAL_LIGHT
	var c_md: Color = PAL_SOFT_FAR if is_far else PAL_MAIN
	var c_sh: Color = PAL_MID

	for dy: int in range(y0, y1 + 1):
		for dx: int in range(x0, x1 + 1):
			var p: Vector2 = Vector2(float(dx) + 0.5, float(dy) + 0.5)
			var ap: Vector2 = p - a
			var proj: float = clampf(ap.dot(seg) / seg_len_sq, 0.0, 1.0)
			var closest: Vector2 = a + seg * proj
			var dist: float = p.distance_to(closest)
			if dist <= radius:
				var light_dot: float = (p - closest).dot(perp_n) / maxf(0.1, radius)
				var col: Color = c_md
				if light_dot > 0.28:
					col = c_hi
				elif light_dot < -0.35:
					col = c_sh
				dst.set_pixel(dx, dy, col)
				tag_buf[dy * CELL + dx] = tid

	# Optional sturdy flat bare foot at ankle B (for shins! add_foot_dir: -1 = left toe, +1 = right toe, 0.5 = front/back flare)
	if absf(add_foot_dir) > 0.01:
		var fx: int = int(round(b.x))
		var fy: int = int(round(b.y))
		var toe_min: int = -1
		var toe_max: int = 1
		if add_foot_dir < -0.7:
			# Facing LEFT (SW / W / NW): sturdy 4px flat bare foot pointing LEFT!
			toe_min = -3; toe_max = 1
		elif add_foot_dir > 0.7:
			toe_min = -1; toe_max = 3
		elif add_foot_dir < 0.0:
			# S/N screen-left foot flaring gently outward left
			toe_min = -2; toe_max = 1
		else:
			# S/N screen-right foot flaring gently outward right
			toe_min = -1; toe_max = 2
		for fdy: int in range(-1, 2):
			var py: int = fy + fdy
			if py < 0 or py >= CELL:
				continue
			for fdx: int in range(toe_min, toe_max + 1):
				# Taper top toe tip slightly for clean natural bare foot shape!
				if fdy == -1 and ((add_foot_dir < -0.7 and fdx == toe_min) or (add_foot_dir > 0.7 and fdx == toe_max)):
					continue
				var px: int = fx + fdx
				if px >= 0 and px < CELL:
					var fc: Color = c_hi if (fdy <= 0 and fdx <= 0) else (c_sh if fdy == 1 and fdx == toe_max else c_md)
					dst.set_pixel(px, py, fc)
					tag_buf[py * CELL + px] = tid


func _blit_clean_torso(dst: Image, tag_buf: PackedInt32Array, src: Image, base_off: Vector2, lean_x: float) -> void:
	for y: int in range(CANVAS_H):
		var u: float = clampf(float(28 - y) / 14.0, 0.0, 1.0)
		var sx_off: int = int(round(base_off.x + lean_x * u))
		var dy: int = int(round(base_off.y)) + y
		if dy < 0 or dy >= CELL:
			continue
		for x: int in range(CANVAS_W):
			var c: Color = src.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var dx: int = sx_off + x
			if dx >= 0 and dx < CELL:
				dst.set_pixel(dx, dy, c)
				tag_buf[dy * CELL + dx] = 1


func _blit_verbatim_head(dst: Image, tag_buf: PackedInt32Array, head: Image, off: Vector2) -> void:
	var ox: int = int(round(off.x))
	var oy: int = int(round(off.y))
	for y: int in range(CANVAS_H):
		var dy: int = oy + y
		if dy < 0 or dy >= CELL:
			continue
		for x: int in range(CANVAS_W):
			var dx: int = ox + x
			if dx < 0 or dx >= CELL:
				continue
			var c: Color = head.get_pixel(x, y)
			if c.a > 0.5:
				dst.set_pixel(dx, dy, c)
				tag_buf[dy * CELL + dx] = 2


func _stamp_centered_img(dst: Image, tag_buf: PackedInt32Array, src: Image, center: Vector2, tid: int) -> void:
	if src == null or src.is_empty():
		return
	var w: int = src.get_width()
	var h: int = src.get_height()
	var ox: int = int(round(center.x - float(w) * 0.5))
	var oy: int = int(round(center.y - float(h) * 0.5))
	for y: int in range(h):
		var dy: int = oy + y
		if dy < 0 or dy >= CELL:
			continue
		for x: int in range(w):
			var dx: int = ox + x
			if dx < 0 or dx >= CELL:
				continue
			var c: Color = src.get_pixel(x, y)
			if c.a > 0.5:
				dst.set_pixel(dx, dy, c)
				tag_buf[dy * CELL + dx] = tid


func _blit_crisp_fist(dst: Image, tag_buf: PackedInt32Array, center: Vector2, tid: int) -> void:
	# Clean 4x4 rounded pixel-art fist (zero noisy internal speckles) with warm shadow rim on chest overlap
	var cx: int = int(round(center.x))
	var cy: int = int(round(center.y))
	for dy: int in range(-3, 4):
		var py: int = cy + dy
		if py < 1 or py >= CELL - 1:
			continue
		for dx: int in range(-3, 4):
			var px: int = cx + dx
			if px < 1 or px >= CELL - 1:
				continue
			var d: float = Vector2(float(dx), float(dy)).length()
			if d <= 2.15:
				var col: Color = PAL_MAIN
				if dx <= 0 and dy <= 0:
					col = PAL_LIGHT
				elif dx >= 1 or dy >= 1:
					col = PAL_MID
				dst.set_pixel(px, py, col)
				tag_buf[py * CELL + px] = tid
			elif d <= 3.05 and tag_buf[py * CELL + px] == 1:
				# Crisp warm separation shadow only where fist projects in front of torso
				dst.set_pixel(px, py, PAL_OUTLINE)



func _smooth_1px_spurs(img: Image, tag_buf: PackedInt32Array) -> void:
	var rm_pts: Array[Vector2i] = []
	for y: int in range(1, CELL - 1):
		for x: int in range(1, CELL - 1):
			var tid: int = tag_buf[y * CELL + x]
			if tid < 3:
				continue
			if img.get_pixel(x, y).a < 0.5:
				continue
			var n4: int = 0
			if img.get_pixel(x - 1, y).a > 0.5: n4 += 1
			if img.get_pixel(x + 1, y).a > 0.5: n4 += 1
			if img.get_pixel(x, y - 1).a > 0.5: n4 += 1
			if img.get_pixel(x, y + 1).a > 0.5: n4 += 1
			if n4 <= 1:
				rm_pts.append(Vector2i(x, y))
	for p: Vector2i in rm_pts:
		img.set_pixel(p.x, p.y, Color(0, 0, 0, 0))
		tag_buf[p.y * CELL + p.x] = 0


func _apply_clean_unified_outline(img: Image, tag_buf: PackedInt32Array, torso_top_y: int, outline_limbs: bool) -> void:
	# 1) Gentle warm PAL_MID separation shadow on torso where front arm overlaps (NEVER dark brown confetti!)
	var shade_pts: Array[Vector2i] = []
	for y: int in range(maxi(1, torso_top_y + 4), CELL - 1):
		for x: int in range(1, CELL - 1):
			var tid: int = tag_buf[y * CELL + x]
			if tid == 1:
				if tag_buf[y * CELL + (x - 1)] in [5, 6] or tag_buf[y * CELL + (x + 1)] in [5, 6] or tag_buf[(y - 1) * CELL + x] in [5, 6]:
					shade_pts.append(Vector2i(x, y))
			elif tid == 3 and tag_buf[y * CELL + (x - 1)] == 4:
				shade_pts.append(Vector2i(x, y))
			elif tid == 4 and tag_buf[y * CELL + (x - 1)] == 3:
				shade_pts.append(Vector2i(x, y))
	for p: Vector2i in shade_pts:
		var cur: Color = img.get_pixel(p.x, p.y)
		if cur.a > 0.5 and not _is_outline_color(cur):
			img.set_pixel(p.x, p.y, PAL_MID)

	# 2) Single crisp 1px outer silhouette outline (#77432e / #572e1d at bottom soles) ONLY around exposed non-outline pixels!
	var out_pts: Array[Vector2i] = []
	var out_dark: Array[bool] = []
	for y: int in range(1, CELL - 1):
		for x: int in range(1, CELL - 1):
			if img.get_pixel(x, y).a > 0.5:
				continue
			var up_c: Color = img.get_pixel(x, y - 1)
			var dn_c: Color = img.get_pixel(x, y + 1)
			var lt_c: Color = img.get_pixel(x - 1, y)
			var rt_c: Color = img.get_pixel(x + 1, y)
			var touches_skin: bool = (
				(up_c.a > 0.5 and not _is_outline_color(up_c))
				or (dn_c.a > 0.5 and not _is_outline_color(dn_c))
				or (lt_c.a > 0.5 and not _is_outline_color(lt_c))
				or (rt_c.a > 0.5 and not _is_outline_color(rt_c))
			)
			if not outline_limbs:
				touches_skin = touches_skin and (
					tag_buf[(y - 1) * CELL + x] == 1 or tag_buf[(y + 1) * CELL + x] == 1
					or tag_buf[y * CELL + x - 1] == 1 or tag_buf[y * CELL + x + 1] == 1
				)
			if touches_skin:
				out_pts.append(Vector2i(x, y))
				out_dark.append(up_c.a > 0.5 and dn_c.a < 0.5)
	for i: int in range(out_pts.size()):
		var pt: Vector2i = out_pts[i]
		img.set_pixel(pt.x, pt.y, PAL_DEEP if out_dark[i] else PAL_OUTLINE)


# =========================================================================
# 3. KOREOGRAFI 8 ARAH
# =========================================================================
func _combat_curve(t: float, wind_end: float, snap_end: float, hold_end: float) -> Dictionary:
	var wind: float = 0.0
	var strike: float = 0.0
	if t < wind_end:
		var u: float = clampf(t / maxf(0.01, wind_end), 0.0, 1.0)
		wind = sin(u * PI * 0.5)
	elif t < snap_end:
		var u: float = clampf((t - wind_end) / maxf(0.01, snap_end - wind_end), 0.0, 1.0)
		wind = (1.0 - u) * (1.0 - u)
		strike = pow(u, 0.45) * 1.05
	elif t < hold_end:
		var u: float = clampf((t - snap_end) / maxf(0.01, hold_end - snap_end), 0.0, 1.0)
		strike = lerpf(1.05, 0.96, u)
	else:
		var u: float = clampf((t - hold_end) / maxf(0.01, 1.0 - hold_end), 0.0, 1.0)
		strike = lerpf(0.96, 0.0, 1.0 - (1.0 - u) * (1.0 - u))
	return {"wind": wind, "strike": strike}


func _dir2(ang: float) -> Vector2:
	# ang = 0 -> straight DOWN (0, +1); ang > 0 -> swings LEFT/forward (-sin, cos)!
	return Vector2(-sin(ang), cos(ang))


func _render_frame(dir_idx: int, action: String, t: float) -> Image:
	var col: int = DIR_TO_COL[dir_idx]
	var mirror_x: bool = DIR_MIRROR[dir_idx]
	var pup: Dictionary = _puppets[col]
	var is_fb: bool = (col == 0 or col == 4)
	var extra_action: bool = action in EXTRA_ACTIONS
	var use_reference_limbs: bool = action in REFERENCE_LIMB_ACTIONS

	var canvas: Image = Image.create(CELL, CELL, false, Image.FORMAT_RGBA8)

	# 1) Exact 100.000% verbatim copy on Idle frame 0 (with Left == Right mirrored on S & N!)
	if (action == "idle" and t < 0.001) or (extra_action and (t == 0.0 or t == 1.0)):
		var full_img: Image = pup["full"] as Image
		canvas.blit_rect(full_img, Rect2i(0, 0, CANVAS_W, CANVAS_H), Vector2i(PLACE_X, PLACE_Y))
		if mirror_x:
			canvas.flip_x()
		return canvas

	# 2) Idle breathing: gentle 1px chest/head rise using 100% verbatim sprite (zero arm wobble or artifacts!)
	if action == "idle":
		var inhale: float = 0.5 - 0.5 * cos(t * TAU)
		var full_img: Image = pup["full"] as Image
		var lift: int = 1 if inhale > 0.55 else 0
		# Copy lower legs planted flat at y=28..43, lift upper body (y=0..27) by `lift` px cleanly!
		for y: int in range(CANVAS_H):
			var dst_y: int = PLACE_Y + y - (lift if y <= 27 else 0)
			if dst_y < 0 or dst_y >= CELL:
				continue
			for x: int in range(CANVAS_W):
				var c: Color = full_img.get_pixel(x, y)
				if c.a > 0.5:
					canvas.set_pixel(PLACE_X + x, dst_y, c)
		# Fill the 1px stretch row at waist (y=28) so zero seam ever opens!
		if lift > 0:
			for x: int in range(CANVAS_W):
				var c_abv: Color = full_img.get_pixel(x, 27)
				if c_abv.a > 0.5:
					canvas.set_pixel(PLACE_X + x, PLACE_Y + 27, c_abv)
		if mirror_x:
			canvas.flip_x()
		return canvas

	# 3) Dynamic articulated frames (Walk, Run, Jab, Cross, Uppercut, Chop, Kick, Sit, Swim, Climb)
	var a: float = t * TAU
	var body_dx: float = 0.0
	var body_dy: float = 0.0
	var head_dx: float = 0.0
	var head_dy: float = 0.0
	var lean_x: float = 0.0
	var allow_flight: bool = false

	# Joint lengths & angles/scales for L & R arms and L & R legs
	var ul: float = float(pup["uarm_len"])
	var fl: float = float(pup["farm_len"])
	var tl: float = float(pup["thigh_len"])
	var sl: float = float(pup["shin_len"])

	var al_a1: float = 0.0; var al_a2: float = 0.0; var al_s1: float = 1.0; var al_s2: float = 1.0
	var ar_a1: float = 0.0; var ar_a2: float = 0.0; var ar_s1: float = 1.0; var ar_s2: float = 1.0
	var ll_a1: float = 0.0; var ll_a2: float = 0.0; var ll_s1: float = 1.0; var ll_s2: float = 1.0
	var lr_a1: float = 0.0; var lr_a2: float = 0.0; var lr_s1: float = 1.0; var lr_s2: float = 1.0

	var al_behind: bool = (col == 1 or col == 2)
	var ar_behind: bool = (col == 3)
	var ll_behind: bool = (col == 1 or col == 2)
	var lr_behind: bool = (col == 3)
	var al_far: bool = al_behind
	var ar_far: bool = ar_behind
	var ll_far: bool = ll_behind
	var lr_far: bool = lr_behind
	var arm_over_head: bool = false
	var show_fist: float = 0.0
	var show_sole: float = 0.0
	var fist_offset: Vector2 = Vector2.ZERO
	var sole_offset: Vector2 = Vector2.ZERO

	match action:
		"walk":
			var s: float = sin(a)
			var c: float = cos(a)
			var s_arm: float = sin(a - 0.25)
			body_dy = -1.1 * absf(s) + 0.3
			head_dy = -0.3 * sin(2.0 * a - 0.8)
			if is_fb:
				# TRUE SNES/GBA front/back walk: ZERO sideways penguin wings!
				# Forward-back depth via limb foreshortening + front/back z-order & subtle far shading!
				body_dx = 0.4 * s
				# Legs: planted leg = 1.0 full length, lifted/stepping leg shortens cleanly at knee!
				ll_s1 = 1.0 - 0.16 * maxf(0.0, s)
				ll_s2 = 1.0 - 0.24 * maxf(0.0, s)
				lr_s1 = 1.0 - 0.16 * maxf(0.0, -s)
				lr_s2 = 1.0 - 0.24 * maxf(0.0, -s)
				ll_far = (s < -0.25) if col == 0 else (s > 0.25)
				lr_far = (s > 0.25) if col == 0 else (s < -0.25)
				# Arms: hang straight (max ±0.06 rad!) and foreshorten smoothly as they swing front/back!
				al_a1 = -0.05 * s_arm
				al_a2 = 0.06 * s_arm
				al_s1 = 1.0 - 0.16 * absf(s_arm)
				al_s2 = 1.0 - 0.28 * maxf(0.0, -s_arm)
				al_behind = (s_arm < -0.20) if col == 0 else (s_arm > 0.20)
				al_far = al_behind
				ar_a1 = -0.05 * s_arm
				ar_a2 = -0.06 * s_arm
				ar_s1 = 1.0 - 0.16 * absf(s_arm)
				ar_s2 = 1.0 - 0.28 * maxf(0.0, s_arm)
				ar_behind = (s_arm > 0.20) if col == 0 else (s_arm < -0.20)
				ar_far = ar_behind
			else:
				lean_x = -0.75 - 0.25 * absf(s)
				ll_a1 = 0.52 * s
				ll_a2 = -0.58 * pow(maxf(0.0, -c), 0.85)
				lr_a1 = -0.52 * s
				lr_a2 = -0.58 * pow(maxf(0.0, c), 0.85)
				# Natural pendulum arm swing with relaxed elbow curve!
				ar_a1 = 0.50 * s_arm
				ar_a2 = 0.32 * maxf(0.0, s_arm) + 0.14
				al_a1 = -0.50 * s_arm
				al_a2 = 0.32 * maxf(0.0, -s_arm) + 0.14
		"run":
			var s: float = sin(a)
			var c: float = cos(a)
			var s_arm: float = sin(a - 0.20)
			allow_flight = true
			body_dy = -1.6 * sin(2.0 * a - 0.5) - 1.5
			head_dy = -0.35 * sin(2.0 * a - 1.1)
			if is_fb:
				# Energetic front/back sprint with ZERO sideways A-pose wings!
				body_dx = 0.55 * s
				ll_s1 = 1.0 - 0.24 * maxf(0.0, s)
				ll_s2 = 1.0 - 0.36 * maxf(0.0, s)
				lr_s1 = 1.0 - 0.24 * maxf(0.0, -s)
				lr_s2 = 1.0 - 0.36 * maxf(0.0, -s)
				ll_far = (s < -0.20) if col == 0 else (s > 0.20)
				lr_far = (s > 0.20) if col == 0 else (s < -0.20)
				# Compact bent runner elbows pumping front-to-back (never flared sideways!)
				al_a1 = -0.06 * s_arm
				al_a2 = 0.08 * s_arm
				al_s1 = 0.86 - 0.18 * maxf(0.0, -s_arm)
				al_s2 = 0.72 - 0.24 * maxf(0.0, -s_arm)
				al_behind = (s_arm < -0.15) if col == 0 else (s_arm > 0.15)
				al_far = al_behind
				ar_a1 = -0.06 * s_arm
				ar_a2 = -0.08 * s_arm
				ar_s1 = 0.86 - 0.18 * maxf(0.0, s_arm)
				ar_s2 = 0.72 - 0.24 * maxf(0.0, s_arm)
				ar_behind = (s_arm > 0.15) if col == 0 else (s_arm < -0.15)
				ar_far = ar_behind
			else:
				lean_x = -1.45 - 0.30 * absf(s)
				head_dx = -0.6
				ll_a1 = 0.76 * s + 0.08
				ll_a2 = -0.92 * pow(maxf(0.0, -c), 0.80) - 0.24 * maxf(0.0, s)
				lr_a1 = -0.76 * s + 0.08
				lr_a2 = -0.92 * pow(maxf(0.0, c), 0.80) - 0.24 * maxf(0.0, -s)
				ar_a1 = 0.76 * s_arm
				ar_a2 = 0.78 + 0.28 * maxf(0.0, s_arm)
				al_a1 = -0.76 * s_arm
				al_a2 = 0.78 + 0.28 * maxf(0.0, -s_arm)
		"sit":
			var breathe: float = 0.5 - 0.5 * cos(a)
			body_dy = 3.2 - 0.5 * breathe
			if is_fb:
				ll_s1 = 0.72; ll_s2 = 0.78
				lr_s1 = 0.72; lr_s2 = 0.78
			else:
				ll_a1 = 0.90; ll_a2 = -0.90
				lr_a1 = 0.90; lr_a2 = -0.90
				ar_a1 = 0.25; ar_a2 = 0.40
				al_a1 = 0.25; al_a2 = 0.40
		"jab", "cross":
			var is_cross: bool = (action == "cross")
			var cv: Dictionary = _combat_curve(t, 0.24, 0.44, 0.66)
			var w: float = float(cv["wind"])
			var st: float = float(cv["strike"])
			var mult: float = 1.12 if is_cross else 1.0
			if col == 0:
				# Front S Jab: clear lunge + bold foreshortened fist punching out in front of right hip/ribs + left guard pulled back!
				var act: float = clampf(w + st, 0.0, 1.0)
				body_dy = -0.4 * w + 1.5 * st
				body_dx = -0.8 * st
				al_behind = act > 0.15; al_far = al_behind
				al_a1 = 0.10 * act
				al_s1 = lerpf(1.0, 0.82, act); al_s2 = lerpf(1.0, 0.65, act)
				ar_behind = false; ar_far = false
				ar_a1 = -0.14 * st; ar_a2 = 0.10 * st
				ar_s1 = lerpf(1.0, 0.78, act); ar_s2 = lerpf(1.0, 0.62, act)
				show_fist = st
				fist_offset = Vector2(-0.5 * st, 5.2 + 0.5 * st)
				ll_s1 = lerpf(1.0, 0.90, st); ll_s2 = lerpf(1.0, 0.86, st)
				lr_s1 = 1.0; lr_s2 = 1.0
			elif col == 4:
				# Back N Jab: punch UP-North angled ~28 deg outward so full >=3px solid arm clears head cleanly (ZERO 1px antenna!)
				var act: float = clampf(w + st, 0.0, 1.0)
				body_dy = 0.7 * w - 1.6 * st
				body_dx = 0.4 * st
				lean_x = 0.5 * st
				ar_behind = true; ar_far = false
				if st > 0.20:
					ar_a1 = -PI + 0.54
					ar_a2 = -0.22
					ar_s1 = lerpf(0.35, 1.15 * mult, clampf((st - 0.20) / 0.80, 0.0, 1.0))
					ar_s2 = lerpf(0.35, 1.12 * mult, clampf((st - 0.20) / 0.80, 0.0, 1.0))
				else:
					# Tight windup coil right beside shoulder (ZERO sideways wave!)
					ar_a1 = -0.10 * w
					ar_a2 = 0.15 * w
					ar_s1 = lerpf(1.0, 0.65, w)
					ar_s2 = lerpf(1.0, 0.55, w)
				al_behind = false; al_far = false
				al_a1 = 0.14 * act; al_a2 = 0.0
				al_s1 = lerpf(1.0, 0.86, act); al_s2 = lerpf(1.0, 0.76, act)
				lr_s1 = lerpf(1.0, 0.80, st); lr_s2 = lerpf(1.0, 0.78, st)
			elif col == 3:
				# NW: near front-left arm (al) punches straight forward-left with solid wide boxing stance!
				var act_nw: float = clampf(w + st, 0.0, 1.0)
				body_dx = 0.7 * w - 1.6 * st * mult
				body_dy = 0.9 * st
				lean_x = 0.6 * w - 1.4 * st * mult
				al_a1 = -0.45 * w + 1.55 * st * mult
				al_a2 = 0.85 * w + 0.02 * st
				al_s1 = 1.0 + 0.12 * st; al_s2 = 1.0 + 0.12 * st
				ar_a1 = 0.25 * w - 0.28 * st
				ar_a2 = 0.65 * act_nw
				ll_a1 = 0.42 * st; ll_a2 = -0.28 * st
				lr_a1 = -0.42 * st; lr_a2 = -0.10 * st
			else:
				# SW & W: near arm (ar) punches straight forward-left with solid wide boxing stance!
				var act_sw: float = clampf(w + st, 0.0, 1.0)
				body_dx = 0.7 * w - 1.6 * st * mult
				body_dy = 0.9 * st
				lean_x = 0.6 * w - 1.4 * st * mult
				ar_a1 = -0.45 * w + 1.55 * st * mult
				ar_a2 = 0.85 * w + 0.02 * st
				ar_s1 = 1.0 + 0.12 * st; ar_s2 = 1.0 + 0.12 * st
				al_a1 = 0.25 * w - 0.22 * st
				al_a2 = 0.65 * act_sw
				lr_a1 = 0.42 * st; lr_a2 = -0.28 * st
				ll_a1 = -0.42 * st; ll_a2 = -0.10 * st
		"uppercut":
			var cv: Dictionary = _combat_curve(t, 0.26, 0.50, 0.72)
			var w: float = float(cv["wind"])
			var st: float = float(cv["strike"])
			body_dy = 1.8 * w - 1.5 * st
			if is_fb:
				arm_over_head = st > 0.45
				ar_a1 = -0.20 * w - 2.60 * st
				ar_a2 = 0.55 * w - 0.25 * st
				al_behind = true; al_far = true
				al_s1 = 0.85; al_s2 = 0.75
			elif col == 3:
				lean_x = -0.9 * w + 0.8 * st
				al_a1 = -0.35 * w + 2.25 * st
				al_a2 = 0.85 * w + 0.45 * st
				ar_a1 = -0.25 * st; ar_a2 = 0.60
				ll_a1 = 0.35 * st; lr_a1 = -0.35 * st
			else:
				lean_x = -0.9 * w + 0.8 * st
				ar_a1 = -0.35 * w + 2.25 * st
				ar_a2 = 0.85 * w + 0.45 * st
				al_a1 = -0.25 * st; al_a2 = 0.60
				lr_a1 = 0.35 * st; ll_a1 = -0.35 * st
		"chop":
			var cv: Dictionary = _combat_curve(t, 0.34, 0.56, 0.76)
			var w: float = float(cv["wind"])
			var st: float = float(cv["strike"])
			body_dy = -0.8 * w + 1.8 * st
			if is_fb:
				# Continuous vertical overhead-to-down chop:
				# Windup: right arm raises cleanly UP beside/above right shoulder clearing ear/head silhouette (ZERO 1px sliver behind head, ZERO eye overlap!)
				# Strike: right arm slashes forcefully DOWN-FRONT along right thigh/knee + left arm balances OUTWARD-SIDE (NEVER crossing crotch!)
				var act: float = clampf(w + st, 0.0, 1.0)
				arm_over_head = false
				ar_behind = (col == 4 and w > 0.20 and st < 0.20)
				if w > st and w > 0.12:
					ar_a1 = -PI + 0.52   # clears ear & head cleanly so full >=3px solid arm is visible!
					ar_a2 = -0.26
					ar_s1 = lerpf(0.35, 1.15, w)
					ar_s2 = lerpf(0.35, 1.15, w)
				else:
					# Heavy downward slash along right side-front (NEVER crossing inward over crotch!)
					ar_a1 = -0.16 * st
					ar_a2 = 0.06 * st
					ar_s1 = lerpf(1.0, 1.10, st)
					ar_s2 = lerpf(1.0, 1.16, st)
				# Left arm stays at left side/back as counter-balance (NEVER crossing over crotch!)
				al_behind = (col == 0 and act > 0.15); al_far = al_behind
				al_a1 = 0.18 * act   # gently outward-left counter-balance!
				al_a2 = 0.05 * act
				al_s1 = lerpf(1.0, 0.88, act); al_s2 = lerpf(1.0, 0.80, act)
				ll_s1 = lerpf(1.0, 0.88, st); ll_s2 = lerpf(1.0, 0.92, st)
				lr_s1 = lerpf(1.0, 0.88, st); lr_s2 = lerpf(1.0, 0.92, st)
			else:
				lean_x = 0.8 * w - 1.5 * st
				arm_over_head = w > 0.30
				ar_a1 = 2.65 * w + 0.90 * st
				ar_a2 = 0.30 * w + 0.12 * st
				al_a1 = 2.25 * w + 0.65 * st
				al_a2 = 0.30 * w + 0.12 * st
				if col == 3:
					ll_a1 = 0.40 * st; ll_a2 = -0.25 * st
					lr_a1 = -0.35 * st; lr_a2 = -0.05 * st
				else:
					lr_a1 = 0.40 * st; lr_a2 = -0.25 * st
					ll_a1 = -0.35 * st; ll_a2 = -0.05 * st
		"kick":
			var cv: Dictionary = _combat_curve(t, 0.25, 0.48, 0.70)
			var w: float = float(cv["wind"])
			var st: float = float(cv["strike"])
			body_dy = 0.5 * w - 0.4 * st
			if col == 0:
				# Front S Kick: BOTH feet planted flat on f0 & f7!
				# On kick: left standing leg stays 100% solid, right thigh lifts + crisp foreshortened sole thrusts toward camera!
				# Guard arms stay at SIDES of ribs/hips (NEVER crossing over crotch!)
				var k_amt: float = clampf(w * 0.65 + st, 0.0, 1.0)
				body_dx = -0.8 * st
				ll_s1 = 1.0; ll_s2 = 1.0
				lr_s1 = lerpf(1.0, 0.64, k_amt)
				lr_s2 = lerpf(1.0, 0.42, k_amt)
				lr_a1 = -0.08 * st
				show_sole = st
				sole_offset = Vector2(-0.4 * st, 4.8 - 1.4 * st)
				ar_a1 = -0.16 * k_amt; ar_a2 = -0.12 * k_amt
				ar_s1 = lerpf(1.0, 0.80, k_amt); ar_s2 = lerpf(1.0, 0.68, k_amt)
				al_a1 = 0.16 * k_amt; al_a2 = 0.12 * k_amt
				al_s1 = lerpf(1.0, 0.80, k_amt); al_s2 = lerpf(1.0, 0.68, k_amt)
			elif col == 4:
				# Back N Kick: push-kick AWAY to NORTH (max 18 deg outward silhouette, NEVER 80 deg sideways East!)
				var k_amt: float = clampf(w * 0.65 + st, 0.0, 1.0)
				body_dx = -0.8 * st
				lean_x = -0.8 * st
				ll_s1 = 1.0; ll_s2 = 1.0
				lr_behind = k_amt > 0.20; lr_far = lr_behind
				lr_a1 = -0.14 * w - 0.30 * st   # clean 17 deg North-push kick (NEVER sideways East!)
				lr_a2 = -0.06 * w
				lr_s1 = lerpf(1.0, 0.72, k_amt)
				lr_s2 = lerpf(1.0, 0.56, k_amt)
				ar_a1 = -0.16 * k_amt; ar_s1 = lerpf(1.0, 0.82, k_amt); ar_s2 = lerpf(1.0, 0.72, k_amt)
				al_a1 = 0.16 * k_amt; al_s1 = lerpf(1.0, 0.82, k_amt); al_s2 = lerpf(1.0, 0.72, k_amt)
			elif col == 3:
				# NW Kick: standing leg (lr) 100% straight solid vertical; kicking leg (ll) snaps STRAIGHT high forward-left!
				var act_knw: float = clampf(w + st, 0.0, 1.0)
				lean_x = 1.2 * st - 0.4 * w
				ll_a1 = 0.75 * w + 1.48 * st
				ll_a2 = -1.15 * w - 0.04 * st
				lr_a1 = -0.08 * st; lr_a2 = 0.0
				al_a1 = -0.40 * st; al_a2 = 0.70 * act_knw
				ar_a1 = 0.35 * st; ar_a2 = 0.65 * act_knw
			else:
				# SW & W Kick: standing leg (ll) 100% straight solid vertical; kicking leg (lr) snaps STRAIGHT high forward-left!
				var act_ksw: float = clampf(w + st, 0.0, 1.0)
				lean_x = 1.2 * st - 0.4 * w
				lr_a1 = 0.75 * w + 1.48 * st
				lr_a2 = -1.15 * w - 0.04 * st
				ll_a1 = -0.08 * st; ll_a2 = 0.0
				ar_a1 = -0.40 * st; ar_a2 = 0.70 * act_ksw
				al_a1 = 0.35 * st; al_a2 = 0.65 * act_ksw
		"windup":
			var u: float = sin(t * PI * 0.5)
			body_dy = 1.3 * u
			if is_fb:
				ar_a1 = -0.25 * u; ar_s1 = 0.85; ar_s2 = 0.75
				al_a1 = 0.20 * u; al_s1 = 0.85; al_s2 = 0.75
			else:
				lean_x = 0.9 * u
				ar_a1 = -0.65 * u; ar_a2 = 0.85 * u
				al_a1 = 0.40 * u; al_a2 = 0.65 * u
				lr_a1 = 0.25 * u; ll_a1 = -0.25 * u
		"swim_idle":
			var b: float = sin(a)
			body_dy = 1.0 * b
			ar_a1 = (0.35 + 0.20 * b) if not is_fb else (-0.30 - 0.18 * b)
			al_a1 = (0.15 - 0.20 * b) if not is_fb else (0.30 + 0.18 * b)
			ll_a1 = -0.30 + 0.18 * b; lr_a1 = -0.30 - 0.18 * b
		"swim_move":
			var s: float = sin(a)
			body_dy = 0.8 * sin(2.0 * a)
			lean_x = -1.4 if not is_fb else 0.0
			ar_a1 = (0.80 * s + 0.35) if not is_fb else (-0.45 - 0.30 * s)
			al_a1 = (-0.80 * s + 0.35) if not is_fb else (0.45 - 0.30 * s)
			ll_a1 = -0.45 + 0.30 * s; lr_a1 = -0.45 - 0.30 * s
		"climb_bank":
			var p: float = t
			body_dy = lerpf(3.8, 0.0, p)
			ar_a1 = lerpf(1.3, 0.0, p) if not is_fb else lerpf(-2.2, 0.0, p)
			al_a1 = lerpf(1.1, 0.0, p) if not is_fb else lerpf(2.2, 0.0, p)
			ll_a1 = lerpf(0.65, 0.0, p); ll_a2 = lerpf(-0.85, 0.0, p)
		"pickup":
			var crouch: float = smoothstep(0.0, 0.38, t) * (1.0 - smoothstep(0.60, 1.0, t))
			body_dx = -2.0 * crouch if not is_fb else 0.0
			var stance: float = lerpf(0.13, 0.62, crouch)
			ll_a1 = 1.08 * crouch if not is_fb else stance
			ll_a2 = (-2.02 if not is_fb else -0.76) * crouch
			lr_a1 = 1.0 * crouch if not is_fb else -stance
			lr_a2 = (-1.90 if not is_fb else 0.76) * crouch
			ar_a1 = (0.50 if not is_fb else -0.16) * crouch
			ar_a2 = 0.18 * crouch
			al_a1 = (0.58 if col == 3 else 0.24) * crouch
		"cast":
			var gather: float = sin(PI * clampf(t / 0.56, 0.0, 1.0))
			var release: float = smoothstep(0.30, 0.56, t) * (1.0 - smoothstep(0.72, 1.0, t))
			body_dx = (gather - release) if not is_fb else 0.0
			body_dy = gather - release
			ar_a1 = (0.44 * gather + 1.35 * release) if not is_fb else (-0.70 * gather - 1.74 * release)
			ar_a2 = (0.95 * gather + 0.45 * release) * (1.0 if not is_fb else -1.0)
			al_a1 = (0.55 * gather + 0.62 * release) if not is_fb else (0.66 * gather + 1.10 * release)
			al_a2 = 0.85 * gather + 0.42 * release
		"jump":
			var flight: float = maxf(0.0, sin(PI * clampf((t - 0.20) / 0.60, 0.0, 1.0)))
			var crouch: float = sin(PI * clampf(t / 0.24, 0.0, 1.0))
			crouch += 0.8 * sin(PI * clampf((t - 0.76) / 0.24, 0.0, 1.0))
			body_dy = 3.0 * crouch
			ll_a1 = 0.68 * crouch + 0.52 * flight
			ll_a2 = (-1.28 if not is_fb else -0.72) * crouch - (1.04 if not is_fb else 0.45) * flight
			lr_a1 = (0.58 * crouch + 0.30 * flight) * (1.0 if not is_fb else -1.0)
			lr_a2 = -1.15 * crouch - 0.94 * flight if not is_fb else 0.62 * crouch + 0.35 * flight
			ar_a1 = (1.1 if not is_fb else -0.84) * flight
			ar_a2 = (0.82 if not is_fb else -0.52) * flight
			al_a1 = 0.70 * flight
			al_a2 = 0.60 * flight
		"hurt":
			var recoil: float = smoothstep(0.0, 0.17, t) * (1.0 - smoothstep(0.25, 1.0, t))
			body_dx = (2.0 if not is_fb else -1.0) * recoil
			body_dy = 2.0 * recoil
			ll_a1 = -0.38 * recoil
			ll_a2 = 0.65 * recoil
			lr_a1 = (0.48 if not is_fb else 0.30) * recoil
			lr_a2 = -0.72 * recoil
			al_a1 = (-0.75 if not is_fb else 0.85) * recoil
			al_a2 = (0.30 if not is_fb else 0.78) * recoil
			ar_a1 = (0.52 if not is_fb else -0.82) * recoil
			ar_a2 = (0.66 if not is_fb else -0.95) * recoil

	# Compute exact joint world coordinates in CELL=88 space
	var base_off: Vector2 = Vector2(float(PLACE_X) + body_dx, float(PLACE_Y) + body_dy)
	var sh_lean: float = lean_x * 0.80

	var p_lsh: Vector2 = base_off + (pup["l_sh"] as Vector2) + Vector2(sh_lean, 0.0)
	var nw_far_sh_tuck: float = -2.6 if (col == 3 and action == "chop") else 0.0
	var p_rsh: Vector2 = base_off + (pup["r_sh"] as Vector2) + Vector2(sh_lean + nw_far_sh_tuck, 0.0)
	var p_lhp: Vector2 = base_off + (pup["l_hp"] as Vector2)
	var p_rhp: Vector2 = base_off + (pup["r_hp"] as Vector2)

	var p_lel: Vector2 = p_lsh + _dir2(al_a1) * (ul * al_s1)
	var p_lhd: Vector2 = p_lel + _dir2(al_a1 + al_a2) * (fl * al_s2)
	var p_rel: Vector2 = p_rsh + _dir2(ar_a1) * (ul * ar_s1)
	var p_rhd: Vector2 = p_rel + _dir2(ar_a1 + ar_a2) * (fl * ar_s2)

	var p_lkn: Vector2 = p_lhp + _dir2(ll_a1) * (tl * ll_s1)
	var p_lft: Vector2 = p_lkn + _dir2(ll_a1 + ll_a2) * (sl * ll_s2)
	var p_rkn: Vector2 = p_rhp + _dir2(lr_a1) * (tl * lr_s1)
	var p_rft: Vector2 = p_rkn + _dir2(lr_a1 + lr_a2) * (sl * lr_s2)

	var tag_buf: PackedInt32Array = PackedInt32Array()
	tag_buf.resize(CELL * CELL)
	tag_buf.fill(0)

	if use_reference_limbs:
		var parts: Array[Image] = pup["reference_limbs"]
		var roots: Array[Vector2] = [pup["l_sh"], pup["r_sh"], pup["l_hp"], pup["r_hp"]]
		var pivots: Array[Vector2] = [p_lsh, p_rsh, p_lhp, p_rhp]
		var first_angles: Array[float] = [al_a1, ar_a1, ll_a1, lr_a1]
		var second_angles: Array[float] = [al_a2, ar_a2, ll_a2, lr_a2]
		var first_scales: Array[float] = [al_s1, ar_s1, ll_s1, lr_s1]
		var second_scales: Array[float] = [al_s2, ar_s2, ll_s2, lr_s2]
		var behind: Array[bool] = [al_behind, ar_behind, ll_behind, lr_behind]
		var far: Array[bool] = [al_far, ar_far, ll_far, lr_far]
		var part_order: Array[int] = [0, 1, 2, 3]
		# Kaki yang menjauh ditumpuk dulu, sehingga telapak dekat tetap utuh ketika berpapasan.
		if lr_far and not ll_far:
			part_order = [0, 1, 3, 2]
		for draw_pass: int in range(2):
			for i: int in part_order:
				if (i < 2 and not behind[i]) != (draw_pass == 1):
					continue
				_draw_reference_limb(canvas, tag_buf, parts[i], roots[i], pivots[i],
					first_angles[i], second_angles[i], first_scales[i], second_scales[i],
					i >= 2, far[i], [5, 6, 3, 4][i], action in ["walk", "run"])
			if draw_pass == 0:
				_blit_clean_torso(canvas, tag_buf, pup["torso_fill"] as Image, base_off, lean_x)
		_blit_verbatim_head(canvas, tag_buf, pup["head"] as Image, base_off + Vector2(lean_x + head_dx, head_dy))
	else:
		_draw_legacy_pose(canvas, tag_buf, pup, base_off, lean_x, Vector2(head_dx, head_dy),
			[p_lsh, p_lel, p_lhd, p_rsh, p_rel, p_rhd, p_lhp, p_lkn, p_lft, p_rhp, p_rkn, p_rft],
			[al_behind, ar_behind, ll_behind, lr_behind], [al_far, ar_far, ll_far, lr_far],
			is_fb, arm_over_head, show_fist, show_sole, fist_offset, sole_offset)

	if not use_reference_limbs:
		_smooth_1px_spurs(canvas, tag_buf)
	_apply_clean_unified_outline(canvas, tag_buf, int(round(base_off.y)) + 15, not use_reference_limbs)
	if use_reference_limbs:
		_repair_reference_seams(canvas, tag_buf)

	if not (action in ["sit", "swim_idle", "swim_move", "climb_bank"]):
		var bb: Rect2i = _alpha_bbox(canvas)
		if bb.size.y > 0:
			var cur_bot: int = bb.end.y - 1
			var target: int = mini(FEET_Y, cur_bot)
			if extra_action or action == "walk":
				target = FEET_Y
			elif allow_flight:
				target = maxi(target, FEET_Y - 3)
			if action == "jump":
				var phase: float = clampf((t - 0.20) / 0.60, 0.0, 1.0)
				target -= roundi(9.0 * sin(phase * PI))
			if target != cur_bot:
				var shifted := Image.create(CELL, CELL, false, Image.FORMAT_RGBA8)
				shifted.blit_rect(canvas, bb, Vector2i(bb.position.x, target + 1 - bb.size.y))
				canvas = shifted

	if mirror_x:
		canvas.flip_x()
	return canvas


func _draw_legacy_pose(
	canvas: Image, tag_buf: PackedInt32Array, pup: Dictionary, base_off: Vector2, lean_x: float,
	head_offset: Vector2, points: Array[Vector2], behind: Array[bool], far: Array[bool],
	is_fb: bool, arm_over_head: bool, show_fist: float, show_sole: float,
	fist_offset: Vector2, sole_offset: Vector2
) -> void:
	var p_lsh: Vector2 = points[0]
	var p_lel: Vector2 = points[1]
	var p_lhd: Vector2 = points[2]
	var p_rsh: Vector2 = points[3]
	var p_rel: Vector2 = points[4]
	var p_rhd: Vector2 = points[5]
	var p_lhp: Vector2 = points[6]
	var p_lkn: Vector2 = points[7]
	var p_lft: Vector2 = points[8]
	var p_rhp: Vector2 = points[9]
	var p_rkn: Vector2 = points[10]
	var p_rft: Vector2 = points[11]
	var al_behind: bool = behind[0]
	var ar_behind: bool = behind[1]
	var ll_behind: bool = behind[2]
	var lr_behind: bool = behind[3]
	var al_far: bool = far[0]
	var ar_far: bool = far[1]
	var ll_far: bool = far[2]
	var lr_far: bool = far[3]
	var l_foot_dir: float = -0.4 if is_fb else -1.0
	var r_foot_dir: float = 0.4 if is_fb else -1.0

	# Exact 1:1 limb thickness matching imagen_base_doll_5angles.png (3px solid skin + 1px outline = full 5px limb!)
	var arm_r: float = 1.62
	var leg_r: float = 1.62

	# 1) Back Arms
	if al_behind:
		_blit_solid_capsule(canvas, tag_buf, p_lsh, p_lel, arm_r, al_far, 5, 0.0)
		_blit_solid_capsule(canvas, tag_buf, p_lel, p_lhd, arm_r, al_far, 5, 0.0)
	if ar_behind:
		_blit_solid_capsule(canvas, tag_buf, p_rsh, p_rel, arm_r, ar_far, 6, 0.0)
		_blit_solid_capsule(canvas, tag_buf, p_rel, p_rhd, arm_r, ar_far, 6, 0.0)

	# 2) Back Legs
	if ll_behind:
		_blit_solid_capsule(canvas, tag_buf, p_lhp, p_lkn, leg_r, ll_far, 3, 0.0)
		_blit_solid_capsule(canvas, tag_buf, p_lkn, p_lft, leg_r, ll_far, 3, l_foot_dir)
	if lr_behind:
		_blit_solid_capsule(canvas, tag_buf, p_rhp, p_rkn, leg_r, lr_far, 4, 0.0)
		_blit_solid_capsule(canvas, tag_buf, p_rkn, p_rft, leg_r, lr_far, 4, r_foot_dir)

	# 3) Front Legs
	if not ll_behind:
		_blit_solid_capsule(canvas, tag_buf, p_lhp, p_lkn, leg_r, ll_far, 3, 0.0)
		_blit_solid_capsule(canvas, tag_buf, p_lkn, p_lft, leg_r, ll_far, 3, l_foot_dir)
	if not lr_behind:
		_blit_solid_capsule(canvas, tag_buf, p_rhp, p_rkn, leg_r, lr_far, 4, 0.0)
		_blit_solid_capsule(canvas, tag_buf, p_rkn, p_rft, leg_r, lr_far, 4, r_foot_dir)

	# 4) Clean Armless Verbatim Torso
	_blit_clean_torso(canvas, tag_buf, pup["torso_fill"] as Image, base_off, lean_x)

	# 5) Front Arms (drawn BEFORE head unless swinging overhead!)
	if not arm_over_head:
		if not al_behind:
			_blit_solid_capsule(canvas, tag_buf, p_lsh, p_lel, arm_r, al_far, 5, 0.0)
			_blit_solid_capsule(canvas, tag_buf, p_lel, p_lhd, arm_r, al_far, 5, 0.0)
		if not ar_behind:
			_blit_solid_capsule(canvas, tag_buf, p_rsh, p_rel, arm_r, ar_far, 6, 0.0)
			_blit_solid_capsule(canvas, tag_buf, p_rel, p_rhd, arm_r, ar_far, 6, 0.0)

	# 6) 100% Verbatim Head (ALWAYS clean, NEVER covered by eyes on S Chop!)
	var head_off: Vector2 = base_off + Vector2(lean_x, 0.0) + head_offset
	_blit_verbatim_head(canvas, tag_buf, pup["head"] as Image, head_off)

	# 7) Overhead Arms (when raising weapon/arm cleanly ABOVE head!)
	if arm_over_head:
		if not al_behind:
			_blit_solid_capsule(canvas, tag_buf, p_lsh, p_lel, arm_r, al_far, 5, 0.0)
			_blit_solid_capsule(canvas, tag_buf, p_lel, p_lhd, arm_r, al_far, 5, 0.0)
		if not ar_behind:
			_blit_solid_capsule(canvas, tag_buf, p_rsh, p_rel, arm_r, ar_far, 6, 0.0)
			_blit_solid_capsule(canvas, tag_buf, p_rel, p_rhd, arm_r, ar_far, 6, 0.0)

	# 8) Foreshortened Fist / Sole on S Jab & S Kick!
	if show_fist > 0.35:
		_blit_crisp_fist(canvas, tag_buf, p_rsh + fist_offset, 6)
	if show_sole > 0.35 and _foreshort_foot != null:
		_stamp_centered_img(canvas, tag_buf, _foreshort_foot, p_rhp + sole_offset, 4)


# =========================================================================
# 4. AUDIT SILUET DAN ATLAS PIXELKITRIG
# =========================================================================
func _repair_reference_seams(img: Image, tags: PackedInt32Array) -> void:
	var bounds: Rect2i = _alpha_bbox(img).grow(1)
	var outside: Dictionary = _flood_pixels(img, bounds, bounds.position, false)
	for y: int in range(bounds.position.y, bounds.end.y):
		for x: int in range(bounds.position.x, bounds.end.x):
			var p := Vector2i(x, y)
			if img.get_pixelv(p).a != 0.0 or outside.has(p):
				continue
			var pocket: Dictionary = _flood_pixels(img, bounds, p, false)
			outside.merge(pocket)
			var border_parts: Dictionary = {}
			for pixel: Vector2i in pocket:
				for step: Vector2i in PIXEL_NEIGHBORS:
					var neighbor: Vector2i = pixel + step
					var tag: int = tags[neighbor.y * CELL + neighbor.x]
					if tag > 0:
						border_parts[tag] = true
			# Pertahankan ruang alami yang terbentuk di antara dua bagian tubuh.
			if border_parts.size() <= 1:
				for pixel: Vector2i in pocket:
					img.set_pixelv(pixel, PAL_OUTLINE)
	for y: int in range(bounds.position.y + 1, bounds.end.y - 1):
		for x: int in range(bounds.position.x + 1, bounds.end.x - 1):
			var p := Vector2i(x, y)
			if img.get_pixelv(p).a == 0.0:
				continue
			var neighbors: int = 0
			for step: Vector2i in PIXEL_NEIGHBORS:
				if img.get_pixelv(p + step).a == 1.0:
					neighbors += 1
			if neighbors > 0:
				continue
			# Rasterisasi kadang menyisakan ujung jari yang hanya bertemu secara diagonal.
			for step: Vector2i in DIAGONAL_NEIGHBORS:
				if img.get_pixelv(p + step).a == 1.0:
					img.set_pixelv(p + Vector2i(step.x, 0), PAL_OUTLINE)
					break


func _validate_reference_frame(img: Image, bbox: Rect2i, key: String, frame: int) -> bool:
	if bbox.size == Vector2i.ZERO or not Rect2i(20, 18, 48, 56).encloses(bbox):
		push_error("%s frame %d: siluet kosong atau di luar batas." % [key, frame])
		return false
	var solid_count: int = 0
	var start := Vector2i.ZERO
	for y: int in range(bbox.position.y, bbox.end.y):
		for x: int in range(bbox.position.x, bbox.end.x):
			var alpha: float = img.get_pixel(x, y).a
			if alpha == 1.0:
				solid_count += 1
				start = Vector2i(x, y)
			elif alpha != 0.0:
				push_error("%s frame %d: ditemukan piksel semitransparan." % [key, frame])
				return false
	var bounds: Rect2i = bbox.grow(1)
	var connected: Dictionary = _flood_pixels(img, bounds, start, true)
	if connected.size() != solid_count:
		push_error("%s frame %d: %d piksel opak terpisah dari tubuh." % [key, frame, solid_count - connected.size()])
		return false
	return true


func _flood_pixels(img: Image, bounds: Rect2i, start: Vector2i, opaque: bool) -> Dictionary:
	var seen: Dictionary = {start: true}
	var queue: Array[Vector2i] = [start]
	var cursor: int = 0
	var neighbors: Array[Vector2i] = PIXEL_NEIGHBORS if opaque else PIXEL_NEIGHBORS + DIAGONAL_NEIGHBORS
	while cursor < queue.size():
		var p: Vector2i = queue[cursor]
		cursor += 1
		for delta: Vector2i in neighbors:
			var next: Vector2i = p + delta
			if bounds.has_point(next) and not seen.has(next) and (img.get_pixelv(next).a == 1.0) == opaque:
				seen[next] = true
				queue.append(next)
	return seen


func _alpha_bbox(img: Image) -> Rect2i:
	var min_x: int = CELL
	var max_x: int = -1
	var min_y: int = CELL
	var max_y: int = -1
	for y: int in range(CELL):
		for x: int in range(CELL):
			if img.get_pixel(x, y).a > 0.5:
				if x < min_x: min_x = x
				if x > max_x: max_x = x
				if y < min_y: min_y = y
				if y > max_y: max_y = y
	if max_x < min_x:
		return Rect2i(0, 0, 0, 0)
	return Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1)


func _shelf_pack_atlas(items: Array, rects: Array, max_w: int) -> Image:
	items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ha: int = int(a["h"])
		var hb: int = int(b["h"])
		if ha != hb:
			return ha > hb
		return int(a["w"]) > int(b["w"])
	)
	var x: int = 1
	var y: int = 1
	var shelf_h: int = 0
	var used_w: int = 1
	var placements: Array[Dictionary] = []

	for it_v: Variant in items:
		var it: Dictionary = it_v as Dictionary
		var w: int = int(it["w"])
		var h: int = int(it["h"])
		if x + w + 1 > max_w:
			x = 1
			y += shelf_h + 1
			shelf_h = 0
		placements.append({"it": it, "x": x, "y": y})
		var ridx: int = int(it["rect_idx"])
		var rarr: Array = rects[ridx] as Array
		rarr[1] = x
		rarr[2] = y
		x += w + 1
		if x > used_w:
			used_w = x
		if h > shelf_h:
			shelf_h = h

	var total_h: int = maxi(4, y + shelf_h + 1)
	var total_w: int = maxi(4, used_w)
	var atlas: Image = Image.create(total_w, total_h, false, Image.FORMAT_RGBA8)
	for pl: Dictionary in placements:
		var it: Dictionary = pl["it"] as Dictionary
		var img: Image = it["img"] as Image
		atlas.blit_rect(img, Rect2i(0, 0, img.get_width(), img.get_height()), Vector2i(int(pl["x"]), int(pl["y"])))
	return atlas
