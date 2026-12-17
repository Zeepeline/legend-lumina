class_name VillageWeek
extends Node
## Menjalankan Bab 1A Hari 3-7 dan hari bebas: memunculkan titik kerja, mencatat kemajuan, dan adegannya.
## Anak dari StoryManager; cutscene, panah tujuan, dan penanda memakai fungsi milik StoryManager.

const DB = preload("res://core/village_week_database.gd")
const TEX_FENCE: Texture2D = preload("res://assets/art/props/gpt_city_fence.png")
const TEX_FENCE_BROKEN: Texture2D = preload("res://assets/art/props/village_week/fence_broken.png")
const TEX_PORCH_HOLE: Texture2D = preload("res://assets/art/props/village_week/porch_hole.png")
const TEX_PORCH_PATCH: Texture2D = preload("res://assets/art/props/village_week/porch_patch.png")
const TEX_TROUGH_EMPTY: Texture2D = preload("res://assets/art/props/village_week/trough_empty.png")
const TEX_TROUGH_FULL: Texture2D = preload("res://assets/art/props/city/city_feed_trough.png")
const TEX_SOUP: Texture2D = preload("res://assets/art/props/village_week/soup_pot.png")
const TEX_TABLE: Texture2D = preload("res://assets/art/interior/prop_kit/tav_table_h_set.png")
const TEX_BREAD: Texture2D = preload("res://assets/art/props/city/city_basket_bread.png")
const TEX_STEW: Texture2D = preload("res://assets/art/ui/ic_meal_hearty_stew.png")
const TEX_ORE: Texture2D = preload("res://assets/art/ui/ic_item_ore.png")
const TEX_BASKET: Texture2D = preload("res://assets/art/props/city/city_basket_veg.png")
const NPC_SCENE: PackedScene = preload("res://systems/npc/npc.tscn")
const RIG_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")
const ANIMAL_SCENE: PackedScene = preload("res://systems/world/ambient_animal.tscn")
const LOGGER_SKIN: String = "village_folk_m_v7"
const AXE_FLAG: String = "axe_reforged"
const FOLLOW_GAP: float = 20.0
const FOLLOW_SPEED: float = 130.0
const GUEST_SPEAKERS: Dictionary = {
	"npc_farmer_name": "Pak Darto",
	"npc_lina_name": "Lina",
	"npc_smith_name": "Pak Besi",
	"npc_guard_name": "Penjaga Desa",
}
## Tamu pesta: skin dan posisi terhadap meja (baris belakang lalu depan).
const PARTY: Array[Dictionary] = [
	{"skin": "elder_bram_v7", "npc": "TetuaBram", "at": Vector2(-20.0, -42.0), "face": Vector2.DOWN},
	{"skin": "farmer_v7", "npc": "PakDarto", "at": Vector2(0.0, -44.0), "face": Vector2.DOWN},
	{"skin": "villager_petite_v7", "npc": "Lina", "at": Vector2(20.0, -42.0), "face": Vector2.DOWN},
	{"skin": "smith_heavy_v7", "npc": "PakBesi", "at": Vector2(-20.0, 16.0), "face": Vector2.UP},
	{"skin": "village_guard_v7", "npc": "Penjaga", "at": Vector2(2.0, 17.0), "face": Vector2.UP},
	{"skin": LOGGER_SKIN, "npc": "PendudukPenebang", "at": Vector2(22.0, 16.0), "face": Vector2.UP},
]

var _sm: StoryManager = null
var _nodes: Array[Node] = []
var _rabbit: Node2D = null
var _rabbit_follows: bool = false
var _working: bool = false
var _fade_rect: ColorRect = null


func _init(manager: StoryManager) -> void:
	name = "VillageWeek"
	_sm = manager


func _ready() -> void:
	set_process(false)


func _exit_tree() -> void:
	if _fade_rect != null and is_instance_valid(_fade_rect):
		_fade_rect.queue_free()
	_fade_rect = null


## Kelinci mengikuti MC sampai kandang.
func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	var pl: Player = _player()
	if not _rabbit_follows or not is_instance_valid(_rabbit) or pl == null:
		set_process(false)
		return
	var gap: Vector2 = pl.global_position - _rabbit.global_position
	var rig: AnimalRig = _rabbit.get_node("AnimalRig") as AnimalRig
	if gap.length() > FOLLOW_GAP:
		_rabbit.global_position += gap.normalized() * minf(FOLLOW_SPEED * delta, gap.length() - FOLLOW_GAP)
		rig.face(gap)
		rig.play("walk")
	else:
		rig.play("idle")


