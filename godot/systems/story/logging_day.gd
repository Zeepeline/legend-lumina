class_name LoggingDay
extends Node
## Bab 1A Hari 1: makan di kedai -> menawarkan diri menebang kayu -> gerobak pulang ke kedai -> gubuk dari Tetua Bram.
## flags: ch1a_ate_food, ch1a_logger_met, ch1a_wood_delivered, ch1a_wood_cart_done (gerobak penuh),
## ch1a_wood_home (kayu sudah sampai di kedai).

const WOOD_NEEDED: int = 3
const Clips = preload("res://assets/rig_3d_v2/gerak/klip.gd")
const LOGGER_DIALOGUE: String = "res://data/dialogues/lumberjack_greet.tres"
const INN_DIALOGUE: String = "res://data/dialogues/inn_greet.tres"

## Koordinat lokal peta hutan: penebang berdiri di kanan pohon ini.
const LOGGER_TREE: String = "NatTree_4"
const LOGGER_POS: Vector2 = Vector2(301.0, 68.0)
## Koordinat lokal peta desa: halaman depan kedai, kanan tangga.
const HOME_PLAYER_POS: Vector2 = Vector2(774.0, 484.0)
const HOME_RINA_POS: Vector2 = Vector2(746.0, 474.0)
const HOME_CART_POS: Vector2 = Vector2(812.0, 480.0)
const HOME_LOGGER_POS: Vector2 = Vector2(842.0, 486.0)

const SWING_POSE: String = "farm_hoe"
## Rig V2: penebang memakai klip menebang yang sama dengan Arka; mata kapak kena batang di frame 13.
const CHOP_CLIP: String = "kerja_tebang"
const CHOP_CONTACT: int = 13
const SWING_START: int = 1
const SWING_IMPACT: int = 5
const SWING_GAP: float = 1.5
const SWING_HOLD: float = 0.3
const TALK_GAP: float = 9.0
const TALK_RADIUS: float = 190.0
const WORK_CHAT: Array[String] = [
	"Tarik napas dulu, baru ayun.",
	"Sup Bu Rina paling sedap kalau api tungkunya dari kayu kering.",
	"Pohon di pinggir sini cepat bertunas lagi, asal nggak serakah.",
	"Awas arah jatuhnya, ya!",
	"Aneh juga, pagi ini burung di tepi hutan agak sepi.",
	"Kabarnya gerobak pasokan kota ke kios Bu Sari telat lagi pekan ini.",
	"Kalau ketemu Galih di desa, dia biasanya paling hafal jadwal kafilah.",
	"Desa kecil. Kalau ada yang repot, ya kita bantu bareng.",
]

var _sm: StoryManager = null
var _nodes: Array[Node] = []
var _logger: NpcActor = null
var _swing_in: float = SWING_GAP
var _impact_in: float = -1.0
var _rest_in: float = -1.0
var _talk_in: float = 4.0
var _talk_idx: int = 0


func _init(manager: StoryManager) -> void:
	name = "LoggingDay"
	_sm = manager


func _ready() -> void:
	set_process(false)


func clear() -> void:
	for n: Node in _nodes:
		if is_instance_valid(n):
			n.queue_free()
	_nodes.clear()
	_logger = null
	_impact_in = -1.0
	_rest_in = -1.0
	set_process(false)


# ------------------------------------------------------------------ Panduan

## Tahap 3: dari gerbang desa sampai selesai bicara dengan Bu Rina.
func resume_meal(inside_inn: bool) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.story_stage != 3:
		return
	var ate: bool = bool(gs.flags.get("ch1a_ate_food", false))
	if inside_inn:
		_sm._point_waypoint_to_world(StoryManager.INN_BU_RINA_POS, "Bicara dengan Bu Rina" if ate else "Pesan Makan", "Dekati konter Bu Rina & tekan %s" % StoryManager._action_hint())
		_sm._spawn_inn_counter_affordance()
	else:
		_sm._point_waypoint_to_world(_village(StoryManager.VILLAGE_INN_DOOR_POS), "Temui Bu Rina" if ate else "Cari Rumah Makan", "Masuk ke Kedai & Penginapan Daun Emas di timur alun-alun")


