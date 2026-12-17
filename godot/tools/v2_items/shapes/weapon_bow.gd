@tool
extends RefCounted
## Bentuk 3D item `weapon_bow`: Busur Panjang Recurve kokoh di tangan kiri (lengkung D tegas berujung emas + tali busur utuh di semua 8 arah!).
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# Digenggam di tangan kiri (bone 3), digeser sedikit ke luar (-X) & depan (+Z) agar tali busur bebas menabrak lengan & vis0=0 di semua 8 arah idle/walk/run!
	var grip: Vector3 = Vector3(-8.85, 14.30, 3.95)

	# Sumbu busur tegak; bidang lengkung diputar -17.5° ke arah -X (-49.5° -> -67°, tepat di antara sumbu kamera 8 arah)
	# agar lengkung D + tali terbaca UTUH di SE(7) (bebas edge-on) & kokoh di semua 8 arah!
	var up_dir: Vector3 = Vector3(-0.14, 0.98, 0.14).normalized()
	var bow_fwd_ref: Vector3 = Vector3(-0.92, 0.0, 0.39).normalized()
	var bow_fwd: Vector3 = (bow_fwd_ref - up_dir * bow_fwd_ref.dot(up_dir)).normalized()
	var bow_side: Vector3 = up_dir.cross(bow_fwd).normalized()
	var rot: Basis = Basis(bow_side, up_dir, bow_fwd)

	# 1. Batang lengkung busur recurve SOLID & KOKOH (bebas piksel putus pada resolusi 48x48!)
	var b_segs: int = 8
	var b_rings: Array = []
	for sp_var: Variant in [
		[-11.5, -4.55, 1.10, 1.20, 1], # ujung recurve bawah (tanduk/emas)
		[ -9.3, -1.65, 1.18, 1.28, 1], # tekukan bawah
		[ -5.7,  2.45, 1.28, 1.40, 0], # lengan bawah melengkung keluar
		[ -2.2,  4.15, 1.32, 1.45, 0], # pangkal grip bawah
		[  0.0,  4.00, 1.40, 1.52, 1], # pegangan kulit tengah (grip)
		[  2.2,  4.15, 1.32, 1.45, 0], # pangkal grip atas
		[  5.9,  2.45, 1.28, 1.40, 0], # lengan atas melengkung keluar
		[  9.2, -1.65, 1.18, 1.28, 1], # tekukan atas
		[ 11.4, -4.45, 1.08, 1.18, 1], # ujung recurve atas (tanduk/emas)
	]:
		var sp: Array = sp_var as Array
		var sy: float = float(sp[0]); var sz: float = float(sp[1])
		var rx: float = float(sp[2]); var rz: float = float(sp[3]); var m: int = int(sp[4])
		var pts: Array = []
		for si: int in range(b_segs):
			var th: float = (float(si) / float(b_segs)) * TAU
			var lp: Vector3 = Vector3(rx * cos(th), sy, sz + rz * sin(th))
			pts.append(grip + rot * lp)
		b_rings.append({"pts": pts, "b0": 3, "w0": 1.0, "b1": 3, "w1": 0.0, "mat": m})
	mb.add_loft(b_rings, b_segs, 0, true, true)

	# 2. Tali busur tegang padat menghubungkan ujung atas & bawah (tebal 0.62 agar selalu utuh tanpa titik putus!)
	var tip_bot: Vector3 = Vector3(0.0, -11.2, -4.40)
	var tip_top: Vector3 = Vector3(0.0, 11.1, -4.30)
	var s_mid: Vector3 = (tip_bot + tip_top) * 0.5
	var s_len: float = tip_bot.distance_to(tip_top) * 0.5
	var s_up: Vector3 = (tip_top - tip_bot).normalized()
	var s_side: Vector3 = Vector3.RIGHT
	var s_fwd: Vector3 = s_side.cross(s_up).normalized()
	var s_rot: Basis = rot * Basis(s_side, s_up, s_fwd)
	mb.add_box(grip + rot * s_mid, Vector3(0.58, s_len, 0.58), s_rot, 3, 1)
