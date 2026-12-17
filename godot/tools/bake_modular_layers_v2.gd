@tool
extends SceneTree
const ActionMotion = preload("res://assets/rig_3d_v2/v2_action_motion.gd")
const BakeRig = preload("res://tools/v2_items/v2_bake_rig.gd")
const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")
## Modular Outfit, Hair & Weapon 3D-to-2D Paperdoll Layer Baker (V2 — Separated Pipeline)
## 100% Static-Typed GDScript (0 file Python).
## Tidak menyentuh file utama milik pemilik; seluruh output ke godot/assets/rig_3d_v2/layers/ & scratch/.
## Membake layer terpisah beroklusi Z-buffer 3D penuh di atas Base Doll V2 (human_doll_3d_v2_data.json):
## - 4 Rambut  : spiky, bob, short, long (+ back layer untuk long)
## - 4 Atasan  : tunic, leather_vest, iron_armor, mage_robe
## - 3 Bawahan : pants, shorts, skirt
## - 3 Sepatu  : boots, shoes, greaves
## - 4 Senjata : sword, axe, spear, staff (front + back layer 8 arah asli tanpa mirror cacat!)
## Masing-masing dibake dalam 5 warna kanonik (HI/MID/SH + TRIM_HI/TRIM_SH + OUTLINE) agar bisa
## di-recolor bebas secara real-time di Godot menggunakan modular_recolor_v2.gdshader!

const MESH_JSON_PATH: String = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/human_doll_3d_v2_data.json"
const BASE_IDLE_PATH: String = "res://assets/rig_3d_v2/human_doll_2d_v2_idle_8dir.png"
const BASE_WALK_PATH: String = "res://assets/rig_3d_v2/human_doll_2d_v2_walk_8dir.png"
const BASE_RUN_PATH: String  = "res://assets/rig_3d_v2/human_doll_2d_v2_run_8dir.png"
## OUT_DIR / V2_LAYERS_OUT (opsional) mengalihkan hasil bake ke folder lain untuk preview/uji regresi.
var out_layers_dir: String = _resolve_out_layers_dir()

const OUT_SHOWCASE_4X: String = "/Users/herlambang/Documents/legend-lumina/docs/previews/v2_pakem_6col_outfit_showcase.png"
const OUT_WALK_MIX_4X: String = "/Users/herlambang/Documents/legend-lumina/docs/previews/v2_pakem_6col_outfit_walk_strip.png"

var CELL_W: int = 48
var CELL_H: int = 48
const SS: int = 3 # 3x3 supersampling agar seluruh lengkungan rambut, kerah, zirah, & jubah halus anti-kotak!
const CAM_PITCH_RAD: float = deg_to_rad(35.0)
const CAM_SC: float = 1.14
var CAM_FOOT_Y: float = 43.0

# 7 warna kanonik untuk recolor runtime via modular_recolor_v2.gdshader (6 warna isi + 1 outline):
# 1=HI, 2=MID, 3=SH, 4=TRIM_HI, 5=TRIM_SH, 6=OUTLINE, 7=MID_SH
const CANON_PAL: Array[Color] = [
	Color(0.0, 0.0, 0.0, 0.0),
	Color(240.0 / 255.0, 240.0 / 255.0, 240.0 / 255.0, 1.0), # 1 HI
	Color(192.0 / 255.0, 192.0 / 255.0, 192.0 / 255.0, 1.0), # 2 MID
	Color(104.0 / 255.0, 104.0 / 255.0, 104.0 / 255.0, 1.0), # 3 SH
	Color(240.0 / 255.0, 208.0 / 255.0, 112.0 / 255.0, 1.0), # 4 TRIM_HI
	Color(184.0 / 255.0, 136.0 / 255.0,  48.0 / 255.0, 1.0), # 5 TRIM_SH
	Color( 62.0 / 255.0,  34.0 / 255.0,  26.0 / 255.0, 1.0), # 6 OUTLINE
	Color(148.0 / 255.0, 148.0 / 255.0, 148.0 / 255.0, 1.0), # 7 MID_SH (gradasi 6-warna outfit!)
]

var _bind_piv: Array[Vector3] = []
var _base_pos: Array[Vector3] = []
var _base_nrm: Array[Vector3] = []
var _base_b0: PackedInt32Array = PackedInt32Array()
var _base_w0: PackedFloat32Array = PackedFloat32Array()
var _base_b1: PackedInt32Array = PackedInt32Array()
var _base_w1: PackedFloat32Array = PackedFloat32Array()
var _base_part: PackedInt32Array = PackedInt32Array()
var _base_fi: PackedInt32Array = PackedInt32Array()

# Cache body Z-buffer per key "anim_dir_frame" -> PackedFloat32Array
var _body_z_cache: Dictionary = {}
# Cache skin transforms per key "anim_frame" -> Array[Transform3D]
var _tr_cache: Dictionary = {}

# Buffer kerja untuk 1 item modular
var _iv: Array[Vector3] = []
var _ib0: PackedInt32Array = PackedInt32Array()
var _iw0: PackedFloat32Array = PackedFloat32Array()
var _ib1: PackedInt32Array = PackedInt32Array()
var _iw1: PackedFloat32Array = PackedFloat32Array()
var _ifi: PackedInt32Array = PackedInt32Array() # 4 ints/quad
var _imat: PackedInt32Array = PackedInt32Array() # 0=main, 1=trim_hi, 2=trim_sh
var _isid: PackedInt32Array = PackedInt32Array() # strand ID per quad (0=shell, 1..N=strand/loft)
var _mesh: V2ItemMesh = V2ItemMesh.new()
const HAIR_PATTERNS := {
	"hair_arka_ref": Rect2i(0, 0, 24, 20),
	"hair_spiky": Rect2i(0, 0, 28, 30),
	"hair_ponytail": Rect2i(0, 30, 28, 30),
}
var _hair_cell: Rect2i
var _pattern_hair: Image
var _pattern_body: Image

func _init() -> void:
	if OS.get_environment("ONLY_ACTIONS") == "1":
		CELL_W = 80
		CELL_H = 80
		CAM_FOOT_Y = 59.0
	print_rich("[b]bake_modular_layers_v2:[/b] Memuat Base Doll V2 & menyiapkan cache Z-buffer 3D...")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_layers_dir))
	if not _load_base_mesh():
		quit(1)
		return

	_precompute_body_zbuffers()

	var only_wpn: bool = (OS.get_environment("ONLY_WEAPONS") == "1")
	var only_hair: bool = (OS.get_environment("ONLY_HAIR") == "1")
	var only_actions: bool = (OS.get_environment("ONLY_ACTIONS") == "1")
	# Item dibaca dari katalog data (items/defs/*.tres), bukan daftar hardcode.
	for d: V2ItemDef in V2ItemCatalog.all_defs():
		if only_wpn and d.slot != "weapon":
			continue
		if only_hair and d.slot != "hair":
			continue
		if only_actions and not d.bake_in_actions:
			continue
		if not _want(str(d.id)):
			continue
		if HAIR_PATTERNS.has(str(d.id)):
			_hair_cell = HAIR_PATTERNS[str(d.id)]
			var arka := d.id == &"hair_arka_ref"
			var path := "res://../tools/art/arka_hair_35.png" if arka else "res://../tools/art/jabrik_kuncir_35.png"
			_pattern_hair = Image.load_from_file(ProjectSettings.globalize_path(path))
			if _pattern_hair == null or _pattern_hair.get_size() != (Vector2i(192, 20) if arka else Vector2i(224, 60)):
				push_error("Ukuran pola rambut tidak sesuai: " + path)
				quit(1)
				return
		if (not HAIR_PATTERNS.has(str(d.id)) or d.split_back) and not _build_item(d):
			continue
		_bake_item_sheets(str(d.id), d.mirror_loco and not only_actions, d.split_back)

	# 6. Render Preview Audit Visual Full-Color (4 Outfit + Senjata Mix-and-Match!)
	if not only_actions and OS.get_environment("ONLY_ITEMS") == "" and OS.get_environment("ONLY_ANIMS") == "" and OS.get_environment("V2_LAYERS_OUT") == "" and OS.get_environment("OUT_DIR") == "":
		_render_showcase_previews()

	print_rich("[b]SELESAI bake_modular_layers_v2:[/b] Seluruh 18 layer modular siap di %s" % out_layers_dir)
	quit(0)


