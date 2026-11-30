class_name NpcActor
extends CharacterBody2D

const RIG_SCENE: PackedScene = preload("res://systems/player/player_rig.tscn")

@export var npc_name_key: String = ""
@export var rig_skin: String = ""
@export var sprite_sheet: Texture2D
@export var dialogue: DialogueData
@export var facing_dir: String = "down"
@export var wander_radius: float = 0.0
@export var shop_id: StringName = &""
@export var shop_title_key: String = ""
@export var shop_item_ids: Array[StringName] = []
@export var teach_skill_id: StringName = &""
@export var teach_cost: int = 0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var interactable: Interactable = $Interactable
@onready var name_label: Label = $NameLabel

var _home_pos: Vector2 = Vector2.ZERO
var _wander_target: Vector2 = Vector2.ZERO
var _move_timer: float = 0.0
var _is_talking: bool = false
var _is_portrait: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _rig: Node2D = null
var _has_schedule: bool = false
var _map_origin: Vector2 = Vector2.ZERO
var _home_local: Vector2 = Vector2.ZERO
var _cur_slot: Dictionary = {}
var _patrol_idx: int = 0
var _patrol_wait: float = 0.0
var _work_timer: float = 0.0
var _work_active: bool = false
var _stuck_timer: float = 0.0
var _last_pos: Vector2 = Vector2.ZERO
var _steer_sign: float = 1.0
var _hour_offset: float = 0.0
var _walk_speed: float = 26.0
var _target_jitter: Vector2 = Vector2.ZERO
var _break_timer: float = 5.0
var _break_pause: float = 0.0
var _social_pause: float = 0.0
var _social_cooldown: float = 8.0
var _social_check_timer: float = 2.0
var _murmur_cooldown: float = 12.0
var _player_greet_cooldown: float = 0.0
var _ambient_label: Label = null
var _role_badge: Label = null
var _ambient_timer: float = 0.0
var _perception_timer: float = 0.25
var _guard_stance_timer: float = 0.0
var _danger_pos: Vector2 = Vector2.ZERO
var _has_danger: bool = false
var _is_raining: bool = false
var _was_raining: bool = false
var _astar_path: PackedVector2Array = PackedVector2Array()
var _astar_idx: int = 0
var _astar_target: Vector2 = Vector2(INF, INF)

const ASTAR_CELL: float = 24.0
const DANGER_RADIUS: float = 96.0
const NPC_PERSONAL_SPACE: float = 28.0
const PLAYER_PERSONAL_SPACE: float = 24.0
const CROWD_STEER_WEIGHT: float = 1.35

const PROFESSION_GREETINGS: Dictionary = {
	&"farmer": [
		"Tanah hari ini subur.",
		"Bibitnya mulai tumbuh.",
		"Panen sebentar lagi!",
		"Jangan lupa siram kebun.",
	],
	&"blacksmith": [
		"Bara api harus tetap menyala.",
		"Besi bagus butuh tempaan kuat.",
		"Pedangmu butuh diasah?",
		"Dentingan palu tak pernah bohong.",
	],
	&"merchant": [
		"Mari mampir, barang baru datang!",
		"Ramuan segar tersedia di warung.",
		"Rezeki hari ini lumayan ramai.",
		"Cari bekal untuk perjalanan?",
	],
	&"guard": [
		"Tetap waspada di sekitar gerbang.",
		"Situasi terpantau aman.",
		"Jangan lengah saat patroli.",
		"Lapor jika ada monster mendekat.",
	],
	&"elder": [
		"Jagalah kedamaian Lumina.",
		"Angin membawa kabar dari hutan.",
		"Anak muda harus tetap tekun.",
		"Semoga cahaya membimbingmu.",
	],
	&"scholar": [
		"Pengetahuan adalah cahaya sejati.",
		"Gulungan kuno menyimpan banyak petunjuk.",
		"Jangan berhenti berlatih dan belajar.",
		"Disiplin pikiran melahirkan jurus terkuat.",
	],
	&"innkeeper": [
		"Silakan beristirahat, kamarnya selalu hangat.",
		"Tidur nyenyak akan memulihkan tenagamu.",
		"Perjalanan jauh? Minumlah teh hangat dulu.",
		"Penginapan selalu terbuka untuk para petualang.",
	],
	&"courier": [
		"Surat dan paket harus sampai tepat waktu!",
		"Jalur antar kota hari ini cukup lancar.",
		"Kaki tak boleh lelah sebelum kiriman tiba.",
		"Ada kabar baru dari gerbang kota?",
	],
	&"villager": [
		"Halo!",
		"Cuaca cerah ya.",
		"Semangat!",
		"Apa kabar?",
		"Hati-hati di jalan.",
		"Lumayan ramai hari ini.",
	],
}

const TIME_GREETINGS: Dictionary = {
	&"morning": [
		"Selamat pagi! Udara masih segar.",
		"Matahari baru terbit, mari mulai hari!",
	],
	&"noon": [
		"Matahari tepat di atas kepala.",
		"Sudah siang, jangan lupa istirahat sebentar.",
	],
	&"afternoon": [
		"Senja mulai turun di Lumina.",
		"Sore yang tenang untuk membereskan pekerjaan.",
	],
	&"night": [
		"Malam semakin larut, berhati-hatilah.",
		"Gelap sudah turun, jangan jauh dari lentera.",
	],
}


