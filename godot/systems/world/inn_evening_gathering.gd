class_name InnEveningGathering
extends Node2D
## Suasana Tavern Hidup ("Living Tavern") sepanjang hari & puncak ramai malam di `inn` (Desa Lumina)
## dan `kinn` (Kota Lumina):
## - Tamu duduk santai di konter & meja makan (3 tamu siang, 6 tamu malam di Tavern 480x320)
## - Interaksi memesan makanan & minuman langsung ke pemilik/kasir (`BuRina` / `BuLaras`)
## - Kasir/pemilik aktif bergerak di belakang konter menyiapkan & melayani pesanan
## - Percakapan rumor berita terhangat Desa Lumina & Kota Lumina yang berubah sesuai progres cerita

const NPC_SCENE: PackedScene = preload("res://systems/npc/npc.tscn")

# ---- Daftar Tamu Tavern Desa Lumina (`inn`, 480x320) ----
const VILLAGE_DAY_GUESTS: Array[Dictionary] = [
	{
		"name": "PakKarta",
		"name_key": "npc_karta_name",
		"pos": Vector2(211.0, 126.0),
		"facing": "up",
		"pose": "drink",
		"role": "counter",
		"lines_early": ["tavern_karta_e1", "tavern_karta_e2"],
		"lines_mid": ["tavern_karta_m1", "tavern_karta_m2"],
	},
	{
		"name": "MbakAyu",
		"name_key": "npc_ayu_name",
		"pos": Vector2(313.0, 198.0),
		"facing": "right",
		"pose": "eat",
		"role": "table_r",
		"lines_early": ["tavern_ayu_e1", "tavern_ayu_e2"],
		"lines_mid": ["tavern_ayu_m1", "tavern_ayu_m2"],
	},
	{
		"name": "Sekar",
		"name_key": "npc_sekar_name",
		"pos": Vector2(364.0, 198.0),
		"facing": "left",
		"pose": "talk_gesture",
		"role": "table_r",
		"lines_early": ["tavern_sekar_e1", "tavern_sekar_e2"],
		"lines_mid": ["tavern_sekar_m1", "tavern_sekar_m2"],
	},
]

const VILLAGE_EVENING_GUESTS: Array[Dictionary] = [
	{
		"name": "PakBesi",
		"name_key": "npc_smith_name",
		"pos": Vector2(211.0, 126.0),
		"facing": "up",
		"pose": "drink",
		"role": "counter",
		"lines_early": ["tavern_besi_e1", "tavern_besi_e2"],
		"lines_mid": ["tavern_besi_m1", "tavern_besi_m2"],
	},
	{
		"name": "PakKarta",
		"name_key": "npc_karta_name",
		"pos": Vector2(279.0, 126.0),
		"facing": "up",
		"pose": "eat",
		"role": "counter",
		"lines_early": ["tavern_karta_e1", "tavern_karta_e2"],
		"lines_mid": ["tavern_karta_m1", "tavern_karta_m2"],
	},
	{
		"name": "PakTarma",
		"name_key": "npc_tarma_name",
		"pos": Vector2(133.0, 198.0),
		"facing": "right",
		"pose": "talk_gesture",
		"role": "table_l",
		"lines_early": ["tavern_tarma_e1", "tavern_tarma_e2"],
		"lines_mid": ["tavern_tarma_m1", "tavern_tarma_m2"],
	},
	{
		"name": "PakDarto",
		"name_key": "npc_farmer_name",
		"pos": Vector2(184.0, 198.0),
		"facing": "left",
		"pose": "drink",
		"role": "table_l",
		"lines_early": ["tavern_darto_e1", "tavern_darto_e2"],
		"lines_mid": ["tavern_darto_m1", "tavern_darto_m2"],
	},
	{
		"name": "Lina",
		"name_key": "npc_lina_name",
		"pos": Vector2(313.0, 198.0),
		"facing": "right",
		"pose": "eat",
		"role": "table_r",
		"lines_early": ["tavern_lina_e1", "tavern_lina_e2"],
		"lines_mid": ["tavern_lina_m1", "tavern_lina_m2"],
	},
	{
		"name": "MbakAyu",
		"name_key": "npc_ayu_name",
		"pos": Vector2(364.0, 198.0),
		"facing": "left",
		"pose": "drink",
		"role": "table_r",
		"lines_early": ["tavern_ayu_e1", "tavern_ayu_e2"],
		"lines_mid": ["tavern_ayu_m1", "tavern_ayu_m2"],
	},
]

