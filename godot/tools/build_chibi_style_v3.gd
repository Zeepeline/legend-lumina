@tool
extends SceneTree
## Chibi 16-bit Handcraft Style Baker (V3 — 1:1 Referensi Pemilik)
## 100% Static-Typed GDScript (0 file Python).
## Proporsi chibi-padat 1:1 referensi (kanvas 32x32, tinggi 22-28 px, rasio kepala:badan ~ 1:1):
## - Mata 1x2 piksel berwarna (tanpa sklera putih & tanpa kelopak hitam tebal)
## - Soft Colored Outline (Sel-Out) per-material — nol #000000, nol outline cokelat kaku!
## - 3-tone clean color blocks (HI / MID / SH) + 1 lengkung highlight rambut bersih
## - 5 sudut asli (S, SW, W, NW, N) + cermin E + animasi Walk 8 arah!

const OUT_DIR: String = "res://assets/rig_chibi_v3/"
const OUT_SHOWCASE_PNG: String = "/Users/herlambang/Documents/legend-lumina/docs/previews/chibi_v3_clean_unlit_showcase.png"
const OUT_WALK_GIF_DIR: String = "/tmp/chibi_v3_clean_unlit_gif"

const CELL_W: int = 32
const CELL_H: int = 32
const SS: int = 3
const CAM_PITCH: float = deg_to_rad(30.0)
const CAM_SC: float = 0.94
const CAM_FOOT_Y: float = 29.0

# Buffer mesh 3D untuk 1 karakter
var _v: Array[Vector3] = []
var _b0: PackedInt32Array = PackedInt32Array()
var _w0: PackedFloat32Array = PackedFloat32Array()
var _b1: PackedInt32Array = PackedInt32Array()
var _w1: PackedFloat32Array = PackedFloat32Array()
var _fi: PackedInt32Array = PackedInt32Array()
var _fmat: PackedInt32Array = PackedInt32Array() # 0=skin, 1=hair, 2=top, 3=trim/armor, 4=bottom, 5=boots
var _fpart: PackedInt32Array = PackedInt32Array() # 0=torso, 1=head, 2=armL, 3=armR, 4=legL, 5=legR, 6=hair
var _piv: Array[Vector3] = []

func _init() -> void:
	print_rich("[b]build_chibi_style_v3:[/b] Membangun 6 karakter Chibi 16-bit 1:1 referensi pemilik...")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))

	var roster: Array[Dictionary] = _get_roster()
	var angles5: Array[float] = [0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI]
	var sc: int = 5
	var out_im: Image = Image.create(CELL_W * 5 * sc, CELL_H * roster.size() * sc, false, Image.FORMAT_RGBA8)
	# Latar rumput hijau persis referensi pemilik (#5E882A) agar kontras soft sel-out langsung teruji!
	out_im.fill(Color("#5E882A"))

	for ri: int in range(roster.size()):
		var cfg: Dictionary = roster[ri]
		_build_character_mesh(cfg)
		# Simpan sheet idle+walk untuk karakter
		var sheet_walk: Image = Image.create(CELL_W * 6, CELL_H * 8, false, Image.FORMAT_RGBA8)
		for ai: int in range(5):
			var idle_im: Image = _render_frame(angles5[ai], 0.0, "idle", cfg)
			if (ai == 0 or ai == 4) and not bool(cfg.get("asym_hair", false)):
				_enforce_lr_sym(idle_im)
			var up: Image = idle_im.duplicate()
			up.resize(CELL_W * sc, CELL_H * sc, Image.INTERPOLATE_NEAREST)
			out_im.blend_rect(up, Rect2i(0, 0, CELL_W * sc, CELL_H * sc), Vector2i(ai * CELL_W * sc, ri * CELL_H * sc))
			for fi: int in range(6):
				var ph: float = (float(fi) / 6.0) * TAU
				var wim: Image = _render_frame(angles5[ai], ph, "walk", cfg)
				sheet_walk.blit_rect(wim, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, ai * CELL_H))
		for pr: Vector2i in [Vector2i(3, 5), Vector2i(2, 6), Vector2i(1, 7)]:
			for fi: int in range(6):
				var c: Image = sheet_walk.get_region(Rect2i(fi * CELL_W, pr.x * CELL_H, CELL_W, CELL_H))
				c.flip_x()
				sheet_walk.blit_rect(c, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, pr.y * CELL_H))
		sheet_walk.save_png(ProjectSettings.globalize_path(OUT_DIR + "chibi_%s_walk_8dir.png" % str(cfg["id"])))
		print_rich("  - Baked Chibi V3: [b]%s[/b]" % str(cfg["id"]))

	out_im.save_png(OUT_SHOWCASE_PNG)
	print_rich("  - Saved Showcase -> [b]%s[/b]" % OUT_SHOWCASE_PNG)

	# Ekspor 6 frame GIF Walk 6 karakter berdampingan di atas rumput hijau!
	DirAccess.make_dir_recursive_absolute(OUT_WALK_GIF_DIR)
	for fi: int in range(6):
		var fr: Image = Image.create(CELL_W * 6, CELL_H, false, Image.FORMAT_RGBA8)
		fr.fill(Color("#5E882A"))
		for ri: int in range(roster.size()):
			var wsheet: Image = Image.load_from_file(ProjectSettings.globalize_path(OUT_DIR + "chibi_%s_walk_8dir.png" % str(roster[ri]["id"])))
			if wsheet != null:
				var dir_show: int = 0 if (ri % 2 == 0) else 1
				var cell: Image = wsheet.get_region(Rect2i(fi * CELL_W, dir_show * CELL_H, CELL_W, CELL_H))
				fr.blend_rect(cell, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(ri * CELL_W, 0))
		fr.resize(CELL_W * 6 * 5, CELL_H * 5, Image.INTERPOLATE_NEAREST)
		fr.save_png("%s/chibi_walk_%02d.png" % [OUT_WALK_GIF_DIR, fi + 1])

	print_rich("[b]SELESAI build_chibi_style_v3[/b]")
	quit(0)


