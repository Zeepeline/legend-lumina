@tool
extends SceneTree
## Headless Pixel-Art VFX Baker — "Heavenly Crushing Mountain" (SAKUGA EDITION)
## Menerapkan 6 prinsip VFX pixel-art profesional sekaligus:
##   1. True Hue Shifting (White->Yellow->Orange->Crimson->Plum | White->Cyan->Blue->Indigo->Violet)
##   2. Blazing Hot Core (kontras putih murni tajam vs saturasi tinggi)
##   3. True Additive Layer (Baris 0-1 Normal Opaque + Baris 2 BLEND_MODE_ADD)
##   4. Strong Diagonal Line of Action + Sharp Leading Edge vs Shredded Whipping Trailing Edge
##   5. Strict Big–Medium–Small Hierarchy (1 bentuk hero dominan, 2-3 pendukung, percikan kecil)
##   6. Carved Negative-Space Bites (lubang erosi memanjang & gigitan di dalam sabit/debu/gelombang)

const OUT_ATLAS_PATH: String = "res://assets/art/vfx/vfx_heavenly_mountain.png"
const OUT_SHEET_PATH: String = "/tmp/vfx_heavenly_mountain_sheet.png"
const OUT_FRAMES_DIR: String = "/tmp/vfx_hm_frames"

const CELL_W: int = 160
const CELL_H: int = 112
const CX: int = 48
const FOOT_Y: int = 78
const FRAME_COUNT: int = 12

# Palet Opaque (Normal Blend) — Bounced-Light Stone & Dust (Hue-shifted, 0 muddy grey)
const OP_EMPTY: int = 0
const OP_CRACK_DEEP: int = 1    # #190D2B
const OP_SHADOW: int = 2        # #331B4A
const OP_ROCK_MID: int = 3      # #693962
const OP_DUST_WARM: int = 4     # #B66B7A
const OP_DUST_LIT: int = 5      # #FFD996

const OPAQUE_PAL: Array[Color] = [
	Color(0.0, 0.0, 0.0, 0.0),
	Color("#190D2B"),
	Color("#331B4A"),
	Color("#693962"),
	Color("#B66B7A"),
	Color("#FFD996"),
]

# Palet Additive (BLEND_MODE_ADD) — True Hue Shifting + Blazing Hot Core
const AD_EMPTY: int = 0
const AD_VIOLET_GLOW: int = 1   # #2A126E
const AD_INDIGO_HI: int = 2     # #3E36E8
const AD_BLUE_VIVID: int = 3    # #1B8FFF
const AD_CYAN_HOT: int = 4      # #74FAFF
const AD_PLUM_GLOW: int = 5     # #5C1258
const AD_CRIMSON: int = 6       # #E62252
const AD_ORANGE: int = 7        # #FF7B1C
const AD_YELLOW: int = 8        # #FFF168
const AD_WHITE: int = 9         # #FFFFFF

const ADDITIVE_PAL: Array[Color] = [
	Color(0.0, 0.0, 0.0, 0.0),
	Color("#2A126E"),
	Color("#3E36E8"),
	Color("#1B8FFF"),
	Color("#74FAFF"),
	Color("#5C1258"),
	Color("#E62252"),
	Color("#FF7B1C"),
	Color("#FFF168"),
	Color("#FFFFFF"),
]

const ADD_PRIORITY: Array[int] = [0, 1, 3, 5, 8, 2, 4, 6, 9, 10]

const BG_PREVIEW: Color = Color("#120E20")
const FLOOR_HINT: Color = Color("#1B1630")


func _init() -> void:
	var atlas: Image = Image.create(CELL_W * FRAME_COUNT, CELL_H * 3, false, Image.FORMAT_RGBA8)
	atlas.fill(Color(0.0, 0.0, 0.0, 0.0))

	var op_back_list: Array[PackedByteArray] = []
	var op_front_list: Array[PackedByteArray] = []
	var add_list: Array[PackedByteArray] = []

	for f: int in FRAME_COUNT:
		var op_b: PackedByteArray = _make_buf()
		var op_f: PackedByteArray = _make_buf()
		var add_b: PackedByteArray = _make_buf()

		_render_frame(f, op_b, op_f, add_b)

		# Pendar Additive 1-2 cincin jenuh (tetap menjaga lubang erosi / negative space tetap terbuka!)
		_apply_selective_additive_bloom(add_b, f >= 2 and f <= 4)

		_blit_pal(op_b, OPAQUE_PAL, atlas, f * CELL_W, 0)
		_blit_pal(op_f, OPAQUE_PAL, atlas, f * CELL_W, CELL_H)
		_blit_pal(add_b, ADDITIVE_PAL, atlas, f * CELL_W, CELL_H * 2)

		op_back_list.append(op_b)
		op_front_list.append(op_f)
		add_list.append(add_b)

	var abs_atlas: String = ProjectSettings.globalize_path(OUT_ATLAS_PATH)
	if atlas.save_png(abs_atlas) != OK:
		print_rich("[color=red]Gagal simpan atlas: %s[/color]" % abs_atlas)
		quit(1)
		return
	print_rich("[color=green]Berhasil bake Heavenly Crushing Mountain (Sakuga Shape + Hue-Shift + Additive): %s (%dx%d)[/color]" % [
		abs_atlas, atlas.get_width(), atlas.get_height()
	])

	_export_previews(op_back_list, op_front_list, add_list)
	quit(0)


func _make_buf() -> PackedByteArray:
	var b: PackedByteArray = PackedByteArray()
	b.resize(CELL_W * CELL_H)
	b.fill(0)
	return b


func _plot_op(buf: PackedByteArray, rx: float, ry: float, col: int, force: bool = false) -> void:
	var px: int = CX + int(roundf(rx))
	var py: int = FOOT_Y + int(roundf(ry))
	if px < 2 or px >= CELL_W - 2 or py < 2 or py >= CELL_H - 2:
		return
	var idx: int = py * CELL_W + px
	if force or col > buf[idx]:
		buf[idx] = col


func _erase_op(buf: PackedByteArray, rx: float, ry: float) -> void:
	var px: int = CX + int(roundf(rx))
	var py: int = FOOT_Y + int(roundf(ry))
	if px < 2 or px >= CELL_W - 2 or py < 2 or py >= CELL_H - 2:
		return
	buf[py * CELL_W + px] = OP_EMPTY


func _plot_add(buf: PackedByteArray, rx: float, ry: float, col: int) -> void:
	var px: int = CX + int(roundf(rx))
	var py: int = FOOT_Y + int(roundf(ry))
	if px < 2 or px >= CELL_W - 2 or py < 2 or py >= CELL_H - 2:
		return
	var idx: int = py * CELL_W + px
	if ADD_PRIORITY[col] > ADD_PRIORITY[buf[idx]]:
		buf[idx] = col


func _erase_add(buf: PackedByteArray, rx: float, ry: float) -> void:
	var px: int = CX + int(roundf(rx))
	var py: int = FOOT_Y + int(roundf(ry))
	if px < 2 or px >= CELL_W - 2 or py < 2 or py >= CELL_H - 2:
		return
	buf[py * CELL_W + px] = AD_EMPTY


