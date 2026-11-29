extends CharacterBody2D

const CELL_SIZE: float = 32.0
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

## Karakter yang dipakai rig: "" = tokoh utama; selain itu folder godot/assets/rig/<skin>/ hasil
## tools/rig/cut_character.py + bake_rig_parts.py --char (parts_fill.png, limbs_rot.png, rig.json).
@export var skin: String = ""
## false = tidak membaca masukan pemain (NPC); animasi diputar lewat play_pose()/face().
@export var controlled: bool = true
## Senjata di tangan: "" = tangan kosong (combo tinju), "sword" = pedang (combo tebas).
## Gambar: godot/assets/rig/weapons/<senjata>_rot.png (tools/rig/draw_weapons.py).
@export var weapon: String = ""
## Sudut senjata saat tidak menyerang (relatif lengan bawah, PI = melanjutkan lengan): pedang diturunkan ke depan.
const WEAPON_REST: Dictionary = {"south": PI - 0.4, "south_west": PI + 0.4, "west": PI + 0.5,
	"north_west": PI + 0.4, "north": PI - 0.3}
@export var speed: float = 120.0
## Lari: tahan tombol "roll" (Shift/K/X, tombol B di controller). Ketuk tetap untuk berguling nanti saat dipasang di game.
@export var run_multiplier: float = 1.6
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
var _is_attacking: bool = false
var _combo_step: int = 0
var _combo_queued: bool = false
var _combo_grace_left: float = 0.0
var _facing: Vector2 = Vector2.DOWN
var _dust: CPUParticles2D = null
var _weapon_node: RigWeapon = null
var _trail: RigTrail = null


func _ready() -> void:
	if skin != "":
		_apply_skin(skin)
	_set_part_direction("south")
	anim.animation_finished.connect(_on_animation_finished)
	if anim.has_animation("idle"):
		anim.play("idle")
	_dust = _make_dust()
	add_child(_dust)
	if weapon != "":
		_equip(weapon)


func _process(_delta: float) -> void:
	# senjata di depan kaki (tebasan ke arah kamera), kecuali lengannya sedang di balik badan
	if _weapon_node != null:
		_weapon_node.z_index = 0 if arm_front.show_behind_parent else 1


## Fase "tebas" (bilah bergerak cepat) tiap animasi tebasan: jejak hanya digambar di sini.
func is_slash_active(anim_name: String, t: float) -> bool:
	if not anim_name.begins_with("slash"):
		return false
	if anim_name.begins_with("slash3"):
		return t >= 0.20 and t <= 0.33
	return t >= 0.10 and t <= 0.26


func _equip(weapon_name: String) -> void:
	var tex: Texture2D = ResourceLoader.load("res://assets/rig/weapons/%s_rot.png" % weapon_name) as Texture2D
	if tex == null:
		push_warning("senjata rig '%s' tidak ada" % weapon_name)
		return
	_weapon_node = RigWeapon.new()
	_weapon_node.name = "Weapon"
	_weapon_node.texture = tex
	_weapon_node.show_behind_parent = true   # gagang tertutup kepalan
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = RigLimb.OUTLINE_SHADER
	_weapon_node.material = mat
	(arm_front.get_node(^"Forearm") as Node).add_child(_weapon_node)
	_trail = RigTrail.new()
	rig.add_child(_trail)
	_reset_limb_scale_and_y()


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
	torso.texture = parts
	head.texture = parts
	head.offset.y = float(data["head_offset_y"])
	for limb: RigLimb in [arm_front, arm_back, leg_front, leg_back]:
		limb.apply_skin(limbs, joints)


## NPC: hadapkan ke arah dir & putar animasi dasar ("idle", "walk", "run", "hurt", "pickup", ...).
func face(dir: Vector2) -> void:
	_update_direction(dir)


func play_pose(base: String) -> void:
	var a: String = base
	if base == "walk":
		a = get_walk_anim_for_dir(_current_dir_name)
	elif base == "run":
		a = get_run_anim_for_dir(_current_dir_name)
	else:
		a = get_base_anim_for_dir(base, _current_dir_name)
	if anim.has_animation(a) and anim.current_animation != a:
		_reset_limb_scale_and_y()
		anim.play(a)


