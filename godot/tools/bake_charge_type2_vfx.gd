@tool
extends SceneTree
## Headless Pixel-Art VFX Baker untuk Charge Attack Type 2 (3 Lapis × 8 Frame) — Rev 3.
## Hasil kolaborasi 3 model:
##   - Art Direction & Audit Piksel (Claude Opus 5.5)
##   - Arsitektur Atlas & Integrasi Godot (GPT-6.2 Sol)
##   - Implementasi Pixel Baker & Sculpted Orbit Vortex (Gemini 4 Neon)
##
## Output:
##   - res://assets/art/vfx/vfx_charge_type2.png  (1024×576: 8 kolom × 6 baris Back/Front, sel 128×96, kaki (64,68))
##   - /tmp/vfx_charge_type2_breakdown.png         (lembar 4 baris Composite + L3 + L2 + L1 untuk audit visual)
##   - /tmp/vfx_charge_type2_frames/               (8 frame komposit individual 2× untuk preview animasi HTML)

const OUT_ATLAS_PATH: String = "res://assets/art/vfx/vfx_charge_type2.png"
const OUT_BREAKDOWN_PATH: String = "/tmp/vfx_charge_type2_breakdown.png"
const OUT_FRAMES_DIR: String = "/tmp/vfx_charge_type2_frames"

const CELL_W: int = 128
const CELL_H: int = 96
const CX: int = 64
const FOOT_Y: int = 68
const FRAME_COUNT: int = 8
const ROW_COUNT: int = 6

const ROW_L1_BACK: int = 0
const ROW_L1_FRONT: int = 1
const ROW_L2_BACK: int = 2
const ROW_L2_FRONT: int = 3
const ROW_L3_BACK: int = 4
const ROW_L3_FRONT: int = 5

# Palet 5 warna periwinkle-lavender-es-navy persis referensi pemilik (tanpa #000000, tanpa semi-alpha).
const C_EMPTY: int = 0
const C_INDIGO: int = 1   # #253268 — volume cakram navy & aura dalam
const C_COBALT: int = 2   # #5A6AB4 — badan belakang & bayangan periwinkle
const C_ELEC: int = 3     # #8A90D8 — nada menengah lavender-periwinkle (ciri khas referensi!)
const C_ICE: int = 4      # #C2D8FF — sorotan biru-es terang
const C_WHITE: int = 5    # #FFFFFF — kilatan inti tajam (dijaga <= 10% total piksel opaque)

const PALETTE: Array[Color] = [
	Color(0.0, 0.0, 0.0, 0.0),
	Color("#253268"),
	Color("#5A6AB4"),
	Color("#8A90D8"),
	Color("#C2D8FF"),
	Color("#FFFFFF"),
]

const BG_PREVIEW: Color = Color("#12101D")
const BORDER_PREVIEW: Color = Color("#464266")


func _init() -> void:
	var atlas: Image = Image.create(CELL_W * FRAME_COUNT, CELL_H * ROW_COUNT, false, Image.FORMAT_RGBA8)
	atlas.fill(Color(0.0, 0.0, 0.0, 0.0))

	var total_opaque: int = 0
	var total_white: int = 0
	var l2_widths: Array[int] = []
	var frame_bufs: Array[Array] = []

	for f: int in FRAME_COUNT:
		var row_bufs: Array[PackedByteArray] = []
		for _r: int in ROW_COUNT:
			var buf: PackedByteArray = PackedByteArray()
			buf.resize(CELL_W * CELL_H)
			buf.fill(0)
			row_bufs.append(buf)

		_render_layer1(f, row_bufs[ROW_L1_BACK], row_bufs[ROW_L1_FRONT])
		_render_layer2(f, row_bufs[ROW_L2_BACK], row_bufs[ROW_L2_FRONT])
		_render_layer3(f, row_bufs[ROW_L3_BACK], row_bufs[ROW_L3_FRONT])

		# Volume halo cakram navy (C_INDIGO) agar efek punya bobot 3D tanpa menutup lantai bawah karakter.
		if f >= 2 and f <= 5:
			var halo_rad: int = 2 if (f == 3 or f == 4) else 1
			_apply_navy_volume_halo(row_bufs[ROW_L2_BACK], halo_rad)
			_apply_navy_volume_halo(row_bufs[ROW_L2_FRONT], halo_rad)
			_apply_navy_volume_halo(row_bufs[ROW_L3_BACK], halo_rad)
			_apply_navy_volume_halo(row_bufs[ROW_L3_FRONT], halo_rad)
			_apply_navy_volume_halo(row_bufs[ROW_L1_FRONT], 1)
		elif f == 1 or f == 6:
			_apply_navy_volume_halo(row_bufs[ROW_L2_FRONT], 1)

		var l2_bb: Rect2i = _measure_rows_bbox([row_bufs[ROW_L2_BACK], row_bufs[ROW_L2_FRONT]])
		l2_widths.append(l2_bb.size.x)

		for r: int in ROW_COUNT:
			var rb: PackedByteArray = row_bufs[r]
			for v: int in rb:
				if v > 0:
					total_opaque += 1
					if v == C_WHITE:
						total_white += 1
			_blit_buf_to_image(rb, atlas, f * CELL_W, r * CELL_H)
		frame_bufs.append(row_bufs)

	var abs_atlas: String = ProjectSettings.globalize_path(OUT_ATLAS_PATH)
	var err: Error = atlas.save_png(abs_atlas)
	if err != OK:
		print_rich("[color=red]Gagal menyimpan atlas: %s (err=%d)[/color]" % [abs_atlas, err])
		quit(1)
		return

	var white_pct: float = (float(total_white) / maxf(1.0, float(total_opaque))) * 100.0
	var l2_f6_f5: float = float(l2_widths[5]) / maxf(1.0, float(l2_widths[4]))
	print_rich("[color=green]Berhasil bake atlas Charge Type 2 Rev 3: %s (%dx%d)[/color]" % [abs_atlas, atlas.get_width(), atlas.get_height()])
	print_rich("  Statistik piksel: opaque=%d, white=%d ([b]%.2f%%[/b], target <=10%%) | L2 F6/F5 = %.2f (F5=%d, F6=%d)" % [
		total_opaque, total_white, white_pct, l2_f6_f5, l2_widths[4], l2_widths[5]
	])

	for f: int in FRAME_COUNT:
		var bbox: Rect2i = _measure_rows_bbox(frame_bufs[f])
		var x0: int = bbox.position.x - CX
		var x1: int = bbox.end.x - 1 - CX
		var y0: int = bbox.position.y - FOOT_Y
		var y1: int = bbox.end.y - 1 - FOOT_Y
		print_rich("  F%d bbox: x=[%d..%d] y=[%d..%d] (%dx%d) | L2_w=%d" % [
			f + 1, x0, x1, y0, y1, bbox.size.x, bbox.size.y, l2_widths[f]
		])

	_export_breakdown_and_frames(frame_bufs)
	quit(0)