func _carve_ellipse_add(buf: PackedByteArray, cx_r: float, cy_r: float, rx: float, ry: float, rot_rad: float) -> void:
	var cs: float = cos(-rot_rad)
	var sn: float = sin(-rot_rad)
	var m: int = int(ceilf(maxf(rx, ry))) + 1
	for dy: int in range(-m, m + 1):
		for dx: int in range(-m, m + 1):
			var lx: float = float(dx) * cs - float(dy) * sn
			var ly: float = float(dx) * sn + float(dy) * cs
			if (lx * lx) / maxf(0.25, rx * rx) + (ly * ly) / maxf(0.25, ry * ry) <= 1.0:
				_erase_add(buf, cx_r + float(dx), cy_r + float(dy))


func _carve_ellipse_op(buf: PackedByteArray, cx_r: float, cy_r: float, rx: float, ry: float, rot_rad: float) -> void:
	var cs: float = cos(-rot_rad)
	var sn: float = sin(-rot_rad)
	var m: int = int(ceilf(maxf(rx, ry))) + 1
	for dy: int in range(-m, m + 1):
		for dx: int in range(-m, m + 1):
			var lx: float = float(dx) * cs - float(dy) * sn
			var ly: float = float(dx) * sn + float(dy) * cs
			if (lx * lx) / maxf(0.25, rx * rx) + (ly * ly) / maxf(0.25, ry * ry) <= 1.0:
				_erase_op(buf, cx_r + float(dx), cy_r + float(dy))


func _hash_i(a: int, b: int) -> int:
	var n: int = (a * 73856093) ^ (b * 19349663) ^ 0x5f3759df
	n = ((n >> 13) ^ n) * 1274126177
	return absi((n >> 16) ^ n)


