@tool
extends SceneTree
const ActionMotion = preload("res://assets/rig_3d_v2/v2_action_motion.gd")
const BakeRig = preload("res://tools/v2_items/v2_bake_rig.gd")
## V2 Real-Weapon Hand-Anchor & Fist-Grip Builder (100% Static-Typed GDScript, 0 file Python)
## Menggunakan sprite senjata asli pemilik di res://assets/rig/weapons/*_hand_rot.png (384x256, 6x4 sel 64x64, tiap 15°):
## - Menghitung koordinat 2D tepat telapak tangan kanan (Bone 5) untuk setiap (anim, dir, frame) dari Base Doll V2.
## - Membuat overlay kepalan/jari menggenggam (v2_hand_grip_fist.png) yang diletakkan DI ATAS gagang senjata agar
##   tangan benar-benar tampak mencengkeram gagang pedang, tombak, dan kapak secara realistis!
## - Merender audit visual 8 arah & animasi Walk 8-frame ke scratch/ untuk diperiksa human_doll_critic.

const MESH_JSON_PATH: String = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/human_doll_3d_v2_data.json"
const BASE_DIR: String       = "res://assets/rig_3d_v2/"
const LAYERS_DIR: String     = "res://assets/rig_3d_v2/layers/"
const WEAPONS_DIR: String    = "res://assets/rig/weapons/"

const OUT_ANCHORS_JSON: String = "res://assets/rig_3d_v2/v2_hand_anchors.json"
const OUT_FIST_PNG: String     = "res://assets/rig_3d_v2/v2_hand_grip_fist.png"
const OUT_LONG_SPEAR: String   = "res://assets/rig_3d_v2/iron_spear_long_hand_rot.png"

const OUT_SHOWCASE_4X: String = "/Users/herlambang/Documents/legend-lumina/docs/previews/v2_pakem_real_weapons_showcase.png"
const OUT_WALK_4X: String     = "/Users/herlambang/Documents/legend-lumina/docs/previews/v2_pakem_real_weapons_walk_strip.png"

const CELL_W: int = 48
const ACTION_CELL: int = 80
const WPN_CELL: int = 64

# 6 warna kanonik layer pakaian untuk preview showcase
const CANON_OUTLINE: Color = Color(62.0 / 255.0, 34.0 / 255.0, 26.0 / 255.0, 1.0)

var _bind_piv: Array[Vector3] = []

func _init() -> void:
	print_rich("[b]build_v2_weapon_anchors:[/b] Membangun anchor tangan V2 + kepalan jari + audit senjata asli...")
	if not _load_pivots():
		quit(1)
		return

	var anchors: Dictionary = _build_all_anchors()
	var fj: FileAccess = FileAccess.open(ProjectSettings.globalize_path(OUT_ANCHORS_JSON), FileAccess.WRITE)
	if fj != null:
		fj.store_string(JSON.stringify(anchors))
		fj.close()
		print_rich("  - Saved hand anchors -> [b]%s[/b]" % OUT_ANCHORS_JSON)

	var fist_im: Image = _build_fist_overlay()
	fist_im.save_png(ProjectSettings.globalize_path(OUT_FIST_PNG))
	print_rich("  - Saved hand-grip fist overlay -> [b]%s[/b]" % OUT_FIST_PNG)

	var long_spear_im: Image = _build_long_spear_rot_sheet()
	long_spear_im.save_png(ProjectSettings.globalize_path(OUT_LONG_SPEAR))
	print_rich("  - Saved long 2D spear sheet -> [b]%s[/b]" % OUT_LONG_SPEAR)

	_render_weapon_audits(anchors, fist_im)
	print_rich("[b]SELESAI build_v2_weapon_anchors[/b]")
	quit(0)


func _load_pivots() -> bool:
	var f: FileAccess = FileAccess.open(MESH_JSON_PATH, FileAccess.READ)
	if f == null:
		push_error("Gagal membuka JSON Base Doll V2: %s" % MESH_JSON_PATH)
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return false
	var pivs: Array = (parsed as Dictionary)["pivots"] as Array
	_bind_piv.clear()
	for p_var: Variant in pivs:
		var pa: Array = p_var as Array
		_bind_piv.append(Vector3(float(pa[0]), float(pa[1]), float(pa[2])))
	return _bind_piv.size() >= 10


func _compute_skin_transforms(t: float, anim: String) -> Array[Transform3D]:
	if ActionMotion.is_pose(anim):
		return ActionMotion.transforms(t, anim, _bind_piv, MESH_JSON_PATH)
	return BakeRig.loco_transforms(t, anim, _bind_piv)