## Tahap 4, dipanggil saat masuk desa atau hutan.
func resume_wood() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.story_stage != 4:
		return
	_migrate_old_save(gs)
	if bool(gs.flags.get("ch1a_wood_cart_done", false)) and not bool(gs.flags.get("ch1a_wood_home", false)):
		# Game ditutup saat gerobak sudah penuh tapi belum sampai kedai.
		_bring_wood_home()
		return
	update_guidance()


func update_guidance() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.story_stage != 4:
		return
	if bool(gs.flags.get("ch1a_wood_home", false)):
		_sm._point_waypoint_to_world(_sm._find_npc_world_pos("npc_elder_name", &"village", Vector2(486.0, 145.0)), "Temui Tetua Bram", "Bu Rina menyuruhmu menemui Tetua Bram di utara desa")
		return
	var delivered: int = int(gs.flags.get("ch1a_wood_delivered", 0))
	if _sm._current_region_id() != &"forest":
		_sm._point_waypoint_to_world(_village(StoryManager.VILLAGE_SOUTH_GATE_POS), "Ke Tepi Hutan", "Keluar lewat gerbang selatan, bantu penebang mengisi gerobak (%d/%d)" % [delivered, WOOD_NEEDED])
		return
	if not bool(gs.flags.get("ch1a_logger_met", false)):
		_sm._point_waypoint_to_world(_forest(LOGGER_POS), "Temui Penduduk Desa", "Dia sedang menebang sendirian di tepi hutan")
		return
	var cart: Vector2 = _forest(StoryManager.FOREST_LOG_CART_POS)
	if gs.get_item_count(&"wood") > 0:
		_sm._point_waypoint_to_world(cart, "Taruh Kayu di Gerobak", "Gerobak terisi %d/%d" % [delivered, WOOD_NEEDED])
	else:
		_sm._point_waypoint_to_world(cart, "Tebang Pohon di Sekitar Sini", "Ayunkan kapak ke batang pohon, lalu pungut kayunya (%d/%d)" % [delivered, WOOD_NEEDED])


func on_inventory_changed() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _sm._busy or gs == null or gs.story_stage != 4 or not bool(gs.flags.get("ch1a_logger_met", false)):
		return
	if not bool(gs.flags.get("ch1a_wood_cart_done", false)):
		update_guidance()


## Save versi lama: ikat kayu yang dipungut di desa dikembalikan sebagai kayu di tas.
func _migrate_old_save(gs: GameStateStore) -> void:
	var taken: int = (gs.flags.get("ch1a_wood_taken", []) as Array).size()
	if taken > 0 and not bool(gs.flags.get("ch1a_wood_cart_done", false)):
		gs.add_item(&"wood", taken)
	for old_flag: String in ["ch1a_wood_taken", "ch1a_wood_count", "ch1a_wood_baseline", "ch1a_wood_foreshadow"]:
		gs.flags.erase(old_flag)


# ------------------------------------------------------------------ Dialog

func handle_npc(npc_key: String) -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage == 3:
		if npc_key == "npc_inn_name":
			_play_meal.call_deferred()
			return true
		if npc_key == "npc_elder_name":
			_play_bram_not_yet.call_deferred()
			return true
	elif gs.story_stage == 4:
		if npc_key == "npc_lumberjack_name":
			_play_logger.call_deferred()
			return true
		if npc_key == "npc_elder_name":
			if bool(gs.flags.get("ch1a_wood_home", false)):
				_play_bram_shelter.call_deferred()
			else:
				_play_bram_not_yet.call_deferred()
			return true
	return false


