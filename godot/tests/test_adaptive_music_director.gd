extends SceneTree
## Suite uji cepat headless untuk Adaptive Music Director (komposisi dinamika musik ala Genshin Impact):
## 1) Hierarki keras/pelan & LowPass deterministik di AudioService.compute_music_dynamics()
## 2) Lapisan overlay (Pause muffled, Dialog hangat, Region Discovery Swell, Fanfare micro-duck, Stillness)
## 3) Integrasi runtime AudioService.ref (DSP bus Music/Ambience, Bos Fase 1->2->Hening, bangun pindah peta, aman Dummy)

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
		print_rich("[color=red]ADAPTIVE_MUSIC FAIL: %s[/color]" % msg)


func _run_all() -> void:
	_test_dynamics_hierarchy()
	_test_overlays_and_micro_dynamics()
	await _test_runtime_director_and_bus_dsp()

	print_rich("[b]Adaptive Music Director Summary: %d sections, %d passed, %d failed[/b]" % [_sections, _passed, _failed])
	_finished = true
	quit(0 if (_failed == 0 and _sections == 3) else 1)


# =========================================================================
# 1. HIERARKI KERAS / SEDANG / PELAN / HENING (GENSHIN CURVE)
# =========================================================================
func _test_dynamics_hierarchy() -> void:
	var boss_p2: Dictionary = AudioService.compute_music_dynamics({
		"is_boss": true,
		"is_boss_phase2": true,
	})
	var boss_p1: Dictionary = AudioService.compute_music_dynamics({
		"is_boss": true,
		"is_boss_phase2": false,
	})
	var combat_intense: Dictionary = AudioService.compute_music_dynamics({
		"is_combat": true,
		"combat_count": 3,
	})
	var combat_low_hp: Dictionary = AudioService.compute_music_dynamics({
		"is_combat": true,
		"combat_count": 1,
		"low_hp": true,
	})
	var combat_norm: Dictionary = AudioService.compute_music_dynamics({
		"is_combat": true,
		"combat_count": 1,
	})
	var title: Dictionary = AudioService.compute_music_dynamics({
		"is_title": true,
	})
	var town_day: Dictionary = AudioService.compute_music_dynamics({
		"region_bgm_id": &"village",
		"world_hour": 11.0,
	})
	var wild_day: Dictionary = AudioService.compute_music_dynamics({
		"region_bgm_id": &"meadow",
		"world_hour": 11.0,
	})
	var sunset: Dictionary = AudioService.compute_music_dynamics({
		"region_bgm_id": &"meadow",
		"world_hour": 17.5,
	})
	var indoor: Dictionary = AudioService.compute_music_dynamics({
		"region_bgm_id": &"indoor",
		"is_indoor": true,
		"world_hour": 12.0,
	})
	var cave: Dictionary = AudioService.compute_music_dynamics({
		"region_bgm_id": &"deepwood",
		"is_dark_cave": true,
		"world_hour": 12.0,
	})
	var night: Dictionary = AudioService.compute_music_dynamics({
		"region_bgm_id": &"village",
		"world_hour": 22.0,
	})
	var rain_wild: Dictionary = AudioService.compute_music_dynamics({
		"region_bgm_id": &"forest",
		"world_hour": 12.0,
		"is_rain": true,
	})
	var deepwood_day: Dictionary = AudioService.compute_music_dynamics({
		"region_bgm_id": &"deepwood",
		"world_hour": 12.0,
	})
	var rest: Dictionary = AudioService.compute_music_dynamics({
		"is_breathing_rest": true,
		"region_bgm_id": &"meadow",
		"world_hour": 12.0,
	})

	_assert(boss_p2["mood"] == &"boss_phase2", "Mood Bos Fase 2 tepat")
	_assert(float(boss_p2["music_db"]) <= 0.5, "Puncak Bos Fase 2 tidak clipping (<= 0.5 dB)")
	_assert(float(boss_p2["pitch"]) > 1.01, "Bos Fase 2 sedikit mempercepat tempo/pitch")
	_assert(float(boss_p2["music_db"]) > float(boss_p1["music_db"]), "Bos Fase 2 lebih keras dari Fase 1")
	_assert(float(boss_p1["music_db"]) > float(combat_norm["music_db"]), "Bos Fase 1 lebih keras dari tempur 1 musuh")
	_assert(combat_intense["mood"] == &"combat_intense", "2+ musuh memicu combat_intense")
	_assert(combat_low_hp["mood"] == &"combat_intense", "HP <= 30% saat tempur memicu combat_intense")
	_assert(float(combat_intense["music_db"]) > float(combat_norm["music_db"]), "Tempur intens lebih keras dari tempur normal")
	_assert(float(combat_norm["music_db"]) > float(town_day["music_db"]), "Tempur lebih keras dari desa siang")
	_assert(float(title["music_db"]) > float(town_day["music_db"]), "Layar judul lebih megah dari desa siang")
	_assert(float(town_day["music_db"]) > float(wild_day["music_db"]), "Desa siang lebih hangat-keras dari padang terbuka")
	_assert(float(wild_day["music_db"]) > float(sunset["music_db"]), "Senja lebih lembut dari siang terbuka")
	_assert(float(sunset["cutoff_hz"]) < float(wild_day["cutoff_hz"]), "Senja menghangatkan filter LowPass")
	_assert(float(town_day["music_db"]) > float(indoor["music_db"]), "Indoor lebih intim dari desa luar")
	_assert(float(indoor["cutoff_hz"]) < 9000.0, "Indoor memakai LowPass hangat")
	_assert(float(wild_day["music_db"]) > float(deepwood_day["music_db"]), "Hutan Dalam lebih pelan dari padang")
	_assert(float(deepwood_day["cutoff_hz"]) <= 6800.0, "Hutan Dalam meredam frekuensi tinggi")
	_assert(float(indoor["music_db"]) > float(cave["music_db"]), "Gua gelap lebih sunyi dari indoor")
	_assert(float(cave["music_db"]) > float(night["music_db"]), "Malam luar paling lirih sebelum jeda hening")
	_assert(float(rain_wild["music_db"]) < float(wild_day["music_db"]) - 1.5, "Hujan luar menurunkan volume musik")
	_assert(float(rain_wild["ambience_db"]) > float(wild_day["ambience_db"]) + 1.5, "Hujan menaikkan ambience hujan")
	_assert(rest["mood"] == &"breathing_rest", "Jeda hening bernapas memakai mood breathing_rest")
	_assert(float(rest["music_db"]) <= -40.0, "Jeda hening bernapas memelankan musik sampai senyap")
	_assert(float(rest["ambience_db"]) >= 2.0, "Jeda hening mengangkat suara alam ke depan")
	_assert(float(boss_p2["ambience_db"]) <= -8.0, "Bos Fase 2 meredam ambience latar agar musik fokus")
	_sections += 1