func _load_base_mesh() -> bool:
	var f: FileAccess = FileAccess.open(MESH_JSON_PATH, FileAccess.READ)
	if f == null:
		push_error("Gagal membuka JSON Base Doll V2: %s" % MESH_JSON_PATH)
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return false
	var d: Dictionary = parsed as Dictionary
	var pivs: Array = d["pivots"] as Array
	_bind_piv.clear()
	for p_var: Variant in pivs:
		var pa: Array = p_var as Array
		_bind_piv.append(Vector3(float(pa[0]), float(pa[1]), float(pa[2])))

	var vs: Array = d["verts"] as Array
	var nv: int = vs.size()
	_base_pos.resize(nv)
	_base_b0.resize(nv); _base_w0.resize(nv)
	_base_b1.resize(nv); _base_w1.resize(nv)
	_base_part.resize(nv)
	for i: int in range(nv):
		var v: Array = vs[i] as Array
		_base_pos[i] = Vector3(float(v[0]), float(v[1]), float(v[2]))
		_base_b0[i] = int(v[3]); _base_w0[i] = float(v[4])
		_base_b1[i] = int(v[5]); _base_w1[i] = float(v[6])
		_base_part[i] = int(v[7])

	var fs: Array = d["faces"] as Array
	var nf: int = fs.size()
	_base_fi.resize(nf * 4)
	for i: int in range(nf):
		var fc: Array = fs[i] as Array
		_base_fi[i * 4 + 0] = int(fc[0])
		_base_fi[i * 4 + 1] = int(fc[1])
		_base_fi[i * 4 + 2] = int(fc[2])
		_base_fi[i * 4 + 3] = int(fc[3])

	_base_pos = BakeRig.enlarge_extremities(_base_pos, _base_b0)
	_base_nrm = _compute_normals(_base_pos, _base_fi)
	_mesh.setup(_base_pos, _base_nrm, _base_b0, _base_w0, _base_b1, _base_w1, _base_part, _base_fi)
	print_rich("  - Base Doll V2 dimuat: [b]%d[/b] verts, [b]%d[/b] quads" % [nv, nf])
	return true


func _compute_normals(v_pos: Array[Vector3], fi_arr: PackedInt32Array) -> Array[Vector3]:
	var nrms: Array[Vector3] = []
	nrms.resize(v_pos.size())
	for i: int in range(v_pos.size()):
		nrms[i] = Vector3.ZERO
	var nf: int = fi_arr.size() / 4
	for fi: int in range(nf):
		var i0: int = fi_arr[fi * 4 + 0]
		var i1: int = fi_arr[fi * 4 + 1]
		var i2: int = fi_arr[fi * 4 + 2]
		var i3: int = fi_arr[fi * 4 + 3]
		var fn: Vector3 = (v_pos[i1] - v_pos[i0]).cross(v_pos[i3] - v_pos[i0])
		if i3 == i2:
			fn = (v_pos[i1] - v_pos[i0]).cross(v_pos[i2] - v_pos[i0])
		nrms[i0] += fn; nrms[i1] += fn; nrms[i2] += fn
		if i3 != i2:
			nrms[i3] += fn
	for i: int in range(nrms.size()):
		var l: float = nrms[i].length()
		nrms[i] = (nrms[i] / l) if l > 1e-6 else Vector3.UP
	return nrms


func _compute_skin_transforms(t: float, anim: String) -> Array[Transform3D]:
	if ActionMotion.is_pose(anim):
		return ActionMotion.transforms(t, anim, _bind_piv, MESH_JSON_PATH)
	return BakeRig.loco_transforms(t, anim, _bind_piv)


func _precompute_body_zbuffers() -> void:
	# 8 arah standar Godot/Lumina: S(0), SW(1), W(2), NW(3), N(4), NE(5), E(6), SE(7)
	var angles8: Array[float] = [
		0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI,
		-PI * 0.75, -PI * 0.5, -PI * 0.25,
	]
	var only_actions: bool = (OS.get_environment("ONLY_ACTIONS") == "1")
	var anim_specs: Array = _selected_anim_specs(only_actions)
	var sw: int = CELL_W * SS
	var sh: int = CELL_H * SS
	var sz: int = sw * sh
	var cx_s: float = float(CELL_W) * 0.5 * float(SS)
	var foot_y_s: float = CAM_FOOT_Y * float(SS)
	var sc_s: float = CAM_SC * float(SS)
	var cp: float = cos(CAM_PITCH_RAD)
	var sp_p: float = sin(CAM_PITCH_RAD)
	var nv: int = _base_pos.size()
	var nf: int = _base_fi.size() / 4

	for sp_var: Variant in anim_specs:
		var sp: Array = sp_var as Array
		var aname: String = str(sp[0])
		var fn_cnt: int = int(sp[1])
		for fi: int in range(fn_cnt):
			var phase_t: float = (float(fi) / float(fn_cnt)) * TAU
			var s_tr: Array[Transform3D] = _compute_skin_transforms(phase_t, aname)
			_tr_cache["%s_%d" % [aname, fi]] = s_tr
			# Skin base verts once per (anim, frame)
			var skinned: Array[Vector3] = []
			skinned.resize(nv)
			for i: int in range(nv):
				var p: Vector3 = _base_pos[i]
				var q: Vector3 = s_tr[_base_b0[i]] * p
				var w1: float = _base_w1[i]
				if w1 > 0.001:
					q = q * _base_w0[i] + (s_tr[_base_b1[i]] * p) * w1
				skinned[i] = q

			for ai: int in range(8):
				var yaw: float = angles8[ai]
				var cy: float = cos(yaw); var sy: float = sin(yaw)
				var cam_v: Array[Vector3] = []
				cam_v.resize(nv)
				for i: int in range(nv):
					var q: Vector3 = skinned[i]
					var rx: float = q.x * cy - q.z * sy
					var rz: float = q.x * sy + q.z * cy
					cam_v[i] = Vector3(rx, q.y * cp - rz * sp_p, q.y * sp_p + rz * cp)
				var zbuf: PackedFloat32Array = PackedFloat32Array()
				zbuf.resize(sz)
				for k: int in range(sz):
					zbuf[k] = -1e9
				for qi: int in range(nf):
					var i0: int = _base_fi[qi * 4 + 0]; var i1: int = _base_fi[qi * 4 + 1]
					var i2: int = _base_fi[qi * 4 + 2]; var i3: int = _base_fi[qi * 4 + 3]
					var v0: Vector3 = cam_v[i0]; var v1: Vector3 = cam_v[i1]
					var v2: Vector3 = cam_v[i2]; var v3: Vector3 = cam_v[i3]
					var fn: Vector3 = (v1 - v0).cross(v3 - v0)
					if i3 == i2:
						fn = (v1 - v0).cross(v2 - v0)
					if fn.z <= 0.0:
						continue
					var p0: Vector3 = Vector3(cx_s + v0.x * sc_s, foot_y_s - v0.y * sc_s, v0.z)
					var p1: Vector3 = Vector3(cx_s + v1.x * sc_s, foot_y_s - v1.y * sc_s, v1.z)
					var p2: Vector3 = Vector3(cx_s + v2.x * sc_s, foot_y_s - v2.y * sc_s, v2.z)
					var p3: Vector3 = Vector3(cx_s + v3.x * sc_s, foot_y_s - v3.y * sc_s, v3.z)
					_raster_depth_tri(p0, p1, p2, sw, sh, zbuf)
					if i3 != i2:
						_raster_depth_tri(p0, p2, p3, sw, sh, zbuf)
				_body_z_cache["%s_%d_%d" % [aname, ai, fi]] = zbuf
	print_rich("  - Body Z-buffer cache selesai: [b]%d[/b] frame 3D" % _body_z_cache.size())


