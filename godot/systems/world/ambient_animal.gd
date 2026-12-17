class_name AmbientAnimal
extends CharacterBody2D
## Satwa liar & satwa jinak di seluruh wilayah Benua Lumina.
## Memakai AnimalRig 8-arah penuh dengan animasi spesifik spesies (jalan skeletal rusa,
## merumput, lompatan kelinci, lari tupai, lenggok bebek, dan kepakan/kedipan burung hantu).
## Jika pemain mendekat dengan tenang (tidak berlari cepat / berguling / menyerang), satwa
## dapat dielus [E] untuk reaksi senang, partikel hati piksel, dan sedikit pemulihan tenaga!

const INITIAL_DIRS: Array[String] = ["S", "SW", "SE", "W", "E"]
const PET_REWARD_COOLDOWN: float = 25.0
const TIME_ROLLOVER_SECONDS: float = 3600.0
const ANIMAL_COLLISION_MASK: int = 129 # world(1) | water(128)

@export_enum("rabbit", "squirrel", "duck", "owl", "deer") var species: String = "rabbit"

@onready var sprite: AnimatedSprite2D = get_node_or_null("Sprite") as AnimatedSprite2D
@onready var legacy_shadow: Polygon2D = get_node_or_null("Shadow") as Polygon2D
@onready var col_shape: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D

var rig: AnimalRig = null

var _home: Vector2 = Vector2.ZERO
var _region_id: StringName = &""
var _move_dir: Vector2 = Vector2.ZERO
var _fleeing: bool = false
var _timer: float = 1.0
var _idle_clock: float = 0.0
var _pet_pause: float = 0.0
var _pet_reward_cd: float = 0.0
var _announced_swamp_calm: bool = false
var _pet_interactable: Interactable = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _enter_tree() -> void:
	if _pet_interactable != null and is_instance_valid(_pet_interactable):
		if not _pet_interactable.interacted.is_connected(_on_petted):
			_pet_interactable.interacted.connect(_on_petted)


func _ready() -> void:
	_rng.randomize()
	add_to_group(&"animals")
	collision_mask |= ANIMAL_COLLISION_MASK
	_home = global_position
	_region_id = WorldLayout.region_at(_home)
	_setup_rig()
	_setup_pet_interactable()


func _exit_tree() -> void:
	if _pet_interactable != null and is_instance_valid(_pet_interactable):
		if _pet_interactable.interacted.is_connected(_on_petted):
			_pet_interactable.interacted.disconnect(_on_petted)


func _is_story_tense(gs: GameStateStore) -> bool:
	if gs == null:
		return false
	if _region_id != &"village" and _region_id != &"forest":
		return false
	return gs.story_stage in [6, 7]


func _is_swamp_restored(gs: GameStateStore) -> bool:
	if gs == null or _region_id != &"swamp":
		return false
	return bool(gs.flags.get("boss_witch", false)) or bool(gs.flags.get("boss_morgath", false))


func _is_resting_hour(gs: GameStateStore) -> bool:
	var raw_hour: float = gs.world_hour if (gs != null and is_finite(gs.world_hour)) else 10.0
	var hour: float = fposmod(raw_hour, 24.0)
	if species == "owl":
		return hour >= 8.0 and hour <= 16.5
	return hour >= 21.0 or hour < 5.0


static func _is_rainy() -> bool:
	return WeatherOverlay.ref != null and WeatherOverlay.ref.rain_intensity > 0.35


func _build_pet_message(gs: GameStateStore, was_grazing: bool) -> String:
	if _is_story_tense(gs):
		match species:
			"deer":
				return "Rusa mendengus pelan dan menoleh waspada ke arah selatan, lalu menenangkan diri di dekatmu."
			"rabbit":
				return "Telinga kelinci tegak waspada mencium hawa malam, tapi ia sedikit tenang setelah kamu elus."
			"squirrel":
				return "Tupai kecil sempat gemetar gelisah, lalu diam sebentar di dekat tanganmu."
			"duck":
				return "Bebek merapatkan sayapnya pelan, tampak ikut merasakan hawa gelisah menjelang malam."
			"owl":
				return "Burung hantu memutar kepalanya pelan ke arah batas hutan selatan sambil berkedip tenang."
	if _is_swamp_restored(gs) and not _announced_swamp_calm:
		_announced_swamp_calm = true
		return "Satwa rawa tampak jauh lebih tenang sejak kabut pekat mulai surut."
	if species == "duck" and _is_rainy():
		return "Bebek mengibaskan bulu basahnya dengan senang di bawah rintik hujan."
	if species == "owl" and _is_resting_hour(gs):
		return "Burung hantu menyipitkan mata mengantuk di terang siang, tapi tetap diam saat kamu elus."
	if species == "deer" and was_grazing:
		return "Rusa mengangkat kepala dari rumput dan mengendus tanganmu dengan tenang."
	return tr("msg_pet_%s" % species)