# =========================================================================
# 2. OVERLAY MENU PAUSE, DIALOG, REGION ARRIVAL, STILLNESS, & FANFARE
# =========================================================================
func _test_overlays_and_micro_dynamics() -> void:
	var base_wild: Dictionary = AudioService.compute_music_dynamics({
		"region_bgm_id": &"forest",
		"world_hour": 12.0,
	})
	var arrival: Dictionary = AudioService.compute_music_dynamics({
		"region_bgm_id": &"forest",
		"world_hour": 12.0,
		"arrival_ratio": 1.0,
	})
	var stillness: Dictionary = AudioService.compute_music_dynamics({
		"region_bgm_id": &"forest",
		"world_hour": 12.0,
		"is_still_idle": true,
	})
	var paused_boss: Dictionary = AudioService.compute_music_dynamics({
		"is_boss": true,
		"is_boss_phase2": true,
		"is_paused": true,
	})
	var dialogue_town: Dictionary = AudioService.compute_music_dynamics({
		"region_bgm_id": &"village",
		"world_hour": 12.0,
		"is_dialogue": true,
	})
	var fanfare_town: Dictionary = AudioService.compute_music_dynamics({
		"region_bgm_id": &"village",
		"world_hour": 12.0,
		"fanfare_db": -3.8,
	})
	var fanfare_rest: Dictionary = AudioService.compute_music_dynamics({
		"is_breathing_rest": true,
		"fanfare_db": -3.8,
	})

	_assert(arrival["mood"] == &"region_arrival", "Masuk wilayah baru memicu mood region_arrival")
	_assert(float(arrival["music_db"]) > float(base_wild["music_db"]), "Region Discovery Swell menaikkan volume hangat")
	_assert(float(arrival["music_db"]) <= -1.5, "Swell kedatangan tetap lebih pelan dari klimaks bos")
	_assert(stillness["mood"] == &"stillness", "Diam >15 dtk di luar memicu mood stillness")
	_assert(float(stillness["music_db"]) < float(base_wild["music_db"]) - 1.5, "Stillness menurunkan volume musik")
	_assert(float(stillness["ambience_db"]) > float(base_wild["ambience_db"]) + 1.0, "Stillness mengangkat suara alam")
	_assert(paused_boss["mood"] == &"paused", "Menu Jeda menimpa mood menjadi paused")
	_assert(float(paused_boss["cutoff_hz"]) <= 2400.0, "Menu Jeda meredam LowPass <= 2400 Hz khas Genshin")
	_assert(float(paused_boss["music_db"]) <= -9.5, "Menu Jeda mengecilkan volume musik secara nyata")
	_assert(is_equal_approx(float(paused_boss["pitch"]), 1.0), "Menu Jeda mengembalikan pitch normal")
	_assert(dialogue_town["mood"] == &"dialogue", "Dialog memicu mood dialogue")
	_assert(float(dialogue_town["cutoff_hz"]) <= 3600.0, "Dialog menghangatkan LowPass <= 3600 Hz")
	_assert(float(fanfare_town["music_db"]) < float(AudioService.compute_music_dynamics({"region_bgm_id": &"village", "world_hour": 12.0})["music_db"]) - 3.0, "Fanfare micro-duck menurunkan dB musik")
	_assert(is_equal_approx(float(fanfare_rest["music_db"]), AudioService.BREATHING_SILENCE_DB), "Fanfare tidak mengganggu floor breathing silence")
	_sections += 1