func clear() -> void:
	for n: Node in _nodes:
		if is_instance_valid(n):
			n.queue_free()
	_nodes.clear()
	_rabbit = null
	_rabbit_follows = false
	_working = false


## Dipanggil saat masuk desa atau setiap kali langkah berubah. Aman dipanggil berulang.
func resume() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or _player() == null:
		return
	clear()
	_migrate_old_save(gs)
	refresh_village()
	if gs.story_stage != 6:
		return
	var day: int = DB.day_of(gs.flags)
	if day > DB.LAST_DAY:
		_resume_free_day(gs)
		return
	var spec: Dictionary = DB.DAYS[day]
	if day == DB.FIRST_DAY and DB.task_of(gs.flags) != DB.Task.NIGHT:
		_spawn_logger()
	match DB.task_of(gs.flags):
		DB.Task.BRIEFING:
			var at: Vector2 = _sm._find_npc_world_pos(str(spec["giver"]), &"village", spec["giver_pos"])
			_sm._point_waypoint_to_world(at, "Hari %d: %s" % [day, spec["title"]], "Temui %s" % spec["giver_name"])
		DB.Task.WORKING:
			_resume_work(gs, day)
		DB.Task.EVENING:
			_sm._spawn_ch1a_mila()
			_sm._point_waypoint_to_world(_world(StoryManager.VILLAGE_MILA_POS), "Temui Mila", "Sore hari ke-%d, Mila ada di alun-alun" % day)
		_:
			_sm._spawn_ch1b_rest_spot("Istirahat Malam Hari %d [E]" % day)
			_sm._point_waypoint_to_world(_world(StoryManager.VILLAGE_REST_POS), "Istirahat Malam Hari %d" % day, "Hampiri lentera di depan gubukmu")


## Perubahan desa yang menetap: pagar, teras, bak pakan, kelinci, dan keranjang panen.
func refresh_village() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var ysorted: Node2D = _village_ysorted()
	if gs == null or ysorted == null:
		return
	var day: int = _progress_day(gs)
	var spots: Array[int] = DB.done_spots(gs.flags)
	for i: int in DB.REPAIR_SPOTS.size():
		var broken: bool = day == 2 or (day == 3 and not spots.has(i) and DB.task_of(gs.flags) <= DB.Task.WORKING)
		var spec: Dictionary = DB.REPAIR_SPOTS[i]
		if spec.has("fence"):
			var spr: Sprite2D = ysorted.get_node_or_null("%s/Sprite2D" % spec["fence"]) as Sprite2D
			if spr != null:
				spr.texture = TEX_FENCE_BROKEN if broken else TEX_FENCE
		else:
			var mended: bool = day >= 3 and not broken
			_set_decor(ysorted, "WeekPorch", spec["pos"] + spec["look"], TEX_PORCH_PATCH if mended else TEX_PORCH_HOLE, broken or mended, Vector2(0.0, -9.0))
	for i: int in DB.TROUGH_SPOTS.size():
		var full: bool = day > 4 or (day == 4 and (spots.has(i) or DB.task_of(gs.flags) > DB.Task.WORKING))
		_set_decor(ysorted, "WeekTrough%d" % i, DB.TROUGH_SPOTS[i], TEX_TROUGH_FULL if full else TEX_TROUGH_EMPTY, day >= 4, Vector2(0.0, -14.0))
	for i: int in DB.BASKET_SPOTS.size():
		var harvested: bool = day > 6 or (day == 6 and DB.task_of(gs.flags) > DB.Task.WORKING)
		_set_decor(ysorted, "WeekBasket%d" % i, DB.BASKET_SPOTS[i], TEX_BASKET, harvested, Vector2(0.0, -12.0))
	var rabbit_home: bool = day > 4 or (day == 4 and DB.task_of(gs.flags) > DB.Task.WORKING)
	if rabbit_home and ysorted.get_node_or_null("RanchRabbitPutih") == null:
		var putih: AmbientAnimal = ANIMAL_SCENE.instantiate() as AmbientAnimal
		putih.name = "RanchRabbitPutih"
		putih.species = "rabbit"
		putih.position = DB.PEN_POS
		putih.collision_layer = 0
		putih.collision_mask = 129
		ysorted.add_child(putih)


