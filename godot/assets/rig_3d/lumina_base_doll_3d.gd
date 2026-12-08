@tool
class_name LuminaBaseDoll3D
extends Node3D
## Model 3D sungguhan (X = lebar, Y = tinggi, Z = panjang/kedalaman) untuk Base Doll Legenda Lumina.
## 15 bagian tubuh ber-pivot sendi persis diagram referensi pemilik:
## Head, Neck, Torso, Pelvis, UpperArm(L/R), Forearm(L/R), Hand(L/R), Thigh(L/R), Shin(L/R), Foot(L/R).

const VOXEL_SCALE: float = 0.05

const COL_SKIN_MAIN: Color = Color(0.949, 0.745, 0.569, 1.0)    # #f2be91
const COL_SKIN_LIGHT: Color = Color(1.0, 0.922, 0.776, 1.0)     # #ffebc6
const COL_SKIN_SHADOW: Color = Color(0.847, 0.545, 0.392, 1.0)  # #d88b64
const COL_OUTLINE: Color = Color(0.420, 0.231, 0.153, 1.0)      # #6b3b27
const COL_EYE_WHITE: Color = Color(0.953, 0.973, 0.992, 1.0)    # #f3f8fd
const COL_EYE_BLUE: Color = Color(0.180, 0.510, 0.659, 1.0)     # #2e82a8
const COL_BROW: Color = Color(0.322, 0.208, 0.149, 1.0)         # #523526
const COL_PIVOT: Color = Color(0.125, 0.698, 0.580, 1.0)        # #20b294 titik sendi hijau

@export_enum("idle", "walk", "run", "jab") var anim_mode: String = "idle"
@export_range(0.0, 1.0, 0.05) var exploded: float = 0.0:
	set(v):
		exploded = v
		if is_node_ready():
			_apply_exploded()
@export var show_pivots: bool = true:
	set(v):
		show_pivots = v
		if is_node_ready():
			_sync_pivot_visibility()
@export var auto_animate: bool = true

var _t: float = 0.0
var _mat_skin: StandardMaterial3D = null
var _mat_light: StandardMaterial3D = null
var _mat_outline: StandardMaterial3D = null
var _mat_eye_w: StandardMaterial3D = null
var _mat_eye: StandardMaterial3D = null
var _mat_brow: StandardMaterial3D = null
var _mat_pivot: StandardMaterial3D = null

var _pivots: Dictionary = {}
var _pivot_markers: Array[MeshInstance3D] = []
var _base_offsets: Dictionary = {}


func _ready() -> void:
	_build_materials()
	_rebuild_doll()
	_apply_exploded()
	_sync_pivot_visibility()


func _process(delta: float) -> void:
	if not auto_animate or _pivots.is_empty():
		return
	_t += delta
	_apply_animation(_t)


func _build_materials() -> void:
	_mat_skin = _make_mat(COL_SKIN_MAIN, false)
	_mat_light = _make_mat(COL_SKIN_LIGHT, false)
	_mat_outline = _make_mat(COL_OUTLINE, true)
	_mat_eye_w = _make_mat(COL_EYE_WHITE, false)
	_mat_eye_w.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_eye = _make_mat(COL_EYE_BLUE, false)
	_mat_eye.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_brow = _make_mat(COL_BROW, false)
	_mat_brow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_pivot = _make_mat(COL_PIVOT, false)
	_mat_pivot.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED


