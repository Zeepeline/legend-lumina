@tool
extends SceneTree
## Reusable Modular Outfit & NPC 3D-to-2D Pixel-Art Baker (100% Static-Typed GDScript, 0 file Python)
## Mengambil 1 model 3D Base Doll halus (target_doll_3d_data.json) dan memasangkan:
## - Hair 3D (spiky, bob, short, long) yang menempel pada Bone 1 (Head)
## - Top/Armor (tunic, shirt, armor + pauldrons, robe) + sabuk & gesper
## - Bottom (pants, shorts, skirt)
## - Footwear (boots, shoes, greaves)
## - Skin Tone & Eye Color custom
## Lalu membake 8-arah (S, SW, W, NW, N, NE, E, SE) untuk Idle (4f), Walk (8f), & Run (8f)!

const MESH_JSON_PATH: String = "/Users/herlambang/.gemini/antigravity/brain/4c379091-ece8-454f-8591-072584fd84dc/scratch/target_doll_3d_data.json"
const OUT_DIR: String = "res://assets/rig_3d/outfits/"
const OUT_BUNDLE_JSON: String = "/Users/herlambang/.gemini/antigravity/brain/4c379091-ece8-454f-8591-072584fd84dc/scratch/modular_outfits_8dir.json"
const OUT_PREVIEW_5X: String = "/Users/herlambang/.gemini/antigravity/brain/4c379091-ece8-454f-8591-072584fd84dc/scratch/outfits_showcase_4x.png"

const CELL_W: int = 48
const CELL_H: int = 48
const SS: int = 2

const BIND_PIV: Array[Vector3] = [
	Vector3( 0.0, 14.0, 0.0), # 0 torso
	Vector3( 0.0, 28.0, 0.0), # 1 head
	Vector3(-5.4, 24.2, 0.0), # 2 armL_up
	Vector3(-5.4, 18.0, 0.0), # 3 armL_lo
	Vector3( 5.4, 24.2, 0.0), # 4 armR_up
	Vector3( 5.4, 18.0, 0.0), # 5 armR_lo
	Vector3(-2.5, 12.0, 0.0), # 6 legL_up
	Vector3(-2.5,  6.8, 0.0), # 7 legL_lo
	Vector3( 2.5, 12.0, 0.0), # 8 legR_up
	Vector3( 2.5,  6.8, 0.0), # 9 legR_lo
]

const COL_OUTLINE: Color = Color( 62.0/255.0,  34.0/255.0,  26.0/255.0, 1.0)
const COL_CREASE: Color  = Color( 96.0/255.0,  56.0/255.0,  42.0/255.0, 1.0)

# Base mesh buffers (loaded once, reused for unlimited outfits & NPCs!)
var _base_pos: Array[Vector3] = []
var _base_b0: PackedInt32Array = PackedInt32Array()
var _base_w0: PackedFloat32Array = PackedFloat32Array()
var _base_b1: PackedInt32Array = PackedInt32Array()
var _base_w1: PackedFloat32Array = PackedFloat32Array()
var _base_faces_i: PackedInt32Array = PackedInt32Array()
var _base_faces_lum: PackedFloat32Array = PackedFloat32Array()

# Active character work buffers (Base + Hair/Skirt/Pauldron attachments)
var _v_pos: Array[Vector3] = []
var _v_b0: PackedInt32Array = PackedInt32Array()
var _v_w0: PackedFloat32Array = PackedFloat32Array()
var _v_b1: PackedInt32Array = PackedInt32Array()
var _v_w1: PackedFloat32Array = PackedFloat32Array()
var _f_i: PackedInt32Array = PackedInt32Array()
var _f_lum: PackedFloat32Array = PackedFloat32Array()
var _f_part: PackedInt32Array = PackedInt32Array()
var _f_mat: PackedInt32Array = PackedInt32Array() # 0=skin, 1=hair, 2=top, 3=bottom, 4=boots, 5=belt, 6=buckle, 7=trim