func _plot_max(buf: PackedByteArray, px: int, py: int, col: int) -> void:
	if px < 2 or px >= CELL_W - 2 or py < 2 or py >= CELL_H - 2:
		return
	var idx: int = py * CELL_W + px
	if col > buf[idx]:
		buf[idx] = col


func _plot_rel(back_buf: PackedByteArray, front_buf: PackedByteArray, is_front: bool, rx_off: float, ry_off: float, col: int) -> void:
	var px: int = CX + int(roundf(rx_off))
	var py: int = FOOT_Y + int(roundf(ry_off))
	_plot_max(front_buf if is_front else back_buf, px, py, col)


func _hash_int(a: int, b: int) -> int:
	var n: int = (a * 73856093) ^ (b * 19349663) ^ 0x5f3759df
	n = ((n >> 13) ^ n) * 1274126177
	return absi((n >> 16) ^ n)


func _ang_diff_deg(a: float, b: float) -> float:
	var d: float = fposmod(a - b + 180.0, 360.0) - 180.0
	return absf(d)


# ============================================================================
# LAYER 1 — GROUND RING (INNER)
# Elips pipih (ry/rx = 0.28), terpecah menjadi 4 busur dengan celah di N, S, & akar duri,
# garis tajam tipis (1 px inti + 1 px rim), bintang N segitiga ke atas terpisah,
# bintang S runcing, sinar E/W panjang, & duri diagonal berkait "⌐".
# ============================================================================
func _render_layer1(f: int, back_buf: PackedByteArray, front_buf: PackedByteArray) -> void:
	var rx_tbl: Array[float] = [14.0, 17.0, 20.0, 23.0, 26.5, 22.0, 17.5, 14.5]
	var ry_tbl: Array[float] = [ 3.9,  4.8,  5.6,  6.4,  7.4,  6.2,  4.9,  4.1]
	var ew_len_tbl: Array[int] = [5, 7, 9, 9, 12, 9, 7, 5]
	var s_arm_tbl: Array[int] = [3, 4, 5, 5, 7, 5, 4, 3]
	var n_tri_tbl: Array[int] = [2, 2, 3, 3, 4, 3, 2, 2]
	var diag_len_tbl: Array[int] = [2, 3, 4, 4, 5, 4, 3, 2]

	var rx: float = rx_tbl[f]
	var ry: float = ry_tbl[f]
	var dim_f: bool = (f == 0 or f == 7)
	var peak_f: bool = (f >= 3 and f <= 5)

	# 1. Empat busur cincin pipih dengan celah di N (270°), S (90°), dan pangkal duri diagonal
	var diag_deg: Array[float] = [38.0, 142.0, 218.0, 322.0]
	var steps: int = 240
	for s: int in steps:
		var deg_t: float = 360.0 * float(s) / float(steps)
		if _ang_diff_deg(deg_t, 90.0) < 9.0 or _ang_diff_deg(deg_t, 270.0) < 9.0:
			continue
		var in_diag_gap: bool = false
		for dd: float in diag_deg:
			var df: float = fposmod(deg_t - dd, 360.0)
			if df >= 0.0 and df < 6.5:
				in_diag_gap = true
				break
		if in_diag_gap:
			continue

		var th: float = deg_to_rad(deg_t)
		var cs: float = cos(th)
		var sn: float = sin(th)
		var is_front: bool = sn >= 0.0
		var seg: int = int(floorf(deg_t / 9.0))
		var jit: float = float((_hash_int(seg, f + 13) % 3) - 1) * (0.45 if peak_f else 0.25)
		var px: float = (rx + jit) * cs
		var py: float = (ry + jit * 0.28) * sn

		var c_core: int
		var c_rim: int
		if dim_f:
			# F1 & F8: nuansa lavender-periwinkle lembut
			c_core = C_ELEC if is_front else C_COBALT
			c_rim = C_COBALT if is_front else C_INDIGO
		elif f == 1 or f == 6:
			c_core = C_ICE if is_front else C_ELEC
			c_rim = C_ELEC if is_front else C_COBALT
		elif f == 2:
			c_core = C_WHITE if (is_front and deg_t >= 55.0 and deg_t <= 125.0) else (C_ICE if is_front else C_ELEC)
			c_rim = C_ELEC if is_front else C_COBALT
		else:
			# F4-F6: garis inti tajam putih 1 px di depan + 1 px rim ice/periwinkle
			c_core = C_WHITE if (is_front and (f == 4 or (deg_t >= 35.0 and deg_t <= 145.0))) else C_ICE
			c_rim = C_ICE if (is_front and f == 4) else (C_ELEC if is_front else C_COBALT)

		_plot_rel(back_buf, front_buf, is_front, px, py, c_core)
		# Maksimal 1 px rim luar agar pita tidak pernah gemuk seperti donat
		if peak_f or (f == 2 and is_front):
			_plot_rel(back_buf, front_buf, is_front, px + cs * 0.95, py + sn * 0.75, c_rim)

	# 2. Bintang N: SEGITIGA KECIL MENGHADAP KE ATAS, terpisah di atas cincin (y = -ry - 1), TANPA lengan ke bawah!
	var nh: int = n_tri_tbl[f]
	var ny_base: int = FOOT_Y - int(roundf(ry)) - 1
	for dy: int in range(0, nh + 1):
		var hw: int = maxi(0, (nh - dy) / 2 if nh <= 2 else (nh - dy) - 1)
		if dy == 0:
			hw = maxi(1, nh - 1)
		elif dy == nh:
			hw = 0
		for dx: int in range(-hw, hw + 1):
			var col_n: int
			if dim_f:
				col_n = C_ELEC if dy <= 1 else C_COBALT
			elif peak_f and dy <= 1 and absi(dx) <= 1:
				col_n = C_WHITE if (f == 4 and dy == 0 and dx == 0) else C_ICE
			else:
				col_n = C_ICE if dy < nh else C_ELEC
			_plot_max(back_buf, CX + dx, ny_base - dy, col_n)

	# 3. Bintang S (depan): bintang berlian tajam di bawah cincin
	var s_arm: int = s_arm_tbl[f]
	var sy_base: int = FOOT_Y + int(roundf(ry))
	var s_hw: int = 2 if f == 4 else 1
	for dy: int in range(-maxi(1, s_arm / 2), s_arm + 1):
		var max_d: float = float(s_arm if dy >= 0 else maxi(1, s_arm / 2))
		var frac: float = absf(float(dy)) / maxf(1.0, max_d)
		var hw: int = int(floorf(float(s_hw) * pow(1.0 - frac, 1.4)))
		for dx: int in range(-hw, hw + 1):
			var col_s: int
			if dim_f:
				col_s = C_ELEC if frac < 0.6 else C_COBALT
			elif frac < 0.35 and (f >= 2 and f <= 5):
				col_s = C_WHITE if (f >= 3 and f <= 5) else C_ICE
			elif frac < 0.78:
				col_s = C_ICE
			else:
				col_s = C_ELEC
			_plot_max(front_buf, CX + dx, sy_base + dy, col_s)
	var sw_len: int = 4 if f == 4 else (3 if peak_f else 2)
	for dx: int in range(1, sw_len + 1):
		var cs_w: int = C_ICE if (dx <= sw_len / 2 and not dim_f) else (C_ELEC if not dim_f else C_COBALT)
		_plot_max(front_buf, CX - dx, sy_base, cs_w)
		_plot_max(front_buf, CX + dx, sy_base, cs_w)

	# 4. Sinar horizontal E & W yang meruncing tajam
	var ew_len: int = ew_len_tbl[f]
	for side: int in [-1, 1]:
		var bx: int = CX + side * int(roundf(rx))
		if peak_f:
			_plot_max(front_buf, bx, FOOT_Y - 1, C_ICE if f == 4 else C_ELEC)
			_plot_max(front_buf, bx, FOOT_Y + 1, C_ICE if f == 4 else C_ELEC)
		for k: int in range(1, ew_len + 1):
			var frac: float = float(k) / float(ew_len)
			var col_ew: int
			if dim_f:
				col_ew = C_ELEC if frac < 0.55 else C_COBALT
			elif frac < 0.35 and peak_f:
				col_ew = C_WHITE
			elif frac < 0.72:
				col_ew = C_ICE
			else:
				col_ew = C_ELEC
			_plot_max(front_buf, bx + side * k, FOOT_Y, col_ew)

	# 5. 4 Duri diagonal berkait "⌐" (2 px mengikuti tangen cincin -> ditekuk keluar 2-5 px searah radial)
	var dlen: int = diag_len_tbl[f]
	for da: float in diag_deg:
		var rad: float = deg_to_rad(da)
		var cs: float = cos(rad)
		var sn: float = sin(rad)
		var is_front: bool = sn >= 0.0
		var tang_v: Vector2 = Vector2(-sn, cs * 0.28).normalized()
		var out_v: Vector2 = Vector2(cs, sn * 0.42).normalized()
		var sx: float = rx * cs
		var sy: float = ry * sn
		# 2 px belokan tangensial sebelum kait keluar
		for tk: int in range(0, 2):
			var ptx: float = sx + tang_v.x * float(tk)
			var pty: float = sy + tang_v.y * float(tk)
			var ct: int = C_ICE if (is_front and not dim_f) else (C_ELEC if is_front else C_COBALT)
			_plot_rel(back_buf, front_buf, is_front, ptx, pty, ct)
		# Kait menonjol keluar dari ujung tangen
		var kx0: float = sx + tang_v.x * 1.6
		var ky0: float = sy + tang_v.y * 1.6
		for k: int in range(1, dlen + 1):
			var frac: float = float(k) / float(dlen)
			var col_k: int
			if dim_f:
				col_k = C_ELEC if frac < 0.5 else C_COBALT
			elif is_front:
				col_k = C_WHITE if (f == 4 and k == 1) else (C_ICE if frac < 0.7 else C_ELEC)
			else:
				col_k = C_ICE if (f == 4 and k <= 2) else (C_ELEC if frac < 0.65 else C_COBALT)
			_plot_rel(back_buf, front_buf, is_front, kx0 + out_v.x * float(k), ky0 + out_v.y * float(k), col_k)


