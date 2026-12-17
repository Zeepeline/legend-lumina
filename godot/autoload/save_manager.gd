class_name SaveService
extends Node

static var ref: SaveService = null

const SAVE_VERSION: int = 5
const MAX_SLOTS: int = 3
const DEFAULT_SAVE_DIR: String = "user://saves"

## Pemetaan nama resmi Bahasa Indonesia untuk seluruh 21 wilayah luar, 13 interior, & alias benua.
const CANONICAL_MAP_NAMES: Dictionary = {
	# 21 Wilayah Luar Benua Lumina
	"village": "Desa Lumina",
	"desa_pertanian": "Desa Pertanian",
	"desa_rempah": "Desa Rempah",
	"desa_ternak": "Desa Ternak",
	"desa_pesisir": "Desa Pesisir",
	"training_glade": "Arena Latihan Desa",
	"training": "Arena Latihan Desa",
	"forest": "Hutan Lumina",
	"deepwood": "Hutan Dalam",
	"river": "Jalur Sungai Senja",
	"lake": "Danau Cermin",
	"meadow": "Padang Angin",
	"cave": "Gua Batu",
	"swamp": "Rawa Senja",
	"snow": "Puncak Beku",
	"road": "Jalan Raya Lama",
	"kgate": "Gerbang Kota Lumina",
	"kpasar": "Distrik Pasar",
	"kpermukiman": "Distrik Permukiman",
	"kakademi": "Distrik Akademi",
	"kbawah": "Kota Bawah",
	"ibu_kota": "Ibu Kota Kerajaan",
	"benua_full": "Benua Lumina",
	# 13 Interior & Gelanggang
	"home": "Rumah Arka",
	"home_gallery": "Galeri Rumah",
	"inn": "Kedai Daun Emas",
	"elderhome": "Rumah Tetua",
	"linahome": "Rumah Lina",
	"temple": "Kuil Cahaya",
	"kinn": "Penginapan Kota",
	"arsip": "Arsip Agung",
	"arena": "Gelanggang Kota",
	"cathedral_hall": "Aula Katedral",
	"balai_dewan": "Balai Dewan",
	"garnisun_hall": "Aula Garnisun",
	"clinic_kitchen": "Dapur Klinik",
	# Alias Peta Benua & Kedatangan Prolog
	"new-west": "Desa Pertanian",
	"new-central": "Desa Rempah",
	"new-east": "Desa Ternak",
	"new-south": "Desa Pesisir",
	"capital": "Ibu Kota Kerajaan",
	"outlet": "Tepian Sungai Senja",
}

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


static func _sanitize_variant(val: Variant) -> Variant:
	if val is float:
		var f: float = val as float
		return f if is_finite(f) else 0.0
	if val is Vector2:
		var v2: Vector2 = val as Vector2
		return Vector2(
			v2.x if is_finite(v2.x) else 0.0,
			v2.y if is_finite(v2.y) else 0.0
		)
	if val is Vector3:
		var v3: Vector3 = val as Vector3
		return Vector3(
			v3.x if is_finite(v3.x) else 0.0,
			v3.y if is_finite(v3.y) else 0.0,
			v3.z if is_finite(v3.z) else 0.0
		)
	if val is Dictionary:
		var src_d: Dictionary = val as Dictionary
		var out_d: Dictionary = {}
		for k: Variant in src_d.keys():
			var clean_k: Variant = _sanitize_variant(k)
			out_d[clean_k] = _sanitize_variant(src_d[k])
		return out_d
	if val is Array:
		var src_a: Array = val as Array
		var out_a: Array = []
		out_a.resize(src_a.size())
		for i: int in src_a.size():
			out_a[i] = _sanitize_variant(src_a[i])
		return out_a
	return val


static func _safe_float(val: Variant, fallback: float = 0.0) -> float:
	var fb: float = fallback if is_finite(fallback) else 0.0
	if val is float:
		var f: float = val as float
		return f if is_finite(f) else fb
	if val is int:
		return float(val as int)
	if val is bool:
		return 1.0 if (val as bool) else 0.0
	if val is String or val is StringName:
		var s: String = str(val).strip_edges()
		if s.is_valid_float():
			var pf: float = s.to_float()
			return pf if is_finite(pf) else fb
		if s.is_valid_int():
			return float(s.to_int())
	return fb