func _init() -> void:
	print_rich("[b]bake_modular_character:[/b] Memuat Base Doll 3D...")
	if not _load_base_mesh():
		quit(1)
		return

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))

	var presets: Array[Dictionary] = [
		{
			"id": "base_doll", "name": "Base Doll (Polos)", "role": "Base Model",
			"skin": "warm", "eye": "blue",
			"hair_style": "none", "hair_color": "brown",
			"top_style": "none", "top_color": "green",
			"bottom_style": "none", "bottom_color": "brown",
			"boots_style": "none", "boots_color": "brown",
		},
		{
			"id": "arka_hero", "name": "Arka (Hero)", "role": "Pemain Utama",
			"skin": "warm", "eye": "blue",
			"hair_style": "spiky", "hair_color": "dark_brown",
			"top_style": "tunic", "top_color": "forest",
			"bottom_style": "pants", "bottom_color": "brown",
			"boots_style": "boots", "boots_color": "dark_leather",
		},
		{
			"id": "lina_villager", "name": "Lina (Warga)", "role": "NPC Desa",
			"skin": "light", "eye": "emerald",
			"hair_style": "bob", "hair_color": "chestnut",
			"top_style": "shirt", "top_color": "crimson",
			"bottom_style": "skirt", "bottom_color": "cream",
			"boots_style": "shoes", "boots_color": "brown",
		},
		{
			"id": "guard_knight", "name": "Penjaga Kota", "role": "NPC Ksatria",
			"skin": "tan", "eye": "amber",
			"hair_style": "short", "hair_color": "slate",
			"top_style": "armor", "top_color": "steel",
			"bottom_style": "pants", "bottom_color": "navy",
			"boots_style": "greaves", "boots_color": "steel",
		},
		{
			"id": "elder_mage", "name": "Tetua Penyihir", "role": "NPC Penyihir",
			"skin": "warm", "eye": "violet",
			"hair_style": "long", "hair_color": "silver",
			"top_style": "robe", "top_color": "royal_blue",
			"bottom_style": "pants", "bottom_color": "navy",
			"boots_style": "boots", "boots_color": "dark_leather",
		},
	]

	var bundle_chars: Array = []
	var showcase_rows: Array[Image] = []

	for rec: Dictionary in presets:
		var cid: String = str(rec["id"])
		print_rich("  - Baking [b]%s[/b] (%s)..." % [cid, str(rec["name"])])
		_build_dressed_mesh(rec)
		var ramps: Dictionary = _build_palettes(rec)

		var idle_8: Image = _bake_anim_8dir("idle", 4, ramps, rec)
		var walk_8: Image = _bake_anim_8dir("walk", 8, ramps, rec)
		var run_8: Image  = _bake_anim_8dir("run",  8, ramps, rec)

		idle_8.save_png(ProjectSettings.globalize_path(OUT_DIR + cid + "_idle_8dir.png"))
		walk_8.save_png(ProjectSettings.globalize_path(OUT_DIR + cid + "_walk_8dir.png"))
		run_8.save_png(ProjectSettings.globalize_path(OUT_DIR + cid + "_run_8dir.png"))

		# Kumpulkan 5 sudut Idle untuk showcase audit offline
		var row_im: Image = Image.create(CELL_W * 5, CELL_H, false, Image.FORMAT_RGBA8)
		for ai: int in range(5):
			var cell: Image = idle_8.get_region(Rect2i(0, ai * CELL_H, CELL_W, CELL_H))
			row_im.blit_rect(cell, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(ai * CELL_W, 0))
		showcase_rows.append(row_im)

		bundle_chars.append({
			"id": cid,
			"name": str(rec["name"]),
			"role": str(rec["role"]),
			"recipe": rec,
			"idle": {"frames": 4, "fps": 5,  "png": "data:image/png;base64," + Marshalls.raw_to_base64(idle_8.save_png_to_buffer())},
			"walk": {"frames": 8, "fps": 10, "png": "data:image/png;base64," + Marshalls.raw_to_base64(walk_8.save_png_to_buffer())},
			"run":  {"frames": 8, "fps": 14, "png": "data:image/png;base64," + Marshalls.raw_to_base64(run_8.save_png_to_buffer())},
		})

	# Simpan showcase 4x (5 baris karakter x 5 sudut)
	var sc: int = 4
	var show_im: Image = Image.create(CELL_W * 5 * sc, CELL_H * showcase_rows.size() * sc, false, Image.FORMAT_RGBA8)
	show_im.fill(Color(0.10, 0.12, 0.16, 1.0))
	for ri: int in range(showcase_rows.size()):
		var big: Image = showcase_rows[ri].duplicate() as Image
		big.resize(CELL_W * 5 * sc, CELL_H * sc, Image.INTERPOLATE_NEAREST)
		show_im.blend_rect(big, Rect2i(0, 0, big.get_width(), big.get_height()), Vector2i(0, ri * CELL_H * sc))
	show_im.save_png(OUT_PREVIEW_5X)

	# Simpan JSON bundle untuk lumina_outfit_studio.html
	var fj: FileAccess = FileAccess.open(OUT_BUNDLE_JSON, FileAccess.WRITE)
	if fj != null:
		fj.store_string(JSON.stringify({
			"cell_w": CELL_W, "cell_h": CELL_H,
			"dirs": ["S", "SW", "W", "NW", "N", "NE", "E", "SE"],
			"characters": bundle_chars,
		}))
		fj.close()

	print_rich("[b]SELESAI:[/b] %d preset modular (Idle/Walk/Run x 8 arah) -> %s" % [presets.size(), OUT_DIR])
	quit(0)


func _load_base_mesh() -> bool:
	var f: FileAccess = FileAccess.open(MESH_JSON_PATH, FileAccess.READ)
	if f == null:
		push_error("Gagal membuka JSON mesh: %s" % MESH_JSON_PATH)
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return false
	var d: Dictionary = parsed as Dictionary
	var vs: Array = d["verts"] as Array
	var fs: Array = d["faces"] as Array

	var nv: int = vs.size()
	_base_pos.resize(nv)
	_base_b0.resize(nv); _base_w0.resize(nv)
	_base_b1.resize(nv); _base_w1.resize(nv)

	for i: int in range(nv):
		var v: Array = vs[i] as Array
		var pos: Vector3 = Vector3(float(v[0]), float(v[1]), float(v[2]))
		var b0: int = int(v[3]); var w0: float = float(v[4])
		var b1: int = int(v[5]); var w1: float = float(v[6])
		var b_dom: int = b0 if w0 >= w1 else b1

		# Terapkan kalibrasi bentuk final Base Doll (kepala oval super-elipsoid, pinggang alami, kaki natural!)
		if b_dom == 1:
			var h_blend: float = smoothstep(27.5, 29.8, pos.y)
			var hc: Vector3 = Vector3(0.0, 34.8, 0.0)
			var rel: Vector3 = pos - hc
			rel.x *= 0.91; rel.z *= 0.91; rel.y *= 0.95
			var r_xz: float = sqrt(rel.x * rel.x + rel.z * rel.z)
			if r_xz > 0.01:
				var ny: float = clampf(absf(rel.y) / 6.8, 0.0, 0.97)
				var ideal_r: float = 5.45 * pow(maxf(0.01, 1.0 - pow(ny, 2.6)), 1.0 / 2.6)
				var sc_r: float = lerpf(r_xz, ideal_r, 0.62) / r_xz
				rel.x *= sc_r; rel.z *= sc_r
			pos = pos.lerp(hc + rel, h_blend)
		elif b_dom == 2 or b_dom == 3:
			pos.x = -5.7 + (pos.x - (-5.7)) * 0.98
			pos.z *= 0.98
		elif b_dom == 4 or b_dom == 5:
			pos.x = 5.7 + (pos.x - 5.7) * 0.98
			pos.z *= 0.98
		elif b_dom == 6 or b_dom == 7:
			var ankle_t: float = exp(-pow((pos.y - 3.6) / 1.3, 2.0))
			var calf_t: float = exp(-pow((pos.y - 6.6) / 1.8, 2.0))
			var k_leg: float = 0.95 * (1.0 - 0.16 * ankle_t + 0.05 * calf_t)
			var lx: float = (pos.x - (-2.55)) * k_leg
			var lz: float = pos.z * k_leg
			if pos.y <= 3.8:
				var fb: float = 1.0 - smoothstep(1.6, 3.8, pos.y)
				var ang: float = -0.14 * fb
				var ca: float = cos(ang); var sa: float = sin(ang)
				var rlx: float = lx * ca - lz * sa - 0.35 * fb
				var rlz: float = lx * sa + lz * ca
				lx = rlx; lz = rlz
			pos.x = -2.55 + lx; pos.z = lz
		elif b_dom == 8 or b_dom == 9:
			var ankle_t: float = exp(-pow((pos.y - 3.6) / 1.3, 2.0))
			var calf_t: float = exp(-pow((pos.y - 6.6) / 1.8, 2.0))
			var k_leg: float = 0.95 * (1.0 - 0.16 * ankle_t + 0.05 * calf_t)
			var lx: float = (pos.x - 2.55) * k_leg
			var lz: float = pos.z * k_leg
			if pos.y <= 3.8:
				var fb: float = 1.0 - smoothstep(1.6, 3.8, pos.y)
				var ang: float = 0.14 * fb
				var ca: float = cos(ang); var sa: float = sin(ang)
				var rlx: float = lx * ca - lz * sa + 0.35 * fb
				var rlz: float = lx * sa + lz * ca
				lx = rlx; lz = rlz
			pos.x = 2.55 + lx; pos.z = lz
		elif b_dom == 0:
			var waist_t: float = exp(-pow((pos.y - 17.5) / 2.6, 2.0))
			pos.x *= (1.0 - 0.09 * waist_t)
			var chest_z: float = 0.96 if (pos.z > 0.0 and pos.y >= 20.0 and pos.y <= 25.5) else 1.00
			pos.z *= chest_z * (1.0 - 0.07 * waist_t)

		_base_pos[i] = pos
		_base_b0[i] = b0; _base_w0[i] = w0
		_base_b1[i] = b1; _base_w1[i] = w1

	var nf: int = fs.size()
	_base_faces_i.resize(nf * 4)
	_base_faces_lum.resize(nf)
	for i: int in range(nf):
		var fc: Array = fs[i] as Array
		_base_faces_i[i * 4 + 0] = int(fc[0])
		_base_faces_i[i * 4 + 1] = int(fc[1])
		_base_faces_i[i * 4 + 2] = int(fc[2])
		_base_faces_i[i * 4 + 3] = int(fc[3])
		var r: float = float(fc[4]) / 255.0
		var g: float = float(fc[5]) / 255.0
		var b: float = float(fc[6]) / 255.0
		var is_eye: bool = (b > r + 0.04) or (r > 0.88 and g > 0.90 and b > 0.92)
		_base_faces_lum[i] = 0.82 if is_eye else (r * 0.35 + g * 0.45 + b * 0.20)
	return true


