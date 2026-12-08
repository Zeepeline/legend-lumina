@tool
extends SceneTree
## Baker 100% GDScript (tanpa Python) untuk Base Body Polos bergaya Ksatria Helm (`knight_base_doll_v7`).
## Proporsi & sudut ortogonal 38° top-down dikalibrasi 1:1 terhadap `hero_knight_helm_v7`:
## - Tinggi total ~40 px (head_top ~32, feet_y = 72) di dalam sel 88x88
## - Kepala bulat chibi-heroic ~15-16 px dengan dahi/ubun-ubun tinggi & mata duduk rendah (efek kamera 38° dari atas)
## - Bahu lebar & membulat (~18 px termasuk lengan), torso padat (~13 px), kaki kokoh (~11 px, lebar 2 kaki 12 px)
## - 13 aksi x 8 arah penuh, packed lossless kompatibel penuh dengan `PixelKitRig`.

const OUT_DIR: String = "res://assets/rig/knight_base_doll_v7"
const CELL: int = 88
const CX: float = 43.5
const FEET_Y: float = 71.5
const ORTHO_PITCH: float = deg_to_rad(36.0)

const DIRS: Array[String] = ["S", "SW", "W", "NW", "N", "NE", "E", "SE"]
const DIR_YAW_DEG: Array[float] = [0.0, 45.0, 90.0, 135.0, 180.0, 135.0, 90.0, 45.0]
const DIR_MIRROR: Array[bool] = [false, false, false, false, false, true, true, true]

# 9 warna murni palet kulit hangat Legenda Lumina (0 #000000, 0 semi-alpha)
const PAL_LIGHT: Color = Color(255.0 / 255.0, 235.0 / 255.0, 198.0 / 255.0, 1.0)    # #ffebc6 highlight atas
const PAL_MAIN: Color = Color(250.0 / 255.0, 210.0 / 255.0, 170.0 / 255.0, 1.0)     # #fad2aa kulit utama
const PAL_SOFT: Color = Color(236.0 / 255.0, 184.0 / 255.0, 144.0 / 255.0, 1.0)     # #ecb890 shading lembut / sisi jauh
const PAL_MID: Color = Color(214.0 / 255.0, 138.0 / 255.0, 100.0 / 255.0, 1.0)      # #d68a64 bayangan dalam
const PAL_OUTLINE: Color = Color(115.0 / 255.0, 64.0 / 255.0, 44.0 / 255.0, 1.0)    # #73402c outline hangat
const PAL_DEEP: Color = Color(78.0 / 255.0, 42.0 / 255.0, 28.0 / 255.0, 1.0)        # #4e2a1c outline bawah / dalam
const PAL_EYE_W: Color = Color(242.0 / 255.0, 247.0 / 255.0, 252.0 / 255.0, 1.0)    # #f2f7fc sklera mata
const PAL_EYE_BLUE: Color = Color(34.0 / 255.0, 128.0 / 255.0, 194.0 / 255.0, 1.0)  # #2280c2 iris biru
const PAL_EYE_DARK: Color = Color(22.0 / 255.0, 66.0 / 255.0, 104.0 / 255.0, 1.0)   # #164268 pupil atas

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
]

# Part IDs untuk mendeteksi garis pemisah interior antar bagian tubuh
const PART_NONE: int = 0
const PART_HEAD: int = 1
const PART_TORSO: int = 2
const PART_ARM_L: int = 3
const PART_ARM_R: int = 4
const PART_LEG_L: int = 5
const PART_LEG_R: int = 6

var _cos_p: float = 0.0
var _sin_p: float = 0.0
var _zbuf: PackedFloat32Array = PackedFloat32Array()
var _pbuf: PackedInt32Array = PackedInt32Array()
var _sbuf: PackedInt32Array = PackedInt32Array() # 0=empty, 1=light, 2=main, 3=soft, 4=mid