func _get_roster() -> Array[Dictionary]:
	# 6 karakter langsung terinspirasi 1:1 dari referensi pemilik!
	return [
		{ # 0: Ksatria Rambut Merah (Baris 1 #3)
			"id": "red_knight", "scale_y": 1.04, "hair": "spiky_red", "asym_hair": true, "outfit": "armor_red", "eye_col": Color("#8A2438"),
			"skin":  [Color("#FFDCC2"), Color("#F2B892"), Color("#C98262"), Color("#865248")],
			"hair_p":[Color("#E84A4A"), Color("#BD2B38"), Color("#8A1C32"), Color("#622036")],
			"top_p": [Color("#D6383E"), Color("#AA2432"), Color("#78182C"), Color("#541C30")],
			"trim_p":[Color("#DCE4F0"), Color("#A8B4C8"), Color("#74809A"), Color("#505670")],
			"bot_p": [Color("#A8B4C8"), Color("#7A869E"), Color("#566078"), Color("#424660")],
			"boot_p":[Color("#926C60"), Color("#6E4E48"), Color("#4E3638"), Color("#3E2C34")],
		},
		{ # 1: Gadis Rambut Biru Menyamping (Baris 1 #4)
			"id": "blue_side", "scale_y": 0.98, "hair": "side_sweep", "asym_hair": true, "outfit": "tunic_gold", "eye_col": Color("#2478A8"),
			"skin":  [Color("#FFE2C6"), Color("#F5BE94"), Color("#CC8864"), Color("#865448")],
			"hair_p":[Color("#5CC6F2"), Color("#3096D4"), Color("#2266A8"), Color("#264678")],
			"top_p": [Color("#42B8A6"), Color("#28908A"), Color("#1E646C"), Color("#224858")],
			"trim_p":[Color("#F6E076"), Color("#D2B048"), Color("#9C7A32"), Color("#6A5230")],
			"bot_p": [Color("#3096D4"), Color("#226CA4"), Color("#1A4A7A"), Color("#1E385C")],
			"boot_p":[Color("#42B8A6"), Color("#268884"), Color("#1C5C64"), Color("#204250")],
		},
		{ # 2: Anak Kuncir Dua / Twin Buns (Baris 1 #5)
			"id": "twin_buns", "scale_y": 0.84, "hair": "twin_buns", "asym_hair": false, "outfit": "overalls", "eye_col": Color("#3A2424"),
			"skin":  [Color("#E4A876"), Color("#C68252"), Color("#9A5A3A"), Color("#6E3E34")],
			"hair_p":[Color("#7E5A5E"), Color("#5E3E48"), Color("#422A36"), Color("#34202E")],
			"top_p": [Color("#D6BE4E"), Color("#B49434"), Color("#866A28"), Color("#604C28")],
			"trim_p":[Color("#E6D268"), Color("#C0A23E"), Color("#90742C"), Color("#685228")],
			"bot_p": [Color("#B49434"), Color("#8E6E28"), Color("#6A5022"), Color("#4E3C22")],
			"boot_p":[Color("#C68252"), Color("#9E5E3C"), Color("#784432"), Color("#5A342C")],
		},
		{ # 3: Petualang Syal (Baris 1 #6)
			"id": "scarf_traveler", "scale_y": 0.96, "hair": "fluffy_bob", "asym_hair": false, "outfit": "scarf_tunic", "eye_col": Color("#2E8A64"),
			"skin":  [Color("#FFE8D8"), Color("#F8C8B4"), Color("#D29688"), Color("#8E6260")],
			"hair_p":[Color("#C8C2A8"), Color("#A09A82"), Color("#7A7462"), Color("#58524A")],
			"top_p": [Color("#42A872"), Color("#2A8458"), Color("#1E5E44"), Color("#20463A")],
			"trim_p":[Color("#DCE058"), Color("#B4B638"), Color("#84862C"), Color("#5C5E28")],
			"bot_p": [Color("#2A8458"), Color("#1E6446"), Color("#184836"), Color("#1A382E")],
			"boot_p":[Color("#7A645C"), Color("#5A4846"), Color("#423436"), Color("#34282C")],
		},
		{ # 4: Ksatria Helm & Zirah Penuh (Baris 2 #5)
			"id": "full_knight", "scale_y": 1.06, "hair": "knight_helm", "asym_hair": false, "outfit": "full_plate", "eye_col": Color("#384C98"),
			"skin":  [Color("#F0B88C"), Color("#D49066"), Color("#A66648"), Color("#72463A")],
			"hair_p":[Color("#DCE4F2"), Color("#ABB6CC"), Color("#7A84A2"), Color("#525874")],
			"top_p": [Color("#DCE4F2"), Color("#ABB6CC"), Color("#7A84A2"), Color("#525874")],
			"trim_p":[Color("#8898D8"), Color("#5E6CB4"), Color("#424A86"), Color("#343866")],
			"bot_p": [Color("#ABB6CC"), Color("#7E88A6"), Color("#5A6280"), Color("#444864")],
			"boot_p":[Color("#ABB6CC"), Color("#7E88A6"), Color("#5A6280"), Color("#444864")],
		},
		{ # 5: Gadis Pirang Bando Hijau (Baris 3 #4)
			"id": "blonde_maid", "scale_y": 0.94, "hair": "blonde_band", "asym_hair": false, "outfit": "dress_apron", "eye_col": Color("#2E9668"),
			"skin":  [Color("#FFECE0"), Color("#F8CEBC"), Color("#D49A8E"), Color("#906462")],
			"hair_p":[Color("#F6CE72"), Color("#DC9E4C"), Color("#B07036"), Color("#7A4C30")],
			"top_p": [Color("#42B862"), Color("#28924C"), Color("#1E683E"), Color("#1E4C34")],
			"trim_p":[Color("#F6FAF8"), Color("#C8DCD8"), Color("#94B2B0"), Color("#627A7C")],
			"bot_p": [Color("#42B862"), Color("#28924C"), Color("#1E683E"), Color("#1E4C34")],
			"boot_p":[Color("#42B862"), Color("#268848"), Color("#1C5C38"), Color("#1C422E")],
		},
	]