static func _safe_int(val: Variant, fallback: int = 0) -> int:
	if val is int:
		return val as int
	if val is float:
		var f: float = val as float
		return int(f) if is_finite(f) else fallback
	if val is bool:
		return 1 if (val as bool) else 0
	if val is String or val is StringName:
		var s: String = str(val).strip_edges()
		if s.is_valid_int():
			return s.to_int()
		if s.is_valid_float():
			var pf: float = s.to_float()
			return int(pf) if is_finite(pf) else fallback
	return fallback


func _slot_path(slot: int, save_dir: String = DEFAULT_SAVE_DIR) -> String:
	return "%s/slot_%d.json" % [save_dir, slot]


func _backup_path(slot: int, save_dir: String = DEFAULT_SAVE_DIR) -> String:
	return "%s.bak" % _slot_path(slot, save_dir)


func _cleanup_orphan_temps(final_path: String) -> void:
	var tmp_path: String = "%s.tmp" % final_path
	var bak_tmp_path: String = "%s.bak.tmp" % final_path
	for orphan_path: String in [tmp_path, bak_tmp_path]:
		if FileAccess.file_exists(orphan_path):
			DirAccess.remove_absolute(orphan_path)


func _read_valid_payload(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var raw_bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	if raw_bytes.is_empty():
		return {}
	if raw_bytes.has(0):
		var clean_bytes: PackedByteArray = PackedByteArray()
		for b: int in raw_bytes:
			if b != 0:
				clean_bytes.append(b)
		raw_bytes = clean_bytes
	if raw_bytes.is_empty():
		return {}
	var raw: String = raw_bytes.get_string_from_utf8()
	raw = raw.lstrip("\ufeff").replace(String.chr(0), "").replace("\ufffd", "").lstrip("\ufeff").strip_edges()
	if raw.is_empty():
		return {}
	var parser: JSON = JSON.new()
	if parser.parse(raw) != OK:
		return {}
	var parsed: Variant = _sanitize_variant(parser.data)
	if not parsed is Dictionary:
		return {}
	if not ((parsed as Dictionary).get("state", null) is Dictionary):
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


func _commit_temp_save(tmp_path: String, final_path: String, bak_path: String, write_err: Error = OK) -> bool:
	if write_err != OK or _read_valid_payload(tmp_path).is_empty():
		push_error("SaveService: temp save verification failed for '%s' (err=%d)" % [tmp_path, int(write_err)])
		if FileAccess.file_exists(tmp_path):
			DirAccess.remove_absolute(tmp_path)
		return false

	# Hanya timpa .bak bila berkas utama sebelumnya valid, via salinan atomik .bak.tmp -> .bak.
	if not _read_valid_payload(final_path).is_empty():
		var bak_tmp_path: String = "%s.bak.tmp" % final_path
		if FileAccess.file_exists(bak_tmp_path):
			DirAccess.remove_absolute(bak_tmp_path)
		var copy_err: Error = DirAccess.copy_absolute(final_path, bak_tmp_path)
		if copy_err == OK and not _read_valid_payload(bak_tmp_path).is_empty():
			var bak_ren_err: Error = DirAccess.rename_absolute(bak_tmp_path, bak_path)
			if bak_ren_err != OK and FileAccess.file_exists(bak_tmp_path):
				DirAccess.remove_absolute(bak_tmp_path)
		elif FileAccess.file_exists(bak_tmp_path):
			DirAccess.remove_absolute(bak_tmp_path)

	var rename_err: Error = DirAccess.rename_absolute(tmp_path, final_path)
	if rename_err != OK:
		push_error("SaveService: atomic rename failed for '%s'" % final_path)
		if FileAccess.file_exists(tmp_path):
			DirAccess.remove_absolute(tmp_path)
		return false
	return true


func save_slot(slot: int, save_dir: String = DEFAULT_SAVE_DIR) -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		push_error("SaveService: GameStateStore.ref is null")
		return false
	var dir_err: Error = DirAccess.make_dir_recursive_absolute(save_dir)
	if dir_err != OK and dir_err != ERR_ALREADY_EXISTS:
		push_error("SaveService: failed to create directory '%s'" % save_dir)
		return false
	var final_path: String = _slot_path(slot, save_dir)
	var tmp_path: String = "%s.tmp" % final_path
	var bak_path: String = _backup_path(slot, save_dir)
	_cleanup_orphan_temps(final_path)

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
	if LuminaQuestBridge.ref != null and LuminaQuestBridge.ref.is_available():
		var qw_data: Dictionary = LuminaQuestBridge.ref.export_save_dict()
		if not qw_data.is_empty():
			payload["quest_weaver"] = qw_data
	var clean_payload: Dictionary = _sanitize_variant(payload) as Dictionary
	var json_text: String = JSON.stringify(clean_payload, "\t")
	if json_text.is_empty():
		push_error("SaveService: empty serialized JSON for '%s'" % final_path)
		return false

	var f: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		push_error("SaveService: cannot write temp file '%s'" % tmp_path)
		return false
	f.store_string(json_text)
	f.flush()
	var write_err: Error = f.get_error()
	f.close()

	if not _commit_temp_save(tmp_path, final_path, bak_path, write_err):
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
		if FileAccess.file_exists(tmp_restore):
			DirAccess.remove_absolute(tmp_restore)
		if DirAccess.copy_absolute(bak_path, tmp_restore) == OK and not _read_valid_payload(tmp_restore).is_empty():
			if DirAccess.rename_absolute(tmp_restore, path) != OK and FileAccess.file_exists(tmp_restore):
				DirAccess.remove_absolute(tmp_restore)
		elif FileAccess.file_exists(tmp_restore):
			DirAccess.remove_absolute(tmp_restore)
	var state_var: Variant = data.get("state", null)
	if not state_var is Dictionary:
		push_warning("SaveService: missing state dict in '%s'" % path)
		return false
	gs.from_dict(state_var as Dictionary)
	if LuminaQuestBridge.ref != null and LuminaQuestBridge.ref.is_available():
		var qw_var: Variant = data.get("quest_weaver", {})
		var qw_dict: Dictionary = qw_var as Dictionary if qw_var is Dictionary else {}
		LuminaQuestBridge.ref.import_save_dict(qw_dict)
	if save_dir == DEFAULT_SAVE_DIR:
		active_slot = clampi(slot, 1, MAX_SLOTS)
	return true


## Reset aman state Quest Weaver untuk sesi baru / New Game (no-op saat plugin standby).
func reset_quest_weaver_state() -> void:
	if LuminaQuestBridge.ref != null and LuminaQuestBridge.ref.is_available():
		LuminaQuestBridge.ref.reset_all_quests()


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
		"timestamp": maxi(0, _safe_int(data.get("timestamp", 0), 0)),
		"player_name": str(st.get("player_name", meta.get("player_name", "Arka"))),
		"hero_preset_id": str(st.get("hero_preset_id", meta.get("hero_preset_id", String(GameStateStore.DEFAULT_HERO_PRESET)))),
		"level": maxi(1, _safe_int(st.get("level", meta.get("level", 1)), 1)),
		"gold": maxi(0, _safe_int(st.get("gold", meta.get("gold", 0)), 0)),
		"story_stage": maxi(0, _safe_int(st.get("story_stage", meta.get("story_stage", 0)), 0)),
		"location": loc_path,
		"location_name": SaveService.map_display_name(loc_path),
		"world_hour": clampf(_safe_float(st.get("world_hour", meta.get("world_hour", 9.0)), 9.0), 0.0, 23.99),
		"world_day": maxi(1, _safe_int(st.get("world_day", meta.get("world_day", 1)), 1)),
		"play_time_sec": maxf(0.0, _safe_float(st.get("play_time_sec", meta.get("play_time_sec", 0.0)), 0.0)),
	}