func _init() -> void:
	_cos_p = cos(ORTHO_PITCH)
	_sin_p = sin(ORTHO_PITCH)
	_zbuf.resize(CELL * CELL)
	_pbuf.resize(CELL * CELL)
	_sbuf.resize(CELL * CELL)

	print_rich("[b]bake_knight_base_doll_v7:[/b] Membake base body polos ortogonal 36° (proporsi Ksatria Helm)...")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))

	var sheet_frames: Array = [[], [], []]
	var rects: Array = []
	var packed: Dictionary = {}
	var hash_to_idx: Dictionary = {}
	var head_top_min: int = CELL

	for spec: Dictionary in ANIM_SPECS:
		var aname: String = String(spec["name"])
		var nframes: int = int(spec["frames"])
		var sid: int = int(spec["sheet"])

		for di: int in range(8):
			var dname: String = DIRS[di]
			var key: String = "%s_%s" % [dname, aname]
			var idxs: Array[int] = []
			for fi: int in range(nframes):
				var t: float = float(fi) / float(nframes)
				var cell_img: Image = _render_frame(di, aname, t)
				var bbox: Rect2i = _alpha_bbox(cell_img)
				if bbox.size.x <= 0 or bbox.size.y <= 0:
					bbox = Rect2i(36, 36, 16, 36)
				if aname == "idle" and fi == 0 and bbox.position.y < head_top_min:
					head_top_min = bbox.position.y
				var cropped: Image = cell_img.get_region(bbox)
				var hkey: String = "%d|%d|%d|%d|%d|%s" % [
					sid, bbox.position.x, bbox.position.y, bbox.size.x, bbox.size.y,
					cropped.get_data().hex_encode().md5_text()
				]
				if hash_to_idx.has(hkey):
					idxs.append(int(hash_to_idx[hkey]))
				else:
					var ridx: int = rects.size()
					hash_to_idx[hkey] = ridx
					rects.append([sid, 0, 0, bbox.size.x, bbox.size.y, bbox.position.x, bbox.position.y])
					(sheet_frames[sid] as Array).append({"idx": ridx, "img": cropped})
					idxs.append(ridx)
			packed[key] = idxs

	var sheet_names: Array[String] = ["sheet.png", "combat.png", "water.png"]
	var abs_out: String = ProjectSettings.globalize_path(OUT_DIR)
	for sid: int in range(3):
		var atlas: Image = _pack_shelf(sheet_frames[sid] as Array, rects, 640)
		atlas.save_png("%s/%s" % [abs_out, sheet_names[sid]])
		print_rich("  - %s: %dx%d (%d frame unik)" % [sheet_names[sid], atlas.get_width(), atlas.get_height(), (sheet_frames[sid] as Array).size()])

	var anim_dict: Dictionary = {}
	for spec: Dictionary in ANIM_SPECS:
		anim_dict[String(spec["name"])] = {
			"frames": int(spec["frames"]),
			"fps": float(spec["fps"]),
			"loop": bool(spec["loop"]),
		}

	var meta: Dictionary = {
		"build": "knight_base_doll",
		"cell": float(CELL),
		"dirs": DIRS,
		"feet_y": 72.0,
		"head_top": float(head_top_min),
		"sit_seat_y": 66.0,
		"swim_water_y": 61.0,
		"orig_portrait_rect": [33.0, 31.0, 22.0, 22.0],
		"portrait_rect": [33.0, 31.0, 22.0, 22.0],
		"animations": anim_dict,
		"packed": packed,
		"rects": rects,
	}
	var f: FileAccess = FileAccess.open("%s/anim_meta.json" % abs_out, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(meta))
		f.close()
	print_rich("[b]SELESAI:[/b] %d frame unik tersimpan di %s (head_top=%d, feet_y=72)" % [rects.size(), OUT_DIR, head_top_min])
	quit(0)


func _render_frame(di: int, aname: String, t: float) -> Image:
	var yaw: float = deg_to_rad(DIR_YAW_DEG[di])
	var mirror: bool = DIR_MIRROR[di]
	var pose: Dictionary = _sample_pose(aname, t)
	var img: Image = _rasterize_pose(pose, yaw, di)
	if mirror:
		img.flip_x()
	return img