# ============================================================================
# LAYER 2 — PRESSURE RING (MID)
# Fragmen kilat putus-putus bergerigi + helai ganda berpilin + echo datar bertingkat
# (gulungan pegas horizontal, BUKAN tanduk/mangkuk) + F6 >= F5 lebar sesuai referensi!
# ============================================================================
func _render_layer2(f: int, back_buf: PackedByteArray, front_buf: PackedByteArray) -> void:
	# F6 sedikit lebih lebar dari F5 (rasio F6/F5 >= 1.0 sesuai pengukuran referensi!)
	var rx_tbl: Array[float] = [32.0, 37.0, 43.0, 45.0, 49.0, 51.0, 38.0, 33.0]
	var aspect: float = 0.30
	var rx: float = rx_tbl[f]
	var ry: float = rx * aspect
	var spin_deg: float = float(f) * 22.5

	if f == 0 or f == 7:
		# F1 & F8: fragmen busur lavender-periwinkle tipis putus-putus yang lebarnya cocok F1 ≈ 2.5H
		_draw_crackling_ring(back_buf, front_buf, 0.0, rx, ry, 0.0, 360.0, 1.0, spin_deg, 23.0, 14.0, f, false)
		return

	if f == 1 or f == 6:
		# F2 & F7: cincin periwinkle-ice putus-putus + mahkota duri luar tipis + busur belakang tersambung halus
		_draw_crackling_ring(back_buf, front_buf, 0.0, rx, ry, 0.0, 360.0, 1.8, spin_deg, 28.0, 21.0, f, true)
		var spikes_f2: Array[float] = [0.0, 34.0, 74.0, 108.0, 146.0, 180.0, 222.0, 318.0]
		for sa: float in spikes_f2:
			var rad: float = deg_to_rad(sa)
			var cs: float = cos(rad)
			var sn: float = sin(rad)
			var is_front: bool = sn >= 0.0
			var dv: Vector2 = Vector2(cs, sn * 0.36).normalized()
			var slen: int = 4 if (sa == 0.0 or sa == 180.0 or (sa >= 30.0 and sa <= 150.0)) else 3
			for k: int in range(1, slen + 1):
				var c_sp: int = C_ICE if (k <= 2 and is_front) else (C_ELEC if is_front else C_COBALT)
				_plot_rel(back_buf, front_buf, is_front, rx * cs + dv.x * float(k), ry * sn + dv.y * float(k), c_sp)
		return

	# F3, F4, F5, F6: Fragmen kilat bergerigi + helai kedua berpilin + cakram navy lantai + echo datar!
	var main_w: float = 2.2 if (f == 2 or f == 5) else (2.6 if f == 3 else 3.0)

	# 1. Cakram volume navy (C_INDIGO 3 px) di luar busur depan lantai (memberi bobot visual seperti referensi!)
	for dr: int in range(2, 5):
		var d_rx: float = rx + float(dr)
		var d_ry: float = ry + float(dr) * 0.65
		var steps_d: int = 120
		for sd: int in range(steps_d + 1):
			var deg_d: float = lerpf(15.0, 165.0, float(sd) / float(steps_d))
			if fposmod(deg_d + spin_deg * 0.7, 32.0) < 26.0:
				var th_d: float = deg_to_rad(deg_d)
				_plot_rel(back_buf, front_buf, true, d_rx * cos(th_d), d_ry * sin(th_d), C_INDIGO)

	# 2. Helai utama cincin kilat bergerigi (putus-putus period 23° / isi 17°)
	_draw_crackling_ring(back_buf, front_buf, 0.0, rx, ry, 0.0, 360.0, main_w, spin_deg, 23.0, 17.5, f, true)

	# 3. Helai kedua sejajar berpilin di rx - 3.5 (fase dash digeser 11° agar saling mengisi seperti pusaran!)
	var in_rx: float = rx - 3.5
	var in_ry: float = in_rx * aspect
	_draw_crackling_ring(back_buf, front_buf, 0.0, in_rx, in_ry, 18.0, 162.0, maxf(1.4, main_w - 0.8), spin_deg + 11.0, 23.0, 16.0, f, true)
	if f == 3 or f == 4:
		# Pusaran dalam tambahan berlawanan arah di F4-F5
		_draw_crackling_ring(back_buf, front_buf, 0.0, rx - 7.5, (rx - 7.5) * aspect, 15.0, 165.0, 1.5, -spin_deg * 1.2 + 5.0, 26.0, 16.0, f, true)
		_draw_crackling_ring(back_buf, front_buf, 0.0, rx - 6.0, (rx - 6.0) * aspect, 195.0, 345.0, 1.2, spin_deg + 14.0, 28.0, 17.0, f, false)

	# 4. Echo datar bertingkat (maks 2 tingkat di F5 dengan tingkat teratas lebih lembut agar tidak seperti kue bertingkat!)
	if f == 3:
		_draw_flat_echo_ellipse(back_buf, front_buf, -11.0, rx * 0.88, rx * 0.88 * 0.27, 170.0, 370.0, 1.6, spin_deg + 18.0, f, false)
	elif f == 4:
		# Tingkat 1 echo datar (-15 px, rx*0.90) — tegas & bercahaya
		_draw_flat_echo_ellipse(back_buf, front_buf, -15.0, rx * 0.90, rx * 0.90 * 0.27, 162.0, 378.0, 2.2, spin_deg + 12.0, f, false)
		# Tingkat 2 echo atas (-25 px, rx*0.72) — lebih tipis & redup untuk rasa gerak memudar ke atas
		_draw_flat_echo_ellipse(back_buf, front_buf, -25.0, rx * 0.72, rx * 0.72 * 0.26, 198.0, 342.0, 1.3, spin_deg + 34.0, f, true)
	elif f == 5:
		# F6: satu gema tipis melebar yang mulai surut
		_draw_flat_echo_ellipse(back_buf, front_buf, -8.0, rx * 0.92, rx * 0.92 * 0.27, 175.0, 365.0, 1.3, spin_deg + 24.0, f, true)