func _raster_depth_tri(p0: Vector3, p1: Vector3, p2: Vector3, sw: int, sh: int, zbuf: PackedFloat32Array) -> void:
	var min_x: int = clampi(int(floorf(minf(p0.x, minf(p1.x, p2.x)))), 0, sw - 1)
	var max_x: int = clampi(int(ceilf(maxf(p0.x, maxf(p1.x, p2.x)))), 0, sw - 1)
	var min_y: int = clampi(int(floorf(minf(p0.y, minf(p1.y, p2.y)))), 0, sh - 1)
	var max_y: int = clampi(int(ceilf(maxf(p0.y, maxf(p1.y, p2.y)))), 0, sh - 1)
	var area: float = (p1.x - p0.x) * (p2.y - p0.y) - (p2.x - p0.x) * (p1.y - p0.y)
	if absf(area) < 1e-5:
		return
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


# ==============================================================================
# BUILDERS MESH 3D MODULAR (RAMBUT, ATASAN, BAWAHAN, SEPATU, SENJATA)
# ==============================================================================

## Bangun mesh item lewat skrip bentuknya, lalu salin ke buffer rasterizer.
func _build_item(d: V2ItemDef) -> bool:
	var shape: GDScript = load(d.shape_path) as GDScript
	if shape == null:
		push_error("Skrip bentuk item tidak ditemukan: %s (%s)" % [d.shape_path, d.id])
		return false
	_mesh.clear()
	shape.call(&"build", _mesh)
	_iv = _mesh.iv
	_ib0 = _mesh.ib0
	_iw0 = _mesh.iw0
	_ib1 = _mesh.ib1
	_iw1 = _mesh.iw1
	_ifi = _mesh.ifi
	_imat = _mesh.imat
	_isid = _mesh.isid
	return true


# ==============================================================================
# RASTERIZER LAYER 3D -> 2D BEROKLUSI Z-BUFFER PENUH
# ==============================================================================

func _bake_item_sheets(item_name: String, is_symmetric: bool, split_back: bool) -> void:
	var angles8: Array[float] = [
		0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI,
		-PI * 0.75, -PI * 0.5, -PI * 0.25,
	]
	var only_actions: bool = (OS.get_environment("ONLY_ACTIONS") == "1")
	var anim_specs: Array = _selected_anim_specs(only_actions)
	var dir_count: int = 5 if (is_symmetric and not only_actions) else 8

	for sp_var: Variant in anim_specs:
		var sp: Array = sp_var as Array
		var aname: String = str(sp[0])
		var fn_cnt: int = int(sp[1])

		var sheet_f: Image = Image.create(CELL_W * fn_cnt, CELL_H * 8, false, Image.FORMAT_RGBA8)
		if HAIR_PATTERNS.has(item_name):
			var body_path: String = "res://assets/rig_3d_v2/human_doll_2d_v2_%s_8dir.png" % aname
			_pattern_body = Image.load_from_file(ProjectSettings.globalize_path(body_path))
			if _pattern_body == null or _pattern_body.get_size() != sheet_f.get_size():
				push_error("Atlas tubuh tidak cocok untuk rambut: " + aname)
				quit(1)
				return
		var sheet_b: Image = Image.create(CELL_W * fn_cnt, CELL_H * 8, false, Image.FORMAT_RGBA8) if split_back else null

		for ai: int in range(dir_count):
			for fi: int in range(fn_cnt):
				var res: Array[Image] = _render_item_frame(angles8[ai], aname, ai, fi, split_back, item_name)
				var im_f: Image = res[0]
				# PENTING (Pakem Rigging V2): JANGAN pernah cerminkan S/N pada Walk/Run karena kaki kiri & kanan beda fase!
				if is_symmetric and aname == "idle" and (ai == 0 or ai == 4):
					_enforce_lr_symmetry(im_f)
				sheet_f.blit_rect(im_f, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, ai * CELL_H))
				if split_back:
					var im_b: Image = res[1]
					if is_symmetric and aname == "idle" and (ai == 0 or ai == 4):
						_enforce_lr_symmetry(im_b)
					sheet_b.blit_rect(im_b, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, ai * CELL_H))

		if is_symmetric:
			_fill_mirrored_east_rows(sheet_f, fn_cnt)
			if split_back:
				_fill_mirrored_east_rows(sheet_b, fn_cnt)

		if split_back:
			sheet_f.save_png(ProjectSettings.globalize_path(out_layers_dir + "%s_front_%s_8dir.png" % [item_name, aname]))
			sheet_b.save_png(ProjectSettings.globalize_path(out_layers_dir + "%s_back_%s_8dir.png" % [item_name, aname]))
		else:
			sheet_f.save_png(ProjectSettings.globalize_path(out_layers_dir + "%s_%s_8dir.png" % [item_name, aname]))

	var clip_set: String = "5 aksi" if only_actions else "Idle/Walk/Run"
	print_rich("  - Baked layer: [b]%s[/b] (%s x 8 dir%s)" % [item_name, clip_set, ", front+back" if split_back else ""])


