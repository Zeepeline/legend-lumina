class_name FestivalInteractable
extends Interactable
## Titik interaksi Meja Kudapan Hari Pasar & Meja Lentera Doa Malam di kpasar dan village.
## Hanya aktif (monitorable = true) pada Hari Pasar (Hari ke-7); otomatis nonaktif di hari biasa.

@export var station_kind: StringName = &"snack" # &"snack", &"lantern", atau &"dual" (desa: siang kudapan, malam lentera)
@export var region_id: StringName = &"kpasar"

var owner_rig: Node2D = null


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


func _env() -> Dictionary:
	var h: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	var r: float = WeatherOverlay.ref.rain_intensity if WeatherOverlay.ref != null else 0.0
	return {"hour": h, "rain": r}


func _effective_mode(hour: float) -> StringName:
	if station_kind == &"dual":
		var h: float = fposmod(hour, 24.0)
		return &"lantern" if (h >= 18.0 or h < 5.0) else &"snack"
	return station_kind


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
	var mode: StringName = _effective_mode(hour)
	if mode == &"snack":
		if MarketFestivalDatabase.can_claim_snack(gs, region_id, hour, rain):
			dynamic_prompt = "[E] Cicip Kudapan Hari Pasar"
		else:
			dynamic_prompt = "[E] Lihat Stand Kudapan Hari Pasar"
	else:
		if MarketFestivalDatabase.can_release_lantern(gs, region_id, hour, rain):
			dynamic_prompt = "[E] Lepas Lentera Langit"
		else:
			dynamic_prompt = "[E] Lihat Meja Lentera Doa"


func _on_interacted(_by: Node) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or not gs.is_market_day():
		return
	var e: Dictionary = _env()
	var hour: float = float(e["hour"])
	var rain: float = float(e["rain"])
	var mode: StringName = _effective_mode(hour)
	if mode == &"snack":
		_handle_snack(gs, hour, rain)
	else:
		_handle_lantern(gs, hour, rain)
	refresh_state()


func _handle_snack(gs: GameStateStore, hour: float, rain: float) -> void:
	if not MarketFestivalDatabase.is_snack_open(gs, hour, rain):
		var msg: String = "Kudapan sementara ditutup tudung karena hujan deras." if rain >= 0.40 else "Stand kudapan Hari Pasar buka pukul 08.00 - 20.00."
		_emit_dialogue("Stand Kudapan Hari Pasar", PackedStringArray([msg]))
		return
	if not MarketFestivalDatabase.can_claim_snack(gs, region_id, hour, rain):
		_emit_dialogue("Stand Kudapan Hari Pasar", PackedStringArray([
			"Kamu sudah mencicipi kudapan Hari Pasar di sini hari ini. Nikmati keramaian alun-alun hingga malam lentera nanti!",
		]))
		return
	var res: Dictionary = MarketFestivalDatabase.claim_festival_snack(gs, region_id)
	if bool(res.get("ok", false)):
		var item_name: String = ItemDatabase.display_name(res["item_id"] as StringName)
		_play_sfx(&"heal")
		if owner_rig != null and owner_rig.has_method(&"spawn_confetti_burst"):
			owner_rig.call(&"spawn_confetti_burst", position + Vector2(0.0, -10.0))
		_notify("Kudapan Hari Pasar: +%s, HP/MP/Stamina penuh, +%d EXP!" % [item_name, int(res["exp"])])
		_emit_dialogue("Stand Kudapan Hari Pasar", PackedStringArray([
			"Kamu mencicipi %s! %s" % [str(res["snack_name"]), str(res["snack_desc"])],
			"HP, MP, dan Stamina pulih penuh - kamu juga membawa pulang 1x %s (+%d EXP)!" % [item_name, int(res["exp"])],
		]))


func _handle_lantern(gs: GameStateStore, hour: float, rain: float) -> void:
	if not MarketFestivalDatabase.is_lantern_open(gs, hour, rain):
		var msg: String = "Angin hujan malam terlalu lembap untuk menyalakan lentera kertas." if rain >= 0.30 else "Meja Lentera Doa dinyalakan saat malam Hari Pasar pukul 18.00 - 04.30."
		_emit_dialogue("Meja Lentera Doa", PackedStringArray([msg]))
		return
	if not MarketFestivalDatabase.can_release_lantern(gs, region_id, hour, rain):
		var tot: int = int(gs.flags.get(MarketFestivalDatabase.FLAG_LANTERNS_RELEASED, 0))
		_emit_dialogue("Meja Lentera Doa", PackedStringArray([
			"Lenteramu telah melayang di langit malam Hari Pasar ini (total %d lentera dilepas)." % tot,
		]))
		return
	var res: Dictionary = MarketFestivalDatabase.release_sky_lantern(gs, region_id)
	if bool(res.get("ok", false)):
		_play_sfx(&"heal")
		if owner_rig != null and owner_rig.has_method(&"launch_sky_lanterns"):
			owner_rig.call(&"launch_sky_lanterns", position + Vector2(0.0, -14.0), 3)
		_notify("3 Lentera Langit dilepas! MP penuh & +%d EXP (Total: %d)." % [int(res["exp"]), int(res["total_released"])])
		_emit_dialogue("Meja Lentera Doa", PackedStringArray([
			"Tiga lentera kertas hangat perlahan terangkat ke langit malam. %s" % str(res["wish"]),
			"MP pulih sepenuhnya & kamu memperoleh +%d EXP!" % int(res["exp"]),
		]))


func _emit_dialogue(speaker: String, lines: PackedStringArray) -> void:
	if EventsBus.ref == null:
		return
	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("festival_%s_%s" % [String(region_id), String(station_kind)])
	dlg.speaker_key = speaker
	dlg.line_keys = lines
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
