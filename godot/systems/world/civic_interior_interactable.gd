class_name CivicInteriorInteractable
extends Interactable
## Titik interaksi cozy untuk 4 interior layanan kota & rumah Lina:
## clinic_kitchen, balai_dewan, garnisun_hall, dan linahome.

@export var activity_kind: StringName = &"clinic_cabinet"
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


func refresh_prompt() -> void:
	match activity_kind:
		&"clinic_cabinet":
			dynamic_prompt = "[E] Periksa Lemari Ramuan Klinik"
		&"council_decree":
			dynamic_prompt = "[E] Baca Papan Maklumat & Kas Kota"
		&"garrison_board":
			dynamic_prompt = "[E] Tinjau Papan Latihan Garnisun"
		&"lina_recipe_book":
			dynamic_prompt = "[E] Baca Buku Resep & Catatan Lina"
		_:
			dynamic_prompt = "[E] Periksa"


func _on_interacted(_by: Node) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var w_mode: StringName = WeatherOverlay.ref.weather_mode if WeatherOverlay.ref != null else &"clear"

	match activity_kind:
		&"clinic_cabinet":
			var res: Dictionary = CivicInteriorDatabase.inspect_clinic_cabinet(gs, w_mode)
			if bool(res.get("claimed_reward", false)):
				_play_sfx(&"heal")
				_burst(position + Vector2(0.0, -10.0), Color(0.56, 0.96, 0.72, 1.0))
				_notify("Tonik Klinik: Status bersih, +20 HP, +10 MP, +8 EXP!")
			_emit_dialogue("Lemari Ramuan Klinik", res["pages"] as PackedStringArray)
		&"council_decree":
			var cres: Dictionary = CivicInteriorDatabase.read_council_decree(gs)
			if bool(cres.get("first_read", false)):
				_play_sfx(&"heal")
				_burst(position + Vector2(0.0, -10.0), Color(1.0, 0.88, 0.44, 1.0))
				_notify("Maklumat Balai Dewan: +8 EXP!")
			_emit_dialogue("Papan Maklumat & Kas Kota", cres["pages"] as PackedStringArray)
		&"garrison_board":
			var gres: Dictionary = CivicInteriorDatabase.inspect_garrison_board(gs, gs.world_hour, w_mode)
			if bool(gres.get("claimed_reward", false)):
				_play_sfx(&"heal")
				_burst(position + Vector2(0.0, -10.0), Color(1.0, 0.66, 0.36, 1.0))
				_notify("Latihan Garnisun: Stamina penuh, +15 HP, +8 EXP!")
			_emit_dialogue("Papan Latihan Garnisun", gres["pages"] as PackedStringArray)
		&"lina_recipe_book":
			var lres: Dictionary = CivicInteriorDatabase.read_lina_notes(gs)
			if bool(lres.get("claimed_reward", false)):
				_play_sfx(&"heal")
				_burst(position + Vector2(0.0, -8.0), Color(1.0, 0.84, 0.56, 1.0))
				_notify("Kue Madu Bu Wulan: +18 HP, +8 MP, +6 EXP!")
			_emit_dialogue("Buku Resep & Catatan Lina", lres["pages"] as PackedStringArray)
	refresh_prompt()


func _emit_dialogue(speaker: String, lines: PackedStringArray) -> void:
	if EventsBus.ref == null:
		return
	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("civic_%s" % String(activity_kind))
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
	if owner_rig != null and owner_rig.has_method(&"spawn_civic_burst"):
		owner_rig.call(&"spawn_civic_burst", pos, col)