func _pattern_hair_frame(head: Transform3D, yaw: float, direction: int, frame: int, depth: PackedFloat32Array) -> Image:
	var view := Basis(Vector3.RIGHT, CAM_PITCH_RAD) * Basis(Vector3.UP, -yaw)
	var center := view * (head * Vector3(0.0, 33.0, 0.0))
	var anchor := Vector2(CELL_W * 0.5 + center.x * CAM_SC, CAM_FOOT_Y - center.y * CAM_SC).round()
	anchor.y = maxf(anchor.y, 10.0)
	var axes := view * head.basis
	var tilt := atan2(axes.y.x, axes.y.y)
	var column: int = direction
	if head.basis.y.y < 0.97:
		var local_view := axes.inverse() * Vector3.BACK
		column = posmod(roundi(atan2(local_view.x, local_view.z) / (PI / 4.0)), 8)
	else:
		tilt = 0.0
	var image := Image.create(CELL_W, CELL_H, false, Image.FORMAT_RGBA8)
	var origin := Vector2i(frame * CELL_W, direction * CELL_H)
	var inverse := Transform2D(-tilt, Vector2.ZERO)
	for row: int in range(maxi(0, int(anchor.y) - 16), mini(CELL_H, int(anchor.y) + 16)):
		for col: int in range(maxi(0, int(anchor.x) - 16), mini(CELL_W, int(anchor.x) + 16)):
			var offset := Vector2(col + 0.5, row + 0.5) - anchor
			var source := Vector2i((inverse * offset).floor()) + Vector2i(_hair_cell.size.x / 2, 12)
			if not Rect2i(Vector2i.ZERO, _hair_cell.size).has_point(source):
				continue
			var color := _pattern_hair.get_pixel(column * _hair_cell.size.x + source.x, _hair_cell.position.y + source.y)
			if color.a < 0.5:
				continue
			var skin := _pattern_body.get_pixel(origin.x + col, origin.y + row)
			if skin.b > skin.r and skin.a > 0.5:
				continue
			var sample: int = (row * SS + SS / 2) * CELL_W * SS + col * SS + SS / 2
			if depth[sample] > center.z + 6.0:
				continue
			image.set_pixel(col, row, color)
	return image


func _render_item_frame(yaw: float, aname: String, dir_idx: int, frame_idx: int, split_back: bool, item_name: String = "") -> Array[Image]:
	var s_tr: Array[Transform3D] = _tr_cache["%s_%d" % [aname, frame_idx]] as Array[Transform3D]
	var body_z: PackedFloat32Array = _body_z_cache["%s_%d_%d" % [aname, dir_idx, frame_idx]] as PackedFloat32Array
	if HAIR_PATTERNS.has(item_name) and not split_back:
		return [_pattern_hair_frame(s_tr[1], yaw, dir_idx, frame_idx, body_z)]

	var nv: int = _iv.size()
	var cam_v: Array[Vector3] = []
	cam_v.resize(nv)
	var cy: float = cos(yaw); var sy: float = sin(yaw)
	var cp: float = cos(CAM_PITCH_RAD); var sp_p: float = sin(CAM_PITCH_RAD)
	for i: int in range(nv):
		var p: Vector3 = _iv[i]
		var q: Vector3 = s_tr[_ib0[i]] * p
		var w1: float = _iw1[i]
		if w1 > 0.001:
			q = q * _iw0[i] + (s_tr[_ib1[i]] * p) * w1
		# Rambut tertekan di lantai saat menggulung/jatuh, bukan menembus tanah.
		if item_name.begins_with("hair_") and ActionMotion.lies_on_floor(aname):
			q.y = maxf(q.y, 0.4)
		var rx: float = q.x * cy - q.z * sy
		var rz: float = q.x * sy + q.z * cy
		cam_v[i] = Vector3(rx, q.y * cp - rz * sp_p, q.y * sp_p + rz * cp)

	# Abaikan 3D lighting (unlit flat-clean) agar baju, rambut, & zirah bersih, less shadow, & nol efek blur!
	var sw: int = CELL_W * SS; var sh: int = CELL_H * SS; var sz: int = sw * sh
	var zf: PackedFloat32Array = PackedFloat32Array(); zf.resize(sz)
	var cf: PackedInt32Array = PackedInt32Array(); cf.resize(sz)
	var zb: PackedFloat32Array = PackedFloat32Array()
	var cb: PackedInt32Array = PackedInt32Array()
	if split_back:
		zb.resize(sz); cb.resize(sz)
	for k: int in range(sz):
		zf[k] = -1e9; cf[k] = 0
		if split_back:
			zb[k] = -1e9; cb[k] = 0

	var cx_s: float = float(CELL_W) * 0.5 * float(SS)
	var foot_y_s: float = CAM_FOOT_Y * float(SS)
	var sc_s: float = CAM_SC * float(SS)
	var nf: int = _imat.size()

	for qi: int in range(nf):
		var i0: int = _ifi[qi * 4 + 0]; var i1: int = _ifi[qi * 4 + 1]
		var i2: int = _ifi[qi * 4 + 2]; var i3: int = _ifi[qi * 4 + 3]
		var v0: Vector3 = cam_v[i0]; var v1: Vector3 = cam_v[i1]
		var v2: Vector3 = cam_v[i2]; var v3: Vector3 = cam_v[i3]
		var fn: Vector3 = (v1 - v0).cross(v3 - v0)
		if i3 == i2:
			fn = (v1 - v0).cross(v2 - v0)
		if fn.z <= 0.0:
			continue
		var mat_id: int = _imat[qi]
		var sid_id: int = _isid[qi]
		var p0: Vector3 = Vector3(cx_s + v0.x * sc_s, foot_y_s - v0.y * sc_s, v0.z)
		var p1: Vector3 = Vector3(cx_s + v1.x * sc_s, foot_y_s - v1.y * sc_s, v1.z)
		var p2: Vector3 = Vector3(cx_s + v2.x * sc_s, foot_y_s - v2.y * sc_s, v2.z)
		var p3: Vector3 = Vector3(cx_s + v3.x * sc_s, foot_y_s - v3.y * sc_s, v3.z)
		_raster_item_tri(p0, p1, p2, mat_id, sid_id, sw, sh, body_z, zf, cf, zb, cb, split_back)
		if i3 != i2:
			_raster_item_tri(p0, p2, p3, mat_id, sid_id, sw, sh, body_z, zf, cf, zb, cb, split_back)

	var protect_arm: bool = item_name.begins_with("top_") or item_name.begins_with("bottom_")
	var im_f: Image = _downsample_and_outline(cf, zf, sw, item_name, body_z if protect_arm else PackedFloat32Array())
	if split_back:
		var im_b: Image = _downsample_and_outline(cb, zb, sw, item_name)
		# Pertahankan bagian belakang kuncir dari geometri asli.
		if HAIR_PATTERNS.has(item_name):
			im_f = _pattern_hair_frame(s_tr[1], yaw, dir_idx, frame_idx, body_z)
		return [im_f, im_b]
	return [im_f]