func _build_dressed_mesh(rec: Dictionary) -> void:
	var top_s: String = str(rec["top_style"])
	var bot_s: String = str(rec["bottom_style"])
	var boot_s: String = str(rec["boots_style"])
	var hair_s: String = str(rec["hair_style"])

	# 1. Salin base mesh + sedikit inflasi (tebal kain/zirah/sepatu!) pada vertex yang berpakaian
	var nv: int = _base_pos.size()
	_v_pos.resize(nv)
	_v_b0 = _base_b0.duplicate(); _v_w0 = _base_w0.duplicate()
	_v_b1 = _base_b1.duplicate(); _v_w1 = _base_w1.duplicate()

	for i: int in range(nv):
		var p: Vector3 = _base_pos[i]
		var b_dom: int = _base_b0[i] if _base_w0[i] >= _base_w1[i] else _base_b1[i]
		var mat: int = _classify_body_material(p, b_dom, top_s, bot_s, boot_s)
		if mat == 2 or mat == 5 or mat == 6 or mat == 7:
			# Kain baju / zirah sedikit lebih tebal dari kulit
			var inf: float = 0.55 if (top_s == "armor" and b_dom == 0) else 0.36
			if b_dom == 0:
				var rad: float = sqrt(p.x * p.x + p.z * p.z)
				if rad > 0.1:
					p.x += (p.x / rad) * inf
					p.z += (p.z / rad) * inf
			elif b_dom == 2 or b_dom == 3:
				var ax: float = p.x - (-5.7)
				var rad2: float = sqrt(ax * ax + p.z * p.z)
				if rad2 > 0.1:
					p.x += (ax / rad2) * 0.30; p.z += (p.z / rad2) * 0.30
			elif b_dom == 4 or b_dom == 5:
				var ax2: float = p.x - 5.7
				var rad3: float = sqrt(ax2 * ax2 + p.z * p.z)
				if rad3 > 0.1:
					p.x += (ax2 / rad3) * 0.30; p.z += (p.z / rad3) * 0.30
		elif mat == 3 or mat == 4:
			var inf_l: float = 0.34 if mat == 4 else 0.24
			var cx_l: float = -2.55 if (b_dom == 6 or b_dom == 7) else (2.55 if (b_dom == 8 or b_dom == 9) else 0.0)
			var lx: float = p.x - cx_l
			var rad_l: float = sqrt(lx * lx + p.z * p.z)
			if rad_l > 0.1:
				p.x += (lx / rad_l) * inf_l; p.z += (p.z / rad_l) * inf_l
		_v_pos[i] = p

	# 2. Assign material & part per base face
	var nf: int = _base_faces_lum.size()
	_f_i = _base_faces_i.duplicate()
	_f_lum = _base_faces_lum.duplicate()
	_f_part.resize(nf)
	_f_mat.resize(nf)

	for fi: int in range(nf):
		var i0: int = _f_i[fi * 4 + 0]; var i1: int = _f_i[fi * 4 + 1]
		var i2: int = _f_i[fi * 4 + 2]; var i3: int = _f_i[fi * 4 + 3]
		var fc_pos: Vector3 = (_base_pos[i0] + _base_pos[i1] + _base_pos[i2] + _base_pos[i3]) * 0.25
		var b_dom: int = _base_b0[i0] if _base_w0[i0] >= _base_w1[i0] else _base_b1[i0]
		_f_part[fi] = _bone_to_part(b_dom)
		var mat: int = _classify_body_material(fc_pos, b_dom, top_s, bot_s, boot_s)
		_f_mat[fi] = mat
		if mat != 0:
			# Kain/zirah memakai shading 3D bersih (bukan tekstur otot kulit!)
			_f_lum[fi] = 0.80

	# 3. Tambahkan Geometri 3D Modular (Hair 3D, Skirt 3D, Armor Pauldrons 3D)!
	if hair_s != "none":
		_append_hair_3d(hair_s)
	if bot_s == "skirt":
		_append_skirt_3d()
	if top_s == "armor":
		_append_pauldrons_3d()