func _draw_crackling_ring(
	back_buf: PackedByteArray,
	front_buf: PackedByteArray,
	yc: float,
	rx: float,
	ry: float,
	deg_start: float,
	deg_end: float,
	max_w: float,
	spin_deg: float,
	period: float,
	fill_deg: float,
	f: int,
	allow_bolts: bool
) -> void:
	var span: float = absf(deg_end - deg_start)
	var steps: int = maxi(120, int(ceilf(span * rx * 0.045)))
	var dim_f: bool = (f == 0 or f == 7)

	for s: int in range(steps + 1):
		var deg_u: float = lerpf(deg_start, deg_end, float(s) / float(steps))
		var rot_d: float = fposmod(deg_u + spin_deg, 360.0)
		var mod_p: float = fposmod(rot_d, period)
		if mod_p > fill_deg:
			continue

		var dash_u: float = mod_p / maxf(1.0, fill_deg)
		var dash_env: float = sin(dash_u * PI)
		var th: float = deg_to_rad(deg_u)
		var cs: float = cos(th)
		var sn: float = sin(th)
		var is_front: bool = sn >= 0.0

		# Gerigi kilat bertangga (BUKAN sinus mulus)
		var seg: int = int(floorf(deg_u / 7.0))
		var jag: float = float((_hash_int(seg, f + 5) % 3) - 1) * (1.2 if (f >= 2 and f <= 5) else 0.5)
		var bx: float = (rx + jag) * cs
		var by: float = yc + (ry + jag * 0.32) * sn

		# C_WHITE hanya muncul pada ~30% segmen "bolt" agar putih tetap tajam & eksklusif (<= 10%)
		var is_bolt: bool = allow_bolts and is_front and ((_hash_int(seg + 19, f + 7) % 10) < 3) and (f >= 2 and f <= 5)
		var cur_w: float = max_w * lerpf(0.65, 1.08, dash_env) * (1.0 if is_front else 0.65)
		var layers: int = maxi(1, int(roundf(cur_w)))

		var in_x: float = -cs
		var in_y: float = -sn * (ry / maxf(1.0, rx))
		var il: float = sqrt(in_x * in_x + in_y * in_y)
		if il > 0.001:
			in_x /= il
			in_y /= il

		for li: int in layers:
			var px: float = bx + in_x * float(li) * 0.92
			var py: float = by + in_y * float(li) * 0.85
			var col: int
			if dim_f:
				col = C_ELEC if (is_front and dash_env > 0.4) else (C_COBALT if is_front else C_INDIGO)
			elif not is_front:
				if f == 4 and li == 0 and dash_env > 0.65:
					col = C_ELEC
				elif li == 0:
					col = C_COBALT
				else:
					col = C_INDIGO
			else:
				if is_bolt and li == layers / 2 and dash_env > 0.35:
					col = C_WHITE
				elif li == 0 and layers >= 2:
					col = C_ELEC if (dash_env > 0.25) else C_COBALT
				elif li == layers - 1 and layers >= 3:
					col = C_COBALT if f == 2 else C_ELEC
				else:
					col = C_ICE if (f >= 2 and f <= 5 and dash_env > 0.32) else C_ELEC
			_plot_rel(back_buf, front_buf, is_front, px, py, col)