func _play_meal() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _sm._busy or gs == null or gs.story_stage != 3:
		return
	_sm._busy = true
	_sm._clear_waypoint()
	if _sm._feature_tooltip != null:
		_sm._feature_tooltip.hide_tooltip()
	_sm.face_player_toward_npc("npc_inn_name")
	var rina_node: Node2D = _sm.find_npc_node("npc_inn_name")
	await _sm.camera_focus_zoom(1.07, 0.28)
	if not bool(gs.flags.get("ch1a_ate_food", false)):
		await _eat(gs, rina_node)
	_play_sfx(&"door_open")
	if rina_node != null:
		await _sm.actor_emote(rina_node, &"alert", 0.9, 0.16)
		await _sm.actor_hop(rina_node, 4.0, 0.16)
	_sm.begin_dialogue_chain()
	await _sm.play_narration([
		"Lho, [shake rate=20 level=2]kayu tungkunya[/shake] tinggal dua batang! Bau asap kayu keringnya sudah menipis, padahal penebang kita dari subuh di tepi hutan belum balik juga.",
	], "Bu Rina")
	await _sm.play_narration([
		"Biar aku susul dan bantu, Bu. Sekalian buat balas sup hangat tadi.",
	], gs.player_name)
	await _sm.play_narration([
		"Beneran kuat? Nih, bawa [color=#1b5e78]Kapak Tebang[/color] cadanganku. Keluar lewat [color=#9e2b25]gerbang selatan[/color], suara kapaknya kedengaran.",
	], "Bu Rina")
	_sm.end_dialogue_chain()
	await _sm.camera_reset_zoom(0.24)
	_start_job(gs)
	_notify("Dapat Kapak Tebang! Bantu penebang di tepi Hutan Lumina (gerbang selatan).")
	if _sm._current_region_id() == &"village":
		update_guidance()
	else:
		_sm._point_waypoint_to_world(Vector2(240.0, 304.0), "Keluar dari Kedai", "Keluar kedai lalu menuju gerbang selatan desa")
	_sm._busy = false


func _eat(gs: GameStateStore, rina_node: Node2D) -> void:
	if rina_node != null:
		await _sm.actor_emote(rina_node, &"alert", 0.8, 0.15)
		await _sm.actor_hop(rina_node, 4.0, 0.16)
	_sm.begin_dialogue_chain()
	await _sm.play_narration([
		"Lho, kamu basah kuyup dan menggigil begitu? Duduk dulu dekat tungku - [color=#9e2b25]sup hangatnya[/color] baru saja diangkat.",
	], "Bu Rina")
	await _sm.play_narration([
		"Maaf, Bu... uangku cuma tinggal sedikit.",
	], gs.player_name)
	await _sm.play_narration([
		"Sudah, makan dulu biar badanmu hangat. Urusan bayar bisa nanti.",
	], "Bu Rina")
	_sm.end_dialogue_chain()
	_act("kerja2_makan")
	gs.hp = gs.total_max_hp()
	gs.stamina = gs.max_stamina
	gs.flags["ch1a_ate_food"] = true
	gs.flags["inn_visited_day"] = gs.world_day
	_play_sfx(&"heal")
	EventsBus.ref.player_stats_changed.emit()
	var pl_eat: Player = _player()
	if pl_eat != null:
		await _sm.show_speech_bubble(pl_eat, "...hangat.", 2.0, &"tea", 1.15)
	if gs.gold > 0:
		# Koin terakhir Arka; kekurangannya dibayar dengan menebang kayu.
		gs.gold = 0
		_play_sfx(&"coin")
		EventsBus.ref.player_stats_changed.emit()
	_sm.begin_dialogue_chain()
	await _sm.play_narration([
		"Makasih, Bu. Ini semua receh yang ada di kantongku, cuma segini.",
	], gs.player_name)
	await _sm.play_narration([
		"Eh, ya ampun... nggak perlu sampai habis begitu, Nak. Kebetulan kedai mau beres-beres, masih ada [color=#9e2b25]peti bahan[/color] kiriman dari Desa Pertanian di dekat pintu.",
	], "Bu Rina")
	_sm.end_dialogue_chain()
	var choice_id: String = await _sm.prompt_story_choice(
		"Peti Bahan di Dekat Pintu",
		[
			{"id": "help_crate", "label": "Bantu Bu Rina memasukkan peti"},
			{"id": "rest_only", "label": "Duduk istirahat saja dulu"},
		]
	)
	if choice_id == "help_crate":
		gs.flags["inn_helped_crate"] = true
		gs.flags["inn_helped_day"] = gs.world_day
		_act("kerja2_bawa")
		if pl_eat != null:
			await _sm.show_speech_bubble(pl_eat, "Biar aku aja, Bu.", 1.6, &"", 0.75)
		if rina_node != null:
			await _sm.actor_emote(rina_node, &"heart", 1.0, 0.16)
		await _sm.play_narration([
			"Wah, enteng banget jadinya. Makasih, [color=#1b5e78]%s[/color]!" % gs.player_name,
		], "Bu Rina")
	else:
		gs.flags["inn_helped_crate"] = false
		_act("harian_regang")
		if rina_node != null:
			await _sm.actor_emote(rina_node, &"smile", 1.0, 0.14)
		await _sm.play_narration([
			"Duduk aja dulu, nggak usah sungkan.",
		], "Bu Rina")