func _classify_body_material(p: Vector3, b_dom: int, top_s: String, bot_s: String, boot_s: String) -> int:
	# 0=skin, 1=hair, 2=top, 3=bottom, 4=boots, 5=belt, 6=buckle, 7=trim
	# 1. Footwear (y rendah pada kaki)
	if boot_s != "none" and (b_dom == 6 or b_dom == 7 or b_dom == 8 or b_dom == 9):
		var boot_h: float = 7.4 if boot_s == "greaves" else (5.6 if boot_s == "boots" else 3.6)
		if p.y <= boot_h:
			return 4

	# 2. Sabuk & Gesper (y = 14.2..16.2 pada torso jika memakai atasan)
	if top_s != "none" and b_dom == 0 and p.y >= 14.0 and p.y <= 15.9:
		if p.z > 1.2 and absf(p.x) <= 1.25:
			return 6 # gesper emas
		return 5 # sabuk kulit

	# 3. Atasan (Tunic / Shirt / Armor / Robe)
	if top_s != "none":
		# Torso (kecuali lubang kerah leher depan atas)
		if b_dom == 0 and p.y >= 12.6 and p.y <= 26.8:
			var is_collar_skin: bool = (p.y >= 24.8 and p.z > 1.0 and absf(p.x) < 2.2)
			if not is_collar_skin:
				if top_s == "robe" and p.y <= 13.8:
					return 7 # list emas bawah jubah
				return 2
		# Jubah panjang menutupi paha atas
		if top_s == "robe" and (b_dom == 6 or b_dom == 8) and p.y >= 8.5 and p.y <= 14.5:
			return 7 if p.y <= 9.6 else 2
		# Lengan baju
		if b_dom == 2 or b_dom == 3 or b_dom == 4 or b_dom == 5:
			var sleeve_min_y: float = 14.5 if (top_s == "shirt" or top_s == "robe") else 19.6
			if p.y >= sleeve_min_y and p.y <= 26.5:
				return 2

	# 4. Bawahan (Pants / Shorts / Skirt base)
	if bot_s != "none":
		if (b_dom == 6 or b_dom == 7 or b_dom == 8 or b_dom == 9) or (b_dom == 0 and p.y < 14.0):
			var bot_min_y: float = 9.0 if bot_s == "shorts" else (10.5 if bot_s == "skirt" else 4.5)
			if p.y >= bot_min_y and p.y <= 14.2:
				return 3
	return 0


func _append_hair_3d(style: String) -> void:
	# Bangun kubah rambut 3D nyata di sekitar kepala (hc = 0, 34.8, 0), terikat 100% pada Bone 1 (Head)!
	var hc: Vector3 = Vector3(0.0, 34.8, 0.0)
	var u_seg: int = 20
	var v_seg: int = 12
	var start_v: int = _v_pos.size()

	for iv: int in range(v_seg + 1):
		var vf: float = float(iv) / float(v_seg) # 0 = puncak kepala, 1 = bawah rambut
		var phi: float = vf * PI * 0.88
		for iu: int in range(u_seg):
			var theta: float = (float(iu) / float(u_seg)) * TAU # 0 = +Z (depan wajah), PI = -Z (belakang)
			var sx: float = sin(theta)
			var sz: float = cos(theta)
			var is_front: float = maxf(0.0, sz) # 1 di tengah dahi/wajah, 0 di belakang

			# Kubah rambut mengikuti bentuk super-elipsoid kepala (+1.1 unit di luar tengkorak) -> 0% botak tembus!
			var r_rad: float = 6.55
			var y_top: float = 7.65
			var y_bot: float = -4.6

			if style == "spiky":
				var spike: float = 0.50 * absf(sin(theta * 5.0 + 0.6)) * sin(phi)
				r_rad = 6.55 + spike
				y_top = 7.85 + 0.40 * absf(cos(theta * 3.0))
				y_bot = lerpf(-5.0, 1.3 - 0.6 * absf(sin(theta * 4.0)), pow(is_front, 0.70))
			elif style == "bob":
				r_rad = 6.70
				y_top = 7.60
				y_bot = lerpf(-6.0, 1.6, pow(is_front, 0.85))
			elif style == "short":
				r_rad = 6.35
				y_top = 7.45
				y_bot = lerpf(-4.2, 1.9, pow(is_front, 0.65))
			elif style == "long":
				r_rad = 6.65
				y_top = 7.60
				y_bot = lerpf(-11.8, 1.7, pow(is_front, 0.78))

			var py: float = lerpf(y_top, y_bot, vf)
			# Radius horizontal mengikuti kurva super-elipsoid (lebar penuh di ubun-ubun & pelipis!)
			var r_hor: float = r_rad
			if py > 0.0:
				var ny_h: float = clampf(py / y_top, 0.0, 0.99)
				r_hor = r_rad * pow(maxf(0.01, 1.0 - pow(ny_h, 2.8)), 1.0 / 2.8)
			var px: float = sx * r_hor
			var pz: float = sz * r_hor
			# Untuk rambut panjang di bagian bawah, sedikit mundur (-Z) agar tidak menembus punggung
			if style == "long" and py < -4.2 and sz < 0.0:
				pz -= (-4.2 - py) * 0.14

			_v_pos.append(hc + Vector3(px, py, pz))
			_v_b0.append(1); _v_w0.append(1.0)
			_v_b1.append(0); _v_w1.append(0.0)

	for iv: int in range(v_seg):
		for iu: int in range(u_seg):
			var iu2: int = (iu + 1) % u_seg
			var i0: int = start_v + iv * u_seg + iu
			var i1: int = start_v + (iv + 1) * u_seg + iu
			var i2: int = start_v + (iv + 1) * u_seg + iu2
			var i3: int = start_v + iv * u_seg + iu2
			# Lewati lubang wajah depan bawah agar mata & pipi tetap bersih terlihat!
			var mid: Vector3 = (_v_pos[i0] + _v_pos[i1] + _v_pos[i2] + _v_pos[i3]) * 0.25
			if mid.z > 2.0 and mid.y < 36.2:
				continue
			_f_i.append(i0); _f_i.append(i1); _f_i.append(i2); _f_i.append(i3)
			_f_lum.append(0.80)
			_f_part.append(1) # Head part
			_f_mat.append(1)  # Hair material