## true bila percakapan ini bagian dari tugas hari ini.
func handle_npc(npc_key: String) -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.story_stage != 6 or _working:
		return false
	if DB.day_of(gs.flags) > DB.LAST_DAY:
		if npc_key == "npc_guard_name" and int(gs.flags.get("ch1a_hunt_state", 0)) == 0:
			_offer_hunt.call_deferred()
			return true
		return false
	if not DB.is_objective(npc_key, gs.flags):
		return false
	if DB.task_of(gs.flags) == DB.Task.BRIEFING:
		_play_briefing.call_deferred()
	elif DB.day_of(gs.flags) == 5:
		_deliver_to_smith.call_deferred()
	else:
		_invite.call_deferred(npc_key)
	return true


## Obrolan sore hari 3-6.
func play_mila() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _sm._busy or DB.task_of(gs.flags) != DB.Task.EVENING:
		return
	_sm._busy = true
	var day: int = DB.day_of(gs.flags)
	_sm._clear_waypoint()
	await _sm.begin_cutscene()
	await _sm.play_narration(DB.format_lines((DB.DAYS[day] as Dictionary)["mila"], gs.player_name), "Mila")
	await _sm.end_cutscene()
	if is_instance_valid(_sm._mila_node):
		_sm._mila_node.queue_free()
	_sm._mila_node = null
	gs.add_item(&"bread_mila", 1)
	gs.flags["ch1a_mila_meetings"] = day
	gs.flags["ch1a_task"] = DB.Task.NIGHT
	gs.hp = gs.total_max_hp()
	gs.stamina = gs.max_stamina
	EventsBus.ref.player_stats_changed.emit()
	_notify("Dapat Roti Hangat dari Mila! Kamu bebas keliling desa sebelum tidur.")
	_sm._busy = false
	resume()


## Kalimat malam untuk hari yang baru selesai.
func night_lines(day: int) -> Array[String]:
	if DB.is_week_day(day):
		return DB.format_lines((DB.DAYS[day] as Dictionary)["night"], GameStateStore.ref.player_name)
	return ["Kamu tidur nyenyak sampai matahari naik."]


func start_day(day: int) -> void:
	var gs: GameStateStore = GameStateStore.ref
	gs.flags["ch1a_day"] = mini(day, DB.FREE_DAY)
	gs.flags["ch1a_task"] = DB.Task.BRIEFING
	gs.flags["ch1a_spots"] = []
	gs.set_story_stage(6)


func announce_day() -> void:
	resume()
	var day: int = DB.day_of(GameStateStore.ref.flags)
	if DB.is_week_day(day):
		_notify(str((DB.DAYS[day] as Dictionary)["morning"]))
	else:
		_notify("Hari baru di Desa Lumina. Mau bertani, menebang, atau jalan-jalan?")


func on_farm_changed(action: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage != 6 or DB.day_of(gs.flags) != 6 or DB.task_of(gs.flags) != DB.Task.WORKING or action != &"harvest":
		return
	if _ripe_beds(gs).is_empty():
		_finish_day.call_deferred()
	else:
		resume()


# ------------------------------------------------------------------ Adegan

func _play_briefing() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _sm._busy or gs == null or DB.task_of(gs.flags) != DB.Task.BRIEFING:
		return
	_sm._busy = true
	var day: int = DB.day_of(gs.flags)
	var spec: Dictionary = DB.DAYS[day]
	_sm._clear_waypoint()
	await _sm.begin_cutscene()
	await _sm.play_narration(DB.format_lines(spec["brief"], gs.player_name), str(spec["giver_name"]))
	await _sm.end_cutscene()
	gs.flags["ch1a_task"] = DB.Task.WORKING
	gs.flags["ch1a_spots"] = []
	_sm._busy = false
	if day == 6 and _ripe_beds(gs).is_empty():
		await _harvest_without_beds(gs)
		return
	_notify("%s!" % spec["todo"])
	resume()


## Petak sudah dipanen lebih dulu atau belum ditanam: Pak Darto berbagi hasil ladangnya.
func _harvest_without_beds(gs: GameStateStore) -> void:
	_sm._busy = true
	await _sm.play_narration(["Eh, petakmu sudah kosong rupanya. Tidak apa-apa, ambil sebagian punyaku. Ladangku kelebihan!"], "Pak Darto")
	gs.add_item(&"carrot", HomeFarmDatabase.CROPS_PER_BED)
	gs.add_item(&"cabbage", HomeFarmDatabase.CROPS_PER_BED)
	_sm._busy = false
	await _finish_day()


func _deliver_to_smith() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _sm._busy:
		return
	var wood: int = gs.get_item_count(&"wood")
	if wood < DB.WOOD_NEEDED:
		_sm._busy = true
		await _sm.play_narration(["Bijihnya lengkap. Kayunya baru %d. Tungku butuh %d. Tebang pohon dulu sana." % [wood, DB.WOOD_NEEDED]], "Pak Besi")
		_sm._busy = false
		return
	gs.remove_item(&"wood", DB.WOOD_NEEDED)
	gs.flags[AXE_FLAG] = true
	_sm._pose_player("hammer", Vector2.RIGHT)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"forge_hit")
	await _finish_day()
	_notify("Kapak Tebang ditempa ulang! Tiap tebasan ke pohon sekarang dua kali lebih kuat.")