# ---- Daftar Tamu Penginapan Kota Lumina (`kinn`, 320x256) ----
const CITY_DAY_GUESTS: Array[Dictionary] = [
	{
		"name": "BudiKurir",
		"name_key": "npc_courier",
		"pos": Vector2(94.0, 146.0),
		"facing": "right",
		"pose": "drink",
		"role": "counter",
		"lines_early": ["tavern_budi_e1", "tavern_budi_e2"],
		"lines_mid": ["tavern_budi_m1", "tavern_budi_m2"],
	},
	{
		"name": "WargaPasar",
		"name_key": "npc_warga_pasar",
		"pos": Vector2(154.0, 146.0),
		"facing": "left",
		"pose": "talk_gesture",
		"role": "table_l",
		"lines_early": ["tavern_pasar_e1", "tavern_pasar_e2"],
		"lines_mid": ["tavern_pasar_m1", "tavern_pasar_m2"],
	},
]

const CITY_EVENING_GUESTS: Array[Dictionary] = [
	{
		"name": "BudiKurir",
		"name_key": "npc_courier",
		"pos": Vector2(94.0, 146.0),
		"facing": "right",
		"pose": "drink",
		"role": "counter",
		"lines_early": ["tavern_budi_e1", "tavern_budi_e2"],
		"lines_mid": ["tavern_budi_m1", "tavern_budi_m2"],
	},
	{
		"name": "WargaPasar",
		"name_key": "npc_warga_pasar",
		"pos": Vector2(154.0, 146.0),
		"facing": "left",
		"pose": "talk_gesture",
		"role": "table_l",
		"lines_early": ["tavern_pasar_e1", "tavern_pasar_e2"],
		"lines_mid": ["tavern_pasar_m1", "tavern_pasar_m2"],
	},
	{
		"name": "PandaiBesiKota",
		"name_key": "npc_city_smith",
		"pos": Vector2(214.0, 152.0),
		"facing": "right",
		"pose": "drink",
		"role": "table_r",
		"lines_early": ["tavern_csmith_e1", "tavern_csmith_e2"],
		"lines_mid": ["tavern_csmith_m1", "tavern_csmith_m2"],
	},
	{
		"name": "MuridAkademi4",
		"name_key": "npc_murid_akademi",
		"pos": Vector2(260.0, 152.0),
		"facing": "left",
		"pose": "talk_gesture",
		"role": "table_r",
		"lines_early": ["tavern_murid_e1", "tavern_murid_e2"],
		"lines_mid": ["tavern_murid_m1", "tavern_murid_m2"],
	},
]

# ---- Skenario Pesan Makanan ke Kasir / Pemilik Tavern ----
const FOOD_ORDER_SKITS: Array[Dictionary] = [
	{
		"ask": "Bu, pesan semangkuk sup jamur hangat ya!",
		"ask_emote": &"food",
		"reply": "Siap! Kuahnya baru mendidih, langsung kuantar!",
		"reply_emote": &"food",
		"thanks": "Wah, aromanya langsung bikin lapar! Ini koinnya.",
		"thanks_emote": &"coin",
	},
	{
		"ask": "Ada roti panggang keju yang masih hangat, Bu?",
		"ask_emote": &"food",
		"reply": "Ada dong! Baru keluar dari panggangan, renyah sekali!",
		"reply_emote": &"smile",
		"thanks": "Mantap! Roti buatan sini memang paling juara.",
		"thanks_emote": &"heart",
	},
	{
		"ask": "Pesan ikan bakar sungai satu porsi ya, Bu!",
		"ask_emote": &"food",
		"reply": "Siap meluncur! Tadi pagi ikannya segar dari Danau Cermin.",
		"reply_emote": &"food",
		"thanks": "Terima kasih Bu! Rasanya gurih sekali!",
		"thanks_emote": &"laugh",
	},
	{
		"ask": "Bu, seporsi semur daging & kentang buat tenaga!",
		"ask_emote": &"food",
		"reply": "Ini dia porsi spesial, biar capek seharian langsung hilang!",
		"reply_emote": &"food",
		"thanks": "Pas sekali! Terima kasih banyak, Bu!",
		"thanks_emote": &"coin",
	},
]