func _start_job(gs: GameStateStore) -> void:
	if not gs.owned_weapons.has(&"wood_axe"):
		gs.owned_weapons.append(&"wood_axe")
	gs.equipped_weapon_id = &"wood_axe"
	gs.flags.merge({
		"ch1a_day": 1, "ch1a_mila_meetings": 0, "ch1a_patrol_state": 0, "ch1a_practice_done": false,
		"ch1a_patrol_found": [], "ch1a_farm_state": 0, "ch1a_farm_done": [], "ch1a_hunt_state": 0,
		"ch1a_hunt_left": 0, "ch1a_day3_bram_done": false, "ch1a_logger_met": false,
		"ch1a_wood_delivered": 0, "ch1a_wood_cart_done": false, "ch1a_wood_home": false,
	}, true)
	gs.set_story_stage(4)
	EventsBus.ref.inventory_changed.emit()
	EventsBus.ref.player_stats_changed.emit()
	EventsBus.ref.quest_updated.emit()


## Tetua Bram sebelum kayunya sampai: mengarahkan, bukan memerintah.
func _play_bram_not_yet() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _sm._busy or gs == null:
		return
	_sm._busy = true
	if gs.story_stage == 4:
		await _sm.play_narration([
			"Kudengar kamu lagi bantu penebang di tepi hutan. Selesaikan dulu, Nak, nanti baru kita ngobrol.",
		], "Tetua Bram")
		update_guidance()
	else:
		await _sm.play_narration([
			"Mukamu pucat, Nak. Mampir dulu ke kedai Bu Rina di timur alun-alun, isi perut dulu.",
		], "Tetua Bram")
		resume_meal(false)
	_sm._busy = false


func _play_logger() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _sm._busy or gs == null or gs.story_stage != 4:
		return
	if bool(gs.flags.get("ch1a_logger_met", false)):
		if gs.get_item_count(&"wood") > 0:
			deposit()
			return
		_sm._busy = true
		await _sm.play_narration([
			"Pilih pohon mana aja di sekitar sini, terus taruh kayunya di gerobak. Baru %d dari %d, santai aja." % [int(gs.flags.get("ch1a_wood_delivered", 0)), WOOD_NEEDED],
		], "Penduduk Desa")
		_sm._busy = false
		return
	_sm._busy = true
	_sm.face_player_toward_npc("npc_lumberjack_name")
	if is_instance_valid(_logger):
		await _sm.actor_emote(_logger, &"idea", 0.9, 0.16)
		await _sm.actor_hop(_logger, 4.0, 0.16)
	_sm.begin_dialogue_chain()
	await _sm.play_narration(["Huff... eh, wajah baru ya? Belum pernah lihat di desa."], "Penduduk Desa")
	await _sm.play_narration([
		"Aku %s. Bu Rina tadi bilang kayu tungkunya hampir habis, jadi aku susul buat bantu." % gs.player_name,
	], gs.player_name)
	await _sm.play_narration([
		"Wah, [wave amp=14 freq=6]pas banget![/wave] Punggungku sudah protes dari tadi.",
		"Aku urus batang yang ini, kamu bebas pilih pohon sebelah sana. [color=#9e2b25]%d batang[/color] cukup buat tungku semalaman, taruh saja di [color=#1b5e78]gerobak[/color]." % WOOD_NEEDED,
	], "Penduduk Desa")
	_sm.end_dialogue_chain()
	gs.flags["ch1a_logger_met"] = true
	if not gs.owned_weapons.has(&"wood_axe"):
		gs.owned_weapons.append(&"wood_axe")
	gs.equipped_weapon_id = &"wood_axe"
	EventsBus.ref.player_stats_changed.emit()
	EventsBus.ref.quest_updated.emit()
	update_guidance()
	_sm._busy = false


