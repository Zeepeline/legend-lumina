extends CharacterBody2D

const CELL_SIZE: float = 32.0
## Kolom arah timur pada skin 8 arah (cut_tpose.py): gambar timur sudah dicerminkan, rig tetap membaliknya.
const EAST_COL: Dictionary = {"north_west": 5, "west": 6, "south_west": 7}
const EAST_NAME: Dictionary = {"north_west": "north_east", "west": "east", "south_west": "south_east"}
const DIR_COL: Dictionary = {
	"south": 0,
	"south_west": 1,
	"west": 2,
	"north_west": 3,
	"north": 4,
}
const DIR_PIVOTS: Dictionary = {
	"south": {"ax_b": -7.0, "ax_f": 6.0, "lx_b": -4.0, "lx_f": 3.0},
	"south_west": {"ax_b": -6.0, "ax_f": 6.0, "lx_b": -3.0, "lx_f": 4.0},
	"west": {"ax_b": 1.0, "ax_f": -1.0, "lx_b": 1.0, "lx_f": -1.0},
	"north_west": {"ax_b": -5.0, "ax_f": 6.0, "lx_b": -3.0, "lx_f": 4.0},
	"north": {"ax_b": -6.0, "ax_f": 6.0, "lx_b": -4.0, "lx_f": 4.0},
}

const BASE_TORSO_TEX: Texture2D = preload("res://assets/char_parts_fill.png")
const ARMOR_TORSO_MAP: Dictionary = {
	"tunic_red": "res://assets/char_parts_armor_tunic_red.png",
	"cloth_tunic": "res://assets/char_parts_armor_tunic_red.png",
	"leather_vest": "res://assets/char_parts_armor_leather.png",
	"iron_chainmail": "res://assets/char_parts_armor_chain.png",
	"stone_armor": "res://assets/char_parts_armor_stone.png",
}

@export var armor_id: String = ""
## tools/rig/cut_character.py + bake_rig_parts.py --char (parts_fill.png, limbs_rot.png, rig.json).
@export var skin: String = ""
## false = tidak membaca masukan pemain (NPC); animasi diputar lewat play_pose()/face().
@export var controlled: bool = true
## Senjata di tangan: "" = tangan kosong (combo tinju), "sword" = pedang (combo tebas).
## Gambar: godot/assets/rig/weapons/<senjata>_rot.png (tools/rig/draw_weapons.py).
@export var weapon: String = ""
## Sudut senjata saat tidak menyerang (relatif lengan bawah, PI = melanjutkan lengan): pedang diturunkan ke depan.
const WEAPON_REST: Dictionary = {"south": PI - 0.4, "south_west": PI + 0.4, "west": PI + 0.5,
	"north_west": PI - 0.4, "north": PI - 0.3}
@export var speed: float = 120.0
## Lari: tahan tombol "roll" (Shift/K/X, tombol B di controller). Ketuk tetap untuk berguling nanti saat dipasang di game.
@export var run_multiplier: float = 1.6
@export var charge_vfx_type: int = 1
## Jumlah pukulan combo: jab → straight → uppercut.
const COMBO_STEPS: int = 3
## Setelah pukulan selesai, pemain masih punya waktu sebentar untuk lanjut ke pukulan berikutnya.
const COMBO_GRACE: float = 0.25
## Tekan serang setelah detik ke-N pukulan berjalan → disimpan dan dilanjutkan begitu pukulan selesai.
const COMBO_BUFFER_FROM: float = 0.10
## Dorongan maju kecil di tiap pukulan (px/dtk) agar tetap mengejar musuh.
const PUNCH_LUNGE: Array[float] = [30.0, 45.0, 60.0]

@onready var rig: Node2D = $PixelViewport/Rig
@onready var anim: AnimationPlayer = $AnimationPlayer

@onready var torso: Sprite2D = $PixelViewport/Rig/Torso
@onready var head: Sprite2D = $PixelViewport/Rig/Torso/Head
@onready var arm_front: RigLimb = $PixelViewport/Rig/Torso/ArmFront
@onready var arm_back: RigLimb = $PixelViewport/Rig/Torso/ArmBack
@onready var leg_front: RigLimb = $PixelViewport/Rig/Torso/LegFront
@onready var leg_back: RigLimb = $PixelViewport/Rig/Torso/LegBack

## Putaran badan sesaat (dianimasikan): badan & kepala memakai kolom arah tetangga (−1 = lebih ke kamera,
## +1 = lebih membelakangi) sementara lengan/kaki tetap — memberi kesan bahu memutar saat memukul.
@export var body_turn: int = 0:
	set(v):
		body_turn = v
		if is_node_ready():
			_apply_body_columns()

var _pivots: Dictionary = DIR_PIVOTS
var _current_dir_name: String = ""
## Skin 8 arah: kolom gambar sendiri untuk arah timur (tidak memakai cermin arah barat).
var _n_dirs: int = 5
var _part_cell: float = CELL_SIZE
var _east: bool = false
var _col: int = 0
## Skin lain: animasi memasang posisi x lengan/kaki dengan angka bahu/pinggul MC → ditambah selisih pivot skin.
var _skin_dx: Dictionary = {}
var _fist_toward: Sprite2D = null
var _anim_xtracks: Dictionary = {}
var _is_attacking: bool = false
var _combo_step: int = 0
var _combo_queued: bool = false
var _combo_grace_left: float = 0.0
var _facing: Vector2 = Vector2.DOWN
var _puff_frames: Array[Texture2D] = []
var _puff_vert_frames: Array[Texture2D] = []
var _punch_fx_frames: Array[Texture2D] = []
var _punch_fx_vert_frames: Array[Texture2D] = []
var _ground_wind_frames: Array[Texture2D] = []
var _charge_ring: Sprite2D = null
var _charge_aura: SlashVfx.ChargeAuraNode = null
var _spin_t: float = -1.0
var _spin_base_facing: Vector2 = Vector2.DOWN
var _puff_timer: float = 0.0
var _puff_step_alt: bool = false
var _was_lunging: bool = false
var _weapon_node: RigWeapon = null
var _trail: RigTrail = null
var _shake_amp: float = 0.0
var _shake_time: float = 0.0
var _shake_rng: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var _display: Sprite2D = get_node_or_null(^"DisplaySprite") as Sprite2D
@onready var _cam: Camera2D = get_node_or_null(^"Camera2D") as Camera2D