func _clear() -> void:
	_v.clear(); _b0.clear(); _w0.clear(); _b1.clear(); _w1.clear()
	_fi.clear(); _fmat.clear(); _fpart.clear()


func _av(p: Vector3, b0: int, w0: float, b1: int, w1: float) -> int:
	var idx: int = _v.size()
	_v.append(p); _b0.append(b0); _w0.append(w0); _b1.append(b1); _w1.append(w1)
	return idx


func _aq(i0: int, i1: int, i2: int, i3: int, mat: int, part: int) -> void:
	_fi.append(i0); _fi.append(i1); _fi.append(i2); _fi.append(i3)
	_fmat.append(mat); _fpart.append(part)


func _add_sphere(c: Vector3, r: Vector3, b0: int, w0: float, b1: int, w1: float, mat: int, part: int, segs: int = 16, nv: int = 10) -> void:
	var grid: Array = []
	for ri: int in range(nv + 1):
		var t: float = float(ri) / float(nv)
		var phi: float = lerpf(-PI * 0.46, PI * 0.46, t)
		var y: float = c.y + sin(phi) * r.y
		var cp: float = cos(phi)
		var row: PackedInt32Array = PackedInt32Array(); row.resize(segs)
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			row[si] = _av(Vector3(c.x + r.x * cp * sin(th), y, c.z + r.z * cp * cos(th)), b0, w0, b1, w1)
		grid.append(row)
	for ri: int in range(nv):
		var r0: PackedInt32Array = grid[ri] as PackedInt32Array
		var r1: PackedInt32Array = grid[ri + 1] as PackedInt32Array
		for si: int in range(segs):
			var sn: int = (si + 1) % segs
			_aq(r0[si], r0[sn], r1[sn], r1[si], mat, part)


func _add_loft(specs: Array, segs: int, part: int, mat_fn: Callable) -> void:
	var grid: Array = []
	for sp_var: Variant in specs:
		var sp: Array = sp_var as Array
		# [cx, y, cz, rx, rz, b0, w0, b1, w1]
		var cx: float = float(sp[0]); var y: float = float(sp[1]); var cz: float = float(sp[2])
		var rx: float = float(sp[3]); var rz: float = float(sp[4])
		var b0: int = int(sp[5]); var w0: float = float(sp[6]); var b1: int = int(sp[7]); var w1: float = float(sp[8])
		var row: PackedInt32Array = PackedInt32Array(); row.resize(segs)
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			row[si] = _av(Vector3(cx + rx * sin(th), y, cz + rz * cos(th)), b0, w0, b1, w1)
		grid.append(row)
	for ri: int in range(grid.size() - 1):
		var r0: PackedInt32Array = grid[ri] as PackedInt32Array
		var r1: PackedInt32Array = grid[ri + 1] as PackedInt32Array
		for si: int in range(segs):
			var sn: int = (si + 1) % segs
			var mid: Vector3 = (_v[r0[si]] + _v[r0[sn]] + _v[r1[sn]] + _v[r1[si]]) * 0.25
			var m: int = int(mat_fn.call(mid))
			_aq(r0[si], r0[sn], r1[sn], r1[si], m, part)


