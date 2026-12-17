class_name FestivalInteractable
extends Interactable
## Titik interaksi Meja Kudapan Hari Pasar & Meja Lentera Doa Malam di kpasar dan village.
## Hanya aktif (monitorable = true) pada Hari Pasar (Hari ke-7); otomatis nonaktif di hari biasa.

@export var station_kind: StringName = &"snack" # &"snack", &"lantern", atau &"dual" (desa: siang kudapan, malam lentera)
@export var region_id: StringName = &"kpasar"

var owner_rig: Node2D = null
var _env_cache: Dictionary = {"hour": 9.0, "rain": 0.0}


func configure(kind: StringName, rid: StringName, rig: Node2D) -> void:
	station_kind = kind
	region_id = rid
	owner_rig = rig
	refresh_state()


func _ready() -> void:
	super._ready()
	refresh_state()
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


func _exit_tree() -> void:
	if interacted.is_connected(_on_interacted):
		interacted.disconnect(_on_interacted)
	owner_rig = null


func _env() -> Dictionary:
	_env_cache["hour"] = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	_env_cache["rain"] = WeatherOverlay.ref.rain_intensity if WeatherOverlay.ref != null else 0.0
	return _env_cache


func _effective_mode(hour: float, rain: float = -1.0, gs: GameStateStore = null) -> StringName:
	if station_kind == &"dual":
		var store: GameStateStore = gs if gs != null else GameStateStore.ref
		var eff_rain: float = rain if rain >= 0.0 else float(_env()["rain"])
		return MarketFestivalDatabase.resolve_dual_station_mode(store, region_id, hour, eff_rain)
	return station_kind


func _is_evening(hour: float) -> bool:
	return MarketFestivalRig.is_evening_hour(hour)


func _atmosphere_note(is_evening: bool, gs: GameStateStore = null) -> String:
	var store: GameStateStore = gs if gs != null else GameStateStore.ref
	if owner_rig is MarketFestivalRig:
		var rig: MarketFestivalRig = owner_rig as MarketFestivalRig
		if rig.is_evening_phase() == is_evening:
			var from_rig: String = rig.get_atmosphere_note(store)
			if not from_rig.is_empty():
				return ContinentGeography.sanitize_text(from_rig)
	var parts: PackedStringArray = PackedStringArray()
	var base_note: String = MarketFestivalDatabase.atmosphere_for(region_id, is_evening)
	if not base_note.is_empty():
		parts.append(base_note)
	var branch_note: String = MarketFestivalDatabase.branch_festival_note(store)
	if not branch_note.is_empty():
		parts.append(branch_note)
	var live_note: String = MarketFestivalDatabase.live_supply_festival_note(region_id, store)
	if not live_note.is_empty():
		parts.append(live_note)
	return ContinentGeography.sanitize_text(" ".join(parts))


func _speaker_title(mode: StringName) -> String:
	if mode == &"snack":
		return "Meja Kudapan Desa Lumina" if region_id == &"village" else "Stand Kudapan Hari Pasar"
	return "Meja Lentera Doa Desa" if region_id == &"village" else "Meja Lentera Doa Pasar"


func refresh_state() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var is_mkt: bool = gs != null and gs.is_market_day()
	monitorable = is_mkt
	visible = is_mkt
	if not is_mkt:
		dynamic_prompt = ""
		return
	var e: Dictionary = _env()
	var hour: float = float(e["hour"])
	var rain: float = float(e["rain"])
	var mode: StringName = _effective_mode(hour, rain, gs)
	if mode == &"snack":
		if MarketFestivalDatabase.can_claim_snack(gs, region_id, hour, rain):
			dynamic_prompt = "[E] Cicip Kudapan Hari Pasar"
		else:
			dynamic_prompt = "[E] Lihat Stand Kudapan Hari Pasar"
	else:
		if MarketFestivalDatabase.can_release_lantern(gs, region_id, hour, rain):
			dynamic_prompt = "[E] Lepas Lentera Doa"
		else:
			dynamic_prompt = "[E] Lihat Meja Lentera Doa"


func _on_interacted(_by: Node) -> void:
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or not gs.is_market_day():
		return
	var e: Dictionary = _env()
	var hour: float = float(e["hour"])
	var rain: float = float(e["rain"])
	var mode: StringName = _effective_mode(hour, rain, gs)
	if mode == &"snack":
		_handle_snack(gs, hour, rain)
	else:
		_handle_lantern(gs, hour, rain)
	refresh_state()