func _ready() -> void:
	_shake_rng.randomize()
	if skin != "":
		_apply_skin(skin)
	_set_part_direction("south")
	anim.animation_finished.connect(_on_animation_finished)
	if skin != "":
		anim.mixer_applied.connect(apply_skin_offsets)
	_build_puff_frames()
	_build_punch_fx_frames()
	_build_ground_wind_frames()
	_trail = RigTrail.new()
	rig.add_child(_trail)
	if skin == "" and armor_id != "":
		set_armor(armor_id)
	if weapon != "":
		_equip(weapon)
	if anim.has_animation("idle"):
		anim.play("idle")


func _process(delta: float) -> void:
	# senjata di depan kaki (tebasan ke arah kamera), kecuali lengannya sedang di balik badan
	if _weapon_node != null:
		_weapon_node.z_index = 0 if arm_front.show_behind_parent else 1
	if _shake_time > 0.0:
		_shake_time = maxf(0.0, _shake_time - delta)
		var off: Vector2 = Vector2(
			_shake_rng.randf_range(-_shake_amp, _shake_amp),
			_shake_rng.randf_range(-_shake_amp, _shake_amp)
		)
		if _cam != null:
			_cam.offset = off
		elif _display != null:
			_display.offset = off
		if _shake_time <= 0.0:
			_shake_amp = 0.0
			if _cam != null:
				_cam.offset = Vector2.ZERO
			elif _display != null:
				_display.offset = Vector2.ZERO


func shake_camera(intensity: float, duration: float) -> void:
	_shake_amp = maxf(_shake_amp, intensity)
	_shake_time = maxf(_shake_time, duration)


func flash_white(target: CanvasItem, duration: float = 0.06) -> void:
	if target == null or not is_instance_valid(target) or get_tree() == null:
		return
	var orig: Color = target.modulate
	target.modulate = Color(4.0, 4.0, 4.0, orig.a)
	await get_tree().create_timer(duration, true, false, true).timeout
	if is_instance_valid(target):
		target.modulate = orig


func trigger_hit_feedback(target: CanvasItem = null, heavy: bool = false) -> void:
	HitStop.apply(get_tree(), 0.07 if heavy else 0.045)
	shake_camera(2.2 if heavy else 1.2, 0.08)
	flash_white(target)


## Fase "tebas" / "tinju" (gerakan cepat): jejak digambar di sini.
func is_slash_active(anim_name: String, t: float) -> bool:
	if anim_name == "charge_spin":
		return t >= 0.03 and t <= 0.27
	if anim_name.begins_with("thrust"):
		return t >= 0.10 and t <= 0.23
	if anim_name.begins_with("slash"):
		if anim_name.begins_with("slash3"):
			return t >= 0.20 and t <= 0.31
		return t >= 0.10 and t <= 0.21
	if anim_name.begins_with("punch"):
		if anim_name.begins_with("punch3"):
			return t >= 0.09 and t <= 0.22
		return t >= 0.06 and t <= 0.17
	return false


## Pasangan [bahu, lengan_bawah] yang melakukan tinjuan pada animasi punch*.
func get_punch_arm_nodes(anim_name: String) -> Array[Node2D]:
	var use_back: bool = anim_name.contains("diag") or (anim_name.begins_with("punch2") and anim_name != "punch2_diag_up")
	var sh: RigLimb = arm_back if use_back else arm_front
	return [sh, sh.get_node(^"Forearm") as Node2D]


func set_armor(new_armor_id: String) -> void:
	armor_id = new_armor_id
	if skin != "" or not is_node_ready() or torso == null:
		return
	var tex_path: String = String(ARMOR_TORSO_MAP.get(armor_id, ""))
	if not tex_path.is_empty() and ResourceLoader.exists(tex_path):
		var atex: Texture2D = ResourceLoader.load(tex_path) as Texture2D
		if atex != null:
			torso.texture = atex
			return
	torso.texture = BASE_TORSO_TEX


func set_weapon(weapon_name: String) -> void:
	if weapon == weapon_name:
		return
	if _weapon_node != null and is_instance_valid(_weapon_node):
		_weapon_node.visible = false
		_weapon_node.texture = null
		_weapon_node.material = null
	_weapon_node = null
	if _trail != null and is_instance_valid(_trail):
		_trail.clear()
	else:
		_trail = RigTrail.new()
		if is_node_ready():
			rig.add_child(_trail)
	weapon = weapon_name
	if weapon != "" and is_node_ready():
		_equip(weapon)


func _equip(weapon_name: String) -> void:
	var tex_path: String = "res://assets/rig/weapons/%s_rot.png" % weapon_name
	if not ResourceLoader.exists(tex_path):
		tex_path = "res://assets/rig/weapons/battle_axe_rot.png" if weapon_name == "wood_axe" else "res://assets/rig/weapons/sword_rot.png"
	var tex: Texture2D = ResourceLoader.load(tex_path) as Texture2D
	if tex == null:
		push_warning("senjata rig '%s' tidak ada" % weapon_name)
		return
	_weapon_node = arm_front.get_node_or_null(^"Forearm/Weapon") as RigWeapon
	if _weapon_node == null:
		_weapon_node = RigWeapon.new()
		_weapon_node.name = "Weapon"
		(arm_front.get_node(^"Forearm") as Node).add_child(_weapon_node)
	_weapon_node.texture = tex
	_weapon_node.tip_length = float(RigWeapon.TIP_LENGTHS.get(weapon_name, 13.0))
	_weapon_node.show_behind_parent = true   # gagang tertutup kepalan
	_weapon_node.visible = _is_attacking
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = RigLimb.OUTLINE_SHADER
	_weapon_node.material = mat
	if _trail != null and is_instance_valid(_trail):
		_trail.configure_weapon(weapon_name)
	_reset_limb_scale_and_y()


func _weapon_type_for(wname: String) -> String:
	if wname == "battle_axe" or wname == "wood_axe":
		return "axe"
	if wname == "iron_spear":
		return "spear"
	if wname.is_empty():
		return "unarmed"
	return "sword"


