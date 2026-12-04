extends SceneTree
## Suite pengujian otomatis headless untuk Temuan R13:
## Persistensi cooldown & respawn Micro-POI dan properti lingkungan berbasis play_time_sec
## (MiningNode 90 dtk, camp_rest 45 dtk, herb 45 dtk, well 18 dtk, fountain 20 dtk, wood_chop 30 dtk)
## lintas pindah peta, save/load penuh, kompatibilitas save lama, dan pembersihan otomatis saat kedaluwarsa.

var _passed: int = 0
var _failed: int = 0
var _sections: int = 0
var _started: bool = false
var _finished: bool = false


func _process(_delta: float) -> bool:
	if _finished:
		return true
	if not _started:
		_started = true
		call_deferred(&"_run_all")
	return false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]R13_COOLDOWN FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await _test_map_transition_persistence()
	await _test_save_load_and_backward_compat()
	await _test_expiration_and_cleanup()

	print_rich("[b]R13 World Cooldown Persistence Summary: %d sections, %d passed, %d failed[/b]" % [_sections, _passed, _failed])
	_finished = true
	quit(0 if (_failed == 0 and _sections == 3) else 1)


# =========================================================================
# 1. PERSISTENSI LINTAS PINDAH PETA (UNLOAD & RELOAD CHUNK NYATA)
# =========================================================================
func _test_map_transition_persistence() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "GameStateStore siap untuk tes R13 pindah peta")
	if gs == null:
		return

	gs.reset()
	gs.play_time_sec = 50.0

	# 1a) Muat Puncak Beku nyata (memiliki TravelCamp + MiningNode via WorldSecretsSpawner)
	var snow_ps: PackedScene = ResourceLoader.load("res://maps/snow.tscn") as PackedScene
	var dw_ps: PackedScene = ResourceLoader.load("res://maps/deepwood.tscn") as PackedScene
	_assert(snow_ps != null and dw_ps != null, "snow.tscn & deepwood.tscn termuat")
	if snow_ps == null or dw_ps == null:
		return

	var snow1: Node2D = snow_ps.instantiate() as Node2D
	WorldSecretsSpawner.attach_to_region(snow1, &"snow")
	root.add_child(snow1)
	await process_frame

	var ys_snow1: Node = snow1.get_node_or_null("YSorted")
	var vein1: MiningNode = null
	for ch: Node in ys_snow1.get_children():
		if ch is MiningNode:
			vein1 = ch as MiningNode
			break
	var camp1: WorldPropInteractable = ys_snow1.get_node_or_null("TravelCamp_snow_climber_camp/CampRestBench/EnvInteractable") as WorldPropInteractable
	_assert(vein1 != null and not vein1.node_id.is_empty(), "MiningNode nyata ditemukan di snow.tscn dengan node_id stabil")
	_assert(camp1 != null and camp1.prop_id == "camp_snow_climber_camp", "TravelCamp camp_rest nyata ditemukan dengan prop_id stabil")

	var vein_id: String = vein1.node_id if vein1 != null else ""
	var camp_id: String = camp1.prop_id if camp1 != null else ""

	# Tambang urat & istirahat di kemah
	var mine_res: Dictionary = vein1.mine_hit(vein1.hits_remaining())
	_assert(bool(mine_res.get("depleted", false)) and vein1.is_depleted(), "Urat tambang di snow.tscn berhasil ditambang sampai habis")
	_assert(gs.world_cooldowns.has(vein_id), "Deadline urat tambang tersimpan di gs.world_cooldowns")
	_assert(absf(gs.get_world_cooldown_remaining(vein_id) - MiningNode.REGEN_SECONDS) < 0.5, "Sisa timer urat ~90 dtk setelah ditambang")

	gs.hp = 40
	var camp_res: StringName = camp1.trigger_env_action(null)
	_assert(camp_res == &"camp_rested", "Istirahat pertama di kemah Puncak Beku berhasil")
	_assert(gs.world_cooldowns.has(camp_id), "Deadline camp_rest tersimpan di gs.world_cooldowns")
	_assert(camp1.get_prompt_text().contains("Bara"), "Prompt camp_rest berubah saat cooldown")

	# 1b) Muat Hutan Dalam nyata untuk Rumpun Herba liar
	var dw1: Node2D = dw_ps.instantiate() as Node2D
	WorldSecretsSpawner.attach_to_region(dw1, &"deepwood")
	root.add_child(dw1)
	await process_frame

	var ys_dw1: Node = dw1.get_node_or_null("YSorted")
	var herb1: WorldPropInteractable = null
	for ch: Node in ys_dw1.get_children():
		if String(ch.name).begins_with("WildForage_"):
			herb1 = ch.get_node_or_null("EnvInteractable") as WorldPropInteractable
			if herb1 != null:
				break
	_assert(herb1 != null and herb1.prop_id.begins_with("wild_forage_"), "WildForage herb nyata ditemukan di deepwood.tscn")
	var herb_id: String = herb1.prop_id if herb1 != null else ""
	var herb_node_name: String = String(herb1.get_parent().name) if herb1 != null else ""

	var herb_res: StringName = herb1.trigger_env_action(null)
	_assert(herb_res == &"herb_picked", "Petik herba pertama di Hutan Dalam berhasil")
	_assert(gs.world_cooldowns.has(herb_id), "Deadline herba tersimpan di gs.world_cooldowns")

	# Simulasikan pemain pindah peta (buang chunk lama, maju waktu 18 detik, muat ulang chunk!)
	snow1.queue_free()
	dw1.queue_free()
	await process_frame
	gs.play_time_sec += 18.0

	var snow2: Node2D = snow_ps.instantiate() as Node2D
	WorldSecretsSpawner.attach_to_region(snow2, &"snow")
	root.add_child(snow2)
	var dw2: Node2D = dw_ps.instantiate() as Node2D
	WorldSecretsSpawner.attach_to_region(dw2, &"deepwood")
	root.add_child(dw2)
	await process_frame

	var ys_snow2: Node = snow2.get_node_or_null("YSorted")
	var vein2: MiningNode = ys_snow2.get_node_or_null("MiningNode_%s" % vein_id) as MiningNode
	var camp2: WorldPropInteractable = ys_snow2.get_node_or_null("TravelCamp_snow_climber_camp/CampRestBench/EnvInteractable") as WorldPropInteractable
	var ys_dw2: Node = dw2.get_node_or_null("YSorted")
	var herb2_holder: Node2D = ys_dw2.get_node_or_null(herb_node_name) as Node2D
	var herb2: WorldPropInteractable = herb2_holder.get_node_or_null("EnvInteractable") as WorldPropInteractable if herb2_holder != null else null

	_assert(vein2 != null and vein2.is_depleted() and vein2.hits_remaining() == 0, "Setelah pindah peta, MiningNode tetap depleted (tidak bisa spam tambang)")
	_assert(vein2 != null and absf(vein2.get_regen_remaining() - 72.0) < 1.0, "Sisa regenerasi MiningNode akurat (~72 dtk, got %.1f)" % (vein2.get_regen_remaining() if vein2 != null else -1.0))
	if vein2 != null:
		var acc2: Sprite2D = vein2.get_node_or_null("VeinAccent") as Sprite2D
		var rock2: Sprite2D = vein2.get_node_or_null("RockSprite") as Sprite2D
		var int2: Interactable = vein2.get_node_or_null("MineInteractable") as Interactable
		_assert(acc2 != null and not acc2.visible, "Visual VeinAccent tetap tersembunyi saat depleted pasca reload")
		_assert(rock2 != null and rock2.modulate.r < 0.75, "Visual RockSprite tetap redup saat depleted pasca reload")
		_assert(int2 != null and int2.prompt_key == "prompt_mine_depleted", "Prompt MiningNode tetap prompt_mine_depleted pasca reload")
		_assert(not bool(vein2.mine_hit(1).get("ok", true)), "MiningNode pasca reload menolak tambang ulang")

	_assert(camp2 != null and absf(camp2.get_cooldown_remaining() - 27.0) < 1.0, "Setelah pindah peta, camp_rest tetap cooldown (~27 dtk)")
	_assert(camp2 != null and camp2.trigger_env_action(null) == &"cooldown", "camp_rest pasca reload menolak istirahat ulang")
	_assert(camp2 != null and camp2.get_prompt_text().contains("Bara"), "Prompt camp_rest tetap menunjukkan cooldown pasca reload")

	_assert(herb2 != null and absf(herb2.get_cooldown_remaining() - 27.0) < 1.0, "Setelah pindah peta, rumpun herba tetap cooldown (~27 dtk)")
	_assert(herb2 != null and herb2.trigger_env_action(null) == &"cooldown", "Rumpun herba pasca reload menolak petik ulang")
	_assert(herb2 != null and herb2.get_prompt_text().contains("Tumbuh"), "Prompt herba tetap menunjukkan sedang tumbuh pasca reload")
	if herb2_holder != null:
		var hspr2: Sprite2D = herb2_holder.get_node_or_null("Sprite") as Sprite2D
		_assert(hspr2 != null and hspr2.modulate.r < 0.85, "Visual sprite rumpun herba tetap redup pasca reload")

	# 1c) Uji sumur, air mancur, tunggul kayu ikut persisten, sedangkan training_dummy tidak
	var host: Node2D = Node2D.new()
	root.add_child(host)
	var w1: WorldPropInteractable = WorldPropInteractable.new()
	w1.configure("well", "village_well_r13", "Sumur")
	var f1: WorldPropInteractable = WorldPropInteractable.new()
	f1.configure("fountain", "kpasar_fountain_r13", "Air Mancur")
	var c1: WorldPropInteractable = WorldPropInteractable.new()
	c1.configure("wood_chop", "kbawah_stump_r13", "Tunggul")
	var d1: WorldPropInteractable = WorldPropInteractable.new()
	d1.configure("training_dummy", "village_dummy_r13", "Boneka")
	host.add_child(w1)
	host.add_child(f1)
	host.add_child(c1)
	host.add_child(d1)
	await process_frame

	_assert(w1.trigger_env_action(null) == &"well_refreshed", "Sumur aktif pertama kali")
	_assert(f1.trigger_env_action(null) == &"fountain_wish", "Air mancur aktif pertama kali")
	_assert(c1.trigger_env_action(null) == &"wood_chopped", "Tunggul kayu aktif pertama kali")
	_assert(d1.trigger_env_action(null) == &"dummy_struck", "Boneka latih aktif pertama kali")
	_assert(gs.world_cooldowns.has("village_well_r13") and gs.world_cooldowns.has("kpasar_fountain_r13") and gs.world_cooldowns.has("kbawah_stump_r13"), "Sumur, air mancur, dan tunggul tersimpan di world_cooldowns")
	_assert(not gs.world_cooldowns.has("village_dummy_r13"), "Boneka latih (0,65 dtk) tidak mencemari world_cooldowns")

	host.queue_free()
	snow2.queue_free()
	dw2.queue_free()
	await process_frame

	var host2: Node2D = Node2D.new()
	root.add_child(host2)
	var w2: WorldPropInteractable = WorldPropInteractable.new()
	w2.configure("well", "village_well_r13", "Sumur")
	var f2: WorldPropInteractable = WorldPropInteractable.new()
	f2.configure("fountain", "kpasar_fountain_r13", "Air Mancur")
	var c2: WorldPropInteractable = WorldPropInteractable.new()
	c2.configure("wood_chop", "kbawah_stump_r13", "Tunggul")
	host2.add_child(w2)
	host2.add_child(f2)
	host2.add_child(c2)
	await process_frame

	_assert(w2.trigger_env_action(null) == &"cooldown", "Sumur tetap cooldown setelah reload")
	_assert(f2.trigger_env_action(null) == &"cooldown", "Air mancur tetap cooldown setelah reload")
	_assert(c2.trigger_env_action(null) == &"cooldown", "Tunggul kayu tetap cooldown setelah reload")

	host2.queue_free()
	await process_frame
	_sections += 1


