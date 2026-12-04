class_name InnEveningGathering
extends Node2D
## Ritual "Malam Hangat di Penginapan" (pukul 19.00–04.30) di `inn` (Desa Lumina) dan `kinn` (Kota Lumina).
## Warga berkumpul berbagi cerita, tertawa, dan bertukar kabar yang ikut berubah seiring progres cerita,
## terinspirasi kehangatan komunitas "Friday Nights at the Inn" (*Fields of Mistria*).

const NPC_SCENE: PackedScene = preload("res://systems/npc/npc.tscn")

const VILLAGE_INN_GUESTS: Array[Dictionary] = [
	{
		"name": "PakDarto",
		"name_key": "npc_farmer_name",
		"pos": Vector2(44.0, 70.0),
		"facing": "right",
		"pose": "drink",
		"lines_early": ["tavern_darto_e1", "tavern_darto_e2"],
		"lines_mid": ["tavern_darto_m1", "tavern_darto_m2"],
	},
	{
		"name": "Lina",
		"name_key": "npc_lina_name",
		"pos": Vector2(90.0, 70.0),
		"facing": "left",
		"pose": "talk_gesture",
		"lines_early": ["tavern_lina_e1", "tavern_lina_e2"],
		"lines_mid": ["tavern_lina_m1", "tavern_lina_m2"],
	},
]

const VILLAGE_INN_HERO_GUEST: Dictionary = {
	"name": "PakBesi",
	"name_key": "npc_smith_name",
	"pos": Vector2(44.0, 70.0),
	"facing": "right",
	"pose": "drink",
	"lines_early": ["tavern_besi_e1", "tavern_besi_e2"],
	"lines_mid": ["tavern_besi_m1", "tavern_besi_m2"],
}

const CITY_INN_GUESTS: Array[Dictionary] = [
	{
		"name": "BudiKurir",
		"name_key": "npc_courier",
		"pos": Vector2(94.0, 140.0),
		"facing": "right",
		"pose": "drink",
		"lines_early": ["tavern_budi_e1", "tavern_budi_e2"],
		"lines_mid": ["tavern_budi_m1", "tavern_budi_m2"],
	},
	{
		"name": "WargaPasar",
		"name_key": "npc_warga_pasar",
		"pos": Vector2(154.0, 146.0),
		"facing": "left",
		"pose": "talk_gesture",
		"lines_early": ["tavern_pasar_e1", "tavern_pasar_e2"],
		"lines_mid": ["tavern_pasar_m1", "tavern_pasar_m2"],
	},
	{
		"name": "PandaiBesiKota",
		"name_key": "npc_city_smith",
		"pos": Vector2(214.0, 152.0),
		"facing": "right",
		"pose": "drink",
		"lines_early": ["tavern_csmith_e1", "tavern_csmith_e2"],
		"lines_mid": ["tavern_csmith_m1", "tavern_csmith_m2"],
	},
	{
		"name": "MuridAkademi4",
		"name_key": "npc_murid_akademi",
		"pos": Vector2(260.0, 152.0),
		"facing": "left",
		"pose": "talk_gesture",
		"lines_early": ["tavern_murid_e1", "tavern_murid_e2"],
		"lines_mid": ["tavern_murid_m1", "tavern_murid_m2"],
	},
]

var _inn_kind: String = "inn"
var _spawned_guests: Array[NpcActor] = []
var _steam_fx: CPUParticles2D = null
var _is_active: bool = false
var _banter_timer: float = 2.6
var _notified: bool = false


func configure(inn_kind: String) -> void:
	_inn_kind = inn_kind


static func is_gathering_hour(hour: float) -> bool:
	var h: float = fposmod(hour, 24.0)
	return h >= 19.0 or h < 4.5


func _ready() -> void:
	name = "InnEveningGathering"
	if EventsBus.ref != null and not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
		EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
	call_deferred(&"_sync_gathering")


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
		EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
	_clear_guests()


func _on_time_changed(_hour: float) -> void:
	_sync_gathering()


func _sync_gathering() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var active_now: bool = gs != null and is_gathering_hour(gs.world_hour)
	if active_now == _is_active:
		return
	_is_active = active_now
	if _is_active:
		_spawn_guests()
		set_process(true)
	else:
		_clear_guests()
		set_process(false)


func _find_map_ysorted() -> Node2D:
	if SceneService.ref == null:
		return null
	var cmap: Node = SceneService.ref.get_current_map()
	if cmap == null:
		return null
	var ys: Node2D = cmap.get_node_or_null("YSorted") as Node2D
	return ys if ys != null else (cmap as Node2D)