# ---- Skenario Pesan Minuman ke Kasir / Pemilik Tavern ----
const DRINK_ORDER_SKITS: Array[Dictionary] = [
	{
		"ask": "Bu, teh madu hangat satu cangkir ya!",
		"ask_emote": &"tea",
		"reply": "Segera datang! Madu hutan segar baru diantar pagi tadi.",
		"reply_emote": &"tea",
		"thanks": "Ahh... manis & hangatnya pas sekali!",
		"thanks_emote": &"heart",
	},
	{
		"ask": "Boleh tambah satu gelas sari apel hangat, Bu?",
		"ask_emote": &"tea",
		"reply": "Siap! Hati-hati ya, cangkirnya masih agak panas.",
		"reply_emote": &"smile",
		"thanks": "Segar banget! Ini bayarannya sekalian ya Bu.",
		"thanks_emote": &"coin",
	},
	{
		"ask": "Bu, seduhkan teh herba hangat satu lagi dong!",
		"ask_emote": &"tea",
		"reply": "Ini dia, daun herbanya wangi sekali hari ini!",
		"reply_emote": &"herb",
		"thanks": "Wah, badan langsung terasa rileks lagi!",
		"thanks_emote": &"laugh",
	},
]

# ---- Skenario Rumor & Berita Terhangat Desa Lumina & Kota Lumina ----
const RUMOR_SKITS_EARLY: Array[Dictionary] = [
	{
		"a": "Dengar kabar? Ikan besar di Danau Cermin lagi sering menyambar kail!",
		"a_emote": &"rumor",
		"b": "Serius?! Besok pagi aku mau bawa pancing ke sana ah!",
		"b_emote": &"idea",
	},
	{
		"a": "Berita terbaru dari Kota Lumina: kafilah dagang baru tiba di Gerbang!",
		"a_emote": &"rumor",
		"b": "Wah, pasti Pasar Lumina lagi penuh rempah & kain baru!",
		"b_emote": &"star",
	},
	{
		"a": "Katanya di Hutan Dalam ada bayangan aneh dekat reruntuhan kuno...",
		"a_emote": &"alert",
		"b": "Tetua Bram sudah minta warga hati-hati kalau melintas ke sana.",
		"b_emote": &"rumor",
	},
	{
		"a": "Kudengar Gelanggang di Kota Bawah lagi ramai petarung dari luar daerah!",
		"a_emote": &"rumor",
		"b": "Iya! Katanya Pengawas Gelanggang sampai membuka babak tambahan.",
		"b_emote": &"star",
	},
	{
		"a": "Murid Akademi Cahaya di kota sibuk meneliti catatan kristal kuno.",
		"a_emote": &"book",
		"b": "Pantas saja! Tadi sore kristal di Kuil Penjaga juga berpendar terang.",
		"b_emote": &"magic",
	},
	{
		"a": "Harga ramuan penyembuh di Pasar Kota Lumina sempat naik tipis kemarin.",
		"a_emote": &"coin",
		"b": "Untung kita masih bisa meramu sendiri pakai herba dari hutan desa!",
		"b_emote": &"herb",
	},
	{
		"a": "Bengkel Pak Besi kebanjiran pesanan dari pengelana yang lewat desa!",
		"a_emote": &"rumor",
		"b": "Wajar sih, pedang tempaan desa kita terkenal kokoh & tajam.",
		"b_emote": &"laugh",
	},
]

const RUMOR_SKITS_MID: Array[Dictionary] = [
	{
		"a": "Berita paling hangat! Petualang dari desa kita bikin jalur luar aman lagi!",
		"a_emote": &"star",
		"b": "Betul! Kurir dari Kota Lumina saja sampai membicarakannya di pasar!",
		"b_emote": &"rumor",
	},
	{
		"a": "Sejak ancaman di luar desa mereda, pedagang Kota Lumina makin rajin mampir!",
		"a_emote": &"coin",
		"b": "Tavern ini juga jadi makin ramai & hangat setiap hari!",
		"b_emote": &"heart",
	},
	{
		"a": "Kudengar Kapten Bratasena di Gerbang Kota memuji keberanian pemuda Lumina.",
		"a_emote": &"rumor",
		"b": "Bangga sekali rasanya mendengar nama desa kita harum sampai kota!",
		"b_emote": &"laugh",
	},
	{
		"a": "Katanya para sarjana di Ruang Arsip Kota menemukan petunjuk baru soal kristal.",
		"a_emote": &"book",
		"b": "Semoga rahasia Benua Lumina bisa segera terungkap dengan damai.",
		"b_emote": &"magic",
	},
]