func _handle_snack(gs: GameStateStore, hour: float, rain: float) -> void:
	var title: String = _speaker_title(&"snack")
	var atmo: String = _atmosphere_note(_is_evening(hour), gs)
	if not MarketFestivalDatabase.is_snack_open(gs, hour, rain):
		var closed_msg: String = (
			"Warga menutup nampan roti gandum, rempah, dan ikan asap kiriman lima desa dengan tudung kain sampai hujan deras mereda."
			if rain >= 0.40
			else (
				"Stand kudapan Hari Pasar buka pukul 08.00 - 20.00. Jika sudah malam, kamu bisa mampir ke Meja Lentera Doa di sisi timur alun-alun."
				if region_id == &"kpasar"
				else "Stand kudapan Hari Pasar buka pukul 08.00 - 20.00. Datanglah lagi saat matahari naik untuk mencicipi kiriman hasil bumi lima desa."
			)
		)
		var closed_lines: PackedStringArray = PackedStringArray([closed_msg])
		if rain < 0.40 and not atmo.is_empty():
			closed_lines.append(atmo)
		_emit_dialogue(title, closed_lines)
		return
	if not MarketFestivalDatabase.can_claim_snack(gs, region_id, hour, rain):
		var week_snack: Dictionary = MarketFestivalDatabase.snack_for_week(gs.world_day)
		var week_name: String = str(week_snack.get("name", "kudapan Hari Pasar"))
		var lines_done: PackedStringArray = PackedStringArray()
		if not atmo.is_empty():
			lines_done.append(atmo)
		lines_done.append("Kamu sudah mencicipi %s di sini hari ini. Nikmati suasana guyub alun-alun sampai lentera doa dinyalakan petang nanti." % week_name)
		_emit_dialogue(title, lines_done)
		return
	var res: Dictionary = MarketFestivalDatabase.claim_festival_snack(gs, region_id)
	if bool(res.get("ok", false)):
		var item_name: String = ItemDatabase.display_name(res["item_id"] as StringName)
		_play_sfx(&"heal")
		if owner_rig != null and owner_rig.has_method(&"spawn_confetti_burst"):
			owner_rig.call(&"spawn_confetti_burst", position + Vector2(0.0, -10.0))
		_notify("Kudapan Hari Pasar: +%s, HP/MP/Stamina penuh, +%d EXP." % [item_name, int(res["exp"])])
		var lines_ok: PackedStringArray = PackedStringArray()
		if not atmo.is_empty():
			lines_ok.append(atmo)
		lines_ok.append("Kamu mencicipi %s. %s" % [str(res["snack_name"]), str(res["snack_desc"])])
		lines_ok.append("HP, MP, dan Stamina pulih penuh, dan kamu membawa pulang 1x %s (+%d EXP)." % [item_name, int(res["exp"])])
		_emit_dialogue(title, lines_ok)


func _handle_lantern(gs: GameStateStore, hour: float, rain: float) -> void:
	var title: String = _speaker_title(&"lantern")
	if not MarketFestivalDatabase.is_lantern_open(gs, hour, rain):
		var closed_lines: PackedStringArray = PackedStringArray()
		if rain >= 0.30:
			closed_lines.append("Angin hujan malam terlalu lembap untuk menyalakan sumbu lentera kertas. Warga memilih berteduh di beranda sambil menunggu langit reda.")
		else:
			closed_lines.append("Warga sedang menata kertas minyak dan sumbu lilin. Meja Lentera Doa mulai dinyalakan pada malam Hari Pasar pukul 18.00 - 04.30.")
			var day_atmo: String = _atmosphere_note(false, gs)
			if not day_atmo.is_empty():
				closed_lines.append(day_atmo)
		_emit_dialogue(title, closed_lines)
		return
	var eve_atmo: String = _atmosphere_note(true, gs)
	if not MarketFestivalDatabase.can_release_lantern(gs, region_id, hour, rain):
		var tot: int = int(gs.flags.get(MarketFestivalDatabase.FLAG_LANTERNS_RELEASED, 0))
		var done_lines: PackedStringArray = PackedStringArray()
		if not eve_atmo.is_empty():
			done_lines.append(eve_atmo)
		done_lines.append("Lenteramu sudah melayang di langit malam Hari Pasar ini bersama doa warga (total %d lentera dilepas)." % tot)
		_emit_dialogue(title, done_lines)
		return
	var res: Dictionary = MarketFestivalDatabase.release_sky_lantern(gs, region_id)
	if bool(res.get("ok", false)):
		_play_sfx(&"heal")
		if owner_rig != null and owner_rig.has_method(&"launch_sky_lanterns"):
			owner_rig.call(&"launch_sky_lanterns", position + Vector2(0.0, -14.0), 3)
		_notify("3 Lentera Doa dilepas! MP penuh & +%d EXP (Total: %d)." % [int(res["exp"]), int(res["total_released"])])
		var ok_lines: PackedStringArray = PackedStringArray()
		if not eve_atmo.is_empty():
			ok_lines.append(eve_atmo)
		ok_lines.append("Tiga lentera kertas hangat perlahan naik ke langit malam. %s" % str(res["wish"]))
		ok_lines.append("MP pulih sepenuhnya dan kamu memperoleh +%d EXP." % int(res["exp"]))
		_emit_dialogue(title, ok_lines)


func _emit_dialogue(speaker: String, lines: PackedStringArray) -> void:
	if EventsBus.ref == null:
		return
	var sanitized: PackedStringArray = PackedStringArray()
	for ln: String in lines:
		sanitized.append(ContinentGeography.sanitize_text(ln))
	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("festival_%s_%s" % [String(region_id), String(station_kind)])
	dlg.speaker_key = ContinentGeography.sanitize_text(speaker)
	dlg.line_keys = sanitized
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	EventsBus.ref.dialogue_requested.emit(dlg)


func _notify(msg: String) -> void:
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(msg)


func _play_sfx(sfx_id: StringName) -> void:
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(sfx_id)