func _invite(npc_key: String) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _sm._busy:
		return
	_sm._busy = true
	var idx: int = DB.GUESTS.find(npc_key)
	var speaker_name: String = str(GUEST_SPEAKERS.get(npc_key, tr(npc_key)))
	await _sm.play_narration(DB.format_lines(DB.INVITES[npc_key], gs.player_name), speaker_name)
	_sm._busy = false
	_mark_spot(idx)
	resume()


## Tugas hari ini selesai: adegan penutup, hadiah, lalu sore bersama Mila.
func _finish_day() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _sm._busy or DB.task_of(gs.flags) != DB.Task.WORKING:
		return
	_sm._busy = true
	var day: int = DB.day_of(gs.flags)
	var spec: Dictionary = DB.DAYS[day]
	_sm._clear_waypoint()
	await _sm.begin_cutscene()
	await _sm.play_narration(DB.format_lines(spec["done"], gs.player_name), str(spec["giver_name"]))
	await _sm.end_cutscene()
	gs.flags["ch1a_task"] = DB.Task.EVENING
	_reward(spec)
	_sm._busy = false
	resume()


func _play_party() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _sm._busy:
		return
	_sm._busy = true
	_sm._clear_waypoint()
	await _sm.begin_cutscene()
	var veil: ColorRect = await _fade_in()
	gs.world_hour = 18.2
	EventsBus.ref.time_of_day_changed.emit(gs.world_hour)
	var cast: Array[Node] = _set_party_table()
	await _fade_out(veil)
	await _sm._pan_camera_to_world(_world(DB.TABLE_POS + Vector2(0.0, -40.0)), 0.65)
	_sm.begin_dialogue_chain()
	await _sm.play_narration(["Uap sup hangat naik ke langit senja. Bau kaldu dan roti panggang memenuhi alun-alun saat warga duduk mengelilingi meja."], "")
	await _sm.play_narration(["Kentangnya dari ladangku, wortelnya dari petak %s. Coba bedakan, mana yang lebih manis!" % gs.player_name], "Pak Darto")
	await _sm.play_narration(["Kayu bakarnya juga kering betul, jadi kuahnya meresap. Nggak sia-sia kita dorong gerobak tempo hari!"], "Penduduk Desa")
	await _sm.play_narration(["...Tambah."], "Pak Besi")
	await _sm.play_narration(["Ini mangkuk ketiganya, lho. Jangan percaya kalau dia bilang nggak suka ramai-ramai."], "Lina")
	await _sm.play_narration(["Waktu pertama kamu tiba di gerbang selatan, aku sempat pasang mata penuh curiga. Maaf, ya. Sekarang kalau sehari kamu nggak kelihatan lewat, malah kucari."], "Penjaga Desa")
	await _sm.play_narration(["Aku ikut ngaduk kualinya tadi! Enak, kan? Enak, kan?"], "Mila")
	await _sm.play_narration([
		"Seminggu lalu kamu tiba di desa ini basah kuyup tanpa membawa apa-apa, %s. Hari ini kamu yang menjamu kami semua." % gs.player_name,
		"Gubuk di selatan itu rumahmu sekarang. Bukan pinjaman lagi. Tinggallah selama yang kamu mau.",
	], "Tetua Bram")
	_sm.end_dialogue_chain()
	veil = await _fade_in()
	for n: Node in cast:
		if is_instance_valid(n):
			n.queue_free()
	_set_npcs_visible(true)
	gs.world_hour = 20.0
	EventsBus.ref.time_of_day_changed.emit(gs.world_hour)
	await _fade_out(veil)
	await _sm.end_cutscene()
	gs.flags["ch1a_task"] = DB.Task.NIGHT
	gs.flags["ch1a_day3_bram_done"] = true
	gs.flags["ch1a_mila_meetings"] = DB.LAST_DAY
	gs.hp = gs.total_max_hp()
	gs.stamina = gs.max_stamina
	_reward(DB.DAYS[DB.LAST_DAY])
	_sm._busy = false
	resume()