func _ready() -> void:
	_rng.randomize()
	add_to_group(&"npcs")
	_hour_offset = _rng.randf_range(-0.4, 0.4)
	_walk_speed = _rng.randf_range(23.0, 30.0)
	_break_timer = _rng.randf_range(4.0, 8.0)
	_social_cooldown = _rng.randf_range(4.0, 14.0)
	_murmur_cooldown = _rng.randf_range(8.0, 20.0)
	_home_pos = global_position
	_home_local = position
	_map_origin = global_position - position
	_wander_target = _home_pos
	if _should_hide_for_story():
		visible = false
		interactable.monitoring = false
		interactable.monitorable = false
		set_physics_process(false)
		return
	if not npc_name_key.is_empty():
		var is_met: bool = GameStateStore.ref != null and bool(GameStateStore.ref.flags.get("met_" + npc_name_key, false))
		name_label.text = tr(npc_name_key) if is_met else "???"
	name_label.visible = false
	if shop_id != &"":
		interactable.prompt_key = "prompt_shop"
	if rig_skin.is_empty():
		if npc_name_key == "npc_farmer_name":
			rig_skin = "villager_male"
		elif npc_name_key == "npc_merchant_name":
			rig_skin = "bu_sari"
		elif npc_name_key == "npc_lina_name":
			rig_skin = "villager_female"
		elif npc_name_key == "npc_elder_name":
			rig_skin = "elder_bram"
	if rig_skin.is_empty() and sprite_sheet != null:
		var asset_id: String = sprite_sheet.resource_path.get_file().get_basename().trim_prefix("npc_")
		asset_id = asset_id.trim_prefix("mc_").trim_prefix("sheet_")
		var existing_skins: Dictionary = {"farmer": "villager_male", "merchant": "bu_sari", "girl": "villager_female", "elder": "elder_bram"}
		asset_id = str(existing_skins.get(asset_id, asset_id))
		if ResourceLoader.exists("res://assets/rig/" + asset_id + "/parts_fill.png"):
			rig_skin = asset_id
	if not rig_skin.is_empty():
		_setup_rig(rig_skin)
	elif sprite_sheet != null:
		sprite.sprite_frames = _build_frames(sprite_sheet)
	_play_idle(facing_dir)
	interactable.interacted.connect(_on_interacted)
	interactable.body_entered.connect(_on_near_body_entered)
	interactable.body_exited.connect(_on_near_body_exited)
	if EventsBus.ref != null:
		EventsBus.ref.dialogue_finished.connect(_on_dialogue_finished)
		EventsBus.ref.player_stats_changed.connect(_update_role_badge)
		EventsBus.ref.quest_updated.connect(_update_role_badge)
	_update_role_badge()
	_has_schedule = NpcScheduleDatabase.SCHEDULES.has(String(name))
	_last_pos = global_position
	if _has_schedule:
		_refresh_schedule()
	elif wander_radius <= 0.0:
		set_physics_process(false)


func _on_near_body_entered(body: Node) -> void:
	if body.is_in_group(&"player"):
		if not npc_name_key.is_empty():
			name_label.visible = true
		if _ambient_label != null and _ambient_label.visible:
			_ambient_label.position = Vector2(-42.0, _compute_ambient_label_y())
		if not _is_talking and velocity.length_squared() < 4.0 and body is Node2D:
			_face_vector((body as Node2D).global_position - global_position, false)
		_try_greet_nearby_player()


func _try_greet_nearby_player() -> bool:
	if not visible or _is_talking or _has_danger or _player_greet_cooldown > 0.0:
		return false
	var low_hp_msg: String = _get_low_hp_greeting()
	if not low_hp_msg.is_empty():
		_player_greet_cooldown = _rng.randf_range(24.0, 38.0)
		_show_ambient_text(low_hp_msg)
		return true
	var pool: Array[String] = _get_ambient_pool()
	if pool.is_empty():
		return false
	_player_greet_cooldown = _rng.randf_range(24.0, 38.0)
	_show_ambient_text(pool[_rng.randi_range(0, pool.size() - 1)])
	return true


func _on_near_body_exited(body: Node) -> void:
	if body.is_in_group(&"player"):
		if name_label != null:
			name_label.visible = false
		if _ambient_label != null and _ambient_label.visible:
			_ambient_label.position = Vector2(-42.0, _compute_ambient_label_y())
		if not _is_talking and _has_schedule and not _cur_slot.is_empty() and velocity.length_squared() < 4.0:
			facing_dir = str(_cur_slot.get("facing", facing_dir))
			_play_idle(facing_dir)


func _physics_process(delta: float) -> void:
	if _ambient_timer > 0.0:
		_ambient_timer -= delta
		if _ambient_timer <= 0.0 and _ambient_label != null:
			_ambient_label.visible = false
	if _social_cooldown > 0.0:
		_social_cooldown = maxf(0.0, _social_cooldown - delta)
	if _player_greet_cooldown > 0.0:
		_player_greet_cooldown = maxf(0.0, _player_greet_cooldown - delta)
	_perception_timer -= delta
	if _perception_timer <= 0.0:
		_perception_timer = 0.5
		_update_perception()
	if _is_talking:
		velocity = Vector2.ZERO
		return
	if _has_danger:
		_react_to_danger(delta)
		return
	if _social_pause > 0.0:
		_social_pause -= delta
		velocity = Vector2.ZERO
		return
	if _has_schedule:
		_process_schedule(delta)
		return
	if _is_raining and not _is_guard():
		var home_diff: Vector2 = _home_pos - global_position
		if home_diff.length() > 4.0:
			var home_dir: Vector2 = _steer_around_characters(home_diff.normalized())
			velocity = home_dir * _walk_speed
			move_and_slide()
			_face_vector(home_dir, true)
		else:
			velocity = Vector2.ZERO
			_play_idle(facing_dir)
		return
	if wander_radius <= 0.0:
		velocity = Vector2.ZERO
		return
	_move_timer -= delta
	if _move_timer <= 0.0:
		if global_position.distance_to(_wander_target) <= 4.0:
			var ang: float = _rng.randf_range(0.0, TAU)
			var dist: float = _rng.randf_range(8.0, wander_radius)
			_wander_target = _home_pos + Vector2.from_angle(ang) * dist
			_move_timer = _rng.randf_range(2.0, 4.2)
		else:
			_wander_target = global_position
			_move_timer = _rng.randf_range(1.2, 2.6)
	var delta_pos: Vector2 = _wander_target - global_position
	if delta_pos.length() > 3.0:
		var dir: Vector2 = _steer_around_characters(delta_pos.normalized())
		velocity = dir * 24.0
		move_and_slide()
		_face_vector(dir, true)
	else:
		velocity = Vector2.ZERO
		_play_idle(facing_dir)