## Mengembalikan dictionary sendi 3D dalam ruang karakter:
## x = kanan karakter (+), kiri karakter (-)
## y = atas (+), 0 = tanah (telapak kaki menapak y = 0..1.5)
## z = depan karakter (+) menghadap kamera saat S (yaw=0)
func _sample_pose(aname: String, t: float) -> Dictionary:
	var tau: float = TAU * t
	# Proporsi Ksatria Helm (dalam unit 3D yang diproyeksikan cos(36°)=0.809 ke layar):
	# Total tinggi layar = ~40 px -> tinggi 3D ~ 47 unit:
	# - Kaki (y = 0..14.0): telapak 0..2.2, betis 2.2..8.2, paha 8.2..14.0 (pinggul di y=14.2)
	# - Torso (y = 14.0..28.5): pinggul 14.5, pinggang 19.0, dada 24.5, bahu 26.8
	# - Kepala (y = 29.0..46.8): pusat kepala di y=37.5 (radius x=7.4, y=8.4, z=7.4)
	var pelv_y: float = 14.2
	var pelv_z: float = 0.0
	var torso_pitch: float = 0.0
	var torso_twist: float = 0.0
	var head_pitch: float = 0.0
	var head_bob: float = 0.0

	# Sudut sendi (radian): pitch (+ = ayun ke depan z+), splay (+ = menjauh ke samping x)
	var l_arm_p: float = 0.0
	var r_arm_p: float = 0.0
	var l_arm_s: float = 0.08
	var r_arm_s: float = 0.08
	var l_elb_p: float = 0.14
	var r_elb_p: float = 0.14

	var l_leg_p: float = 0.0
	var r_leg_p: float = 0.0
	var l_knee_p: float = 0.0
	var r_knee_p: float = 0.0
	var l_foot_lift: float = 0.0
	var r_foot_lift: float = 0.0

	var sit_mode: bool = false
	var swim_mode: bool = false

	match aname:
		"idle":
			var br: float = sin(tau)
			pelv_y += br * 0.25
			head_bob = br * 0.35
			l_arm_s = 0.09 + br * 0.02
			r_arm_s = 0.09 + br * 0.02
			l_elb_p = 0.15
			r_elb_p = 0.15
		"walk":
			var s: float = sin(tau)
			var c: float = cos(tau)
			pelv_y += absf(c) * 0.9 - 0.45
			torso_pitch = 0.06
			torso_twist = s * 0.14
			head_bob = absf(c) * 0.35 - 0.15
			# Kaki ayun alami proporsional top-down (tidak menjulur melewati lantai di S/N)
			l_leg_p = s * 0.48
			r_leg_p = -s * 0.48
			l_knee_p = maxf(0.0, -c) * 0.55 + maxf(0.0, -s) * 0.25
			r_knee_p = maxf(0.0, c) * 0.55 + maxf(0.0, s) * 0.25
			l_foot_lift = maxf(0.0, -c) * 1.4 + maxf(0.0, s) * 1.1
			r_foot_lift = maxf(0.0, c) * 1.4 + maxf(0.0, -s) * 1.1
			# Lengan ayun berlawanan kaki
			l_arm_p = -s * 0.52
			r_arm_p = s * 0.52
			l_elb_p = 0.20 + maxf(0.0, -s) * 0.32
			r_elb_p = 0.20 + maxf(0.0, s) * 0.32
			l_arm_s = 0.10
			r_arm_s = 0.10
		"run":
			var s: float = sin(tau)
			var c: float = cos(tau)
			pelv_y += absf(c) * 1.6 - 0.85
			pelv_z = 0.6
			torso_pitch = 0.20
			torso_twist = s * 0.22
			head_pitch = -0.08
			head_bob = absf(c) * 0.45 - 0.2
			l_leg_p = s * 0.72
			r_leg_p = -s * 0.72
			l_knee_p = maxf(0.0, -c) * 0.90 + maxf(0.0, -s) * 0.35
			r_knee_p = maxf(0.0, c) * 0.90 + maxf(0.0, s) * 0.35
			l_foot_lift = maxf(0.0, -c) * 2.2 + maxf(0.0, s) * 1.8
			r_foot_lift = maxf(0.0, c) * 2.2 + maxf(0.0, -s) * 1.8
			l_arm_p = -s * 0.85
			r_arm_p = s * 0.85
			l_elb_p = 0.68 + maxf(0.0, -s) * 0.40
			r_elb_p = 0.68 + maxf(0.0, s) * 0.40
			l_arm_s = 0.14
			r_arm_s = 0.14
		"sit":
			sit_mode = true
			pelv_y = 9.5 + sin(tau) * 0.2
			pelv_z = -1.0
			l_leg_p = 1.28
			r_leg_p = 1.28
			l_knee_p = 1.20
			r_knee_p = 1.20
			l_arm_p = 0.32
			r_arm_p = 0.32
			l_elb_p = 0.55
			r_elb_p = 0.55
		"jab":
			var p: float = _attack_curve(t, 0.22, 0.48)
			torso_twist = -0.25 + p * 0.62
			torso_pitch = p * 0.16
			pelv_z = p * 1.6
			r_arm_p = -0.25 + p * 1.72
			r_elb_p = 0.85 * (1.0 - p) + 0.08
			l_arm_p = 0.40 - p * 0.45
			l_elb_p = 0.95
			l_leg_p = p * 0.32
			r_leg_p = -p * 0.32
		"cross":
			var p: float = _attack_curve(t, 0.26, 0.52)
			torso_twist = 0.32 - p * 0.78
			torso_pitch = p * 0.22
			pelv_z = p * 2.2
			l_arm_p = -0.35 + p * 1.85
			l_elb_p = 0.95 * (1.0 - p) + 0.06
			r_arm_p = 0.42 - p * 0.55
			r_elb_p = 0.90
			r_leg_p = p * 0.38
			l_leg_p = -p * 0.36
		"uppercut":
			var p: float = _attack_curve(t, 0.28, 0.55)
			pelv_y += -1.2 * (1.0 - p) + p * 1.4
			torso_twist = -0.30 + p * 0.72
			torso_pitch = 0.22 - p * 0.30
			r_arm_p = -0.45 + p * 2.35
			r_elb_p = 0.95 - p * 0.35
			l_arm_p = 0.35 - p * 0.45
			l_elb_p = 0.85
			l_leg_p = p * 0.35
			r_leg_p = -p * 0.30
		"kick":
			var p: float = _attack_curve(t, 0.24, 0.54)
			torso_pitch = -p * 0.24
			torso_twist = -p * 0.35
			pelv_z = p * 1.2
			r_leg_p = -0.20 + p * 1.65
			r_knee_p = 0.95 * (1.0 - p) + 0.08
			l_leg_p = -0.08
			l_arm_p = 0.45 - p * 0.65
			r_arm_p = -0.35 + p * 0.55
			l_elb_p = 0.75
			r_elb_p = 0.75
		"chop":
			var up_p: float = clampf(t / 0.35, 0.0, 1.0)
			var down_p: float = clampf((t - 0.35) / 0.25, 0.0, 1.0)
			var rec_p: float = clampf((t - 0.65) / 0.35, 0.0, 1.0)
			var swing: float = sin(up_p * PI * 0.5) * (1.0 - down_p) - sin(down_p * PI * 0.5) * (1.0 - rec_p)
			torso_pitch = -swing * 0.26
			torso_twist = swing * 0.25
			r_arm_p = 1.2 + swing * 1.35
			l_arm_p = 1.1 + swing * 1.25
			r_arm_s = 0.02
			l_arm_s = 0.02
			r_elb_p = 0.45
			l_elb_p = 0.45
			l_leg_p = maxf(0.0, -swing) * 0.32
			r_leg_p = -maxf(0.0, -swing) * 0.28
		"windup":
			var p: float = sin(clampf(t, 0.0, 1.0) * PI * 0.5)
			pelv_y -= p * 1.2
			torso_twist = -p * 0.42
			torso_pitch = p * 0.16
			r_arm_p = -p * 0.72
			r_elb_p = 0.95
			l_arm_p = p * 0.58
			l_elb_p = 0.85
			l_leg_p = p * 0.26
			r_leg_p = -p * 0.26
		"swim_idle":
			swim_mode = true
			pelv_y = 11.0 + sin(tau) * 0.7
			l_arm_s = 0.55 + sin(tau) * 0.15
			r_arm_s = 0.55 + sin(tau) * 0.15
			l_arm_p = 0.35 + cos(tau) * 0.15
			r_arm_p = 0.35 + cos(tau) * 0.15
			l_elb_p = 0.55
			r_elb_p = 0.55
			l_leg_p = sin(tau) * 0.30
			r_leg_p = -sin(tau) * 0.30
		"swim_move":
			swim_mode = true
			var s: float = sin(tau)
			pelv_y = 11.2 + s * 0.6
			torso_pitch = 0.28
			l_arm_p = 0.65 + s * 0.85
			r_arm_p = 0.65 - s * 0.85
			l_arm_s = 0.38
			r_arm_s = 0.38
			l_elb_p = 0.48
			r_elb_p = 0.48
			l_leg_p = -0.25 + s * 0.45
			r_leg_p = -0.25 - s * 0.45
		"climb_bank":
			var p: float = t
			pelv_y = 10.5 + p * 4.5
			torso_pitch = 0.38 * (1.0 - p)
			l_arm_p = 1.6 * (1.0 - p) + 0.2
			r_arm_p = 1.4 * (1.0 - p) + 0.2
			l_elb_p = 0.65
			r_elb_p = 0.65
			l_leg_p = 0.85 * (1.0 - p)
			l_knee_p = 0.95 * (1.0 - p)
			r_leg_p = 0.45 * (1.0 - p)

	# Hitung posisi sendi 3D
	var pelv: Vector3 = Vector3(0.0, pelv_y, pelv_z)
	var torso_up: Vector3 = Vector3(0.0, cos(torso_pitch), sin(torso_pitch))
	var chest: Vector3 = pelv + torso_up * 10.6
	var neck: Vector3 = pelv + torso_up * 13.6
	var head_c: Vector3 = neck + Vector3(0.0, 8.6 + head_bob, sin(torso_pitch) * 1.4)

	# Lebar bahu & pinggul (proporsi padat & bahu melandai membulat seperti Ksatria Helm)
	var sh_half: float = 6.2
	var hip_half: float = 3.1
	var ct: float = cos(torso_twist)
	var st: float = sin(torso_twist)
	var right_v: Vector3 = Vector3(ct, 0.0, -st)
	var fwd_v: Vector3 = Vector3(st, 0.0, ct)

	var l_sh: Vector3 = chest - right_v * sh_half + Vector3(0.0, 0.1, 0.0)
	var r_sh: Vector3 = chest + right_v * sh_half + Vector3(0.0, 0.1, 0.0)
	var l_hip: Vector3 = pelv - Vector3(hip_half, 0.3, 0.0)
	var r_hip: Vector3 = pelv + Vector3(hip_half, -0.3, 0.0)

	# Lengan (upper 5.8, lower 5.2 -> ujung tangan berhenti rapi di sisi pinggul)
	var l_u_dir: Vector3 = _limb_dir(-1.0, l_arm_p, l_arm_s, right_v, fwd_v)
	var r_u_dir: Vector3 = _limb_dir(1.0, r_arm_p, r_arm_s, right_v, fwd_v)
	var l_elb: Vector3 = l_sh + l_u_dir * 5.8
	var r_elb: Vector3 = r_sh + r_u_dir * 5.8
	var l_f_dir: Vector3 = _limb_dir(-1.0, l_arm_p + l_elb_p, l_arm_s * 0.25, right_v, fwd_v)
	var r_f_dir: Vector3 = _limb_dir(1.0, r_arm_p + r_elb_p, r_arm_s * 0.25, right_v, fwd_v)
	var l_hand: Vector3 = l_elb + l_f_dir * 5.2
	var r_hand: Vector3 = r_elb + r_f_dir * 5.2

	# Kaki (thigh 6.6, shin 6.4)
	var l_th_dir: Vector3 = Vector3(0.0, -cos(l_leg_p), sin(l_leg_p))
	var r_th_dir: Vector3 = Vector3(0.0, -cos(r_leg_p), sin(r_leg_p))
	var l_knee: Vector3 = l_hip + l_th_dir * 6.6
	var r_knee: Vector3 = r_hip + r_th_dir * 6.6
	var l_sh_dir: Vector3 = Vector3(0.0, -cos(l_leg_p - l_knee_p), sin(l_leg_p - l_knee_p))
	var r_sh_dir: Vector3 = Vector3(0.0, -cos(r_leg_p - r_knee_p), sin(r_leg_p - r_knee_p))
	var l_ank: Vector3 = l_knee + l_sh_dir * 6.4 + Vector3(0.0, l_foot_lift, 0.0)
	var r_ank: Vector3 = r_knee + r_sh_dir * 6.4 + Vector3(0.0, r_foot_lift, 0.0)

	# Clamp kaki agar tidak menembus lantai saat berdiri/jalan/lari/serang
	if not sit_mode and not swim_mode:
		var min_y: float = minf(l_ank.y, r_ank.y)
		if min_y < 1.6:
			var lift: float = 1.6 - min_y
			pelv.y += lift; chest.y += lift; neck.y += lift; head_c.y += lift
			l_sh.y += lift; r_sh.y += lift; l_elb.y += lift; r_elb.y += lift
			l_hand.y += lift; r_hand.y += lift
			l_hip.y += lift; r_hip.y += lift; l_knee.y += lift; r_knee.y += lift
			l_ank.y += lift; r_ank.y += lift

	return {
		"aname": aname,
		"pelv": pelv, "chest": chest, "neck": neck, "head": head_c,
		"l_sh": l_sh, "r_sh": r_sh, "l_elb": l_elb, "r_elb": r_elb,
		"l_hand": l_hand, "r_hand": r_hand,
		"l_hip": l_hip, "r_hip": r_hip, "l_knee": l_knee, "r_knee": r_knee,
		"l_ank": l_ank, "r_ank": r_ank,
		"torso_twist": torso_twist,
		"head_pitch": head_pitch,
		"sym_allowed": (aname == "idle" or aname == "sit"),
	}