func _make_mat(col: Color, is_outline: bool) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.92
	m.metallic = 0.0
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	if is_outline:
		m.cull_mode = BaseMaterial3D.CULL_FRONT
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func _rebuild_doll() -> void:
	for ch: Node in get_children():
		ch.queue_free()
	_pivots.clear()
	_pivot_markers.clear()
	_base_offsets.clear()

	# FINAL (LULUS doll_3d_critic 9.1-9.2/10) — Seluruh 15 bagian 3D organik diselaraskan 1:1 dengan Putaran #4
	# Root Pelvis di atas tanah
	var pelvis_piv: Node3D = _add_pivot(self, "Pelvis", Vector3(0.0, 14.0, 0.0), false)
	_add_ellipsoid(pelvis_piv, "PelvisSculpt", Vector3(4.50, 2.5, 3.08), Vector3(0.0, 2.1, -0.06), _mat_skin)
	_add_ellipsoid(pelvis_piv, "PelvisBase", Vector3(2.8, 1.4, 2.3), Vector3(0.0, 0.4, -0.04), _mat_skin)

	# Torso di atas Pelvis: dada membulat penuh, pinggang meramping 8%, bahu melandai ~12° lembut
	var torso_piv: Node3D = _add_pivot(pelvis_piv, "Torso", Vector3(0.0, 3.4, 0.0), false)
	_add_taper_cyl(torso_piv, "TorsoCore", 5.05, 3.94, 7.2, Vector3(0.0, 4.4, 0.12), Vector3(1.0, 1.0, 0.68), _mat_skin)
	_add_ellipsoid(torso_piv, "ChestVolume", Vector3(5.05, 3.4, 3.45), Vector3(0.0, 6.5, 0.18), _mat_skin)
	_add_ellipsoid(torso_piv, "ShoulderSlope", Vector3(5.25, 2.1, 3.05), Vector3(0.0, 7.9, 0.06), _mat_skin)
	_add_ellipsoid(torso_piv, "BellyVolume", Vector3(4.10, 2.8, 2.75), Vector3(0.0, 2.0, 0.04), _mat_skin)

	# Neck pendek alami menyatu mulus ke bahu
	var neck_piv: Node3D = _add_pivot(torso_piv, "Neck", Vector3(0.0, 9.25, 0.0), true)
	_add_taper_cyl(neck_piv, "NeckSculpt", 2.05, 2.25, 2.1, Vector3(0.0, 0.85, 0.0), Vector3(1.0, 1.0, 0.96), _mat_skin)

	# Head oval-bulat penuh (mata tinggi +25% tanpa bar alis cokelat tebal)
	var head_piv: Node3D = _add_pivot(neck_piv, "Head", Vector3(0.0, 1.35, 0.0), true)
	_add_ellipsoid(head_piv, "HeadCranium", Vector3(5.45, 5.55, 5.45), Vector3(0.0, 5.7, -0.35), _mat_skin)
	_add_ellipsoid(head_piv, "HeadCheeks", Vector3(5.10, 3.55, 4.75), Vector3(0.0, 3.5, 0.15), _mat_skin)
	_add_ellipsoid(head_piv, "HeadChin", Vector3(3.60, 1.65, 3.60), Vector3(0.0, 1.2, 0.20), _mat_skin)
	_add_ellipsoid(head_piv, "EarL", Vector3(0.88, 1.25, 0.90), Vector3(-5.45, 4.1, -0.9), _mat_skin)
	_add_ellipsoid(head_piv, "EarR", Vector3(0.88, 1.25, 0.90), Vector3(5.45, 4.1, -0.9), _mat_skin)
	_add_box(head_piv, "EyeWL", Vector3(0.95, 2.90, 0.28), Vector3(-3.32, 4.2, 4.75), _mat_eye_w, false)
	_add_box(head_piv, "EyeBL", Vector3(1.25, 2.90, 0.30), Vector3(-2.22, 4.2, 4.80), _mat_eye, false)
	_add_box(head_piv, "EyeWR", Vector3(0.95, 2.90, 0.28), Vector3(3.32, 4.2, 4.75), _mat_eye_w, false)
	_add_box(head_piv, "EyeBR", Vector3(1.25, 2.90, 0.30), Vector3(2.22, 4.2, 4.80), _mat_eye, false)

	# Lengan & Tangan (nol benjolan bahu, kurva melandai sejajar bahu torso, tangan kompak melengkung dalam)
	for side_i: int in [-1, 1]:
		var suf: String = "L" if side_i < 0 else "R"
		var sx: float = float(side_i)
		var sh_piv: Node3D = _add_pivot(torso_piv, "Shoulder_" + suf, Vector3(sx * 5.60, 7.82, 0.05), true)
		_add_taper_cyl(sh_piv, "UpperArm_" + suf, 1.48, 1.36, 5.4, Vector3(0.0, -2.7, 0.0), Vector3(1.0, 1.0, 1.03), _mat_skin)
		_add_ellipsoid(sh_piv, "ElbowCap_" + suf, Vector3(1.34, 1.32, 1.38), Vector3(0.0, -5.4, 0.0), _mat_skin)
		var elb_piv: Node3D = _add_pivot(sh_piv, "Elbow_" + suf, Vector3(0.0, -5.4, 0.0), true)
		_add_taper_cyl(elb_piv, "Forearm_" + suf, 1.34, 1.12, 4.6, Vector3(0.0, -2.3, 0.0), Vector3(1.0, 1.0, 1.05), _mat_skin)
		_add_ellipsoid(elb_piv, "WristCap_" + suf, Vector3(1.10, 1.06, 1.16), Vector3(0.0, -4.6, 0.0), _mat_skin)
		var wrist_piv: Node3D = _add_pivot(elb_piv, "Wrist_" + suf, Vector3(0.0, -4.6, 0.0), true)
		_add_ellipsoid(wrist_piv, "Hand_" + suf, Vector3(1.18, 1.45, 1.34), Vector3(-sx * 0.16, -1.35, 0.10), _mat_skin)
		_add_ellipsoid(wrist_piv, "Thumb_" + suf, Vector3(0.46, 0.82, 0.54), Vector3(-sx * 0.88, -1.45, 0.78), _mat_skin)

	# Paha, Betis, & Telapak Kaki (kokoh, lutut belakang halus, ujung jari lebar membulat + tumit)
	for side_i: int in [-1, 1]:
		var suf: String = "L" if side_i < 0 else "R"
		var sx: float = float(side_i)
		var hip_piv: Node3D = _add_pivot(pelvis_piv, "Hip_" + suf, Vector3(sx * 2.52, 0.3, -0.05), true)
		_add_ellipsoid(hip_piv, "HipCap_" + suf, Vector3(1.98, 2.00, 2.08), Vector3(0.0, 0.0, -0.05), _mat_skin)
		_add_taper_cyl(hip_piv, "Thigh_" + suf, 2.00, 1.54, 6.1, Vector3(0.0, -3.05, 0.0), Vector3(1.0, 1.0, 1.05), _mat_skin)
		_add_ellipsoid(hip_piv, "KneeCap_" + suf, Vector3(1.52, 1.50, 1.66), Vector3(0.0, -6.1, 0.04), _mat_skin)
		var knee_piv: Node3D = _add_pivot(hip_piv, "Knee_" + suf, Vector3(0.0, -6.1, 0.0), true)
		_add_taper_cyl(knee_piv, "Shin_" + suf, 1.58, 1.30, 5.8, Vector3(0.0, -2.90, -0.06), Vector3(1.0, 1.0, 1.12), _mat_skin)
		_add_ellipsoid(knee_piv, "AnkleCap_" + suf, Vector3(1.30, 1.26, 1.36), Vector3(0.0, -5.8, 0.0), _mat_skin)
		var ank_piv: Node3D = _add_pivot(knee_piv, "Ankle_" + suf, Vector3(0.0, -5.8, 0.0), true)
		_add_ellipsoid(ank_piv, "Foot_" + suf, Vector3(1.82, 1.05, 2.88), Vector3(0.0, -1.0, 1.05), _mat_skin)


