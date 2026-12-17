class_name AcademyActivityInteractable
extends Interactable
## Titik interaksi untuk 4 aktivitas kampus Akademi Cahaya Lumina (Observatorium, Rumah Kaca, Kafe Teh, Lingkaran Rune).
## Menggunakan dynamic_prompt Bahasa Indonesia tanpa mengubah lumina.csv & bebas karakter en-dash (U+2013).
## Suasana kampus hidup: obrolan AcademyActivitiesDatabase.campus_discussion_for() (lewat
## AcademyActivitiesRig.pick_campus_discussion) di kafe & observatorium, serta
## greenhouse_botanical_note() di Rumah Kaca (riset Kinanti, Rektor Seno, lumut lumen Nimas).

const DASH_EN: String = "\u2013"
const DASH_EM: String = "\u2014"

@export var activity_kind: StringName = &"observatory"
@export var activity_id: StringName = &"obs_main"

var owner_rig: Node2D = null
var _chatter_step: int = 0


func configure(kind: StringName, id: StringName, rig: Node2D) -> void:
	activity_kind = kind
	activity_id = id
	owner_rig = rig
	refresh_prompt()


func _ready() -> void:
	super._ready()
	refresh_prompt()
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


func _exit_tree() -> void:
	if interacted.is_connected(_on_interacted):
		interacted.disconnect(_on_interacted)


func _current_env() -> Dictionary:
	var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	var rain: float = WeatherOverlay.ref.rain_intensity if WeatherOverlay.ref != null else 0.0
	var wet: float = WeatherOverlay.ref.puddle_wetness if WeatherOverlay.ref != null else 0.0
	var mode: StringName = WeatherOverlay.ref.weather_mode if WeatherOverlay.ref != null else &"clear"
	return {"hour": hour, "rain": rain, "wet": wet, "mode": mode}


func refresh_prompt() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var env: Dictionary = _current_env()
	var hour: float = float(env["hour"])
	var rain: float = float(env["rain"])
	var wet: float = float(env["wet"])
	match activity_kind:
		&"observatory":
			if AcademyActivitiesDatabase.is_observatory_clear_night(hour, rain):
				if gs != null and not gs.active_astro_blessing().is_empty():
					dynamic_prompt = "[E] Amati Kembali Rasi Malam"
				else:
					dynamic_prompt = "[E] Teropong Bintang - Observatorium"
			else:
				dynamic_prompt = "[E] Periksa Observatorium Bintang"
		&"greenhouse":
			var res: Dictionary = AcademyActivitiesDatabase.resolve_greenhouse_stage(gs, rain, wet)
			var st: int = int(res["stage"])
			if st == 0:
				dynamic_prompt = "[E] Siram Herba Rumah Kaca"
			elif st == 1:
				dynamic_prompt = "[E] Cek Herba Rumah Kaca"
			else:
				dynamic_prompt = "[E] Panen Herba Rumah Kaca"
		&"cafe":
			if LivedInPropsRig.is_cafe_served(hour, rain):
				var menu: Dictionary = AcademyActivitiesDatabase.cafe_menu_for(hour, rain, gs)
				var cost: int = int(menu["cost"])
				dynamic_prompt = "[E] Cicip Teh Kampus (Gratis)" if cost <= 0 else "[E] Cicip Teh Kampus (%d Emas)" % cost
			else:
				dynamic_prompt = "[E] Cek Meja Kafe Kampus"
		&"rune":
			if AcademyActivitiesDatabase.can_practice_rune(gs, activity_id, hour, rain):
				dynamic_prompt = "[E] Latih Fokus Lingkaran Rune"
			else:
				dynamic_prompt = "[E] Amati Ukiran Lingkaran Rune"
		_:
			dynamic_prompt = "[E] Periksa"


func _on_interacted(_by: Node) -> void:
	if (get_tree() != null and get_tree().paused) or (DialogueBox.ref != null and DialogueBox.ref.is_open()) or (StoryManager.ref != null and StoryManager.ref.is_in_cutscene()):
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var env: Dictionary = _current_env()
	var hour: float = float(env["hour"])
	var rain: float = float(env["rain"])
	var wet: float = float(env["wet"])
	var mode: StringName = env["mode"] as StringName
	match activity_kind:
		&"observatory":
			_handle_observatory(gs, hour, rain, mode)
		&"greenhouse":
			_handle_greenhouse(gs, hour, rain, wet, mode)
		&"cafe":
			_handle_cafe(gs, hour, rain, mode)
		&"rune":
			_handle_rune(gs, hour, rain)
	refresh_prompt()