func latest_used_slot(save_dir: String = DEFAULT_SAVE_DIR) -> int:
	var best_slot: int = 0
	var best_ts: int = -1
	for s: int in range(1, MAX_SLOTS + 1):
		var info: Dictionary = get_slot_summary(s, save_dir)
		if not bool(info.get("exists", false)):
			continue
		var ts: int = _safe_int(info.get("timestamp", 0), 0)
		if best_slot == 0 or ts >= best_ts:
			best_ts = ts
			best_slot = s
	return best_slot


static func _normalize_map_label(raw_label: String) -> String:
	var clean: String = raw_label.strip_edges().replace("\u2013", "-").replace("\u2014", "-")
	if clean == "Desa Peternakan" or clean.to_lower() == "desa peternakan":
		return "Desa Ternak"
	return clean


static func map_display_name(map_path: String) -> String:
	var trimmed_path: String = map_path.strip_edges()
	if trimmed_path == "Desa Peternakan" or trimmed_path.to_lower() == "desa peternakan":
		return "Desa Ternak"
	var stem: String = trimmed_path.get_file().get_basename().strip_edges()
	if stem.is_empty():
		return str(CANONICAL_MAP_NAMES["village"])
	var stem_lower: String = stem.to_lower()
	if stem_lower == "desa peternakan":
		return "Desa Ternak"
	if CANONICAL_MAP_NAMES.has(stem_lower):
		return str(CANONICAL_MAP_NAMES[stem_lower])
	if CANONICAL_MAP_NAMES.has(stem):
		return str(CANONICAL_MAP_NAMES[stem])
	var key: String = "map_%s" % stem_lower
	var tr_val: String = TranslationServer.translate(key)
	if tr_val != key and not tr_val.strip_edges().is_empty():
		return _normalize_map_label(tr_val)
	if ContinentGeography.CANONICAL_REGION_NAMES.has(stem_lower):
		return _normalize_map_label(str(ContinentGeography.CANONICAL_REGION_NAMES[stem_lower]))
	var rid: StringName = WorldLayout.id_from_path(trimmed_path)
	var reg: Dictionary = WorldLayout.get_region(rid)
	if not reg.is_empty():
		var rname: String = str(reg.get("name", ""))
		if not rname.is_empty():
			return _normalize_map_label(rname)
	for marker: Dictionary in WorldLayout.SPECIAL_MARKERS:
		if str(marker.get("path", "")) == trimmed_path or (marker.get("id", &"") as StringName) == rid:
			var mname: String = str(marker.get("name", ""))
			if not mname.is_empty():
				return _normalize_map_label(mname)
	return stem.replace("_", " ").capitalize()