func _raster_item_tri(p0: Vector3, p1: Vector3, p2: Vector3, mat_id: int, sid_id: int, sw: int, sh: int, body_z: PackedFloat32Array, zf: PackedFloat32Array, cf: PackedInt32Array, zb: PackedFloat32Array, cb: PackedInt32Array, split_back: bool) -> void:
	var min_x: int = clampi(int(floorf(minf(p0.x, minf(p1.x, p2.x)))), 0, sw - 1)
	var max_x: int = clampi(int(ceilf(maxf(p0.x, maxf(p1.x, p2.x)))), 0, sw - 1)
	var min_y: int = clampi(int(floorf(minf(p0.y, minf(p1.y, p2.y)))), 0, sh - 1)
	var max_y: int = clampi(int(ceilf(maxf(p0.y, maxf(p1.y, p2.y)))), 0, sh - 1)
	var area: float = (p1.x - p0.x) * (p2.y - p0.y) - (p2.x - p0.x) * (p1.y - p0.y)
	if absf(area) < 1e-5:
		return
	var inv_a: float = 1.0 / area
	var ci: int = 2
	if mat_id == 1: ci = 4
	elif mat_id == 2: ci = 5
	var packed_c: int = ci | (sid_id << 4)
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
				var bz: float = body_z[idx]
				if z >= bz - 0.18:
					if z > zf[idx]:
						zf[idx] = z; cf[idx] = packed_c
				elif split_back:
					if z > zb[idx]:
						zb[idx] = z; cb[idx] = packed_c


func _downsample_and_outline(cbuf: PackedInt32Array, zbuf: PackedFloat32Array, sw: int, item_name: String = "", foreground: PackedFloat32Array = PackedFloat32Array()) -> Image:
	var g: PackedInt32Array = PackedInt32Array()
	var gs: PackedInt32Array = PackedInt32Array()
	var gz: PackedFloat32Array = PackedFloat32Array()
	g.resize(CELL_W * CELL_H)
	gs.resize(CELL_W * CELL_H)
	gz.resize(CELL_W * CELL_H)
	var min_cov: int = 4 if SS >= 3 else 2
	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var gi: int = py * CELL_W + px
			var best_z: float = -1e9
			var best_c: int = 0
			var cnt: int = 0
			for oy: int in range(SS):
				for ox: int in range(SS):
					var si: int = (py * SS + oy) * sw + (px * SS + ox)
					if cbuf[si] > 0:
						cnt += 1
						if zbuf[si] > best_z:
							best_z = zbuf[si]; best_c = cbuf[si]
			if cnt >= min_cov:
				g[gi] = best_c & 15
				gs[gi] = best_c >> 4
				gz[gi] = best_z
			else:
				g[gi] = 0
				gs[gi] = 0
				gz[gi] = -1e9

	# 1. Bersihkan piksel duri 1px nyasar (jangan pangkas sol sepatu di py >= 40)
	var is_boots: bool = item_name.begins_with("boots_")
	var spurs: Array[int] = []
	for py: int in range(1, CELL_H - 1):
		for px: int in range(1, CELL_W - 1):
			if is_boots and py >= 40:
				continue
			var gi: int = py * CELL_W + px
			if g[gi] == 0:
				continue
			var n_cnt: int = 0
			if g[gi - 1] > 0: n_cnt += 1
			if g[gi + 1] > 0: n_cnt += 1
			if g[gi - CELL_W] > 0: n_cnt += 1
			if g[gi + CELL_W] > 0: n_cnt += 1
			if n_cnt <= 1:
				spurs.append(gi)
	for gi: int in spurs:
		g[gi] = 0
		gs[gi] = 0
		gz[gi] = -1e9

	# 2. PAKEM RAMBUT V2 2D POLISH PASS (Strand-ID Creases + Contour-Following Highlight + Cleanup!)
	var out_c: PackedInt32Array = g.duplicate()
	var is_hair: bool = item_name.begins_with("hair_")
	var is_armor: bool = (item_name == "top_iron_armor" or item_name == "boots_greaves")

	if is_hair:
		# A. CREASE: SH (3) 1px di sisi rumpun yang lebih jauh dari kamera saat bertemu strand berbeda!
		for py: int in range(1, CELL_H - 1):
			for px: int in range(1, CELL_W - 1):
				var gi: int = py * CELL_W + px
				if g[gi] != 2:
					continue
				for ni: int in [gi - 1, gi + 1, gi - CELL_W]:
					if g[ni] > 0 and gs[ni] != gs[gi] and gz[ni] > gz[gi] + 0.30:
						out_c[gi] = 3
						break

		# B. HIGHLIGHT KONTUR: ikuti ytop[x] + 2 per kolom (ganti total pita lurus "jahitan topi"!)
		var ytop: PackedInt32Array = PackedInt32Array()
		ytop.resize(CELL_W)
		var min_x: int = CELL_W
		var max_x: int = -1
		for px: int in range(CELL_W):
			ytop[px] = -1
			for py: int in range(CELL_H):
				if g[py * CELL_W + px] > 0:
					ytop[px] = py
					if px < min_x: min_x = px
					if px > max_x: max_x = px
					break
		if max_x - min_x >= 6:
			var hi_run: int = 0
			for px: int in range(min_x + 2, max_x - 1):
				if ytop[px] < 0 or ytop[px - 1] < 0 or ytop[px + 1] < 0:
					hi_run = 0
					continue
				if absi(ytop[px] - ytop[px - 1]) > 1 or absi(ytop[px] - ytop[px + 1]) > 1:
					hi_run = 0
					continue
				var sy: int = ytop[px] + 2
				if sy >= 1 and sy < CELL_H - 1:
					var gi: int = sy * CELL_W + px
					if out_c[gi] == 2 and gs[gi] == gs[gi - 1] and gs[gi] == gs[gi + 1] and hi_run < 3:
						out_c[gi] = 1
						hi_run += 1
					else:
						hi_run = 0

		# C. ORPHAN CLEANUP: hapus piksel SH/HI yatim (tanpa tetangga 4-arah yang sama) agar super bersih!
		var cleaned: PackedInt32Array = out_c.duplicate()
		for py: int in range(1, CELL_H - 1):
			for px: int in range(1, CELL_W - 1):
				var gi: int = py * CELL_W + px
				var v: int = out_c[gi]
				if v == 1 or v == 3:
					var same: int = 0
					if out_c[gi - 1] == v: same += 1
					if out_c[gi + 1] == v: same += 1
					if out_c[gi - CELL_W] == v: same += 1
					if out_c[gi + CELL_W] == v: same += 1
					if same == 0:
						cleaned[gi] = 2
		out_c = cleaned

	# Clean 6-Color Handcraft Outfit Gradient (HI -> MID -> MID_SH -> SH + TRIM_HI -> TRIM_SH):
	# Berbasis kontur 2D vertikal & tepian trim (bukan 3D lighting) agar berdimensi kaya namun tetap super bersih!
	var is_outfit: bool = item_name.begins_with("top_") or item_name.begins_with("bottom_") or item_name.begins_with("boots_")
	if is_outfit:
		var o_top: int = CELL_H
		var o_bot: int = -1
		for py: int in range(CELL_H):
			for px: int in range(CELL_W):
				if g[py * CELL_W + px] > 0:
					if py < o_top: o_top = py
					if py > o_bot: o_bot = py
		var o_h: float = maxf(1.0, float(o_bot - o_top))
		for py: int in range(1, CELL_H - 1):
			var ty: float = float(py - o_top) / o_h
			for px: int in range(1, CELL_W - 1):
				var gi: int = py * CELL_W + px
				var v: int = g[gi]
				if v == 2:
					# Cek apakah tepat di bawah trim (sabuk/kerah) -> bayangan lipatan tajam!
					var under_trim: bool = (g[gi - CELL_W] == 4 or g[gi - CELL_W] == 5)
					var at_bottom: bool = (g[gi + CELL_W] == 0)
					var at_side: bool = (g[gi - 1] == 0 or g[gi + 1] == 0)
					if under_trim or (at_bottom and ty >= 0.72):
						out_c[gi] = 3 # SH (bayangan bawah sabuk/kerah & hem bawah!)
					elif ty >= 0.84:
						out_c[gi] = 3 # SH
					elif ty >= 0.56 or (at_side and ty >= 0.42):
						out_c[gi] = 7 # MID_SH (langkah gradasi halus tengah-bawah!)
					elif ty <= 0.24 and not at_side and g[gi - CELL_W] > 0:
						out_c[gi] = 1 # HI (kilau bahu / dada atas / paha atas bersih!)
				elif v == 4:
					# Gradasi 2-nada untuk trim (sabuk, kerah, jubah, manset): bawah & tepi luar -> TRIM_SH (5)
					var t_bot: bool = (g[gi + CELL_W] != 4)
					var t_side: bool = (g[gi - 1] == 0 or g[gi + 1] == 0)
					if (t_bot and ty >= 0.62) or t_side:
						out_c[gi] = 5 # TRIM_SH

	if is_armor:
		for py: int in range(20, 26):
			var px: int = 23 + ((py - 20) / 3)
			var gi: int = py * CELL_W + px
			if g[gi] == 2:
				out_c[gi] = 1

	# 2b. Internal Part-Seam Crease (1px garis pemisah tajam Dada vs Lengan/Pauldron)
	var use_part_seam: bool = is_outfit and (
		item_name == "top_heavy_plate" or item_name == "top_iron_armor"
		or item_name == "top_archer_cloak" or item_name == "top_archmage_robe"
		or item_name == "top_mage_robe" or item_name == "top_victorian_coat"
		or item_name == "top_victorian_corset" or item_name == "top_apron"
		or item_name == "top_tunic"
	)
	if use_part_seam:
		var torso_sid: int = V2ItemMesh.PART_SID_BASE + 0
		var arm_l_sid: int = V2ItemMesh.PART_SID_BASE + 2
		var arm_r_sid: int = V2ItemMesh.PART_SID_BASE + 3
		for py: int in range(1, CELL_H - 1):
			for px: int in range(1, CELL_W - 1):
				var gi: int = py * CELL_W + px
				if g[gi] != 2 and g[gi] != 4:
					continue
				var s_here: int = gs[gi]
				if s_here <= 0:
					continue
				var z_here: float = gz[gi]
				var is_seam: bool = false
				for ni: int in [gi - 1, gi + 1, gi - CELL_W, gi + CELL_W]:
					if g[ni] == 0:
						continue
					var s_nb: int = gs[ni]
					if s_nb <= 0 or s_nb == s_here:
						continue
					var z_nb: float = gz[ni]
					if s_here == torso_sid and (s_nb == arm_l_sid or s_nb == arm_r_sid):
						if z_nb >= z_here - 0.75:
							is_seam = true
							break
					elif (s_here == arm_l_sid or s_here == arm_r_sid) and s_nb == torso_sid:
						if z_nb > z_here + 0.75:
							is_seam = true
							break
					elif z_nb > z_here + 0.08:
						is_seam = true
						break
				if is_seam:
					out_c[gi] = 6 # OUTLINE 1px tegas memisahkan dada/jubah dari lengan & pauldron!

	# 3. Outer 1-Pixel Crisp Silhouette Outline
	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var gi: int = py * CELL_W + px
			if g[gi] != 0:
				continue
			var touch: bool = false
			if px > 0 and g[gi - 1] != 0: touch = true
			elif px < CELL_W - 1 and g[gi + 1] != 0: touch = true
			elif py > 0 and g[gi - CELL_W] != 0: touch = true
			elif py < CELL_H - 1 and g[gi + CELL_W] != 0: touch = true
			if touch:
				if not foreground.is_empty() and px > 0 and px < CELL_W - 1 and py > 0 and py < CELL_H - 1:
					var center: int = (py * SS + SS / 2) * sw + px * SS + SS / 2
					var cloth_z: float = maxf(maxf(gz[gi - 1], gz[gi + 1]), maxf(gz[gi - CELL_W], gz[gi + CELL_W]))
					if foreground[center] > cloth_z + 1.5:
						continue
				out_c[gi] = 6 # OUTLINE

	var im: Image = Image.create(CELL_W, CELL_H, false, Image.FORMAT_RGBA8)
	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var ci: int = out_c[py * CELL_W + px]
			if ci > 0:
				im.set_pixel(px, py, CANON_PAL[ci])
	return im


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