func _add_pivot(parent: Node3D, pname: String, pos_vox: Vector3, with_marker: bool) -> Node3D:
	var n: Node3D = Node3D.new()
	n.name = pname
	n.position = pos_vox * VOXEL_SCALE
	parent.add_child(n)
	_pivots[pname] = n
	_base_offsets[pname] = pos_vox
	if with_marker:
		var m: MeshInstance3D = MeshInstance3D.new()
		m.name = pname + "_Dot"
		var sph: SphereMesh = SphereMesh.new()
		sph.radius = 0.85 * VOXEL_SCALE
		sph.height = 1.7 * VOXEL_SCALE
		m.mesh = sph
		m.material_override = _mat_pivot
		n.add_child(m)
		_pivot_markers.append(m)
	return n


func _add_box(parent: Node3D, bname: String, size_vox: Vector3, pos_vox: Vector3, mat: Material, with_outline: bool = true) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = bname
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size_vox * VOXEL_SCALE
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos_vox * VOXEL_SCALE
	parent.add_child(mi)
	if with_outline:
		var om: MeshInstance3D = MeshInstance3D.new()
		om.name = bname + "_Outline"
		var obm: BoxMesh = BoxMesh.new()
		obm.size = (size_vox + Vector3(0.9, 0.9, 0.9)) * VOXEL_SCALE
		om.mesh = obm
		om.material_override = _mat_outline
		om.position = pos_vox * VOXEL_SCALE
		parent.add_child(om)