# ============================================================================
# KOREOGRAFI SAKUGA 12 FRAME
# Garis Aksi (Line of Action): Tarikan melingkar ke belakang-atas (F0-F1) ->
# Hujaman diagonal raksasa meluncur maju ke depan-kanan (F2-F4) ->
# Gelombang menyapu ke depan + retakan + 1 kepulan debu BIG & 2 batu MEDIUM + percikan SMALL!
# ============================================================================
func _render_frame(f: int, op_b: PackedByteArray, op_f: PackedByteArray, add_b: PackedByteArray) -> void:
	var hit_x: float = 34.0  # Titik hantaman maju di depan Arka

	# ------------------------------------------------------------------
	# F0 & F1 — COIL & SKY DRAW (Asimetris miring ke belakang-atas, BUKAN simetris kiri-kanan!)
	# ------------------------------------------------------------------
	if f == 0 or f == 1:
		# Fokus energi ditarik miring ke belakang-atas kepala Arka (-10, -52) -> siap melesat diagonal!
		var coil_pt: Vector2 = Vector2(-12.0, -48.0) if f == 0 else Vector2(-10.0, -54.0)
		# 1 sabuk angin dominan (BIG) menyedot asimetris dari depan-bawah melingkar ke belakang-atas
		_draw_whip_ribbon(add_b, Vector2(28, 3), Vector2(20, -24), coil_pt, 4.8 if f == 1 else 3.2, false, f == 1, 2)
		# 1 pita pendukung lebih kecil (MEDIUM) dari belakang kaki naik masuk ke coil
		_draw_whip_ribbon(add_b, Vector2(-24, -2), Vector2(-32, -26), coil_pt, 2.4 if f == 1 else 1.6, false, false, 1)
		# 1 sabuk lantai terpotong asimetris di depan kaki (tarikan udara ke belakang)
		_draw_asymmetric_shock_arc(add_b, 2.0, 0.0, 26.0 if f == 0 else 16.0, 7.5 if f == 0 else 4.8, -35.0, 155.0, 2.4, false, f == 1)
		# Kilatan bintang miring (asimetris: lengan diagonal lebih panjang searah ayunan!)
		_draw_diagonal_star(add_b, coil_pt.x, coil_pt.y, 7 if f == 0 else 17, f == 1)
		# SMALL: 3 percikan kecil ditarik masuk
		var motes: Array[Vector2] = [Vector2(18, -14), Vector2(-22, -32), Vector2(8, -36)]
		for m: Vector2 in motes:
			var p_m: Vector2 = m.lerp(coil_pt, 0.25 if f == 0 else 0.72)
			_plot_add(add_b, p_m.x, p_m.y, AD_WHITE if f == 1 else AD_CYAN_HOT)
			_plot_add(add_b, p_m.x + 1.0, p_m.y + 1.0, AD_YELLOW if f == 1 else AD_BLUE_VIVID)
		return

	# ------------------------------------------------------------------
	# F2..F11 — RETAKAN TANAH TEKTONIK MEMANJANG MAJU (+X)
	# ------------------------------------------------------------------
	if f >= 2:
		var fis_len: float = 28.0
		var heat: int = 3
		if f == 2:
			fis_len = 32.0
			heat = 3
		elif f == 3:
			fis_len = 66.0
			heat = 3
		elif f == 4:
			fis_len = 84.0
			heat = 3
		elif f == 5:
			fis_len = 88.0
			heat = 2
		elif f == 6:
			fis_len = 86.0
			heat = 2
		elif f == 7:
			fis_len = 80.0
			heat = 1
		elif f == 8:
			fis_len = 72.0
			heat = 1
		elif f == 9:
			fis_len = 58.0
			heat = 0
		elif f == 10:
			fis_len = 40.0
			heat = 0
		else:
			fis_len = 22.0
			heat = 0
		_draw_ground_fissure(op_b, add_b, hit_x - 10.0, 0.0, fis_len, heat, f)

	# ------------------------------------------------------------------
	# F2 — THE HEAVENLY CLEAVE (1 BENTUK BIG DOMINAN: Sabit Raksasa Berlubang Erosi + Ekor Terkoyak!)
	# ------------------------------------------------------------------
	if f == 2:
		# BIG HERO: Sabit raksasa miring agresif dari belakang-atas (-22,-68) menyapu luas & menghujam (hit_x+10, +2)!
		_draw_sakuga_cleave(add_b, Vector2(-22, -68), Vector2(46, -54), Vector2(hit_x + 10.0, 2.0), 23.0, 0)
		# MEDIUM: Semburan benturan miring ke depan (BUKAN lingkaran simetris!)
		_draw_diagonal_star(add_b, hit_x + 8.0, 0.0, 17, true)
		_draw_asymmetric_shock_arc(add_b, hit_x + 10.0, 1.0, 26.0, 8.0, -50.0, 165.0, 3.8, true, true)
		# SMALL: 4 percikan kecepatan melesat ke depan-atas
		_draw_velocity_sparks(add_b, hit_x + 12.0, -2.0, 0)

	# ------------------------------------------------------------------
	# F3 — IMPACT PEAK: GELOMBANG BELAHAN MENYAPU MAJU (Miring ~28° ke depan, ZERO pilar tegak 90°!)
	# ------------------------------------------------------------------
	elif f == 3:
		# BIG HERO: Tebasan melesat maju menjadi gelombang sabit raksasa miring condong ke kanan-depan!
		_draw_sakuga_cleave(add_b, Vector2(-12, -68), Vector2(64, -46), Vector2(hit_x + 56.0, 2.0), 20.0, 1)
		# BIG-MEDIUM: Lidah ledakan energi condong ke depan (+32°), BUKAN pilar tegak kaku!
		_draw_angled_surge_plume(add_b, Vector2(hit_x + 6.0, 0.0), Vector2(hit_x + 34.0, -48.0), 13.0, true)
		# MEDIUM: Cincin kejut asimetris (lebih lebar & panas di sisi depan-kanan arah tebasan!)
		_draw_asymmetric_shock_arc(add_b, hit_x + 20.0, 1.0, 44.0, 13.0, -55.0, 175.0, 4.8, false, true)
		_draw_asymmetric_shock_arc(add_b, hit_x + 14.0, 0.0, 28.0, 8.5, -40.0, 160.0, 3.4, true, true)
		# 1 kilatan fokus utama saja (tidak ada 2 bintang kembar!)
		_draw_diagonal_star(add_b, hit_x + 10.0, -2.0, 21, true)
		# SMALL: Percikan kecepatan melesat searah garis aksi!
		_draw_velocity_sparks(add_b, hit_x + 14.0, -2.0, 1)

	# ------------------------------------------------------------------
	# F4 — MOUNTAIN SHATTER: Sabit terkoyak berlubang besar + ombak menyapu maju + kepulan debu BIG!
	# ------------------------------------------------------------------
	elif f == 4:
		# BIG HERO (terkoyak berongga): sisa busur utama berlubang erosi lebar + ujung melesat naik
		_draw_sakuga_cleave(add_b, Vector2(4, -64), Vector2(70, -40), Vector2(hit_x + 68.0, -4.0), 11.0, 2)
		# MEDIUM: 1 lidah angin puncak menyapu jauh ke kanan-atas (meneruskan Line of Action!)
		_draw_whip_ribbon(add_b, Vector2(hit_x + 26.0, -2.0), Vector2(hit_x + 64.0, -20.0), Vector2(hit_x + 76.0, -54.0), 6.2, false, true, 3)
		# MEDIUM: Gelombang lantai asimetris yang terbuka/pecah di belakang
		_draw_asymmetric_shock_arc(add_b, hit_x + 24.0, 1.0, 58.0, 16.5, -35.0, 160.0, 3.8, false, true)
		_draw_asymmetric_shock_arc(add_b, hit_x + 16.0, -6.0, 36.0, 10.0, -45.0, 95.0, 2.8, true, false)
		# SMALL: Percikan cepat
		_draw_velocity_sparks(add_b, hit_x + 16.0, -2.0, 2)

	# ------------------------------------------------------------------
	# F5 — EXPAND & SHRED: Pita angin meruncing panjang + busur pecah asimetris
	# ------------------------------------------------------------------
	elif f == 5:
		_draw_whip_ribbon(add_b, Vector2(hit_x + 36.0, -8.0), Vector2(hit_x + 72.0, -28.0), Vector2(hit_x + 80.0, -60.0), 4.2, false, false, 3)
		_draw_whip_ribbon(add_b, Vector2(hit_x + 14.0, -20.0), Vector2(hit_x + 48.0, -44.0), Vector2(hit_x + 70.0, -52.0), 2.8, true, false, 2)
		_draw_asymmetric_shock_arc(add_b, hit_x + 28.0, 1.0, 68.0, 19.0, -25.0, 130.0, 2.6, false, false)
		_draw_velocity_sparks(add_b, hit_x + 18.0, -2.0, 3)

	elif f == 6 or f == 7:
		# Sisa pecahan busur tipis searah sapuan kanan-depan
		_draw_asymmetric_shock_arc(add_b, hit_x + 32.0, 1.0, 74.0 if f == 6 else 78.0, 20.0, -15.0, 75.0 if f == 6 else 45.0, 1.5, false, false)

	# ------------------------------------------------------------------
	# F3..F9 — HIERARKI DEBU BIG–MEDIUM–SMALL DENGAN LUBANG EROSI (BUKAN 6 AWAN SERAGAM!)
	# ------------------------------------------------------------------
	if f >= 3 and f <= 9:
		_draw_hierarchical_dust(op_b, op_f, hit_x + 12.0, f - 3)

	# ------------------------------------------------------------------
	# F3..F10 — HIERARKI BATU: 2 BONGKAHAN BESAR TAJAM (MEDIUM) + 4 KERIKIL KECIL (SMALL)
	# ------------------------------------------------------------------
	if f >= 3 and f <= 10:
		_draw_hierarchical_rocks(op_b, op_f, hit_x + 10.0, f - 3)

	# ------------------------------------------------------------------
	# F6..F11 — BARA & UAP MELENGKUNG NAIK MIRING SEARAH ANGIN (+X)
	# ------------------------------------------------------------------
	if f >= 6:
		var t_w: float = float(f - 6) / 5.0
		var wisp_xs: Array[float] = [hit_x + 8.0, hit_x + 30.0, hit_x + 54.0]
		for wi: int in wisp_xs.size():
			var wx: float = wisp_xs[wi] + t_w * 12.0 + sin(t_w * 4.5 + float(wi) * 2.1) * 2.5
			var wy: float = -4.0 - t_w * (26.0 + float(wi % 2) * 8.0)
			var wlen: int = maxi(1, int(roundf(lerpf(6.0, 1.0, t_w))))
			var warm_w: bool = (wi != 1)
			for k: int in wlen:
				if (k + f + wi) % 2 == 0 or f <= 8:
					var wc: int
					if warm_w:
						wc = AD_YELLOW if (f <= 7 and k == 0) else (AD_ORANGE if f <= 8 else (AD_CRIMSON if f <= 9 else AD_PLUM_GLOW))
					else:
						wc = AD_CYAN_HOT if (f <= 7 and k == 0) else (AD_BLUE_VIVID if f <= 8 else (AD_INDIGO_HI if f <= 9 else AD_VIOLET_GLOW))
					_plot_add(add_b, wx + float(k) * 0.45, wy - float(k), wc)