func _build_all_anchors() -> Dictionary:
	# 8 arah standar: 0=S, 1=SW, 2=W, 3=NW, 4=N, 5=NE, 6=E, 7=SE
	var angles8: Array[float] = [
		0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI,
		-PI * 0.75, -PI * 0.5, -PI * 0.25,
	]
	# Titik pusat telapak tangan Bone 5 (armR_lo) dalam ruang 3D V2:
	var hand_bind: Vector3 = Vector3(5.18, 12.15, 0.08)
	var torso_bind: Vector3 = Vector3(0.0, 16.0, 0.0)
	var elbow_bind: Vector3 = _bind_piv[5]
	var hand_bind_l: Vector3 = Vector3(-hand_bind.x, hand_bind.y, hand_bind.z)
	var anim_specs: Array = [["idle", 4], ["walk", 8], ["run", 8]] + ActionMotion.SPECS
	var durations: Dictionary = ActionMotion.DURATIONS.duplicate(true)
	for spec: Array in ActionMotion.WEAPON_SPECS:
		var values: Array = []
		for fi: int in range(int(spec[1])):
			values.append(ActionMotion.frame_duration(str(spec[0]), fi))
		durations[str(spec[0])] = values
	var out: Dictionary = {"cell": CELL_W, "action_cell": ACTION_CELL, "frame_durations": durations, "anims": {}}

	for sp_var: Variant in anim_specs:
		var sp: Array = sp_var as Array
		var aname: String = str(sp[0])
		var fn_cnt: int = int(sp[1])
		var dirs_arr: Array = []
		dirs_arr.resize(8)
		for ai: int in range(8):
			var frames_arr: Array = []
			var yaw: float = angles8[ai]
			var cy: float = cos(yaw); var sy: float = sin(yaw)
			var cp: float = cos(deg_to_rad(35.0)); var sp_p: float = sin(deg_to_rad(35.0))
			for fi: int in range(fn_cnt):
				var phase_t: float = (float(fi) / float(fn_cnt)) * TAU
				var s_tr: Array[Transform3D] = _compute_skin_transforms(phase_t, aname)
				var hp: Vector3 = s_tr[5] * hand_bind
				var tp: Vector3 = s_tr[0] * torso_bind
				# Proyeksi ke kamera orthogonal 35 deg (sama persis dengan bake_3d_to_2d_pixel_v2.gd: sc=1.14, cx=24, foot_y=43.0)
				var h_rx: float = hp.x * cy - hp.z * sy
				var h_rz: float = hp.x * sy + hp.z * cy
				var t_rz: float = tp.x * sy + tp.z * cy
				var h_py: float = hp.y * cp - h_rz * sp_p

				var padding: float = 0.0 if aname in ["idle", "walk", "run"] else 16.0
				var px: float = 24.0 + padding + h_rx * 1.14
				var py: float = 43.0 + padding - h_py * 1.14
				if ai == 5 and not aname.begins_with("weapon_"):
					px += 3.0 # NE: tampilkan gagang & bilah bersih di sisi kanan bahu
				# Tangan di depan tubuh jika h_rz >= t_rz - 0.5 (untuk S, SW, W selalu di depan; NE, E, SE di belakang!)
				var in_front: int = 1 if (ai == 0 or ai == 1 or ai == 2 or (ai == 3 and h_rz >= t_rz - 0.5)) else 0
				if ActionMotion.is_pose(aname):
					var hand_depth: float = hp.y * sp_p + h_rz * cp
					var torso_depth: float = tp.y * sp_p + t_rz * cp
					in_front = 1 if hand_depth >= torso_depth - 0.5 else 0
				# Ayunan sudut lengan (-1..+1) untuk ayunan senjata alami saat Walk/Run
				var swing_deg: float = 0.0
				if aname == "walk":
					swing_deg = sin(phase_t) * 14.0
				elif aname == "run":
					swing_deg = sin(phase_t) * 20.0
				elif ActionMotion.is_pose(aname):
					swing_deg = ActionMotion.weapon_swing(aname, fi)
				if ActionMotion.lies_on_floor(aname):
					in_front = -1
				# Arah lengan bawah di layar (0 = atas, searah jarum jam) untuk orientasi properti terpisah.
				var ep: Vector3 = s_tr[5] * elbow_bind
				var e_rx: float = ep.x * cy - ep.z * sy
				var e_rz: float = ep.x * sy + ep.z * cy
				var e_py: float = ep.y * cp - e_rz * sp_p
				var fa_deg: float = rad_to_deg(atan2((h_rx - e_rx), (h_py - e_py)))
				# Tangan kiri (indeks 5,6,7) untuk properti dua tangan (sapu/cangkul).
				var lp: Vector3 = s_tr[3] * hand_bind_l
				var l_rx: float = lp.x * cy - lp.z * sy
				var l_rz: float = lp.x * sy + lp.z * cy
				var l_py: float = lp.y * cp - l_rz * sp_p
				var lpx: float = 24.0 + padding + l_rx * 1.14
				var lpy: float = 43.0 + padding - l_py * 1.14
				var l_front: int = 1 if (lp.y * sp_p + l_rz * cp) >= (tp.y * sp_p + t_rz * cp) - 0.5 else 0
				var frame_data: Array = [snappedf(px, 0.1), snappedf(py, 0.1), in_front, snappedf(swing_deg, 0.1), snappedf(fa_deg, 0.1), snappedf(lpx, 0.1), snappedf(lpy, 0.1), l_front]
				if aname.begins_with("weapon_"):
					var blade: Vector3 = s_tr[0].basis * ActionMotion.weapon_axis(aname, fi)
					var blade_x: float = blade.x * cy - blade.z * sy
					var blade_z: float = blade.x * sy + blade.z * cy
					var blade_y: float = blade.y * cp - blade_z * sp_p
					frame_data.append(rad_to_deg(atan2(blade_x, blade_y)))
				frames_arr.append(frame_data)
			dirs_arr[ai] = frames_arr
		(out["anims"] as Dictionary)[aname] = dirs_arr
	return out


