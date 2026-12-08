class_name SaveService
extends Node

static var ref: SaveService = null

const SAVE_VERSION: int = 4
const MAX_SLOTS: int = 3
const DEFAULT_SAVE_DIR: String = "user://saves"

var active_slot: int = 1
var auto_save_suppressed: bool = false
var last_load_recovered_from_backup: bool = false
## True for headless test/probe runs (`--script`): auto-save would otherwise overwrite the
## player's real user://saves slots whenever a test changes map.
var _script_run: bool = false


func _enter_tree() -> void:
	ref = self


func _ready() -> void:
	for arg: String in OS.get_cmdline_args():
		if arg == "--script" or arg == "-s":
			_script_run = true
	if EventsBus.ref != null and not EventsBus.ref.map_changed.is_connected(_on_auto_save):
		EventsBus.ref.map_changed.connect(_on_auto_save)


func _on_auto_save(_map_path: String, _spawn: StringName) -> void:
	if auto_save_suppressed or _script_run:
		return
	if GameStateStore.ref != null and not GameStateStore.ref.current_map.is_empty():
		save_slot(active_slot)


func _slot_path(slot: int, save_dir: String = DEFAULT_SAVE_DIR) -> String:
	return "%s/slot_%d.json" % [save_dir, slot]


func _backup_path(slot: int, save_dir: String = DEFAULT_SAVE_DIR) -> String:
	return "%s.bak" % _slot_path(slot, save_dir)