# ============================================================================
# BIG HERO SHAPE: SAKUGA CLEAVE
# - Leading edge: tajam, padat, mulus menyala Putih->Kuning->Oranye
# - Trailing edge: terkoyak jadi lidah angin bergerigi + 4 LUBANG EROSI (NEGATIVE SPACE BITES)!
# ============================================================================
func _draw_sakuga_cleave(add_b: PackedByteArray, p0: Vector2, pc: Vector2, p1: Vector2, max_w: float, stage: int) -> void:
	var steps: int = 150
	for s: int in range(steps + 1):
		var u: float = float(s) / float(steps)  # 0 = ekor tipis di atas, 1 = ujung tajam menghujam tanah
		var inv: float = 1.0 - u
		var pos: Vector2 = inv * inv * p0 + 2.0 * inv * u * pc + u * u * p1
		var tang: Vector2 = 2.0 * inv * (pc - p0) + 2.0 * u * (p1 - pc)
		if tang.length_squared() < 0.001:
			continue
		tang = tang.normalized()
		# Normal mengarah ke sisi belakang/dalam sabit (trailing edge)
		var nrm: Vector2 = Vector2(-tang.y, tang.x)
		if nrm.x > 0.0:
			nrm = -nrm

		# Profil asimetris tajam: ekor melengkung runcing di atas, menebal dominan di u=0.58..0.82, meruncing ke tanah!
		var base_env: float
		if u < 0.65:
			base_env = pow(u / 0.65, 1.35)
		else:
			base_env = pow(clampf((1.0 - u) / 0.35, 0.0, 1.0), 0.45) * 1.15

		# Trailing edge terkoyak jadi "gigi/lidah angin" besar & asimetris (bukan tepi rata mulus!)
		var shred: float = 1.0 + 0.30 * sin(u * 23.0 + float(stage) * 1.8) - 0.25 * absf(sin(u * 13.0 + 0.7))
		# Pada stage 2 (F4), ekor atas terputus jadi serpihan terpisah!
		if stage == 2 and (u < 0.14 or (u > 0.30 and u < 0.44) or (u > 0.64 and u < 0.72)):
			continue

		var cur_w: float = max_w * clampf(base_env, 0.0, 1.15) * clampf(shred, 0.32, 1.25)
		var layers: int = maxi(1, int(roundf(cur_w)))

		for li: int in layers:
			var frac: float = float(li) / maxf(1.0, float(layers - 1)) if layers > 1 else 0.0
			# Trailing wisps tertarik sedikit mundur sepanjang -tang agar terasa tarikan kecepatan tinggi!
			var drag_back: float = pow(frac, 1.6) * (7.5 if stage <= 1 else 5.0)
			var pt: Vector2 = pos + nrm * float(li) * 0.92 - tang * drag_back

			# LUBANG EROSI (NEGATIVE SPACE) di dalam badan sabit searah lengkungan!
			if _in_cleave_erosion_bite(u, frac, stage):
				continue

			var col: int
			if stage == 0:
				# Kontras ekstrim: Leading edge 25% Putih Panas -> Kuning -> Oranye -> Cyan/Biru -> Indigo di ujung ekor terkoyak!
				if frac <= 0.26:
					col = AD_WHITE
				elif frac <= 0.44:
					col = AD_YELLOW if u > 0.28 else AD_CYAN_HOT
				elif frac <= 0.64:
					col = AD_ORANGE if u > 0.42 else AD_BLUE_VIVID
				elif frac <= 0.84:
					col = AD_CRIMSON if u > 0.56 else AD_BLUE_VIVID
				else:
					col = AD_INDIGO_HI
			elif stage == 1:
				if frac <= 0.25:
					col = AD_WHITE
				elif frac <= 0.46:
					col = AD_YELLOW if u > 0.35 else AD_CYAN_HOT
				elif frac <= 0.70:
					col = AD_ORANGE if u > 0.48 else AD_BLUE_VIVID
				elif frac <= 0.88:
					col = AD_CRIMSON if u > 0.52 else AD_INDIGO_HI
				else:
					col = AD_PLUM_GLOW if u > 0.52 else AD_VIOLET_GLOW
			else:
				if frac <= 0.24 and u > 0.40:
					col = AD_WHITE
				elif frac <= 0.52:
					col = AD_CYAN_HOT if u < 0.55 else AD_YELLOW
				elif frac <= 0.80:
					col = AD_BLUE_VIVID if u < 0.60 else AD_ORANGE
				else:
					col = AD_INDIGO_HI if u < 0.60 else AD_CRIMSON
			_plot_add(add_b, pt.x, pt.y, col)

	# Pahat tambahan 2-3 "gigitan negatif" melengkung eksplisit di punggung trailing edge (F2 & F3)!
	if stage == 0:
		_carve_ellipse_add(add_b, 14.0, -40.0, 7.5, 2.2, 0.72)
		_carve_ellipse_add(add_b, 26.0, -22.0, 6.5, 2.0, 1.15)
		_carve_ellipse_add(add_b, 3.0, -54.0, 5.5, 1.6, 0.42)
	elif stage == 1:
		_carve_ellipse_add(add_b, 28.0, -36.0, 9.5, 2.8, 0.78)
		_carve_ellipse_add(add_b, 48.0, -18.0, 8.5, 2.6, 1.05)
		_carve_ellipse_add(add_b, 12.0, -52.0, 7.0, 2.0, 0.52)


func _in_cleave_erosion_bite(u: float, frac: float, stage: int) -> bool:
	# Slit erosi memanjang di zona tengah-belakang (frac 0.42..0.85) — Leading edge (frac < 0.30) tetap 100% padat tajam!
	if frac < 0.32:
		return false
	if stage == 0:
		if u > 0.36 and u < 0.54 and frac > 0.52 and frac < 0.78:
			return true
		if u > 0.64 and u < 0.78 and frac > 0.60 and frac < 0.86:
			return true
	elif stage == 1:
		if u > 0.28 and u < 0.50 and frac > 0.44 and frac < 0.78:
			return true
		if u > 0.56 and u < 0.80 and frac > 0.46 and frac < 0.82:
			return true
	else:
		if frac > 0.38 and frac < 0.74:
			return true
	return false


# Lidah gelombang ledakan MIRING KE DEPAN (+32° mengikuti dorongan tebasan, BUKAN pilar tegak 90°!)
# Lengkap dengan lubang erosi di tengahnya agar ringan & berapi-api!
func _draw_angled_surge_plume(add_b: PackedByteArray, base_pt: Vector2, tip_pt: Vector2, base_w: float, warm: bool) -> void:
	var ctrl: Vector2 = base_pt.lerp(tip_pt, 0.5) + Vector2(-8.0, -4.0)
	var steps: int = 84
	for s: int in range(steps + 1):
		var u: float = float(s) / float(steps)
		var inv: float = 1.0 - u
		var pos: Vector2 = inv * inv * base_pt + 2.0 * inv * u * ctrl + u * u * tip_pt
		var tang: Vector2 = (2.0 * inv * (ctrl - base_pt) + 2.0 * u * (tip_pt - ctrl)).normalized()
		var nrm: Vector2 = Vector2(-tang.y, tang.x)
		var hw: float = base_w * pow(1.0 - u, 0.82) * (1.0 + 0.18 * sin(u * 19.0))
		var hi: int = maxi(1, int(roundf(hw)))
		for dx: int in range(-hi, hi + 1):
			var d_norm: float = absf(float(dx)) / maxf(1.0, float(hi))
			# Lubang erosi negatif di tengah lidah gelombang (u 0.32..0.64) agar tidak berat!
			if u > 0.32 and u < 0.64 and dx < 0 and d_norm > 0.20 and d_norm < 0.72:
				continue
			var pt: Vector2 = pos + nrm * float(dx) * 0.85
			var col: int
			if warm:
				col = AD_WHITE if (d_norm <= 0.25 and u < 0.72) else (AD_YELLOW if d_norm <= 0.52 else (AD_ORANGE if d_norm <= 0.78 else AD_CRIMSON))
			else:
				col = AD_WHITE if (d_norm <= 0.25 and u < 0.72) else (AD_CYAN_HOT if d_norm <= 0.55 else (AD_BLUE_VIVID if d_norm <= 0.80 else AD_INDIGO_HI))
			_plot_add(add_b, pt.x, pt.y, col)