func _append_skirt_3d() -> void:
	# Rok A-line 3D mengembang lembut di pinggang -> paha, ikut mengayun halus saat Walk/Run!
	var u_seg: int = 16
	var v_seg: int = 5
	var start_v: int = _v_pos.size()
	for iv: int in range(v_seg + 1):
		var vf: float = float(iv) / float(v_seg)
		var y: float = lerpf(14.6, 8.2, vf)
		var rx: float = lerpf(4.4, 5.9, vf)
		var rz: float = lerpf(3.6, 5.2, vf)
		for iu: int in range(u_seg):
			var theta: float = (float(iu) / float(u_seg)) * TAU
			var px: float = sin(theta) * rx
			var pz: float = cos(theta) * rz
			_v_pos.append(Vector3(px, y, pz))
			var b_leg: int = 6 if px < 0.0 else 8
			var leg_w: float = vf * 0.55 * smoothstep(0.5, 2.5, absf(px))
			_v_b0.append(b_leg); _v_w0.append(leg_w)
			_v_b1.append(0);     _v_w1.append(1.0 - leg_w)

	for iv: int in range(v_seg):
		for iu: int in range(u_seg):
			var iu2: int = (iu + 1) % u_seg
			var i0: int = start_v + iv * u_seg + iu
			var i1: int = start_v + (iv + 1) * u_seg + iu
			var i2: int = start_v + (iv + 1) * u_seg + iu2
			var i3: int = start_v + iv * u_seg + iu2
			_f_i.append(i0); _f_i.append(i1); _f_i.append(i2); _f_i.append(i3)
			_f_lum.append(0.80)
			_f_part.append(0)
			_f_mat.append(3) # Bottom material


func _append_pauldrons_3d() -> void:
	# Pelindung bahu (pauldrons) 3D untuk zirah ksatria, menempel pada lengan atas kiri & kanan!
	for side: int in [-1, 1]:
		var cx: float = float(side) * 5.6
		var cy: float = 24.4
		var bone_id: int = 2 if side < 0 else 4
		var part_id: int = 2 if side < 0 else 3
		var u_seg: int = 12
		var v_seg: int = 4
		var start_v: int = _v_pos.size()
		for iv: int in range(v_seg + 1):
			var vf: float = float(iv) / float(v_seg)
			var phi: float = vf * PI * 0.62
			for iu: int in range(u_seg):
				var th: float = (float(iu) / float(u_seg)) * TAU
				var px: float = cx + sin(th) * sin(phi) * 2.5
				var pz: float = cos(th) * sin(phi) * 2.5
				var py: float = cy + cos(phi) * 2.1
				_v_pos.append(Vector3(px, py, pz))
				_v_b0.append(bone_id); _v_w0.append(0.65)
				_v_b1.append(0);       _v_w1.append(0.35)
		for iv: int in range(v_seg):
			for iu: int in range(u_seg):
				var iu2: int = (iu + 1) % u_seg
				var i0: int = start_v + iv * u_seg + iu
				var i1: int = start_v + (iv + 1) * u_seg + iu
				var i2: int = start_v + (iv + 1) * u_seg + iu2
				var i3: int = start_v + iv * u_seg + iu2
				_f_i.append(i0); _f_i.append(i1); _f_i.append(i2); _f_i.append(i3)
				_f_lum.append(0.85)
				_f_part.append(part_id)
				_f_mat.append(2) # Armor material


func _build_palettes(rec: Dictionary) -> Dictionary:
	# Setiap material punya 3-step pastel toon ramp: [HI, MID, SH]
	var skin_map: Dictionary = {
		"light": [Color.html("#FFF0D4"), Color.html("#FCD6B4"), Color.html("#DC9A74")],
		"warm":  [Color.html("#FCE4BC"), Color.html("#F6C498"), Color.html("#D4865E")],
		"tan":   [Color.html("#E8B88A"), Color.html("#D49B6A"), Color.html("#A86C42")],
		"dark":  [Color.html("#B87E56"), Color.html("#96603E"), Color.html("#6E4228")],
	}
	var eye_map: Dictionary = {
		"blue":    [Color.html("#E8F2FA"), Color.html("#B4D4EA"), Color.html("#1E80BC"), Color.html("#14526C")],
		"emerald": [Color.html("#ECFAF2"), Color.html("#B6E6CC"), Color.html("#229A5E"), Color.html("#14623A")],
		"amber":   [Color.html("#FDF6E8"), Color.html("#F0D6A8"), Color.html("#C87A1E"), Color.html("#7E4810")],
		"violet":  [Color.html("#F4EEFC"), Color.html("#D2BCEC"), Color.html("#7A44C8"), Color.html("#4A2484")],
	}
	var cloth_map: Dictionary = {
		"dark_brown":   [Color.html("#7A5238"), Color.html("#583824"), Color.html("#3A2216")],
		"brown":        [Color.html("#A46E44"), Color.html("#7C4E2E"), Color.html("#54321C")],
		"chestnut":     [Color.html("#C87846"), Color.html("#9C522C"), Color.html("#6E341A")],
		"slate":        [Color.html("#8894A4"), Color.html("#5C6676"), Color.html("#3C4452")],
		"silver":       [Color.html("#F0F4FA"), Color.html("#C4CEDE"), Color.html("#8C98AC")],
		"forest":       [Color.html("#6EA85C"), Color.html("#4A7E3E"), Color.html("#2E5628")],
		"crimson":      [Color.html("#DC6258"), Color.html("#B43E38"), Color.html("#7E2422")],
		"cream":        [Color.html("#FAF0D8"), Color.html("#E4D2AE"), Color.html("#BAA47E")],
		"steel":        [Color.html("#DCE6F2"), Color.html("#A4B4C8"), Color.html("#6E7E94")],
		"navy":         [Color.html("#5C749E"), Color.html("#3E5278"), Color.html("#263452")],
		"royal_blue":   [Color.html("#5C86CC"), Color.html("#3A5FA4"), Color.html("#243E72")],
		"dark_leather": [Color.html("#6E4A34"), Color.html("#4E3222"), Color.html("#321E14")],
	}
	return {
		0: skin_map.get(str(rec["skin"]), skin_map["warm"]),
		1: cloth_map.get(str(rec["hair_color"]), cloth_map["dark_brown"]),
		2: cloth_map.get(str(rec["top_color"]), cloth_map["forest"]),
		3: cloth_map.get(str(rec["bottom_color"]), cloth_map["brown"]),
		4: cloth_map.get(str(rec["boots_color"]), cloth_map["dark_leather"]),
		5: [Color.html("#8E5A38"), Color.html("#683E24"), Color.html("#462616")], # belt
		6: [Color.html("#FCE288"), Color.html("#E0B244"), Color.html("#A87A20")], # gold buckle
		7: [Color.html("#FAE08C"), Color.html("#D8AE48"), Color.html("#9E7622")], # gold trim
		"eye": eye_map.get(str(rec["eye"]), eye_map["blue"]),
	}