func _campus_chatter(gs: GameStateStore, hour: float, mode: StringName, lead: String) -> String:
	var spec: Dictionary = AcademyActivitiesRig.pick_campus_discussion(gs, hour, mode, activity_kind, activity_id, _chatter_step)
	_chatter_step += 1
	return AcademyActivitiesRig.format_campus_discussion(spec, lead)


func _handle_observatory(gs: GameStateStore, hour: float, rain: float, mode: StringName) -> void:
	var spec: Dictionary = AcademyActivitiesDatabase.constellation_for_day(gs.day_of_week())
	var rasi_name: String = str(spec["name"])
	var bonus_txt: String = str(spec["bonus_text"])
	var lore_txt: String = str(spec["lore"])
	if not AcademyActivitiesDatabase.is_observatory_clear_night(hour, rain):
		var reason: String = "Langit sedang berawan hujan sehingga lensa kubah ditutup sementara." if rain >= 0.25 else "Cahaya matahari masih terlalu terang untuk mengamati bintang."
		_emit_dialogue("Observatorium Bintang", PackedStringArray([
			"%s Kubah bintang dibuka pada malam cerah pukul 18.30 - 05.00." % reason,
			"Jadwal langit malam ini (%s): %s (%s)." % [gs.day_name(), rasi_name, bonus_txt],
			_campus_chatter(gs, hour, mode, "Di bawah kubah tertutup, asisten mencatat sambil bercakap"),
		]))
		return

	var existing: Dictionary = gs.active_astro_blessing()
	var already_same: bool = not existing.is_empty() and (existing["id"] as StringName) == (spec["id"] as StringName)
	if not already_same:
		gs.grant_astro_blessing(spec["id"] as StringName)
		_play_sfx(&"heal")
		_trigger_burst(&"astro", Vector2(150.0, 474.0), spec["color"] as Color)
		_notify("Berkah %s aktif hari ini (%s)!" % [rasi_name, bonus_txt])
		_emit_dialogue("Observatorium Bintang", PackedStringArray([
			"Melalui lensa kuningan, %s bersinar terang di atas menara! %s" % [rasi_name, lore_txt],
			"Berkah Bintang diterima untuk sepanjang hari ini: %s." % bonus_txt,
			_campus_chatter(gs, hour, mode, "Bisik-bisik di tangga teropong"),
		]))
	else:
		_trigger_burst(&"astro", Vector2(150.0, 474.0), spec["color"] as Color)
		_emit_dialogue("Observatorium Bintang", PackedStringArray([
			"%s masih berkilau jernih di langit malam. %s" % [rasi_name, lore_txt],
			"Berkah hari ini (%s) sedang menemani perjalananmu." % bonus_txt,
			_campus_chatter(gs, hour, mode, "Bisik-bisik di tangga teropong"),
		]))