func _build_fist_overlay() -> Image:
	# Overlay kepalan jari menggenggam 6x6 px (pusat di 3,3) dalam palet kulit V2 yang membungkus DI ATAS gagang senjata!
	var im: Image = Image.create(6, 6, false, Image.FORMAT_RGBA8)
	var hi: Color  = Color(252.0 / 255.0, 228.0 / 255.0, 188.0 / 255.0, 1.0)
	var mid: Color = Color(246.0 / 255.0, 196.0 / 255.0, 152.0 / 255.0, 1.0)
	var sh: Color  = Color(212.0 / 255.0, 134.0 / 255.0,  94.0 / 255.0, 1.0)
	var ol: Color  = Color( 84.0 / 255.0,  44.0 / 255.0,  28.0 / 255.0, 1.0)
	# Pola 5x5 jari mengepal rapi (ibu jari atas + 3 jari melingkar):
	var pat: Array[String] = [
		"..oo..",
		".ohmo.",
		".ommo.",
		".omso.",
		"..oo..",
		"......",
	]
	for y: int in range(6):
		for x: int in range(6):
			var ch: String = pat[y].substr(x, 1)
			if ch == "h": im.set_pixel(x, y, hi)
			elif ch == "m": im.set_pixel(x, y, mid)
			elif ch == "s": im.set_pixel(x, y, sh)
			elif ch == "o": im.set_pixel(x, y, ol)
	return im


## Sudut bawa senjata manusiawi alami per tipe senjata & 8 arah (0=ATAS, 90=KANAN, 180=BAWAH, 270=KIRI)
static func get_carry_angle_deg(weapon_id: String, dir_idx: int, swing_deg: float) -> float:
	var is_spear: bool = weapon_id.contains("spear")
	if is_spear:
		# Tombak dipegang TEGAK / SERONG KE ATAS seperti prajurit sungguhan (wajah SW bebas tertutup!)
		var base_spear: Array[float] = [15.0, 330.0, 330.0, 330.0, 345.0, 30.0, 30.0, 15.0]
		var s_sign: float = -0.55 if (dir_idx == 1 or dir_idx == 2 or dir_idx == 3) else 0.55
		return base_spear[dir_idx] + swing_deg * s_sign
	else:
		# Pedang & Kapak dipegang siaga alami mengarah ke depan-bawah / serong luar, bebas dari paha & terbaca di NE!
		var base_blade: Array[float] = [135.0, 225.0, 255.0, 300.0, 225.0, 45.0, 105.0, 135.0]
		var s_sign: float = -1.0 if (dir_idx == 1 or dir_idx == 2 or dir_idx == 3) else 1.0
		return base_blade[dir_idx] + swing_deg * s_sign


static func get_weapon_attack_swing(weapon_id: String, anim: String, frame_idx: int) -> float:
	var profile: String = ""
	if weapon_id.contains("spear"):
		profile = "spear"
	elif weapon_id.contains("axe"):
		profile = "axe"
	elif weapon_id.contains("sword"):
		profile = "blade"
	var swings: Dictionary = {
		"blade": {"attack": [0.0, -50.0, -25.0, 80.0, 105.0, 55.0, 15.0, 0.0]},
		"axe": {"attack": [0.0, -65.0, -35.0, 105.0, 145.0, 75.0, 20.0, 0.0]},
		"spear": {"attack": [0.0, -15.0, -30.0, -55.0, -65.0, -35.0, -10.0, 0.0]},
	}
	if profile == "" or not (swings[profile] as Dictionary).has(anim):
		return 0.0
	var values: Array = ((swings[profile] as Dictionary)[anim] as Array)
	return float(values[clampi(frame_idx, 0, values.size() - 1)])


func _build_long_spear_rot_sheet() -> Image:
	# Bangun lembar 384x256 (6x4 sel 64x64, tiap 15°) untuk tombak PANJANG (~44 px) memakai palet asli iron_spear!
	# Pusat genggam tepat di (32, 32); tangkai turun -12 px ke bawah dan naik +32 px ke atas (melewati tinggi kepala!)
	var sheet: Image = Image.create(WPN_CELL * 6, WPN_CELL * 4, false, Image.FORMAT_RGBA8)
	var col_ol: Color     = Color("#2a1c18")
	var col_wood: Color   = Color("#9a6534")
	var col_wood_d: Color = Color("#6e4420")
	var col_gold: Color   = Color("#e8b848")
	var col_red: Color    = Color("#d62834")
	var col_iron: Color   = Color("#d8e4f0")
	var col_iron_d: Color = Color("#8c9eb2")

	for idx: int in range(24):
		var col_i: int = idx % 6
		var row_i: int = idx / 6
		var ang: float = deg_to_rad(float(idx) * 15.0)
		var ca: float = cos(ang)
		var sa: float = sin(ang)
		# Rasterisasi sel 64x64 bersih + outline 1px
		var buf: PackedInt32Array = PackedInt32Array()
		buf.resize(WPN_CELL * WPN_CELL)
		for py: int in range(WPN_CELL):
			for px: int in range(WPN_CELL):
				var dx: float = float(px) - 32.0
				var dy: float = float(py) - 32.0
				# Putar balik ke koordinat lokal tombak (ly = +ke ujung atas, lx = lebar)
				var lx: float =  dx * ca + dy * sa
				var ly: float =  dx * sa - dy * ca
				var ci: int = 0
				if ly >= -13.0 and ly <= -11.2 and absf(lx) <= 1.0:
					ci = 6 # buttcap besi
				elif ly >= -11.2 and ly <= 19.0 and absf(lx) <= 0.95:
					ci = 2 if lx > 0.1 else 1 # batang kayu 2-tone
				elif ly >= 16.2 and ly <= 19.2 and absf(lx) <= 1.65:
					ci = 4 # rumbai merah
				elif ly >= 19.2 and ly <= 21.0 and absf(lx) <= 1.35:
					ci = 3 # kerah emas
				elif ly >= 21.0 and ly <= 30.2:
					# Mata tombak daun panjang tajam
					var t: float = (ly - 21.0) / 9.2
					var half_w: float = 2.05 * (1.0 - t * 0.88) if t > 0.25 else lerpf(1.2, 2.05, t / 0.25)
					if absf(lx) <= half_w:
						ci = 6 if lx > 0.15 else 5
				buf[py * WPN_CELL + px] = ci

		var pal: Array[Color] = [Color(0,0,0,0), col_wood, col_wood_d, col_gold, col_red, col_iron, col_iron_d, col_ol]
		for py: int in range(WPN_CELL):
			for px: int in range(WPN_CELL):
				var ci: int = buf[py * WPN_CELL + px]
				if ci == 0:
					var touch: bool = false
					if px > 0 and buf[py * WPN_CELL + px - 1] > 0: touch = true
					elif px < WPN_CELL - 1 and buf[py * WPN_CELL + px + 1] > 0: touch = true
					elif py > 0 and buf[(py - 1) * WPN_CELL + px] > 0: touch = true
					elif py < WPN_CELL - 1 and buf[(py + 1) * WPN_CELL + px] > 0: touch = true
					if touch:
						ci = 7
				if ci > 0:
					sheet.set_pixel(col_i * WPN_CELL + px, row_i * WPN_CELL + py, pal[ci])
	return sheet


