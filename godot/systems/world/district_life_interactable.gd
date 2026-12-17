class_name DistrictLifeInteractable
extends Interactable
## Titik interaksi denyut sosial & ekonomi 5 distrik Kota Lumina
## (kgate, kpasar, kpermukiman, kakademi, kbawah) via DistrictLifeDatabase.
## Seluruh teks bebas en-dash (U+2013) demi ketajaman lumina_pixel.fnt.

const CITY_DISTRICTS: Array[StringName] = [
	&"kgate",
	&"kpasar",
	&"kpermukiman",
	&"kakademi",
	&"kbawah",
]

@export var activity_kind: StringName = &"gate_log" # &"gate_log", &"noble_garden", &"night_stall", &"mine_shift", &"market_pulse", &"academy_pulse", &"district_board"
@export var district_id: StringName = &""
var owner_rig: Node2D = null
var _chatter_cursor: int = 0
var _env_cache: Dictionary = {"hour": 9.0, "rain": 0.0, "weather_mode": &"clear"}


func configure(kind: StringName, rig: Node2D, rid: StringName = &"") -> void:
	activity_kind = kind
	owner_rig = rig
	if rid != &"":
		district_id = rid
	refresh_prompt()


func _ready() -> void:
	super._ready()
	refresh_prompt()
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


func _exit_tree() -> void:
	if interacted.is_connected(_on_interacted):
		interacted.disconnect(_on_interacted)
	owner_rig = null


func _env() -> Dictionary:
	_env_cache["hour"] = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	_env_cache["rain"] = WeatherOverlay.ref.rain_intensity if WeatherOverlay.ref != null else 0.0
	_env_cache["weather_mode"] = WeatherOverlay.ref.weather_mode if WeatherOverlay.ref != null else &"clear"
	return _env_cache


func resolve_district_id() -> StringName:
	if district_id != &"" and district_id in CITY_DISTRICTS:
		return district_id
	match activity_kind:
		&"gate_log":
			return &"kgate"
		&"market_pulse", &"market_board":
			return &"kpasar"
		&"noble_garden":
			return &"kpermukiman"
		&"academy_pulse", &"academy_board":
			return &"kakademi"
		&"night_stall", &"mine_shift":
			return &"kbawah"
	if GameStateStore.ref != null:
		var map_rid: StringName = StringName(GameStateStore.ref.current_map.get_file().get_basename())
		if map_rid in CITY_DISTRICTS:
			return map_rid
	return &"kgate"


func get_district_summary(gs: GameStateStore = null) -> Dictionary:
	var store: GameStateStore = gs if gs != null else GameStateStore.ref
	var rid: StringName = resolve_district_id()
	var e: Dictionary = _env()
	var hour: float = float(e["hour"])
	var w_mode: StringName = e["weather_mode"] as StringName
	var profile: Dictionary = DistrictLifeDatabase.district_profile(rid)
	var chatter: String = DistrictLifeDatabase.district_chatter(rid, store, hour, w_mode, _chatter_cursor)
	var branch_note: String = _sanitize_text(DistrictLifeDatabase.branch_district_note(rid, store)) if store != null else ""
	var trade_alert: String = _sanitize_text(DistrictLifeDatabase.live_trade_alert_for_district(rid, store)) if store != null else ""
	return {
		"district_id": rid,
		"name": str(profile.get("name", "Kota Lumina")),
		"tone": str(profile.get("tone", "")),
		"chatter": _sanitize_text(chatter),
		"branch_note": branch_note,
		"trade_alert": trade_alert,
	}


func refresh_prompt() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var e: Dictionary = _env()
	var hour: float = float(e["hour"])
	var rain: float = float(e["rain"])
	var rid: StringName = resolve_district_id()
	var profile: Dictionary = DistrictLifeDatabase.district_profile(rid)
	var dist_name: String = str(profile.get("name", "Kota Lumina"))
	match activity_kind:
		&"gate_log":
			dynamic_prompt = "[E] Baca Buku Log %s" % dist_name
		&"noble_garden":
			dynamic_prompt = "[E] Hirup Harum Taman Permukiman"
		&"night_stall":
			if DistrictLifeDatabase.is_night_market_open(hour, rain):
				if DistrictLifeDatabase.can_order_night_stall(gs, hour, rain):
					dynamic_prompt = "[E] Cicip Kedai Pasar Malam (%d Emas)" % DistrictLifeDatabase.NIGHT_STALL_COST
				else:
					dynamic_prompt = "[E] Dengarkan Obrolan Pasar Malam"
			else:
				dynamic_prompt = "[E] Cek Lapak Pasar Malam"
		&"mine_shift":
			dynamic_prompt = "[E] Periksa Catatan Shift Tambang"
		&"market_pulse", &"market_board":
			dynamic_prompt = "[E] Dengarkan Denyut %s" % dist_name
		&"academy_pulse", &"academy_board":
			dynamic_prompt = "[E] Simak Kabar %s" % dist_name
		_:
			dynamic_prompt = "[E] Simak Suasana %s" % dist_name