func _add_strand(p0: Vector3, p1: Vector3, r0: Vector2, bend: Vector3, b0: int, mat: int, part: int) -> void:
	var segs: int = 8
	var axis: Vector3 = (p1 - p0).normalized()
	var up_ref: Vector3 = Vector3.UP if absf(axis.y) < 0.9 else Vector3.FORWARD
	var su: Vector3 = axis.cross(up_ref).normalized()
	var sv: Vector3 = su.cross(axis).normalized()
	var grid: Array = []
	for ri: int in range(5):
		var t: float = float(ri) / 4.0
		var c: Vector3 = p0.lerp(p1, t) + bend * sin(t * PI)
		var tap: float = pow(1.0 - t, 0.65) if t < 0.99 else 0.12
		var row: PackedInt32Array = PackedInt32Array(); row.resize(segs)
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			row[si] = _av(c + su * (r0.x * tap * cos(th)) + sv * (r0.y * tap * sin(th)), b0, 1.0, b0, 0.0)
		grid.append(row)
	for ri: int in range(4):
		var ra: PackedInt32Array = grid[ri] as PackedInt32Array
		var rb: PackedInt32Array = grid[ri + 1] as PackedInt32Array
		for si: int in range(segs):
			var sn: int = (si + 1) % segs
			_aq(ra[si], ra[sn], rb[sn], rb[si], mat, part)