func _offer_hunt() -> void:
	if _sm._busy:
		return
	var choice: String = await _sm.prompt_story_choice("Penjaga Desa dan Pemburu Raka butuh bantuan mengusir gerombolan Jamur Air di selatan gerbang. (Melanjutkan cerita utama)", [
		{"id": "later", "label": "Nanti dulu, masih ingin berkeliling desa."},
		{"id": "go", "label": "Ayo, aku siap membantu."},
	])
	if choice == "go":
		_sm._play_ch1a_day3_hunt_briefing()


# ------------------------------------------------------------------ Titik kerja

func _resume_work(gs: GameStateStore, day: int) -> void:
	var done: Array[int] = DB.done_spots(gs.flags)
	var targets: Array[Vector2] = []
	match day:
		3:
			for i: int in DB.REPAIR_SPOTS.size():
				if not done.has(i):
					var spec: Dictionary = DB.REPAIR_SPOTS[i]
					_add_spot(spec["pos"], str(spec["prompt"]), _work_spot.bind(i, &"repair"))
					targets.append(spec["pos"])
		4:
			targets.append(_resume_ranch(done))
		5:
			for i: int in DB.ORE_POSITIONS.size():
				if not done.has(i):
					_add_spot(DB.ORE_POSITIONS[i], "Pungut Bijih [E]", _work_spot.bind(i, &"gather"), TEX_ORE)
					targets.append(DB.ORE_POSITIONS[i])
		6:
			for i: int in _ripe_beds(gs):
				targets.append(HomeFarmDatabase.BED_CENTERS[i])
		7:
			if done.size() >= DB.GUESTS.size():
				_add_spot(DB.SOUP_POS, "Masak Sup Panen [E]", _cook_soup, TEX_SOUP, Vector2(0.0, -34.0))
				targets.append(DB.SOUP_POS)
	var step: Dictionary = DB.working_step(day, gs.flags)
	_point_to_step(day, step, targets, done)


func _point_to_step(day: int, step: Dictionary, targets: Array[Vector2], done: Array[int]) -> void:
	var title: String = "Hari %d%s" % [day, step["progress"]]
	if not targets.is_empty():
		_sm._point_waypoint_to_world(_world(targets[0]), title, str(step["text"]))
		return
	var npc_key: String = str(step.get("npc", ""))
	if day == DB.LAST_DAY:
		for i: int in DB.GUESTS.size():
			if not done.has(i):
				npc_key = DB.GUESTS[i]
				break
	if not npc_key.is_empty():
		var at: Vector2 = _sm._find_npc_world_pos(npc_key, &"village", (DB.DAYS[day] as Dictionary)["giver_pos"])
		_sm._point_waypoint_to_world(at, title, str(step["text"]))


## Hari 4: isi bak, lalu kejar kelinci tiga kali, lalu antar ke kandang. Mengembalikan titik tujuan.
func _resume_ranch(done: Array[int]) -> Vector2:
	if done.size() < DB.FEED_SPOTS:
		var first: Vector2 = Vector2.ZERO
		for i: int in DB.TROUGH_SPOTS.size():
			if not done.has(i):
				var at: Vector2 = DB.TROUGH_SPOTS[i] + Vector2(0.0, 6.0)
				_add_spot(at, "Isi Bak Pakan [E]", _work_spot.bind(i, &"feed"))
				first = at if first == Vector2.ZERO else first
		return first
	var hop: int = done.size() - DB.FEED_SPOTS
	if hop < DB.RABBIT_HOPS:
		_spawn_rabbit(DB.RABBIT_SPOTS[hop])
		var spot: Interactable = _add_spot(DB.RABBIT_SPOTS[hop], "Dekati Kelinci [E]", _chase_rabbit.bind(hop))
		spot.get_node("GroundGlow").visible = false
		return DB.RABBIT_SPOTS[hop]
	if not _rabbit_follows:
		var pl: Player = _player()
		_spawn_rabbit(Vector2.ZERO)
		_rabbit.global_position = pl.global_position + Vector2(-FOLLOW_GAP, 4.0)
		_rabbit_follows = true
		set_process(true)
	_add_spot(DB.PEN_POS, "Lepas Kelinci di Kandang [E]", _finish_day)
	return DB.PEN_POS