func _blit_weapon_rot(dst: Image, wpn_sheet: Image, hx: float, hy: float, deg: float) -> void:
	if wpn_sheet == null:
		return
	var idx: int = posmod(int(roundf(deg / 15.0)), 24)
	var col: int = idx % 6
	var row: int = idx / 6
	var src_x: int = col * WPN_CELL
	var src_y: int = row * WPN_CELL
	var ox: int = int(roundf(hx)) - WPN_CELL / 2
	var oy: int = int(roundf(hy)) - WPN_CELL / 2
	for y: int in range(WPN_CELL):
		var dy: int = oy + y
		if dy < 0 or dy >= dst.get_height():
			continue
		for x: int in range(WPN_CELL):
			var dx: int = ox + x
			if dx < 0 or dx >= dst.get_width():
				continue
			var c: Color = wpn_sheet.get_pixel(src_x + x, src_y + y)
			if c.a >= 0.5:
				dst.set_pixel(dx, dy, c)


func _blit_fist(dst: Image, fist_im: Image, hx: float, hy: float) -> void:
	var ox: int = int(roundf(hx)) - 3
	var oy: int = int(roundf(hy)) - 2
	for y: int in range(6):
		var dy: int = oy + y
		if dy < 0 or dy >= dst.get_height():
			continue
		for x: int in range(6):
			var dx: int = ox + x
			if dx < 0 or dx >= dst.get_width():
				continue
			var c: Color = fist_im.get_pixel(x, y)
			if c.a >= 0.5:
				dst.set_pixel(dx, dy, c)


func _recolor_and_blend(dst: Image, layer: Image, pal: Array, offset: Vector2i = Vector2i.ZERO) -> void:
	if layer == null or layer.is_empty():
		return
	var sel_out: Color = (pal[2] as Color).darkened(0.32).lerp(Color(0.18, 0.14, 0.28, 1.0), 0.22)
	var pal_mid_sh: Color = (pal[1] as Color).lerp(pal[2] as Color, 0.48)
	for y: int in range(layer.get_height()):
		for x: int in range(layer.get_width()):
			var c: Color = layer.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var mapped: Color = c
			if c.r < 0.35 and c.g < 0.25:
				mapped = sel_out
			elif c.r > c.b + 0.15:
				mapped = (pal[3] as Color) if c.r > 0.80 else (pal[4] as Color)
			else:
				if c.r > 0.84: mapped = pal[0] as Color
				elif c.r > 0.66: mapped = pal[1] as Color
				elif c.r > 0.49: mapped = pal_mid_sh
				else: mapped = pal[2] as Color
			dst.set_pixel(x + offset.x, y + offset.y, mapped)