func _build_character_mesh(cfg: Dictionary) -> void:
	_clear()
	var sy: float = float(cfg["scale_y"])
	var outfit: String = str(cfg["outfit"])
	var hair: String = str(cfg["hair"])

	# Proporsi CHIBI-PADAT 1:1 referensi:
	# Total tinggi ~24-27 unit: kaki 0..6.5, torso 6.5..14.5, kepala 14.0..25.5 (kepala ~50% tinggi!)
	var hip_y: float = 6.2 * sy
	var sh_y: float  = 13.2 * sy
	var hd_y: float  = 14.5 * sy
	_piv = [
		Vector3( 0.0, 9.5 * sy, 0.0),  # 0 torso
		Vector3( 0.0, hd_y,     0.0),  # 1 head
		Vector3(-5.2, sh_y,     0.0),  # 2 armL
		Vector3( 5.2, sh_y,     0.0),  # 3 armR
		Vector3(-2.6, hip_y,    0.0),  # 4 legL
		Vector3( 2.6, hip_y,    0.0),  # 5 legR
	]

	# 1. KEPALA BULAT-LEBAR CHIBI (rx=5.6, ry=5.5, rz=5.2)
	var hc: Vector3 = Vector3(0.0, hd_y + 5.2, 0.0)
	_add_sphere(hc, Vector3(5.6, 5.4, 5.2), 1, 1.0, 0, 0.0, 0, 1, 20, 12)

	# 2. TORSO PADAT LEBAR (bahu ~4.8, pinggul ~5.0)
	var torso_mat: Callable = func(mid: Vector3) -> int:
		if outfit == "armor_red":
			if mid.y >= 10.0 * sy and mid.y <= 14.0 * sy and mid.z > 0.5: return 3 # breastplate perak
			if mid.y >= 7.0 * sy and mid.y <= 8.8 * sy: return 3 # sabuk
			return 2
		elif outfit == "tunic_gold":
			if mid.y >= 12.6 * sy or (mid.y >= 8.2 * sy and mid.y <= 9.6 * sy): return 3 # kerah & sabuk emas
			return 2
		elif outfit == "scarf_tunic":
			if mid.y >= 12.2 * sy: return 3 # syal melingkar kuning-hijau!
			return 2
		elif outfit == "full_plate":
			if mid.y >= 8.4 * sy and mid.y <= 9.8 * sy: return 3 # lis biru
			return 2
		elif outfit == "dress_apron":
			if mid.z > 0.8 and absf(mid.x) <= 3.0 and mid.y <= 13.0 * sy: return 3 # celemek putih bersih!
			return 2
		elif outfit == "overalls":
			if mid.y >= 11.2 * sy and absf(mid.x) < 2.2: return 0 # dada terbuka anak
			return 2
		return 2

	var bot_rx: float = 5.4 if outfit == "dress_apron" else 4.7
	var t_specs: Array = [
		[0.0, 5.8 * sy, 0.0, bot_rx, 3.6, 0, 1.0, 0, 0.0],
		[0.0, 8.2 * sy, 0.0, 4.9,    3.6, 0, 1.0, 0, 0.0],
		[0.0, 11.2 * sy, 0.0, 4.8,   3.5, 0, 1.0, 0, 0.0],
		[0.0, 13.8 * sy, 0.0, 4.3,   3.2, 0, 1.0, 0, 0.0],
		[0.0, 15.0 * sy, 0.0, 2.8,   2.4, 0, 0.5, 1, 0.5],
	]
	_add_loft(t_specs, 18, 0, torso_mat)

	# 3. LENGAN TEBAL PADAT & TANGAN BULAT (kiri & kanan!)
	for side_i: int in range(2):
		var sgn: float = -1.0 if side_i == 0 else 1.0
		var bn: int = 2 if side_i == 0 else 3
		var pt: int = 2 if side_i == 0 else 3
		var arm_mat: Callable = func(mid: Vector3) -> int:
			if mid.y <= 7.8 * sy: return 0 # telapak tangan bulat warna kulit!
			if outfit == "armor_red": return 3 if mid.y >= 11.6 * sy else 2 # pauldron perak + lengan merah
			if outfit == "full_plate": return 3 if (mid.y >= 9.2 * sy and mid.y <= 10.6 * sy) else 2
			if outfit == "tunic_gold": return 3 if mid.y >= 11.8 * sy else 0 # bahu emas + lengan kulit
			if outfit == "overalls": return 0
			if outfit == "scarf_tunic": return 5 if mid.y >= 10.2 * sy else 0
			if outfit == "dress_apron": return 2 if mid.y >= 10.4 * sy else 0
			return 2
		var a_specs: Array = [
			[sgn * 5.6,  6.0 * sy, 0.3, 1.55, 1.55, bn, 1.0, bn, 0.0], # tangan bulat padat
			[sgn * 5.8,  7.4 * sy, 0.2, 1.85, 1.85, bn, 1.0, bn, 0.0], # telapak atas
			[sgn * 5.7,  9.8 * sy, 0.0, 1.95, 1.95, bn, 1.0, bn, 0.0], # lengan tengah tebal
			[sgn * 5.3, 12.6 * sy, 0.0, 2.15, 2.10, bn, 0.8, 0,  0.2], # bahu bulat
			[sgn * 4.2, 14.0 * sy, 0.0, 1.75, 1.75, bn, 0.4, 0,  0.6], # sambung torso
		]
		_add_loft(a_specs, 12, pt, arm_mat)
		if outfit == "armor_red" or outfit == "full_plate":
			_add_sphere(Vector3(sgn * 5.5, 12.8 * sy, 0.0), Vector3(2.4, 2.1, 2.4), bn, 0.7, 0, 0.3, 3 if outfit == "armor_red" else 2, pt, 12, 8)

	# 4. KAKI PENDEK KOKOH & TELAPAK BESAR BULAT (dengan celah 1 px bersih antar kaki di S/N!)
	for side_i: int in range(2):
		var sgn: float = -1.0 if side_i == 0 else 1.0
		var bn: int = 4 if side_i == 0 else 5
		var pt: int = 4 if side_i == 0 else 5
		var leg_mat: Callable = func(mid: Vector3) -> int:
			return 5 if mid.y <= 2.6 * sy else 4
		var l_specs: Array = [
			[sgn * 2.95, 0.2,      0.6, 1.90, 2.35, bn, 1.0, bn, 0.0], # telapak kaki bulat terpisah 1px!
			[sgn * 2.95, 1.8 * sy, 0.4, 1.90, 2.25, bn, 1.0, bn, 0.0], # punggung sepatu
			[sgn * 2.85, 4.0 * sy, 0.0, 1.85, 1.95, bn, 1.0, bn, 0.0], # kaki pendek kokoh
			[sgn * 2.65, 6.8 * sy, 0.0, 2.15, 2.20, bn, 0.7, 0,  0.3], # sambung pinggul
		]
		_add_loft(l_specs, 12, pt, leg_mat)

	# 5. RAMBUT / HELM CHIBI TEBAL & IKONIK
	var htop: float = hc.y + 4.8
	if hair == "spiky_red":
		_add_sphere(Vector3(0.0, hc.y + 1.8, -0.6), Vector3(6.3, 5.2, 6.0), 1, 1.0, 0, 0.0, 1, 6, 18, 10)
		_add_strand(Vector3(-0.8, htop + 0.2, 0.5), Vector3(-2.6, htop + 4.4, -0.5), Vector2(2.8, 2.2), Vector3(-0.5, 0.8, 0.0), 1, 1, 6) # jambul lancip atas!
		_add_strand(Vector3( 1.6, htop - 0.2, 0.0), Vector3( 5.4, htop + 2.4, -1.2), Vector2(2.4, 2.0), Vector3( 0.5, 0.5, 0.0), 1, 1, 6)
		_add_strand(Vector3(-1.4, hc.y + 3.2, 4.2), Vector3(-0.2, hc.y - 0.8, 5.8), Vector2(2.0, 1.2), Vector3(-0.2, 0.2, 0.4), 1, 1, 6) # poni tengah
		_add_strand(Vector3( 2.4, hc.y + 2.8, 3.6), Vector3( 4.2, hc.y - 0.6, 4.8), Vector2(1.8, 1.2), Vector3( 0.3, 0.2, 0.3), 1, 1, 6)
		_add_strand(Vector3(-3.6, hc.y + 2.4, 3.0), Vector3(-5.2, hc.y - 1.0, 3.8), Vector2(1.8, 1.2), Vector3(-0.3, 0.1, 0.3), 1, 1, 6)
	elif hair == "side_sweep":
		# Rambut biru tebal menyapu menutupi 1 mata (Baris 1 #4!)
		_add_sphere(Vector3(0.0, hc.y + 1.6, -0.8), Vector3(6.4, 5.4, 6.0), 1, 1.0, 0, 0.0, 1, 6, 18, 10)
		_add_strand(Vector3( 1.2, hc.y + 4.2, 3.8), Vector3(-5.2, hc.y - 1.8, 4.6), Vector2(3.2, 1.8), Vector3(-0.8, 0.4, 0.8), 1, 1, 6) # sapuan poni besar menutupi sisi kiri!
		_add_strand(Vector3( 4.6, hc.y + 2.2, 0.2), Vector3( 5.8, hc.y - 4.4, 0.4), Vector2(2.2, 2.2), Vector3( 0.6,-0.4, 0.0), 1, 1, 6)
		_add_strand(Vector3(-4.6, hc.y + 2.2, 0.2), Vector3(-5.8, hc.y - 4.4, 0.4), Vector2(2.2, 2.2), Vector3(-0.6,-0.4, 0.0), 1, 1, 6)
	elif hair == "twin_buns":
		# Anak kuncir dua menggemaskan (Baris 1 #5!)
		_add_sphere(Vector3(0.0, hc.y + 1.8, -0.6), Vector3(6.2, 4.8, 5.8), 1, 1.0, 0, 0.0, 1, 6, 16, 10)
		_add_sphere(Vector3(-5.8, hc.y + 4.4, -0.8), Vector3(2.3, 2.2, 2.2), 1, 1.0, 0, 0.0, 1, 6, 12, 8) # bun kiri
		_add_sphere(Vector3( 5.8, hc.y + 4.4, -0.8), Vector3(2.3, 2.2, 2.2), 1, 1.0, 0, 0.0, 1, 6, 12, 8) # bun kanan
	elif hair == "fluffy_bob":
		# Rambut mengembang lembut + poni (Baris 1 #6!)
		_add_sphere(Vector3(0.0, hc.y + 1.8, -0.6), Vector3(6.5, 5.2, 6.0), 1, 1.0, 0, 0.0, 1, 6, 18, 10)
		_add_strand(Vector3(-1.8, hc.y + 3.0, 4.2), Vector3(-2.6, hc.y - 0.6, 5.4), Vector2(2.0, 1.2), Vector3(0.0, 0.2, 0.3), 1, 1, 6)
		_add_strand(Vector3( 1.8, hc.y + 3.0, 4.2), Vector3( 2.6, hc.y - 0.6, 5.4), Vector2(2.0, 1.2), Vector3(0.0, 0.2, 0.3), 1, 1, 6)
	elif hair == "knight_helm":
		# Helm ksatria penuh berjambul (Baris 2 #5!)
		_add_sphere(Vector3(0.0, hc.y + 1.2, -0.3), Vector3(6.4, 5.8, 6.2), 1, 1.0, 0, 0.0, 1, 6, 18, 10)
		_add_strand(Vector3(0.0, htop + 0.4, 2.2), Vector3(0.0, htop + 4.2, -2.5), Vector2(1.8, 2.2), Vector3(0.0, 0.8, 0.0), 1, 1, 6) # jambul helm!
	elif hair == "blonde_band":
		# Gadis pirang + bando hijau (Baris 3 #4!)
		_add_sphere(Vector3(0.0, hc.y + 1.6, -0.8), Vector3(6.4, 5.2, 5.9), 1, 1.0, 0, 0.0, 1, 6, 18, 10)
		_add_sphere(Vector3(0.0, hc.y + 3.6,  1.2), Vector3(6.2, 1.3, 4.8), 1, 1.0, 0, 0.0, 2, 6, 16, 6) # bando hijau!
		_add_strand(Vector3(-4.8, hc.y + 1.8, 0.2), Vector3(-5.8, hc.y - 3.6, 0.6), Vector2(2.0, 2.0), Vector3(-0.5,-0.3, 0.0), 1, 1, 6)
		_add_strand(Vector3( 4.8, hc.y + 1.8, 0.2), Vector3( 5.8, hc.y - 3.6, 0.6), Vector2(2.0, 2.0), Vector3( 0.5,-0.3, 0.0), 1, 1, 6)