func get_current_activity() -> String:
	return str(_cur_slot.get("activity", ""))


func _is_sitting_now() -> bool:
	if not _has_schedule or _is_raining or _has_danger:
		return false
	if str(_cur_slot.get("pose", "")) != "sit":
		return false
	var target: Vector2 = _map_origin + (_cur_slot.get("pos", _home_local) as Vector2) + _target_jitter
	return global_position.distance_to(target) <= 8.0


func _refresh_schedule() -> void:
	var hour: float = (GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0) + _hour_offset
	var next_slot: Dictionary = NpcScheduleDatabase.get_slot_for_hour(String(name), hour)
	if next_slot.is_empty():
		return
	if str(next_slot.get("activity", "")) != str(_cur_slot.get("activity", "")):
		_cur_slot = next_slot
		_patrol_idx = 0
		_patrol_wait = 0.0
		_stuck_timer = 0.0
		_break_pause = 0.0
		_work_timer = _rng.randf_range(0.4, 1.8)
		_work_active = false
		_target_jitter = Vector2(_rng.randf_range(-6.0, 6.0), _rng.randf_range(-6.0, 6.0)) if str(next_slot.get("pose", "idle")) != "sit" else Vector2.ZERO


func _process_schedule(delta: float) -> void:
	_refresh_schedule()
	if _cur_slot.is_empty():
		return
	_try_social_chatter(delta)
	_try_ambient_murmur(delta)
	var pose: String = str(_cur_slot.get("pose", "idle"))
	var target: Vector2 = _map_origin + (_cur_slot.get("pos", _home_local) as Vector2) + _target_jitter
	if _is_raining and not _is_guard():
		target = _home_pos
		pose = "idle"
	var wps: Array = _cur_slot.get("waypoints", []) as Array
	if not _is_raining and not wps.is_empty() and (pose == "patrol" or pose == "farm"):
		target = _map_origin + (wps[_patrol_idx % wps.size()] as Vector2)
		if global_position.distance_to(target) <= 6.0:
			velocity = Vector2.ZERO
			if pose == "farm":
				_run_timed_work("work_farm", str(_cur_slot.get("facing", facing_dir)), delta, Color8(135, 185, 95), Vector2(-6, -4))
			else:
				_play_idle(facing_dir)
			_patrol_wait -= delta
			if _patrol_wait <= 0.0:
				_patrol_idx = (_patrol_idx + 1) % wps.size()
				var is_night_guard: bool = _is_guard() and GameStateStore.ref != null and _get_time_period(GameStateStore.ref.world_hour) == &"night"
				if pose == "farm":
					_patrol_wait = _rng.randf_range(2.2, 4.0)
				elif is_night_guard:
					_patrol_wait = _rng.randf_range(2.6, 4.6)
					facing_dir = "left" if _rng.randf() < 0.5 else "right"
				else:
					_patrol_wait = _rng.randf_range(1.5, 3.0)
			return

	var diff: Vector2 = target - global_position
	if diff.length() > 5.0 and _stuck_timer < 3.0:
		if _break_pause > 0.0:
			_break_pause -= delta
			velocity = Vector2.ZERO
			_play_idle(facing_dir)
			return
		_break_timer -= delta
		if _break_timer <= 0.0 and diff.length() > 36.0:
			_break_pause = _rng.randf_range(0.8, 1.6)
			_break_timer = _rng.randf_range(5.0, 9.5)
			var glance_dirs: Array[String] = ["left", "right", "down"]
			_play_idle(glance_dirs[_rng.randi_range(0, glance_dirs.size() - 1)])
			return
		var move_goal: Vector2 = _next_astar_waypoint(target)
		var dir: Vector2 = (move_goal - global_position).normalized()
		if _stuck_timer > 0.5:
			dir = dir.rotated(0.65 * _steer_sign)
		dir = _steer_around_characters(dir)
		velocity = dir * _walk_speed
		move_and_slide()
		if global_position.distance_to(_last_pos) < 8.0 * delta:
			_stuck_timer += delta
			if _stuck_timer > 1.4:
				_steer_sign = -_steer_sign
				_astar_target = Vector2(INF, INF)
		else:
			_stuck_timer = 0.0
		_last_pos = global_position
		_face_vector(dir, true)
		return

	velocity = Vector2.ZERO
	var slot_facing: String = str(_cur_slot.get("facing", facing_dir))
	facing_dir = slot_facing
	match pose:
		"sit":
			_play_pose_or_idle("sit", slot_facing)
		"farm":
			_run_timed_work("work_farm", slot_facing, delta, Color8(135, 185, 95), Vector2(-6, -4))
		"water":
			_run_timed_work("pickup", slot_facing, delta, Color8(120, 200, 245), Vector2(-6, -4))
		"forge":
			_run_timed_work("work_forge", slot_facing, delta, Color8(255, 185, 65), Vector2(-10, -10))
		"sell":
			_run_timed_work("work_sell", slot_facing, delta, Color.TRANSPARENT, Vector2.ZERO)
		_:
			_play_idle(slot_facing)