func _draw_flat_echo_ellipse(
	back_buf: PackedByteArray,
	front_buf: PackedByteArray,
	yc: float,
	rx: float,
	ry: float,
	deg_start: float,
	deg_end: float,
	max_w: float,
	spin_deg: float,
	f: int,
	soft_fade: bool = false
) -> void:
	var steps: int = 120
	for s: int in range(steps + 1):
		var u: float = float(s) / float(steps)
		var deg_u: float = lerpf(deg_start, deg_end, u)
		# Putus tipis organik di punggung belakang agar terasa seperti gulungan pegas angin
		var mod_e: float = fposmod(deg_u + spin_deg, 54.0)
		if mod_e > (36.0 if soft_fade else 44.0):
			continue
		var th: float = deg_to_rad(deg_u)
		var cs: float = cos(th)
		var sn: float = sin(th)
		var is_front: bool = sn >= 0.0
		var end_env: float = sin(u * PI)
		var seg: int = int(floorf(deg_u / 8.0))
		var jag: float = float((_hash_int(seg, f + 41) % 3) - 1) * 0.65
		var bx: float = (rx + jag) * cs
		var by: float = yc + (ry + jag * 0.25) * sn

		# Lindungi area wajah/dada karakter dari garis echo depan
		if is_front and absf(bx) < 13.0 and by >= -36.0 and by <= -10.0:
			continue

		var layers: int = maxi(1, int(roundf(max_w * pow(end_env, 0.5))))
		for li: int in layers:
			var px: float = bx - cs * float(li) * 0.85
			var py: float = by - sn * float(li) * 0.65
			var col: int
			if soft_fade:
				col = C_COBALT if (li == 0 and end_env > 0.45) else C_INDIGO
			elif is_front or (f == 4 and absf(cs) > 0.72 and end_env > 0.45):
				col = C_WHITE if (f == 4 and li == 0 and absf(cs) > 0.86 and end_env > 0.55) else (C_ICE if li == 0 else C_ELEC)
			else:
				col = C_ELEC if (f == 4 and li == 0 and end_env > 0.5) else (C_COBALT if li == 0 else C_INDIGO)
			_plot_rel(back_buf, front_buf, is_front, px, py, col)