func _work_spot(idx: int, action: StringName) -> void:
	if _working or _sm._busy or not await _perform(action):
		return
	_mark_spot(idx)
	var gs: GameStateStore = GameStateStore.ref
	if DB.day_of(gs.flags) == 3 and DB.done_spots(gs.flags).size() >= DB.REPAIR_SPOTS.size():
		refresh_village()
		await _finish_day()
	else:
		resume()


func _chase_rabbit(hop: int) -> void:
	if _working or _sm._busy:
		return
	_working = true
	var last: bool = hop + 1 >= DB.RABBIT_HOPS
	if not last and is_instance_valid(_rabbit):
		var to: Vector2 = _world(DB.RABBIT_SPOTS[hop + 1])
		var rig: AnimalRig = _rabbit.get_node("AnimalRig") as AnimalRig
		rig.face(to - _rabbit.position)
		rig.play("walk", 1.45)
		if not _sm.headless_fast_mode:
			var tw: Tween = create_tween()
			tw.set_ignore_time_scale(true)
			tw.tween_property(_rabbit, "position", _rabbit.position.lerp(to, 0.45), 0.7)
			await tw.finished
	_working = false
	_mark_spot(DB.FEED_SPOTS + hop)
	_notify("Dapat! Kelincinya mau ikut kamu. Antar dia ke kandang." if last else "Kelincinya lompat kabur! Ikuti panahnya.")
	resume()


func _cook_soup() -> void:
	if _working or _sm._busy or not await _perform(&"cook"):
		return
	var gs: GameStateStore = GameStateStore.ref
	var short: bool = false
	for item: StringName in [&"carrot", &"cabbage"]:
		var take: int = mini(DB.SOUP_EACH, gs.get_item_count(item))
		short = short or take < DB.SOUP_EACH
		if take > 0:
			gs.remove_item(item, take)
	if short:
		_sm._busy = true
		await _sm.play_narration(["Sayurnya kurang? Nih, kutambah dari lumbungku. Yang penting kita bisa makan bareng!"], "Pak Darto")
		_sm._busy = false
	await _play_party()


func _perform(action: StringName) -> bool:
	var pl: Player = _player()
	if pl == null:
		return false
	if _sm.headless_fast_mode:
		return true
	_working = true
	var spot: Vector2 = pl.global_position + pl.facing * 12.0
	var finished: bool = await FarmWork.perform(pl, action, spot, 0)
	_working = false
	return finished and is_inside_tree()


func _mark_spot(idx: int) -> void:
	var gs: GameStateStore = GameStateStore.ref
	var done: Array[int] = DB.done_spots(gs.flags)
	if not done.has(idx):
		done.append(idx)
	gs.flags["ch1a_spots"] = done
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"pickup")
	EventsBus.ref.quest_updated.emit()


func _reward(spec: Dictionary) -> void:
	var gs: GameStateStore = GameStateStore.ref
	var levels: int = gs.grant_rewards(int(spec["exp"]), int(spec["gold"]))
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"heal")
	EventsBus.ref.player_stats_changed.emit()
	EventsBus.ref.inventory_changed.emit()
	EventsBus.ref.quest_updated.emit()
	_notify("%s selesai (+%d Emas, +%d EXP)" % [spec["title"], spec["gold"], spec["exp"]])
	if levels > 0:
		_notify(tr("msg_level_up") % gs.level)


# ------------------------------------------------------------------ Pembantu

## Save dari versi tiga hari: mulai dari pagi Hari 3 yang baru, tanpa sisa tugas berburu lama.
func _migrate_old_save(gs: GameStateStore) -> void:
	if gs.story_stage != 6 or gs.flags.has("ch1a_task"):
		return
	gs.flags["ch1a_hunt_state"] = 0
	gs.flags["ch1a_hunt_left"] = 0
	gs.flags["ch1a_day3_bram_done"] = false
	start_day(DB.FIRST_DAY)