# =========================================================================
# 3. INTEGRASI RUNTIME AUDIO SERVICE & BUS DSP EFFECTS
# =========================================================================
func _test_runtime_director_and_bus_dsp() -> void:
	var au: AudioService = AudioService.ref
	_assert(au != null, "AudioService.ref tersedia")
	if au == null:
		return

	var m_idx: int = AudioServer.get_bus_index(&"Music")
	var a_idx: int = AudioServer.get_bus_index(&"Ambience")
	_assert(m_idx != -1 and a_idx != -1, "Bus Music & Ambience ditemukan")

	var has_lpf: bool = false
	var has_m_amp: bool = false
	for i: int in AudioServer.get_bus_effect_count(m_idx):
		var fx: AudioEffect = AudioServer.get_bus_effect(m_idx, i)
		if fx is AudioEffectLowPassFilter:
			has_lpf = true
		elif fx is AudioEffectAmplify:
			has_m_amp = true
	var has_a_amp: bool = false
	for i: int in AudioServer.get_bus_effect_count(a_idx):
		if AudioServer.get_bus_effect(a_idx, i) is AudioEffectAmplify:
			has_a_amp = true
	_assert(has_lpf and has_m_amp, "Bus Music memasang AudioEffectLowPassFilter + AudioEffectAmplify")
	_assert(has_a_amp, "Bus Ambience memasang AudioEffectAmplify")

	au.set_title_mode(false, 0.05)
	if EventsBus.ref != null:
		# Bos Fase 1 -> Bos Fase 2 -> Kemenangan Bos (breathing rest)
		EventsBus.ref.boss_hp_changed.emit("Raja Bandit", 100, 100, true)
		_assert(au.get_music_mood() == &"boss_phase1", "Runtime: Bos HP 100% -> boss_phase1")
		EventsBus.ref.boss_hp_changed.emit("Raja Bandit", 40, 100, true)
		_assert(au.get_music_mood() == &"boss_phase2", "Runtime: Bos HP 40% -> boss_phase2")
		EventsBus.ref.boss_hp_changed.emit("Raja Bandit", 0, 100, false)
		_assert(au.is_in_breathing_rest(), "Runtime: Bos kalah masuk jeda hening bernapas pasca-bos")
		_assert(au.get_music_mood() == &"breathing_rest", "Runtime: Mood pasca-bos = breathing_rest")

		# Pindah ke wilayah baru membangunkan musik + region_arrival swell
		if GameStateStore.ref != null:
			GameStateStore.ref.world_hour = 11.0
			GameStateStore.ref.is_indoor = false
			GameStateStore.ref.is_dark_cave = false
		EventsBus.ref.map_changed.emit("res://maps/forest.tscn", &"default")
		_assert(not au.is_in_breathing_rest(), "Runtime: Pindah wilayah membangunkan dari jeda hening")
		_assert(au.get_music_mood() == &"region_arrival", "Runtime: Tiba di Hutan Lumina memicu region_arrival swell")

	# Kompatibilitas duck dialog tetap terjaga
	au.set_music_duck(true, 0.0)
	_assert(is_equal_approx(au.music_target_db(), AudioService.MUSIC_DUCK_DB), "Kompatibilitas music_target_db() saat dialog tetap -4.5 dB")
	_assert(au.get_music_mood() == &"dialogue", "Dialog runtime langsung beralih ke mood dialogue")
	au.set_music_duck(false, 0.0)
	_assert(is_equal_approx(au.music_target_db(), 0.0), "music_target_db() pulih ke 0.0 dB setelah dialog")

	# Fanfare SFX aman di driver Dummy
	au.play_sfx_id(&"level_up")
	await process_frame
	_assert(au.get_dynamic_music_cutoff_hz() >= 1800.0, "Cutoff dinamis berada dalam rentang valid")
	_sections += 1