func _boss_progress_count() -> int:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return 0
	var count: int = 0
	if bool(gs.flags.get("boss_slaver_captain", false)) or bool(gs.flags.get("boss_gking", false)) or bool(gs.flags.get("boss_goblin_king", false)):
		count += 1
	for f: String in ["boss_golemk", "boss_witch", "boss_kryos"]:
		if bool(gs.flags.get(f, false)):
			count += 1
	return count


func _spawn_guests() -> void:
	_clear_guests()
	var ys: Node2D = _find_map_ysorted()
	if ys == null:
		return
	var defs: Array[Dictionary] = []
	var mid_prog: bool = _boss_progress_count() >= 1
	if _inn_kind == "inn":
		# Di penginapan desa yang mungil (136x112), 2 tamu + Bu Rina tampil lega tanpa saling tumpang tindih;
		# Pak Besi ikut bergantian hadir pada malam ganjil setelah progres awal!
		if mid_prog and int(GameStateStore.ref.play_time_sec / 60.0) % 2 == 1:
			defs.append(VILLAGE_INN_HERO_GUEST)
			defs.append(VILLAGE_INN_GUESTS[1])
		else:
			defs = VILLAGE_INN_GUESTS.duplicate()
	else:
		defs = CITY_INN_GUESTS.duplicate()
	for cfg: Dictionary in defs:
		var npc_node: NpcActor = NPC_SCENE.instantiate() as NpcActor
		if npc_node == null:
			continue
		npc_node.name = str(cfg["name"])
		npc_node.is_tavern_guest = true
		npc_node.tavern_pose = str(cfg.get("pose", "idle"))
		npc_node.npc_name_key = str(cfg["name_key"])
		npc_node.facing_dir = str(cfg["facing"])
		npc_node.position = cfg["pos"] as Vector2
		npc_node.wander_radius = 0.0

		var dlg: DialogueData = DialogueData.new()
		dlg.id = StringName("tavern_%s" % str(cfg["name"]).to_lower())
		dlg.speaker_key = str(cfg["name_key"])
		var keys_raw: Array = (cfg["lines_mid"] if mid_prog else cfg["lines_early"]) as Array
		var line_arr: Array[String] = []
		for k: Variant in keys_raw:
			line_arr.append(str(k))
		dlg.line_keys = line_arr
		npc_node.dialogue = dlg

		ys.add_child(npc_node)
		_spawned_guests.append(npc_node)

	# Aktifkan obrolan lembut untuk pemilik penginapan juga saat jam kumpul malam
	for ch: Node in ys.get_children():
		if ch is NpcActor and not _spawned_guests.has(ch):
			var keeper: NpcActor = ch as NpcActor
			keeper.set_physics_process(true)

	_spawn_cozy_steam()
	_banter_timer = 1.6
	if not _notified and EventsBus.ref != null:
		_notified = true
		EventsBus.ref.notification_requested.emit(tr("msg_inn_gathering"))


func _spawn_cozy_steam() -> void:
	if _steam_fx != null and is_instance_valid(_steam_fx):
		return
	_steam_fx = CPUParticles2D.new()
	_steam_fx.name = "TavernWarmSteam"
	_steam_fx.position = Vector2(66.0, 58.0) if _inn_kind == "inn" else Vector2(120.0, 122.0)
	_steam_fx.z_index = 6
	_steam_fx.amount = 5
	_steam_fx.lifetime = 1.9
	_steam_fx.direction = Vector2(0.0, -1.0)
	_steam_fx.spread = 28.0
	_steam_fx.gravity = Vector2(2.0, -6.0)
	_steam_fx.initial_velocity_min = 4.0
	_steam_fx.initial_velocity_max = 9.0
	_steam_fx.scale_amount_min = 1.5
	_steam_fx.scale_amount_max = 2.6
	_steam_fx.color = Color(1.0, 0.94, 0.78, 0.36)
	add_child(_steam_fx)


func _clear_guests() -> void:
	for g: NpcActor in _spawned_guests:
		if is_instance_valid(g):
			g.queue_free()
	_spawned_guests.clear()
	if _steam_fx != null and is_instance_valid(_steam_fx):
		_steam_fx.queue_free()
	_steam_fx = null


func _process(delta: float) -> void:
	if not _is_active or _spawned_guests.size() < 2:
		return
	_banter_timer -= delta
	if _banter_timer > 0.0:
		return
	_banter_timer = 7.5
	# Memicu sepasang tamu bercakap-cakap hangat dengan jarak penginapan yang nyaman
	var idx_a: int = randi() % _spawned_guests.size()
	var idx_b: int = (idx_a + 1) % _spawned_guests.size()
	var a: NpcActor = _spawned_guests[idx_a]
	var b: NpcActor = _spawned_guests[idx_b]
	if is_instance_valid(a) and is_instance_valid(b):
		a.trigger_social_pair(b)