func _compose_real_weapon_cell(base_sheet: Image, anchors: Dictionary, fist_im: Image, anim: String, dir_idx: int, frame_idx: int, cfg: Dictionary) -> Image:
	var cell_size: int = base_sheet.get_height() / 8
	var pad: int = int(cfg.get("preview_padding", 0))
	var origin: Vector2i = Vector2i(pad, pad)
	var cell: Image = Image.create(cell_size + pad * 2, cell_size + pad * 2, false, Image.FORMAT_RGBA8)
	var src_r: Rect2i = Rect2i(frame_idx * cell_size, dir_idx * cell_size, cell_size, cell_size)
	var an_arr: Array = (((anchors["anims"] as Dictionary)[anim] as Array)[dir_idx] as Array)[frame_idx] as Array
	var hx: float = float(an_arr[0]) + pad
	var hy: float = float(an_arr[1]) + pad
	var in_front: int = int(an_arr[2])
	var swing_deg: float = float(an_arr[3])
	var wpn_id: String = str(cfg["weapon"])
	var attack_anim: String = "attack" if anim.begins_with("weapon_") else anim
	var attack_swing: float = get_weapon_attack_swing(wpn_id, attack_anim, frame_idx)
	if attack_swing != 0.0:
		swing_deg = attack_swing
	var wpn_path: String = OUT_LONG_SPEAR if wpn_id == "iron_spear" else (WEAPONS_DIR + "%s_hand_rot.png" % wpn_id)
	var wpn_sheet: Image = Image.load_from_file(ProjectSettings.globalize_path(wpn_path))
	var wpn_deg: float = get_carry_angle_deg(wpn_id, dir_idx, swing_deg)
	if anim.begins_with("weapon_") and an_arr.size() > 8:
		wpn_deg = float(an_arr[8])

	# 1. Senjata di BELAKANG badan jika tangan sisi jauh (in_front == 0; -1 = disembunyikan)
	if in_front == 0:
		_blit_weapon_rot(cell, wpn_sheet, hx, hy, wpn_deg)
		_blit_fist(cell, fist_im, hx, hy)

	# 1b. HairBack untuk long & ponytail
	var hname: String = str(cfg["hair"])
	if hname == "long" or hname == "ponytail":
		var hb: Image = Image.load_from_file(ProjectSettings.globalize_path(LAYERS_DIR + "hair_%s_back_%s_8dir.png" % [hname, anim]))
		if hb != null:
			_recolor_and_blend(cell, hb.get_region(src_r), cfg["hair_pal"] as Array, origin)

	# 2. BaseBody + Outfit Layers (Boots -> Bottom -> Top -> HairFront)
	cell.blend_rect(base_sheet, src_r, origin)
	for slot: Array in [["boots", "boots_pal"], ["bottom", "bottom_pal"], ["top", "top_pal"]]:
		var sname: String = str(cfg[str(slot[0])])
		var lim: Image = Image.load_from_file(ProjectSettings.globalize_path(LAYERS_DIR + "%s_%s_%s_8dir.png" % [str(slot[0]), sname, anim]))
		if lim != null:
			_recolor_and_blend(cell, lim.get_region(src_r), cfg[str(slot[1])] as Array, origin)
	var hf_path: String = LAYERS_DIR + ("hair_%s_front_%s_8dir.png" % [hname, anim] if (hname == "long" or hname == "ponytail") else "hair_%s_%s_8dir.png" % [hname, anim])
	var hf: Image = Image.load_from_file(ProjectSettings.globalize_path(hf_path))
	if hf != null:
		_recolor_and_blend(cell, hf.get_region(src_r), cfg["hair_pal"] as Array, origin)

	# 3. Senjata di DEPAN badan + OVERLAY JARI MENGGENGGAM tepat di gagang!
	if in_front == 1:
		_blit_weapon_rot(cell, wpn_sheet, hx, hy, wpn_deg)
		_blit_fist(cell, fist_im, hx, hy)
	if ActionMotion.weapon_kind(anim) in ["weapon_axe", "weapon_spear"] and int(an_arr[7]) == 1:
		_blit_fist(cell, fist_im, float(an_arr[5]) + pad, float(an_arr[6]) + pad)
	return cell