func _setup_rig() -> void:
	if sprite != null:
		sprite.visible = false
	if legacy_shadow != null:
		legacy_shadow.visible = false

	rig = AnimalRig.new()
	rig.name = "AnimalRig"
	rig.species = species
	add_child(rig)
	rig.face_code(INITIAL_DIRS[_rng.randi_range(0, INITIAL_DIRS.size() - 1)])
	rig.play("idle")

	if col_shape != null and col_shape.shape is CircleShape2D:
		var circle: CircleShape2D = (col_shape.shape as CircleShape2D).duplicate() as CircleShape2D
		if species == "deer":
			circle.radius = 7.5
			col_shape.position = Vector2(0.0, -4.0)
		else:
			circle.radius = 5.0
			col_shape.position = Vector2(0.0, -3.0)
		col_shape.shape = circle


func _setup_pet_interactable() -> void:
	_pet_interactable = Interactable.new()
	_pet_interactable.name = "PetInteractable"
	_pet_interactable.prompt_key = "prompt_pet"
	_pet_interactable.collision_layer = 64
	_pet_interactable.collision_mask = 0
	var cs: CollisionShape2D = CollisionShape2D.new()
	cs.name = "CollisionShape2D"
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 22.0 if species == "deer" else 19.0
	cs.shape = sh
	cs.position = Vector2(0.0, -4.0)
	_pet_interactable.add_child(cs)
	if not _pet_interactable.interacted.is_connected(_on_petted):
		_pet_interactable.interacted.connect(_on_petted)
	add_child(_pet_interactable)


func _is_player_startling(player: Node2D) -> bool:
	if player is CharacterBody2D:
		var cb: CharacterBody2D = player as CharacterBody2D
		if cb.velocity.length() > 112.0:
			return true
	var sm: Node = player.get_node_or_null("StateMachine")
	if sm != null and sm.has_method("is_in"):
		if bool(sm.call("is_in", &"Attack")) or bool(sm.call("is_in", &"Charge")) or bool(sm.call("is_in", &"Roll")):
			return true
	return false


func pet_animal(by: Node) -> void:
	_on_petted(by)


func _on_petted(by: Node) -> void:
	if (DialogueBox.ref != null and DialogueBox.ref.is_open()) or (get_tree() != null and get_tree().paused):
		return
	if rig == null:
		return
	var was_grazing: bool = rig.get_anim_name() == "graze"
	_fleeing = false
	_move_dir = Vector2.ZERO
	_pet_pause = 1.65
	_timer = 2.0
	if by is Node2D:
		var toward: Vector2 = (by as Node2D).global_position - global_position
		if toward.length_squared() > 0.01:
			rig.face(toward)
	rig.play("idle")
	rig.play_pet_happy()
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"pet_happy")

	var gs: GameStateStore = GameStateStore.ref
	if gs != null and _pet_reward_cd <= 0.0:
		_pet_reward_cd = PET_REWARD_COOLDOWN
		var prev_sta: float = gs.stamina
		gs.stamina = minf(gs.max_stamina, gs.stamina + 14.0)
		var gained_sta: bool = gs.stamina > prev_sta + 0.01
		var healed: bool = gs.hp < gs.total_max_hp()
		if healed:
			gs.heal_player(2)
		if EventsBus.ref != null:
			EventsBus.ref.player_stats_changed.emit()
		if (healed or gained_sta) and by is Node2D and get_parent() != null and DisplayServer.get_name() != "headless":
			var pop: String = "+2 HP" if healed else "+14 STA"
			var col: Color = Color(0.98, 0.56, 0.68) if healed else Color(0.76, 0.96, 0.66)
			DamageNumber.spawn(get_parent(), (by as Node2D).global_position + Vector2(0.0, -24.0), pop, col)

	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(_build_pet_message(gs, was_grazing))


const CULL_DIST_SQ: float = 480.0 * 480.0
const CULL_CHECK_STEP: float = 0.40

var _cull_sleep: bool = false
var _cull_timer: float = 0.0