func _steer_around_characters(desired_dir: Vector2) -> Vector2:
	if desired_dir.length_squared() < 0.001:
		return Vector2.ZERO
	var tree: SceneTree = get_tree()
	if tree == null:
		return desired_dir.normalized()
	var forward: Vector2 = desired_dir.normalized()
	var steering: Vector2 = Vector2.ZERO
	for other_node: Node in tree.get_nodes_in_group(&"npcs"):
		if other_node == self or not (other_node is NpcActor):
			continue
		var other_npc: NpcActor = other_node as NpcActor
		if not other_npc.visible:
			continue
		steering += _character_avoidance(forward, other_npc.global_position, other_npc.get_instance_id(), NPC_PERSONAL_SPACE)
	for player_node: Node in tree.get_nodes_in_group(&"player"):
		if not (player_node is Node2D):
			continue
		var player_2d: Node2D = player_node as Node2D
		steering += _character_avoidance(forward, player_2d.global_position, player_2d.get_instance_id(), PLAYER_PERSONAL_SPACE)
	if steering.length_squared() < 0.0001:
		return forward
	var result: Vector2 = forward + steering * CROWD_STEER_WEIGHT
	# NPC tetap maju menuju tujuan; hindari osilasi atau berbalik saat kerumunan rapat.
	if result.dot(forward) < 0.35:
		result += forward * (0.35 - result.dot(forward))
	return result.normalized()


func _character_avoidance(forward: Vector2, other_pos: Vector2, other_id: int, radius: float) -> Vector2:
	var to_other: Vector2 = other_pos - global_position
	var distance: float = to_other.length()
	if distance <= 0.01 or distance >= radius:
		return Vector2.ZERO
	var toward: float = forward.dot(to_other / distance)
	if toward < -0.35:
		return Vector2.ZERO
	var strength: float = (1.0 - distance / radius) * clampf(toward + 0.45, 0.2, 1.0)
	var side_sign: float = -1.0 if get_instance_id() < other_id else 1.0
	var lateral: Vector2 = forward.orthogonal() * side_sign
	var away: Vector2 = -to_other / distance
	return (lateral * 0.8 + away * 0.35) * strength


func _try_social_chatter(delta: float) -> void:
	if _social_cooldown > 0.0 or _is_talking or not visible:
		return
	_social_check_timer -= delta
	if _social_check_timer > 0.0:
		return
	_social_check_timer = _rng.randf_range(2.5, 4.5)
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	for other: Node in tree.get_nodes_in_group(&"npcs"):
		if other == self or not (other is NpcActor):
			continue
		var peer: NpcActor = other as NpcActor
		if not peer.visible or peer._is_talking or peer._social_cooldown > 0.0 or peer._social_pause > 0.0:
			continue
		if global_position.distance_to(peer.global_position) <= 44.0:
			_social_pause = 2.2
			_social_cooldown = _rng.randf_range(18.0, 30.0)
			_face_vector(peer.global_position - global_position, false)
			var pool: Array[String] = _get_ambient_pool()
			_show_ambient_text(pool[_rng.randi_range(0, pool.size() - 1)])
			peer.receive_social_greeting(global_position)
			break


func _try_ambient_murmur(delta: float) -> void:
	if _is_talking or not visible or _ambient_timer > 0.0:
		return
	_murmur_cooldown -= delta
	if _murmur_cooldown > 0.0:
		return
	_murmur_cooldown = _rng.randf_range(16.0, 28.0)
	var pool: Array[String] = _get_ambient_pool()
	if not pool.is_empty():
		_show_ambient_text(pool[_rng.randi_range(0, pool.size() - 1)])


func _get_profession_id() -> StringName:
	var n: String = String(name)
	if n.contains("Penjaga") or n.contains("Prajurit"):
		return &"guard"
	if n.contains("GuruTuaAkademi") or n.contains("GuruLestari") or n.contains("MuridAkademi") or n.contains("Arsiparis") or n.contains("MasterArena"):
		return &"scholar"
	if n.contains("BuRina") or n.contains("BuLaras") or npc_name_key == "npc_inn_name" or npc_name_key == "npc_laras":
		return &"innkeeper"
	if n.contains("BudiKurir") or npc_name_key == "npc_courier":
		return &"courier"
	if n.contains("PakDarto") or npc_name_key == "npc_farmer_name":
		return &"farmer"
	if n.contains("PakBesi") or n.contains("PandaiBesi") or npc_name_key == "npc_smith_name" or npc_name_key == "npc_blacksmith_name" or npc_name_key == "npc_city_smith" or shop_id == &"blacksmith" or shop_id == &"city_smith":
		return &"blacksmith"
	if n.contains("BuSari") or npc_name_key == "npc_merchant_name" or shop_id != &"":
		return &"merchant"
	if n.contains("TetuaBram") or npc_name_key == "npc_elder_name":
		return &"elder"
	return &"villager"


func _is_guard() -> bool:
	return _get_profession_id() == &"guard"


func _get_time_period(hour: float) -> StringName:
	var h: float = fposmod(hour, 24.0)
	if h >= 5.0 and h < 11.0:
		return &"morning"
	if h >= 11.0 and h < 15.0:
		return &"noon"
	if h >= 15.0 and h < 19.0:
		return &"afternoon"
	return &"night"


func _count_defeated_bosses() -> int:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return 0
	var count: int = 0
	if bool(gs.flags.get("boss_gking", false)) or bool(gs.flags.get("boss_goblin_king", false)):
		count += 1
	for flag_name: String in ["boss_golemk", "boss_witch", "boss_kryos"]:
		if bool(gs.flags.get(flag_name, false)):
			count += 1
	return count