func delete_slot(slot: int, save_dir: String = DEFAULT_SAVE_DIR) -> void:
	var final_path: String = _slot_path(slot, save_dir)
	var bak_path: String = "%s.bak" % final_path
	var tmp_path: String = "%s.tmp" % final_path
	var bak_tmp_path: String = "%s.bak.tmp" % final_path
	for p: String in [final_path, bak_path, tmp_path, bak_tmp_path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


func migrate(data: Dictionary) -> Dictionary:
	var out: Dictionary = _sanitize_variant(data.duplicate(true)) as Dictionary
	var ver: int = _safe_int(out.get("version", 1), 1)
	if ver < 1:
		ver = 1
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
		elif ver == 4:
			out = _migrate_4_to_5(out)
			ver = 5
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
	else:
		st["flask_max"] = maxi(1, _safe_int(st["flask_max"], 3))
	if not st.has("flask_charges"):
		st["flask_charges"] = st["flask_max"]
	else:
		st["flask_charges"] = maxi(0, _safe_int(st["flask_charges"], _safe_int(st["flask_max"], 3)))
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
	else:
		st["max_mp"] = maxi(1, _safe_int(st["max_mp"], 30))
	if not st.has("mp"):
		st["mp"] = st["max_mp"]
	else:
		st["mp"] = maxi(0, _safe_int(st["mp"], _safe_int(st["max_mp"], 30)))
	if not st.has("magic"):
		st["magic"] = 8
	else:
		st["magic"] = maxi(0, _safe_int(st["magic"], 8))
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
	else:
		st["world_hour"] = clampf(_safe_float(st["world_hour"], 9.0), 0.0, 23.99)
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
	else:
		st["kill_count"] = maxi(0, _safe_int(st["kill_count"], 0))
	if not st.has("craft_count"):
		st["craft_count"] = 0
	else:
		st["craft_count"] = maxi(0, _safe_int(st["craft_count"], 0))
	if not st.has("fish_count"):
		st["fish_count"] = 0
	else:
		st["fish_count"] = maxi(0, _safe_int(st["fish_count"], 0))
	if not st.has("music_volume"):
		st["music_volume"] = 0.75
	else:
		st["music_volume"] = clampf(_safe_float(st["music_volume"], 0.75), 0.0, 1.0)
	if not st.has("sfx_volume"):
		st["sfx_volume"] = 0.85
	else:
		st["sfx_volume"] = clampf(_safe_float(st["sfx_volume"], 0.85), 0.0, 1.0)
	out["state"] = st
	out["version"] = 4
	return out


## v5: busana pemain tersimpan sebagai data; save lama memakai outfit bawaan preset heronya.
func _migrate_4_to_5(data: Dictionary) -> Dictionary:
	var out: Dictionary = data.duplicate(true)
	var st_var: Variant = out.get("state", null)
	if st_var is Dictionary:
		var st: Dictionary = st_var as Dictionary
		if not (st.get("appearance", null) is Dictionary):
			var preset_id: StringName = StringName(str(st.get("hero_preset_id", GameStateStore.DEFAULT_HERO_PRESET)))
			st["appearance"] = GameStateStore.default_appearance_for(preset_id).to_dict()
		out["state"] = st
	out["version"] = 5
	return out