# ============================================================================
# LAYER 3 — WIND SHARDS (OUTER)
# Dibangun ulang 100% sebagai ORBIT ELIPS HORIZONTAL bertingkat (ry = rx * 0.38)
# dengan kepala sabit koma berkait tajam ("ↄ") & asimetri berat-kiri + kait kanan-atas!
# ============================================================================
func _render_layer3(f: int, back_buf: PackedByteArray, front_buf: PackedByteArray) -> void:
	match f:
		0:
			# F1: orbit rendah sangat tipis & lebar (±45 px) bernuansa lavender-periwinkle
			_draw_orbit_shard(back_buf, front_buf,  2.0, 45.0, 0.35, 130.0, 198.0, 1.4, 1, false, f)
			_draw_orbit_shard(back_buf, front_buf,  2.0, 44.0, 0.35, 330.0, 395.0, 1.4, 1, false, f)
			_draw_orbit_shard(back_buf, front_buf, -4.0, 40.0, 0.34, 215.0, 275.0, 1.0, 0, false, f)

		1:
			# F2: orbit mulai naik ke tingkat rendah & menengah rendah (berputar searah +θ)
			_draw_orbit_shard(back_buf, front_buf, -10.0, 46.0, 0.37, 150.0, 222.0, 2.4, 2, true, f)
			_draw_orbit_shard(back_buf, front_buf,   2.0, 48.0, 0.36, 335.0, 405.0, 2.2, 2, false, f)
			_draw_orbit_shard(back_buf, front_buf,   4.0, 44.0, 0.35,  45.0, 125.0, 1.3, 1, false, f)
			_draw_orbit_shard(back_buf, front_buf, -12.0, 42.0, 0.36, 280.0, 340.0, 1.5, 1, false, f)

		2:
			# F3: sabit kiri mulai menebal & menyala, mulai muncul sabit tinggi pertama di atas-kiri!
			_draw_orbit_shard(back_buf, front_buf, -16.0, 50.0, 0.38, 145.0, 218.0, 3.6, 3, true, f)
			_draw_orbit_shard(back_buf, front_buf, -34.0, 36.0, 0.38, 220.0, 285.0, 2.4, 3, true, f)
			_draw_orbit_shard(back_buf, front_buf,  -4.0, 52.0, 0.36, 325.0, 395.0, 2.6, 2, true, f)
			_draw_orbit_shard(back_buf, front_buf,   4.0, 46.0, 0.35,  30.0, 130.0, 1.4, 1, false, f)
			_draw_orbit_shard(back_buf, front_buf, -18.0, 44.0, 0.36, 260.0, 330.0, 1.8, 1, false, f)

		3:
			# F4: 3 tingkat orbit horizontal jelas! Berat kiri mulai dominan + kait tinggi kanan-atas muncul
			_draw_orbit_shard(back_buf, front_buf, -20.0, 52.0, 0.38, 142.0, 216.0, 4.6, 4, true, f)
			_draw_orbit_shard(back_buf, front_buf, -40.0, 36.0, 0.38, 275.0, 345.0, 3.2, 4, true, f)
			_draw_orbit_shard(back_buf, front_buf,   0.0, 54.0, 0.36, 325.0, 392.0, 3.0, 3, true, f)
			_draw_orbit_shard(back_buf, front_buf, -24.0, 46.0, 0.37, 225.0, 298.0, 2.2, 2, false, f)
			_draw_orbit_shard(back_buf, front_buf, -32.0, 42.0, 0.37, 170.0, 232.0, 2.0, 2, false, f)
			_draw_orbit_shard(back_buf, front_buf,   4.0, 50.0, 0.35,  35.0, 135.0, 1.5, 1, false, f)

		4:
			# F5 PEAK!! Persis siluet 3 tingkat orbit horizontal asimetris pada referensi:
			# 1. Kiri utama (tingkat tengah yc=-22, rx=48): sabit koma gemuk & paling dominan!
			_draw_orbit_shard(back_buf, front_buf, -22.0, 48.0, 0.38, 140.0, 215.0, 5.5, 5, true, f)
			# 2. Kait kanan-atas (tingkat tinggi yc=-46, rx=34): sabit berkait tinggi di atas kepala kanan!
			_draw_orbit_shard(back_buf, front_buf, -46.0, 34.0, 0.38, 290.0, 355.0, 4.0, 5, true, f)
			# 3. Kanan-bawah (tingkat rendah yc=+2, rx=55): sapuan angin kanan asimetris lebih ringan dari kiri
			_draw_orbit_shard(back_buf, front_buf,   2.0, 55.0, 0.36, 325.0, 390.0, 3.2, 3, true, f)
			# 4. Busur belakang di balik kepala terpecah jadi 2 serpihan pendek dinamis (bukan 1 garis panjang)
			_draw_orbit_shard(back_buf, front_buf, -22.0, 48.0, 0.38, 224.0, 256.0, 2.2, 2, false, f)
			_draw_orbit_shard(back_buf, front_buf, -22.0, 48.0, 0.38, 272.0, 304.0, 2.0, 2, false, f)
			# 5. Sabit luar-kiri rendah (memperlebar siluet puncak ke ±57..59 px)
			_draw_orbit_shard(back_buf, front_buf,   2.0, 57.0, 0.35, 132.0, 184.0, 3.4, 4, true, f)
			# 6. Sabit mahkota tipis kiri-atas (keseimbangan asimetris halus, lebih redup dari kait kanan-atas)
			_draw_orbit_shard(back_buf, front_buf, -42.0, 38.0, 0.38, 198.0, 244.0, 2.2, 2, false, f)
			# 7. Sabit depan-bawah redup terpecah jadi 2 segmen pendek (tier 1 — bebas batang datar!)
			_draw_orbit_shard(back_buf, front_buf,   4.0, 54.0, 0.35,  38.0,  78.0, 1.5, 1, false, f)
			_draw_orbit_shard(back_buf, front_buf,   4.0, 54.0, 0.35, 100.0, 136.0, 1.5, 1, false, f)
			# 8. 2 serpihan angin horizontal melayang tipis (sudut datar agar tidak jadi pil vertikal!)
			_draw_orbit_shard(back_buf, front_buf, -38.0, 44.0, 0.36, 205.0, 238.0, 1.5, 3, false, f)
			_draw_orbit_shard(back_buf, front_buf, -32.0, 48.0, 0.36, 305.0, 336.0, 1.5, 3, false, f)

		5:
			# F6: dua tingkat orbit horizontal lebar yang mulai melandai (menjaga lebar impresif!)
			_draw_orbit_shard(back_buf, front_buf, -18.0, 52.0, 0.37, 148.0, 218.0, 3.8, 3, true, f)
			_draw_orbit_shard(back_buf, front_buf,  -2.0, 54.0, 0.35, 330.0, 398.0, 3.0, 3, true, f)
			_draw_orbit_shard(back_buf, front_buf, -32.0, 40.0, 0.38, 225.0, 305.0, 2.2, 2, false, f)
			_draw_orbit_shard(back_buf, front_buf, -16.0, 48.0, 0.36, 295.0, 352.0, 2.2, 2, false, f)
			_draw_orbit_shard(back_buf, front_buf,   4.0, 50.0, 0.35,  42.0, 132.0, 1.4, 1, false, f)

		6:
			# F7: orbit menyusut & menipis tenang di kiri-tengah & kanan-bawah
			_draw_orbit_shard(back_buf, front_buf, -12.0, 48.0, 0.37, 152.0, 215.0, 2.6, 2, true, f)
			_draw_orbit_shard(back_buf, front_buf,   1.0, 49.0, 0.35, 332.0, 398.0, 2.4, 2, false, f)
			_draw_orbit_shard(back_buf, front_buf, -20.0, 42.0, 0.36, 235.0, 295.0, 1.5, 1, false, f)
			_draw_orbit_shard(back_buf, front_buf,   3.0, 45.0, 0.35,  50.0, 122.0, 1.2, 1, false, f)

		7:
			# F8: serpihan orbit rendah lavender tenang, menyambung mulus ke F1!
			_draw_orbit_shard(back_buf, front_buf,  -4.0, 46.0, 0.36, 140.0, 204.0, 1.6, 1, false, f)
			_draw_orbit_shard(back_buf, front_buf,   2.0, 45.0, 0.35, 334.0, 396.0, 1.6, 1, false, f)
			_draw_orbit_shard(back_buf, front_buf, -10.0, 41.0, 0.35, 222.0, 282.0, 1.2, 0, false, f)