# ==============================================================================
# PREVIEW AUDIT VISUAL FULL-COLOR (KOMPOSISI LAYER RUNTIME!)
# ==============================================================================

func _recolor_and_blend(dst: Image, layer: Image, pal_hi: Color, pal_mid: Color, pal_sh: Color, trim_hi: Color, trim_sh: Color) -> void:
	if layer == null or layer.is_empty():
		return
	# Colored Outline (Sel-Out) harmonis ala 16-bit SNES handcraft (mengikuti warna shadow layer!)
	var sel_out: Color = pal_sh.darkened(0.32).lerp(Color(0.18, 0.14, 0.28, 1.0), 0.22)
	# Deteksi 7 warna kanonik (6 warna isi: HI / MID / MID_SH / SH / TRIM_HI / TRIM_SH + 1 OUTLINE)
	var pal_mid_sh: Color = pal_mid.lerp(pal_sh, 0.48)
	for y: int in range(CELL_H):
		for x: int in range(CELL_W):
			var c: Color = layer.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var mapped: Color = c
			if c.r < 0.35 and c.g < 0.25:
				mapped = sel_out
			elif c.r > c.b + 0.15:
				mapped = trim_hi if c.r > 0.80 else trim_sh
			else:
				if c.r > 0.84: mapped = pal_hi
				elif c.r > 0.66: mapped = pal_mid
				elif c.r > 0.49: mapped = pal_mid_sh
				else: mapped = pal_sh
			dst.set_pixel(x, y, mapped)