func _handle_greenhouse(gs: GameStateStore, hour: float, rain: float, wet: float, mode: StringName) -> void:
	var res: Dictionary = AcademyActivitiesDatabase.resolve_greenhouse_stage(gs, rain, wet)
	var stage: int = int(res["stage"])
	if stage == 0:
		if AcademyActivitiesDatabase.water_greenhouse(gs):
			_play_sfx(&"water")
			_trigger_burst(&"water", Vector2(478.0, 401.0), Color(0.46, 0.84, 1.0, 1.0))
			_notify("Petak herba Rumah Kaca selesai disiram!")
			_emit_dialogue("Rumah Kaca Akademi", PackedStringArray([
				"Kamu menyiram ketiga pot herba embun dengan gembor biru. Tanah langsung tampak lembap dan segar!",
				"Catatan Botani: %s" % AcademyActivitiesDatabase.greenhouse_botanical_note(1, rain),
				"Kembalilah esok hari untuk memanen tunas yang mekar.",
			]))
		else:
			_emit_dialogue("Rumah Kaca Akademi", PackedStringArray([
				"Catatan Botani: %s" % AcademyActivitiesDatabase.greenhouse_botanical_note(0, rain),
			]))
	elif stage == 1:
		var msg: String = "Air hujan sudah menjaga tanah pot tetap lembap subur." if (rain >= 0.15 or wet >= 0.25) else "Tanah pot sudah lembap dan tunas herba mulai tumbuh tinggi."
		_emit_dialogue("Rumah Kaca Akademi", PackedStringArray([
			"%s Bunga herba akan mekar siap panen saat hari berganti esok pagi." % msg,
			"Catatan Botani: %s" % AcademyActivitiesDatabase.greenhouse_botanical_note(1, rain),
			_campus_chatter(gs, hour, mode, "Dari meja sortir sampel di ujung rumah kaca"),
		]))
	else:
		var hv: Dictionary = AcademyActivitiesDatabase.harvest_greenhouse(gs)
		if bool(hv.get("ok", false)):
			var items: Array = hv["items"] as Array
			var n1: String = ItemDatabase.display_name(items[0] as StringName)
			var n2: String = ItemDatabase.display_name(items[1] as StringName)
			var exp_g: int = int(hv["exp"])
			_play_sfx(&"heal")
			_trigger_burst(&"herb", Vector2(478.0, 401.0), Color(0.56, 0.96, 0.54, 1.0))
			_notify("Panen Rumah Kaca: %s, %s, & +%d EXP!" % [n1, n2, exp_g])
			_emit_dialogue("Rumah Kaca Akademi", PackedStringArray([
				"Herba embun sedang mekar sempurna! Kamu memanen 1x %s, 1x %s, serta +%d EXP." % [n1, n2, exp_g],
				"Catatan Botani: %s" % AcademyActivitiesDatabase.greenhouse_botanical_note(2, rain),
				"Tunas baru telah ditanam kembali - siram lagi atau biarkan hujan menyiramnya otomatis.",
			]))


func _handle_cafe(gs: GameStateStore, hour: float, rain: float, mode: StringName) -> void:
	if not LivedInPropsRig.is_cafe_served(hour, rain):
		var heavy_rain: bool = rain >= 0.38
		var reason: String = "Hujan terlalu deras sehingga seluruh cangkir disimpan sementara ke dalam kantin." if heavy_rain else "Kafe halaman kampus melayani seduhan hangat pukul 07.30 - 19.30."
		var closed_lines: PackedStringArray = PackedStringArray([reason])
		if heavy_rain and hour >= 7.0 and hour <= 21.0:
			closed_lines.append(_campus_chatter(gs, hour, mode, "Dari beranda kantin yang berteduh"))
		_emit_dialogue("Kafe Halaman Akademi", closed_lines)
		return

	var menu: Dictionary = AcademyActivitiesDatabase.cafe_menu_for(hour, rain, gs)
	var cost: int = int(menu["cost"])
	var tea_name: String = str(menu["name"])
	var flavor: String = str(menu["flavor"])
	if cost > 0 and gs.gold < cost:
		_emit_dialogue("Kafe Halaman Akademi", PackedStringArray([
			"Menu hari ini: %s (%d Emas). Koinmu belum cukup - datang lagi di akhir pekan untuk jatah teh gratis pelajar!" % [tea_name, cost],
			_campus_chatter(gs, hour, mode, "Sambil menunggu, kamu menangkap obrolan meja sebelah"),
		]))
		return

	if cost > 0:
		gs.gold = maxi(0, gs.gold - cost)
	elif bool(menu["is_free_perk"]):
		gs.flags[AcademyActivitiesDatabase.FLAG_CAFE_FREE_DAY] = gs.world_day
	gs.heal_player(int(menu["heal_hp"]))
	gs.restore_mp(int(menu["restore_mp"]))
	gs.stamina = gs.max_stamina
	gs._emit_stats()
	_play_sfx(&"heal")
	_trigger_burst(&"tea", position + Vector2(0.0, -24.0), Color(1.0, 0.86, 0.56, 1.0))
	var cost_lbl: String = "Gratis akhir pekan" if cost <= 0 else "-%d Emas" % cost
	_notify("%s (%s): +%d HP, +%d MP, Stamina penuh!" % [tea_name, cost_lbl, int(menu["heal_hp"]), int(menu["restore_mp"])])
	_emit_dialogue("Kafe Halaman Akademi", PackedStringArray([
		"Kamu menyeruput %s hangat di bawah payung kafe. %s" % [tea_name, flavor],
		"HP +%d, MP +%d, dan Stamina pulih sepenuhnya!" % [int(menu["heal_hp"]), int(menu["restore_mp"])],
		_campus_chatter(gs, hour, mode, "Obrolan di meja sebelah"),
	]))