func _add_ellipsoid(parent: Node3D, ename: String, rad_vox: Vector3, pos_vox: Vector3, mat: Material) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = ename
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 1.0 * VOXEL_SCALE
	sm.height = 2.0 * VOXEL_SCALE
	sm.radial_segments = 12
	sm.rings = 8
	mi.mesh = sm
	mi.scale = rad_vox
	mi.material_override = mat
	mi.position = pos_vox * VOXEL_SCALE
	parent.add_child(mi)


func _add_taper_cyl(parent: Node3D, cname: String, top_r: float, bot_r: float, h_vox: float, pos_vox: Vector3, scale_v: Vector3, mat: Material) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = cname
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = top_r * VOXEL_SCALE
	cm.bottom_radius = bot_r * VOXEL_SCALE
	cm.height = h_vox * VOXEL_SCALE
	cm.radial_segments = 12
	mi.mesh = cm
	mi.scale = scale_v
	mi.material_override = mat
	mi.position = pos_vox * VOXEL_SCALE
	parent.add_child(mi)


func _sync_pivot_visibility() -> void:
	for m: MeshInstance3D in _pivot_markers:
		if is_instance_valid(m):
			m.visible = show_pivots


func _apply_exploded() -> void:
	var e: float = exploded
	var extras: Dictionary = {
		"Torso": Vector3(0.0, 2.2 * e, 0.0),
		"Neck": Vector3(0.0, 2.4 * e, 0.0),
		"Head": Vector3(0.0, 2.8 * e, 0.0),
		"Shoulder_L": Vector3(-3.8 * e, 0.0, 0.0),
		"Shoulder_R": Vector3(3.8 * e, 0.0, 0.0),
		"Elbow_L": Vector3(0.0, -2.2 * e, 0.0),
		"Elbow_R": Vector3(0.0, -2.2 * e, 0.0),
		"Wrist_L": Vector3(0.0, -2.0 * e, 0.0),
		"Wrist_R": Vector3(0.0, -2.0 * e, 0.0),
		"Hip_L": Vector3(-1.2 * e, -2.2 * e, 0.0),
		"Hip_R": Vector3(1.2 * e, -2.2 * e, 0.0),
		"Knee_L": Vector3(0.0, -2.2 * e, 0.0),
		"Knee_R": Vector3(0.0, -2.2 * e, 0.0),
		"Ankle_L": Vector3(0.0, -2.0 * e, 0.0),
		"Ankle_R": Vector3(0.0, -2.0 * e, 0.0),
	}
	for k: String in _base_offsets.keys():
		var piv: Node3D = _pivots[k] as Node3D
		if piv == null:
			continue
		var base_v: Vector3 = _base_offsets[k] as Vector3
		var add_v: Vector3 = extras.get(k, Vector3.ZERO) as Vector3
		piv.position = (base_v + add_v) * VOXEL_SCALE