func _get_low_hp_greeting() -> String:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.max_hp <= 0 or gs.hp > int(float(gs.max_hp) * 0.35):
		return ""
	var prof: StringName = _get_profession_id()
	if prof == &"innkeeper":
		return "Mampir ke penginapan kalau butuh istirahat!"
	if prof == &"merchant":
		return "Butuh ramuan penyembuh? Mampir ke warung!"
	return "Lukamu tampak parah, istirahatlah!"


func _get_ambient_pool() -> Array[String]:
	var prof: StringName = _get_profession_id()
	var raw: Array = PROFESSION_GREETINGS.get(prof, PROFESSION_GREETINGS[&"villager"]) as Array
	var pool: Array[String] = []
	for item: Variant in raw:
		pool.append(str(item))
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		var period: StringName = _get_time_period(gs.world_hour)
		var time_raw: Array = TIME_GREETINGS.get(period, []) as Array
		for t_item: Variant in time_raw:
			pool.append(str(t_item))
		if prof == &"guard" and period == &"night":
			pool.append("Malam tenang di pos jaga.")
			pool.append("Tetap siaga hingga fajar.")
		if gs.story_stage == 0:
			pool.append("Kabarnya hutan di timur mulai dipenuhi goblin.")
		elif gs.story_stage in [1, 2]:
			pool.append("Semoga Teguh dan pemburu baik-baik saja di hutan.")
		elif gs.story_stage >= 3:
			pool.append("Perjalanan ke Kota Lumina penuh tantangan.")
		if bool(gs.flags.get("boss_goblin_king", false)) or bool(gs.flags.get("boss_gking", false)):
			pool.append("Hutan sudah aman dari Raja Goblin!")
		if bool(gs.flags.get("boss_golemk", false)):
			pool.append("Gema dari Gua Batu akhirnya tenang.")
		if bool(gs.flags.get("boss_witch", false)):
			pool.append("Kabut Rawa Senja terasa jauh lebih ringan.")
		if bool(gs.flags.get("boss_kryos", false)):
			pool.append("Badai Puncak Beku kini mereda.")
		if npc_name_key == "npc_hunter_name":
			var q_bandits: Dictionary = QuestDatabase.get_quest(&"q_forest_bandits")
			if not q_bandits.is_empty() and not QuestDatabase.is_completed(q_bandits, {"flags": gs.flags}):
				pool.append("Bandit dan goblin masih berkeliaran di hutan.")
			else:
				pool.append("Hutan jauh lebih tenang sejak pimpinan mereka tumbang.")
		elif npc_name_key == "npc_teguh_name" and gs.story_stage == 0:
			pool.append("Arus Sungai Senja mulai tenang, tapi tetap waspada.")
		var low_hp_msg: String = _get_low_hp_greeting()
		if not low_hp_msg.is_empty():
			pool.append(low_hp_msg)
		var boss_count: int = _count_defeated_bosses()
		if boss_count >= 2:
			if prof == &"blacksmith":
				pool.append("Senjatamu telah teruji melawan para penguasa bayangan!")
			elif prof == &"guard":
				pool.append("Hormat kami untuk sang pahlawan Lumina!")
			elif prof == &"elder" or prof == &"scholar":
				pool.append("Kebijaksanaan dan keteguhanmu menerangi benua ini.")
			else:
				pool.append("Namamu kini dikenal sebagai pelindung Lumina!")
		if boss_count >= 4:
			if prof == &"elder" or prof == &"scholar":
				pool.append("Namamu akan dikenang sepanjang sejarah Lumina!")
			else:
				pool.append("Seluruh benua bersyukur atas jasamu, Legenda Lumina!")
	if _is_raining:
		pool.append("Hujan deras, ayo berteduh!")
	return pool


func _update_perception() -> void:
	_was_raining = _is_raining
	_is_raining = WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"rain"
	if _is_raining != _was_raining:
		_stuck_timer = 0.0
		_astar_target = Vector2(INF, INF)
		_work_active = false
	_has_danger = false
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var best_d: float = DANGER_RADIUS * DANGER_RADIUS
	for en_node: Node in tree.get_nodes_in_group(&"enemies"):
		if not (en_node is Node2D):
			continue
		var en: Node2D = en_node as Node2D
		if not en.visible or int(en.get("hp")) <= 0:
			continue
		var d2: float = global_position.distance_squared_to(en.global_position)
		if d2 < best_d:
			best_d = d2
			_danger_pos = en.global_position
			_has_danger = true


func _react_to_danger(delta: float) -> void:
	if _is_guard():
		velocity = Vector2.ZERO
		_face_vector(_danger_pos - global_position, false)
		_guard_stance_timer -= delta
		if _guard_stance_timer <= 0.0:
			_guard_stance_timer = _rng.randf_range(1.1, 1.8)
			if _rig != null:
				_rig.call("play_attack_step", 0, 1.1)
		if _ambient_timer <= 0.0:
			_show_ambient_text("Siaga!")
		return
	var away: Vector2 = global_position - _danger_pos
	var dir: Vector2 = away.normalized() if away.length_squared() > 1.0 else Vector2.DOWN
	velocity = dir * 42.0
	move_and_slide()
	_face_vector(dir, true)
	if _ambient_timer <= 0.0:
		_show_ambient_text("Awas monster!")


func _next_astar_waypoint(target: Vector2) -> Vector2:
	if _astar_target.distance_to(target) > 16.0 or _astar_path.is_empty():
		_recompute_astar(target)
	while _astar_idx < _astar_path.size() and global_position.distance_to(_astar_path[_astar_idx]) <= 12.0:
		_astar_idx += 1
	if _astar_idx < _astar_path.size():
		return _astar_path[_astar_idx]
	return target