func _limb_dir(side_sign: float, pitch: float, splay: float, right_v: Vector3, fwd_v: Vector3) -> Vector3:
	var down_v: Vector3 = Vector3(0.0, -1.0, 0.0)
	var v: Vector3 = down_v * cos(pitch) + fwd_v * sin(pitch) + right_v * (side_sign * splay)
	return v.normalized()


func _attack_curve(t: float, wind: float, peak: float) -> float:
	if t < wind:
		return -0.25 * sin((t / wind) * PI * 0.5)
	if t < peak:
		var u: float = (t - wind) / maxf(0.01, peak - wind)
		return -0.25 + 1.25 * sin(u * PI * 0.5)
	var r: float = (t - peak) / maxf(0.01, 1.0 - peak)
	return cos(r * PI * 0.5)


func _rasterize_pose(pose: Dictionary, yaw: float, di: int) -> Image:
	_zbuf.fill(-9999.0)
	_pbuf.fill(PART_NONE)
	_sbuf.fill(0)

	var cy: float = cos(yaw)
	var sy: float = sin(yaw)

	# Clamp screen_y telapak kaki agar langkah di S/N tidak pernah turun melewati garis lantai FEET_Y
	var aname_s: String = String(pose["aname"])
	if aname_s != "sit" and aname_s != "swim_idle" and aname_s != "swim_move":
		var l_ank_p: Vector3 = _project(_rot_y(pose["l_ank"] as Vector3, cy, sy))
		var r_ank_p: Vector3 = _project(_rot_y(pose["r_ank"] as Vector3, cy, sy))
		var max_sy: float = maxf(l_ank_p.y, r_ank_p.y)
		if max_sy > FEET_Y - 1.2:
			var lift_y: float = (max_sy - (FEET_Y - 1.2)) / _cos_p
			for k: String in ["pelv", "chest", "neck", "head", "l_sh", "r_sh", "l_elb", "r_elb", "l_hand", "r_hand", "l_hip", "r_hip", "l_knee", "r_knee", "l_ank", "r_ank"]:
				var pv: Vector3 = pose[k] as Vector3
				pose[k] = Vector3(pv.x, pv.y + lift_y, pv.z)

	# Tentukan sisi mana yang jauh dari kamera untuk depth shading halus
	var l_far: bool = di in [1, 2, 3, 5, 6, 7] and (_rot_y(pose["l_sh"] as Vector3, cy, sy).z < _rot_y(pose["r_sh"] as Vector3, cy, sy).z)
	var r_far: bool = di in [1, 2, 3, 5, 6, 7] and (_rot_y(pose["r_sh"] as Vector3, cy, sy).z < _rot_y(pose["l_sh"] as Vector3, cy, sy).z)

	# 1. TORSO (1 volume menyatu mulus, padat di tampak samping W, tanpa garis melintang "roti sobek")
	var pelv: Vector3 = pose["pelv"] as Vector3
	var chest: Vector3 = pose["chest"] as Vector3
	var neck: Vector3 = pose["neck"] as Vector3
	var torso_mid: Vector3 = pelv.lerp(chest, 0.52)

	# Badan utama 1 elipsoid padat halus (lebar x=6.0, tinggi y=8.4, tebal depan-belakang z=5.2 -> gagah dari samping W!)
	_draw_ellipsoid(torso_mid + Vector3(0.0, 0.2, 0.1), Vector3(5.9, 8.2, 5.2), cy, sy, PART_TORSO, false)
	# Trapesius / pangkal bahu melandai 45° halus dari leher ke bahu (bebas bahu kotak 90°)
	_draw_ellipsoid(chest + Vector3(0.0, 1.0, 0.0), Vector3(5.4, 3.2, 4.4), cy, sy, PART_TORSO, false)
	# Bahu deltoid membulat menyatu alami dengan lengan atas
	_draw_ellipsoid(pose["l_sh"] as Vector3, Vector3(2.25, 2.25, 2.45), cy, sy, PART_ARM_L, l_far)
	_draw_ellipsoid(pose["r_sh"] as Vector3, Vector3(2.25, 2.25, 2.45), cy, sy, PART_ARM_R, r_far)
	# Leher pendek kokoh (menghubungkan bahu & kepala tanpa celah)
	_draw_capsule(chest + Vector3(0.0, 1.4, 0.0), neck + Vector3(0.0, 2.2, 0.0), 3.2, 3.0, cy, sy, PART_TORSO, false)

	# 2. LENGAN KIRI & KANAN (tebal kokoh ~3.8-4.2 px, kepalan bulat)
	_draw_capsule(pose["l_sh"] as Vector3, pose["l_elb"] as Vector3, 2.1, 1.95, cy, sy, PART_ARM_L, l_far)
	_draw_capsule(pose["l_elb"] as Vector3, pose["l_hand"] as Vector3, 1.9, 1.8, cy, sy, PART_ARM_L, l_far)
	_draw_ellipsoid(pose["l_hand"] as Vector3, Vector3(2.0, 2.0, 2.0), cy, sy, PART_ARM_L, l_far)

	_draw_capsule(pose["r_sh"] as Vector3, pose["r_elb"] as Vector3, 2.1, 1.95, cy, sy, PART_ARM_R, r_far)
	_draw_capsule(pose["r_elb"] as Vector3, pose["r_hand"] as Vector3, 1.9, 1.8, cy, sy, PART_ARM_R, r_far)
	_draw_ellipsoid(pose["r_hand"] as Vector3, Vector3(2.0, 2.0, 2.0), cy, sy, PART_ARM_R, r_far)

	# 3. KAKI KIRI & KANAN (paha kokoh, betis mantap, telapak membulat ke depan)
	_draw_capsule(pose["l_hip"] as Vector3, pose["l_knee"] as Vector3, 2.45, 2.2, cy, sy, PART_LEG_L, l_far)
	_draw_capsule(pose["l_knee"] as Vector3, pose["l_ank"] as Vector3, 2.15, 2.05, cy, sy, PART_LEG_L, l_far)
	var l_toe: Vector3 = (pose["l_ank"] as Vector3) + Vector3(0.0, -0.5, 1.75)
	_draw_capsule(pose["l_ank"] as Vector3, l_toe, 2.1, 1.9, cy, sy, PART_LEG_L, l_far)

	_draw_capsule(pose["r_hip"] as Vector3, pose["r_knee"] as Vector3, 2.45, 2.2, cy, sy, PART_LEG_R, r_far)
	_draw_capsule(pose["r_knee"] as Vector3, pose["r_ank"] as Vector3, 2.15, 2.05, cy, sy, PART_LEG_R, r_far)
	var r_toe: Vector3 = (pose["r_ank"] as Vector3) + Vector3(0.0, -0.5, 1.75)
	_draw_capsule(pose["r_ank"] as Vector3, r_toe, 2.1, 1.9, cy, sy, PART_LEG_R, r_far)

	# 4. KEPALA (bulat agak lebar chibi-heroic 36° top-down — 1:1 proporsi Ksatria Helm, bukan lonjong telur!)
	var head_c: Vector3 = pose["head"] as Vector3
	_draw_ellipsoid(head_c + Vector3(0.0, 0.5, -0.1), Vector3(7.6, 6.9, 7.2), cy, sy, PART_HEAD, false)
	_draw_ellipsoid(head_c + Vector3(0.0, -1.8, 0.4), Vector3(6.9, 4.9, 6.5), cy, sy, PART_HEAD, false)
	# Telinga kecil lembut di sisi kiri & kanan kepala (1 px rapi, bukan kuping elf)
	_draw_ellipsoid(head_c + Vector3(-6.7, -1.6, -0.3), Vector3(1.0, 1.3, 1.0), cy, sy, PART_HEAD, false)
	_draw_ellipsoid(head_c + Vector3(6.7, -1.6, -0.3), Vector3(1.0, 1.3, 1.0), cy, sy, PART_HEAD, false)

	# Konversi buffer shading -> Image RGBA8
	var img: Image = Image.create(CELL, CELL, false, Image.FORMAT_RGBA8)
	for y: int in range(CELL):
		for x: int in range(CELL):
			var idx: int = y * CELL + x
			var s: int = _sbuf[idx]
			if s == 0:
				continue
			var col: Color = PAL_MAIN
			if s == 1:
				col = PAL_LIGHT
			elif s == 3:
				col = PAL_SOFT
			elif s == 4:
				col = PAL_MID
			img.set_pixel(x, y, col)

	# Tambahkan garis pemisah interior lembut pada lompatan Z nyata antar bagian tubuh
	_apply_interior_creases(img)

	# Gambar mata biru-putih presisi pixel-perfect di paruh bawah wajah (efek ortogonal 36°)
	_draw_eyes(img, head_c, cy, sy, di)

	# Simetri eksak untuk S(0) & N(4) pada pose diam/duduk
	if (di == 0 or di == 4) and bool(pose["sym_allowed"]):
		_mirror_exact_center(img)

	# Outline siluet 1 px terpadu hangat (0 #000000, 0 piksel yatim)
	_apply_silhouette_outline(img)
	return img