func _apply_skin(skin_name: String) -> void:
	var base: String = "res://assets/rig/%s/" % skin_name
	var parts: Texture2D = ResourceLoader.load(base + "parts_fill.png") as Texture2D
	var limbs: Texture2D = ResourceLoader.load(base + "limbs_rot.png") as Texture2D
	var f: FileAccess = FileAccess.open(base + "rig.json", FileAccess.READ)
	if parts == null or limbs == null or f == null:
		push_warning("skin rig '%s' tidak lengkap" % skin_name)
		return
	var data: Dictionary = JSON.parse_string(f.get_as_text()) as Dictionary
	var joints: Array = []
	for row: Variant in data["joints"] as Array:
		var vs: Array = []
		for j: Variant in row as Array:
			vs.append(Vector2(float((j as Array)[0]), float((j as Array)[1])))
		joints.append(vs)
	_pivots = data["pivots"] as Dictionary
	_n_dirs = int(data.get("n_dirs", 5))
	_part_cell = float(data.get("part_cell", CELL_SIZE))
	torso.offset.y = float(data.get("torso_offset_y", 0.0))
	if data.has("view"):   # karakter besar: viewport lebih besar & rig diangkat (kaki lebih panjang)
		var v: Array = data["view"] as Array
		var vp: SubViewport = get_node(^"PixelViewport") as SubViewport
		vp.size = Vector2i(int(v[0]), int(v[1]))
		rig.position = Vector2(float(v[0]) / 2.0, float(v[2]) - float(data.get("lift", 0.0)))
		var disp: Sprite2D = get_node(^"DisplaySprite") as Sprite2D
		disp.offset.y = float(v[1]) / 2.0 - float(v[2])
	if bool(data.get("legs_behind", false)):   # kain/rok di badan menutupi kedua kaki
		leg_front.show_behind_parent = true
	torso.texture = parts
	var ft: Texture2D = null
	if ResourceLoader.exists(base + "fist_toward.png"):
		ft = ResourceLoader.load(base + "fist_toward.png") as Texture2D
	if ft != null:   # kepalan mengarah ke kamera (dari tampak samping pose T) untuk pukulan tampak depan
		_fist_toward = torso.get_node_or_null(^"FistToward") as Sprite2D
		if _fist_toward == null:
			_fist_toward = Sprite2D.new()
			_fist_toward.name = "FistToward"
			torso.add_child(_fist_toward)
		_fist_toward.texture = ft
		_fist_toward.region_enabled = true
		_fist_toward.region_rect = Rect2(2.0 * 32.0, 0.0, 32.0, 32.0)
		_fist_toward.visible = false
		_fist_toward.z_index = 1
	head.texture = parts
	head.offset.y = float(data["head_offset_y"])
	for limb: RigLimb in [arm_front, arm_back, leg_front, leg_back]:
		limb.n_dirs = _n_dirs
		for c: Node in limb.get_children():
			if c is RigLimb:
				(c as RigLimb).n_dirs = _n_dirs
		limb.apply_skin(limbs, joints)


## Setelah animasi dipasang (sinyal mixer_applied): jalur "Torso/<Lengan|Kaki>:position:x" ditulis dengan
## letak bahu/pinggul MC → geser sesuai letak milik skin ini (arah saat ini). Juga dipanggil probe.
func apply_skin_offsets(anim_name: String = "") -> void:
	if _skin_dx.is_empty():
		return
	var a: String = anim_name if anim_name != "" else String(anim.current_animation)
	if a == "" or not anim.has_animation(a):
		return
	if not _anim_xtracks.has(a):
		var found: Array[String] = []
		var res: Animation = anim.get_animation(a)
		for i: int in res.get_track_count():
			var tp: String = String(res.track_get_path(i))
			for nm: String in ["ArmFront", "ArmBack", "LegFront", "LegBack"]:
				if tp == "PixelViewport/Rig/Torso/%s:position:x" % nm or tp == "Torso/%s:position:x" % nm:
					found.append(nm)
		_anim_xtracks[a] = found
	for nm: String in _anim_xtracks[a] as Array[String]:
		var limb: Node2D = torso.get_node(NodePath(nm)) as Node2D
		limb.position.x += float(_skin_dx[nm])


## NPC: hadapkan ke arah dir & putar animasi dasar ("idle", "walk", "run", "hurt", "pickup", ...).
func face(dir: Vector2) -> void:
	_update_direction(dir)


func play_pose(base: String) -> void:
	if _weapon_node != null:
		_weapon_node.visible = false
	var a: String = base
	if base == "walk":
		a = get_walk_anim_for_dir(_current_dir_name)
	elif base == "run":
		a = get_run_anim_for_dir(_current_dir_name)
	else:
		a = get_base_anim_for_dir(base, _current_dir_name)
	if anim.has_animation(a) and (anim.current_animation != a or not anim.is_playing()):
		_reset_limb_scale_and_y()
		anim.speed_scale = 1.0
		anim.play(a)
		anim.seek(0.0, true)


## Dipanggil oleh Player eksternal untuk memutar animasi tebasan kombo (step 0..2) sesuai durasi serang.
func play_attack_step(step: int, speed_mult: float = 1.5) -> void:
	if _weapon_node != null:
		_weapon_node.visible = true
	var an: String = get_punch_anim_for_dir(_current_dir_name, clampi(step, 0, COMBO_STEPS - 1))
	if anim.has_animation(an):
		_reset_limb_scale_and_y()
		if _trail != null:
			_trail.clear()
		anim.speed_scale = speed_mult
		anim.play(an)
		anim.seek(0.0, true)
		if _weapon_node == null and an.begins_with("punch"):
			_spawn_punch_fx(an.begins_with("punch3"))
		elif an.begins_with("thrust"):
			_spawn_thrust_fx()
		elif weapon == "battle_axe" and step >= 2:
			_spawn_ground_wind()


func hold_weapon_windup() -> void:
	if _weapon_node != null:
		_weapon_node.visible = true
	var an: String = get_punch_anim_for_dir(_current_dir_name, 0)
	if anim.has_animation(an):
		_reset_limb_scale_and_y()
		if _trail != null:
			_trail.clear()
		anim.play(an)
		anim.seek(0.08, true)
		anim.speed_scale = 0.0