const KEEPER_IDLE_LINES: Array[String] = [
	"Ada yang mau tambah sup hangat atau teh madu?",
	"Silakan duduk santai, hidangan hangat selalu siap!",
	"Aroma roti panggang baru matang nih, siapa mau?",
	"Senang sekali melihat ruangan ini ramai & akrab!",
]

var _inn_kind: String = "inn"
var _spawned_guests: Array[NpcActor] = []
var _guest_roles: Dictionary = {}
var _keeper: NpcActor = null
var _steam_fx: CPUParticles2D = null
var _current_shift: String = "" # "" | "day" | "evening"
var _skit_cooldown: float = 2.0
var _skit_steps: Array[Dictionary] = []
var _skit_turn: int = 0
var _last_food_idx: int = -1
var _last_drink_idx: int = -1
var _last_rumor_idx: int = -1
var _notified_evening: bool = false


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
	if gs == null:
		return
	var target_shift: String = "evening" if is_gathering_hour(gs.world_hour) else "day"
	if target_shift == _current_shift and not _spawned_guests.is_empty():
		return
	_current_shift = target_shift
	_spawn_guests(target_shift)
	set_process(true)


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


func _spawn_guests(shift: String) -> void:
	_clear_guests()
	var ys: Node2D = _find_map_ysorted()
	if ys == null:
		return
	var defs: Array[Dictionary] = []
	var mid_prog: bool = _boss_progress_count() >= 1
	if _inn_kind == "inn":
		defs = VILLAGE_EVENING_GUESTS.duplicate() if shift == "evening" else VILLAGE_DAY_GUESTS.duplicate()
	else:
		defs = CITY_EVENING_GUESTS.duplicate() if shift == "evening" else CITY_DAY_GUESTS.duplicate()

	for cfg: Dictionary in defs:
		var npc_node: NpcActor = NPC_SCENE.instantiate() as NpcActor
		if npc_node == null:
			continue
		npc_node.name = str(cfg["name"])
		npc_node.is_tavern_guest = true
		npc_node.tavern_director_managed = true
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
		_guest_roles[npc_node] = str(cfg.get("role", "table_l"))

	# Temukan pemilik/kasir tavern (`BuRina` di inn, `BuLaras` di kinn) agar aktif melayani
	_keeper = null
	for ch: Node in ys.get_children():
		if ch is NpcActor and not _spawned_guests.has(ch):
			var kp: NpcActor = ch as NpcActor
			kp.set_physics_process(true)
			_keeper = kp
			break

	_spawn_cozy_steam()
	_skit_steps.clear()
	_skit_cooldown = 1.8
	if shift == "evening" and not _notified_evening and EventsBus.ref != null:
		_notified_evening = true
		EventsBus.ref.notification_requested.emit(tr("msg_inn_gathering"))


func _spawn_cozy_steam() -> void:
	if _steam_fx != null and is_instance_valid(_steam_fx):
		return
	_steam_fx = CPUParticles2D.new()
	_steam_fx.name = "TavernWarmSteam"
	_steam_fx.position = Vector2(196.0, 86.0) if _inn_kind == "inn" else Vector2(120.0, 122.0)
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
	_skit_steps.clear()
	_guest_roles.clear()
	_keeper = null
	for g: NpcActor in _spawned_guests:
		if is_instance_valid(g):
			g.queue_free()
	_spawned_guests.clear()
	if _steam_fx != null and is_instance_valid(_steam_fx):
		_steam_fx.queue_free()
	_steam_fx = null


func _is_dialogue_busy() -> bool:
	var dlg_open: bool = DialogueBox.ref != null and DialogueBox.ref.is_open()
	var cs_open: bool = StoryManager.ref != null and StoryManager.ref.is_in_cutscene()
	return dlg_open or cs_open