func _on_interacted(_by: Node) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var e: Dictionary = _env()
	var hour: float = float(e["hour"])
	var rain: float = float(e["rain"])
	var w_mode: StringName = e["weather_mode"] as StringName
	var rid: StringName = resolve_district_id()
	var profile: Dictionary = DistrictLifeDatabase.district_profile(rid)
	var dist_name: String = str(profile.get("name", "Kota Lumina"))
	var dist_tone: String = str(profile.get("tone", ""))
	var live_chatter: String = DistrictLifeDatabase.district_chatter(rid, gs, hour, w_mode, _chatter_cursor)
	var branch_note: String = DistrictLifeDatabase.branch_district_note(rid, gs)
	var trade_alert: String = DistrictLifeDatabase.live_trade_alert_for_district(rid, gs)
	_chatter_cursor += 1

	match activity_kind:
		&"gate_log":
			var res: Dictionary = DistrictLifeDatabase.read_gate_log(gs, w_mode)
			if bool(res.get("claimed_reward", false)):
				_play_sfx(&"heal")
				_burst(position + Vector2(0.0, -10.0), Color(1.0, 0.84, 0.44, 1.0))
				_notify("Log Gerbang: Teh hangat penjaga (+15 HP, Stamina penuh, +8 EXP)!")
			var pages: PackedStringArray = _enrich_activity_pages(res["pages"] as PackedStringArray, dist_name, dist_tone, live_chatter, "Suasana Gerbang", branch_note, trade_alert)
			_emit_dialogue("Pos Log %s" % dist_name, pages)
		&"noble_garden":
			var gres: Dictionary = DistrictLifeDatabase.visit_noble_garden(gs, w_mode)
			if bool(gres.get("claimed_reward", false)):
				_play_sfx(&"heal")
				_burst(position + Vector2(0.0, -14.0), Color(0.96, 0.72, 0.88, 1.0))
				_notify("Taman Permukiman: +16 MP, status bersih, +8 EXP!")
			var gpages: PackedStringArray = _enrich_activity_pages(gres["pages"] as PackedStringArray, dist_name, dist_tone, live_chatter, "Obrolan di Tepi Taman", branch_note, trade_alert)
			_emit_dialogue("Taman Air Mancur - %s" % dist_name, gpages)
		&"night_stall":
			_handle_night_stall(gs, hour, rain, dist_name, dist_tone, live_chatter, branch_note, trade_alert)
		&"mine_shift":
			var mres: Dictionary = DistrictLifeDatabase.inspect_mine_shift(gs, w_mode)
			if bool(mres.get("claimed_reward", false)):
				_play_sfx(&"heal")
				_burst(position + Vector2(0.0, -10.0), Color(0.68, 0.88, 1.0, 1.0))
				var bonus_lbl: String = " + 1x Bijih!" if bool(mres.get("got_ore", false)) else "!"
				_notify("Catatan Shift Tambang: +10 EXP%s" % bonus_lbl)
			var mpages: PackedStringArray = _enrich_activity_pages(mres["pages"] as PackedStringArray, dist_name, dist_tone, live_chatter, "Suara Kota Bawah", branch_note, trade_alert)
			_emit_dialogue("Pos Catatan Tambang - %s" % dist_name, mpages)
		_:
			var pulse_pages: PackedStringArray = _build_district_pulse_pages(rid, dist_name, dist_tone, live_chatter, hour, w_mode, branch_note, trade_alert)
			_emit_dialogue(dist_name, pulse_pages)
	refresh_prompt()