func _recompute_astar(target: Vector2) -> void:
	_astar_target = target
	_astar_idx = 0
	var pad: Vector2 = Vector2(96.0, 96.0)
	var min_p: Vector2 = Vector2(minf(global_position.x, target.x), minf(global_position.y, target.y)) - pad
	var max_p: Vector2 = Vector2(maxf(global_position.x, target.x), maxf(global_position.y, target.y)) + pad
	var cols: int = clampi(int(ceil((max_p.x - min_p.x) / ASTAR_CELL)) + 1, 2, 48)
	var rows: int = clampi(int(ceil((max_p.y - min_p.y) / ASTAR_CELL)) + 1, 2, 48)
	var grid: AStarGrid2D = AStarGrid2D.new()
	grid.region = Rect2i(0, 0, cols, rows)
	grid.cell_size = Vector2(ASTAR_CELL, ASTAR_CELL)
	grid.offset = min_p
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()

	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state if get_world_2d() != null else null
	if space != null:
		var q: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
		q.collision_mask = 1
		for y: int in range(rows):
			for x: int in range(cols):
				q.position = min_p + Vector2((float(x) + 0.5) * ASTAR_CELL, (float(y) + 0.5) * ASTAR_CELL)
				if not space.intersect_point(q, 1).is_empty():
					grid.set_point_solid(Vector2i(x, y), true)

	var s_cell: Vector2i = Vector2i(
		clampi(int((global_position.x - min_p.x) / ASTAR_CELL), 0, cols - 1),
		clampi(int((global_position.y - min_p.y) / ASTAR_CELL), 0, rows - 1)
	)
	var e_cell: Vector2i = Vector2i(
		clampi(int((target.x - min_p.x) / ASTAR_CELL), 0, cols - 1),
		clampi(int((target.y - min_p.y) / ASTAR_CELL), 0, rows - 1)
	)
	grid.set_point_solid(s_cell, false)
	grid.set_point_solid(e_cell, false)
	_astar_path = grid.get_point_path(s_cell, e_cell)
	if _astar_path.size() > 1:
		_astar_idx = 1


func receive_social_greeting(from_pos: Vector2) -> void:
	if not visible or _is_talking:
		return
	_social_pause = 2.2
	_social_cooldown = _rng.randf_range(18.0, 30.0)
	_face_vector(from_pos - global_position, false)
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var timer: SceneTreeTimer = tree.create_timer(0.6)
	timer.timeout.connect(_on_social_reply_timeout)


func _on_social_reply_timeout() -> void:
	if not is_instance_valid(self) or not is_inside_tree() or _is_talking or not visible:
		return
	var pool: Array[String] = _get_ambient_pool()
	if not pool.is_empty():
		_show_ambient_text(pool[_rng.randi_range(0, pool.size() - 1)])


func _compute_ambient_label_y() -> float:
	var has_badge: bool = (_role_badge != null and _role_badge.visible) or not _get_role_badge_text().is_empty()
	if has_badge:
		return -80.0
	if name_label != null and name_label.visible:
		return -68.0
	return -54.0


func _show_ambient_text(txt: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if _ambient_label == null:
		_ambient_label = Label.new()
		_ambient_label.custom_minimum_size = Vector2(84.0, 14.0)
		_ambient_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_ambient_label.add_theme_font_size_override(&"font_size", 10)
		_ambient_label.add_theme_color_override(&"font_color", Color(1.0, 0.96, 0.85, 1.0))
		_ambient_label.add_theme_color_override(&"font_shadow_color", Color(0.08, 0.05, 0.03, 0.9))
		_ambient_label.add_theme_constant_override(&"shadow_offset_x", 1)
		_ambient_label.add_theme_constant_override(&"shadow_offset_y", 1)
		add_child(_ambient_label)
	_ambient_label.position = Vector2(-42.0, _compute_ambient_label_y())
	_ambient_label.text = txt
	_ambient_label.visible = true
	_ambient_timer = 2.2


func _should_hide_for_story() -> bool:
	return GameStateStore.ref != null and GameStateStore.ref.story_stage in [1, 2] and (npc_name_key == "npc_teguh_name" or npc_name_key == "npc_hunter_name")


func _has_active_story_mission() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or not visible:
		return false
	if npc_name_key == "npc_elder_name" and gs.story_stage in [3, 4]:
		return true
	if npc_name_key == "npc_teguh_name" and gs.story_stage == 0:
		return true
	if npc_name_key == "npc_hunter_name":
		var q: Dictionary = QuestDatabase.get_quest(&"q_forest_bandits")
		if not q.is_empty() and not QuestDatabase.is_completed(q, {"flags": gs.flags}):
			return true
	return false


func _get_role_badge_text() -> String:
	if not visible:
		return ""
	if _has_active_story_mission():
		return "[Misi]"
	if shop_id != &"":
		return "[Toko]"
	if teach_skill_id != &"":
		var learned: bool = GameStateStore.ref != null and GameStateStore.ref.learned_skills.has(teach_skill_id)
		if not learned:
			return "[Jurus]"
	return ""


func _get_role_badge_color(badge_text: String) -> Color:
	match badge_text:
		"[Misi]":
			return Color(1.0, 0.92, 0.35, 0.98)
		"[Jurus]":
			return Color(0.55, 0.88, 1.0, 0.98)
		"[Toko]":
			return Color(1.0, 0.78, 0.38, 0.98)
		_:
			return Color(0.95, 0.95, 0.90, 0.95)


func _update_role_badge() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var badge_txt: String = _get_role_badge_text()
	if badge_txt.is_empty():
		if _role_badge != null:
			_role_badge.visible = false
		return
	if _role_badge == null:
		_role_badge = Label.new()
		_role_badge.position = Vector2(-36.0, -66.0)
		_role_badge.custom_minimum_size = Vector2(72.0, 12.0)
		_role_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_role_badge.add_theme_font_size_override(&"font_size", 9)
		_role_badge.add_theme_color_override(&"font_shadow_color", Color(0.06, 0.04, 0.02, 0.95))
		_role_badge.add_theme_constant_override(&"shadow_offset_x", 1)
		_role_badge.add_theme_constant_override(&"shadow_offset_y", 1)
		add_child(_role_badge)
	_role_badge.add_theme_color_override(&"font_color", _get_role_badge_color(badge_txt))
	_role_badge.text = badge_txt
	_role_badge.visible = true
	if _ambient_label != null and _ambient_label.visible:
		_ambient_label.position = Vector2(-42.0, _compute_ambient_label_y())


func _run_timed_work(anim_pose: String, dir_str: String, delta: float, fx_color: Color, fx_offset: Vector2) -> void:
	_work_timer -= delta
	if _work_timer <= 0.0:
		_work_active = not _work_active
		_work_timer = _rng.randf_range(0.9, 1.5) if _work_active else _rng.randf_range(1.4, 2.8)
		if _work_active and fx_color.a > 0.0:
			_spawn_activity_fx(fx_color, fx_offset)
	if _work_active:
		if _rig != null:
			_play_pose_or_idle(anim_pose, dir_str)
		else:
			_play_idle(dir_str)
			if sprite != null:
				sprite.speed_scale = 2.2
	else:
		if sprite != null:
			sprite.speed_scale = 1.0
		_play_idle(dir_str)


func _spawn_activity_fx(col: Color, offset: Vector2) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var p: CPUParticles2D = CPUParticles2D.new()
	p.position = offset
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 0.85
	p.amount = 6
	p.lifetime = 0.45
	p.direction = Vector2(0.0, -1.0)
	p.spread = 55.0
	p.initial_velocity_min = 16.0
	p.initial_velocity_max = 34.0
	p.gravity = Vector2(0.0, 75.0)
	p.color = col
	add_child(p)
	get_tree().create_timer(0.6).timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free()
	)