## Gerobak di tepi hutan [E].
func deposit() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _sm._busy or gs == null:
		return
	if gs.story_stage != 4 or bool(gs.flags.get("ch1a_wood_cart_done", false)):
		_sm._busy = true
		await _sm.play_narration(["Gerobak kayu desa. Batang kayu kering tertata rapi, bau getah segarnya masih tercium."], "")
		_sm._busy = false
		return
	if not bool(gs.flags.get("ch1a_logger_met", false)):
		_play_logger()
		return
	var delivered: int = int(gs.flags.get("ch1a_wood_delivered", 0))
	var take: int = mini(WOOD_NEEDED - delivered, gs.get_item_count(&"wood"))
	if take <= 0:
		_notify("Belum ada kayu di tas. Tebang pohon di sekitar sini, lalu pungut kayunya (%d/%d)." % [delivered, WOOD_NEEDED])
		return
	gs.remove_item(&"wood", take)
	delivered += take
	gs.flags["ch1a_wood_delivered"] = delivered
	_play_sfx(&"pickup")
	if delivered >= WOOD_NEEDED:
		gs.flags["ch1a_wood_cart_done"] = true
	_sm._refresh_log_cart_visual()
	EventsBus.ref.quest_updated.emit()
	if delivered >= WOOD_NEEDED:
		_bring_wood_home()
		return
	_notify("Kayu masuk gerobak (%d/%d)" % [delivered, WOOD_NEEDED])
	update_guidance()


# ------------------------------------------------------------------ Pulang ke kedai

func _bring_wood_home() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _sm._busy or gs == null:
		return
	_sm._busy = true
	_sm._clear_waypoint()
	await _sm.begin_cutscene()
	if _sm._current_region_id() == &"forest":
		await _sm.play_narration([
			"Penuh! Kalau sendirian, baru kelar besok pagi aku. Yuk, dorong bareng ke kedai.",
		], "Penduduk Desa")
	var veil: ColorRect = await _sm._week._fade_in()
	await SceneService.ref.change_map("res://maps/village.tscn", &"from_inn", false)
	var cast: Array[Node] = _set_homecoming()
	await _sm._week._fade_out(veil)
	_sm.begin_dialogue_chain()
	await _sm.play_narration([
		"Lho, udah penuh? [shake rate=18 level=2]Cepet amat![/shake]",
	], "Bu Rina")
	await _sm.play_narration([
		"Dia yang kerja, Bu. Aku kebanyakan ngobrol.",
	], "Penduduk Desa")
	await _sm.play_narration([
		"Tungkuku selamat! Nih, upah tebangmu. Sup hangat tadi sudah lunas, malah lebih. Eh, malam ini kamu tidur di mana?",
	], "Bu Rina")
	await _sm.play_narration(["Belum tahu, Bu. Terbangun di tepi sungai tadi kepalaku masih kosong, nggak ingat apa-apa."], gs.player_name)
	await _sm.play_narration([
		"...Coba temui [color=#9e2b25]Tetua Bram[/color] di utara desa. Kelihatannya galak, tapi bilang saja Rina yang menyuruh.",
	], "Bu Rina")
	await _sm.play_narration(["Kapaknya bawa saja dulu. Siapa tahu besok masih kepakai di desa."], "Penduduk Desa")
	_sm.end_dialogue_chain()
	veil = await _sm._week._fade_in()
	for n: Node in cast:
		if is_instance_valid(n):
			n.queue_free()
	gs.flags["ch1a_wood_home"] = true
	_sm._spawn_village_tavern_woodpile()
	gs.grant_rewards(15, 12)
	await _sm._week._fade_out(veil)
	_play_sfx(&"level_up")
	await _sm.end_cutscene()
	EventsBus.ref.player_stats_changed.emit()
	EventsBus.ref.quest_updated.emit()
	_notify("Kayu sampai di kedai! +12 Emas & +15 EXP. Temui Tetua Bram di utara desa.")
	update_guidance()
	_sm._busy = false


## Gerobak penuh, Bu Rina, dan penebang di halaman kedai.
func _set_homecoming() -> Array[Node]:
	_sm._ensure_logging_textures()
	var parent: Node = _player().get_parent()
	var cart: Sprite2D = Sprite2D.new()
	cart.name = "HomecomingCart"
	cart.texture = _sm._tex_log_cart[2]
	cart.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cart.position = _village(HOME_CART_POS)
	cart.offset = Vector2(0.0, -9.0)
	parent.add_child(cart)
	var rina: NpcActor = spawn_npc("BuRina", "npc_inn_name", "", INN_DIALOGUE, _village(HOME_RINA_POS), "right")
	var logger: NpcActor = spawn_npc("PendudukPenebang", "npc_lumberjack_name", VillageWeek.LOGGER_SKIN, LOGGER_DIALOGUE, _village(HOME_LOGGER_POS), "left")
	var pl: Player = _player()
	pl.global_position = _village(HOME_PLAYER_POS)
	pl.velocity = Vector2.ZERO
	pl.update_facing(Vector2.LEFT)
	pl.play_directional_anim("idle", false)
	var out: Array[Node] = [cart, rina, logger]
	_nodes.append_array(out)
	return out


