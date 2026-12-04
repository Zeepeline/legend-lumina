extends SceneTree
## Suite pengujian otomatis headless untuk T-37 (Siklus 8):
## 1) 6 arketipe voice blip JRPG x 3 variasi di AudioService + 0 playback leak di driver Dummy
## 2) Klasifikasi deterministik DialogueBox.voice_profile_for_speaker() + warna aksen kontras
## 3) BGM Ducking (-4.5 dB saat dialog terbuka, pulih 0.0 dB saat tutup / exit_tree)
## 4) 0 kebocoran sinyal pada DialogueBox & InnEveningGathering + LuminaCrystalRig 15 FPS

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
		print_rich("[color=red]VOICE_DUCK FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await _test_voice_bank_and_dummy_safety()
	_test_speaker_classification_and_colors()
	await _test_bgm_ducking_and_signal_cleanup()

	print_rich("[b]T-37 Dialogue Voice & BGM Duck Summary: %d sections, %d passed, %d failed[/b]" % [_sections, _passed, _failed])
	_finished = true
	quit(0 if (_failed == 0 and _sections == 3) else 1)


# =========================================================================
# 1. 6 ARKETIPE VOICE BLIP x 3 VARIASI & AMAN DRIVER DUMMY
# =========================================================================
func _test_voice_bank_and_dummy_safety() -> void:
	var au: AudioService = AudioService.ref
	_assert(au != null, "AudioService.ref siap untuk tes T-37")
	if au == null:
		return

	var profiles: Array[StringName] = au.get_voice_profiles()
	_assert(profiles.size() == 6, "AudioService menyediakan tepat 6 profil suara JRPG (got %d)" % profiles.size())

	var bank: Dictionary = au.get("_sfx_bank") as Dictionary
	_assert(bank.has(&"talk"), "Kunci legacy &'talk' tetap dipertahankan")
	for prof: StringName in profiles:
		_assert(bank.has(prof), "Profil '%s' terdaftar di _sfx_bank" % String(prof))
		var rnd: AudioStreamRandomizer = bank.get(prof, null) as AudioStreamRandomizer
		_assert(rnd != null and rnd.streams_count == 3, "Profil '%s' memakai AudioStreamRandomizer 3 variasi" % String(prof))
		au.play_talk_blip(prof, -12.0)

	# Pastikan 0 AudioStreamPlayer playing di driver Dummy (Aturan 6 AGENTS.md)
	if AudioServer.get_driver_name() == "Dummy":
		var pool: Array = au.get("_sfx_pool") as Array
		var any_playing: bool = false
		for p_var: Variant in pool:
			var p: AudioStreamPlayer = p_var as AudioStreamPlayer
			if p != null and p.playing:
				any_playing = true
		_assert(not any_playing, "0 playback leak di _sfx_pool pada driver Dummy")

	await process_frame
	_sections += 1


# =========================================================================
# 2. KLASIFIKASI PEMBICARA & WARNA AKSEN KONTRAS
# =========================================================================
func _test_speaker_classification_and_colors() -> void:
	_assert(DialogueBox.voice_profile_for_speaker("npc_elder", "Tetua Bram") == &"talk_elder", "Tetua Bram -> talk_elder")
	_assert(DialogueBox.voice_profile_for_speaker("npc_hermit", "Pertapa Sura") == &"talk_elder", "Pertapa Sura -> talk_elder")
	_assert(DialogueBox.voice_profile_for_speaker("npc_lina_name", "Lina") == &"talk_youth", "Lina -> talk_youth")
	_assert(DialogueBox.voice_profile_for_speaker("npc_murid_akademi", "Murid Akademi") == &"talk_youth", "Murid Akademi -> talk_youth")
	_assert(DialogueBox.voice_profile_for_speaker("npc_baker", "Ibu Mila") == &"talk_warm", "Ibu Mila -> talk_warm")
	_assert(DialogueBox.voice_profile_for_speaker("npc_lestari", "Guru Lestari") == &"talk_warm", "Guru Lestari -> talk_warm")
	_assert(DialogueBox.voice_profile_for_speaker("npc_guard_captain", "Kapten Bratasena") == &"talk_guard", "Kapten Bratasena -> talk_guard")
	_assert(DialogueBox.voice_profile_for_speaker("npc_smith_name", "Pak Besi") == &"talk_guard", "Pak Besi -> talk_guard")
	_assert(DialogueBox.voice_profile_for_speaker("Altar Kristal Lumina", "Altar Kristal Lumina", &"temple_altar_inspect") == &"talk_mystic", "Altar Kristal -> talk_mystic")
	_assert(DialogueBox.voice_profile_for_speaker("Prasasti Kuno", "Prasasti Penjaga Puncak Beku", &"runestone_snow") == &"talk_mystic", "Prasasti Kuno -> talk_mystic")
	_assert(DialogueBox.voice_profile_for_speaker("npc_farmer_name", "Pak Darto") == &"talk_adult", "Pak Darto -> talk_adult")
	_assert(DialogueBox.voice_profile_for_speaker("npc_kafilah_name", "Kusir Kafilah") == &"talk_adult", "Kusir Kafilah -> talk_adult")

	# Semua 6 warna aksen gelombang suara punya kontras baik terhadap perkamen terang (tidak pucat/putih)
	for prof: StringName in AudioService.VOICE_PROFILES:
		var col: Color = DialogueBox.voice_accent_color(prof)
		var lum: float = col.r * 0.299 + col.g * 0.587 + col.b * 0.114
		_assert(lum < 0.55 and lum > 0.12, "Warna aksen '%s' terbaca jelas di atas perkamen (lum=%.2f)" % [String(prof), lum])

	_sections += 1


# =========================================================================
# 3. BGM DUCKING, 0 SIGNAL LEAK (DIALOGUE + INN), & LUMINA CRYSTAL 15 FPS
# =========================================================================
func _test_bgm_ducking_and_signal_cleanup() -> void:
	var au: AudioService = AudioService.ref
	var ev: EventsBus = EventsBus.ref
	_assert(au != null and ev != null, "Autoload siap untuk tes BGM ducking & cleanup sinyal")
	if au == null or ev == null:
		return

	au.set_music_duck(false, 0.0)
	_assert(not au.is_music_ducked() and is_equal_approx(au.music_target_db(), 0.0), "BGM awal tidak di-duck (0.0 dB)")

	var dlg_req_before: int = ev.get_signal_connection_list(&"dialogue_requested").size()
	var touch_before: int = ev.get_signal_connection_list(&"touch_controls_toggled").size()
	var tod_before: int = ev.get_signal_connection_list(&"time_of_day_changed").size()

	var dlg_ps: PackedScene = ResourceLoader.load("res://systems/dialogue/dialogue_box.tscn") as PackedScene
	_assert(dlg_ps != null, "dialogue_box.tscn termuat")
	if dlg_ps == null:
		return

	var host: Node2D = Node2D.new()
	root.add_child(host)

	var dlg: DialogueBox = dlg_ps.instantiate() as DialogueBox
	host.add_child(dlg)

	var inn: InnEveningGathering = InnEveningGathering.new()
	inn.configure("inn")
	host.add_child(inn)

	var altar: LuminaCrystalRig = LuminaCrystalRig.new()
	altar.configure(true, false)
	host.add_child(altar)
	await process_frame

	_assert(LuminaCrystalRig.REDRAW_STEP >= 0.06, "LuminaCrystalRig di-throttle <= 15 FPS (got %.3f)" % LuminaCrystalRig.REDRAW_STEP)

	# Buka dialog Tetua Bram -> BGM otomatis di-duck (-4.5 dB) & profil suara = talk_elder
	var d1: DialogueData = DialogueData.new()
	d1.id = &"test_t37_elder"
	d1.speaker_key = "Tetua Bram"
	d1.line_keys = PackedStringArray(["Selamat malam, Arka. Cahaya lentera malam ini tampak tenang."])
	ev.dialogue_requested.emit(d1)
	await process_frame

	_assert(dlg.is_open(), "DialogueBox terbuka")
	_assert(dlg.get_active_voice_profile() == &"talk_elder", "DialogueBox memilih profil &'talk_elder' untuk Tetua Bram")
	_assert(au.is_music_ducked() and is_equal_approx(au.music_target_db(), AudioService.MUSIC_DUCK_DB), "BGM otomatis di-duck ke %.1f dB saat dialog terbuka" % AudioService.MUSIC_DUCK_DB)
	_assert(dlg.arrow.visible, "Area indikator gelombang bicara 3-batang aktif saat mengetik")

	# Tutup dialog lewat _advance() 2x -> BGM pulih ke 0.0 dB
	dlg._advance() # selesaikan ketikan
	dlg._advance() # tutup dialog
	_assert(not dlg.is_open(), "DialogueBox tertutup rapi")
	_assert(not au.is_music_ducked() and is_equal_approx(au.music_target_db(), 0.0), "BGM pulih ke 0.0 dB saat dialog ditutup")

	# Uji pengaman _exit_tree(): buka dialog mistis lalu lepas node tanpa menutup dulu -> duck HARUS pulih & 0 signal leak!
	var d2: DialogueData = DialogueData.new()
	d2.id = &"temple_altar_inspect"
	d2.speaker_key = "Altar Kristal Lumina"
	d2.line_keys = PackedStringArray(["Kristal suci beresonansi pelan."])
	ev.dialogue_requested.emit(d2)
	await process_frame
	_assert(dlg.get_active_voice_profile() == &"talk_mystic" and au.is_music_ducked(), "Altar Kristal memilih &'talk_mystic' & mengaktifkan BGM duck")

	root.remove_child(host)
	host.free()
	await process_frame

	_assert(not au.is_music_ducked(), "BGM duck otomatis pulih jika DialogueBox keluar tree di tengah dialog")
	_assert(ev.get_signal_connection_list(&"dialogue_requested").size() == dlg_req_before, "0 kebocoran sinyal dialogue_requested pasca DialogueBox keluar tree")
	_assert(ev.get_signal_connection_list(&"touch_controls_toggled").size() == touch_before, "0 kebocoran sinyal touch_controls_toggled pasca DialogueBox keluar tree")
	_assert(ev.get_signal_connection_list(&"time_of_day_changed").size() == tod_before, "0 kebocoran sinyal time_of_day_changed pasca InnEveningGathering keluar tree")

	_sections += 1