func _bake_anim_8dir(anim: String, frame_n: int, ramps: Dictionary, rec: Dictionary) -> Image:
	var angles5: Array[float] = [0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI]
	var period: float = TAU / (2.5 if anim == "idle" else (6.0 if anim == "walk" else 9.5))
	var sheet: Image = Image.create(CELL_W * frame_n, CELL_H * 8, false, Image.FORMAT_RGBA8)
	for ai: int in range(5):
		for fi: int in range(frame_n):
			var phase_t: float = (float(fi) / float(frame_n)) * period
			var im: Image = _render_frame(angles5[ai], phase_t, anim, ramps)
			if anim == "idle" and (ai == 0 or ai == 4) and str(rec["hair_style"]) != "spiky":
				_enforce_lr_symmetry(im)
			sheet.blit_rect(im, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, ai * CELL_H))
	_fill_mirrored_east_rows(sheet, frame_n)
	return sheet


func _render_frame(yaw: float, t: float, anim: String, ramps: Dictionary) -> Image:
	var s_tr: Array[Transform3D] = _compute_skin_transforms(t, anim)
	var nv: int = _v_pos.size()
	var cam_v: Array[Vector3] = []
	cam_v.resize(nv)

	var cy: float = cos(yaw); var sy: float = sin(yaw)
	for i: int in range(nv):
		var p: Vector3 = _v_pos[i]
		var sp: Vector3 = s_tr[_v_b0[i]] * p
		var w1: float = _v_w1[i]
		if w1 > 0.001:
			sp = sp * _v_w0[i] + (s_tr[_v_b1[i]] * p) * w1
		cam_v[i] = Vector3(sp.x * cy - sp.z * sy, sp.y, sp.x * sy + sp.z * cy)

	var sw: int = CELL_W * SS; var sh: int = CELL_H * SS; var sz: int = sw * sh
	var zbuf: PackedFloat32Array = PackedFloat32Array()
	var cbuf: Array[Color] = []
	var pbuf: PackedInt32Array = PackedInt32Array()
	var mbuf: PackedInt32Array = PackedInt32Array()
	zbuf.resize(sz); cbuf.resize(sz); pbuf.resize(sz); mbuf.resize(sz)
	for k: int in range(sz):
		zbuf[k] = -1e9; cbuf[k] = Color(0, 0, 0, 0); pbuf[k] = -1; mbuf[k] = -1

	var light_dir: Vector3 = Vector3(-0.32, 0.52, 0.79).normalized()
	var cx_s: float = float(CELL_W) * 0.5 * float(SS)
	var foot_y_s: float = 44.5 * float(SS)
	var sc_s: float = float(SS)

	var nf: int = _f_mat.size()
	for fi: int in range(nf):
		var v0: Vector3 = cam_v[_f_i[fi * 4 + 0]]
		var v1: Vector3 = cam_v[_f_i[fi * 4 + 1]]
		var v2: Vector3 = cam_v[_f_i[fi * 4 + 2]]
		var v3: Vector3 = cam_v[_f_i[fi * 4 + 3]]
		var nrm: Vector3 = (v1 - v0).cross(v3 - v0)
		if nrm.z <= 0.0:
			continue
		var nl: float = nrm.length()
		if nl < 1e-6:
			continue
		nrm /= nl

		var mat_id: int = _f_mat[fi]
		var ramp: Array = ramps[mat_id] as Array
		var ndl: float = clampf(nrm.dot(light_dir), 0.0, 1.0)
		var tone: float = _f_lum[fi] * 0.60 + (0.36 + 0.64 * ndl) * 0.40
		var col: Color = ramp[0] as Color if tone >= 0.885 else (ramp[1] as Color if tone >= 0.755 else ramp[2] as Color)

		var p0: Vector3 = Vector3(cx_s + v0.x * sc_s, foot_y_s - v0.y * sc_s, v0.z)
		var p1: Vector3 = Vector3(cx_s + v1.x * sc_s, foot_y_s - v1.y * sc_s, v1.z)
		var p2: Vector3 = Vector3(cx_s + v2.x * sc_s, foot_y_s - v2.y * sc_s, v2.z)
		var p3: Vector3 = Vector3(cx_s + v3.x * sc_s, foot_y_s - v3.y * sc_s, v3.z)
		_raster_tri(p0, p1, p2, col, _f_part[fi], mat_id, sw, sh, zbuf, cbuf, pbuf, mbuf)
		_raster_tri(p0, p2, p3, col, _f_part[fi], mat_id, sw, sh, zbuf, cbuf, pbuf, mbuf)

	# Downsample 2x2 ke 48x48
	var g_col: Array[Color] = []
	var g_part: PackedInt32Array = PackedInt32Array()
	var g_mat: PackedInt32Array = PackedInt32Array()
	var g_z: PackedFloat32Array = PackedFloat32Array()
	var g_eye: PackedByteArray = PackedByteArray()
	g_col.resize(CELL_W * CELL_H); g_part.resize(CELL_W * CELL_H)
	g_mat.resize(CELL_W * CELL_H); g_z.resize(CELL_W * CELL_H); g_eye.resize(CELL_W * CELL_H)

	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var gi: int = py * CELL_W + px
			var best_z: float = -1e9; var best_c: Color = Color(0, 0, 0, 0)
			var best_p: int = -1; var best_m: int = -1; var solid_cnt: int = 0
			for oy: int in range(SS):
				for ox: int in range(SS):
					var si: int = (py * SS + oy) * sw + (px * SS + ox)
					if cbuf[si].a > 0.5:
						solid_cnt += 1
						if zbuf[si] > best_z:
							best_z = zbuf[si]; best_c = cbuf[si]; best_p = pbuf[si]; best_m = mbuf[si]
			if solid_cnt >= 2:
				g_col[gi] = best_c; g_part[gi] = best_p; g_mat[gi] = best_m; g_z[gi] = best_z
			else:
				g_col[gi] = Color(0, 0, 0, 0); g_part[gi] = -1; g_mat[gi] = -1; g_z[gi] = -1e9

	# Stamp mata konsisten 2x3 (hanya di kulit wajah, tidak menimpa poni rambut!)
	_stamp_consistent_eyes(g_col, g_part, g_mat, g_eye, s_tr[1], yaw, ramps["eye"] as Array)

	# Outline 1px luar + crease internal 1px (dagu, batas rambut/baju/lengan/kaki silang)
	var out_col: Array[Color] = g_col.duplicate()
	for py: int in range(1, CELL_H - 1):
		for px: int in range(1, CELL_W - 1):
			var gi: int = py * CELL_W + px
			if g_col[gi].a < 0.5 or g_eye[gi] == 1:
				continue
			var p_here: int = g_part[gi]; var m_here: int = g_mat[gi]; var z_here: float = g_z[gi]
			var strong: bool = false; var soft: bool = false
			for nb: Vector2i in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
				var ni: int = (py + nb.y) * CELL_W + (px + nb.x)
				if g_col[ni].a < 0.5: continue
				var p_nb: int = g_part[ni]; var m_nb: int = g_mat[ni]; var z_nb: float = g_z[ni]
				if yaw <= PI * 0.55 and p_nb == 1 and p_here == 0 and nb.y == -1 and z_nb > z_here + 0.12:
					strong = true
				elif (p_nb == 2 or p_nb == 3) and p_here == 0 and nb.y == 0 and py >= 22:
					soft = true
				elif (p_nb == 2 or p_nb == 3) and (p_here == 0 or p_here == 4 or p_here == 5) and z_nb > z_here + 1.1:
					soft = true
				elif ((p_nb == 4 and p_here == 5) or (p_nb == 5 and p_here == 4)) and z_nb > z_here + 1.4:
					soft = true
				elif m_nb == 1 and m_here == 0 and nb.y == -1 and z_nb > z_here + 0.35:
					soft = true # garis poni tipis di atas dahi
			if strong:
				out_col[gi] = COL_OUTLINE
			elif soft:
				out_col[gi] = out_col[gi].darkened(0.45)

	# Outer 1px silhouette outline (4-connected)
	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var gi: int = py * CELL_W + px
			if g_col[gi].a > 0.5:
				continue
			var touches: bool = false
			if px > 0 and g_col[gi - 1].a > 0.5: touches = true
			elif px < CELL_W - 1 and g_col[gi + 1].a > 0.5: touches = true
			elif py > 0 and g_col[gi - CELL_W].a > 0.5: touches = true
			elif py < CELL_H - 1 and g_col[gi + CELL_W].a > 0.5: touches = true
			if touches:
				out_col[gi] = COL_OUTLINE

	var im: Image = Image.create(CELL_W, CELL_H, false, Image.FORMAT_RGBA8)
	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var c: Color = out_col[py * CELL_W + px]
			if c.a > 0.5:
				im.set_pixel(px, py, c)
	return im