# Pita angin melengkung tajam (leading edge rapat + ekor meruncing panjang & terurai)
func _draw_whip_ribbon(add_b: PackedByteArray, p0: Vector2, pc: Vector2, p1: Vector2, max_w: float, warm: bool, hot: bool, bites: int) -> void:
	var steps: int = 72
	for s: int in range(steps + 1):
		var u: float = float(s) / float(steps)  # 0 = ekor tipis panjang, 1 = ujung kepala tajam
		var inv: float = 1.0 - u
		var pos: Vector2 = inv * inv * p0 + 2.0 * inv * u * pc + u * u * p1
		var tang: Vector2 = (2.0 * inv * (pc - p0) + 2.0 * u * (p1 - pc)).normalized()
		var nrm: Vector2 = Vector2(-tang.y, tang.x)
		var env: float = pow(u / 0.76, 1.4) if u <= 0.76 else pow(clampf((1.0 - u) / 0.24, 0.0, 1.0), 0.5)
		var cur_w: float = max_w * env
		var layers: int = maxi(1, int(roundf(cur_w)))
		for li: int in layers:
			var frac: float = float(li) / maxf(1.0, float(layers - 1)) if layers > 1 else 0.0
			# Gigitan erosi negatif di sisi dalam pita besar
			if bites >= 2 and layers >= 3 and frac > 0.45 and u > 0.36 and u < 0.56:
				continue
			if bites >= 3 and layers >= 3 and frac > 0.50 and u > 0.62 and u < 0.74:
				continue
			var pt: Vector2 = pos + nrm * float(li) * 0.88
			var col: int
			if warm:
				if hot and frac <= 0.28 and u > 0.42:
					col = AD_WHITE
				elif frac <= 0.55 and u > 0.25:
					col = AD_YELLOW
				elif u > 0.14:
					col = AD_ORANGE
				else:
					col = AD_CRIMSON
			else:
				if hot and frac <= 0.28 and u > 0.42:
					col = AD_WHITE
				elif frac <= 0.55 and u > 0.25:
					col = AD_CYAN_HOT
				elif u > 0.14:
					col = AD_BLUE_VIVID
				else:
					col = AD_INDIGO_HI
			_plot_add(add_b, pt.x, pt.y, col)


# Gelombang lantai ASIMETRIS (lebih tebal & melesat ke depan kanan +X, terbuka/terputus di belakang!)
func _draw_asymmetric_shock_arc(
	add_b: PackedByteArray,
	ox: float,
	oy: float,
	rx: float,
	ry: float,
	deg_start: float,
	deg_end: float,
	max_w: float,
	warm: bool,
	hot: bool
) -> void:
	var steps: int = 120
	for s: int in range(steps + 1):
		var u: float = float(s) / float(steps)
		var deg_u: float = lerpf(deg_start, deg_end, u)
		# Putus organik 2-3 segmen agar bukan elips kaku penuh!
		if (u > 0.26 and u < 0.31) or (u > 0.66 and u < 0.72):
			continue
		var th: float = deg_to_rad(deg_u)
		var cs: float = cos(th)
		var sn: float = sin(th)
		# Asimetri kuat: sisi depan-kanan (cos > 0) 1.35× lebih tebal & menjulur lebih jauh!
		var fwd_boost: float = lerpf(0.55, 1.35, clampf(cs * 0.5 + 0.5, 0.0, 1.0))
		var rx_eff: float = rx * (1.12 if cs > 0.0 else 0.85)
		var env: float = sin(u * PI) * fwd_boost
		var cur_w: float = max_w * env
		var layers: int = maxi(1, int(roundf(cur_w)))
		var bx: float = ox + rx_eff * cs
		var by: float = oy + ry * sn
		for li: int in layers:
			var frac: float = float(li) / maxf(1.0, float(layers - 1)) if layers > 1 else 0.0
			# Lubang erosi di bagian tengah busur tebal
			if layers >= 4 and li == 2 and ((s / 4) % 3 == 0):
				continue
			var px: float = bx - cs * float(li) * 0.90
			var py: float = by - sn * float(li) * 0.72
			var col: int
			if warm:
				col = AD_WHITE if (hot and li == 0 and cs > -0.1) else (AD_YELLOW if frac < 0.5 else (AD_ORANGE if frac < 0.82 else AD_CRIMSON))
			else:
				col = AD_WHITE if (hot and li == 0 and cs > 0.0) else (AD_CYAN_HOT if frac < 0.5 else (AD_BLUE_VIVID if frac < 0.82 else AD_INDIGO_HI))
			_plot_add(add_b, px, py, col)


# Bintang benturan ASIMETRIS (lengan utama diagonal searah tebasan jauh lebih panjang daripada sisi lain!)
func _draw_diagonal_star(add_b: PackedByteArray, sx: float, sy: float, main_len: int, warm: bool) -> void:
	var c1: int = AD_YELLOW if warm else AD_CYAN_HOT
	var c2: int = AD_ORANGE if warm else AD_BLUE_VIVID
	var c3: int = AD_CRIMSON if warm else AD_INDIGO_HI

	var cr: int = maxi(1, main_len / 5)
	for dy: int in range(-cr - 1, cr + 2):
		for dx: int in range(-cr - 1, cr + 2):
			var md: int = absi(dx) + absi(dy)
			if md <= cr:
				_plot_add(add_b, sx + float(dx), sy + float(dy), AD_WHITE)
			elif md == cr + 1:
				_plot_add(add_b, sx + float(dx), sy + float(dy), c1)

	# 4 lengan asimetris: arah depan-kanan & atas-kanan panjang tajam, kiri/bawah lebih pendek!
	var rays: Array[Array] = [
		[Vector2( 1.0,  0.15).normalized(), float(main_len) * 1.25],
		[Vector2(-0.85,-0.55).normalized(), float(main_len) * 1.10],
		[Vector2( 0.40,-0.92).normalized(), float(main_len) * 0.85],
		[Vector2(-0.30, 0.95).normalized(), float(main_len) * 0.70],
		[Vector2(-1.0, -0.05).normalized(), float(main_len) * 0.60],
		[Vector2( 0.70, 0.70).normalized(), float(main_len) * 0.55],
	]
	for ry: Array in rays:
		var dir: Vector2 = ry[0] as Vector2
		var ln: int = maxi(2, int(roundf(float(ry[1]))))
		for k: int in range(1, ln + 1):
			var frac: float = float(k) / float(ln)
			var c: int = AD_WHITE if frac < 0.42 else (c1 if frac < 0.68 else (c2 if frac < 0.86 else c3))
			_plot_add(add_b, sx + dir.x * float(k), sy + dir.y * float(k), c)