func _resume_free_day(gs: GameStateStore) -> void:
	_sm._spawn_ch1b_rest_spot("Tidur [E]" if int(gs.flags.get("ch1a_hunt_state", 0)) >= 2 else "Tidur sampai Pagi [E]")
	match int(gs.flags.get("ch1a_hunt_state", 0)):
		1:
			_sm._resume_ch1a_hunt()
		2:
			_sm._point_waypoint_to_world(_world(StoryManager.VILLAGE_REST_POS), "Pulang ke Gubuk", "Istirahat kalau sudah siap")
		_:
			_sm._clear_waypoint()


## Hari desa untuk tampilan: 2 = pagar baru patah, 8 = semua pekerjaan sudah selesai.
func _progress_day(gs: GameStateStore) -> int:
	if gs.story_stage == 6:
		return DB.day_of(gs.flags)
	if gs.story_stage == 5 and DB.day_of(gs.flags) == 2:
		return 2
	return DB.FREE_DAY if gs.story_stage > 6 and gs.flags.has("ch1a_task") else 0


func _ripe_beds(gs: GameStateStore) -> Array[int]:
	var out: Array[int] = []
	for i: int in HomeFarmDatabase.bed_count():
		if HomeFarmDatabase.next_action(gs, i) == &"harvest":
			out.append(i)
	return out


func _player() -> Player:
	var pl: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	return pl as Player if is_instance_valid(pl) and pl.get_parent() != null else null


func _world(local_pos: Vector2) -> Vector2:
	return _sm.region_to_parent_pos(&"village", local_pos)


func _notify(text: String) -> void:
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(text)


func _village_ysorted() -> Node2D:
	if SceneService.ref == null:
		return null
	var world: BenuaWorld = SceneService.ref.get_benua_world()
	var chunk: Node = world._loaded_chunks.get(&"village") as Node if world != null else null
	return chunk.get_node_or_null("YSorted") as Node2D if chunk != null else null


func _set_decor(ysorted: Node2D, node_name: String, pos: Vector2, tex: Texture2D, shown: bool, offset: Vector2) -> void:
	var spr: Sprite2D = ysorted.get_node_or_null(node_name) as Sprite2D
	if not shown:
		if spr != null:
			spr.queue_free()
		return
	if spr == null:
		spr = Sprite2D.new()
		spr.name = node_name
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ysorted.add_child(spr)
	spr.position = pos
	spr.offset = offset
	spr.texture = tex


func _add_spot(local_pos: Vector2, prompt: String, on_use: Callable, tex: Texture2D = null, offset: Vector2 = Vector2.ZERO) -> Interactable:
	var spot: Interactable = Interactable.new()
	spot.name = "VillageWeekSpot"
	spot.position = _world(local_pos)
	spot.collision_layer = 64
	spot.collision_mask = 0
	spot.prompt_key = prompt
	var cs: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 24.0
	cs.shape = circle
	spot.add_child(cs)
	_sm._add_ground_highlight_ring(spot, 13.0, Color(1.0, 0.86, 0.38, 0.92))
	var top: float = -20.0
	if tex != null:
		var spr: Sprite2D = Sprite2D.new()
		spr.texture = tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.offset = offset
		spot.add_child(spr)
		top = minf(top, offset.y - tex.get_height() * 0.5 - 6.0)
	_sm._add_bobbing_beacon(spot, Vector2(0.0, top), Color(1.0, 0.86, 0.38, 0.98))
	spot.interacted.connect(func(_by: Node) -> void: on_use.call())
	_player().get_parent().add_child(spot, true)
	_nodes.append(spot)
	return spot


func _spawn_rabbit(local_pos: Vector2) -> void:
	_rabbit = Node2D.new()
	_rabbit.name = "StoryRabbit"
	_rabbit.position = _world(local_pos)
	var rig: AnimalRig = AnimalRig.new()
	rig.name = "AnimalRig"
	rig.species = "rabbit"
	_rabbit.add_child(rig)
	_player().get_parent().add_child(_rabbit)
	rig.play("idle")
	_nodes.append(_rabbit)