func _skin_tr(t: float, anim: String) -> Array[Transform3D]:
	var bob: float = 0.0; var al: float = 0.0; var ar: float = 0.0; var ll: float = 0.0; var lr: float = 0.0
	if anim == "walk":
		var s: float = sin(t); var c: float = cos(t)
		bob = absf(c) * 1.15 - 0.35
		al = s * 0.48; ar = -s * 0.48
		ll = -s * 0.55; lr = s * 0.55
	var m_root: Transform3D = Transform3D(Basis.IDENTITY, Vector3(0.0, _piv[0].y + bob, 0.0))
	var wt: Array[Transform3D] = [
		m_root,
		m_root * Transform3D(Basis.IDENTITY, _piv[1] - _piv[0]),
		m_root * Transform3D(Basis(Vector3.RIGHT, al), _piv[2] - _piv[0]),
		m_root * Transform3D(Basis(Vector3.RIGHT, ar), _piv[3] - _piv[0]),
		m_root * Transform3D(Basis(Vector3.RIGHT, ll), _piv[4] - _piv[0]),
		m_root * Transform3D(Basis(Vector3.RIGHT, lr), _piv[5] - _piv[0]),
	]
	var st: Array[Transform3D] = []
	for i: int in range(6):
		st.append(wt[i] * Transform3D(Basis.IDENTITY, -_piv[i]))
	return st