## Kepulan debu kecil di kaki saat lari (piksel 2×2, tanpa skala agar tetap tajam).
func _make_dust() -> CPUParticles2D:
	var img: Image = Image.create(2, 2, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 1))
	var p: CPUParticles2D = CPUParticles2D.new()
	p.texture = ImageTexture.create_from_image(img)
	p.emitting = false
	p.amount = 8
	p.lifetime = 0.35
	p.position = Vector2(0, -1)
	p.direction = Vector2(0, -1)
	p.spread = 70.0
	p.initial_velocity_min = 8.0
	p.initial_velocity_max = 16.0
	p.gravity = Vector2(0, 30)
	p.color = Color(0.78, 0.69, 0.55, 0.85)
	var fade: Gradient = Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = fade
	p.show_behind_parent = true
	return p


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
		_trail.push(_weapon_node, _is_attacking and is_slash_active(String(anim.current_animation), anim.current_animation_position), delta)
	if _is_attacking:
		_dust.emitting = false
		velocity = dir * (speed * 0.25) + _facing * PUNCH_LUNGE[_combo_step] * _lunge_weight()
		move_and_slide()
		return

	var running: bool = dir != Vector2.ZERO and Input.is_action_pressed("roll")
	velocity = dir * speed * (run_multiplier if running else 1.0)
	move_and_slide()
	_dust.emitting = running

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
	return get_walk_anim_for_dir(dir_name).replace("walk", "run")


## step 0 = jab, 1 = straight (tangan satunya), 2 = uppercut (penutup).
## Dengan pedang: step 0 = tebas ke bawah, 1 = tebasan menyapu/naik, 2 = tebasan berat.
func get_punch_anim_for_dir(dir_name: String, step: int = 0) -> String:
	var base: String = "slash" if weapon != "" else "punch"
	var prefix: String = base if step <= 0 else "%s%d" % [base, step + 1]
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
	else:
		_is_attacking = false


func _on_animation_finished(anim_name: StringName) -> void:
	if not (String(anim_name).begins_with("punch") or String(anim_name).begins_with("slash")):
		return
	_is_attacking = false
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
	# rotasi kaki/lengan juga dinolkan: animasi pukul tidak mengunci kaki, jadi tanpa ini kaki tetap miring dari pose jalan
	torso.position.x = 0.0
	leg_front.pose_angle = 0.0
	leg_back.pose_angle = 0.0
	arm_front.pose_angle = 0.0
	arm_back.pose_angle = 0.0
	for low: RigLimb in [arm_front.get_node(^"Forearm") as RigLimb, arm_back.get_node(^"Forearm") as RigLimb,
			leg_front.get_node(^"Shin") as RigLimb, leg_back.get_node(^"Shin") as RigLimb]:
		low.pose_angle = 0.0
	var pv: Dictionary = _pivots.get(_current_dir_name, _pivots["south"]) as Dictionary
	leg_front.position = Vector2(pv["lx_f"] as float, 6.0)
	leg_back.position = Vector2(pv["lx_b"] as float, 6.0)
	arm_front.position = Vector2(pv["ax_f"] as float, -5.0)
	arm_back.position = Vector2(pv["ax_b"] as float, -5.0)
	arm_front.show_behind_parent = false
	arm_back.show_behind_parent = true
	head.z_index = 0
	head.position = Vector2(0.0, -9.0)
	if _weapon_node != null:
		_weapon_node.pose_angle = WEAPON_REST.get(_current_dir_name, PI) as float
	torso.position.y = -17.0
	for shin: RigLimb in [leg_front.get_node(^"Shin") as RigLimb, leg_back.get_node(^"Shin") as RigLimb]:
		shin.show_behind_parent = false
	body_turn = 0


func _apply_body_columns() -> void:
	var col: int = clampi((DIR_COL.get(_current_dir_name, 0) as int) + body_turn, 0, DIR_COL.size() - 1)
	var x: float = float(col) * CELL_SIZE
	head.region_rect = Rect2(x, 0.0 * CELL_SIZE, CELL_SIZE, CELL_SIZE)
	torso.region_rect = Rect2(x, 1.0 * CELL_SIZE, CELL_SIZE, CELL_SIZE)


## Animasi dasar lain: "idle", "hurt", "die", "roll", "pickup" → varian samping/serong atau depan/belakang.
func get_base_anim_for_dir(base: String, dir_name: String) -> String:
	if base == "idle":
		return "idle"
	if base == "roll" and dir_name == "north":
		return "roll_back"
	# serong atas: varian yang menyembunyikan tangan kanan di balik badan (kalau ada)
	if dir_name == "north_west" and (get_node(^"AnimationPlayer") as AnimationPlayer).has_animation(base + "_up"):
		return base + "_up"
	return base + "_front" if dir_name in ["south", "north"] else base


func _update_direction(dir: Vector2) -> void:
	# Flip horizontal otomatis untuk arah kanan (SE, E, NE)
	if dir.x > 0.1:
		rig.scale.x = -1.0
	elif dir.x < -0.1:
		rig.scale.x = 1.0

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
	_apply_body_columns()
	for limb: RigLimb in [arm_front, arm_back, leg_front, leg_back]:
		limb.set_dir_col(col)

	var pv: Dictionary = _pivots.get(dir_name, _pivots["south"]) as Dictionary
	arm_front.position = Vector2(pv["ax_f"] as float, -5.0)
	arm_back.position = Vector2(pv["ax_b"] as float, -5.0)
	leg_front.position = Vector2(pv["lx_f"] as float, 6.0)
	leg_back.position = Vector2(pv["lx_b"] as float, 6.0)
