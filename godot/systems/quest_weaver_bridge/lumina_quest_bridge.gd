class_name LuminaQuestBridge
extends Node
## Jembatan coexistence non-breaking antara sistem Legenda Lumina dan Quest Weaver v1.5.0.
## Aman berjalan dalam mode standby (0 overhead) saat plugin Quest Weaver belum diaktifkan,
## serta siap menyambungkan sinyal EventsBus.ref, DialogueManager/.dialogue, GameStateStore.ref,
## SaveService (field opsional), dan JournalMenu 3 Lapis begitu plugin diaktifkan.

static var ref: LuminaQuestBridge = null

## Prefiks flag GameStateStore.ref.flags yang disinkronkan satu arah ke QWGameState.variables.
## Mencakup seluruh Okta-Quest 8/8 (BM1-BM3, Nota Cap Kuningan, Buku Data Tandingan, Beban Gerbang Sendaru, Sumpah Balai Tapak Senja, & Lentera Kuil di Atas Retakan).
const SYNCED_FLAG_PREFIXES: Array[String] = [
	"ktb_",
	"bm1_",
	"bm2_",
	"bm3_",
	"bm_",
	"nota_",
	"buku_",
	"sendaru_",
	"balai_",
	"kuil_",
	"qw_",
]

var _controller: QuestController = null
var _owns_controller: bool = false
var _qw_global: Node = null
var _qw_services: Node = null
var _qw_enabled: bool = false
var _syncing_flags: bool = false
## Pilihan verdict yang sudah diteruskan sebagai event ke EventListenerNode (kunci "var:pilihan").
var _fired_verdicts: Dictionary = {}

## Pemetaan variabel pilihan cabang (diset oleh berkas .dialogue lewat GameState.set_flag) -> [event EventListenerNode, quest_id].
## Graf .quest menunggu event ini; tanpa jembatan ini dialog hanya menyetel flag sehingga listener tidak pernah terpicu.
const VERDICT_EVENT_MAP: Dictionary = {
	"ktb_branch_choice": [&"ktb_choice_selected", &"bm1_karung_tak_bernomor"],
	"bm2_branch_choice": [&"bm2_verdict_selected", &"bm2_rantai_kristal"],
	"bm3_branch_choice": [&"bm3_verdict_selected", &"bm3_segel_ekologi"],
	"nota_branch_choice": [&"nota_verdict_selected", &"bm_nota_cap_kuningan"],
	"buku_branch_choice": [&"buku_verdict_selected", &"bm_buku_tandingan"],
	"sendaru_branch_choice": [&"sendaru_verdict_selected", &"bm_gerbang_sendaru"],
	"balai_branch_choice": [&"balai_verdict_selected", &"bm_balai_tapak_senja"],
	"kuil_branch_choice": [&"kuil_verdict_selected", &"bm_lentera_kuil_retakan"],
}


func _enter_tree() -> void:
	ref = self


func _ready() -> void:
	if not is_inside_tree():
		return
	var root: Window = get_tree().root
	if root == null:
		return
	_qw_global = root.get_node_or_null(^"QuestWeaverGlobal")
	_qw_services = root.get_node_or_null(^"QuestWeaverServices")
	if not is_instance_valid(_qw_global):
		# Plugin Quest Weaver belum aktif di project.godot — tetap dalam mode standby aman.
		print_verbose("[LuminaQuestBridge] QuestWeaverGlobal tidak ditemukan; berjalan dalam mode standby.")
		return

	_qw_enabled = true
	_ensure_controller()
	_connect_game_signals()
	_connect_qw_signals()
	sync_core_vars_to_qw()
	print_verbose("[LuminaQuestBridge] Siap dan terhubung ke Quest Weaver v1.5.0.")


func _exit_tree() -> void:
	_disconnect_game_signals()
	_disconnect_qw_signals()
	_controller = null
	_owns_controller = false
	_qw_global = null
	_qw_services = null
	_qw_enabled = false
	if ref == self:
		ref = null