func _spawn_logger() -> void:
	_nodes.append(_sm._logging.spawn_npc("PendudukPenebang", "npc_lumberjack_name", LOGGER_SKIN, LoggingDay.LOGGER_DIALOGUE, _world(DB.LOGGER_POS), "down"))


func _set_party_table() -> Array[Node]:
	var out: Array[Node] = []
	var parent: Node = _player().get_parent()
	_set_npcs_visible(false)
	var table: Sprite2D = Sprite2D.new()
	table.texture = TEX_TABLE
	table.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	table.position = _world(DB.TABLE_POS)
	table.offset = Vector2(0.0, -24.0)
	for food: Array in [[TEX_BREAD, Vector2(-14.0, -40.0)], [TEX_STEW, Vector2(18.0, -38.0)], [TEX_STEW, Vector2(4.0, -27.0)]]:
		var dish: Sprite2D = Sprite2D.new()
		dish.texture = food[0]
		dish.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		dish.position = food[1]
		table.add_child(dish)
	parent.add_child(table)
	out.append(table)
	var pot: Sprite2D = Sprite2D.new()
	pot.texture = TEX_SOUP
	pot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pot.position = _world(DB.SOUP_POS)
	pot.offset = Vector2(0.0, -34.0)
	parent.add_child(pot)
	out.append(pot)
	for guest: Dictionary in PARTY:
		out.append(_spawn_actor(parent, str(guest["skin"]), DB.TABLE_POS + guest["at"], guest["face"], str(guest.get("npc", ""))))
	_sm._spawn_ch1a_mila()
	if is_instance_valid(_sm._mila_node):
		_sm._mila_node.position = _world(DB.SOUP_POS + Vector2(30.0, 10.0))
		out.append(_sm._mila_node)
		_sm._mila_node = null
	var pl: Player = _player()
	pl.global_position = _world(DB.SOUP_POS + Vector2(-30.0, 12.0))
	pl.update_facing(Vector2.DOWN)
	return out


func _spawn_actor(parent: Node, skin: String, local_pos: Vector2, facing: Vector2, npc_key: String) -> Node2D:
	var actor: Node2D = Node2D.new()
	actor.position = _world(local_pos)
	var rig: PixelKitRig = RIG_SCENE.instantiate() as PixelKitRig
	rig.skin = skin
	rig.use_v2_visual = true # sama dengan wujud warga di peta
	rig.v2_outfit_key = npc_key
	rig.position = Vector2(0.0, Player.PIXEL_KIT_FEET_Y)
	actor.add_child(rig)
	parent.add_child(actor)
	rig.face_vec(facing)
	rig.play("idle")
	return actor


## Warga asli disembunyikan selama pesta supaya tidak muncul dobel dengan tamu di meja.
func _set_npcs_visible(on: bool) -> void:
	var area: Rect2 = Rect2(_world(Vector2.ZERO), Vector2(WorldLayout.get_rect(&"village").size))
	for n: Node in get_tree().get_nodes_in_group(&"npcs"):
		if n is NpcActor and area.has_point((n as NpcActor).global_position):
			(n as NpcActor).visible = on


func _fade_in() -> ColorRect:
	HitStop.cancel()
	if _sm == null or _sm.headless_fast_mode or _sm._modal_layer == null or not is_inside_tree():
		return null
	if _fade_rect != null and is_instance_valid(_fade_rect):
		_fade_rect.queue_free()
	var veil: ColorRect = ColorRect.new()
	veil.color = Color(0.03, 0.02, 0.05, 0.0)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sm._modal_layer.add_child(veil)
	_fade_rect = veil
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_ignore_time_scale(true)
	tw.tween_property(veil, "color:a", 1.0, 0.45)
	await tw.finished
	return veil if is_instance_valid(veil) else null


func _fade_out(veil: ColorRect) -> void:
	HitStop.cancel()
	var target: ColorRect = veil if (veil != null and is_instance_valid(veil)) else (_fade_rect if (_fade_rect != null and is_instance_valid(_fade_rect)) else null)
	if target == null:
		_fade_rect = null
		return
	if not is_inside_tree():
		target.queue_free()
		if _fade_rect == target:
			_fade_rect = null
		return
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_ignore_time_scale(true)
	tw.tween_property(target, "color:a", 0.0, 0.45)
	await tw.finished
	if is_instance_valid(target):
		target.queue_free()
	if _fade_rect == target:
		_fade_rect = null
