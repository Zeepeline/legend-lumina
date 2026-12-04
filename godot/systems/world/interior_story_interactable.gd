class_name InteriorStoryInteractable
extends Interactable
## Titik interaksi untuk 5 interior utama (Buku Tamu, Sup Hangat, Lilin Doa, Prasasti Kronik, & Peta Tetua Bram).

@export var story_kind: StringName = &"guestbook" # &"guestbook", &"soup", &"candle", &"chronicle", &"elder_map"
@export var room_id: StringName = &"inn"

var owner_rig: Node2D = null
var _read_idx: int = 0


func configure(kind: StringName, rid: StringName, rig: Node2D) -> void:
	story_kind = kind
	room_id = rid
	owner_rig = rig
	refresh_prompt()


func _ready() -> void:
	super._ready()
	refresh_prompt()
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


func refresh_prompt() -> void:
	var gs: GameStateStore = GameStateStore.ref
	match story_kind:
		&"guestbook":
			dynamic_prompt = "[E] Baca Buku Tamu Penginapan"
		&"soup":
			if InteriorStoryDatabase.can_order_soup(room_id, gs):
				var sp: Dictionary = InteriorStoryDatabase.soup_spec(room_id, gs)
				var c: int = int(sp["cost"])
				dynamic_prompt = "[E] Pesan %s (Gratis)" % str(sp["name"]) if c <= 0 else "[E] Pesan %s (%d Emas)" % [str(sp["name"]), c]
			else:
				dynamic_prompt = "[E] Cek Dapur Penginapan"
		&"candle":
			if InteriorStoryDatabase.are_sanctuary_candles_lit(room_id, gs):
				dynamic_prompt = "[E] Amati Lilin Doa Menyala"
			else:
				dynamic_prompt = "[E] Nyalakan Lilin Doa"
		&"chronicle":
			dynamic_prompt = "[E] Baca Prasasti Kronik Cahaya"
		&"elder_map":
			dynamic_prompt = "[E] Amati Peta Benua Tetua Bram"
		_:
			dynamic_prompt = "[E] Periksa"


func _on_interacted(_by: Node) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var w_mode: StringName = WeatherOverlay.ref.weather_mode if WeatherOverlay.ref != null else &"clear"
	match story_kind:
		&"guestbook":
			var pgs: PackedStringArray = InteriorStoryDatabase.guestbook_pages(room_id, gs, w_mode, _read_idx)
			_read_idx += 1
			_emit_dialogue("Buku Tamu Penginapan", pgs)
		&"soup":
			_handle_soup(gs)
		&"candle":
			_handle_candle(gs)
		&"chronicle":
			_emit_dialogue("Prasasti Kronik Cahaya", InteriorStoryDatabase.chronicle_pages(gs))
		&"elder_map":
			_handle_elder_map(gs)
	refresh_prompt()


func _handle_soup(gs: GameStateStore) -> void:
	if not InteriorStoryDatabase.can_order_soup(room_id, gs):
		_emit_dialogue("Dapur Penginapan", PackedStringArray([
			"Kamu sudah menikmati semangkuk sup hangat hari ini. Dapur akan memasak panci baru besok pagi!",
		]))
		return
	var res: Dictionary = InteriorStoryDatabase.order_inn_soup(room_id, gs)
	if not bool(res.get("ok", false)):
		if str(res.get("reason", "")) == "no_gold":
			_emit_dialogue("Dapur Penginapan", PackedStringArray([
				"%s seharga %d Emas. Koinmu belum cukup saat ini." % [str(res["name"]), int(res["cost"])],
			]))
		return
	_play_sfx(&"heal")
	if owner_rig != null and owner_rig.has_method(&"spawn_story_burst"):
		owner_rig.call(&"spawn_story_burst", position + Vector2(0.0, -10.0), Color(1.0, 0.84, 0.46, 1.0))
	var cost_txt: String = "Gratis (perhatian Bu Rina!)" if bool(res["is_low_hp_free"]) else "-%d Emas" % int(res["cost"])
	_notify("%s (%s): HP/MP/Stamina penuh, status bersih, +%d EXP!" % [str(res["name"]), cost_txt, int(res["exp"])])
	_emit_dialogue("Dapur Penginapan", PackedStringArray([
		"Kamu menyeruput semangkuk %s panas. %s" % [str(res["name"]), str(res["desc"])],
		"Tubuh kembali bugar sepenuhnya dan seluruh status negatif sirna (+%d EXP)!" % int(res["exp"]),
	]))


func _handle_candle(gs: GameStateStore) -> void:
	if InteriorStoryDatabase.are_sanctuary_candles_lit(room_id, gs):
		var tot: int = int(gs.flags.get(InteriorStoryDatabase.FLAG_CANDLES_TOTAL, 0))
		_emit_dialogue("Rak Lilin Doa", PackedStringArray([
			"Deretan lilin doa yang kamu nyalakan hari ini masih menyala hangat dengan tenang (total %d kali dinyalakan)." % tot,
		]))
		return
	var res: Dictionary = InteriorStoryDatabase.light_sanctuary_candles(room_id, gs)
	if bool(res.get("ok", false)):
		_play_sfx(&"heal")
		if owner_rig != null:
			if owner_rig.has_method(&"sync_story_state"):
				owner_rig.call(&"sync_story_state")
			if owner_rig.has_method(&"spawn_story_burst"):
				owner_rig.call(&"spawn_story_burst", position + Vector2(0.0, -12.0), Color(1.0, 0.88, 0.48, 1.0))
		_notify("Lilin Doa menyala! +35 HP, MP penuh, status bersih, +%d EXP!" % int(res["exp"]))
		_emit_dialogue("Rak Lilin Doa", PackedStringArray([
			"Kamu menyalakan deretan lilin doa di tempat suci. %s" % str(res["prayer"]),
			"Hati terasa damai - +35 HP, MP penuh, status negatif hilang (+%d EXP)." % int(res["exp"]),
		]))


func _handle_elder_map(gs: GameStateStore) -> void:
	var first_time: bool = not bool(gs.flags.get(InteriorStoryDatabase.FLAG_ELDER_MAP_READ, false))
	var pages: PackedStringArray = InteriorStoryDatabase.elder_map_pages(gs)
	if first_time:
		gs.flags[InteriorStoryDatabase.FLAG_ELDER_MAP_READ] = true
		gs.grant_rewards(InteriorStoryDatabase.ELDER_MAP_FIRST_EXP, 0)
		_play_sfx(&"heal")
		if owner_rig != null and owner_rig.has_method(&"spawn_story_burst"):
			owner_rig.call(&"spawn_story_burst", Vector2(61.0, 58.0), Color(0.68, 0.92, 1.0, 1.0))
		_notify("Peta Benua Tetua Bram dipelajari (+%d EXP)!" % InteriorStoryDatabase.ELDER_MAP_FIRST_EXP)
	_emit_dialogue("Peta Ekspedisi Tetua Bram", pages)


func _emit_dialogue(speaker: String, lines: PackedStringArray) -> void:
	if EventsBus.ref == null:
		return
	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("int_story_%s_%s" % [String(room_id), String(story_kind)])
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