func _physics_process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if rig == null:
		return
	_idle_clock = fmod(_idle_clock + delta, TIME_ROLLOVER_SECONDS)
	if not is_finite(_timer):
		_timer = 1.0
	elif _timer > TIME_ROLLOVER_SECONDS:
		_timer = fmod(_timer, TIME_ROLLOVER_SECONDS)
	if _pet_reward_cd > 0.0:
		_pet_reward_cd = maxf(0.0, _pet_reward_cd - delta)
	if _cull_sleep:
		_cull_timer -= delta
		if _cull_timer > 0.0:
			return
		_cull_timer = CULL_CHECK_STEP
	var player: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	if player == null and is_inside_tree():
		player = get_tree().get_first_node_in_group(&"player") as Node2D
	var dist_sq: float = INF
	if player != null and is_instance_valid(player):
		dist_sq = global_position.distance_squared_to(player.global_position)
	if dist_sq > CULL_DIST_SQ and not _fleeing and _pet_pause <= 0.0:
		if not _cull_sleep:
			_cull_sleep = true
			_cull_timer = CULL_CHECK_STEP
			velocity = Vector2.ZERO
			rig.set_process(false)
		return
	if _cull_sleep:
		_cull_sleep = false
		rig.set_process(true)
	if _pet_pause > 0.0:
		_pet_pause -= delta
		velocity = Vector2.ZERO
		if rig.get_anim_name() == "walk":
			rig.play("idle")
		return

	var dist_to_player: float = sqrt(dist_sq) if dist_sq < INF else INF
	var gs: GameStateStore = GameStateStore.ref
	var tense: bool = _is_story_tense(gs)
	var raid_active: bool = tense and gs != null and gs.story_stage == 7
	var resting_hour: bool = _is_resting_hour(gs)
	var rainy: bool = _is_rainy()

	var scare_dist: float = 54.0 if species == "deer" else 42.0
	if tense:
		scare_dist *= 1.35
	var startled: bool = false
	if player != null and dist_to_player < scare_dist:
		startled = _is_player_startling(player) or (raid_active and dist_to_player < scare_dist * 0.85)
	if startled:
		var was_fleeing: bool = _fleeing
		_fleeing = true
		var away: Vector2 = global_position - player.global_position
		_move_dir = away.normalized() if away.length_squared() > 0.01 else Vector2.RIGHT
		_timer = 0.85
		if not was_fleeing:
			rig.emit_flee_dust()
	elif player != null and dist_to_player < 34.0 and not _fleeing:
		# Pemain mendekat dengan tenang: satwa berhenti sebentar dan menoleh penasaran agar mudah dielus!
		_move_dir = Vector2.ZERO
		var toward: Vector2 = player.global_position - global_position
		if toward.length_squared() > 0.01:
			rig.face(toward)
	else:
		_timer -= delta
		if _timer <= 0.0:
			_fleeing = false
			if _move_dir == Vector2.ZERO:
				var home_leash: float = 40.0 if resting_hour else 64.0
				var to_home: Vector2 = _home - global_position
				if to_home.length() > home_leash:
					_move_dir = to_home.normalized()
				elif resting_hour and _rng.randf() < 0.65:
					_move_dir = Vector2.ZERO
				else:
					_move_dir = Vector2.from_angle(_rng.randf_range(0.0, TAU))
				if _move_dir == Vector2.ZERO:
					_timer = _rng.randf_range(3.0, 5.5)
				else:
					_timer = _rng.randf_range(0.55, 1.15) if resting_hour else _rng.randf_range(0.8, 1.7)
			else:
				_move_dir = Vector2.ZERO
				if resting_hour:
					_timer = _rng.randf_range(3.4, 6.2)
				elif rainy and (species == "rabbit" or species == "squirrel"):
					_timer = _rng.randf_range(2.8, 5.2)
				elif rainy and species == "duck":
					_timer = _rng.randf_range(0.9, 2.0)
				else:
					_timer = _rng.randf_range(1.6, 3.4)
				if species == "deer" and not tense and not resting_hour and rig.has_anim("graze") and _rng.randf() < 0.48:
					rig.play("graze")
				else:
					rig.play("idle")

	if _move_dir != Vector2.ZERO:
		var spd: float = rig.get_flee_speed() if _fleeing else rig.get_walk_speed()
		velocity = _move_dir * spd
		move_and_slide()
		rig.face(_move_dir)
		rig.play("walk", 1.45 if _fleeing else 1.0)
	else:
		velocity = Vector2.ZERO
		if rig.get_anim_name() == "walk":
			rig.play("idle")