## Menggambar 1 helai sabit angin sepanjang orbit elips HORIZONTAL (rx*cos θ, yc + ry*sin θ).
## Kepala sabit gemuk di u=0.80 dan menekuk 2-3 px ke dalam seperti koma ("ↄ") pada 15% terakhir!
func _draw_orbit_shard(
	back_buf: PackedByteArray,
	front_buf: PackedByteArray,
	yc: float,
	rx: float,
	aspect_y: float,
	deg_a: float,
	deg_b: float,
	max_w: float,
	tier: int,
	hooked_head: bool,
	f: int
) -> void:
	var ry: float = rx * aspect_y
	var span: float = absf(deg_b - deg_a)
	var steps: int = maxi(48, int(ceilf(span * rx * 0.055)))

	for s: int in range(steps + 1):
		var u: float = float(s) / float(steps)  # 0 = ekor tipis panjang, 0.80 = kepala gemuk, 1 = ujung kait
		var deg_u: float = lerpf(deg_a, deg_b, u)
		var th: float = deg_to_rad(deg_u)
		var cs: float = cos(th)
		var sn: float = sin(th)
		var is_front: bool = sn >= 0.0

		# Arah ke dalam pusat elips (untuk ketebalan & kait koma di ujung kepala)
		var in_x: float = -cs
		var in_y: float = -sn * (ry / maxf(1.0, rx))
		var il: float = sqrt(in_x * in_x + in_y * in_y)
		if il > 0.001:
			in_x /= il
			in_y /= il

		# Tekukan kait koma ("ↄ") 2-3 px ke arah dalam pada 15% terakhir menuju kepala
		var hook_in: float = 0.0
		if hooked_head and u > 0.84:
			var hu: float = (u - 0.84) / 0.16
			hook_in = pow(hu, 1.5) * (3.0 if max_w >= 4.0 else 2.2)

		var bx: float = rx * cs + in_x * hook_in
		var by: float = yc + ry * sn + in_y * hook_in

		# ATURAN WAJAH: lindungi area wajah & dada Arka (|x| < 14, y in -36..-12) pada segmen depan tengah/tinggi!
		if is_front and absf(bx) < 14.0 and by >= -36.0 and by <= -12.0:
			continue

		# Profil ketebalan koma asimetris: ekor runcing panjang -> puncak gemuk di u=0.80 -> ujung tajam pow(1-u, 0.45)
		var env: float
		if u <= 0.80:
			env = pow(u / 0.80, 1.25)
		else:
			env = pow(clampf((1.0 - u) / 0.20, 0.0, 1.0), 0.45)

		var cur_w: float = max_w * env
		if cur_w < 0.35:
			continue

		var layers: int = maxi(1, int(ceilf(cur_w)))
		for li: int in layers:
			var frac_w: float = float(li) / maxf(1.0, float(layers - 1)) if layers > 1 else 0.0
			var px: float = bx + in_x * float(li) * 0.88
			var py: float = by + in_y * float(li) * 0.80
			if is_front and absf(px) < 14.0 and py >= -36.0 and py <= -12.0:
				continue
			var col: int = _orbit_shard_color(is_front, tier, u, frac_w, li, f)
			_plot_rel(back_buf, front_buf, is_front, px, py, col)

		# Serat ekor tipis (trailing wisp 1 px) sejajar di belakang ekor utama pada sabit besar
		if max_w >= 4.0 and u > 0.08 and u < 0.48 and (s % 2 == 0):
			var wx: float = bx - in_x * 2.2
			var wy: float = by - in_y * 1.8
			_plot_rel(back_buf, front_buf, is_front, wx, wy, C_COBALT if is_front else C_INDIGO)


func _orbit_shard_color(is_front: bool, tier: int, u: float, frac_w: float, li: int, f: int) -> int:
	if tier <= 0:
		return C_INDIGO
	if tier == 1:
		# Frame redup F1/F8 & busur bawah depan memakai periwinkle/cobalt lembut (TIDAK putih!)
		if is_front:
			return C_ELEC if (u > 0.45 and li == 0) else (C_COBALT if u > 0.22 else C_INDIGO)
		return C_COBALT if u > 0.60 else C_INDIGO

	if tier == 2:
		if is_front:
			return C_ICE if (u > 0.65 and li == 0) else (C_ELEC if u > 0.32 and frac_w < 0.65 else C_COBALT)
		return C_ELEC if (u > 0.62 and li == 0 and f >= 3 and f <= 5) else (C_COBALT if u > 0.30 else C_INDIGO)

	if tier == 3:
		if is_front:
			if u > 0.62 and u < 0.90 and frac_w <= 0.22:
				return C_WHITE if f >= 3 and f <= 5 else C_ICE
			if u > 0.38 and frac_w <= 0.65:
				return C_ICE
			return C_ELEC if u > 0.18 else C_COBALT
		else:
			if u > 0.65 and li == 0:
				return C_ICE
			return C_ELEC if u > 0.35 and frac_w < 0.55 else C_COBALT

	# Tier 4-5 (Puncak F4-F5): C_WHITE ketat HANYA di kepala sabit (frac_w <= 0.25 & 0.55 < u < 0.90)!
	if u > 0.55 and u < 0.90 and frac_w <= 0.25:
		return C_WHITE
	if u > 0.34 and frac_w <= 0.62:
		return C_ICE
	if u > 0.16 and frac_w <= 0.85:
		return C_ELEC
	return C_COBALT


# Memperluas aura cakram navy (C_INDIGO) selebar `rad` piksel di sekeliling piksel ICE/WHITE
# sehingga memberi kesan volume gelap bercahaya persis referensi tanpa blur/semi-alpha!
func _apply_navy_volume_halo(buf: PackedByteArray, rad: int) -> void:
	var copy: PackedByteArray = buf.duplicate()
	var r2: int = rad * rad + 1
	for y: int in range(3, CELL_H - 3):
		for x: int in range(3, CELL_W - 3):
			var idx: int = y * CELL_W + x
			if copy[idx] != C_EMPTY:
				continue
			var near_bright: bool = false
			for dy: int in range(-rad, rad + 1):
				var ny: int = y + dy
				if ny < 2 or ny >= CELL_H - 2:
					continue
				for dx: int in range(-rad, rad + 1):
					if dx * dx + dy * dy > r2:
						continue
					var nx: int = x + dx
					if nx < 2 or nx >= CELL_W - 2:
						continue
					if copy[ny * CELL_W + nx] >= C_ICE:
						near_bright = true
						break
				if near_bright:
					break
			if near_bright:
				buf[idx] = C_INDIGO


func _blit_buf_to_image(buf: PackedByteArray, img: Image, ox: int, oy: int) -> void:
	for y: int in CELL_H:
		var row_off: int = y * CELL_W
		for x: int in CELL_W:
			var ci: int = buf[row_off + x]
			if ci > 0:
				img.set_pixel(ox + x, oy + y, PALETTE[ci])


func _measure_rows_bbox(bufs: Array) -> Rect2i:
	var min_x: int = CELL_W
	var min_y: int = CELL_H
	var max_x: int = -1
	var max_y: int = -1
	for b_var: Variant in bufs:
		var buf: PackedByteArray = b_var as PackedByteArray
		for y: int in CELL_H:
			var ro: int = y * CELL_W
			for x: int in CELL_W:
				if buf[ro + x] > 0:
					if x < min_x:
						min_x = x
					if x > max_x:
						max_x = x
					if y < min_y:
						min_y = y
					if y > max_y:
						max_y = y
	if max_x < min_x:
		return Rect2i(CX, FOOT_Y, 0, 0)
	return Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1)