func _render_weapon_audits(anchors: Dictionary, fist_im: Image) -> void:
	var base_idle: Image = Image.load_from_file(ProjectSettings.globalize_path(BASE_DIR + "human_doll_2d_v2_idle_8dir.png"))
	var base_walk: Image = Image.load_from_file(ProjectSettings.globalize_path(BASE_DIR + "human_doll_2d_v2_walk_8dir.png"))
	if base_idle == null or base_walk == null:
		return

	var presets: Array[Dictionary] = [
		{ # 0: Arka + iron_sword asli pemilik
			"hair": "spiky", "hair_pal": [Color("#9a6a42"), Color("#684228"), Color("#3e2218"), Color("#f6d268"), Color("#a67028")],
			"top": "tunic", "top_pal": [Color("#72c478"), Color("#3c8c58"), Color("#204c3c"), Color("#f6d268"), Color("#a67028")],
			"bottom": "pants", "bottom_pal": [Color("#9c7856"), Color("#6e4e36"), Color("#442c22"), Color("#c49a68"), Color("#6a4628")],
			"boots": "boots", "boots_pal": [Color("#785238"), Color("#503224"), Color("#2c1816"), Color("#b88a56"), Color("#724c2a")],
			"weapon": "iron_sword",
		},
		{ # 1: Ranger + battle_axe asli pemilik
			"hair": "bob", "hair_pal": [Color("#d47c48"), Color("#a24c28"), Color("#602418"), Color("#f6cf6c"), Color("#a46a28")],
			"top": "leather_vest", "top_pal": [Color("#d8684c"), Color("#a23c30"), Color("#621e24"), Color("#f6cf6c"), Color("#a46a28")],
			"bottom": "shorts", "bottom_pal": [Color("#72849e"), Color("#4a5872"), Color("#2a3248"), Color("#a2b2c8"), Color("#4c5870")],
			"boots": "shoes", "boots_pal": [Color("#865e3e"), Color("#5e3c28"), Color("#36201a"), Color("#bc905c"), Color("#76502e")],
			"weapon": "battle_axe",
		},
		{ # 2: Ksatria + iron_spear asli pemilik (baja perak + half-cape crimson!)
			"hair": "short", "hair_pal": [Color("#8292a8"), Color("#526076"), Color("#2e364a"), Color("#fae072"), Color("#b47e24")],
			"top": "iron_armor", "top_pal": [Color("#e8f2fc"), Color("#a2b4ca"), Color("#586882"), Color("#c84648"), Color("#78202c")],
			"bottom": "pants", "bottom_pal": [Color("#54709e"), Color("#344c76"), Color("#1e2c4c"), Color("#809cc4"), Color("#3e547a")],
			"boots": "greaves", "boots_pal": [Color("#dce8f4"), Color("#94a6bc"), Color("#506078"), Color("#f4d064"), Color("#a47224")],
			"weapon": "iron_spear",
		},
		{ # 3: Mage Knight + crystal_sword asli pemilik
			"hair": "long", "hair_pal": [Color("#fae290"), Color("#d8a84c"), Color("#926228"), Color("#fae074"), Color("#b47c26")],
			"top": "mage_robe", "top_pal": [Color("#9e72d4"), Color("#6c44a4"), Color("#3c2268"), Color("#fae074"), Color("#b47c26")],
			"bottom": "skirt", "bottom_pal": [Color("#8c62c2"), Color("#5c3a92"), Color("#341e5c"), Color("#f6d268"), Color("#ac7624")],
			"boots": "shoes", "boots_pal": [Color("#64427c"), Color("#42285a"), Color("#26143a"), Color("#e8c062"), Color("#966828")],
			"weapon": "crystal_sword",
		},
		{ # 4: Ponytail + steel_sword asli pemilik
			"hair": "ponytail", "hair_pal": [Color("#d86848"), Color("#a43c2c"), Color("#601e1c"), Color("#f6d268"), Color("#a67028")],
			"top": "tunic", "top_pal": [Color("#6498d4"), Color("#3e6ea8"), Color("#22406e"), Color("#f6d268"), Color("#a67028")],
			"bottom": "shorts", "bottom_pal": [Color("#8c6848"), Color("#684a32"), Color("#442e1e"), Color("#a8845c"), Color("#5a3c24")],
			"boots": "boots", "boots_pal": [Color("#785238"), Color("#503224"), Color("#2c1816"), Color("#b88a56"), Color("#724c2a")],
			"weapon": "steel_sword",
		},
		{ # 5: Rogue + wood_axe asli pemilik
			"hair": "rogue", "hair_pal": [Color("#606a82"), Color("#3c445a"), Color("#202436"), Color("#d8584c"), Color("#8e2828")],
			"top": "leather_vest", "top_pal": [Color("#5c6878"), Color("#3e4858"), Color("#242a38"), Color("#c89858"), Color("#7e5628")],
			"bottom": "pants", "bottom_pal": [Color("#545c6c"), Color("#383e4c"), Color("#202430"), Color("#8890a0"), Color("#444a58")],
			"boots": "boots", "boots_pal": [Color("#564034"), Color("#3a2a22"), Color("#221614"), Color("#8e6848"), Color("#563a24")],
			"weapon": "wood_axe",
		},
	]

	# Showcase 1: 6 Senjata Asli Pemilik x SEMUA 8 Arah (S, SW, W, NW, N, NE, E, SE) @ 4x!
	var sc: int = 4
	var out1: Image = Image.create(CELL_W * 8 * sc, CELL_W * presets.size() * sc, false, Image.FORMAT_RGBA8)
	out1.fill(Color(0.11, 0.13, 0.17, 1.0))
	for pi: int in range(presets.size()):
		for di: int in range(8):
			var c: Image = _compose_real_weapon_cell(base_idle, anchors, fist_im, "idle", di, 0, presets[pi])
			c.resize(CELL_W * sc, CELL_W * sc, Image.INTERPOLATE_NEAREST)
			out1.blend_rect(c, Rect2i(0, 0, CELL_W * sc, CELL_W * sc), Vector2i(di * CELL_W * sc, pi * CELL_W * sc))
	out1.save_png(OUT_SHOWCASE_4X)
	print_rich("  - Saved Real Weapons 8-Dir Showcase -> [b]%s[/b]" % OUT_SHOWCASE_4X)

	# Showcase 2: Walk 8 frame untuk Pedang (S, W), Tombak (S, SW, W), & Kapak (W) @ 4x!
	var walk_rows: Array = [[0, 0], [0, 2], [2, 0], [2, 1], [2, 2], [1, 2]]
	var out2: Image = Image.create(CELL_W * 8 * sc, CELL_W * walk_rows.size() * sc, false, Image.FORMAT_RGBA8)
	out2.fill(Color(0.11, 0.13, 0.17, 1.0))
	for ri: int in range(walk_rows.size()):
		var wr: Array = walk_rows[ri] as Array
		for fi: int in range(8):
			var c: Image = _compose_real_weapon_cell(base_walk, anchors, fist_im, "walk", int(wr[1]), fi, presets[int(wr[0])])
			c.resize(CELL_W * sc, CELL_W * sc, Image.INTERPOLATE_NEAREST)
			out2.blend_rect(c, Rect2i(0, 0, CELL_W * sc, CELL_W * sc), Vector2i(fi * CELL_W * sc, ri * CELL_W * sc))
	out2.save_png(OUT_WALK_4X)
	print_rich("  - Saved Real Weapons Walk Audit -> [b]%s[/b]" % OUT_WALK_4X)

	# Preview khusus: satu klip serangan, tiga profil senjata yang berbeda.
	var old_attack_body: Image = Image.load_from_file(ProjectSettings.globalize_path(BASE_DIR + "human_doll_2d_v2_attack_8dir.png"))
	var attack_out: Image = Image.create(ACTION_CELL * 16 * sc, ACTION_CELL * 3 * sc, false, Image.FORMAT_RGBA8)
	if attack_out != null and old_attack_body != null:
		attack_out.fill(Color(0.11, 0.13, 0.17, 1.0))
		var attack_rows: Array = [[0, "weapon_sword"], [1, "weapon_axe"], [2, "weapon_spear"]] # arah S
		for ri: int in range(attack_rows.size()):
			var row: Array = attack_rows[ri] as Array
			var row_anim: String = str(row[1])
			var row_body: Image = Image.load_from_file(ProjectSettings.globalize_path(BASE_DIR + "human_doll_2d_v2_%s_8dir.png" % row_anim))
			if row_body == null:
				continue
			for fi: int in range(8):
				var old_cell: Image = _compose_real_weapon_cell(old_attack_body, anchors, fist_im, "attack", 0, fi, presets[int(row[0])])
				old_cell.resize(ACTION_CELL * sc, ACTION_CELL * sc, Image.INTERPOLATE_NEAREST)
				attack_out.blend_rect(old_cell, Rect2i(0, 0, ACTION_CELL * sc, ACTION_CELL * sc), Vector2i(fi * ACTION_CELL * sc, ri * ACTION_CELL * sc))
				var cell: Image = _compose_real_weapon_cell(row_body, anchors, fist_im, row_anim, 0, fi, presets[int(row[0])])
				cell.resize(ACTION_CELL * sc, ACTION_CELL * sc, Image.INTERPOLATE_NEAREST)
				attack_out.blend_rect(cell, Rect2i(0, 0, ACTION_CELL * sc, ACTION_CELL * sc), Vector2i((fi + 8) * ACTION_CELL * sc, ri * ACTION_CELL * sc))
		attack_out.save_png("/Users/herlambang/Documents/legend-lumina/docs/previews/v2_weapon_attack_before_after.png")
		print_rich("  - Saved Weapon Attack Before/After -> [b]docs/previews/v2_weapon_attack_before_after.png[/b]")

	# Ekspor 8 frame GIF Walk 4 karakter dengan SENJATA ASLI PEMILIK!
	var gif_dir: String = "/tmp/v2_real_wpn_walk_gif"
	DirAccess.make_dir_recursive_absolute(gif_dir)
	var gif_chars: Array = [[0, 0], [1, 1], [2, 2], [3, 0]]
	for fi: int in range(8):
		var fr: Image = Image.create(CELL_W * 4, CELL_W, false, Image.FORMAT_RGBA8)
		fr.fill(Color(0.11, 0.13, 0.17, 1.0))
		for ci: int in range(4):
			var gc: Array = gif_chars[ci] as Array
			var sx0: int = ci * CELL_W + 24
			var sy0: int = 43
			for dy: int in range(-3, 4):
				for dx: int in range(-9, 10):
					if (float(dx * dx) / 81.0) + (float(dy * dy) / 9.0) <= 1.0:
						fr.set_pixel(sx0 + dx, sy0 + dy, Color(0.06, 0.07, 0.10, 1.0))
			var c: Image = _compose_real_weapon_cell(base_walk, anchors, fist_im, "walk", int(gc[1]), fi, presets[int(gc[0])])
			fr.blend_rect(c, Rect2i(0, 0, CELL_W, CELL_W), Vector2i(ci * CELL_W, 0))
		fr.resize(CELL_W * 4 * sc, CELL_W * sc, Image.INTERPOLATE_NEAREST)
		fr.save_png("%s/real_walk_%02d.png" % [gif_dir, fi + 1])

	_render_roll_audit(anchors, fist_im, presets[1] as Dictionary)

	# Showcase 3 & GIF: 5 Animasi Aksi Baru (Attack, Roll, Cast, Hurt, Die) jika sudah dibake!
	var b_atk: Image = Image.load_from_file(ProjectSettings.globalize_path(BASE_DIR + "human_doll_2d_v2_attack_8dir.png"))
	if b_atk != null:
		var act_rows: Array = [
			["attack", 8, 0, 1], # Arka Attack SW
			["attack", 8, 2, 2], # Ksatria Spear Attack W
			["roll",   12, 1, 2], # Ranger Roll W
			["cast",   8, 3, 1], # Mage Cast SW
			["hurt",   6, 0, 1], # Arka Hurt SW
			["die",    10, 0, 2], # Arka Die W
		]
		var out_act: Image = Image.create(ACTION_CELL * 12 * sc, ACTION_CELL * act_rows.size() * sc, false, Image.FORMAT_RGBA8)
		out_act.fill(Color(0.11, 0.13, 0.17, 1.0))
		for ri: int in range(act_rows.size()):
			var ar: Array = act_rows[ri] as Array
			var aname: String = str(ar[0]); var fn_c: int = int(ar[1]); var pi: int = int(ar[2]); var di: int = int(ar[3])
			var bsheet: Image = Image.load_from_file(ProjectSettings.globalize_path(BASE_DIR + "human_doll_2d_v2_%s_8dir.png" % aname))
			if bsheet == null: continue
			for fi: int in range(fn_c):
				var c: Image = _compose_real_weapon_cell(bsheet, anchors, fist_im, aname, di, fi, presets[pi])
				c.resize(ACTION_CELL * sc, ACTION_CELL * sc, Image.INTERPOLATE_NEAREST)
				out_act.blend_rect(c, Rect2i(0, 0, ACTION_CELL * sc, ACTION_CELL * sc), Vector2i(fi * ACTION_CELL * sc, ri * ACTION_CELL * sc))
		var act_png: String = "/Users/herlambang/Documents/legend-lumina/docs/previews/v2_actions_refined_strip.png"
		out_act.save_png(act_png)
		print_rich("  - Saved 5 Actions Strip Showcase -> [b]%s[/b]" % act_png)

		# Pratinjau 20 ms per langkah mengikuti durasi aksi, termasuk frame tebas cepat.
		var agif_dir: String = "/tmp/v2_actions_refined_gif"
		DirAccess.make_dir_recursive_absolute(agif_dir)
		var demo_cols: Array = [
			["attack", 8, 0, 1], # Arka Attack SW
			["roll",   12, 1, 2], # Ranger Roll W
			["cast",   8, 3, 1], # Mage Cast SW
			["hurt",   6, 4, 1], # Ponytail Hurt SW
			["die",    10, 2, 2], # Knight Die W
		]
		for fi: int in range(70):
			var fr: Image = Image.create(ACTION_CELL * 5, ACTION_CELL, false, Image.FORMAT_RGBA8)
			fr.fill(Color(0.11, 0.13, 0.17, 1.0))
			for ci: int in range(5):
				var dc: Array = demo_cols[ci] as Array
				var aname: String = str(dc[0]); var fn_c: int = int(dc[1]); var pi: int = int(dc[2]); var di: int = int(dc[3])
				var bsheet: Image = Image.load_from_file(ProjectSettings.globalize_path(BASE_DIR + "human_doll_2d_v2_%s_8dir.png" % aname))
				if bsheet == null: continue
				var f_use: int = ActionMotion.frame_at_time(aname, float(fi) * 0.02)
				var sx0: int = ci * ACTION_CELL + 40
				var sy0: int = 59
				for dy: int in range(-3, 4):
					for dx: int in range(-9, 10):
						if (float(dx * dx) / 81.0) + (float(dy * dy) / 9.0) <= 1.0:
							fr.set_pixel(sx0 + dx, sy0 + dy, Color(0.06, 0.07, 0.10, 1.0))
				var c: Image = _compose_real_weapon_cell(bsheet, anchors, fist_im, aname, di, f_use, presets[pi])
				fr.blend_rect(c, Rect2i(0, 0, ACTION_CELL, ACTION_CELL), Vector2i(ci * ACTION_CELL, 0))
			fr.resize(ACTION_CELL * 5 * sc, ACTION_CELL * sc, Image.INTERPOLATE_NEAREST)
			fr.save_png("%s/act_%02d.png" % [agif_dir, fi + 1])