func _process(delta: float) -> void:
	if _spawned_guests.is_empty() or _is_dialogue_busy():
		return

	# Jalankan langkah-langkah skenario yang sedang aktif
	if not _skit_steps.is_empty():
		var next_step: Dictionary = _skit_steps[0]
		var wait_left: float = float(next_step["delay"]) - delta
		next_step["delay"] = wait_left
		if wait_left <= 0.0:
			_skit_steps.remove_at(0)
			_execute_skit_step(next_step)
		return

	_skit_cooldown -= delta
	if _skit_cooldown > 0.0:
		return

	_schedule_next_skit()
	_skit_cooldown = randf_range(4.2, 6.4)


func _execute_skit_step(step: Dictionary) -> void:
	var actor: NpcActor = step.get("actor", null) as NpcActor
	if actor == null or not is_instance_valid(actor):
		return
	if step.has("walk_to"):
		var wp: Vector2 = step["walk_to"] as Vector2
		var wf: String = str(step.get("walk_facing", "down"))
		actor.walk_tavern_to(wp, wf)
	var txt: String = str(step.get("text", ""))
	if not txt.is_empty():
		var emote: StringName = step.get("emote", &"") as StringName
		var dur: float = float(step.get("duration", 3.1))
		var pose: String = str(step.get("pose", ""))
		var face_pt: Vector2 = Vector2(INF, INF)
		var face_actor: NpcActor = step.get("face_actor", null) as NpcActor
		if face_actor != null and is_instance_valid(face_actor):
			face_pt = face_actor.global_position
		var sx: float = float(step.get("shift_x", 0.0))
		var sy: float = float(step.get("shift_y", -6.0))
		actor.say_tavern_line(txt, emote, dur, pose, face_pt, sx, sy)


func _schedule_next_skit() -> void:
	# Rotasi alami: 0 = pesan makanan, 1 = rumor desa/kota, 2 = pesan minuman, 3 = rumor desa/kota / sapaan kasir
	var kind: int = _skit_turn % 4
	_skit_turn += 1
	match kind:
		0:
			if not _queue_order_skit(true):
				_queue_rumor_skit()
		1:
			_queue_rumor_skit()
		2:
			if not _queue_order_skit(false):
				_queue_rumor_skit()
		_:
			if randf() < 0.72:
				_queue_rumor_skit()
			else:
				_queue_keeper_idle_skit()


func _pick_unique_index(size: int, last_idx: int) -> int:
	if size <= 1:
		return 0
	var idx: int = randi() % size
	if idx == last_idx:
		idx = (idx + 1) % size
	return idx


func _get_counter_guests() -> Array[NpcActor]:
	var res: Array[NpcActor] = []
	for g: NpcActor in _spawned_guests:
		if is_instance_valid(g) and str(_guest_roles.get(g, "")) == "counter":
			res.append(g)
	return res


func _get_table_pairs() -> Array[Array]:
	var pairs: Array[Array] = []
	var by_role: Dictionary = {}
	for g: NpcActor in _spawned_guests:
		if not is_instance_valid(g):
			continue
		var r: String = str(_guest_roles.get(g, ""))
		if not by_role.has(r):
			by_role[r] = []
		(by_role[r] as Array).append(g)
	for r_key: Variant in by_role.keys():
		var grp: Array = by_role[r_key] as Array
		if grp.size() >= 2:
			pairs.append([grp[0], grp[1]])
	if pairs.is_empty() and _spawned_guests.size() >= 2:
		pairs.append([_spawned_guests[0], _spawned_guests[1]])
	return pairs


func _keeper_service_pos(guest: NpcActor) -> Vector2:
	if _inn_kind == "inn":
		var gx: float = clampf(guest.position.x, 196.0, 276.0)
		return Vector2(gx, 86.0)
	return _keeper.position if _keeper != null else Vector2(160.0, 96.0)