func _enrich_activity_pages(
	base_pages: PackedStringArray,
	dist_name: String,
	dist_tone: String,
	live_chatter: String,
	chatter_prefix: String,
	branch_note: String = "",
	trade_alert: String = ""
) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var keep_count: int = mini(2, base_pages.size())
	for i: int in keep_count:
		out.append(base_pages[i])
	if not dist_tone.is_empty() and _chatter_cursor == 1:
		out.append("%s: %s" % [dist_name, dist_tone])
	if not live_chatter.is_empty():
		out.append("%s - %s" % [chatter_prefix, live_chatter])
	elif base_pages.size() > 2:
		out.append(base_pages[2])
	out = _append_trade_alert(out, trade_alert)
	return _append_branch_note(out, branch_note)


func _build_district_pulse_pages(
	rid: StringName,
	dist_name: String,
	dist_tone: String,
	live_chatter: String,
	hour: float,
	weather_mode: StringName,
	branch_note: String = "",
	trade_alert: String = ""
) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if not dist_tone.is_empty():
		out.append("%s - %s" % [dist_name, dist_tone])
	var tempo_note: String = _district_time_weather_note(rid, hour, weather_mode)
	if not tempo_note.is_empty():
		out.append(tempo_note)
	if not live_chatter.is_empty():
		out.append("Suara Jalanan - %s" % live_chatter)
	out = _append_trade_alert(out, trade_alert)
	return _append_branch_note(out, branch_note)


func _append_trade_alert(pages: PackedStringArray, trade_alert: String) -> PackedStringArray:
	var clean_alert: String = _sanitize_text(trade_alert).strip_edges()
	if clean_alert.is_empty():
		return pages
	for p: String in pages:
		if p.contains(clean_alert):
			return pages
	pages.append("Arus Niaga - %s" % clean_alert)
	return pages


func _append_branch_note(pages: PackedStringArray, branch_note: String) -> PackedStringArray:
	var clean_note: String = _sanitize_text(branch_note).strip_edges()
	if clean_note.is_empty():
		return pages
	for p: String in pages:
		if p.contains(clean_note):
			return pages
	pages.append("Kabar Distrik - %s" % clean_note)
	return pages


static func _district_time_weather_note(rid: StringName, hour: float, weather_mode: StringName) -> String:
	var h: float = fposmod(hour, 24.0)
	var is_night: bool = h >= 18.0 or h < 5.5
	var is_rain: bool = weather_mode == &"rain"
	if is_rain:
		match rid:
			&"kpasar":
				return "Tenda lapak Pasar Raya diturunkan setengah saat hujan; tawar-menawar gandum dan garam pindah ke bawah emperan gudang."
			&"kakademi":
				return "Hujan menenangkan pelataran rune Akademi; pelajar membawa buku catatan mereka berteduh ke selasar kaca dan kafe."
			&"kbawah":
				return "Air hujan mengalir deras di selokan batu Kota Bawah; asap bengkel dan dapur umum tetap mengepul di bawah atap seng."
			&"kpermukiman":
				return "Rintik hujan memantul di tepi kolam air mancur; para juru tulis Balai Dewan bergegas menutup bundel surat dengan kain minyak."
			_:
				return "Lentera Gerbang Seribu Lentera dinyalakan lebih awal menembus hujan; kusir kafilah berteduh di depan Balai Pemburu."
	if is_night:
		match rid:
			&"kpasar":
				return "Lapak siang sudah tutup, namun kuli gudang Serikat masih menata peti dagang di bawah lentera jalur utama."
			&"kakademi":
				return "Lampu-lampu gantung halaman Akademi berpendar pelan menemani peneliti malam yang menghitung cahaya di teras observatorium."
			&"kbawah":
				return "Lentera merah Pasar Malam menyala hangat menyambut buruh bengkel dan regu tambang yang baru pulang kerja."
			&"kpermukiman":
				return "Jalanan batu Permukiman terasa lengang selepas lonceng senja; hanya lentera sudut dan langkah patroli yang menemani."
			_:
				return "Cahaya lentera gerbang memanjang ke jalan selatan; penjaga memeriksa setiap kereta malam sebelum palang diangkat."
	match rid:
		&"kpasar":
			return "Suara timbangan, teriakan penjaja rempah, dan derit roda kereta bersahutan sejak pagi di sepanjang lorong Pasar Raya."
		&"kakademi":
			return "Pelataran batu Akademi ramai oleh langkah pelajar membawa buku catatan, tabung herba, dan hasil ukur kristal."
		&"kbawah":
			return "Dentang palu bengkel berpadu dengan aroma bubur Dapur Umum dan hiruk pikuk pekerja yang bersiap masuk tambang barat."
		&"kpermukiman":
			return "Angin taman air mancur terasa sejuk di antara rumah batu tua, Katedral, dan hilir mudik kurir Balai Dewan."
		_:
			return "Kafilah desa, petugas cukai, dan anggota Balai Pemburu saling berpapasan di gerbang utama Kota Lumina."