func _read_valid_payload(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var raw: String = FileAccess.get_file_as_string(path)
	if raw.strip_edges().is_empty():
		return {}
	var parser: JSON = JSON.new()
	if parser.parse(raw) != OK:
		return {}
	var parsed: Variant = parser.data
	if not parsed is Dictionary:
		return {}
	var data: Dictionary = migrate(parsed as Dictionary)
	var state_var: Variant = data.get("state", null)
	if not state_var is Dictionary:
		return {}
	return data


func has_slot(slot: int, save_dir: String = DEFAULT_SAVE_DIR) -> bool:
	if not _read_valid_payload(_slot_path(slot, save_dir)).is_empty():
		return true
	return not _read_valid_payload(_backup_path(slot, save_dir)).is_empty()


func save_slot(slot: int, save_dir: String = DEFAULT_SAVE_DIR) -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		push_error("SaveService: GameStateStore.ref is null")
		return false
	var dir_err: Error = DirAccess.make_dir_recursive_absolute(save_dir)
	if dir_err != OK and dir_err != ERR_ALREADY_EXISTS:
		push_error("SaveService: failed to create directory '%s'" % save_dir)
		return false
	var payload: Dictionary = {
		"version": SAVE_VERSION,
		"timestamp": Time.get_unix_time_from_system(),
		"meta": {
			"location": gs.current_map,
			"level": gs.level,
			"gold": gs.gold,
			"world_hour": gs.world_hour,
			"world_day": gs.world_day,
			"player_name": gs.player_name,
			"hero_preset_id": String(gs.hero_preset_id),
			"play_time_sec": gs.play_time_sec,
			"story_stage": gs.story_stage,
		},
		"state": gs.to_dict(),
	}
	var json_text: String = JSON.stringify(payload, "\t")
	var final_path: String = _slot_path(slot, save_dir)
	var tmp_path: String = "%s.tmp" % final_path
	var bak_path: String = _backup_path(slot, save_dir)

	var f: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		push_error("SaveService: cannot write temp file '%s'" % tmp_path)
		return false
	f.store_string(json_text)
	f.flush()
	f.close()

	# Hanya timpa .bak bila berkas utama sebelumnya valid agar cadangan sehat tidak ikut rusak.
	if not _read_valid_payload(final_path).is_empty():
		DirAccess.copy_absolute(final_path, bak_path)
	var rename_err: Error = DirAccess.rename_absolute(tmp_path, final_path)
	if rename_err != OK:
		push_error("SaveService: atomic rename failed for '%s'" % final_path)
		return false
	if save_dir == DEFAULT_SAVE_DIR:
		active_slot = clampi(slot, 1, MAX_SLOTS)
	return true


func load_slot(slot: int, save_dir: String = DEFAULT_SAVE_DIR) -> bool:
	last_load_recovered_from_backup = false
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		push_error("SaveService: GameStateStore.ref is null")
		return false
	var path: String = _slot_path(slot, save_dir)
	var bak_path: String = _backup_path(slot, save_dir)
	var data: Dictionary = _read_valid_payload(path)
	if data.is_empty():
		data = _read_valid_payload(bak_path)
		if data.is_empty():
			if FileAccess.file_exists(path):
				push_warning("SaveService: corrupted save file '%s'" % path)
			return false
		last_load_recovered_from_backup = true
		push_warning("SaveService: recovered slot %d from backup '%s'" % [slot, bak_path])
		var tmp_restore: String = "%s.tmp" % path
		if DirAccess.copy_absolute(bak_path, tmp_restore) == OK:
			DirAccess.rename_absolute(tmp_restore, path)
	var state_var: Variant = data.get("state", null)
	if not state_var is Dictionary:
		push_warning("SaveService: missing state dict in '%s'" % path)
		return false
	gs.from_dict(state_var as Dictionary)
	if save_dir == DEFAULT_SAVE_DIR:
		active_slot = clampi(slot, 1, MAX_SLOTS)
	return true


func get_slot_summary(slot: int, save_dir: String = DEFAULT_SAVE_DIR) -> Dictionary:
	var path: String = _slot_path(slot, save_dir)
	var data: Dictionary = _read_valid_payload(path)
	var from_backup: bool = false
	if data.is_empty():
		data = _read_valid_payload(_backup_path(slot, save_dir))
		if data.is_empty():
			return {"exists": false, "slot": slot, "from_backup": false}
		from_backup = true
	var meta_var: Variant = data.get("meta", {})
	var meta: Dictionary = meta_var as Dictionary if meta_var is Dictionary else {}
	var st_var: Variant = data.get("state", {})
	var st: Dictionary = st_var as Dictionary if st_var is Dictionary else {}
	var loc_path: String = str(st.get("current_map", meta.get("location", GameStateStore.DEFAULT_MAP)))
	return {
		"exists": true,
		"slot": slot,
		"from_backup": from_backup,
		"timestamp": int(data.get("timestamp", 0)),
		"player_name": str(st.get("player_name", meta.get("player_name", "Arka"))),
		"hero_preset_id": str(st.get("hero_preset_id", meta.get("hero_preset_id", String(GameStateStore.DEFAULT_HERO_PRESET)))),
		"level": maxi(1, int(st.get("level", meta.get("level", 1)))),
		"gold": maxi(0, int(st.get("gold", meta.get("gold", 0)))),
		"story_stage": maxi(0, int(st.get("story_stage", meta.get("story_stage", 0)))),
		"location": loc_path,
		"location_name": SaveService.map_display_name(loc_path),
		"world_hour": clampf(float(st.get("world_hour", meta.get("world_hour", 9.0))), 0.0, 23.99),
		"world_day": maxi(1, int(st.get("world_day", meta.get("world_day", 1)))),
		"play_time_sec": maxf(0.0, float(st.get("play_time_sec", meta.get("play_time_sec", 0.0)))),
	}


func latest_used_slot(save_dir: String = DEFAULT_SAVE_DIR) -> int:
	var best_slot: int = 0
	var best_ts: int = -1
	for s: int in range(1, MAX_SLOTS + 1):
		var info: Dictionary = get_slot_summary(s, save_dir)
		if not bool(info.get("exists", false)):
			continue
		var ts: int = int(info.get("timestamp", 0))
		if best_slot == 0 or ts >= best_ts:
			best_ts = ts
			best_slot = s
	return best_slot


static func map_display_name(map_path: String) -> String:
	var stem: String = map_path.get_file().get_basename()
	if stem.is_empty():
		return TranslationServer.translate("map_village")
	var key: String = "map_%s" % stem
	var tr_val: String = TranslationServer.translate(key)
	if tr_val != key:
		return tr_val
	var rid: StringName = WorldLayout.id_from_path(map_path)
	var reg: Dictionary = WorldLayout.get_region(rid)
	if not reg.is_empty():
		var rname: String = str(reg.get("name", ""))
		if not rname.is_empty():
			return rname
	for marker: Dictionary in WorldLayout.SPECIAL_MARKERS:
		if str(marker.get("path", "")) == map_path or (marker.get("id", &"") as StringName) == rid:
			var mname: String = str(marker.get("name", ""))
			if not mname.is_empty():
				return mname
	return stem.replace("_", " ").capitalize()


func delete_slot(slot: int, save_dir: String = DEFAULT_SAVE_DIR) -> void:
	var final_path: String = _slot_path(slot, save_dir)
	var bak_path: String = "%s.bak" % final_path
	var tmp_path: String = "%s.tmp" % final_path
	for p: String in [final_path, bak_path, tmp_path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


func migrate(data: Dictionary) -> Dictionary:
	var out: Dictionary = data.duplicate(true)
	var ver: int = int(out.get("version", 1))
	while ver < SAVE_VERSION:
		if ver == 1:
			out = _migrate_1_to_2(out)
			ver = 2
		elif ver == 2:
			out = _migrate_2_to_3(out)
			ver = 3
		elif ver == 3:
			out = _migrate_3_to_4(out)
			ver = 4
		else:
			break
	out["version"] = ver
	return out


func _migrate_1_to_2(data: Dictionary) -> Dictionary:
	var out: Dictionary = data.duplicate(true)
	var st_var: Variant = out.get("state", {})
	var st: Dictionary = st_var.duplicate(true) if st_var is Dictionary else {}
	if not st.has("flask_max"):
		st["flask_max"] = 3
	if not st.has("flask_charges"):
		st["flask_charges"] = st["flask_max"]
	if not st.has("skin_id"):
		st["skin_id"] = "mc2_slave"
	out["state"] = st
	out["version"] = 2
	return out


func _migrate_2_to_3(data: Dictionary) -> Dictionary:
	var out: Dictionary = data.duplicate(true)
	var st_var: Variant = out.get("state", {})
	var st: Dictionary = st_var.duplicate(true) if st_var is Dictionary else {}
	if not st.has("max_mp"):
		st["max_mp"] = 30
	if not st.has("mp"):
		st["mp"] = st["max_mp"]
	if not st.has("magic"):
		st["magic"] = 8
	if not st.has("equipped_weapon_id"):
		st["equipped_weapon_id"] = "starter_sword"
	if not st.has("equipped_armor_id"):
		st["equipped_armor_id"] = "cloth_tunic"
	if not st.has("owned_weapons"):
		st["owned_weapons"] = [st["equipped_weapon_id"]]
	if not st.has("owned_armors"):
		st["owned_armors"] = [st["equipped_armor_id"]]
	if not st.has("visited_maps"):
		st["visited_maps"] = [GameStateStore.DEFAULT_MAP]
	if not st.has("world_hour"):
		st["world_hour"] = 9.0
	out["state"] = st
	out["version"] = 3
	return out


func _migrate_3_to_4(data: Dictionary) -> Dictionary:
	var out: Dictionary = data.duplicate(true)
	var st_var: Variant = out.get("state", {})
	var st: Dictionary = st_var.duplicate(true) if st_var is Dictionary else {}
	if not st.has("learned_skills"):
		st["learned_skills"] = ["fire"]
	if not st.has("active_skill_id"):
		st["active_skill_id"] = "fire"
	if not st.has("skill_uses"):
		st["skill_uses"] = {}
	if not st.has("claimed_quests"):
		st["claimed_quests"] = []
	if not st.has("accepted_quests"):
		st["accepted_quests"] = []
	if not st.has("show_minimap"):
		st["show_minimap"] = true
	if not st.has("equipped_charm_id"):
		st["equipped_charm_id"] = ""
	if not st.has("owned_charms"):
		st["owned_charms"] = []
	if not st.has("weapon_upgrades"):
		st["weapon_upgrades"] = {}
	if not st.has("armor_upgrades"):
		st["armor_upgrades"] = {}
	if not st.has("kill_count"):
		st["kill_count"] = 0
	if not st.has("craft_count"):
		st["craft_count"] = 0
	if not st.has("fish_count"):
		st["fish_count"] = 0
	if not st.has("music_volume"):
		st["music_volume"] = 0.75
	if not st.has("sfx_volume"):
		st["sfx_volume"] = 0.85
	out["state"] = st
	out["version"] = 4
	return out