func _play_pose_or_idle(pose_name: String, dir_str: String) -> void:
	if _rig != null:
		_rig.call("face", _dir_to_vec(dir_str))
		_rig.call("play_pose", pose_name)
		return
	_play_idle(dir_str)


func _build_frames(tex: Texture2D) -> SpriteFrames:
	var sf: SpriteFrames = SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	var w: int = tex.get_width()
	var h: int = tex.get_height()
	if w == 512 and h == 224:
		# Lembar NPC bergaya tokoh utama (tools/npc_from_mc.py): sel 64×56, 8 kolom × 4 baris
		_is_portrait = false
		sprite.offset = Vector2(0.0, -28.0)
		_slice_row(sf, tex, &"walk_down", 0, 8.0, 4, 64, 56)
		_slice_row(sf, tex, &"walk_up", 1, 8.0, 4, 64, 56)
		_slice_row(sf, tex, &"walk_side", 2, 8.0, 4, 64, 56)
		_slice_row_cols(sf, tex, &"idle_down", 3, 0, 2.5, 2, 64, 56)
		_slice_row_cols(sf, tex, &"idle_side", 3, 2, 2.5, 2, 64, 56)
		_slice_row_cols(sf, tex, &"idle_up", 3, 4, 2.5, 2, 64, 56)
	elif w == 384 and h >= 240:
		_is_portrait = false
		sprite.offset = Vector2(0.0, -24.0)
		_slice_row(sf, tex, &"walk_down", 0, 7.0, 4, 48, 48)
		_slice_row(sf, tex, &"walk_up", 1, 7.0, 4, 48, 48)
		_slice_row(sf, tex, &"walk_side", 2, 7.0, 4, 48, 48)
		_slice_row_cols(sf, tex, &"idle_down", 3, 0, 2.5, 2, 48, 48)
		_slice_row_cols(sf, tex, &"idle_side", 3, 2, 2.5, 2, 48, 48)
		_slice_row_cols(sf, tex, &"idle_up", 3, 4, 2.5, 2, 48, 48)
	elif w >= 192 and h >= 240:
		_is_portrait = false
		sprite.offset = Vector2(0.0, -20.0)
		var specs: Array[Array] = [
			[&"idle_down", 0, 2.5, 2],
			[&"walk_down", 1, 6.0, 4],
			[&"idle_up", 2, 2.5, 2],
			[&"walk_up", 3, 6.0, 4],
			[&"idle_side", 4, 2.5, 2],
			[&"walk_side", 5, 6.0, 4],
		]
		for spec: Array in specs:
			_slice_row(sf, tex, spec[0], spec[1], spec[2], spec[3], 48, 40)
	elif w >= 128 and h >= 224:
		_is_portrait = false
		sprite.offset = Vector2(0.0, -16.0)
		var mila_specs: Array[Array] = [
			[&"idle_down", 1, 2.5, 2],
			[&"walk_down", 1, 6.0, 4],
			[&"idle_up", 2, 2.5, 2],
			[&"walk_up", 3, 6.0, 4],
			[&"idle_side", 4, 2.5, 2],
			[&"walk_side", 5, 6.0, 4],
		]
		for spec: Array in mila_specs:
			_slice_row(sf, tex, spec[0], spec[1], spec[2], spec[3], 32, 32)
	else:
		_is_portrait = true
		sprite.offset = Vector2(0.0, -float(h) * 0.5)
		var at: AtlasTexture = AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(0, 0, mini(32, w), mini(32, h))
		for anim_name: StringName in [&"idle_down", &"idle_up", &"idle_side", &"walk_down", &"walk_up", &"walk_side"]:
			sf.add_animation(anim_name)
			sf.set_animation_speed(anim_name, 2.0)
			sf.set_animation_loop(anim_name, true)
			sf.add_frame(anim_name, at)
	return sf