func _queue_order_skit(is_food: bool) -> bool:
	if _keeper == null or not is_instance_valid(_keeper):
		return false
	var candidates: Array[NpcActor] = _get_counter_guests()
	if candidates.is_empty():
		candidates = _spawned_guests
	if candidates.is_empty():
		return false
	var guest: NpcActor = candidates[randi() % candidates.size()]
	var pool: Array[Dictionary] = FOOD_ORDER_SKITS if is_food else DRINK_ORDER_SKITS
	var idx: int = _pick_unique_index(pool.size(), _last_food_idx if is_food else _last_drink_idx)
	if is_food:
		_last_food_idx = idx
	else:
		_last_drink_idx = idx
	var skit: Dictionary = pool[idx]
	var serve_pos: Vector2 = _keeper_service_pos(guest)
	var prep_pos: Vector2 = Vector2(198.0, 86.0) if _inn_kind == "inn" else serve_pos

	# Langkah 1: Tamu memesan makanan/minuman & kasir bergerak ke kuali/dapur konter
	_skit_steps.append({
		"delay": 0.0,
		"actor": guest,
		"text": str(skit["ask"]),
		"emote": skit["ask_emote"] as StringName,
		"duration": 3.0,
		"pose": "wave",
		"face_actor": _keeper,
		"shift_x": -10.0 if guest.position.x < 240.0 else 10.0,
		"shift_y": -6.0,
	})
	if _inn_kind == "inn":
		_skit_steps.append({
			"delay": 0.4,
			"actor": _keeper,
			"walk_to": prep_pos,
			"walk_facing": "down",
		})
	# Langkah 2: Kasir/pemilik melangkah ke depan tamu & menyajikan pesanan
	_skit_steps.append({
		"delay": 2.2,
		"actor": _keeper,
		"walk_to": serve_pos,
		"walk_facing": "down",
		"text": str(skit["reply"]),
		"emote": skit["reply_emote"] as StringName,
		"duration": 3.0,
		"pose": "give",
		"face_actor": guest,
		"shift_x": 0.0,
		"shift_y": -10.0,
	})
	# Langkah 3: Tamu menikmati pesanan & membayar/berterima kasih
	_skit_steps.append({
		"delay": 2.6,
		"actor": guest,
		"text": str(skit["thanks"]),
		"emote": skit["thanks_emote"] as StringName,
		"duration": 2.8,
		"pose": "eat" if is_food else "drink",
		"face_actor": _keeper,
		"shift_x": -10.0 if guest.position.x < 240.0 else 10.0,
		"shift_y": -6.0,
	})
	return true


func _queue_rumor_skit() -> void:
	var pairs: Array[Array] = _get_table_pairs()
	if pairs.is_empty():
		return
	var chosen_pair: Array = pairs[randi() % pairs.size()]
	var a: NpcActor = chosen_pair[0] as NpcActor
	var b: NpcActor = chosen_pair[1] as NpcActor
	if not is_instance_valid(a) or not is_instance_valid(b):
		return
	if randf() < 0.5:
		var tmp: NpcActor = a
		a = b
		b = tmp

	var pool: Array[Dictionary] = RUMOR_SKITS_EARLY.duplicate()
	if _boss_progress_count() >= 1:
		for ms: Dictionary in RUMOR_SKITS_MID:
			pool.append(ms)
	var idx: int = _pick_unique_index(pool.size(), _last_rumor_idx)
	_last_rumor_idx = idx
	var skit: Dictionary = pool[idx]
	var away_a: float = -12.0 if b.position.x >= a.position.x else 12.0

	_skit_steps.append({
		"delay": 0.0,
		"actor": a,
		"text": str(skit["a"]),
		"emote": skit["a_emote"] as StringName,
		"duration": 3.3,
		"pose": "talk_gesture",
		"face_actor": b,
		"shift_x": away_a,
		"shift_y": -6.0,
	})
	_skit_steps.append({
		"delay": 2.6,
		"actor": b,
		"text": str(skit["b"]),
		"emote": skit["b_emote"] as StringName,
		"duration": 3.2,
		"pose": "laugh" if randf() < 0.45 else "nod",
		"face_actor": a,
		"shift_x": -away_a,
		"shift_y": -6.0,
	})


func _queue_keeper_idle_skit() -> void:
	if _keeper == null or not is_instance_valid(_keeper):
		return
	var line: String = KEEPER_IDLE_LINES[randi() % KEEPER_IDLE_LINES.size()]
	var patrol_xs: Array[float] = [202.0, 232.0, 268.0]
	var target_x: float = patrol_xs[randi() % patrol_xs.size()]
	_skit_steps.append({
		"delay": 0.0,
		"actor": _keeper,
		"walk_to": Vector2(target_x, 86.0) if _inn_kind == "inn" else _keeper.position,
		"walk_facing": "down",
		"text": line,
		"emote": &"smile",
		"duration": 3.0,
		"pose": "wave",
		"shift_x": 0.0,
		"shift_y": -10.0,
	})