func _handle_rune(gs: GameStateStore, hour: float, rain: float) -> void:
	if AcademyAtmosphereRig.practice_rune_alpha(hour, gs.is_academy_study_day(), rain) < 0.25:
		var reason: String = "Hujan deras meredam aliran mana di lantai batu." if rain >= 0.45 else ("Lingkaran praktikum diistirahatkan pada hari libur kampus." if not gs.is_academy_study_day() else "Lingkaran praktikum hanya aktif pada jam belajar 08.00 - 17.00.")
		_emit_dialogue("Lingkaran Praktikum Rune", PackedStringArray([
			"Ukiran bintang di lantai batu tampak tenang. %s" % reason,
		]))
		return

	if not AcademyActivitiesDatabase.can_practice_rune(gs, activity_id, hour, rain):
		_emit_dialogue("Lingkaran Praktikum Rune", PackedStringArray([
			"Fokus manamu di lingkaran ini sudah terlatih hari ini. Kembalilah esok hari atau coba lingkaran di sisi lain kampus!",
		]))
		return

	var res: Dictionary = AcademyActivitiesDatabase.complete_rune_practice(gs, activity_id)
	if bool(res.get("ok", false)):
		var sk_id: StringName = res["skill_id"] as StringName
		var sk_info: Dictionary = SkillDatabase.get_skill(sk_id)
		var sk_name: String = tr(str(sk_info.get("name_key", String(sk_id)))) if not sk_info.is_empty() else String(sk_id).capitalize()
		var exp_g: int = int(res["exp"])
		_play_sfx(&"heal")
		_trigger_burst(&"rune", position, Color(0.52, 0.90, 1.0, 1.0))
		_notify("Praktikum Rune: MP penuh, +%d EXP, & +2 Mastery %s!" % [exp_g, sk_name])
		_emit_dialogue("Lingkaran Praktikum Rune", PackedStringArray([
			"Kamu berdiri di pusat bintang rune dan menyelaraskan aliran mana dengan tenang.",
			"MP pulih penuh, +%d EXP, dan penguasaan jurus %s meningkat (+2 latihan)!" % [exp_g, sk_name],
		]))


## Menyisipkan kabar cabang Akademi Cahaya (14 flag Hexa-Quest) ke akhir baris dialog.
## Mengembalikan salinan identik baseline saat gs == null atau 0 flag aktif.
static func append_branch_academy_note(lines: PackedStringArray, gs: GameStateStore) -> PackedStringArray:
	var out: PackedStringArray = lines.duplicate()
	var branch_note: String = AcademyActivitiesDatabase.branch_academy_note(gs)
	if not branch_note.is_empty():
		out.append(clean_text(branch_note))
	return out


func _emit_dialogue(speaker: String, lines: PackedStringArray, gs: GameStateStore = null) -> void:
	if EventsBus.ref == null:
		return
	var eff_gs: GameStateStore = gs if gs != null else GameStateStore.ref
	var merged: PackedStringArray = append_branch_academy_note(lines, eff_gs)
	var cleaned: PackedStringArray = PackedStringArray()
	for ln: String in merged:
		if not ln.strip_edges().is_empty():
			cleaned.append(clean_text(ln))
	if cleaned.is_empty():
		return
	HitStop.cancel()
	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("acad_%s_%s" % [String(activity_kind), String(activity_id)])
	dlg.speaker_key = clean_text(speaker)
	dlg.line_keys = cleaned
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	EventsBus.ref.dialogue_requested.emit(dlg)


func _notify(msg: String) -> void:
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(clean_text(msg))


static func clean_text(raw: String) -> String:
	return raw.replace(DASH_EN, "-").replace(DASH_EM, "-")


func _play_sfx(sfx_id: StringName) -> void:
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(sfx_id)


func _trigger_burst(kind: StringName, pos: Vector2, col: Color) -> void:
	if owner_rig != null and owner_rig.has_method(&"spawn_activity_burst"):
		owner_rig.call(&"spawn_activity_burst", kind, pos, col)