func _stamp_consistent_eyes(g_col: Array[Color], g_part: PackedInt32Array, g_mat: PackedInt32Array, g_eye: PackedByteArray, head_tr: Transform3D, yaw: float, eye_ramp: Array) -> void:
	if yaw > PI * 0.55:
		return
	var cy: float = cos(yaw); var sy: float = sin(yaw)
	var h_ref: Vector3 = head_tr * Vector3(0.0, 34.4, 0.0)
	var cx: int = int(roundf(float(CELL_W) * 0.5 + (h_ref.x * cy - h_ref.z * sy)))
	var ey: int = int(roundf(44.5 - h_ref.y))

	var stamps: Array = []
	if yaw < 0.30:
		stamps = [
			[-3, -1, 0], [-2, -1, 3],   [1, -1, 3], [2, -1, 0],
			[-3,  0, 0], [-2,  0, 2],   [1,  0, 2], [2,  0, 0],
			[-3,  1, 1], [-2,  1, 2],   [1,  1, 2], [2,  1, 1],
		]
	elif yaw < 1.15:
		stamps = [
			[-4, -1, 3], [-3, -1, 0],   [-1, -1, 3], [0, -1, 0],
			[-4,  0, 2], [-3,  0, 0],   [-1,  0, 2], [0,  0, 0],
			[-4,  1, 2], [-3,  1, 1],   [-1,  1, 2], [0,  1, 1],
		]
	else:
		stamps = [
			[-5, -1, 3], [-4, -1, 0],
			[-5,  0, 2], [-4,  0, 0],
			[-5,  1, 2], [-4,  1, 1],
		]

	for st_var: Variant in stamps:
		var st: Array = st_var as Array
		var px: int = cx + int(st[0]); var py: int = ey + int(st[1])
		if px >= 1 and px < CELL_W - 1 and py >= 1 and py < CELL_H - 1:
			var gi: int = py * CELL_W + px
			if g_col[gi].a > 0.5 and g_part[gi] == 1 and g_mat[gi] == 0:
				g_col[gi] = eye_ramp[int(st[2])] as Color
				g_eye[gi] = 1