func _fx_parent() -> Node:
	var p: Node = get_parent()
	if p != null and p.is_in_group(&"player") and p.get_parent() != null:
		return p.get_parent()
	return p


func _spawn_thrust_fx() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var host: Node = _fx_parent()
	if host == null:
		return
	var dir_n: Vector2 = _facing.normalized()
	var z_ord: int = -1 if _facing.y < -0.3 else 3
	var spawn_pos: Vector2 = global_position + Vector2(0.0, -13.0) + dir_n * 5.0
	SlashVfx.spawn_thrust(host, spawn_pos, dir_n, z_ord)


## Dipanggil oleh Player eksternal tiap physics frame untuk memperbarui smear pedang, putaran charge, & kepulan debu per langkah.
func sync_external(delta: float, is_attacking: bool, is_running: bool, is_lunging: bool) -> void:
	if _spin_t >= 0.0:
		_spin_t += delta
		if _spin_t >= 0.34:
			_spin_t = -1.0
			face(_spin_base_facing)
		elif _spin_t >= 0.03:
			var frac: float = clampf((_spin_t - 0.03) / 0.23, 0.0, 1.0)
			face(_spin_base_facing.rotated(TAU * frac))
	if _trail != null:
		var an: String = String(anim.current_animation)
		var act: bool = is_attacking and is_slash_active(an, anim.current_animation_position)
		_trail.z_index = -1 if arm_front.show_behind_parent else 5
		_trail.push(_weapon_node if _weapon_node != null else null, act, delta)
	_tick_run_puff(delta, is_running, is_lunging)


## Putar animasi tebasan putar 360° + spiral angin 3D Saint11 (lapis belakang & depan) + gelombang angin tanah.
func play_charge_spin() -> void:
	update_charge_hold(0.0)
	_spin_base_facing = _facing
	_spin_t = 0.0
	if _trail != null:
		_trail.clear()
	if anim.has_animation(&"charge_spin"):
		_reset_limb_scale_and_y()
		anim.speed_scale = 1.0
		anim.play(&"charge_spin")
		anim.seek(0.0, true)
	_spawn_ground_wind()
	SlashVfx.spawn_charge_spin(_fx_parent(), global_position + Vector2(0.0, -4.0), _display, _weapon_type_for(weapon), StringName(weapon))


## Tampilkan aura tahan sesuai tipe yang dipilih di rig.
func update_charge_hold(hold_ratio: float) -> void:
	if hold_ratio <= 0.01:
		if _charge_ring != null and is_instance_valid(_charge_ring):
			_charge_ring.visible = false
		if _charge_aura != null and is_instance_valid(_charge_aura):
			_charge_aura.clear_aura()
		return
	if _charge_aura == null or not is_instance_valid(_charge_aura):
		_charge_aura = SlashVfx.create_charge_aura(charge_vfx_type)
		add_child(_charge_aura)
		_charge_aura.attach_to_actor(self, _display, Vector2.ZERO)
	_charge_aura.set_charge_type(charge_vfx_type)
	_charge_aura.set_weapon_style(weapon)
	_charge_aura.hold_ratio = hold_ratio
	if charge_vfx_type == 2:
		if is_instance_valid(_charge_ring):
			_charge_ring.hide()
		return
	if _ground_wind_frames.is_empty():
		return
	if _charge_ring == null or not is_instance_valid(_charge_ring):
		_charge_ring = Sprite2D.new()
		_charge_ring.texture = _ground_wind_frames[0]
		_charge_ring.z_index = -1
		_charge_ring.position = Vector2(0.0, -2.0)
		add_child(_charge_ring)
	_charge_ring.visible = true
	_charge_ring.texture = _ground_wind_frames[1 if hold_ratio >= 0.65 else 0]
	var max_sc: float = 1.52 if weapon == "battle_axe" else (1.25 if weapon == "iron_spear" else 1.38)
	var sc: float = lerpf(0.65, max_sc, hold_ratio)
	_charge_ring.scale = Vector2(sc, sc)
	var ring_tint: Color = Color.WHITE
	if weapon == "battle_axe":
		ring_tint = Color(1.0, 0.91, 0.68, 1.0)
	elif weapon == "crystal_sword":
		ring_tint = Color(0.76, 0.96, 1.0, 1.0)
	elif weapon == "iron_spear":
		ring_tint = Color(0.88, 0.96, 1.0, 1.0)
	_charge_ring.modulate = Color(ring_tint.r, ring_tint.g, ring_tint.b, lerpf(0.45, 0.94, hold_ratio))


func _tick_run_puff(delta: float, is_running: bool, is_lunging: bool) -> void:
	if is_lunging and not _was_lunging:
		_spawn_foot_puff()
	_was_lunging = is_lunging
	if is_running:
		if _puff_timer <= 0.0:
			_spawn_foot_puff()
			_puff_timer = 0.20
		else:
			_puff_timer -= delta
	else:
		_puff_timer = 0.0