func _render_roll_audit(anchors: Dictionary, fist_im: Image, cfg: Dictionary) -> void:
	var body: Image = Image.load_from_file(ProjectSettings.globalize_path(BASE_DIR + "human_doll_2d_v2_roll_8dir.png"))
	var count: int = ActionMotion.frame_count("roll")
	var strip: Image = Image.create(ACTION_CELL * count, ACTION_CELL * 8, false, Image.FORMAT_RGBA8)
	strip.fill(Color("#1c212b"))
	for di: int in range(8):
		for fi: int in range(count):
			var cell: Image = _compose_real_weapon_cell(body, anchors, fist_im, "roll", di, fi, cfg)
			strip.blend_rect(cell, Rect2i(0, 0, ACTION_CELL, ACTION_CELL), Vector2i(fi * ACTION_CELL, di * ACTION_CELL))
	strip.resize(strip.get_width() * 2, strip.get_height() * 2, Image.INTERPOLATE_NEAREST)
	strip.save_png(ProjectSettings.globalize_path("res://../docs/previews/v2_roll_refined_8dir_strip.png"))
	DirAccess.make_dir_recursive_absolute("/tmp/v2_roll_refined_gif")
	for ti: int in range(60):
		var frame: Image = Image.create(ACTION_CELL * 4, ACTION_CELL * 2, false, Image.FORMAT_RGBA8)
		frame.fill(Color("#1c212b"))
		var fi: int = ActionMotion.frame_at_time("roll", float(ti) * 0.02)
		for di: int in range(8):
			var cell: Image = _compose_real_weapon_cell(body, anchors, fist_im, "roll", di, fi, cfg)
			var origin: Vector2i = Vector2i((di % 4) * ACTION_CELL, (di / 4) * ACTION_CELL)
			for y: int in range(-2, 3):
				for x: int in range(-9, 10):
					if float(x * x) / 81.0 + float(y * y) / 9.0 <= 1.0:
						frame.set_pixel(origin.x + 40 + x, origin.y + 59 + y, Color("#10131a"))
			frame.blend_rect(cell, Rect2i(0, 0, ACTION_CELL, ACTION_CELL), origin)
		frame.resize(frame.get_width() * 3, frame.get_height() * 3, Image.INTERPOLATE_NEAREST)
		frame.save_png("/tmp/v2_roll_refined_gif/roll_%02d.png" % [ti + 1])