## Mengembalikan true bila plugin Quest Weaver aktif dan QuestController siap dipakai.
func is_available() -> bool:
	return _qw_enabled and is_instance_valid(_controller) and is_instance_valid(_qw_global)


func _ensure_controller() -> void:
	if is_instance_valid(_qw_services):
		var existing: Variant = _qw_services.get(&"quest_controller")
		if existing is QuestController and is_instance_valid(existing):
			_controller = existing as QuestController
			_owns_controller = false
			return
	_controller = QuestController.new()
	_controller.name = "QuestController"
	_owns_controller = true
	add_child(_controller)


func _connect_game_signals() -> void:
	var bus: EventsBus = EventsBus.ref
	if not is_instance_valid(bus):
		return
	if not bus.map_changed.is_connected(_on_map_changed):
		bus.map_changed.connect(_on_map_changed)
	if not bus.enemy_defeated.is_connected(_on_enemy_defeated):
		bus.enemy_defeated.connect(_on_enemy_defeated)
	if not bus.dialogue_finished.is_connected(_on_dialogue_finished):
		bus.dialogue_finished.connect(_on_dialogue_finished)
	if not bus.quest_updated.is_connected(_on_game_quest_updated):
		bus.quest_updated.connect(_on_game_quest_updated)


func _disconnect_game_signals() -> void:
	var bus: EventsBus = EventsBus.ref
	if not is_instance_valid(bus):
		return
	if bus.map_changed.is_connected(_on_map_changed):
		bus.map_changed.disconnect(_on_map_changed)
	if bus.enemy_defeated.is_connected(_on_enemy_defeated):
		bus.enemy_defeated.disconnect(_on_enemy_defeated)
	if bus.dialogue_finished.is_connected(_on_dialogue_finished):
		bus.dialogue_finished.disconnect(_on_dialogue_finished)
	if bus.quest_updated.is_connected(_on_game_quest_updated):
		bus.quest_updated.disconnect(_on_game_quest_updated)


func _connect_qw_signals() -> void:
	if is_instance_valid(_qw_global):
		if _qw_global.has_signal(&"quest_event_fired") and not _qw_global.is_connected(&"quest_event_fired", _on_qw_event_fired):
			_qw_global.connect(&"quest_event_fired", _on_qw_event_fired)
	if is_instance_valid(_controller):
		if not _controller.quest_started.is_connected(_on_qw_quest_started):
			_controller.quest_started.connect(_on_qw_quest_started)
		if not _controller.quest_completed.is_connected(_on_qw_quest_completed):
			_controller.quest_completed.connect(_on_qw_quest_completed)
		if not _controller.quest_failed.is_connected(_on_qw_quest_failed):
			_controller.quest_failed.connect(_on_qw_quest_failed)
		if not _controller.quest_data_changed.is_connected(_on_qw_data_changed):
			_controller.quest_data_changed.connect(_on_qw_data_changed)


func _disconnect_qw_signals() -> void:
	if is_instance_valid(_qw_global):
		if _qw_global.has_signal(&"quest_event_fired") and _qw_global.is_connected(&"quest_event_fired", _on_qw_event_fired):
			_qw_global.disconnect(&"quest_event_fired", _on_qw_event_fired)
	if is_instance_valid(_controller):
		if _controller.quest_started.is_connected(_on_qw_quest_started):
			_controller.quest_started.disconnect(_on_qw_quest_started)
		if _controller.quest_completed.is_connected(_on_qw_quest_completed):
			_controller.quest_completed.disconnect(_on_qw_quest_completed)
		if _controller.quest_failed.is_connected(_on_qw_quest_failed):
			_controller.quest_failed.disconnect(_on_qw_quest_failed)
		if _controller.quest_data_changed.is_connected(_on_qw_data_changed):
			_controller.quest_data_changed.disconnect(_on_qw_data_changed)


# --- API Publik untuk Skrip Game & Berkas .dialogue (DialogueManager) ---

func start_quest(quest_id: StringName) -> void:
	if not is_available() or quest_id == &"":
		return
	sync_core_vars_to_qw()
	_qw_global.call(&"start_quest_id", quest_id)