func _compute_skin_transforms(t: float, anim: String) -> Array[Transform3D]:
	var bob_y: float = 0.0; var torso_pitch: float = 0.0; var torso_twist: float = 0.0; var head_pitch: float = 0.0
	var arm_lx: float = 0.0; var arm_rx: float = 0.0; var elb_lx: float = 0.0; var elb_rx: float = 0.0
	var leg_lx: float = 0.0; var leg_rx: float = 0.0; var knee_lx: float = 0.0; var knee_rx: float = 0.0

	if anim == "idle":
		bob_y = sin(t * 2.5) * 0.35
		elb_lx = -0.04; elb_rx = -0.04
	elif anim == "walk":
		var w: float = t * 6.0; var s: float = sin(w); var c: float = cos(w)
		bob_y = absf(c) * 0.85 - 0.25; torso_pitch = 0.05; torso_twist = s * 0.07; head_pitch = -0.02
		leg_lx = -s * 0.48; leg_rx = s * 0.48
		knee_lx = maxf(0.0, c) * 0.54 + maxf(0.0, -s) * 0.10
		knee_rx = maxf(0.0, -c) * 0.54 + maxf(0.0, s) * 0.10
		arm_lx = s * 0.42; arm_rx = -s * 0.42
		elb_lx = -0.14 - maxf(0.0, -s) * 0.28; elb_rx = -0.14 - maxf(0.0, s) * 0.28
	elif anim == "run":
		var w: float = t * 9.5; var s: float = sin(w); var c: float = cos(w)
		bob_y = absf(c) * 1.65 - 0.60; torso_pitch = 0.18; torso_twist = s * 0.14; head_pitch = -0.08
		leg_lx = -s * 0.78; leg_rx = s * 0.78
		knee_lx = maxf(0.0, c) * 0.96 + maxf(0.0, -s) * 0.22
		knee_rx = maxf(0.0, -c) * 0.96 + maxf(0.0, s) * 0.22
		arm_lx = s * 0.82; arm_rx = -s * 0.82
		elb_lx = -0.68 - maxf(0.0, -s) * 0.28; elb_rx = -0.68 - maxf(0.0, s) * 0.28

	var m_root: Transform3D = Transform3D(Basis.IDENTITY, Vector3(0.0, BIND_PIV[0].y + bob_y, 0.0))
	var w_tr: Array[Transform3D] = []
	w_tr.resize(10)
	w_tr[0] = m_root * Transform3D(Basis(Vector3.UP, torso_twist) * Basis(Vector3.RIGHT, torso_pitch), Vector3.ZERO)
	w_tr[1] = w_tr[0] * Transform3D(Basis(Vector3.RIGHT, head_pitch), Vector3(0.0, BIND_PIV[1].y - BIND_PIV[0].y, 0.0))
	w_tr[2] = w_tr[0] * Transform3D(Basis(Vector3.RIGHT, arm_lx), Vector3(BIND_PIV[2].x, BIND_PIV[2].y - BIND_PIV[0].y, 0.0))
	w_tr[3] = w_tr[2] * Transform3D(Basis(Vector3.RIGHT, elb_lx), Vector3(0.0, BIND_PIV[3].y - BIND_PIV[2].y, 0.0))
	w_tr[4] = w_tr[0] * Transform3D(Basis(Vector3.RIGHT, arm_rx), Vector3(BIND_PIV[4].x, BIND_PIV[4].y - BIND_PIV[0].y, 0.0))
	w_tr[5] = w_tr[4] * Transform3D(Basis(Vector3.RIGHT, elb_rx), Vector3(0.0, BIND_PIV[5].y - BIND_PIV[4].y, 0.0))
	w_tr[6] = m_root * Transform3D(Basis(Vector3.RIGHT, leg_lx), Vector3(BIND_PIV[6].x, BIND_PIV[6].y - BIND_PIV[0].y, 0.0))
	w_tr[7] = w_tr[6] * Transform3D(Basis(Vector3.RIGHT, knee_lx), Vector3(0.0, BIND_PIV[7].y - BIND_PIV[6].y, 0.0))
	w_tr[8] = m_root * Transform3D(Basis(Vector3.RIGHT, leg_rx), Vector3(BIND_PIV[8].x, BIND_PIV[8].y - BIND_PIV[0].y, 0.0))
	w_tr[9] = w_tr[8] * Transform3D(Basis(Vector3.RIGHT, knee_rx), Vector3(0.0, BIND_PIV[9].y - BIND_PIV[8].y, 0.0))

	var s_tr: Array[Transform3D] = []
	s_tr.resize(10)
	for i: int in range(10):
		s_tr[i] = w_tr[i] * Transform3D(Basis.IDENTITY, -BIND_PIV[i])
	return s_tr


func _raster_tri(p0: Vector3, p1: Vector3, p2: Vector3, col: Color, part_id: int, mat_id: int, sw: int, sh: int, zbuf: PackedFloat32Array, cbuf: Array[Color], pbuf: PackedInt32Array, mbuf: PackedInt32Array) -> void:
	var min_x: int = clampi(int(floorf(minf(p0.x, minf(p1.x, p2.x)))), 0, sw - 1)
	var max_x: int = clampi(int(ceilf(maxf(p0.x, maxf(p1.x, p2.x)))), 0, sw - 1)
	var min_y: int = clampi(int(floorf(minf(p0.y, minf(p1.y, p2.y)))), 0, sh - 1)
	var max_y: int = clampi(int(ceilf(maxf(p0.y, maxf(p1.y, p2.y)))), 0, sh - 1)
	var area: float = (p1.x - p0.x) * (p2.y - p0.y) - (p2.x - p0.x) * (p1.y - p0.y)
	if absf(area) < 1e-5:
		return
	var inv_area: float = 1.0 / area
	for y: int in range(min_y, max_y + 1):
		var fy: float = float(y) + 0.5
		for x: int in range(min_x, max_x + 1):
			var fx: float = float(x) + 0.5
			var w0: float = ((p1.x - fx) * (p2.y - fy) - (p2.x - fx) * (p1.y - fy)) * inv_area
			var w1: float = ((p2.x - fx) * (p0.y - fy) - (p0.x - fx) * (p2.y - fy)) * inv_area
			var w2: float = 1.0 - w0 - w1
			if w0 >= -0.001 and w1 >= -0.001 and w2 >= -0.001:
				var z: float = w0 * p0.z + w1 * p1.z + w2 * p2.z
				var idx: int = y * sw + x
				if z > zbuf[idx]:
					zbuf[idx] = z; cbuf[idx] = col; pbuf[idx] = part_id; mbuf[idx] = mat_id


func _bone_to_part(b: int) -> int:
	match b:
		0: return 0
		1: return 1
		2, 3: return 2
		4, 5: return 3
		6, 7: return 4
		8, 9: return 5
		_: return 0


func _enforce_lr_symmetry(im: Image) -> void:
	for y: int in range(CELL_H):
		for x: int in range(CELL_W / 2):
			im.set_pixel(CELL_W - 1 - x, y, im.get_pixel(x, y))


func _fill_mirrored_east_rows(sheet: Image, frame_n: int) -> void:
	for pr: Vector2i in [Vector2i(3, 5), Vector2i(2, 6), Vector2i(1, 7)]:
		for fi: int in range(frame_n):
			var cell: Image = sheet.get_region(Rect2i(fi * CELL_W, pr.x * CELL_H, CELL_W, CELL_H))
			cell.flip_x()
			sheet.blit_rect(cell, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, pr.y * CELL_H))