func _compose_preset_cell(base_sheet: Image, anim: String, dir_idx: int, frame_idx: int, cfg: Dictionary) -> Image:
	var cell: Image = Image.create(CELL_W, CELL_H, false, Image.FORMAT_RGBA8)
	var src_r: Rect2i = Rect2i(frame_idx * CELL_W, dir_idx * CELL_H, CELL_W, CELL_H)

	# 1. WeaponBack
	var wpn: String = str(cfg.get("weapon", ""))
	var wpal: Array = cfg.get("weapon_pal", []) as Array
	if wpn != "":
		var wb: Image = Image.load_from_file(ProjectSettings.globalize_path(out_layers_dir + "weapon_%s_back_%s_8dir.png" % [wpn, anim]))
		if wb != null:
			_recolor_and_blend(cell, wb.get_region(src_r), wpal[0] as Color, wpal[1] as Color, wpal[2] as Color, wpal[3] as Color, wpal[4] as Color)

	# 2. HairBack (untuk long & ponytail)
	var hair: String = str(cfg.get("hair", ""))
	var hpal: Array = cfg.get("hair_pal", []) as Array
	if hair == "long" or hair == "ponytail":
		var hb: Image = Image.load_from_file(ProjectSettings.globalize_path(out_layers_dir + "hair_%s_back_%s_8dir.png" % [hair, anim]))
		if hb != null:
			var h_th: Color = (hpal[3] as Color) if hpal.size() >= 5 else (hpal[0] as Color)
			var h_ts: Color = (hpal[4] as Color) if hpal.size() >= 5 else (hpal[2] as Color)
			_recolor_and_blend(cell, hb.get_region(src_r), hpal[0] as Color, hpal[1] as Color, hpal[2] as Color, h_th, h_ts)

	# 3. BaseBody
	cell.blend_rect(base_sheet, src_r, Vector2i.ZERO)

	# 4. Boots -> 5. Bottom -> 6. Top
	for slot: Array in [
		["boots", "boots_pal"],
		["bottom", "bottom_pal"],
		["top", "top_pal"],
	]:
		var sname: String = str(cfg.get(str(slot[0]), ""))
		if sname != "":
			var pal: Array = cfg.get(str(slot[1]), []) as Array
			var lim: Image = Image.load_from_file(ProjectSettings.globalize_path(out_layers_dir + "%s_%s_%s_8dir.png" % [str(slot[0]), sname, anim]))
			if lim != null:
				_recolor_and_blend(cell, lim.get_region(src_r), pal[0] as Color, pal[1] as Color, pal[2] as Color, pal[3] as Color, pal[4] as Color)

	# 7. HairFront
	if hair != "":
		var hf_path: String = out_layers_dir + ("hair_%s_front_%s_8dir.png" % [hair, anim] if (hair == "long" or hair == "ponytail") else "hair_%s_%s_8dir.png" % [hair, anim])
		var hf: Image = Image.load_from_file(ProjectSettings.globalize_path(hf_path))
		if hf != null:
			var h_th: Color = (hpal[3] as Color) if hpal.size() >= 5 else (hpal[0] as Color)
			var h_ts: Color = (hpal[4] as Color) if hpal.size() >= 5 else (hpal[2] as Color)
			_recolor_and_blend(cell, hf.get_region(src_r), hpal[0] as Color, hpal[1] as Color, hpal[2] as Color, h_th, h_ts)

	# 8. WeaponFront
	if wpn != "":
		var wf: Image = Image.load_from_file(ProjectSettings.globalize_path(out_layers_dir + "weapon_%s_front_%s_8dir.png" % [wpn, anim]))
		if wf != null:
			_recolor_and_blend(cell, wf.get_region(src_r), wpal[0] as Color, wpal[1] as Color, wpal[2] as Color, wpal[3] as Color, wpal[4] as Color)
	return cell