# =========================================================================
# 2. SAVE / LOAD PENUH DI TENGAH COOLDOWN & KOMPATIBILITAS SAVE LAMA
# =========================================================================
func _test_save_load_and_backward_compat() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	_assert(gs != null and sv != null, "Autoload GameStateStore & SaveService siap")
	if gs == null or sv == null:
		return

	var test_dir: String = "user://test_r13_saves"
	sv.delete_slot(96, test_dir)
	gs.reset()
	gs.play_time_sec = 200.0
	gs.set_world_cooldown("cave_ore_1", 90.0)
	gs.set_world_cooldown("camp_deepwood_east", 45.0)
	gs.set_world_cooldown("wild_forage_deepwood_1", 45.0)
	# Sisipkan 1 kunci yang sudah kedaluwarsa untuk memastikan pruning otomatis saat to_dict()
	gs.world_cooldowns["expired_dummy_key"] = 150.0

	# Maju 20 detik sebelum menyimpan -> sisa vein 70 dtk, camp/herb 25 dtk
	gs.play_time_sec = 220.0
	_assert(sv.save_slot(96, test_dir), "Save slot 96 di tengah cooldown berhasil")
	_assert(not gs.world_cooldowns.has("expired_dummy_key"), "to_dict() memangkas deadline yang sudah kedaluwarsa")

	# Reset penuh lalu load kembali
	gs.reset()
	_assert(gs.world_cooldowns.is_empty(), "gs.reset() mengosongkan world_cooldowns")
	_assert(sv.load_slot(96, test_dir), "Load slot 96 berhasil")
	_assert(absf(gs.play_time_sec - 220.0) < 0.05, "play_time_sec pulih akurat ke 220.0 dtk")
	_assert(absf(gs.get_world_cooldown_remaining("cave_ore_1") - 70.0) < 0.5, "Sisa cooldown cave_ore_1 pulih ~70 dtk setelah save/load")
	_assert(absf(gs.get_world_cooldown_remaining("camp_deepwood_east") - 25.0) < 0.5, "Sisa cooldown camp_rest pulih ~25 dtk setelah save/load")
	_assert(absf(gs.get_world_cooldown_remaining("wild_forage_deepwood_1") - 25.0) < 0.5, "Sisa cooldown herba pulih ~25 dtk setelah save/load")
	_assert(not gs.world_cooldowns.has("expired_dummy_key"), "Kunci kedaluwarsa tidak muncul kembali setelah load")

	# Pasang node baru pasca load -> harus langsung mewarisi cooldown
	var host: Node2D = Node2D.new()
	root.add_child(host)
	var mn: MiningNode = MiningNode.new()
	mn.configure("cave_ore_1", "ore", "rock")
	host.add_child(mn)
	var camp: WorldPropInteractable = WorldPropInteractable.new()
	camp.configure("camp_rest", "camp_deepwood_east", "Kemah Hutan Dalam")
	host.add_child(camp)
	var herb_holder: Node2D = Node2D.new()
	var hspr: Sprite2D = Sprite2D.new()
	hspr.name = "Sprite"
	herb_holder.add_child(hspr)
	var herb: WorldPropInteractable = WorldPropInteractable.new()
	herb.configure("herb", "wild_forage_deepwood_1", "Rumpun Herba")
	herb_holder.add_child(herb)
	host.add_child(herb_holder)
	await process_frame

	_assert(mn.is_depleted() and absf(mn.get_regen_remaining() - 70.0) < 1.0, "MiningNode pasca save/load langsung depleted dengan sisa ~70 dtk")
	_assert(camp.trigger_env_action(null) == &"cooldown" and absf(camp.get_cooldown_remaining() - 25.0) < 1.0, "camp_rest pasca save/load langsung cooldown ~25 dtk")
	_assert(herb.trigger_env_action(null) == &"cooldown" and hspr.modulate.r < 0.85, "Herba pasca save/load langsung cooldown & sprite redup")

	# Uji backward-compatibility: save lama tanpa field "world_cooldowns"
	var legacy_dict: Dictionary = gs.to_dict()
	legacy_dict.erase("world_cooldowns")
	gs.from_dict(legacy_dict)
	_assert(gs.world_cooldowns.is_empty(), "from_dict() aman untuk save lama tanpa key world_cooldowns")

	host.queue_free()
	sv.delete_slot(96, test_dir)
	await process_frame
	_sections += 1