func _handle_night_stall(
	gs: GameStateStore,
	hour: float,
	rain: float,
	dist_name: String,
	dist_tone: String,
	live_chatter: String,
	branch_note: String = "",
	trade_alert: String = ""
) -> void:
	if not DistrictLifeDatabase.is_night_market_open(hour, rain):
		var msg: String = "Kedai Pasar Malam berteduh sementara karena hujan deras." if rain >= 0.42 else "Kedai Pasar Malam Kota Bawah menyala dan buka setiap senja-malam pukul 17.30 - 05.30."
		var closed_pages: PackedStringArray = PackedStringArray([msg])
		if not dist_tone.is_empty():
			closed_pages.append("%s: %s" % [dist_name, dist_tone])
		if not live_chatter.is_empty():
			closed_pages.append("Suara Sekitar - %s" % live_chatter)
		closed_pages = _append_trade_alert(closed_pages, trade_alert)
		_emit_dialogue("Kedai Pasar Malam - %s" % dist_name, _append_branch_note(closed_pages, branch_note))
		return
	var res: Dictionary = DistrictLifeDatabase.order_night_stall(gs, hour, rain)
	if not bool(res.get("ok", false)):
		var rsn: String = str(res.get("reason", ""))
		var fail_pages: PackedStringArray = PackedStringArray()
		if rsn == "no_gold":
			fail_pages.append("Seporsi hangat malam ini %d Emas. Koinmu belum cukup - mampir lagi nanti!" % int(res.get("cost", 10)))
		else:
			fail_pages.append("Kamu sudah menikmati sajian hangat malam ini. Duduk saja dulu sambil mendengar obrolan warga Kota Bawah.")
		if not live_chatter.is_empty():
			fail_pages.append("Obrolan Pasar Malam - %s" % live_chatter)
		fail_pages = _append_trade_alert(fail_pages, trade_alert)
		_emit_dialogue("Kedai Pasar Malam - %s" % dist_name, _append_branch_note(fail_pages, branch_note))
		return
	_play_sfx(&"heal")
	_burst(position + Vector2(0.0, -12.0), Color(1.0, 0.62, 0.30, 1.0))
	_notify("%s (-10 Emas): HP/MP/Stamina penuh & +12 EXP!" % str(res["dish_name"]))
	var ok_pages: PackedStringArray = PackedStringArray([
		"Kamu menikmati %s hangat di bawah lentera merah Pasar Malam! HP, MP, dan Stamina pulih penuh (+12 EXP)." % str(res["dish_name"]),
		"Bisik penjual malam: \"%s\"" % str(res["rumor"]),
	])
	if not live_chatter.is_empty():
		ok_pages.append("Suara Kota Bawah - %s" % live_chatter)
	ok_pages = _append_trade_alert(ok_pages, trade_alert)
	_emit_dialogue("Kedai Pasar Malam - %s" % dist_name, _append_branch_note(ok_pages, branch_note))


func _emit_dialogue(speaker: String, lines: PackedStringArray) -> void:
	if EventsBus.ref == null:
		return
	var sanitized: PackedStringArray = PackedStringArray()
	for ln: String in lines:
		sanitized.append(_sanitize_text(ln))
	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("district_%s" % String(activity_kind))
	dlg.speaker_key = _sanitize_text(speaker)
	dlg.line_keys = sanitized
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	EventsBus.ref.dialogue_requested.emit(dlg)


static func _sanitize_text(raw: String) -> String:
	return ContinentGeography.sanitize_text(raw)


func _notify(msg: String) -> void:
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(msg)


func _play_sfx(sfx_id: StringName) -> void:
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(sfx_id)


func _burst(pos: Vector2, col: Color) -> void:
	if owner_rig != null and owner_rig.has_method(&"spawn_district_burst"):
		owner_rig.call(&"spawn_district_burst", pos, col)
