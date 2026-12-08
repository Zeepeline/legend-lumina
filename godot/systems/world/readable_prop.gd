class_name ReadableProp
extends Interactable
## Interaksi baca untuk Papan Pengumuman desa/kota (rumor dunia, tips, & pengingat misi aktif)
## serta Papan Penunjuk Arah di persimpangan utama Benua Lumina.

@export var board_id: StringName = &"board_village"
@export var title_key: String = "ui_board_village"
@export var is_notice_board: bool = true
@export var line_keys: PackedStringArray = PackedStringArray()
@export var custom_prompt_key: String = ""
@export var discovery_flag: String = ""
@export var discovery_exp: int = 0

var _read_index: int = 0


func configure(
	id: StringName,
	title_k: String,
	notice_board: bool,
	keys: PackedStringArray,
	prompt_override: String = "",
	disc_flag: String = "",
	disc_exp: int = 0
) -> void:
	board_id = id
	title_key = title_k
	is_notice_board = notice_board
	line_keys = keys
	custom_prompt_key = prompt_override
	discovery_flag = disc_flag
	discovery_exp = disc_exp
	prompt_key = _resolve_prompt_key()


func _resolve_prompt_key() -> String:
	if not custom_prompt_key.is_empty():
		return custom_prompt_key
	if is_notice_board and QuestDatabase.has_board_quests(board_id):
		return "prompt_read_quest_board"
	return "prompt_read_board" if is_notice_board else "prompt_read_sign"


func _ready() -> void:
	super._ready()
	prompt_key = _resolve_prompt_key()
	interacted.connect(_on_interacted)


func _on_interacted(_by: Node) -> void:
	if (DialogueBox.ref != null and DialogueBox.ref.is_open()) or (get_tree() != null and get_tree().paused):
		return
	if EventsBus.ref == null or line_keys.is_empty():
		return
	if is_notice_board and QuestDatabase.has_board_quests(board_id) and QuestOfferModal.ref != null:
		EventsBus.ref.notice_board_requested.emit(board_id, title_key, line_keys)
		_grant_first_discovery()
		return
	var dlg: DialogueData = DialogueData.new()
	dlg.id = board_id
	dlg.speaker_key = title_key

	var chosen: PackedStringArray = PackedStringArray()
	if ArchiveLibraryDatabase.is_archive_id(board_id):
		var w_mode_a: StringName = WeatherOverlay.ref.weather_mode if WeatherOverlay.ref != null else &"clear"
		chosen = ArchiveLibraryDatabase.build_pages(board_id, GameStateStore.ref, w_mode_a, _read_index)
		_read_index += 1
	elif is_notice_board:
		# Sertakan tajuk harian Warta Lumina (hari, cuaca, & berita distrik)
		var w_mode: StringName = WeatherOverlay.ref.weather_mode if WeatherOverlay.ref != null else &"clear"
		var warta: Dictionary = WartaLuminaDatabase.headline_for(board_id, GameStateStore.ref, w_mode)
		if not warta.is_empty():
			chosen.append("%s — %s" % [str(warta.get("edition", "")), str(warta.get("headline", ""))])
		# Putar pengumuman/rumor satu demi satu agar tiap kunjungan terasa hidup
		var idx: int = _read_index % line_keys.size()
		_read_index += 1
		chosen.append(line_keys[idx])
		# Tambahkan pengingat misi aktif secara organik jika ada
		var quest_line: String = _build_active_quest_notice()
		if not quest_line.is_empty():
			chosen.append(quest_line)
	else:
		chosen = line_keys.duplicate()

	dlg.line_keys = chosen
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	EventsBus.ref.dialogue_requested.emit(dlg)
	_grant_first_discovery()


func _grant_first_discovery() -> void:
	if discovery_flag.is_empty():
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or bool(gs.flags.get(discovery_flag, false)):
		return
	gs.set_flag(StringName(discovery_flag), true)
	var levels_gained: int = 0
	if discovery_exp > 0:
		levels_gained = gs.grant_rewards(discovery_exp, 0)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"heal")
		if levels_gained > 0:
			AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_runestone_discovered") % discovery_exp)
		if levels_gained > 0:
			EventsBus.ref.notification_requested.emit(tr("msg_level_up") % gs.level)
	if get_parent() != null and DisplayServer.get_name() != "headless" and discovery_exp > 0:
		DamageNumber.spawn(get_parent().get_parent() if get_parent().get_parent() != null else get_parent(), global_position + Vector2(0.0, -24.0), "+%d EXP" % discovery_exp, Color(0.62, 0.94, 1.0))


func _build_active_quest_notice() -> String:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return ""
	if StoryDatabase.is_story_active(gs.story_stage):
		var st: Dictionary = StoryDatabase.get_stage_for(gs.story_stage, gs.flags)
		return "%s — %s" % [
			str(st.get("chapter_title", "Cerita")),
			StoryDatabase.format_text(str(st.get("immediate", "")), gs.player_name),
		]
	var snap: Dictionary = gs.quest_snapshot()
	var aq: Dictionary = QuestDatabase.active_quest_for(snap, gs.claimed_quests, gs.story_stage, gs.accepted_quests)
	if aq.is_empty():
		return ""
	var q_name: String = tr(str(aq.get("name_key", "")))
	if QuestDatabase.is_completed(aq, snap):
		return "Pengumuman Misi: '%s' sudah selesai — klaim hadiahmu di Jurnal!" % q_name
	var q_desc: String = tr(str(aq.get("desc_key", "")))
	return "Misi Aktif — %s: %s" % [q_name, q_desc]