## Bangun 4 frame kepulan debu lari (18×12) bergaya referensi pemilik: garis tanah datar + jambul melengkung ke belakang + rongga dalam + serpihan angin.
func _build_puff_frames() -> void:
	if not _puff_frames.is_empty():
		return
	var patterns: Array[Array] = [
		[
			"..................",
			"..................",
			"..................",
			"..................",
			"..................",
			"..................",
			"..................",
			".......##.........",
			"......####........",
			".....######.......",
			"......########....",
			"..........########",
		],
		[
			"..........#.......",
			".........##.......",
			"...#..............",
			"...##....###......",
			"...###..####......",
			"..#####.###.......",
			"..#######.........",
			".####..####.......",
			".###....#####.....",
			"..####.######.....",
			"...###########....",
			".......###########",
		],
		[
			".........#........",
			".................. ",
			"..#...............",
			"..##......#.......",
			"..........#.......",
			".#..##............",
			".##..#............",
			".......###........",
			"........###.......",
			"..##..............",
			"....###...........",
			"........###...###.",
		],
		[
			"..................",
			"..................",
			".#................",
			".................. ",
			".................. ",
			".................. ",
			".#................",
			".......#..........",
			"........#.........",
			".................. ",
			"....#.............",
			"............##....",
		],
	]
	var col_w: Color = Color(0.96, 0.96, 0.93, 1.0)
	for pat: Array in patterns:
		var img: Image = Image.create(18, 12, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		for y: int in pat.size():
			var row: String = String(pat[y]).strip_edges()
			for x: int in mini(18, row.length()):
				if row[x] == "#":
					img.set_pixel(x, y, col_w)
		_puff_frames.append(ImageTexture.create_from_image(img))

	# Pola vertikal (14×14) untuk lari atas/bawah: tanpa rotasi, mekar ke atas (saat lari ke bawah) atau flip_v (saat lari ke atas).
	var v_patterns: Array[Array] = [
		[
			"..............",
			"..............",
			"..............",
			"..............",
			"..............",
			"..............",
			"..............",
			".....####.....",
			"....######....",
			"....######....",
			".....####.....",
			"......##......",
			"......##......",
			"......##......",
		],
		[
			"....#.........",
			"....##...#....",
			"........##....",
			"..###..###....",
			".#########....",
			".####..####...",
			".###....###...",
			"..###..####...",
			"...#######....",
			"....#####.....",
			".....###......",
			"......##......",
			"......##......",
			"......#.......",
		],
		[
			"...#..........",
			".........#....",
			".#............",
			".##....##.....",
			".......##.....",
			".#..#.........",
			".##........#..",
			"......##..##..",
			"......##......",
			"...##.........",
			".....##.......",
			"..............",
			"......#.......",
			"..............",
		],
		[
			"..............",
			"..#......#....",
			"..............",
			"..............",
			".#............",
			"..........#...",
			"..............",
			".....#........",
			".......#......",
			"..............",
			"....#.........",
			"..............",
			"..............",
			"..............",
		],
	]
	for vpat: Array in v_patterns:
		var vimg: Image = Image.create(14, 14, false, Image.FORMAT_RGBA8)
		vimg.fill(Color(0, 0, 0, 0))
		for y: int in vpat.size():
			var row: String = String(vpat[y])
			for x: int in mini(14, row.length()):
				if row[x] == "#":
					vimg.set_pixel(x, y, col_w)
		_puff_vert_frames.append(ImageTexture.create_from_image(vimg))


## Munculkan 1 kepulan debu lari di belakang kaki (tertinggal di tanah, arah menyesuaikan _facing tanpa rotasi).
func _spawn_foot_puff() -> void:
	if _puff_frames.is_empty() or get_parent() == null:
		return
	var is_vert: bool = absf(_facing.x) < 0.35
	var frames: Array[Texture2D] = _puff_vert_frames if is_vert else _puff_frames
	if frames.is_empty():
		return
	var s: Sprite2D = Sprite2D.new()
	s.texture = frames[0]
	s.top_level = true
	_puff_step_alt = not _puff_step_alt
	if is_vert:
		s.flip_v = _facing.y < 0.0
		s.flip_h = _puff_step_alt
	else:
		s.flip_h = _facing.x < -0.1
	s.z_index = -1
	get_parent().add_child(s)
	var spawn_pos: Vector2
	if is_vert:
		var side_x: float = -3.0 if _puff_step_alt else 3.0
		spawn_pos = global_position + Vector2(side_x, -6.0 if _facing.y > 0.0 else 2.0)
	else:
		spawn_pos = global_position - _facing * 7.0 + Vector2(0.0, -4.0)
	s.global_position = spawn_pos
	var drift: Vector2 = -_facing * 4.0 + (Vector2.ZERO if is_vert else Vector2(0.0, -1.0))
	var tw: Tween = s.create_tween()
	tw.tween_property(s, "global_position", spawn_pos + drift, 0.24)
	tw.parallel().tween_callback(func() -> void:
		if is_instance_valid(s): s.texture = frames[1]
	).set_delay(0.045)
	tw.parallel().tween_callback(func() -> void:
		if is_instance_valid(s): s.texture = frames[2]
	).set_delay(0.115)
	tw.parallel().tween_callback(func() -> void:
		if is_instance_valid(s): s.texture = frames[3]
	).set_delay(0.18)
	tw.tween_callback(s.queue_free)


func _physics_process(delta: float) -> void:
	if not controlled:
		return
	var dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if _combo_grace_left > 0.0:
		_combo_grace_left -= delta
		if _combo_grace_left <= 0.0:
			_combo_step = 0

	if Input.is_action_just_pressed("attack"):
		if _is_attacking:
			if anim.current_animation_position >= COMBO_BUFFER_FROM and _combo_step < COMBO_STEPS - 1:
				_combo_queued = true
		else:
			if dir != Vector2.ZERO:
				_update_direction(dir)
			if _combo_grace_left <= 0.0:
				_combo_step = 0
			_start_punch()
			return

	if _trail != null:
		var an_self: String = String(anim.current_animation)
		var act_self: bool = _is_attacking and is_slash_active(an_self, anim.current_animation_position)
		_trail.z_index = -1 if arm_front.show_behind_parent else 5
		_trail.push(_weapon_node if _weapon_node != null else null, act_self, delta)
	if _is_attacking:
		_tick_run_puff(delta, false, _lunge_weight() > 0.5)
		velocity = dir * (speed * 0.25) + _facing * PUNCH_LUNGE[_combo_step] * _lunge_weight()
		move_and_slide()
		return

	var sprint_act: StringName = &"sprint" if InputMap.has_action(&"sprint") else &"roll"
	var running: bool = dir != Vector2.ZERO and Input.is_action_pressed(sprint_act)
	velocity = dir * speed * (run_multiplier if running else 1.0)
	move_and_slide()
	_tick_run_puff(delta, running, false)

	if dir != Vector2.ZERO:
		_update_direction(dir)
		var target_anim: String = get_run_anim_for_dir(_current_dir_name) if running else get_walk_anim_for_dir(_current_dir_name)
		if anim.current_animation != target_anim and anim.has_animation(target_anim):
			_reset_limb_scale_and_y()
			anim.play(target_anim)
	else:
		if anim.current_animation != "idle" and anim.has_animation("idle"):
			_reset_limb_scale_and_y()
			anim.play("idle")


func get_walk_anim_for_dir(dir_name: String) -> String:
	if dir_name in ["south", "north"]:
		return "walk_front"
	if dir_name in ["south_west", "north_west"]:
		return "walk_diag"
	return "walk"


func get_run_anim_for_dir(dir_name: String) -> String:
	if dir_name == "north":
		return "run_back"
	if dir_name == "north_west":
		return "run_diag_up"
	return get_walk_anim_for_dir(dir_name).replace("walk", "run")


## step 0 = jab, 1 = straight (tangan satunya), 2 = uppercut (penutup).
## Dengan pedang: step 0 = tebas ke bawah, 1 = tebasan menyapu/naik, 2 = tebasan berat.
func get_punch_anim_for_dir(dir_name: String, step: int = 0) -> String:
	var prefix: String = ""
	if weapon == "":
		prefix = "punch" if step <= 0 else "punch%d" % (step + 1)
	elif weapon == "iron_spear":
		if step == 0:
			prefix = "thrust"
		elif step == 1:
			prefix = "thrust2"
		else:
			prefix = "slash2"
	else:
		prefix = "slash" if step <= 0 else "slash%d" % (step + 1)
	if skin != "" and weapon == "" and ResourceLoader.exists("res://assets/rig/%s/fist_toward.png" % skin):   # cut_tpose.py
		var ap: AnimationPlayer = get_node(^"AnimationPlayer") as AnimationPlayer
		if dir_name == "south" and ap.has_animation(prefix + "_front_fist"):
			return prefix + "_front_fist"
		if dir_name == "north" and ap.has_animation(prefix + "_back_hide"):
			return prefix + "_back_hide"
	match dir_name:
		"south":
			return prefix + "_front"
		"north":
			return prefix + "_back"
		"south_west":
			return prefix + "_diag_down"
		"north_west":
			return prefix + "_diag_up"
		_:
			return prefix + "_side"


## Dorongan maju hanya di sekitar saat kena (sepertiga awal pukulan), bukan saat menarik tangan.
func _lunge_weight() -> float:
	var t: float = anim.current_animation_position
	if String(anim.current_animation).begins_with("slash"):
		return 1.0 if is_slash_active(String(anim.current_animation), t) else 0.0
	return 1.0 if t >= 0.05 and t <= 0.18 else 0.0


func _start_punch() -> void:
	_is_attacking = true
	_combo_queued = false
	_combo_grace_left = 0.0
	_reset_limb_scale_and_y()
	var punch_anim: String = get_punch_anim_for_dir(_current_dir_name, _combo_step)
	if anim.has_animation(punch_anim):
		anim.play(punch_anim)
		if _weapon_node == null and punch_anim.begins_with("punch"):
			_spawn_punch_fx(punch_anim.begins_with("punch3"))
	else:
		_is_attacking = false


## Bangun 4 frame VFX tinjuan pixel-art putih solid (#FFFFFF): smear lengan + ledakan bintang radial (horizontal 30×18 & vertikal 18×24).
func _build_punch_fx_frames() -> void:
	if not _punch_fx_frames.is_empty():
		return
	var col_w: Color = Color(1.0, 1.0, 1.0, 1.0)
	var h_pats: Array[Array] = [
		[
			"..............................",
			"..............................",
			"..............................",
			"........##....................",
			"..............................",
			"..............................",
			".........#############........",
			"......###################.....",
			"....######################....",
			".....####################.....",
			".........############.........",
			"..............................",
			"..............................",
			"..........###.................",
			"..............................",
			"..............................",
			"..............................",
			"..............................",
		],
		[
			"....................#.........",
			"....................##........",
			".......##............##.......",
			"........#............###..#...",
			".....................####.##..",
			"....###...............######..",
			"........#################.###.",
			"....######################.###",
			"..########################.###",
			"....#####################.###.",
			".......#################.###..",
			".....................######...",
			"......##.............#####....",
			"....................###..#....",
			"....................##........",
			"...................#..........",
			"..............................",
			"..............................",
		],
		[
			"...................#..........",
			"..............................",
			".....#...............#........",
			"......................##...#..",
			".......................###....",
			"..##..........###.......###...",
			"........###.............#.###.",
			"......................#...####",
			"..............####.........###",
			"......................#...###.",
			".......................###....",
			".....###..............##......",
			".....................#........",
			"..................#...........",
			"..............................",
			"..............................",
			"..............................",
			"..............................",
		],
		[
			"..............................",
			"..............................",
			"..............................",
			"........................#.....",
			"..............................",
			".#............................",
			"...........................#..",
			"..............................",
			"...........................##.",
			"..............................",
			"........................#.....",
			"..............................",
			"....#.........................",
			"..............................",
			"..............................",
			"..............................",
			"..............................",
			"..............................",
		],
	]
	for pat: Array in h_pats:
		var img: Image = Image.create(30, 18, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		for y: int in pat.size():
			var row: String = String(pat[y])
			for x: int in mini(30, row.length()):
				if row[x] == "#":
					img.set_pixel(x, y, col_w)
		_punch_fx_frames.append(ImageTexture.create_from_image(img))

	var v_pats: Array[Array] = [
		[
			"..................",
			"..................",
			".......####.......",
			"......######......",
			".....########.....",
			".....########.....",
			".....########.....",
			"......######......",
			"......######......",
			"......######......",
			".......####.......",
			".......####.......",
			"........##........",
			"........##........",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
		],
		[
			".......####.......",
			"......######......",
			"......######......",
			".....########.....",
			".....########.....",
			".....########.....",
			"......######......",
			"......######......",
			"..#....####....#..",
			"..##...####...##..",
			"...###.####.###...",
			"....##########....",
			".....########.....",
			"....###.##.###....",
			"...##...##...##...",
			"..#.....##.....#..",
			"........##........",
			"........#.........",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
		],
		[
			"........##........",
			".................. ",
			"......#....#......",
			".................. ",
			"......##..##......",
			".................. ",
			".......####.......",
			".#..............#.",
			"..#............#..",
			"...#..........#...",
			"......#....#......",
			".................. ",
			"....#...##...#....",
			"...#....##....#...",
			"........#.........",
			".................. ",
			"........#.........",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
		],
		[
			".................. ",
			".................. ",
			".................. ",
			"......#........... ",
			"............#.....",
			".................. ",
			".................. ",
			".................. ",
			".#................",
			"...............#..",
			".................. ",
			".................. ",
			"....#........#....",
			".................. ",
			"........#.........",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
			".................. ",
		],
	]
	for vpat: Array in v_pats:
		var vimg: Image = Image.create(18, 24, false, Image.FORMAT_RGBA8)
		vimg.fill(Color(0, 0, 0, 0))
		for y: int in vpat.size():
			var row: String = String(vpat[y]).strip_edges()
			for x: int in mini(18, row.length()):
				if row[x] == "#":
					vimg.set_pixel(x, y, col_w)
		_punch_fx_vert_frames.append(ImageTexture.create_from_image(vimg))


## Munculkan 1 rangkaian VFX tinjuan pixel-art 4 frame menutupi lengan & meledak di depan kepalan.
func _spawn_punch_fx(is_uppercut: bool) -> void:
	if _punch_fx_frames.is_empty() or get_parent() == null:
		return
	var is_vert: bool = absf(_facing.x) < 0.35
	var frames: Array[Texture2D] = _punch_fx_vert_frames if is_vert else _punch_fx_frames
	if frames.is_empty():
		return
	var s: Sprite2D = Sprite2D.new()
	s.texture = frames[0]
	s.top_level = true
	if is_vert:
		s.flip_v = _facing.y < 0.0
	else:
		s.flip_h = _facing.x < -0.1
	s.z_index = -1 if _facing.y < -0.3 else 2
	get_parent().add_child(s)
	if is_vert:
		s.global_position = global_position + Vector2(0.0, -13.0 if _facing.y > 0.0 else -25.0)
	else:
		var base_y: float = -21.0 if not is_uppercut else -23.0
		s.global_position = global_position + Vector2(_facing.x * 9.0, base_y + _facing.y * 5.0)
	var tw: Tween = s.create_tween()
	tw.tween_interval(0.055)
	tw.tween_callback(func() -> void:
		if is_instance_valid(s): s.texture = frames[0]
	)
	tw.tween_interval(0.04)
	tw.tween_callback(func() -> void:
		if is_instance_valid(s): s.texture = frames[1]
	)
	tw.tween_interval(0.055)
	tw.tween_callback(func() -> void:
		if is_instance_valid(s): s.texture = frames[2]
	)
	tw.tween_interval(0.05)
	tw.tween_callback(func() -> void:
		if is_instance_valid(s): s.texture = frames[3]
	)
	tw.tween_interval(0.045)
	tw.tween_callback(s.queue_free)


## Bangun 4 frame gelombang angin tanah 28×12 putih solid (#FFFFFF) untuk Charge Attack.
func _build_ground_wind_frames() -> void:
	if not _ground_wind_frames.is_empty():
		return
	var col_w: Color = Color(1.0, 1.0, 1.0, 1.0)
	var pats: Array[Array] = [
		[
			"............................",
			"............................",
			"............................",
			".........##########.........",
			"......###..........###......",
			".....##..............##.....",
			".....##..............##.....",
			"......###..........###......",
			".........##########.........",
			"............................",
			"............................",
			"............................",
		],
		[
			"............................",
			"......###..........###......",
			"....##................##....",
			"...#....................#...",
			"..#......##########......#..",
			".#.....##..........##.....#.",
			".#.....##..........##.....#.",
			"..#......##########......#..",
			"...#....................#...",
			"....###..............###....",
			".......##############.......",
			"............................",
		],
		[
			".....##..............##.....",
			"...##..................##...",
			".##......................##.",
			"#..........................#",
			"#..........................#",
			".#........................#.",
			"..#......................#..",
			"...###................###...",
			"......#####......#####......",
			"..........########..........",
			"............................",
			"............................",
		],
		[
			"..#......................#..",
			"............................",
			"#..........................#",
			"............................",
			"............................",
			"............................",
			".#........................#.",
			"............................",
			"....##................##....",
			"........##........##........",
			"............................",
			"............................",
		],
	]
	for pat: Array in pats:
		var img: Image = Image.create(28, 12, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		for y: int in pat.size():
			var row: String = String(pat[y])
			for x: int in mini(28, row.length()):
				if row[x] == "#":
					img.set_pixel(x, y, col_w)
		_ground_wind_frames.append(ImageTexture.create_from_image(img))


## Munculkan gelombang angin tanah meluas di kaki saat melepas Charge Attack 360°.
func _spawn_ground_wind() -> void:
	if _ground_wind_frames.is_empty() or get_parent() == null:
		return
	var s: Sprite2D = Sprite2D.new()
	s.texture = _ground_wind_frames[0]
	s.top_level = true
	s.z_index = -1
	get_parent().add_child(s)
	s.global_position = global_position + Vector2(0.0, -2.0)
	s.scale = Vector2(0.85, 0.85)
	var tw: Tween = s.create_tween()
	tw.tween_property(s, "scale", Vector2(1.45, 1.35), 0.26)
	tw.parallel().tween_callback(func() -> void:
		if is_instance_valid(s): s.texture = _ground_wind_frames[1]
	).set_delay(0.04)
	tw.parallel().tween_callback(func() -> void:
		if is_instance_valid(s): s.texture = _ground_wind_frames[2]
	).set_delay(0.11)
	tw.parallel().tween_callback(func() -> void:
		if is_instance_valid(s): s.texture = _ground_wind_frames[3]
	).set_delay(0.18)
	tw.tween_callback(s.queue_free)


func _on_animation_finished(anim_name: StringName) -> void:
	var an_s: String = String(anim_name)
	if not (an_s.begins_with("punch") or an_s.begins_with("slash") or an_s.begins_with("thrust")):
		return
	_is_attacking = false
	if _weapon_node != null:
		_weapon_node.visible = false
	_reset_limb_scale_and_y()
	if _combo_step >= COMBO_STEPS - 1:
		_combo_step = 0
		_combo_queued = false
		return
	_combo_step += 1
	if _combo_queued:
		_start_punch()
	else:
		_combo_grace_left = COMBO_GRACE


func _reset_limb_scale_and_y() -> void:
	torso.rotation = 0.0
	arm_front.visible = true
	arm_back.visible = true
	for fa: Node in [arm_front.get_node_or_null(^"Forearm"), arm_back.get_node_or_null(^"Forearm")]:
		if fa != null:
			(fa as CanvasItem).visible = true
	if _fist_toward != null:
		_fist_toward.visible = false
	# rotasi kaki/lengan juga dinolkan: animasi pukul tidak mengunci kaki, jadi tanpa ini kaki tetap miring dari pose jalan
	torso.position.x = 0.0
	leg_front.pose_angle = 0.0
	leg_back.pose_angle = 0.0
	arm_front.pose_angle = 0.0
	arm_back.pose_angle = 0.0
	for low: RigLimb in [arm_front.get_node(^"Forearm") as RigLimb, arm_back.get_node(^"Forearm") as RigLimb,
			leg_front.get_node(^"Shin") as RigLimb, leg_back.get_node(^"Shin") as RigLimb]:
		low.pose_angle = 0.0
	var pv_name: String = EAST_NAME.get(_current_dir_name, _current_dir_name) as String if _east else _current_dir_name
	var pv: Dictionary = _pivots.get(pv_name, _pivots.get(_current_dir_name, _pivots["south"])) as Dictionary
	leg_front.position = Vector2(pv["lx_f"] as float, 6.0)
	leg_back.position = Vector2(pv["lx_b"] as float, 6.0)
	arm_front.position = Vector2(pv["ax_f"] as float, -5.0)
	arm_back.position = Vector2(pv["ax_b"] as float, -5.0)
	arm_front.show_behind_parent = false
	arm_back.show_behind_parent = true
	head.z_index = 0
	head.rotation = 0.0
	head.position = Vector2(0.0, -9.0)
	if _weapon_node != null:
		_weapon_node.pose_angle = WEAPON_REST.get(_current_dir_name, PI) as float
	torso.position.y = -17.0
	for shin: RigLimb in [leg_front.get_node(^"Shin") as RigLimb, leg_back.get_node(^"Shin") as RigLimb]:
		shin.show_behind_parent = false
	body_turn = 0


func _apply_body_columns() -> void:
	var col: int = clampi((DIR_COL.get(_current_dir_name, 0) as int) + body_turn, 0, DIR_COL.size() - 1)
	if _east and body_turn == 0:
		col = _col
	var c: float = _part_cell
	var x: float = float(col) * c
	head.region_rect = Rect2(x, 0.0 * c, c, c)
	torso.region_rect = Rect2(x, 1.0 * c, c, c)


## Animasi dasar lain: "idle", "hurt", "die", "roll", "pickup" → varian samping/serong atau depan/belakang.
func get_base_anim_for_dir(base: String, dir_name: String) -> String:
	if base == "idle" or base == "talk":
		return base
	if base == "roll" and dir_name == "north":
		return "roll_back"
	var ap: AnimationPlayer = get_node(^"AnimationPlayer") as AnimationPlayer
	# serong atas: varian yang menyembunyikan tangan kanan di balik badan (kalau ada)
	if dir_name == "north_west" and ap.has_animation(base + "_up"):
		return base + "_up"
	if dir_name == "north" and ap.has_animation(base + "_back"):
		return base + "_back"
	# Depan/belakang pakai varian _front bila ada; kalau belum dibuat (mis. work_sell), pakai varian
	# samping — jangan sampai play_pose diam-diam tidak memutar apa pun dan NPC tampak membeku.
	if dir_name in ["south", "north"] and ap.has_animation(base + "_front"):
		return base + "_front"
	return base


func _update_direction(dir: Vector2) -> void:
	# Flip horizontal otomatis untuk arah kanan (SE, E, NE)
	if dir.x > 0.1:
		rig.scale.x = -1.0
	elif dir.x < -0.1:
		rig.scale.x = 1.0
	var east: bool = rig.scale.x < 0.0 and _n_dirs >= 8
	if east != _east:
		_east = east
		_current_dir_name = ""   # paksa ganti kolom

	var abs_x: float = absf(dir.x)
	_facing = dir.normalized()

	# Penukaran region kolom 5 arah utama (S, SW, W, NW, N)
	if dir.y > 0.5 and abs_x < 0.3:
		_set_part_direction("south")
	elif dir.y > 0.3 and abs_x >= 0.3:
		_set_part_direction("south_west")
	elif absf(dir.y) <= 0.3:
		_set_part_direction("west")
	elif dir.y < -0.3 and abs_x >= 0.3:
		_set_part_direction("north_west")
	else:
		_set_part_direction("north")


func _set_part_direction(dir_name: String) -> void:
	if dir_name == _current_dir_name:
		return
	_current_dir_name = dir_name

	var col: int = DIR_COL.get(dir_name, 0) as int
	var pv_name: String = dir_name
	if _east and EAST_COL.has(dir_name):
		col = EAST_COL[dir_name] as int
		pv_name = EAST_NAME[dir_name] as String
	_col = col
	_apply_body_columns()
	if skin != "":
		var mc: Dictionary = DIR_PIVOTS.get(dir_name, DIR_PIVOTS["south"]) as Dictionary
		var sk: Dictionary = _pivots.get(pv_name, _pivots.get(dir_name, _pivots["south"])) as Dictionary
		_skin_dx = {"ArmFront": float(sk["ax_f"]) - float(mc["ax_f"]), "ArmBack": float(sk["ax_b"]) - float(mc["ax_b"]),
			"LegFront": float(sk["lx_f"]) - float(mc["lx_f"]), "LegBack": float(sk["lx_b"]) - float(mc["lx_b"])}
	for limb: RigLimb in [arm_front, arm_back, leg_front, leg_back]:
		limb.set_dir_col(col)

	var pv: Dictionary = _pivots.get(pv_name, _pivots.get(dir_name, _pivots["south"])) as Dictionary
	arm_front.position = Vector2(pv["ax_f"] as float, -5.0)
	arm_back.position = Vector2(pv["ax_b"] as float, -5.0)
	leg_front.position = Vector2(pv["lx_f"] as float, 6.0)
	leg_back.position = Vector2(pv["lx_b"] as float, 6.0)
