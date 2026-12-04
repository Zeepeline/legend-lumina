extends SceneTree
## Tes regresi & verifikasi Next Task #7:
## 1) Hurtbox: anti same-frame double-hit via state sinkron _invulnerable & is_invulnerable()
## 2) SeatInteractable: pemulihan MP hingga total_max_mp(), guard null/dialog/pause, auto-release & _exit_tree()
## 3) ReadableProp & LuminaCrystalRig: set_flag(), level-up notif, reset potret anti-leak, & low-quality shimmer
## 4) NpcLife & NpcLifeSpotDatabase: guard array kosong/kapasitas negatif, npc_id=0, release_all_for_npc, & jam buka shelter
## 5) CampfireRig & AmbientAnimal: low-quality toggle tetap interaktif & guard dialog/pause + headless-safe

const PLAYER_SCENE: PackedScene = preload("res://systems/player/player.tscn")
const DIALOGUE_SCENE: PackedScene = preload("res://systems/dialogue/dialogue_box.tscn")
const ANIMAL_SCENE: PackedScene = preload("res://systems/world/ambient_animal.tscn")

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	_test_hurtbox_same_frame_invulnerable()
	_test_seat_interactable_mp_cap_and_lifecycle()
	_test_readable_prop_and_lumina_crystal()
	_test_npc_life_and_spot_database()
	_test_campfire_rig_and_ambient_animal()

	print_rich("[b]=== test_hurtbox_seats_props_and_npclife: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _open_test_dialogue(dlg_box: DialogueBox, speaker: String = "Penguji") -> void:
	var dlg: DialogueData = DialogueData.new()
	dlg.id = &"test_blocker_dlg"
	dlg.speaker_key = speaker
	dlg.line_keys = PackedStringArray(["Halo dunia."])
	dlg_box._on_dialogue_requested(dlg)


func _close_test_dialogue(dlg_box: DialogueBox) -> void:
	var guard: int = 0
	while dlg_box.is_open() and guard < 24:
		dlg_box._advance()
		guard += 1


func _test_hurtbox_same_frame_invulnerable() -> void:
	var stage: Node2D = Node2D.new()
	stage.name = "TestHurtboxStage"
	var victim: Node2D = Node2D.new()
	victim.name = "Victim"
	var hurtbox: Hurtbox = Hurtbox.new()
	victim.add_child(hurtbox)

	var hb1: Hitbox = Hitbox.new()
	hb1.damage = 10
	var hb2: Hitbox = Hitbox.new()
	hb2.damage = 15
	stage.add_child(victim)
	stage.add_child(hb1)
	stage.add_child(hb2)
	root.add_child(stage)

	var hit_count: Array[int] = [0]
	hurtbox.hurt.connect(func(_hb: Hitbox) -> void:
		hit_count[0] += 1
		hurtbox.set_invulnerable(true)
	)

	_check(not hurtbox.is_invulnerable(), "Hurtbox awal tidak invulnerable")
	hurtbox._on_area_entered(hb1)
	hurtbox._on_area_entered(hb2)

	_check(hit_count[0] == 1, "Hurtbox menolak double-hit di frame yang sama setelah set_invulnerable(true) (got %d)" % hit_count[0])
	_check(hurtbox.is_invulnerable(), "Hurtbox.is_invulnerable() langsung true secara sinkron")
	_check(not hb1.can_hit(victim), "Hitbox pertama tercatat sudah mengenai target")
	_check(hb2.can_hit(victim), "Hitbox kedua tidak hangus saat hurtbox sudah invulnerable")

	hurtbox.set_invulnerable(false)
	_check(not hurtbox.is_invulnerable(), "Hurtbox.is_invulnerable() kembali false setelah dimatikan")
	hurtbox._on_area_entered(hb2)
	_check(hit_count[0] == 2, "Hitbox kedua bisa mengenai target setelah i-frame selesai (got %d)" % hit_count[0])
	_check(not hb2.can_hit(victim), "Hitbox kedua tercatat mengenai target setelah aktif lagi")

	stage.queue_free()


func _test_seat_interactable_mp_cap_and_lifecycle() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var eb: EventsBus = EventsBus.ref
	_check(gs != null and eb != null, "Autoload tersedia untuk tes SeatInteractable")
	if gs == null or eb == null:
		return
	gs.reset()
	paused = false
	gs.homestead_upgrades.append(&"arcane_study")
	_check(gs.total_max_mp() > gs.max_mp, "Homestead arcane_study menaikkan total_max_mp() di atas base max_mp")

	var stage: Node2D = Node2D.new()
	stage.name = "TestSeatStage"
	var pl: Player = PLAYER_SCENE.instantiate() as Player
	var seat: SeatInteractable = SeatInteractable.new()
	seat.global_position = Vector2(120.0, 120.0)
	var ui_layer: CanvasLayer = CanvasLayer.new()
	var dlg_box: DialogueBox = DIALOGUE_SCENE.instantiate() as DialogueBox
	ui_layer.add_child(dlg_box)
	stage.add_child(pl)
	stage.add_child(seat)
	root.add_child(stage)
	root.add_child(ui_layer)

	# 1) Diblokir saat dialog terbuka atau pause
	_open_test_dialogue(dlg_box)
	_check(dlg_box.is_open(), "DialogueBox terbuka untuk uji blokir bangku")
	seat._on_interacted(pl)
	_check(not seat.is_player_seated(), "SeatInteractable diblokir saat DialogueBox terbuka")
	_close_test_dialogue(dlg_box)

	paused = true
	seat._on_interacted(pl)
	_check(not seat.is_player_seated(), "SeatInteractable diblokir saat SceneTree paused")
	paused = false

	# 2) Duduk & pulihkan MP melewati base max_mp hingga total_max_mp()
	gs.hp = gs.total_max_hp()
	gs.mp = gs.max_mp
	seat._on_interacted(pl)
	_check(seat.is_player_seated(), "Pemain berhasil duduk di SeatInteractable")
	_check(seat.prompt_key == "prompt_stand", "Prompt berubah menjadi prompt_stand saat duduk")
	_check(pl.state_machine.is_in(&"Locked"), "State player menjadi Locked saat duduk")

	seat._tick_cozy_recovery(1.30)
	_check(gs.mp > gs.max_mp, "Duduk memulihkan MP melampaui base max_mp menuju total_max_mp() (mp=%d, base=%d, total=%d)" % [gs.mp, gs.max_mp, gs.total_max_mp()])
	for _i: int in 20:
		seat._tick_cozy_recovery(1.30)
	_check(gs.mp == gs.total_max_mp(), "Pemulihan MP berhenti tepat di total_max_mp() (%d/%d)" % [gs.mp, gs.total_max_mp()])

	# 3) Berdiri via API publik stand_up()
	seat.stand_up()
	_check(not seat.is_player_seated(), "SeatInteractable.stand_up() melepas occupant")
	_check(seat.prompt_key == "prompt_sit", "Prompt kembali prompt_sit setelah stand_up()")
	_check(pl.state_machine.is_in(&"Idle"), "State player kembali Idle setelah stand_up()")

	# 4) Aman saat EventsBus.ref == null
	var saved_eb: EventsBus = EventsBus.ref
	EventsBus.ref = null
	seat._on_interacted(pl)
	var seated_null_eb: bool = seat.is_player_seated()
	seat.stand_up()
	var stood_null_eb: bool = not seat.is_player_seated()
	EventsBus.ref = saved_eb
	_check(seated_null_eb and stood_null_eb, "SeatInteractable aman duduk & berdiri saat EventsBus.ref == null")

	# 5) Auto-release jika player keluar dari state Locked secara eksternal
	seat._on_interacted(pl)
	pl.state_machine.transition_to(&"Idle")
	seat._process(0.1)
	_check(not seat.is_player_seated() and seat.prompt_key == "prompt_sit", "SeatInteractable auto-release saat occupant keluar dari state Locked")
	pl._is_sitting = false

	# 6) Auto-release jika player terteleportasi jauh (> 28 px)
	seat._on_interacted(pl)
	pl.global_position = seat.global_position + Vector2(90.0, 0.0)
	seat._process(0.1)
	_check(not seat.is_player_seated() and seat.prompt_key == "prompt_sit", "SeatInteractable auto-release saat occupant menjauh > 28 px")
	pl.end_sitting(pl.global_position)

	# 7) _exit_tree() saat pemain masih duduk membuka kunci player tanpa memindahkannya
	seat._on_interacted(pl)
	_check(seat.is_player_seated() and pl._is_sitting, "Pemain duduk sebelum bangku dihapus dari tree")
	stage.remove_child(seat)
	_check(not seat.is_player_seated() and not pl._is_sitting, "SeatInteractable._exit_tree() melepas occupant & status _is_sitting")
	_check(pl.state_machine.is_in(&"Idle"), "SeatInteractable._exit_tree() mengembalikan player ke state Idle")

	seat.free()
	ui_layer.queue_free()
	stage.queue_free()


func _test_readable_prop_and_lumina_crystal() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var eb: EventsBus = EventsBus.ref
	if gs == null or eb == null:
		return
	gs.reset()
	paused = false
	gs.accept_quest(&"sq_jejak_prasasti")

	var stage: Node2D = Node2D.new()
	stage.name = "TestPropsStage"
	var pl: Player = PLAYER_SCENE.instantiate() as Player
	var ui_layer: CanvasLayer = CanvasLayer.new()
	var dlg_box: DialogueBox = DIALOGUE_SCENE.instantiate() as DialogueBox
	ui_layer.add_child(dlg_box)

	var rs1: ReadableProp = ReadableProp.new()
	rs1.configure(&"rune_lake", "Prasasti Danau", false, PackedStringArray(["Ukiran kuno tepi danau."]), "prompt_read_sign", "runestone_lake_read", 45)
	var rs2: ReadableProp = ReadableProp.new()
	rs2.configure(&"rune_meadow", "Prasasti Padang", false, PackedStringArray(["Ukiran kuno padang angin."]), "prompt_read_sign", "runestone_meadow_read", 45)

	var crystal: LuminaCrystalRig = LuminaCrystalRig.new()
	crystal.configure(true, true)

	stage.add_child(pl)
	stage.add_child(rs1)
	stage.add_child(rs2)
	stage.add_child(crystal)
	root.add_child(stage)
	root.add_child(ui_layer)

	var quest_updates: Array[int] = [0]
	var notifs: Array[String] = []
	var on_qu: Callable = func() -> void: quest_updates[0] += 1
	var on_nt: Callable = func(msg: String) -> void: notifs.append(msg)
	eb.quest_updated.connect(on_qu)
	eb.notification_requested.connect(on_nt)

	# 1) ReadableProp diblokir saat dialog terbuka atau pause
	_open_test_dialogue(dlg_box)
	rs1._on_interacted(pl)
	_check(not bool(gs.get_flag(&"runestone_lake_read", false)), "ReadableProp diblokir saat DialogueBox terbuka")
	_close_test_dialogue(dlg_box)

	paused = true
	rs1._on_interacted(pl)
	_check(not bool(gs.get_flag(&"runestone_lake_read", false)), "ReadableProp diblokir saat paused")
	paused = false

	# 2) Baca prasasti 1 -> flag via set_flag(), quest_updated terpancar
	rs1._on_interacted(pl)
	_check(bool(gs.get_flag(&"runestone_lake_read", false)), "ReadableProp menyetel discovery_flag via set_flag()")
	_check(quest_updates[0] >= 1, "ReadableProp memancarkan quest_updated")
	_close_test_dialogue(dlg_box)

	# 3) Baca prasasti 2 sambil memicu naik level + menyelesaikan sq_jejak_prasasti
	var lv_before: int = gs.level
	gs.exp = maxi(0, CombatMath.exp_to_next_level(gs.level) - 5)
	notifs.clear()
	rs2._on_interacted(pl)
	var q_entry: Dictionary = QuestDatabase.get_quest(&"sq_jejak_prasasti")
	_check(QuestDatabase.is_completed(q_entry, gs.quest_snapshot()), "sq_jejak_prasasti selesai setelah membaca 2 prasasti")
	_check(gs.level > lv_before, "EXP penemuan ReadableProp menaikkan level pemain")
	var expected_lv_msg: String = tr("msg_level_up") % gs.level
	var has_lv_notif: bool = expected_lv_msg in notifs
	_check(has_lv_notif, "ReadableProp memancarkan notifikasi level-up saat discovery_exp menaikkan level")
	var ready_prefix: String = (tr("msg_quest_ready_turnin") % "").strip_edges()
	var has_quest_ready: bool = false
	for m: String in notifs:
		if not ready_prefix.is_empty() and m.contains(ready_prefix.substr(0, mini(10, ready_prefix.length()))):
			has_quest_ready = true
	_check(has_quest_ready, "set_flag() di ReadableProp memicu notifikasi misi siap diserahkan untuk sq_jejak_prasasti")
	_close_test_dialogue(dlg_box)

	# 4) LuminaCrystalRig: blokir saat dialog terbuka & bersihkan potret sisa sebelum membuka dialog
	var dummy_tex: ImageTexture = ImageTexture.new()
	DialogueBox.pending_sheet = dummy_tex
	DialogueBox.pending_portrait_rect = Rect2(4.0, 4.0, 20.0, 20.0)
	DialogueBox.pending_activity = "membaca"

	_open_test_dialogue(dlg_box)
	crystal._on_altar_interacted(pl)
	_check(not bool(gs.get_flag(&"temple_altar_inspected", false)), "LuminaCrystalRig altar diblokir saat DialogueBox terbuka")
	_close_test_dialogue(dlg_box)

	DialogueBox.pending_sheet = dummy_tex
	DialogueBox.pending_portrait_rect = Rect2(4.0, 4.0, 20.0, 20.0)
	DialogueBox.pending_activity = "membaca"
	var qu_before_altar: int = quest_updates[0]
	var lv_before_altar: int = gs.level
	gs.exp = maxi(0, CombatMath.exp_to_next_level(gs.level) - 5)
	notifs.clear()

	crystal._on_altar_interacted(pl)
	_check(bool(gs.get_flag(&"temple_altar_inspected", false)), "LuminaCrystalRig menyetel flag temple_altar_inspected")
	_check(quest_updates[0] > qu_before_altar, "LuminaCrystalRig memancarkan quest_updated via set_flag()")
	_check(DialogueBox.pending_sheet == null and DialogueBox.pending_portrait_rect == Rect2() and DialogueBox.pending_activity.is_empty(), "LuminaCrystalRig mereset pending portrait agar tidak bocor dari NPC sebelumnya")
	_check(gs.level > lv_before_altar and (tr("msg_level_up") % gs.level) in notifs, "LuminaCrystalRig memancarkan notifikasi level-up saat 10 EXP menaikkan level")
	_close_test_dialogue(dlg_box)

	# 5) Kualitas rendah mematikan ShaderMaterial kristal & menyalakan kembali di kualitas tinggi
	crystal._on_quality_changed(false)
	_check(crystal._crystal_spr.material == null and not crystal.is_processing(), "LuminaCrystalRig melepas shader & mematikan _process di kualitas rendah")
	crystal._on_quality_changed(true)
	_check(crystal._crystal_spr.material != null, "LuminaCrystalRig memasang ulang shader shimmer di kualitas tinggi")

	eb.quest_updated.disconnect(on_qu)
	eb.notification_requested.disconnect(on_nt)
	ui_layer.queue_free()
	stage.queue_free()


func _test_npc_life_and_spot_database() -> void:
	NpcLife.clear_all()

	# 1) NpcLifeSpotDatabase guard array kosong & kapasitas negatif
	var sp_empty_ap: Dictionary = {"id": "e1", "approach": [], "door": Vector2(12.0, 34.0)}
	var sp_empty_sl: Dictionary = {"id": "e2", "slots": [], "door": Vector2(56.0, 78.0)}
	var sp_neg_cap: Dictionary = {"id": "e3", "capacity": -7}
	_check(NpcLifeSpotDatabase.stand_point(sp_empty_ap, 0) == Vector2(12.0, 34.0), "stand_point aman saat array approach kosong")
	_check(NpcLifeSpotDatabase.stand_point(sp_empty_sl, 2) == Vector2(56.0, 78.0), "stand_point aman saat array slots kosong")
	_check(NpcLifeSpotDatabase.slot_count(sp_neg_cap) == 0, "slot_count mengembalikan 0 untuk capacity negatif")

	# 2) NpcLife.reserve menolak npc_id == 0 & release_all_for_npc membersihkan lintas peta
	var spot_a: Dictionary = {"id": "bench_a", "slots": [Vector2(10.0, 10.0), Vector2(20.0, 10.0)]}
	var spot_b: Dictionary = {"id": "stall_b", "slots": [Vector2(40.0, 40.0)]}
	_check(not NpcLife.reserve("village", spot_a, 0, 0), "NpcLife.reserve menolak npc_id == 0")
	_check(NpcLife.free_slot("village", spot_a) == 0, "Slot tetap kosong setelah penolakan npc_id == 0")

	_check(NpcLife.reserve("village", spot_a, 0, 42), "NPC 42 memesan slot 0 di village")
	_check(NpcLife.reserve("village", spot_a, 1, 99), "NPC 99 memesan slot 1 di village")
	_check(NpcLife.reserve("kpasar", spot_b, 0, 42), "NPC 42 memesan slot 0 di kpasar")

	var released: int = NpcLife.release_all_for_npc(42)
	_check(released == 2, "release_all_for_npc(42) melepas 2 reservasi lintas peta (got %d)" % released)
	_check(NpcLife.occupants("village", spot_a) == 1, "Reservasi NPC 99 tidak terganggu oleh release_all_for_npc(42)")
	_check(NpcLife.occupants("kpasar", spot_b) == 0, "Slot kpasar milik NPC 42 kembali kosong")
	_check(NpcLife.release_all_for_npc(0) == 0, "release_all_for_npc(0) mengembalikan 0")

	# 3) rise() dan satisfy() mengabaikan delta jam <= 0
	var life: NpcLife = NpcLife.new()
	var before_needs: Dictionary = life.needs.duplicate()
	life.rise(-5.0)
	life.rise(0.0)
	_check(life.needs == before_needs, "NpcLife.rise mengabaikan hours <= 0")
	life.satisfy({"hunger": 0.5, "energy": 0.5, "social": 0.5}, -2.0, true)
	life.satisfy({"hunger": 0.5}, 0.0, false)
	_check(life.needs == before_needs, "NpcLife.satisfy mengabaikan hours <= 0")
	life.rise(2.0)
	_check(float(life.needs["hunger"]) > float(before_needs["hunger"]), "NpcLife.rise menaikkan kebutuhan saat hours > 0")

	# 4) choose_shelter menghormati jam buka bila hour diberikan (termasuk lewat choose_rain_spot)
	NpcLife.clear_all()
	var closed_sh: Dictionary = {
		"id": "day_stall_shelter",
		"kind": "stall",
		"shelter": true,
		"open": Vector2(8.0, 17.0),
		"slots": [Vector2(10.0, 0.0)],
	}
	var open_sh: Dictionary = {
		"id": "inn_shelter",
		"kind": "inn",
		"shelter": true,
		"slots": [Vector2(120.0, 0.0)],
	}
	var pick_night: Dictionary = NpcLife.choose_shelter("test_rain", [closed_sh, open_sh], Vector2.ZERO, {}, 50.0, 22.0)
	_check(str((pick_night.get("spot", {}) as Dictionary).get("id", "")) == "inn_shelter", "choose_shelter melewati shelter tutup pada pukul 22.00")

	var pick_compat: Dictionary = NpcLife.choose_shelter("test_rain", [closed_sh, open_sh], Vector2.ZERO, {}, 50.0)
	_check(str((pick_compat.get("spot", {}) as Dictionary).get("id", "")) == "day_stall_shelter", "choose_shelter 5 argumen tetap kompatibel ke belakang")

	var pick_rain: Dictionary = NpcLife.choose_rain_spot("test_rain", [closed_sh, open_sh], Vector2.ZERO, 22.0, {}, 50.0, &"go_home", 0.2)
	_check(str((pick_rain.get("spot", {}) as Dictionary).get("id", "")) == "inn_shelter", "choose_rain_spot meneruskan parameter jam ke choose_shelter")

	NpcLife.clear_all()


func _test_campfire_rig_and_ambient_animal() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var eb: EventsBus = EventsBus.ref
	if gs == null or eb == null:
		return
	gs.reset()
	paused = false

	var stage: Node2D = Node2D.new()
	stage.name = "TestCampfireAnimalStage"
	var pl: Player = PLAYER_SCENE.instantiate() as Player
	var ui_layer: CanvasLayer = CanvasLayer.new()
	var dlg_box: DialogueBox = DIALOGUE_SCENE.instantiate() as DialogueBox
	ui_layer.add_child(dlg_box)

	var cf: CampfireRig = CampfireRig.new()
	var animal: AmbientAnimal = ANIMAL_SCENE.instantiate() as AmbientAnimal
	animal.species = "rabbit"

	stage.add_child(pl)
	stage.add_child(cf)
	stage.add_child(animal)
	root.add_child(stage)
	root.add_child(ui_layer)

	# 1) CampfireRig low-quality toggle tetap mempertahankan CookingSpot
	var cook_spot: Node = cf.get_node_or_null("CookingSpot")
	_check(cook_spot != null, "CampfireRig memasang CookingSpot")
	cf._on_screen_entered()
	eb.visual_quality_changed.emit(true)
	_check(cf._light.enabled and cf._embers.emitting and cf._smoke.emitting and cf.is_processing(), "CampfireRig FX aktif penuh di kualitas tinggi saat di layar")

	eb.visual_quality_changed.emit(false)
	_check(not cf._light.enabled and not cf._embers.emitting and not cf._smoke.emitting and not cf.is_processing(), "CampfireRig mematikan cahaya/partikel/_process di kualitas hemat")
	_check(is_instance_valid(cf.get_node_or_null("CookingSpot")), "CookingSpot tetap ada & interaktif di kualitas hemat")

	eb.visual_quality_changed.emit(true)
	_check(cf._light.enabled and cf._embers.emitting and cf._smoke.emitting, "CampfireRig menyalakan kembali FX saat kualitas kembali tinggi")

	# 2) AmbientAnimal.pet_animal diblokir saat dialog/pause & memulihkan HP/STA aman di headless
	gs.hp = gs.total_max_hp() - 5
	gs.stamina = gs.max_stamina - 30.0
	var hp_start: int = gs.hp
	var sta_start: float = gs.stamina

	_open_test_dialogue(dlg_box)
	animal.pet_animal(pl)
	_check(gs.hp == hp_start and is_equal_approx(gs.stamina, sta_start) and animal._pet_pause == 0.0, "AmbientAnimal.pet_animal diblokir saat DialogueBox terbuka")
	_close_test_dialogue(dlg_box)

	paused = true
	animal.pet_animal(pl)
	_check(gs.hp == hp_start and is_equal_approx(gs.stamina, sta_start) and animal._pet_pause == 0.0, "AmbientAnimal.pet_animal diblokir saat SceneTree paused")
	paused = false

	animal.pet_animal(pl)
	_check(gs.hp == hp_start + 2, "Mengelus satwa memulihkan +2 HP (got %d vs %d)" % [gs.hp, hp_start + 2])
	_check(is_equal_approx(gs.stamina, sta_start + 14.0), "Mengelus satwa memulihkan +14 STA")
	_check(animal._pet_pause > 0.0, "Satwa berhenti sejenak untuk reaksi senang saat dielus")

	ui_layer.queue_free()
	stage.queue_free()