func _draw_ground_fissure(op_b: PackedByteArray, add_b: PackedByteArray, sx: float, sy: float, length: float, heat: int, f: int) -> void:
	var pts: Array[Vector2] = [
		Vector2(0.0, 0.0),
		Vector2(12.0, -1.8),
		Vector2(24.0, 2.4),
		Vector2(38.0, -1.2),
		Vector2(54.0, 2.2),
		Vector2(70.0, -0.8),
		Vector2(90.0, 0.5),
	]
	var steps: int = int(length)
	for k: int in range(steps + 1):
		var u: float = float(k) / maxf(1.0, float(steps))
		var fx: float = sx + float(k)
		var fy: float = sy
		for pi: int in range(pts.size() - 1):
			if float(k) >= pts[pi].x and float(k) <= pts[pi + 1].x:
				var pu: float = (float(k) - pts[pi].x) / maxf(0.01, pts[pi + 1].x - pts[pi].x)
				fy = sy + lerpf(pts[pi].y, pts[pi + 1].y, pu)
				break

		# Pangkal retakan lebar di titik hantam (u < 0.30 -> half_h=3), meruncing tajam jadi ujung retakan jarum!
		var half_h: int = 3 if (u < 0.24 and heat >= 2) else (2 if (u < 0.52 and heat >= 2) else (1 if u < 0.82 else 0))

		for dy_o: int in range(-half_h - 1, half_h + 2):
			var oc: int = OP_CRACK_DEEP if absi(dy_o) <= half_h else OP_SHADOW
			_plot_op(op_b, fx, fy + float(dy_o), oc, true)

		if heat >= 1:
			for dy: int in range(-half_h, half_h + 1):
				var ac: int = AD_EMPTY
				if heat >= 3:
					ac = AD_WHITE if (absi(dy) == 0 and u < 0.62) else (AD_YELLOW if absi(dy) <= 1 and u < 0.80 else AD_ORANGE)
				elif heat == 2:
					ac = AD_YELLOW if (dy == 0 and u < 0.55) else (AD_ORANGE if absi(dy) <= 1 else AD_CRIMSON)
				else:
					if dy == 0 and ((k + f) % 2 == 0):
						ac = AD_CRIMSON if u < 0.55 else AD_PLUM_GLOW
				if ac != AD_EMPTY:
					_plot_add(add_b, fx, fy + float(dy), ac)

		# 3 cabang patahan asimetris (1 BIG di pangkal, 2 MEDIUM ke depan — bukan 5 simetris!)
		if (k == 12 or k == 38 or k == 60) and k < steps - 4:
			var side_dir: float = 1.0 if k == 12 else (-1.0 if k == 38 else 1.0)
			var blen: int = 16 if k == 12 else (11 if k == 38 else 7)
			for bk: int in range(1, blen + 1):
				var bu: float = float(bk) / float(blen)
				var bx: float = fx + float(bk) * 0.92
				var by: float = fy + side_dir * (float(bk) * 0.58 + (1.0 if bk >= blen / 2 else 0.0))
				_plot_op(op_b, bx, by + side_dir, OP_CRACK_DEEP, true)
				_plot_op(op_b, bx, by, OP_SHADOW, true)
				if heat >= 3 and bu < 0.65:
					_plot_add(add_b, bx, by, AD_YELLOW if bu < 0.25 else (AD_ORANGE if bu < 0.50 else AD_CRIMSON))
				elif heat == 2 and bu < 0.48:
					_plot_add(add_b, bx, by, AD_ORANGE if bu < 0.25 else AD_CRIMSON)


# ============================================================================
# HIERARKI DEBU BIG – MEDIUM – SMALL DENGAN LUBANG EROSI (NEGATIVE SPACE)!
# - 1 BIG HERO PLUME (gelombang debu besar menyapu maju ke kanan-depan!)
# - 2 MEDIUM SUPPORTS (asimetris: 1 di sisi belakang-atas, 1 rendah di depan-bawah)
# - TIDAK ADA 6 gumpalan seragam!
# ============================================================================
func _draw_hierarchical_dust(op_b: PackedByteArray, op_f: PackedByteArray, ox: float, age_f: int) -> void:
	var t: float = float(age_f) / 6.0
	var ease_t: float = 1.0 - pow(1.0 - t, 2.4)

	# 1. BIG HERO DUST BILLOW (besar, condong meluncur maju +X ke kanan-depan!)
	var big_pos: Vector2 = Vector2(ox + 16.0, -2.0).lerp(Vector2(ox + 56.0, -10.0), ease_t)
	_draw_carved_dust_billow(op_f, big_pos, 1.85, 0.95, age_f, 17, true)

	# 2. MEDIUM SUPPORT A (lebih kecil, melengkung di belakang-atas celah)
	var med_a: Vector2 = Vector2(ox - 2.0, -4.0).lerp(Vector2(ox - 20.0, -12.0), ease_t)
	_draw_carved_dust_billow(op_b, med_a, 1.05, 0.58, age_f, 31, false)

	# 3. MEDIUM SUPPORT B (pipih rendah menyapu depan-bawah)
	var med_b: Vector2 = Vector2(ox + 8.0, 5.0).lerp(Vector2(ox + 32.0, 12.0), ease_t)
	_draw_carved_dust_billow(op_f, med_b, 1.15, 0.52, age_f, 47, false)


func _draw_carved_dust_billow(dst: PackedByteArray, base_pos: Vector2, sx: float, sy: float, age_f: int, sd: int, is_big: bool) -> void:
	var t: float = float(age_f) / 6.0
	# Bentuk awan miring condong maju ke kanan (+X): puncak tinggi di depan, ekor pipih di belakang!
	var lobes: Array[Array] = [
		[Vector2(-4.5 * sx,  1.2 * sy), 3.6],
		[Vector2( 0.0 * sx, -1.8 * sy), 5.6],
		[Vector2( 4.6 * sx, -0.4 * sy), 4.4],
	]

	if age_f >= 5:
		# Fase akhir: hanya serpihan sabit kecil tipis di tepi atas (ringan & cepat hilang!)
		for li: int in lobes.size():
			if (li + age_f + sd) % 2 == 0:
				continue
			var lb: Vector2 = base_pos + (lobes[li][0] as Vector2) * 1.15
			_plot_op(dst, lb.x - 1.0, lb.y - 1.0, OP_ROCK_MID)
			_plot_op(dst, lb.x,       lb.y - 1.0, OP_DUST_WARM if age_f == 5 else OP_ROCK_MID)
			_plot_op(dst, lb.x + 1.0, lb.y,       OP_SHADOW)
		return

	var growth: float = lerpf(0.65, 1.15, sin(minf(1.0, t * 1.15) * PI * 0.72))
	for li: int in lobes.size():
		var loff: Vector2 = lobes[li][0] as Vector2
		var base_r: float = float(lobes[li][1]) * growth
		var center: Vector2 = base_pos + loff
		var rx_l: float = base_r * sx
		var ry_l: float = base_r * sy
		var ri_x: int = int(ceilf(rx_l)) + 1
		var ri_y: int = int(ceilf(ry_l)) + 1

		for dy: int in range(-ri_y, ri_y + 1):
			for dx: int in range(-ri_x, ri_x + 1):
				var nx: float = float(dx) / maxf(1.0, rx_l)
				var ny: float = float(dy) / maxf(1.0, ry_l)
				var ang: float = atan2(ny, nx)
				var wobble: float = 1.0 + 0.18 * sin(ang * 3.0 + float(sd))
				if nx * nx + ny * ny > wobble * wobble:
					continue
				if age_f == 4 and ((dx + dy + sd) % 2 == 0):
					continue
				var col: int
				if ny < -0.22 and age_f <= 2:
					col = OP_DUST_LIT if age_f <= 1 else OP_DUST_WARM
				elif ny > 0.30:
					col = OP_SHADOW
				else:
					col = OP_DUST_WARM if age_f <= 2 else OP_ROCK_MID
				_plot_op(dst, center.x + float(dx), center.y + float(dy), col)

	# LUBANG EROSI NEGATIF (carved swirling bites) di dalam kepulan debu mulai age_f >= 1!
	if age_f >= 1:
		var bite_scale: float = lerpf(0.45, 1.18, float(age_f - 1) / 3.0)
		_carve_ellipse_op(dst, base_pos.x - 1.5 * sx, base_pos.y + 1.2 * sy, 3.8 * sx * bite_scale, 2.2 * sy * bite_scale, -0.35)
		if is_big and age_f >= 2:
			_carve_ellipse_op(dst, base_pos.x + 3.2 * sx, base_pos.y - 0.5 * sy, 3.2 * sx * bite_scale, 1.8 * sy * bite_scale, 0.25)