func _rot_y(v: Vector3, cy: float, sy: float) -> Vector3:
	return Vector3(v.x * cy - v.z * sy, v.y, v.x * sy + v.z * cy)


func _project(v_rot: Vector3) -> Vector3:
	# Mengembalikan (screen_x, screen_y, depth_z)
	var sx: float = CX + v_rot.x
	var sy: float = FEET_Y - (v_rot.y * _cos_p - v_rot.z * _sin_p)
	var depth: float = v_rot.z * _cos_p + v_rot.y * _sin_p
	return Vector3(sx, sy, depth)


func _draw_ellipsoid(center: Vector3, rad: Vector3, cy: float, sy: float, part_id: int, is_far: bool) -> void:
	var c_rot: Vector3 = _rot_y(center, cy, sy)
	var p: Vector3 = _project(c_rot)
	var max_r: float = maxf(rad.x, maxf(rad.y, rad.z)) + 1.5
	var x0: int = maxi(1, int(floorf(p.x - max_r)))
	var x1: int = mini(CELL - 2, int(ceilf(p.x + max_r)))
	var y0: int = maxi(1, int(floorf(p.y - max_r)))
	var y1: int = mini(CELL - 2, int(ceilf(p.y + max_r)))

	# Vektor arah cahaya top-down (atas sedikit depan-kiri)
	var light_dir: Vector3 = Vector3(-0.18, 0.86, 0.48).normalized()

	for py: int in range(y0, y1 + 1):
		for px: int in range(x0, x1 + 1):
			# Ray orthografik dari layar (px, py) dalam ruang kamera yang dimiringkan pitch
			var dx: float = float(px) - p.x
			var dy_scr: float = p.y - float(py) # + = atas layar
			# Pecahkan interseksi ray dengan elipsoid secara lokal (aproksimasi presisi dengan 5 sampel depth atau analitik)
			# Untuk elipsoid sejajar sumbu dunia, transformasikan ray ke ruang lokal
			var ray_dir_cam: Vector3 = Vector3(0.0, _sin_p, _cos_p) # menuju kamera (+depth)
			var up_cam: Vector3 = Vector3(0.0, _cos_p, -_sin_p)
			var base_rot: Vector3 = Vector3(dx, 0.0, 0.0) + up_cam * dy_scr
			# Invers rotasi Y (yaw) ke ruang lokal elipsoid
			var ro_loc: Vector3 = Vector3(base_rot.x * cy + base_rot.z * sy, base_rot.y, -base_rot.x * sy + base_rot.z * cy)
			var rd_loc: Vector3 = Vector3(ray_dir_cam.x * cy + ray_dir_cam.z * sy, ray_dir_cam.y, -ray_dir_cam.x * sy + ray_dir_cam.z * cy)

			var a: float = (rd_loc.x * rd_loc.x) / (rad.x * rad.x) + (rd_loc.y * rd_loc.y) / (rad.y * rad.y) + (rd_loc.z * rd_loc.z) / (rad.z * rad.z)
			var b: float = 2.0 * ((ro_loc.x * rd_loc.x) / (rad.x * rad.x) + (ro_loc.y * rd_loc.y) / (rad.y * rad.y) + (ro_loc.z * rd_loc.z) / (rad.z * rad.z))
			var c_val: float = (ro_loc.x * ro_loc.x) / (rad.x * rad.x) + (ro_loc.y * ro_loc.y) / (rad.y * rad.y) + (ro_loc.z * ro_loc.z) / (rad.z * rad.z) - 1.0
			var disc: float = b * b - 4.0 * a * c_val
			if disc < 0.0:
				continue
			# Ambil sisi paling dekat kamera (t paling besar karena ray_dir_cam menuju +depth)
			var t_hit: float = (-b + sqrt(disc)) / (2.0 * a)
			var hit_loc: Vector3 = ro_loc + rd_loc * t_hit
			var depth: float = p.z + t_hit
			var idx: int = py * CELL + px
			if depth <= _zbuf[idx]:
				continue
			_zbuf[idx] = depth
			_pbuf[idx] = part_id

			# Normal permukaan dalam ruang rotasi kamera
			var n_loc: Vector3 = Vector3(hit_loc.x / (rad.x * rad.x), hit_loc.y / (rad.y * rad.y), hit_loc.z / (rad.z * rad.z)).normalized()
			var n_rot: Vector3 = _rot_y(n_loc, cy, sy)
			var ndl: float = n_rot.dot(light_dir)
			_sbuf[idx] = _quantize_shade(ndl, is_far)


