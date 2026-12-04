class_name DistrictLifeInteractable
extends Interactable
## Titik interaksi khas 3 distrik Kota Lumina (kgate Pos Log Gerbang, kpermukiman Taman Harum, kbawah Pasar Malam & Shift Tambang).

@export var activity_kind: StringName = &"gate_log" # &"gate_log", &"noble_garden", &"night_stall", &"mine_shift"
var owner_rig: Node2D = null


func configure(kind: StringName, rig: Node2D) -> void:
	activity_kind = kind
	owner_rig = rig
	refresh_prompt()


func _ready() -> void:
	super._ready()
	refresh_prompt()
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


func _env() -> Dictionary:
	var h: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	var r: float = WeatherOverlay.ref.rain_intensity if WeatherOverlay.ref != null else 0.0
	return {"hour": h, "rain": r}


func refresh_prompt() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var e: Dictionary = _env()
	var hour: float = float(e["hour"])
	var rain: float = float(e["rain"])
	match activity_kind:
		&"gate_log":
			dynamic_prompt = "[E] Baca Buku Log Gerbang"
		&"noble_garden":
			dynamic_prompt = "[E] Hirup Harum Taman Bangsawan"
		&"night_stall":
			if DistrictLifeDatabase.is_night_market_open(hour, rain):
				if DistrictLifeDatabase.can_order_night_stall(gs, hour, rain):
					dynamic_prompt = "[E] Cicip Kedai Pasar Malam (%d Emas)" % DistrictLifeDatabase.NIGHT_STALL_COST
				else:
					dynamic_prompt = "[E] Lihat Kedai Pasar Malam"
			else:
				dynamic_prompt = "[E] Cek Lapak Pasar Malam"
		&"mine_shift":
			dynamic_prompt = "[E] Periksa Catatan Shift Tambang"
		_:
			dynamic_prompt = "[E] Periksa"


func _on_interacted(_by: Node) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var e: Dictionary = _env()
	var hour: float = float(e["hour"])
	var rain: float = float(e["rain"])
	var w_mode: StringName = WeatherOverlay.ref.weather_mode if WeatherOverlay.ref != null else &"clear"

	match activity_kind:
		&"gate_log":
			var res: Dictionary = DistrictLifeDatabase.read_gate_log(gs, w_mode)
			if bool(res.get("claimed_reward", false)):
				_play_sfx(&"heal")
				_burst(position + Vector2(0.0, -10.0), Color(1.0, 0.84, 0.44, 1.0))
				_notify("Log Gerbang: Teh hangat penjaga (+15 HP, Stamina penuh, +8 EXP)!")
			_emit_dialogue("Pos Log Gerbang Seribu Lentera", res["pages"] as PackedStringArray)
		&"noble_garden":
			var gres: Dictionary = DistrictLifeDatabase.visit_noble_garden(gs, w_mode)
			if bool(gres.get("claimed_reward", false)):
				_play_sfx(&"heal")
				_burst(position + Vector2(0.0, -14.0), Color(0.96, 0.72, 0.88, 1.0))
				_notify("Taman Bangsawan: +16 MP, status bersih, +8 EXP!")
			_emit_dialogue("Taman Air Mancur Permukiman", gres["pages"] as PackedStringArray)
		&"night_stall":
			_handle_night_stall(gs, hour, rain)
		&"mine_shift":
			var mres: Dictionary = DistrictLifeDatabase.inspect_mine_shift(gs)
			if bool(mres.get("claimed_reward", false)):
				_play_sfx(&"heal")
				_burst(position + Vector2(0.0, -10.0), Color(0.68, 0.88, 1.0, 1.0))
				var bonus_lbl: String = " + 1x Bijih!" if bool(mres.get("got_ore", false)) else "!"
				_notify("Catatan Shift Tambang: +10 EXP%s" % bonus_lbl)
			_emit_dialogue("Pos Catatan Tambang Barat", mres["pages"] as PackedStringArray)
	refresh_prompt()


func _handle_night_stall(gs: GameStateStore, hour: float, rain: float) -> void:
	if not DistrictLifeDatabase.is_night_market_open(hour, rain):
		var msg: String = "Kedai Pasar Malam berteduh sementara karena hujan deras." if rain >= 0.42 else "Kedai Pasar Malam Distrik Bawah menyala dan buka setiap senja-malam pukul 17.30 - 05.30."
		_emit_dialogue("Kedai Pasar Malam", PackedStringArray([msg]))
		return
	var res: Dictionary = DistrictLifeDatabase.order_night_stall(gs, hour, rain)
	if not bool(res.get("ok", false)):
		var rsn: String = str(res.get("reason", ""))
		if rsn == "no_gold":
			_emit_dialogue("Kedai Pasar Malam", PackedStringArray([
				"Seporsi hangat malam ini %d Emas. Koinmu belum cukup - mampir lagi nanti!" % int(res.get("cost", 10)),
			]))
		else:
			_emit_dialogue("Kedai Pasar Malam", PackedStringArray([
				"Kamu sudah menikmati sajian hangat malam ini. Nikmati kerlip lentera Distrik Bawah!",
			]))
		return
	_play_sfx(&"heal")
	_burst(position + Vector2(0.0, -12.0), Color(1.0, 0.62, 0.30, 1.0))
	_notify("%s (-10 Emas): HP/MP/Stamina penuh & +12 EXP!" % str(res["dish_name"]))
	_emit_dialogue("Kedai Pasar Malam", PackedStringArray([
		"Kamu menikmati %s hangat di bawah lentera merah Pasar Malam! HP, MP, dan Stamina pulih penuh (+12 EXP)." % str(res["dish_name"]),
		"Bisik penjual malam: \"%s\"" % str(res["rumor"]),
	]))


func _emit_dialogue(speaker: String, lines: PackedStringArray) -> void:
	if EventsBus.ref == null:
		return
	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("district_%s" % String(activity_kind))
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


func _burst(pos: Vector2, col: Color) -> void:
	if owner_rig != null and owner_rig.has_method(&"spawn_district_burst"):
		owner_rig.call(&"spawn_district_burst", pos, col)