func _render_frame(yaw: float, t: float, anim: String, cfg: Dictionary) -> Image:
	var st: Array[Transform3D] = _skin_tr(t, anim)
	var nv: int = _v.size()
	var cv: Array[Vector3] = []; cv.resize(nv)
	var cy: float = cos(yaw); var sy: float = sin(yaw)
	var cp: float = cos(CAM_PITCH); var sp_p: float = sin(CAM_PITCH)
	for i: int in range(nv):
		var p: Vector3 = _v[i]
		var q: Vector3 = st[_b0[i]] * p
		if _w1[i] > 0.001:
			q = q * _w0[i] + (st[_b1[i]] * p) * _w1[i]
		var rx: float = q.x * cy - q.z * sy
		var rz: float = q.x * sy + q.z * cy
		cv[i] = Vector3(rx, q.y * cp - rz * sp_p, q.y * sp_p + rz * cp)

	# Abaikan 3D lighting (unlit flat-clean) agar nol pillow-shading, nol blur, & minim bayangan!
	var nf: int = _fmat.size()

	var sw: int = CELL_W * SS; var sh: int = CELL_H * SS; var sz: int = sw * sh
	var zbuf: PackedFloat32Array = PackedFloat32Array(); zbuf.resize(sz)
	var mbuf: PackedInt32Array = PackedInt32Array(); mbuf.resize(sz) # encoded: mat + 1 (unlit flat)
	var pbuf: PackedInt32Array = PackedInt32Array(); pbuf.resize(sz)
	for k: int in range(sz): zbuf[k] = -1e9; mbuf[k] = 0; pbuf[k] = -1

	var cx_s: float = float(CELL_W) * 0.5 * float(SS)
	var fy_s: float = CAM_FOOT_Y * float(SS)
	var sc_s: float = CAM_SC * float(SS)
	var is_helm: bool = (str(cfg["hair"]) == "knight_helm")

	for qi: int in range(nf):
		var i0: int = _fi[qi * 4 + 0]; var i1: int = _fi[qi * 4 + 1]
		var i2: int = _fi[qi * 4 + 2]; var i3: int = _fi[qi * 4 + 3]
		var v0: Vector3 = cv[i0]; var v1: Vector3 = cv[i1]; var v2: Vector3 = cv[i2]; var v3: Vector3 = cv[i3]
		if (v1 - v0).cross(v3 - v0).z <= 0.0: continue
		var mid_orig: Vector3 = (_v[i0] + _v[i1] + _v[i2] + _v[i3]) * 0.25
		# Untuk helm ksatria, buka visor di wajah depan agar mata & wajah terlihat!
		if is_helm and _fpart[qi] == 6 and mid_orig.z > 2.0 and mid_orig.y < _piv[1].y + 6.4 and absf(mid_orig.x) < 3.6:
			continue
		# Untuk rambut biasa, buka wajah bagian bawah agar wajah, pipi & mata lega persis referensi!
		if (not is_helm) and _fpart[qi] == 6 and mid_orig.z > 2.0 and mid_orig.y < _piv[1].y + 6.8 and _fmat[qi] == 1:
			continue
		var p0: Vector3 = Vector3(cx_s + v0.x * sc_s, fy_s - v0.y * sc_s, v0.z)
		var p1: Vector3 = Vector3(cx_s + v1.x * sc_s, fy_s - v1.y * sc_s, v1.z)
		var p2: Vector3 = Vector3(cx_s + v2.x * sc_s, fy_s - v2.y * sc_s, v2.z)
		var p3: Vector3 = Vector3(cx_s + v3.x * sc_s, fy_s - v3.y * sc_s, v3.z)
		_rtri(p0, p1, p2, _fmat[qi], _fpart[qi], sw, sh, zbuf, mbuf, pbuf)
		_rtri(p0, p2, p3, _fmat[qi], _fpart[qi], sw, sh, zbuf, mbuf, pbuf)

	var gm: PackedInt32Array = PackedInt32Array(); gm.resize(CELL_W * CELL_H)
	var gp: PackedInt32Array = PackedInt32Array(); gp.resize(CELL_W * CELL_H)
	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var gi: int = py * CELL_W + px
			var bz: float = -1e9; var bm: int = 0; var bp: int = -1; var cnt: int = 0
			for oy: int in range(SS):
				for ox: int in range(SS):
					var si: int = (py * SS + oy) * sw + (px * SS + ox)
					if mbuf[si] > 0:
						cnt += 1
						if zbuf[si] > bz: bz = zbuf[si]; bm = mbuf[si]; bp = pbuf[si]
			if cnt >= 4: gm[gi] = bm; gp[gi] = bp
			else: gm[gi] = 0; gp[gi] = -1

	# Map ke warna FLAT BERSIH (unlit, less shadow, zero blur!) + crisp 1-px colored outline!
	var mats: Array = [cfg["skin"], cfg["hair_p"], cfg["top_p"], cfg["trim_p"], cfg["bot_p"], cfg["boot_p"]]
	var im: Image = Image.create(CELL_W, CELL_H, false, Image.FORMAT_RGBA8)
	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var gi: int = py * CELL_W + px
			if gm[gi] > 0:
				var m_id: int = gm[gi] - 1
				var pal: Array = mats[m_id] as Array
				# Warna dasar rata & cerah bersih (unlit): campur sedikit ke HI agar segar & tidak kusam
				var base_col: Color = (pal[1] as Color).lerp(pal[0] as Color, 0.35)
				# Hanya 1 aksen bayangan super tipis & tajam di pertemuan lengan-torso agar tidak menyatu
				var ph: int = gp[gi]
				var is_seam: bool = false
				if ph == 0 and px > 0 and px < CELL_W - 1 and py >= 19:
					if gp[gi - 1] == 2 or gp[gi - 1] == 3 or gp[gi + 1] == 2 or gp[gi + 1] == 3:
						is_seam = true
				if is_seam:
					im.set_pixel(px, py, (pal[2] as Color).lerp(pal[1] as Color, 0.35))
				else:
					im.set_pixel(px, py, base_col)
			else:
				# Outer 1-px crisp colored outline mengikuti material tetangga (tanpa efek blur/halo!)
				var nb_m: int = -1
				if py < CELL_H - 1 and gm[gi + CELL_W] > 0: nb_m = gm[gi + CELL_W] - 1
				elif py > 0 and gm[gi - CELL_W] > 0: nb_m = gm[gi - CELL_W] - 1
				elif px > 0 and gm[gi - 1] > 0: nb_m = gm[gi - 1] - 1
				elif px < CELL_W - 1 and gm[gi + 1] > 0: nb_m = gm[gi + 1] - 1
				if nb_m >= 0:
					im.set_pixel(px, py, (mats[nb_m] as Array)[3] as Color)

	# Stamp MATA 1x2 PIKSEL BERWARNA (tanpa sklera putih & tanpa kelopak hitam tebal — 1:1 referensi!)
	if yaw <= PI * 0.58:
		var h_bot: int = -1; var h_minx: int = CELL_W; var h_maxx: int = -1
		for py: int in range(CELL_H):
			for px: int in range(CELL_W):
				var gi: int = py * CELL_W + px
				if gp[gi] == 1 and gm[gi] > 0:
					if py > h_bot: h_bot = py
					if px < h_minx: h_minx = px
					if px > h_maxx: h_maxx = px
		if h_bot >= 5:
			var cx: int = int(roundf(float(h_minx + h_maxx) * 0.5))
			var ey: int = h_bot - 3
			var ecol: Color = cfg["eye_col"] as Color
			var eye_pts: Array[Vector2i] = []
			if yaw < 0.30:
				eye_pts = [Vector2i(cx - 2, ey), Vector2i(cx - 2, ey + 1), Vector2i(cx + 1, ey), Vector2i(cx + 1, ey + 1)]
			elif yaw < 1.15:
				eye_pts = [Vector2i(cx - 3, ey), Vector2i(cx - 3, ey + 1), Vector2i(cx, ey), Vector2i(cx, ey + 1)]
			else:
				eye_pts = [Vector2i(cx - 3, ey), Vector2i(cx - 3, ey + 1)]
			for ep: Vector2i in eye_pts:
				if ep.x >= 1 and ep.x < CELL_W - 1 and ep.y >= 1 and ep.y < CELL_H - 1:
					if gp[ep.y * CELL_W + ep.x] == 1:
						im.set_pixel(ep.x, ep.y, ecol)
	return im