# ============================================================================
# HIERARKI BATU: 2 BONGKAHAN TAJAM (MEDIUM) + 5 KERIKIL KECIL (SMALL)
# ============================================================================
func _draw_hierarchical_rocks(op_b: PackedByteArray, op_f: PackedByteArray, ox: float, age_f: int) -> void:
	var dt_f: float = float(age_f) * 0.085
	var grav: float = 470.0
	# [x0, y0, vx, vy, size_px, is_front] — HANYA 2 bongkahan besar + 5 kerikil kecil 1-2 px!
	var rocks: Array[Array] = [
		[14.0, -3.0,  78.0, -180.0, 5, true],   # MEDIUM #1: bongkahan utama melesat tinggi ke depan!
		[ 4.0, -2.0, -38.0, -145.0, 4, false],  # MEDIUM #2: bongkahan sekunder ke belakang-atas
		[22.0, -2.0, 108.0, -150.0, 2, true],   # SMALL kerikil
		[32.0, -1.0,  94.0, -118.0, 2, true],   # SMALL kerikil
		[10.0, -4.0,  46.0, -205.0, 1, false],  # SMALL kerikil
		[28.0, -3.0,  62.0, -135.0, 1, false],  # SMALL kerikil
		[ 2.0, -2.0, -60.0, -115.0, 1, true],   # SMALL kerikil
	]
	for ri: int in rocks.size():
		var rk: Array = rocks[ri]
		var x0: float = float(rk[0])
		var y0: float = float(rk[1])
		var vx: float = float(rk[2])
		var vy: float = float(rk[3])
		var sz: int = int(rk[4])
		var is_front: bool = bool(rk[5])
		var floor_y: float = 5.0 if is_front else -4.0

		var px: float = ox + x0 + vx * dt_f
		var py: float = y0 + vy * dt_f + 0.5 * grav * dt_f * dt_f
		var bounced: bool = false
		if py > floor_y:
			var t_hit: float = (-vy + sqrt(maxf(0.0, vy * vy + 2.0 * grav * (floor_y - y0)))) / grav
			var rem: float = maxf(0.0, dt_f - t_hit)
			var vy_hit: float = vy + grav * t_hit
			px = ox + x0 + vx * t_hit + vx * 0.52 * rem
			py = floor_y + (-vy_hit * 0.32) * rem + 0.5 * grav * rem * rem
			if py > floor_y:
				py = floor_y
			bounced = rem < 0.09

		if age_f >= 6 and sz <= 2:
			continue
		var dst: PackedByteArray = op_f if is_front else op_b
		if sz <= 1:
			_plot_op(dst, px, py, OP_DUST_WARM if age_f <= 3 else OP_ROCK_MID, true)
		elif sz == 2:
			_plot_op(dst, px, py, OP_DUST_WARM, true)
			_plot_op(dst, px + 1.0, py, OP_SHADOW, true)
			_plot_op(dst, px, py + 1.0, OP_ROCK_MID, true)
		else:
			# Bongkahan bersudut tajam (segitiga/poligon berputar asimetris, BUKAN kotak/bola!)
			var r_h: int = sz / 2
			for dy: int in range(-r_h, r_h + 1):
				for dx: int in range(-r_h, r_h + 1):
					# Potong sudut secara berotasi per frame agar siluetnya tajam bergerigi!
					if (dx == r_h and dy == -r_h) or (dx == -r_h and dy == r_h and age_f % 2 == 0) or (dx == r_h and dy == r_h and age_f % 2 == 1):
						continue
					var c_r: int = OP_DUST_LIT if (dx < 0 and dy <= 0 and age_f <= 2) else (OP_DUST_WARM if (dx <= 0 and dy <= 0) else (OP_SHADOW if (dx > 0 or dy > 0) else OP_ROCK_MID))
					_plot_op(dst, px + float(dx), py + float(dy), c_r, true)
		if bounced:
			_plot_op(dst, px - 2.0, floor_y, OP_DUST_WARM)
			_plot_op(dst, px + 2.0, floor_y, OP_DUST_WARM)


# SMALL: Percikan kecepatan tajam 2-warna melesat searah garis aksi (ke kanan-atas!)
func _draw_velocity_sparks(add_b: PackedByteArray, ox: float, oy: float, age_f: int) -> void:
	var dt_f: float = float(age_f) * 0.08
	var sparks: Array[Array] = [
		[ 4.0, -2.0, 145.0, -185.0, true],
		[12.0, -4.0, 175.0, -125.0, true],
		[22.0, -1.0, 115.0, -220.0, false],
		[ 0.0, -3.0, -68.0, -165.0, true],
		[16.0, -2.0, 160.0,  -65.0, false],
		[ 8.0, -5.0,  82.0, -245.0, true],
	]
	for sp: Array in sparks:
		var vx: float = float(sp[2])
		var vy: float = float(sp[3])
		var warm_s: bool = bool(sp[4])
		var sx: float = ox + float(sp[0]) + vx * dt_f
		var sy: float = oy + float(sp[1]) + vy * dt_f + 0.5 * 300.0 * dt_f * dt_f
		var vel: Vector2 = Vector2(vx, vy + 300.0 * dt_f).normalized()
		var ln: int = 6 if age_f <= 1 else (4 if age_f == 2 else 2)
		for k: int in ln:
			var sc: int
			if warm_s:
				sc = AD_WHITE if k == 0 else (AD_YELLOW if k == 1 else (AD_ORANGE if k <= 3 else AD_CRIMSON))
			else:
				sc = AD_WHITE if k == 0 else (AD_CYAN_HOT if k == 1 else (AD_BLUE_VIVID if k <= 3 else AD_INDIGO_HI))
			_plot_add(add_b, sx - vel.x * float(k), sy - vel.y * float(k), sc)


# Additive bloom tipis 1-2 px yang HANYA tumbuh dari tepi luar & tidak menutup lubang erosi tajam!
func _apply_selective_additive_bloom(add_b: PackedByteArray, strong: bool) -> void:
	var pass1: PackedByteArray = add_b.duplicate()
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for y: int in range(3, CELL_H - 3):
		for x: int in range(3, CELL_W - 3):
			var idx: int = y * CELL_W + x
			if pass1[idx] != AD_EMPTY:
				continue
			var best: int = AD_EMPTY
			var filled_n: int = 0
			var has_cool: bool = false
			var has_warm: bool = false
			for d: Vector2i in dirs:
				var nv: int = pass1[(y + d.y) * CELL_W + (x + d.x)]
				if nv != AD_EMPTY:
					filled_n += 1
				if nv >= AD_VIOLET_GLOW and nv <= AD_CYAN_HOT:
					has_cool = true
				elif nv >= AD_PLUM_GLOW and nv <= AD_YELLOW:
					has_warm = true
				if ADD_PRIORITY[nv] > ADD_PRIORITY[best]:
					best = nv
			# Jika dikelilingi >= 3 piksel (berarti lubang erosi kecil di dalam!), JANGAN tutup lubangnya!
			if filled_n >= 3:
				continue
			if best == AD_WHITE:
				if has_cool and not has_warm:
					add_b[idx] = AD_CYAN_HOT if strong else AD_BLUE_VIVID
				else:
					add_b[idx] = AD_ORANGE if strong else AD_CRIMSON
			elif best == AD_YELLOW:
				add_b[idx] = AD_ORANGE if strong else AD_CRIMSON
			elif best == AD_ORANGE:
				add_b[idx] = AD_CRIMSON
			elif best == AD_CRIMSON:
				add_b[idx] = AD_PLUM_GLOW
			elif best == AD_CYAN_HOT:
				add_b[idx] = AD_BLUE_VIVID if strong else AD_INDIGO_HI
			elif best == AD_BLUE_VIVID:
				add_b[idx] = AD_INDIGO_HI
			elif best == AD_INDIGO_HI:
				add_b[idx] = AD_VIOLET_GLOW