func _export_breakdown_and_frames(frame_bufs: Array[Array]) -> void:
	var hero_img: Image = _load_hero_idle_sprite()

	var pad_x: int = 8
	var row_h: int = CELL_H + 12
	var out_w: int = pad_x * 2 + CELL_W * FRAME_COUNT
	var out_h: int = pad_x * 2 + row_h * 4
	var sheet: Image = Image.create(out_w, out_h, false, Image.FORMAT_RGBA8)
	sheet.fill(BG_PREVIEW)

	for row_i: int in 4:
		var ry_top: int = pad_x + row_i * row_h
		for x: int in range(pad_x, out_w - pad_x):
			sheet.set_pixel(x, ry_top, BORDER_PREVIEW)
			sheet.set_pixel(x, ry_top + row_h - 4, BORDER_PREVIEW)
		for f: int in range(1, FRAME_COUNT):
			var vx: int = pad_x + f * CELL_W
			for y: int in range(ry_top, ry_top + row_h - 4):
				sheet.set_pixel(vx, y, Color("#242138"))

	DirAccess.make_dir_recursive_absolute(OUT_FRAMES_DIR)

	for f: int in FRAME_COUNT:
		var row_bufs: Array = frame_bufs[f]
		var cx_off: int = pad_x + f * CELL_W

		# Baris 0: Composite (Back -> Hero Arka -> Front)
		var comp: Image = Image.create(CELL_W, CELL_H, false, Image.FORMAT_RGBA8)
		comp.fill(BG_PREVIEW)
		_blend_buf_brightest(comp, row_bufs[ROW_L3_BACK])
		_blend_buf_brightest(comp, row_bufs[ROW_L2_BACK])
		_blend_buf_brightest(comp, row_bufs[ROW_L1_BACK])
		if hero_img != null:
			_blit_hero_at_foot(comp, hero_img, CX, FOOT_Y)
		_blend_buf_brightest(comp, row_bufs[ROW_L1_FRONT])
		_blend_buf_brightest(comp, row_bufs[ROW_L2_FRONT])
		_blend_buf_brightest(comp, row_bufs[ROW_L3_FRONT])
		sheet.blit_rect(comp, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(cx_off, pad_x + 2))

		var comp2x: Image = comp.duplicate()
		comp2x.resize(CELL_W * 2, CELL_H * 2, Image.INTERPOLATE_NEAREST)
		comp2x.save_png("%s/comp_f%d.png" % [OUT_FRAMES_DIR, f + 1])

		# Baris 1: Layer 3 — Wind Shards (Outer)
		var l3_img: Image = Image.create(CELL_W, CELL_H, false, Image.FORMAT_RGBA8)
		l3_img.fill(BG_PREVIEW)
		_blend_buf_brightest(l3_img, row_bufs[ROW_L3_BACK])
		_blend_buf_brightest(l3_img, row_bufs[ROW_L3_FRONT])
		sheet.blit_rect(l3_img, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(cx_off, pad_x + row_h + 2))

		# Baris 2: Layer 2 — Pressure Ring (Mid)
		var l2_img: Image = Image.create(CELL_W, CELL_H, false, Image.FORMAT_RGBA8)
		l2_img.fill(BG_PREVIEW)
		_blend_buf_brightest(l2_img, row_bufs[ROW_L2_BACK])
		_blend_buf_brightest(l2_img, row_bufs[ROW_L2_FRONT])
		sheet.blit_rect(l2_img, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(cx_off, pad_x + row_h * 2 + 2))

		# Baris 3: Layer 1 — Ground Ring (Inner)
		var l1_img: Image = Image.create(CELL_W, CELL_H, false, Image.FORMAT_RGBA8)
		l1_img.fill(BG_PREVIEW)
		_blend_buf_brightest(l1_img, row_bufs[ROW_L1_BACK])
		_blend_buf_brightest(l1_img, row_bufs[ROW_L1_FRONT])
		sheet.blit_rect(l1_img, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(cx_off, pad_x + row_h * 3 + 2))

	sheet.save_png(OUT_BREAKDOWN_PATH)
	print_rich("[color=cyan]Breakdown audit Rev 3 disimpan: %s (%dx%d)[/color]" % [OUT_BREAKDOWN_PATH, sheet.get_width(), sheet.get_height()])


func _blend_buf_brightest(dst: Image, buf: PackedByteArray) -> void:
	for y: int in CELL_H:
		var ro: int = y * CELL_W
		for x: int in CELL_W:
			var ci: int = buf[ro + x]
			if ci > 0:
				var src_c: Color = PALETTE[ci]
				var cur_c: Color = dst.get_pixel(x, y)
				if cur_c == BG_PREVIEW or src_c.get_luminance() >= cur_c.get_luminance():
					dst.set_pixel(x, y, src_c)


func _load_hero_idle_sprite() -> Image:
	var meta_path: String = ProjectSettings.globalize_path("res://assets/rig/hero_arka_v7/anim_meta.json")
	var sheet_path: String = ProjectSettings.globalize_path("res://assets/rig/hero_arka_v7/sheet.png")
	if not FileAccess.file_exists(meta_path) or not FileAccess.file_exists(sheet_path):
		return null
	var txt: String = FileAccess.get_file_as_string(meta_path)
	var parsed: Variant = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		return null
	var meta: Dictionary = parsed as Dictionary
	var rects: Array = meta.get("rects", []) as Array
	var packed: Dictionary = meta.get("packed", {}) as Dictionary
	var s_idle: Array = packed.get("S_idle", []) as Array
	if s_idle.is_empty():
		return null
	var idx: int = int(s_idle[0])
	if idx < 0 or idx >= rects.size():
		return null
	var r: Array = rects[idx] as Array
	if r.size() < 7:
		return null
	var sheet_img: Image = Image.new()
	if sheet_img.load(sheet_path) != OK:
		return null
	var w: int = int(r[3])
	var h: int = int(r[4])
	var out: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	out.blit_rect(sheet_img, Rect2i(int(r[1]), int(r[2]), w, h), Vector2i.ZERO)
	return out


func _blit_hero_at_foot(dst: Image, hero: Image, cx: int, foot_y: int) -> void:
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