func _rtri(p0: Vector3, p1: Vector3, p2: Vector3, mat: int, part: int, sw: int, sh: int, zbuf: PackedFloat32Array, mbuf: PackedInt32Array, pbuf: PackedInt32Array) -> void:
	var min_x: int = clampi(int(floorf(minf(p0.x, minf(p1.x, p2.x)))), 0, sw - 1)
	var max_x: int = clampi(int(ceilf(maxf(p0.x, maxf(p1.x, p2.x)))), 0, sw - 1)
	var min_y: int = clampi(int(floorf(minf(p0.y, minf(p1.y, p2.y)))), 0, sh - 1)
	var max_y: int = clampi(int(ceilf(maxf(p0.y, maxf(p1.y, p2.y)))), 0, sh - 1)
	var area: float = (p1.x - p0.x) * (p2.y - p0.y) - (p2.x - p0.x) * (p1.y - p0.y)
	if absf(area) < 1e-5: return
	var inv_a: float = 1.0 / area
	for y: int in range(min_y, max_y + 1):
		var fy: float = float(y) + 0.5
		for x: int in range(min_x, max_x + 1):
			var fx: float = float(x) + 0.5
			var w0: float = ((p1.x - fx) * (p2.y - fy) - (p2.x - fx) * (p1.y - fy)) * inv_a
			var w1: float = ((p2.x - fx) * (p0.y - fy) - (p0.x - fx) * (p2.y - fy)) * inv_a
			var w2: float = 1.0 - w0 - w1
			if w0 >= -0.001 and w1 >= -0.001 and w2 >= -0.001:
				var z: float = w0 * p0.z + w1 * p1.z + w2 * p2.z
				var idx: int = y * sw + x
				if z > zbuf[idx]:
					zbuf[idx] = z
					mbuf[idx] = mat + 1
					pbuf[idx] = part


func _enforce_lr_sym(im: Image) -> void:
	for y: int in range(CELL_H):
		for x: int in range(CELL_W / 2):
			im.set_pixel(CELL_W - 1 - x, y, im.get_pixel(x, y))