func _slice_row(
	sf: SpriteFrames,
	tex: Texture2D,
	anim_name: StringName,
	row: int,
	fps: float,
	count: int,
	cw: int,
	ch: int
) -> void:
	_slice_row_cols(sf, tex, anim_name, row, 0, fps, count, cw, ch)


func _slice_row_cols(
	sf: SpriteFrames,
	tex: Texture2D,
	anim_name: StringName,
	row: int,
	start_col: int,
	fps: float,
	count: int,
	cw: int,
	ch: int
) -> void:
	sf.add_animation(anim_name)
	sf.set_animation_speed(anim_name, fps)
	sf.set_animation_loop(anim_name, true)
	for i: int in count:
		var at: AtlasTexture = AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2((start_col + i) * cw, row * ch, cw, ch)
		sf.add_frame(anim_name, at)


func _face_vector(vec: Vector2, walking: bool) -> void:
	if absf(vec.x) >= absf(vec.y):
		facing_dir = "left" if vec.x < 0.0 else "right"
	else:
		facing_dir = "up" if vec.y < 0.0 else "down"
	if not walking and _is_sitting_now():
		if _rig != null:
			_rig.call("face", _dir_to_vec(facing_dir))
			_rig.call("play_pose", "sit")
		elif sprite != null:
			sprite.flip_h = facing_dir == "left"
		return
	if walking:
		_play_walk(facing_dir)
	else:
		_play_idle(facing_dir)


func _setup_rig(skin_name: String) -> void:
	_rig = RIG_SCENE.instantiate() as Node2D
	if _rig == null:
		return
	_rig.set("controlled", false)
	_rig.set("skin", skin_name)
	if _is_guard():
		_rig.set("weapon", "sword")
	var col: CollisionShape2D = _rig.get_node_or_null(^"CollisionShape2D") as CollisionShape2D
	if col != null:
		col.disabled = true
	add_child(_rig)
	sprite.visible = false


func _dir_to_vec(dir_str: String) -> Vector2:
	match dir_str:
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
		_:
			return Vector2.DOWN


func _play_idle(dir_str: String) -> void:
	if _rig != null:
		_rig.call("face", _dir_to_vec(dir_str))
		_rig.call("play_pose", "sit" if _is_sitting_now() else "idle")
		return
	if sprite == null:
		return
	var suffix: String = "side" if (dir_str == "left" or dir_str == "right") else dir_str
	sprite.speed_scale = 1.0
	sprite.flip_h = dir_str == "left"
	var anim_name: StringName = StringName("idle_%s" % suffix)
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim_name):
		sprite.play(anim_name)


func _play_talk(dir_str: String) -> void:
	if _rig != null:
		_rig.call("face", _dir_to_vec(dir_str))
		_rig.call("play_pose", "sit" if _is_sitting_now() else "talk")
		return
	_play_idle(dir_str)
	if sprite != null and not _is_sitting_now():
		sprite.speed_scale = 2.2


func _play_walk(dir_str: String) -> void:
	if _rig != null:
		_rig.call("face", _dir_to_vec(dir_str))
		_rig.call("play_pose", "walk")
		return
	var suffix: String = "side" if (dir_str == "left" or dir_str == "right") else dir_str
	sprite.speed_scale = 1.0
	sprite.flip_h = dir_str == "left"
	var anim_name: StringName = StringName("walk_%s" % suffix)
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim_name):
		if sprite.animation != anim_name:
			sprite.play(anim_name)


func _on_interacted(by: Node) -> void:
	if GameStateStore.ref != null and not npc_name_key.is_empty():
		GameStateStore.ref.flags["met_" + npc_name_key] = true
		if name_label != null:
			name_label.text = tr(npc_name_key)
	if by is Node2D:
		var player_node: Node2D = by as Node2D
		_face_vector(player_node.global_position - global_position, false)
	if StoryManager.ref != null:
		DialogueBox.pending_activity = get_current_activity()
		if StoryManager.ref.try_handle_npc_interaction(npc_name_key, self):
			_is_talking = true
			_play_talk(facing_dir)
			return
		DialogueBox.pending_activity = ""
	if shop_id != &"":
		var title: String = shop_title_key if not shop_title_key.is_empty() else npc_name_key
		EventsBus.ref.shop_requested.emit(shop_id, title, shop_item_ids)
		return
	if teach_skill_id != &"" and not GameStateStore.ref.learned_skills.has(teach_skill_id):
		if teach_cost > 0 and GameStateStore.ref.gold < teach_cost:
			EventsBus.ref.notification_requested.emit(tr("msg_not_enough_gold") % teach_cost)
		elif GameStateStore.ref.learn_skill(teach_skill_id, teach_cost):
			_update_role_badge()
			var sk: Dictionary = SkillDatabase.get_skill(teach_skill_id)
			AudioService.ref.play_sfx_id(&"level_up")
			if not sk.is_empty():
				EventsBus.ref.notification_requested.emit(tr("msg_skill_learned") % tr(String(sk["name_key"])))
	if dialogue != null:
		_is_talking = true
		_play_talk(facing_dir)
		DialogueBox.pending_activity = get_current_activity()
		if not rig_skin.is_empty():
			DialogueBox.pending_sheet = ResourceLoader.load("res://assets/rig/" + rig_skin + "/parts.png") as Texture2D
		else:
			DialogueBox.pending_sheet = sprite_sheet
		EventsBus.ref.dialogue_requested.emit(dialogue)


func _on_dialogue_finished(_id: StringName) -> void:
	if _is_talking:
		_is_talking = false
		if _has_schedule and not _cur_slot.is_empty():
			facing_dir = str(_cur_slot.get("facing", facing_dir))
		if sprite != null:
			sprite.speed_scale = 1.0
		_play_idle(facing_dir)
	_update_role_badge()