func _play_bram_shelter() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _sm._busy or gs == null or gs.story_stage != 4:
		return
	_sm._busy = true
	_sm._clear_waypoint()
	if _sm._feature_tooltip != null:
		_sm._feature_tooltip.hide_tooltip()
	await _sm.begin_cutscene()
	await _sm.camera_focus_zoom(1.08, 0.30)
	_sm.begin_dialogue_chain()
	await _sm.play_narration([
		"Jadi kamu yang ikut mengisi gerobak kayu tadi. Rina sudah bercerita.",
		"Pengelana yang lewat sini biasanya langsung minta tumpangan. Kamu malah turun tangan duluan. Siapa namamu, Nak?",
	], "Tetua Bram")
	await _sm.play_narration([
		"%s. Cuma itu yang kuingat, bangun-bangun sudah terdampar di tepi sungai." % gs.player_name,
	], gs.player_name)
	await _sm.play_narration(["Hmm. Jangan dipaksa mengingat semuanya dalam sehari. Yang penting malam ini ada atap di atas kepalamu."], "Tetua Bram")
	_sm.end_dialogue_chain()
	await _sm.camera_reset_zoom(0.24)
	_sm._show_house_highlight(StoryManager.VILLAGE_SHACK_POS, "Gubuk Kosong")
	await _sm._pan_camera_to_world(_village(StoryManager.VILLAGE_SHACK_POS + Vector2(0.0, -52.0)), 0.72)
	await _sm.play_narration([
		"[color=#9e2b25]Rumah kosong di selatan[/color] itu papan terasnya agak rewel, tapi atapnya rapat dan dalamnya kering. Pakai saja selama kamu perlu.",
	], "Tetua Bram")
	_sm._clear_house_highlight()
	await _sm._pan_camera(Vector2.ZERO, 0.5)
	await _sm.play_narration([
		"Nih, [color=#1b5e78]baju bersih[/color] pengganti pakaianmu yang masih lembap. Bukan belas kasihan, Nak. Di Desa Lumina, orang yang mau bekerja jujur tidak dibiarkan tidur di luar.",
	], "Tetua Bram")
	gs.skin_id = &"mc2"
	gs.set_story_stage(5)
	_play_sfx(&"level_up")
	EventsBus.ref.skin_changed.emit(gs.skin_id)
	_sm._spawn_ch1a_mila()
	await _sm.end_cutscene()
	_notify("Baju bersih dipakai! Ada anak kecil mengintip dari alun-alun desa.")
	_sm._point_waypoint_to_world(_village(StoryManager.VILLAGE_MILA_POS), "Temui Mila", "Anak kecil tampak mengintip malu-malu di alun-alun")
	EventsBus.ref.quest_updated.emit()
	_sm._busy = false


# ------------------------------------------------------------------ Penebang

func spawn_npc(node_name: String, npc_key: String, skin: String, dialogue_path: String, pos: Vector2, facing: String) -> NpcActor:
	var npc: NpcActor = VillageWeek.NPC_SCENE.instantiate() as NpcActor
	npc.name = node_name
	npc.npc_name_key = npc_key
	npc.rig_skin = skin
	npc.dialogue = ResourceLoader.load(dialogue_path) as DialogueData
	npc.facing_dir = facing
	npc.position = pos
	npc.collision_layer = 8
	npc.collision_mask = 129
	_player().get_parent().add_child(npc, true)
	return npc


func spawn_logger() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _player() == null or is_instance_valid(_logger):
		return
	if gs.story_stage == 6 and VillageWeekDatabase.day_of(gs.flags) == VillageWeekDatabase.FIRST_DAY:
		return # Hari ke-3 dia bekerja di desa.
	_logger = spawn_npc("PendudukPenebang", "npc_lumberjack_name", VillageWeek.LOGGER_SKIN, LOGGER_DIALOGUE, _forest(LOGGER_POS), "left")
	_nodes.append(_logger)
	_talk_in = 4.0
	set_process(true)