func _render_showcase_previews() -> void:
	var base_idle: Image = Image.load_from_file(ProjectSettings.globalize_path(BASE_IDLE_PATH))
	var base_walk: Image = Image.load_from_file(ProjectSettings.globalize_path(BASE_WALK_PATH))
	if base_idle == null or base_walk == null:
		return

	var presets: Array[Dictionary] = [
		{ # Arka (Tunik Emerald-Teal Hue-Shifted + Celana Kulit Hangat + Bot Lipat + Rambut Spiky + Pedang)
			"hair": "spiky", "hair_pal": [Color("#9a6a42"), Color("#684228"), Color("#3e2218")],
			"top": "tunic", "top_pal": [Color("#72c478"), Color("#3c8c58"), Color("#204c3c"), Color("#f6d268"), Color("#a67028")],
			"bottom": "pants", "bottom_pal": [Color("#9c7856"), Color("#6e4e36"), Color("#442c22"), Color("#c49a68"), Color("#6a4628")],
			"boots": "boots", "boots_pal": [Color("#785238"), Color("#503224"), Color("#2c1816"), Color("#b88a56"), Color("#724c2a")],
			"weapon": "sword", "weapon_pal": [Color("#ecf6ff"), Color("#a6bcd0"), Color("#5c7088"), Color("#f8d260"), Color("#a87424")],
		},
		{ # Ranger (Rompi Crimson-Mahogany + Celana Slate + Sepatu + Rambut Bob + Kapak)
			"hair": "bob", "hair_pal": [Color("#d47c48"), Color("#a24c28"), Color("#602418")],
			"top": "leather_vest", "top_pal": [Color("#d8684c"), Color("#a23c30"), Color("#621e24"), Color("#f6cf6c"), Color("#a46a28")],
			"bottom": "shorts", "bottom_pal": [Color("#72849e"), Color("#4a5872"), Color("#2a3248"), Color("#a2b2c8"), Color("#4c5870")],
			"boots": "shoes", "boots_pal": [Color("#865e3e"), Color("#5e3c28"), Color("#36201a"), Color("#bc905c"), Color("#76502e")],
			"weapon": "axe", "weapon_pal": [Color("#e4f0fa"), Color("#9cb2c6"), Color("#566a80"), Color("#b4804c"), Color("#704828")],
		},
		{ # Ksatria (Zirah Baja Biru-Perak + Half-Cape Royal Crimson + Celana Navy + Greaves + Rambut Swept)
			"hair": "short", "hair_pal": [Color("#8292a8"), Color("#526076"), Color("#2e364a")],
			"top": "iron_armor", "top_pal": [Color("#e8f2fc"), Color("#a2b4ca"), Color("#586882"), Color("#c84648"), Color("#78202c")],
			"bottom": "pants", "bottom_pal": [Color("#54709e"), Color("#344c76"), Color("#1e2c4c"), Color("#809cc4"), Color("#3e547a")],
			"boots": "greaves", "boots_pal": [Color("#dce8f4"), Color("#94a6bc"), Color("#506078"), Color("#f4d064"), Color("#a47224")],
			"weapon": "spear", "weapon_pal": [Color("#ecf6ff"), Color("#a6bcd0"), Color("#5c7088"), Color("#a87442"), Color("#684224")],
		},
		{ # Penyihir (Jubah Royal Violet + Rok + Sepatu + Rambut Panjang Pirang + Tongkat Sihir)
			"hair": "long", "hair_pal": [Color("#fae290"), Color("#d8a84c"), Color("#926228"), Color("#fae074"), Color("#b47c26")],
			"top": "mage_robe", "top_pal": [Color("#9e72d4"), Color("#6c44a4"), Color("#3c2268"), Color("#fae074"), Color("#b47c26")],
			"bottom": "skirt", "bottom_pal": [Color("#8c62c2"), Color("#5c3a92"), Color("#341e5c"), Color("#f6d268"), Color("#ac7624")],
			"boots": "shoes", "boots_pal": [Color("#64427c"), Color("#42285a"), Color("#26143a"), Color("#e8c062"), Color("#966828")],
			"weapon": "staff", "weapon_pal": [Color("#a87648"), Color("#764c2c"), Color("#462a18"), Color("#78ecff"), Color("#2892cc")],
		},
		{ # High Ponytail + Tunik Biru
			"hair": "ponytail", "hair_pal": [Color("#d86848"), Color("#a43c2c"), Color("#601e1c"), Color("#f6d268"), Color("#a67028")],
			"top": "tunic", "top_pal": [Color("#6498d4"), Color("#3e6ea8"), Color("#22406e"), Color("#f6d268"), Color("#a67028")],
			"bottom": "shorts", "bottom_pal": [Color("#8c6848"), Color("#684a32"), Color("#442e1e"), Color("#a8845c"), Color("#5a3c24")],
			"boots": "boots", "boots_pal": [Color("#785238"), Color("#503224"), Color("#2c1816"), Color("#b88a56"), Color("#724c2a")],
			"weapon": "sword", "weapon_pal": [Color("#ecf6ff"), Color("#a6bcd0"), Color("#5c7088"), Color("#f8d260"), Color("#a87424")],
		},
		{ # Messy Rogue + Bandana Merah + Rompi Gelap
			"hair": "rogue", "hair_pal": [Color("#606a82"), Color("#3c445a"), Color("#202436"), Color("#d8584c"), Color("#8e2828")],
			"top": "leather_vest", "top_pal": [Color("#5c6878"), Color("#3e4858"), Color("#242a38"), Color("#c89858"), Color("#7e5628")],
			"bottom": "pants", "bottom_pal": [Color("#545c6c"), Color("#383e4c"), Color("#202430"), Color("#8890a0"), Color("#444a58")],
			"boots": "boots", "boots_pal": [Color("#564034"), Color("#3a2a22"), Color("#221614"), Color("#8e6848"), Color("#563a24")],
			"weapon": "sword", "weapon_pal": [Color("#ecf6ff"), Color("#a6bcd0"), Color("#5c7088"), Color("#f8d260"), Color("#a87424")],
		},
	]

	# Showcase 1: 4 Preset x 5 sudut (S, SW, W, NW, N) + E (arah 6, sisi senjata depan!) -> 6 kolom x 4 baris @ 4x
	var dirs_show: Array[int] = [0, 1, 2, 3, 4, 6]
	var sc: int = 4
	var out1: Image = Image.create(CELL_W * dirs_show.size() * sc, CELL_H * presets.size() * sc, false, Image.FORMAT_RGBA8)
	out1.fill(Color(0.11, 0.13, 0.17, 1.0))
	for pi: int in range(presets.size()):
		for di: int in range(dirs_show.size()):
			var c: Image = _compose_preset_cell(base_idle, "idle", dirs_show[di], 0, presets[pi])
			c.resize(CELL_W * sc, CELL_H * sc, Image.INTERPOLATE_NEAREST)
			out1.blend_rect(c, Rect2i(0, 0, CELL_W * sc, CELL_H * sc), Vector2i(di * CELL_W * sc, pi * CELL_H * sc))
	out1.save_png(OUT_SHOWCASE_4X)
	print_rich("  - Saved Modular Showcase -> [b]%s[/b]" % OUT_SHOWCASE_4X)

	# Showcase 2: Walk 8 frame untuk Arka (S, SW, E) & Ksatria (SW) -> 8 kolom x 4 baris @ 4x
	var out2: Image = Image.create(CELL_W * 8 * sc, CELL_H * 4 * sc, false, Image.FORMAT_RGBA8)
	out2.fill(Color(0.11, 0.13, 0.17, 1.0))
	var walk_rows: Array = [[0, 0], [0, 1], [0, 6], [2, 1]] # [preset_idx, dir_idx]
	for ri: int in range(walk_rows.size()):
		var wr: Array = walk_rows[ri] as Array
		for fi: int in range(8):
			var c: Image = _compose_preset_cell(base_walk, "walk", int(wr[1]), fi, presets[int(wr[0])])
			c.resize(CELL_W * sc, CELL_H * sc, Image.INTERPOLATE_NEAREST)
			out2.blend_rect(c, Rect2i(0, 0, CELL_W * sc, CELL_H * sc), Vector2i(fi * CELL_W * sc, ri * CELL_H * sc))
	out2.save_png(OUT_WALK_MIX_4X)
	print_rich("  - Saved Modular Walk Audit -> [b]%s[/b]" % OUT_WALK_MIX_4X)

	# Ekspor 8 frame GIF Walk berkostum (4 karakter: Arka S, Ranger SW, Ksatria W, Penyihir S @ 4x dengan bayangan tanah!)
	var gif_dir: String = "/tmp/v2_mod_walk_gif"
	DirAccess.make_dir_recursive_absolute(gif_dir)
	var gif_chars: Array = [[0, 0], [1, 1], [2, 2], [3, 0]]
	for fi: int in range(8):
		var fr: Image = Image.create(CELL_W * 4, CELL_H, false, Image.FORMAT_RGBA8)
		fr.fill(Color(0.11, 0.13, 0.17, 1.0))
		for ci: int in range(4):
			var gc: Array = gif_chars[ci] as Array
			# Gambar bayangan elips tanah lembut di bawah kaki
			var sx0: int = ci * CELL_W + 24
			var sy0: int = 43
			for dy: int in range(-3, 4):
				for dx: int in range(-9, 10):
					var d2: float = (float(dx * dx) / 81.0) + (float(dy * dy) / 9.0)
					if d2 <= 1.0:
						var px_s: int = sx0 + dx
						var py_s: int = sy0 + dy
						if px_s >= 0 and px_s < fr.get_width() and py_s >= 0 and py_s < fr.get_height():
							fr.set_pixel(px_s, py_s, Color(0.06, 0.07, 0.10, 1.0))
			var c: Image = _compose_preset_cell(base_walk, "walk", int(gc[1]), fi, presets[int(gc[0])])
			fr.blend_rect(c, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(ci * CELL_W, 0))
		fr.resize(CELL_W * 4 * sc, CELL_H * sc, Image.INTERPOLATE_NEAREST)
		fr.save_png("%s/mod_walk_%02d.png" % [gif_dir, fi + 1])


static func _resolve_out_layers_dir() -> String:
	var raw: String = OS.get_environment("OUT_DIR").strip_edges()
	if raw == "":
		raw = OS.get_environment("V2_LAYERS_OUT").strip_edges()
	if raw == "":
		return "res://assets/rig_3d_v2/layers/"
	return raw if raw.ends_with("/") else (raw + "/")


static func _selected_anim_specs(only_actions: bool) -> Array:
	var base_specs: Array = ActionMotion.bake_specs() if only_actions else [["idle", 4], ["walk", 8], ["run", 8]]
	var only_anims: String = OS.get_environment("ONLY_ANIMS").strip_edges()
	if only_anims == "":
		return base_specs
	var wanted: PackedStringArray = only_anims.split(",")
	var filtered: Array = []
	for sp_var: Variant in base_specs:
		var sp: Array = sp_var as Array
		if str(sp[0]) in wanted:
			filtered.append(sp)
	return filtered


## Filter opsional ONLY_ITEMS="hair_spiky,top_tunic,..." agar bake bisa dibagi ke beberapa proses paralel.
func _want(item_name: String) -> bool:
	var only: String = OS.get_environment("ONLY_ITEMS").strip_edges()
	if only == "":
		return true
	return item_name in only.split(",")