func _draw_capsule(a_pt: Vector3, b_pt: Vector3, ra: float, rb: float, cy: float, sy: float, part_id: int, is_far: bool) -> void:
	var a_r: Vector3 = _rot_y(a_pt, cy, sy)
	var b_r: Vector3 = _rot_y(b_pt, cy, sy)
	var steps: int = maxi(4, int(ceilf(a_r.distance_to(b_r) * 1.6)))
	for i: int in range(steps + 1):
		var u: float = float(i) / float(steps)
		var pos: Vector3 = a_pt.lerp(b_pt, u)
		var r: float = lerpf(ra, rb, u)
		_draw_ellipsoid(pos, Vector3(r, r, r), cy, sy, part_id, is_far)


func _quantize_shade(ndl: float, is_far: bool) -> int:
	if is_far:
		if ndl > 0.65:
			return 2 # main
		if ndl > -0.15:
			return 3 # soft
		return 4 # mid
	# Highlight hanya di puncak paling atas (ubun-ubun, bahu atas), wajah & dada pakai PAL_MAIN agar bersih & sklera mata kontras
	if ndl > 0.80:
		return 1 # light
	if ndl > 0.05:
		return 2 # main
	if ndl > -0.35:
		return 3 # soft
	return 4 # mid


func _apply_interior_creases(img: Image) -> void:
	var soft_marks: Array[Vector2i] = []
	var dark_marks: Array[Vector2i] = []
	for y: int in range(1, CELL - 1):
		for x: int in range(1, CELL - 1):
			var idx: int = y * CELL + x
			var pid: int = _pbuf[idx]
			if pid == PART_NONE:
				continue
			var z0: float = _zbuf[idx]
			# 1. Bayangan dagu di bawah kepala (garis leher/dagu tegas seperti Ksatria Helm)
			var idx_u: int = (y - 1) * CELL + x
			if _pbuf[idx_u] == PART_HEAD and pid != PART_HEAD:
				dark_marks.append(Vector2i(x, y))
				continue
			# 2. Pemisah lengan vs torso & paha vs paha agar siluet bagian tubuh terbaca jelas
			var idx_l: int = y * CELL + (x - 1)
			var idx_r: int = y * CELL + (x + 1)
			var pl: int = _pbuf[idx_l]
			var pr: int = _pbuf[idx_r]
			var is_arm: bool = (pid == PART_ARM_L or pid == PART_ARM_R)
			var is_leg: bool = (pid == PART_LEG_L or pid == PART_LEG_R)
			if pid == PART_TORSO and (pl == PART_ARM_L or pl == PART_ARM_R or pr == PART_ARM_L or pr == PART_ARM_R):
				soft_marks.append(Vector2i(x, y))
			elif is_arm and ((pl == PART_TORSO and _zbuf[idx_l] < z0 - 0.8) or (pr == PART_TORSO and _zbuf[idx_r] < z0 - 0.8)):
				soft_marks.append(Vector2i(x, y))
			elif is_leg and ((pl != PART_NONE and pl != pid and (pl == PART_LEG_L or pl == PART_LEG_R)) or (pr != PART_NONE and pr != pid and (pr == PART_LEG_L or pr == PART_LEG_R))):
				soft_marks.append(Vector2i(x, y))
	for m: Vector2i in soft_marks:
		img.set_pixel(m.x, m.y, PAL_MID)
	for m: Vector2i in dark_marks:
		img.set_pixel(m.x, m.y, PAL_OUTLINE)