func _blit_pal(buf: PackedByteArray, pal: Array[Color], img: Image, ox: int, oy: int) -> void:
	for y: int in CELL_H:
		var ro: int = y * CELL_W
		for x: int in CELL_W:
			var ci: int = buf[ro + x]
			if ci > 0:
				img.set_pixel(ox + x, oy + y, pal[ci])


func _export_previews(
	op_back_list: Array[PackedByteArray],
	op_front_list: Array[PackedByteArray],
	add_list: Array[PackedByteArray]
) -> void:
	var hero_poses: Dictionary = _load_hero_poses()
	DirAccess.make_dir_recursive_absolute(OUT_FRAMES_DIR)

	var cols: int = 6
	var rows: int = 2
	var pad: int = 6
	var sheet: Image = Image.create(pad * 2 + CELL_W * cols, pad * 2 + CELL_H * rows, false, Image.FORMAT_RGBA8)
	sheet.fill(BG_PREVIEW)

	for f: int in FRAME_COUNT:
		var comp: Image = Image.create(CELL_W, CELL_H, false, Image.FORMAT_RGBA8)
		comp.fill(BG_PREVIEW)
		for x: int in CELL_W:
			for y: int in range(FOOT_Y - 12, CELL_H):
				comp.set_pixel(x, y, Color("#2A2244") if y == FOOT_Y - 12 else FLOOR_HINT)

		_blend_normal(comp, op_back_list[f], OPAQUE_PAL)
		var hero_img: Image = hero_poses.get(_pose_for_frame(f), null) as Image
		if hero_img != null:
			var lunge_x: int = -2 if f <= 1 else (6 if f <= 5 else (3 if f <= 8 else 0))
			var jump_y: int = -3 if f == 1 else 0
			_blit_hero(comp, hero_img, CX + lunge_x, FOOT_Y + jump_y)
		_blend_normal(comp, op_front_list[f], OPAQUE_PAL)
		_blend_additive(comp, add_list[f], ADDITIVE_PAL)

		var gx: int = f % cols
		var gy: int = f / cols
		sheet.blit_rect(comp, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(pad + gx * CELL_W, pad + gy * CELL_H))

		var scaled: Image = comp.duplicate()
		scaled.resize(CELL_W * 3, CELL_H * 3, Image.INTERPOLATE_NEAREST)
		scaled.save_png("%s/hm_%02d.png" % [OUT_FRAMES_DIR, f + 1])

	sheet.save_png(OUT_SHEET_PATH)
	print_rich("[color=cyan]Contact sheet Sakuga disimpan: %s[/color]" % OUT_SHEET_PATH)


func _blend_normal(dst: Image, buf: PackedByteArray, pal: Array[Color]) -> void:
	for y: int in CELL_H:
		var ro: int = y * CELL_W
		for x: int in CELL_W:
			var ci: int = buf[ro + x]
			if ci > 0:
				dst.set_pixel(x, y, pal[ci])


func _blend_additive(dst: Image, buf: PackedByteArray, pal: Array[Color]) -> void:
	for y: int in CELL_H:
		var ro: int = y * CELL_W
		for x: int in CELL_W:
			var ci: int = buf[ro + x]
			if ci > 0:
				var src_c: Color = pal[ci]
				var cur_c: Color = dst.get_pixel(x, y)
				dst.set_pixel(x, y, Color(
					minf(1.0, cur_c.r + src_c.r),
					minf(1.0, cur_c.g + src_c.g),
					minf(1.0, cur_c.b + src_c.b),
					1.0
				))


func _pose_for_frame(f: int) -> String:
	if f == 0:
		return "windup_0"
	if f == 1:
		return "windup_1"
	if f == 2:
		return "chop_0"
	if f <= 5:
		return "chop_1"
	if f <= 8:
		return "chop_2"
	return "idle"


func _load_hero_poses() -> Dictionary:
	var out: Dictionary = {}
	var meta_path: String = ProjectSettings.globalize_path("res://assets/rig/hero_arka_v7/anim_meta.json")
	if not FileAccess.file_exists(meta_path):
		return out
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
	if not (parsed is Dictionary):
		return out
	var meta: Dictionary = parsed as Dictionary
	var rects: Array = meta.get("rects", []) as Array
	var packed: Dictionary = meta.get("packed", {}) as Dictionary

	var sheets: Dictionary = {}
	var sheet_names: Array[String] = ["sheet.png", "combat.png", "water.png"]
	for i: int in sheet_names.size():
		var sp: String = ProjectSettings.globalize_path("res://assets/rig/hero_arka_v7/%s" % sheet_names[i])
		if FileAccess.file_exists(sp):
			var im: Image = Image.new()
			if im.load(sp) == OK:
				sheets[i] = im

	var picks: Dictionary = {
		"idle": ["E_idle", 0],
		"windup_0": ["E_windup", 3],
		"windup_1": ["E_windup", 7],
		"chop_0": ["E_chop", 4],
		"chop_1": ["E_chop", 7],
		"chop_2": ["E_chop", 11],
	}
	for k: String in picks.keys():
		var spec: Array = picks[k] as Array
		var seq: Array = packed.get(String(spec[0]), []) as Array
		if seq.is_empty():
			continue
		var fi: int = clampi(int(spec[1]), 0, seq.size() - 1)
		var ridx: int = int(seq[fi])
		if ridx < 0 or ridx >= rects.size():
			continue
		var r: Array = rects[ridx] as Array
		var sidx: int = int(r[0])
		if not sheets.has(sidx):
			continue
		var src_im: Image = sheets[sidx] as Image
		var w: int = int(r[3])
		var h: int = int(r[4])
		var crop: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
		crop.blit_rect(src_im, Rect2i(int(r[1]), int(r[2]), w, h), Vector2i.ZERO)
		out[k] = crop
	return out


func _blit_hero(dst: Image, hero: Image, cx: int, foot_y: int) -> void:
	var ox: int = cx - hero.get_width() / 2
	var oy: int = foot_y - hero.get_height() + 1
	for y: int in hero.get_height():
		for x: int in hero.get_width():
			var c: Color = hero.get_pixel(x, y)
			if c.a > 0.5:
				var dx: int = ox + x
				var dy: int = oy + y
				if dx >= 0 and dx < CELL_W and dy >= 0 and dy < CELL_H:
					dst.set_pixel(dx, dy, c)