# =========================================================================
# 3. KEDALUWARSA OTOMATIS, PULIH VISUAL, & PEMBERSIHAN STATE
# =========================================================================
func _test_expiration_and_cleanup() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "GameStateStore siap untuk tes kedaluwarsa R13")
	if gs == null:
		return

	gs.reset()
	gs.play_time_sec = 300.0

	var host: Node2D = Node2D.new()
	root.add_child(host)

	var mn: MiningNode = MiningNode.new()
	mn.configure("exp_ore_1", "crystal", "moss")
	host.add_child(mn)

	var herb_holder: Node2D = Node2D.new()
	var hspr: Sprite2D = Sprite2D.new()
	hspr.name = "Sprite"
	herb_holder.add_child(hspr)
	var herb: WorldPropInteractable = WorldPropInteractable.new()
	herb.configure("herb", "wild_forage_exp_1", "Rumpun Herba")
	herb_holder.add_child(herb)
	host.add_child(herb_holder)
	await process_frame

	mn.mine_hit(mn.hits_remaining())
	herb.trigger_env_action(null)
	_assert(gs.world_cooldowns.has("exp_ore_1") and gs.world_cooldowns.has("wild_forage_exp_1"), "Kedua deadline aktif tercatat di world_cooldowns")

	# Maju waktu dunia 50 detik -> herba (45 dtk) sudah habis, urat (90 dtk) masih sisa 40 dtk!
	gs.play_time_sec += 50.0
	herb._process(0.016)
	mn._process(0.016)

	_assert(is_equal_approx(herb.get_cooldown_remaining(), 0.0), "Herba pulih otomatis begitu play_time_sec melewati 45 dtk")
	_assert(hspr.modulate.is_equal_approx(Color.WHITE), "Warna sprite herba kembali cerah (Color.WHITE) saat pulih")
	_assert(not gs.world_cooldowns.has("wild_forage_exp_1"), "Deadline herba terhapus dari gs.world_cooldowns setelah lewat")
	_assert(mn.is_depleted() and absf(mn.get_regen_remaining() - 40.0) < 1.0, "Urat tambang masih depleted dengan sisa ~40 dtk")

	# Maju 45 detik lagi -> urat tambang (90 dtk) ikut pulih dan dibersihkan
	gs.play_time_sec += 45.0
	mn._process(0.016)
	_assert(not mn.is_depleted() and mn.hits_remaining() == mn.max_hits, "Urat tambang respawn otomatis saat melewati 90 dtk")
	var acc: Sprite2D = mn.get_node_or_null("VeinAccent") as Sprite2D
	var rock: Sprite2D = mn.get_node_or_null("RockSprite") as Sprite2D
	_assert(acc != null and acc.visible and rock != null and rock.modulate.is_equal_approx(Color.WHITE), "Visual VeinAccent & RockSprite kembali utuh saat respawn")
	_assert(not gs.world_cooldowns.has("exp_ore_1"), "Deadline urat tambang terhapus dari gs.world_cooldowns setelah respawn")

	# Pastikan node baru yang dibuat setelah deadline lewat langsung segar
	gs.set_world_cooldown("stale_ore_check", 10.0)
	gs.play_time_sec += 15.0
	var mn_fresh: MiningNode = MiningNode.new()
	mn_fresh.configure("stale_ore_check", "ore", "rock")
	host.add_child(mn_fresh)
	await process_frame
	_assert(not mn_fresh.is_depleted() and not gs.world_cooldowns.has("stale_ore_check"), "Node baru pasca kedaluwarsa muncul segar dan menghapus deadline usang")

	host.queue_free()
	await process_frame
	_sections += 1