func complete_quest(quest_id: StringName, success: bool = true) -> void:
	if not is_available() or quest_id == &"":
		return
	_qw_global.call(&"complete_quest_id", quest_id, success)


func complete_objective(objective_id: StringName) -> void:
	if not is_available() or objective_id == &"":
		return
	_qw_global.call(&"complete_objective", objective_id)


func is_quest_available(quest_id: StringName) -> bool:
	if not is_available() or quest_id == &"":
		return false
	return bool(_qw_global.call(&"is_quest_available", quest_id))


func is_quest_active(quest_id: StringName) -> bool:
	if not is_available() or quest_id == &"":
		return false
	return bool(_qw_global.call(&"is_quest_active", quest_id))


func is_quest_completed(quest_id: StringName) -> bool:
	if not is_available() or quest_id == &"":
		return false
	return bool(_qw_global.call(&"is_quest_completed", quest_id))


func is_quest_failed(quest_id: StringName) -> bool:
	if not is_available() or quest_id == &"":
		return false
	return bool(_qw_global.call(&"is_quest_failed", quest_id))


## Dipanggil dari berkas .dialogue (`do LuminaQuestBridge.fire_story_event("ktb_choice_selected", {"choice": "opsi_a"})`)
## atau skrip dunia untuk menggerakkan EventListenerNode pada graf Quest Weaver.
func fire_story_event(event_name: String, payload: Dictionary = {}) -> void:
	if not is_available() or event_name.strip_edges().is_empty():
		return
	sync_core_vars_to_qw()
	_qw_global.emit_signal(&"quest_event_fired", StringName(event_name), payload)


## Meneruskan interaksi pemain dengan NPC/prop dunia ke objektif INTERACT maupun EventListenerNode.
func notify_interact(target_node: Node, target_id: StringName = &"") -> void:
	if not is_available():
		return
	if is_instance_valid(target_node):
		_qw_global.emit_signal(&"interacted_with_object", target_node)
	if target_id != &"":
		_qw_global.emit_signal(&"quest_event_fired", &"lumina_interact", {"target": String(target_id)})


# --- Sinkronisasi Satu Arah: GameStateStore.ref -> QWGameState ---

func sync_core_vars_to_qw() -> void:
	if not is_available():
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	_qw_global.call(&"set_variable", &"story_stage", gs.story_stage)
	_qw_global.call(&"set_variable", &"world_day", gs.world_day)
	_qw_global.call(&"set_variable", &"player_level", gs.level)
	for raw_key: Variant in gs.flags.keys():
		var key_str: String = str(raw_key)
		for pref: String in SYNCED_FLAG_PREFIXES:
			if key_str.begins_with(pref):
				_qw_global.call(&"set_variable", StringName(key_str), gs.flags[raw_key])
				break
	_emit_pending_verdict_events(gs)


## Meneruskan pilihan verdict dari .dialogue (flag `<misi>_branch_choice`) menjadi event EventListenerNode.
## Hanya dikirim sekali per pilihan, dan hanya bila quest terkait sedang aktif agar event tidak hilang.
func _emit_pending_verdict_events(gs: GameStateStore) -> void:
	if not is_available() or gs == null:
		return
	for var_key: Variant in VERDICT_EVENT_MAP.keys():
		var var_name: String = str(var_key)
		var raw_choice: Variant = gs.flags.get(var_name, "")
		if not (raw_choice is String or raw_choice is StringName):
			continue
		var choice: String = String(raw_choice).strip_edges()
		if choice.is_empty():
			continue
		var fired_key: String = "%s:%s" % [var_name, choice]
		if _fired_verdicts.has(fired_key):
			continue
		var spec: Array = VERDICT_EVENT_MAP[var_key] as Array
		if not is_quest_active(spec[1] as StringName):
			continue
		_fired_verdicts[fired_key] = true
		_qw_global.emit_signal(&"quest_event_fired", spec[0] as StringName, {"choice": choice})


# --- Penerusan Event Game -> Quest Weaver ---