func _draw_eyes(img: Image, head_c: Vector3, cy: float, sy: float, di: int) -> void:
	# Hanya tampak di S(0), SW(1), W(2), SE(7), E(6) (di=5,6,7 akan di-mirror dari 3,2,1)
	if di == 3 or di == 4 or di == 5:
		return
	var h_rot: Vector3 = _rot_y(head_c, cy, sy)
	var hp: Vector3 = _project(h_rot)
	# Posisi mata duduk rendah di paruh bawah kepala (+2..+4 px dari pusat proyeksi kepala) -> kunci 36° top-down!
	var ey: int = int(roundf(hp.y + 1.6))
	if di == 0:
		# Depan penuh (S): dua mata 2x3 simetris di sekitar CX=43.5 (x=40..41 dan x=46..47)
		var lx: int = int(roundf(hp.x - 3.5))
		var rx: int = int(roundf(hp.x + 2.5))
		_stamp_eye_front(img, lx, ey, true)
		_stamp_eye_front(img, rx, ey, false)
	elif di == 1 or di == 7:
		# Serong depan (SW): wajah menghadap kiri-bawah
		var far_x: int = int(roundf(hp.x - 5.2))
		var near_x: int = int(roundf(hp.x - 1.2))
		_stamp_eye_side(img, far_x, ey)
		_stamp_eye_front(img, near_x, ey, false)
	elif di == 2 or di == 6:
		# Samping (W): 1 mata profil di tepi kiri wajah
		var wx: int = int(roundf(hp.x - 4.8))
		_stamp_eye_side(img, wx, ey)