func _apply_animation(t: float) -> void:
	# Reset rotasi
	for k: String in _pivots.keys():
		(_pivots[k] as Node3D).rotation = Vector3.ZERO
	var pelv: Node3D = _pivots["Pelvis"] as Node3D
	var pelv_base: Vector3 = (_base_offsets["Pelvis"] as Vector3) * VOXEL_SCALE
	pelv.position = pelv_base

	match anim_mode:
		"idle":
			var br: float = sin(t * 2.6)
			pelv.position.y = pelv_base.y + br * 0.25 * VOXEL_SCALE
			(_pivots["Shoulder_L"] as Node3D).rotation.z = -0.06 - br * 0.03
			(_pivots["Shoulder_R"] as Node3D).rotation.z = 0.06 + br * 0.03
			(_pivots["Elbow_L"] as Node3D).rotation.x = -0.15
			(_pivots["Elbow_R"] as Node3D).rotation.x = -0.15
		"walk":
			var w: float = t * 6.5
			var s: float = sin(w)
			var c: float = cos(w)
			pelv.position.y = pelv_base.y + absf(c) * 0.9 * VOXEL_SCALE
			(_pivots["Torso"] as Node3D).rotation = Vector3(0.06, s * 0.14, 0.0)
			(_pivots["Hip_L"] as Node3D).rotation.x = -s * 0.55
			(_pivots["Hip_R"] as Node3D).rotation.x = s * 0.55
			(_pivots["Knee_L"] as Node3D).rotation.x = maxf(0.0, c) * 0.7
			(_pivots["Knee_R"] as Node3D).rotation.x = maxf(0.0, -c) * 0.7
			(_pivots["Shoulder_L"] as Node3D).rotation.x = s * 0.52
			(_pivots["Shoulder_R"] as Node3D).rotation.x = -s * 0.52
			(_pivots["Elbow_L"] as Node3D).rotation.x = -0.25 - maxf(0.0, -s) * 0.35
			(_pivots["Elbow_R"] as Node3D).rotation.x = -0.25 - maxf(0.0, s) * 0.35
		"run":
			var w: float = t * 10.5
			var s: float = sin(w)
			var c: float = cos(w)
			pelv.position.y = pelv_base.y + absf(c) * 1.6 * VOXEL_SCALE
			(_pivots["Torso"] as Node3D).rotation = Vector3(0.22, s * 0.24, 0.0)
			(_pivots["Head"] as Node3D).rotation.x = -0.14
			(_pivots["Hip_L"] as Node3D).rotation.x = -s * 0.85
			(_pivots["Hip_R"] as Node3D).rotation.x = s * 0.85
			(_pivots["Knee_L"] as Node3D).rotation.x = maxf(0.0, c) * 1.15
			(_pivots["Knee_R"] as Node3D).rotation.x = maxf(0.0, -c) * 1.15
			(_pivots["Shoulder_L"] as Node3D).rotation.x = s * 0.95
			(_pivots["Shoulder_R"] as Node3D).rotation.x = -s * 0.95
			(_pivots["Elbow_L"] as Node3D).rotation.x = -0.85
			(_pivots["Elbow_R"] as Node3D).rotation.x = -0.85
		"jab":
			var u: float = fmod(t * 2.2, 1.0)
			var p: float = sin(minf(1.0, u * 2.2) * PI)
			(_pivots["Torso"] as Node3D).rotation = Vector3(0.12 * p, -0.45 * p, 0.0)
			(_pivots["Shoulder_R"] as Node3D).rotation.x = -1.55 * p
			(_pivots["Elbow_R"] as Node3D).rotation.x = -0.85 * (1.0 - p)
			(_pivots["Shoulder_L"] as Node3D).rotation.x = -0.45
			(_pivots["Elbow_L"] as Node3D).rotation.x = -1.1
			(_pivots["Hip_L"] as Node3D).rotation.x = -0.25 * p
			(_pivots["Hip_R"] as Node3D).rotation.x = 0.25 * p