func _on_map_changed(map_path: String, _spawn_id: StringName) -> void:
	if not is_available() or map_path.is_empty():
		return
	var region_id: StringName = WorldLayout.id_from_path(map_path)
	if region_id != &"":
		_qw_global.emit_signal(&"entered_location", region_id)


func _on_enemy_defeated(enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	if not is_available() or enemy_id == &"":
		return
	# Fallback event-based jika KillAdapter tidak dikonfigurasi di quest_weaver_settings.tres.
	if _controller.get_kill_adapter() == null:
		_qw_global.emit_signal(&"enemy_was_killed", enemy_id)


func _on_dialogue_finished(dialogue_id: StringName) -> void:
	if not is_available() or dialogue_id == &"":
		return
	_qw_global.emit_signal(&"quest_event_fired", &"lumina_dialogue_finished", {"id": String(dialogue_id)})


func _on_game_quest_updated() -> void:
	if _syncing_flags:
		return
	sync_core_vars_to_qw()


# --- Penerusan EventNode Quest Weaver -> Sistem Game ---

func _on_qw_event_fired(event_name: StringName, payload: Dictionary) -> void:
	var gs: GameStateStore = GameStateStore.ref
	match event_name:
		&"lumina_set_flag":
			if gs != null and payload.has("flag"):
				var flag_id: StringName = StringName(str(payload["flag"]).strip_edges())
				if flag_id != &"":
					_syncing_flags = true
					gs.set_flag(flag_id, payload.get("value", true))
					_syncing_flags = false
					sync_core_vars_to_qw()
		&"lumina_add_bond":
			if gs != null and payload.has("npc_id"):
				var npc_id: StringName = StringName(str(payload["npc_id"]).strip_edges())
				var delta_pts: int = int(payload.get("delta", 5))
				if npc_id != &"" and delta_pts != 0:
					if delta_pts > 0 and not BondDatabase.get_ally(npc_id).is_empty():
						gs.add_bond_points(npc_id, delta_pts)
					else:
						# Catat perubahan sikap/kepercayaan Tokoh Pilar (termasuk delta negatif) secara non-breaking di flags.
						var bond_key: String = "qw_bond_%s" % String(npc_id)
						var cur_val: int = int(gs.flags.get(bond_key, 0))
						_syncing_flags = true
						gs.set_flag(StringName(bond_key), clampi(cur_val + delta_pts, -100, 100))
						_syncing_flags = false
						sync_core_vars_to_qw()
		&"lumina_notify":
			var msg: String = str(payload.get("text", "")).strip_edges()
			if EventsBus.ref != null and not msg.is_empty():
				EventsBus.ref.notification_requested.emit(msg)
		&"lumina_play_dialogue":
			_trigger_dm_dialogue(payload)


func _trigger_dm_dialogue(payload: Dictionary) -> void:
	var path_var: String = str(payload.get("dialogue_path", "")).strip_edges()
	if path_var.is_empty() or not ResourceLoader.exists(path_var) or EventsBus.ref == null:
		return
	var res: Resource = ResourceLoader.load(path_var)
	if res == null:
		push_warning("[LuminaQuestBridge] Gagal memuat DialogueResource: '%s'" % path_var)
		return
	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName(str(payload.get("dialogue_id", "qw_dialogue")))
	dlg.speaker_key = str(payload.get("speaker_key", ""))
	dlg.dm_resource = res
	dlg.dm_title = str(payload.get("title", "start"))
	EventsBus.ref.dialogue_requested.emit(dlg)


# --- Umpan Balik Quest Weaver -> HUD, Jurnal, & Audio ---

func _on_qw_quest_started(quest_id: StringName) -> void:
	if not is_available():
		return
	var qd: Dictionary = _controller.get_quest_data_manager().get_quest_data(quest_id)
	var title_txt: String = str(qd.get("title", String(quest_id)))
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.notification_requested.emit("Misi Bercabang Baru: %s" % title_txt)


func _on_qw_quest_completed(quest_id: StringName) -> void:
	if not is_available():
		return
	var qd: Dictionary = _controller.get_quest_data_manager().get_quest_data(quest_id)
	var title_txt: String = str(qd.get("title", String(quest_id)))
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.notification_requested.emit("Misi Selesai: %s" % title_txt)


func _on_qw_quest_failed(_quest_id: StringName) -> void:
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()


func _on_qw_data_changed(_quest_id: StringName) -> void:
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()


# --- Persistensi Non-Breaking (Save v5+) ---

## Mengekspor state Quest Weaver ke Dictionary JSON-aman untuk disimpan di state["quest_weaver"].
func export_save_dict() -> Dictionary:
	if not is_available():
		return {}
	var raw: Variant = _qw_global.call(&"get_quest_save_data")
	return raw as Dictionary if raw is Dictionary else {}


## Memulihkan state Quest Weaver dari Save v5+. Jika kosong (save lama / New Game), lakukan soft-reset aman.
func import_save_dict(data: Dictionary) -> void:
	if not is_available():
		return
	_fired_verdicts.clear()
	if data.is_empty():
		_controller.reset_all_graphs_and_quests()
		sync_core_vars_to_qw()
		return
	_qw_global.call(&"load_quest_data", data)
	sync_core_vars_to_qw()


## Reset bersih saat New Game atau kembali ke Title Screen (tanpa memanggil shutdown() permanen).
func reset_all_quests() -> void:
	if not is_available():
		return
	_fired_verdicts.clear()
	_controller.reset_all_graphs_and_quests()
	sync_core_vars_to_qw()


# --- Query Seragam untuk JournalMenu & HudOverlay ---

func get_journal_entries() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not is_available():
		return out
	var dm: QuestDataManager = _controller.get_quest_data_manager()
	var om: QuestObjectiveManager = _controller.get_objective_manager()
	if dm == null or om == null:
		return out
	var managed: Array[Dictionary] = dm.get_all_managed_quests_data()
	for qd: Dictionary in managed:
		var st: int = int(qd.get("status", QWEnums.QuestState.UNAVAILABLE))
		if st == QWEnums.QuestState.UNAVAILABLE:
			continue
		var qid: StringName = StringName(str(qd.get("id", "")))
		if qid == &"":
			continue
		var obj_list: Array[Dictionary] = []
		var active_objs: Array[ObjectiveResource] = om.get_active_objectives_for_quest(qid)
		for obj: ObjectiveResource in active_objs:
			if obj == null or obj.is_hidden:
				continue
			var prog_val: int = int(obj.current_progress) if (obj.current_progress is int or obj.current_progress is float) else 0
			obj_list.append({
				"id": obj.id,
				"description": obj.description,
				"optional": obj.is_optional,
				"progress": prog_val,
			})
		var logs_raw: Variant = qd.get("log_entries", [])
		var logs_clean: Array[String] = []
		if logs_raw is Array:
			for lg: Variant in logs_raw as Array:
				var s_lg: String = str(lg).strip_edges()
				if not s_lg.is_empty():
					logs_clean.append(s_lg)
		out.append({
			"id": qid,
			"title": str(qd.get("title", String(qid))),
			"description": str(qd.get("description", "")),
			"status": st,
			"is_main": int(qd.get("quest_type", QuestContextNodeResource.QuestType.SIDE)) == QuestContextNodeResource.QuestType.MAIN,
			"log_entries": logs_clean,
			"objectives": obj_list,
		})
	return out


func get_primary_tracker_text() -> String:
	if not is_available():
		return ""
	var entries: Array[Dictionary] = get_journal_entries()
	for e: Dictionary in entries:
		if int(e.get("status", 0)) != QWEnums.QuestState.ACTIVE:
			continue
		var title_s: String = str(e.get("title", ""))
		var objs: Array = e.get("objectives", []) as Array
		if not objs.is_empty():
			var first_obj: Dictionary = objs[0] as Dictionary
			var desc_s: String = str(first_obj.get("description", "")).strip_edges()
			if not desc_s.is_empty():
				return "%s: %s" % [title_s, desc_s]
		return title_s
	return ""