## Menebang terus di sebelah MC, berhenti sebentar saat diajak bicara.
func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if not is_instance_valid(_logger) or _logger._pixel_rig == null:
		set_process(false)
		return
	var pl: Player = _player()
	if pl == null or _logger._is_dialogue_or_cutscene_active():
		_stop_swing()
		return
	var gap: float = pl.global_position.distance_to(_logger.global_position)
	if gap > TALK_RADIUS * 2.0:
		return
	_tick_swing(delta)
	_talk_in -= delta
	if _talk_in <= 0.0 and gap < TALK_RADIUS:
		_talk_in = TALK_GAP
		_logger._show_ambient_text(WORK_CHAT[_talk_idx % WORK_CHAT.size()])
		_talk_idx += 1


func _tick_swing(delta: float) -> void:
	var rig: PixelKitRig = _logger._pixel_rig
	if _rest_in > 0.0:
		_rest_in -= delta
		if _rest_in <= 0.0:
			_stop_swing()
		return
	if _impact_in > 0.0:
		_impact_in -= delta
		if _impact_in <= 0.0:
			if rig.get_v2_visual() != null:
				# Klip menebang sudah punya tahan dan tarik kapak; biarkan selesai.
				_rest_in = Clips.duration(CHOP_CLIP) * (1.0 - float(CHOP_CONTACT) / Clips.count(CHOP_CLIP)) + SWING_HOLD
			else:
				rig.playback_speed = 0.0
				_rest_in = SWING_HOLD
			_hit_tree()
		return
	_swing_in -= delta
	if _swing_in > 0.0:
		return
	rig.playback_speed = 1.0
	rig.face_vec(Vector2.LEFT)
	if rig.get_v2_visual() != null:
		_impact_in = Clips.duration(CHOP_CLIP) * CHOP_CONTACT / Clips.count(CHOP_CLIP)
		rig.restart(CHOP_CLIP)
		return
	_impact_in = 0.0
	for f: int in range(SWING_START, SWING_IMPACT):
		_impact_in += float(ModularCharacterV2.ActionMotion.frame_duration(SWING_POSE, f))
	rig.swing_tool(SWING_POSE, "wood_axe", SWING_START)


func _stop_swing() -> void:
	if _impact_in <= 0.0 and _rest_in <= 0.0 and _swing_in > 0.0:
		return
	_impact_in = -1.0
	_rest_in = -1.0
	_swing_in = SWING_GAP
	_logger._pixel_rig.playback_speed = 1.0
	_logger._pixel_rig.v2_tool_weapon = ""
	_logger._pixel_rig.play("idle")


## Pohonnya bergetar tapi tidak habis, supaya jatah pohon pemain tidak berkurang.
func _hit_tree() -> void:
	var tree: Node2D = logger_tree()
	if tree != null and not bool(tree.call(&"is_felled")):
		tree.call(&"shake_from_chop", -1.0)


func logger_tree() -> Node2D:
	var world: BenuaWorld = SceneService.ref.get_benua_world() if SceneService.ref != null else null
	var chunk: Node = world._loaded_chunks.get(&"forest") as Node if world != null else null
	return chunk.get_node_or_null("YSorted/" + LOGGER_TREE) as Node2D if chunk != null else null


# ------------------------------------------------------------------ Pembantu

## Klip gerak Arka selama satu baris narasi. Panggil deferred sesudah baris dibuka,
## karena tiap narasi masuk ulang ke Locked (idle); baris berikutnya mengembalikan idle.
func _act(clip: String) -> void:
	var pl: Player = _player()
	var rig: PixelKitRig = pl.get_pixel_rig() if pl != null else null
	if rig == null or rig.get_v2_visual() == null:
		return
	rig.playback_speed = 1.0
	rig.restart(clip)


func _player() -> Player:
	var pl: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	return pl as Player if is_instance_valid(pl) and pl.get_parent() != null else null


func _village(local_pos: Vector2) -> Vector2:
	return _sm.region_to_parent_pos(&"village", local_pos)


func _forest(local_pos: Vector2) -> Vector2:
	return _sm.region_to_parent_pos(&"forest", local_pos)


func _notify(text: String) -> void:
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(text)


func _play_sfx(sfx_id: StringName) -> void:
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(sfx_id)