func _stamp_eye_front(img: Image, x0: int, y0: int, is_left_eye: bool) -> void:
	# 2x3 px: sklera putih di sisi luar, iris biru gelap di atas & biru cerah di bawah
	var outer_x: int = x0 if is_left_eye else x0 + 1
	var inner_x: int = x0 + 1 if is_left_eye else x0
	_safe_px(img, outer_x, y0, PAL_EYE_W)
	_safe_px(img, outer_x, y0 + 1, PAL_EYE_W)
	_safe_px(img, outer_x, y0 + 2, PAL_EYE_W)
	_safe_px(img, inner_x, y0, PAL_EYE_DARK)
	_safe_px(img, inner_x, y0 + 1, PAL_EYE_BLUE)
	_safe_px(img, inner_x, y0 + 2, PAL_EYE_DARK)


func _stamp_eye_side(img: Image, x0: int, y0: int) -> void:
	# 2x3 px profil menghadap kiri: iris di kiri, sklera di kanan
	_safe_px(img, x0, y0, PAL_EYE_DARK)
	_safe_px(img, x0, y0 + 1, PAL_EYE_BLUE)
	_safe_px(img, x0, y0 + 2, PAL_EYE_DARK)
	_safe_px(img, x0 + 1, y0, PAL_EYE_W)
	_safe_px(img, x0 + 1, y0 + 1, PAL_EYE_W)
	_safe_px(img, x0 + 1, y0 + 2, PAL_EYE_W)


func _safe_px(img: Image, x: int, y: int, col: Color) -> void:
	if x >= 0 and x < CELL and y >= 0 and y < CELL:
		if img.get_pixel(x, y).a > 0.5:
			img.set_pixel(x, y, col)


func _mirror_exact_center(img: Image) -> void:
	# Sumbu tengah x=43.5 -> cermin sisi kiri (0..43) ke kanan (87-x)
	for y: int in range(CELL):
		for x: int in range(44):
			var c: Color = img.get_pixel(x, y)
			img.set_pixel(87 - x, y, c)


func _apply_silhouette_outline(img: Image) -> void:
	var out_pts: Array[Vector3i] = []
	for y: int in range(1, CELL - 1):
		for x: int in range(1, CELL - 1):
			if img.get_pixel(x, y).a > 0.5:
				continue
			var has_u: bool = img.get_pixel(x, y - 1).a > 0.5
			var has_d: bool = img.get_pixel(x, y + 1).a > 0.5
			var has_l: bool = img.get_pixel(x - 1, y).a > 0.5
			var has_r: bool = img.get_pixel(x + 1, y).a > 0.5
			if has_u or has_d or has_l or has_r:
				# Bagian bawah (menapak/di bawah badan) pakai PAL_DEEP, sisanya PAL_OUTLINE hangat
				var is_bottom: int = 1 if (has_u and not has_d) else 0
				out_pts.append(Vector3i(x, y, is_bottom))
	for pt: Vector3i in out_pts:
		img.set_pixel(pt.x, pt.y, PAL_DEEP if pt.z == 1 else PAL_OUTLINE)


func _alpha_bbox(img: Image) -> Rect2i:
	var min_x: int = CELL
	var min_y: int = CELL
	var max_x: int = -1
	var max_y: int = -1
	for y: int in range(CELL):
		for x: int in range(CELL):
			if img.get_pixel(x, y).a > 0.5:
				if x < min_x: min_x = x
				if y < min_y: min_y = y
				if x > max_x: max_x = x
				if y > max_y: max_y = y
	if max_x < min_x:
		return Rect2i(0, 0, 0, 0)
	return Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1)


func _pack_shelf(items: Array, rects: Array, max_w: int) -> Image:
	var sorted: Array = items.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ia: Image = a["img"] as Image
		var ib: Image = b["img"] as Image
		if ia.get_height() != ib.get_height():
			return ia.get_height() > ib.get_height()
		return ia.get_width() > ib.get_width()
	)
	var x: int = 1
	var y: int = 1
	var shelf_h: int = 0
	var used_w: int = 4
	var placements: Array[Dictionary] = []
	for it: Dictionary in sorted:
		var img: Image = it["img"] as Image
		var w: int = img.get_width()
		var h: int = img.get_height()
		if x + w + 1 > max_w:
			x = 1
			y += shelf_h + 1
			shelf_h = 0
		placements.append({"it": it, "x": x, "y": y})
		var rarr: Array = rects[int(it["idx"])] as Array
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
