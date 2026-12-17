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


func _exit_tree() -> void:
	if interacted.is_connected(_on_interacted):
		interacted.disconnect(_on_interacted)


func refresh_prompt() -> void:
	var gs: GameStateStore = GameStateStore.ref
	match story_kind:
		&"guestbook":
			dynamic_prompt = "[E] Baca Buku Tamu Seribu Lentera" if room_id == &"kinn" else "[E] Baca Buku Tamu Daun Emas"
		&"soup":
			if InteriorStoryDatabase.can_order_soup(room_id, gs):
				var sp: Dictionary = InteriorStoryDatabase.soup_spec(room_id, gs)
				var c: int = int(sp["cost"])
				dynamic_prompt = "[E] Pesan %s (Gratis)" % str(sp["name"]) if c <= 0 else "[E] Pesan %s (%d Emas)" % [str(sp["name"]), c]
			else:
				dynamic_prompt = "[E] Cek Dapur Seribu Lentera" if room_id == &"kinn" else "[E] Cek Dapur Daun Emas"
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
	dynamic_prompt = clean_text(dynamic_prompt)


func _on_interacted(_by: Node) -> void:
	if (get_tree() != null and get_tree().paused) or (DialogueBox.ref != null and DialogueBox.ref.is_open()) or (StoryManager.ref != null and StoryManager.ref.is_in_cutscene()):
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var w_mode: StringName = WeatherOverlay.ref.weather_mode if WeatherOverlay.ref != null else &"clear"
	match story_kind:
		&"guestbook":
			var pgs: PackedStringArray = InteriorStoryDatabase.guestbook_pages(room_id, gs, w_mode, _read_idx)
			_read_idx += 1
			var gb_title: String = "Buku Tamu Seribu Lentera" if room_id == &"kinn" else "Buku Tamu Daun Emas"
			_emit_dialogue(gb_title, pgs)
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
	var kitchen_title: String = "Dapur Seribu Lentera" if room_id == &"kinn" else "Dapur Daun Emas"
	if not InteriorStoryDatabase.can_order_soup(room_id, gs):
		_emit_dialogue(kitchen_title, PackedStringArray([
			"Kamu sudah menikmati semangkuk sup hangat hari ini. Dapur akan memasak panci baru besok pagi!",
		]))
		return
	var res: Dictionary = InteriorStoryDatabase.order_inn_soup(room_id, gs)
	if not bool(res.get("ok", false)):
		if str(res.get("reason", "")) == "no_gold":
			_emit_dialogue(kitchen_title, PackedStringArray([
				"%s seharga %d Emas. Koinmu belum cukup saat ini." % [str(res["name"]), int(res["cost"])],
			]))
		return
	_play_sfx(&"heal")
	if owner_rig != null and owner_rig.has_method(&"spawn_story_burst"):
		owner_rig.call(&"spawn_story_burst", position + Vector2(0.0, -10.0), Color(1.0, 0.84, 0.46, 1.0))
	var host_name: String = "Bu Laras" if room_id == &"kinn" else "Bu Rina"
	var cost_txt: String = "Gratis (perhatian %s!)" % host_name if bool(res["is_low_hp_free"]) else "-%d Emas" % int(res["cost"])
	_notify("%s (%s): HP/MP/Stamina penuh, status bersih, +%d EXP!" % [str(res["name"]), cost_txt, int(res["exp"])])
	_emit_dialogue(kitchen_title, PackedStringArray([
		"Kamu menyeruput semangkuk %s panas. %s" % [str(res["name"]), str(res["desc"])],
		"Tubuh kembali bugar sepenuhnya dan seluruh status negatif sirna (+%d EXP)!" % int(res["exp"]),
	]))


func _handle_candle(gs: GameStateStore) -> void:
	var in_grief: bool = gs.story_stage >= 8 and gs.story_stage <= 11
	if InteriorStoryDatabase.are_sanctuary_candles_lit(room_id, gs):
		var tot: int = int(gs.flags.get(InteriorStoryDatabase.FLAG_CANDLES_TOTAL, 0))
		var obs_lines: PackedStringArray = PackedStringArray([
			"Deretan lilin doa yang kamu nyalakan hari ini masih menyala hangat dengan tenang (total %d kali dinyalakan)." % tot,
		])
		if in_grief:
			obs_lines.append("Di antara nyala lilin kecil itu, kamu teringat pita merah Mila dan warga Desa Lumina yang saling menguatkan.")
		_emit_dialogue("Rak Lilin Doa", obs_lines)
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
		var lit_lines: PackedStringArray = PackedStringArray([
			"Kamu menyalakan deretan lilin doa di tempat suci. %s" % str(res["prayer"]),
			"Hati terasa damai - +35 HP, MP penuh, status negatif hilang (+%d EXP)." % int(res["exp"]),
		])
		if in_grief:
			lit_lines.append("Nyala kecil itu terasa seperti salam hangat buat Mila dan semua warga desa yang masih berduka.")
		_emit_dialogue("Rak Lilin Doa", lit_lines)


func _handle_elder_map(gs: GameStateStore) -> void:
	var first_time: bool = not bool(gs.flags.get(InteriorStoryDatabase.FLAG_ELDER_MAP_READ, false))
	var pages: PackedStringArray = InteriorStoryDatabase.elder_map_pages(gs)
	if first_time:
		gs.flags[InteriorStoryDatabase.FLAG_ELDER_MAP_READ] = true
		gs.grant_rewards(InteriorStoryDatabase.ELDER_MAP_FIRST_EXP, 0)
		_play_sfx(&"heal")
		if owner_rig != null and owner_rig.has_method(&"spawn_story_burst"):
			owner_rig.call(&"spawn_story_burst", Vector2(165.0, 128.0), Color(0.68, 0.92, 1.0, 1.0))
		_notify("Peta Benua Tetua Bram dipelajari (+%d EXP)!" % InteriorStoryDatabase.ELDER_MAP_FIRST_EXP)
	_emit_dialogue("Peta Ekspedisi Tetua Bram", pages)


static func clean_text(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-")


func _emit_dialogue(speaker: String, lines: PackedStringArray) -> void:
	if EventsBus.ref == null:
		return
	var cleaned: PackedStringArray = PackedStringArray()
	for ln: String in lines:
		if not ln.strip_edges().is_empty():
			cleaned.append(clean_text(ln))
	if cleaned.is_empty():
		return
	HitStop.cancel()
	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("int_story_%s_%s" % [String(room_id), String(story_kind)])
	dlg.speaker_key = clean_text(speaker)
	dlg.line_keys = cleaned
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	EventsBus.ref.dialogue_requested.emit(dlg)


func _notify(msg: String) -> void:
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(clean_text(msg))


func _play_sfx(sfx_id: StringName) -> void:
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(sfx_id)
