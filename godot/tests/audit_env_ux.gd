extends SceneTree
## Audit otomatis UX navigasi, konflik interaksi-portal, zona aman NPC-musuh,
## validasi spawn vs air, kepadatan story, & cakupan QuestDatabase.
## Jalankan: Godot --headless --path godot --script res://tests/audit_env_ux.gd

const VIEWPORT_SIZE: Vector2 = Vector2(480.0, 270.0)
const PORTAL_CONFLICT_DIST: float = 40.0
const PROP_CLUTTER_DIST: float = 24.0
const ENEMY_NPC_SAFE_DIST: float = 120.0
const SPAWN_MISMATCH_DIST: float = 48.0
const LOW_STORY_DENSITY_THRESHOLD: float = 2.5

const INTERIORS: Array[Dictionary] = [
	{"id": "home", "name": "Rumah Pemain", "path": "res://maps/interiors/home.tscn"},
	{"id": "home_gallery", "name": "Loteng Koleksi Arka", "path": "res://maps/interiors/home_gallery.tscn"},
	{"id": "inn", "name": "Penginapan Desa", "path": "res://maps/interiors/inn.tscn"},
	{"id": "elderhome", "name": "Rumah Tetua", "path": "res://maps/interiors/elderhome.tscn"},
	{"id": "linahome", "name": "Rumah Lina", "path": "res://maps/interiors/linahome.tscn"},
	{"id": "temple", "name": "Kuil Lumina", "path": "res://maps/interiors/temple.tscn"},
	{"id": "kinn", "name": "Penginapan Kota", "path": "res://maps/interiors/kinn.tscn"},
	{"id": "arsip", "name": "Gedung Arsip", "path": "res://maps/interiors/arsip.tscn"},
	{"id": "cathedral_hall", "name": "Katedral Lumina", "path": "res://maps/interiors/cathedral_hall.tscn"},
	{"id": "arena", "name": "Arena Latihan", "path": "res://maps/interiors/arena.tscn"},
	{"id": "balai_dewan", "name": "Balai Dewan Kota", "path": "res://maps/interiors/balai_dewan.tscn"},
	{"id": "garnisun_hall", "name": "Markas Garnisun", "path": "res://maps/interiors/garnisun_hall.tscn"},
	{"id": "clinic_kitchen", "name": "Klinik Timur & Dapur", "path": "res://maps/interiors/clinic_kitchen.tscn"},
]

var _ran: bool = false
var _found_enemy_flags: Dictionary = {}
var _found_runtime_flags: Dictionary = {}


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	var lines: Array[String] = []
	lines.append("# Laporan Audit Lingkungan, Story & UX — Legenda Lumina")
	lines.append("")
	lines.append("Metrik yang diaudit:")
	lines.append("- **Sightline Frame Awal (`480×270`)**: apakah ada NPC/portal/peti/landmark terlihat saat tiba di titik spawn.")
	lines.append("- **Konflik Portal vs Interaksi (`< %d px`)**: risiko pemain tidak sengaja pindah map saat ingin berinteraksi." % int(PORTAL_CONFLICT_DIST))
	lines.append("- **Zona Aman NPC vs Musuh (`< %d px`)**: risiko pemain diserang saat berbicara dengan NPC." % int(ENEMY_NPC_SAFE_DIST))
	lines.append("- **Validasi Spawn**: konsistensi `WorldLayout.spawn_default` vs `SpawnPoint` `default` serta cek jatuh di petak air (`GroundWater` & `GroundTerrain` non-jembatan).")
	lines.append("- **Kedekatan Prop/Pohon ke NPC/Peti (`< %d px`)**: risiko visual tertutup atau jalur sempit." % int(PROP_CLUTTER_DIST))
	lines.append("- **Dead-Zone (`480×270`) & Kepadatan Story**: layar kosong atau kepadatan `< %.1f` elemen/layar." % LOW_STORY_DENSITY_THRESHOLD)
	lines.append("- **Cakupan `QuestDatabase`**: verifikasi target flag bos/musuh & path map di seluruh quest.")
	lines.append("")

	var total_issues: int = 0
	var region_rows: Array[String] = []
	lines.append("## 1. Wilayah Luar (WorldLayout)")
	lines.append("")
	for k: Variant in WorldLayout.REGIONS.keys():
		var rid: StringName = k as StringName
		var reg: Dictionary = WorldLayout.REGIONS[rid]
		var reg_rect: Rect2i = reg["rect"]
		var stats: Dictionary = {}
		var issues: int = _audit_map(
			str(reg["name"]),
			str(reg["path"]),
			Vector2(reg_rect.size),
			reg.get("spawn_default", Vector2.ZERO) as Vector2,
			lines,
			stats
		)
		total_issues += issues
		var screens: int = int(stats.get("screens", 1))
		var density: float = float(stats.get("story_count", 0)) / float(maxi(1, screens))
		region_rows.append("| %s | %dx%d (%d layar) | %d | %d | %d | %.1f |" % [
			str(reg["name"]),
			reg_rect.size.x,
			reg_rect.size.y,
			screens,
			int(stats.get("npc_count", 0)),
			int(stats.get("interaction_count", 0)),
			int(stats.get("enemy_count", 0)),
			density,
		])

	lines.append("### Ringkasan Kepadatan Story Wilayah Luar")
	lines.append("")
	lines.append("| Wilayah | Ukuran (Layar 480×270) | NPC | Peti/Spot | Musuh | Kepadatan Elemen/Layar |")
	lines.append("| --- | --- | ---: | ---: | ---: | ---: |")
	for row: String in region_rows:
		lines.append(row)
	lines.append("")

	lines.append("## 2. Peta khusus dan interior")
	lines.append("")
	var special_map_issues: int = 0
	for item: Dictionary in WorldLayout.SPECIAL_MARKERS + INTERIORS:
		var dummy_stats: Dictionary = {}
		var issues: int = _audit_map(
			str(item["name"]),
			str(item["path"]),
			Vector2.ZERO,
			Vector2.ZERO,
			lines,
			dummy_stats
		)
		special_map_issues += issues
	total_issues += special_map_issues
	if special_map_issues == 0:
		lines.append("Tidak ada temuan spasial pada %d peta khusus dan %d interior." % [WorldLayout.SPECIAL_MARKERS.size(), INTERIORS.size()])
		lines.append("")

	total_issues += _audit_quest_coverage(lines)

	lines.append("---")
	lines.append("**Total temuan audit: %d**" % total_issues)

	var report_text: String = "\n".join(lines)
	var write_enabled: bool = OS.get_environment("AUDIT_WRITE") != "0"
	var custom_out: String = OS.get_environment("AUDIT_OUT").strip_edges()
	var out_path: String = custom_out if not custom_out.is_empty() else "res://tests/ENV_UX_REPORT.md"
	if write_enabled:
		var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
		if f != null:
			f.store_string(report_text + "\n")
			f.close()
		print_rich("[b]Audit selesai. Total temuan: %d -> %s[/b]" % [total_issues, out_path])
	else:
		print_rich("[b]Audit selesai (dry-run). Total temuan: %d[/b]" % total_issues)
	quit(0)
	return true


func _audit_map(
	map_name: String,
	scene_path: String,
	map_size: Vector2,
	default_spawn: Vector2,
	lines: Array[String],
	out_stats: Dictionary
) -> int:
	var packed: PackedScene = ResourceLoader.load(scene_path) as PackedScene
	if packed == null:
		lines.append("### %s (`%s`)" % [map_name, scene_path])
		lines.append("- [ERROR] Gagal memuat scene.")
		lines.append("")
		return 1

	var root_node: Node2D = packed.instantiate() as Node2D
	if root_node == null:
		return 0
	var audit_rid: StringName = WorldLayout.id_from_path(scene_path)
	if WorldLayout.is_benua_id(audit_rid):
		WorldSecretsSpawner.attach_to_region(root_node, audit_rid)
	else:
		WorldSecretsSpawner.attach_standalone_map(root_node, scene_path)

	var spawns: Array[Dictionary] = []
	var portals: Array[Dictionary] = []
	var interactables: Array[Dictionary] = []
	var npcs: Array[Dictionary] = []
	var enemies: Array[Dictionary] = []
	var story_elements: Array[Dictionary] = []
	var obstacles: Array[Dictionary] = []
	var counters: Dictionary = {
		"npc": 0,
		"silent_npcs": [],
		"interaction": 0,
		"enemy": 0,
	}

	_collect_nodes(root_node, Vector2.ZERO, spawns, portals, interactables, npcs, enemies, story_elements, obstacles, counters)

	var findings: Array[String] = []

	# 0. Konsistensi WorldLayout.spawn_default vs SpawnPoint default & cek petak air
	var scene_default_pos: Vector2 = Vector2.ZERO
	var has_scene_default: bool = false
	for sp: Dictionary in spawns:
		if sp["id"] == &"default":
			has_scene_default = true
			scene_default_pos = sp["pos"] as Vector2
			break
	if default_spawn != Vector2.ZERO:
		if has_scene_default and default_spawn.distance_to(scene_default_pos) > SPAWN_MISMATCH_DIST:
			findings.append("- **Inkonsistensi Spawn Default**: `WorldLayout.spawn_default` %s berbeda jauh dari `SpawnPoint` `default` %s (%.1f px)." % [
				str(default_spawn), str(scene_default_pos), default_spawn.distance_to(scene_default_pos),
			])
		if not has_scene_default:
			spawns.append({"id": &"default_layout", "pos": default_spawn})

	for sp: Dictionary in spawns:
		var spos: Vector2 = sp["pos"] as Vector2
		if is_spawn_in_water(root_node, spos, audit_rid):
			findings.append("- **Spawn di Atas Air**: titik spawn `%s` %s berada di atas petak air tanpa jembatan." % [str(sp["id"]), str(spos)])

	# 1. Sightline Frame Awal
	for sp: Dictionary in spawns:
		var spos: Vector2 = sp["pos"] as Vector2
		var half: Vector2 = VIEWPORT_SIZE * 0.5
		var view_rect: Rect2 = Rect2(spos - half, VIEWPORT_SIZE)
		if map_size != Vector2.ZERO:
			view_rect.position.x = clampf(view_rect.position.x, 0.0, maxf(0.0, map_size.x - VIEWPORT_SIZE.x))
			view_rect.position.y = clampf(view_rect.position.y, 0.0, maxf(0.0, map_size.y - VIEWPORT_SIZE.y))
		var visible_landmarks: int = 0
		for el: Dictionary in story_elements:
			if view_rect.has_point(el["pos"] as Vector2):
				visible_landmarks += 1
		if visible_landmarks == 0:
			findings.append("- **Sightline kosong** di spawn `%s` %s: tidak ada NPC, portal, peti, bangunan, atau prop cerita dalam frame awal `480×270`." % [str(sp["id"]), str(spos)])

	# 2. Konflik Portal vs Interactable
	for p: Dictionary in portals:
		var ppos: Vector2 = p["pos"] as Vector2
		for it: Dictionary in interactables:
			var ipos: Vector2 = it["pos"] as Vector2
			var d: float = ppos.distance_to(ipos)
			if d < PORTAL_CONFLICT_DIST:
				findings.append("- **Konflik Portal-Interaksi** (%.1f px): `%s` %s terlalu dekat dengan portal `%s` %s." % [
					d, str(it["name"]), str(ipos), str(p["name"]), str(ppos),
				])

	# 3. Zona Aman NPC vs Musuh
	for npc: Dictionary in npcs:
		var npos: Vector2 = npc["pos"] as Vector2
		for en: Dictionary in enemies:
			var epos: Vector2 = en["pos"] as Vector2
			var d: float = npos.distance_to(epos)
			if d < ENEMY_NPC_SAFE_DIST:
				findings.append("- **Musuh Terlalu Dekat NPC** (%.1f px): musuh `%s` %s berisiko menyerang pemain saat berinteraksi dengan `%s` %s." % [
					d, str(en["name"]), str(epos), str(npc["name"]), str(npos),
				])

	# 4. Kedekatan Prop/Pohon ke Interactable (kecuali peti rahasia kanopi yang memang bersembunyi di bawah tajuk)
	for it: Dictionary in interactables:
		var it_name: String = str(it["name"])
		if it_name.contains("CanopyChest"):
			continue
		var ipos: Vector2 = it["pos"] as Vector2
		for ob: Dictionary in obstacles:
			var opos: Vector2 = ob["pos"] as Vector2
			var d: float = ipos.distance_to(opos)
			if d < PROP_CLUTTER_DIST:
				findings.append("- **Risiko Tertutup/Sempit** (%.1f px): `%s` %s sangat dekat dengan `%s` %s." % [
					d, it_name, str(ipos), str(ob["name"]), str(opos),
				])

	# 5. NPC tanpa dialog/toko/skill
	var silent_list: Array = counters["silent_npcs"] as Array
	for sname: Variant in silent_list:
		findings.append("- **NPC Hampa Narasi**: `%s` tidak memiliki `dialogue`, `shop_id`, maupun `teach_skill_id`." % str(sname))

	# 6. Dead-Zone & Kepadatan Story (wilayah luar)
	var screens_count: int = 1
	if map_size != Vector2.ZERO:
		var cols: int = maxi(1, int(floor(map_size.x / VIEWPORT_SIZE.x)))
		var rows: int = maxi(1, int(floor(map_size.y / VIEWPORT_SIZE.y)))
		screens_count = cols * rows
		var dead_cells: Array[String] = []
		for r: int in range(rows):
			for c: int in range(cols):
				var cell_rect: Rect2 = Rect2(
					Vector2(float(c) * VIEWPORT_SIZE.x, float(r) * VIEWPORT_SIZE.y),
					VIEWPORT_SIZE
				)
				var count_in_cell: int = 0
				for el: Dictionary in story_elements:
					if cell_rect.has_point(el["pos"] as Vector2):
						count_in_cell += 1
				if count_in_cell == 0:
					dead_cells.append("(%d,%d center=%s)" % [c, r, str(cell_rect.get_center())])
		if not dead_cells.is_empty():
			findings.append("- **Dead-Zone Story/UX** (%d/%d layar `480×270` kosong): %s" % [
				dead_cells.size(), screens_count, ", ".join(dead_cells),
			])
		var density: float = float(story_elements.size()) / float(screens_count)
		if density < LOW_STORY_DENSITY_THRESHOLD:
			findings.append("- **Kepadatan Story Rendah** (%.1f elemen/layar < %.1f): pertimbangkan menambah prop lore, NPC pengembara, atau landmark." % [
				density, LOW_STORY_DENSITY_THRESHOLD,
			])

	out_stats["screens"] = screens_count
	out_stats["story_count"] = story_elements.size()
	out_stats["npc_count"] = int(counters["npc"])
	out_stats["interaction_count"] = int(counters["interaction"])
	out_stats["enemy_count"] = int(counters["enemy"])

	if not findings.is_empty():
		lines.append("### %s (`%s`)" % [map_name, scene_path.get_file()])
		lines.append("Ringkasan: %d spawn, %d portal, %d interaktif, %d elemen cerita/hidup." % [
			spawns.size(), portals.size(), interactables.size(), story_elements.size(),
		])
		for f_line: String in findings:
			lines.append(f_line)
		lines.append("")

	root_node.free()
	return findings.size()


static func is_point_on_bridge(root_node: Node2D, local_pos: Vector2, region_id: StringName) -> bool:
	if BridgesData.LIST.has(region_id):
		var rects: Array = BridgesData.LIST[region_id] as Array
		for r_var: Variant in rects:
			var br: Rect2i = r_var as Rect2i
			if Rect2(Vector2(br.position), Vector2(br.size)).has_point(local_pos):
				return true
	if root_node != null:
		for ch: Node in root_node.get_children():
			if ch is Sprite2D and String(ch.name).begins_with("Bridge"):
				var bspr: Sprite2D = ch as Sprite2D
				if bspr.texture != null:
					var bsz: Vector2 = bspr.texture.get_size() * bspr.scale
					var bpos: Vector2 = bspr.position - (bsz * 0.5 if bspr.centered else Vector2.ZERO)
					if Rect2(bpos, bsz).has_point(local_pos):
						return true
	return false


static func is_spawn_in_water(root_node: Node2D, local_pos: Vector2, region_id: StringName = &"") -> bool:
	if root_node == null:
		return false
	if is_point_on_bridge(root_node, local_pos, region_id):
		return false
	var water_layer: TileMapLayer = root_node.get_node_or_null("GroundWater") as TileMapLayer
	if water_layer != null:
		var wcell: Vector2i = water_layer.local_to_map(water_layer.to_local(local_pos))
		if water_layer.get_cell_source_id(wcell) != -1:
			return true
	var gter: TileMapLayer = root_node.get_node_or_null("GroundTerrain") as TileMapLayer
	if gter != null:
		var tcell: Vector2i = Vector2i(floori(local_pos.x / 16.0), floori(local_pos.y / 16.0))
		if gter.get_cell_source_id(tcell) != -1:
			var ac: Vector2i = gter.get_cell_atlas_coords(tcell)
			if ac.x >= 12 and (ac.y == 0 or ac.y == 1):
				return true
	return false


static func collect_known_world_flags(enemy_flags: Dictionary = {}, runtime_flags: Dictionary = {}) -> Dictionary:
	var known: Dictionary = enemy_flags.duplicate()
	for rk: Variant in runtime_flags.keys():
		known[str(rk)] = true
	for entry: Dictionary in CollectionDatabase.ENTRIES:
		var collection_flag: String = str(entry.get("flag", &""))
		if not collection_flag.is_empty():
			known[collection_flag] = true
	for bk: String in FishingSpot.CURIO_BOTTLE_KEYS:
		if not bk.is_empty():
			known[bk] = true
	for rs_var: Variant in WorldSecretsSpawner.RUNESTONES.values():
		var rs: Dictionary = rs_var as Dictionary
		var rfk: String = str(rs.get("flag", ""))
		if not rfk.is_empty():
			known[rfk] = true
	for cc_var: Variant in WorldSecretsSpawner.CANOPY_CHESTS.values():
		var cc: Dictionary = cc_var as Dictionary
		var cck: String = str(cc.get("chest_id", &""))
		if not cck.is_empty():
			known["chest_" + cck] = true
	for cfg_var: Variant in WorldEnvBinder.REGIONAL_CLUE_PROPS.values():
		var cfg: Dictionary = cfg_var as Dictionary
		var fk: String = str(cfg.get("flag_key", &""))
		if not fk.is_empty():
			known[fk] = true
	var re: RegEx = RegEx.new()
	re.compile("(?:set_flag\\(&\"|flags\\[\"|flag_to_set\\s*=\\s*&\"|persist_flag\\s*=\\s*&\")([a-zA-Z0-9_]+)\"")
	var configure_re: RegEx = RegEx.new()
	configure_re.compile("configure\\([^\\n\\)]*&\"([a-zA-Z0-9_]+)\"")
	var scan_scripts: Array[String] = [
		"res://systems/npc/npc.gd",
		"res://autoload/game_state.gd",
		"res://systems/world/world_prop_interactable.gd",
		"res://systems/world/world_secrets_spawner.gd",
		"res://systems/world/destructible_prop.gd",
	]
	for spath: String in scan_scripts:
		var txt: String = FileAccess.get_file_as_string(spath)
		for m: RegExMatch in re.search_all(txt):
			known[m.get_string(1)] = true
		for mc: RegExMatch in configure_re.search_all(txt):
			known[mc.get_string(1)] = true
	return known


func _collect_known_world_flags() -> Dictionary:
	return collect_known_world_flags(_found_enemy_flags, _found_runtime_flags)


static func audit_quest_list(quests: Array, known_flags: Dictionary) -> Array[String]:
	var q_findings: Array[String] = []
	for q_var: Variant in quests:
		var q: Dictionary = q_var as Dictionary
		var qid: String = str(q.get("id", &""))
		var kind: String = str(q.get("kind", ""))
		var keys: Array = q.get("keys", []) as Array
		if kind == "flag_any" or kind == "flag_all":
			var missing: Array[String] = []
			for fk: Variant in keys:
				var fstr: String = str(fk)
				if fstr.begins_with("env_"):
					continue
				if not known_flags.has(fstr):
					missing.append(fstr)
			if not missing.is_empty() and (kind == "flag_all" or missing.size() == keys.size()):
				q_findings.append("- **Target misi tidak ditemukan** — misi `%s` membutuhkan penanda `%s`." % [
					qid, ", ".join(missing),
				])
		elif kind == "flag_count":
			var target_cnt: int = maxi(1, int(q.get("target", 1)))
			var valid_cnt: int = 0
			var missing_fc: Array[String] = []
			for fk: Variant in keys:
				var fstr: String = str(fk)
				if fstr.begins_with("env_") or known_flags.has(fstr):
					valid_cnt += 1
				else:
					missing_fc.append(fstr)
			if valid_cnt < target_cnt:
				q_findings.append("- **Target misi `flag_count` kurang** — misi `%s` butuh %d penanda valid, ditemukan %d (hilang: `%s`)." % [
					qid, target_cnt, valid_cnt, ", ".join(missing_fc),
				])
		elif kind == "visited_any" or kind == "visited_all":
			for mp: Variant in keys:
				if not ResourceLoader.exists(str(mp)):
					q_findings.append("- **Path Quest Tidak Valid**: quest `%s` merujuk `%s` yang tidak ditemukan." % [qid, str(mp)])
		elif kind == "count_or_visited":
			var vkeys: Array = q.get("visited_keys", []) as Array
			for mp: Variant in vkeys:
				if not ResourceLoader.exists(str(mp)):
					q_findings.append("- **Path Quest Tidak Valid**: quest `%s` merujuk `%s` yang tidak ditemukan." % [qid, str(mp)])
	return q_findings


func _audit_quest_coverage(lines: Array[String]) -> int:
	var known_flags: Dictionary = _collect_known_world_flags()
	var q_findings: Array[String] = audit_quest_list(QuestDatabase.QUESTS, known_flags)

	lines.append("## 3. Cakupan QuestDatabase")
	lines.append("")
	if q_findings.is_empty():
		lines.append("Semua misi berbasis penanda bos, runtime, atau kunjungan memiliki target yang tersedia.")
		lines.append("")
	else:
		for qf: String in q_findings:
			lines.append(qf)
		lines.append("")
	return q_findings.size()


func _is_owned_interactable(node: Node) -> bool:
	var p: Node = node.get_parent()
	return p is NpcActor or p is ChestProp or p is FishingSpot or p is BedInteractable or p is MiningNode or p is LightShrine


func _collect_nodes(
	node: Node,
	parent_pos: Vector2,
	spawns: Array[Dictionary],
	portals: Array[Dictionary],
	interactables: Array[Dictionary],
	npcs: Array[Dictionary],
	enemies: Array[Dictionary],
	story_elements: Array[Dictionary],
	obstacles: Array[Dictionary],
	counters: Dictionary
) -> void:
	var cur_pos: Vector2 = parent_pos
	if node is Node2D:
		cur_pos = parent_pos + (node as Node2D).position

	if node is SpawnPoint:
		var sp: SpawnPoint = node as SpawnPoint
		spawns.append({"id": sp.spawn_id, "pos": cur_pos})
	elif node is Portal:
		portals.append({"name": node.name, "pos": cur_pos})
		story_elements.append({"name": node.name, "pos": cur_pos})
	elif node is NpcActor:
		var npc: NpcActor = node as NpcActor
		counters["npc"] = int(counters["npc"]) + 1
		if npc.dialogue == null and npc.shop_id == &"" and npc.teach_skill_id == &"":
			(counters["silent_npcs"] as Array).append(npc.name)
		var entry: Dictionary = {"name": node.name, "pos": cur_pos}
		interactables.append(entry)
		npcs.append(entry)
		story_elements.append(entry)
	elif node is ChestProp or node is FishingSpot or node is MiningNode or node is LightShrine:
		counters["interaction"] = int(counters["interaction"]) + 1
		var entry: Dictionary = {"name": node.name, "pos": cur_pos}
		interactables.append(entry)
		story_elements.append(entry)
	elif node is DestructibleProp:
		var dp: DestructibleProp = node as DestructibleProp
		if dp.persist_flag != &"":
			_found_runtime_flags[str(dp.persist_flag)] = true
		if dp.prop_kind == "cracked_wall":
			story_elements.append({"name": node.name, "pos": cur_pos})
	elif node is BedInteractable:
		var entry: Dictionary = {"name": node.name, "pos": cur_pos}
		interactables.append(entry)
		story_elements.append(entry)
	elif node is Interactable:
		if not _is_owned_interactable(node):
			var entry: Dictionary = {"name": node.name, "pos": cur_pos}
			interactables.append(entry)
			story_elements.append(entry)
	elif node is EnemyBase:
		var en: EnemyBase = node as EnemyBase
		counters["enemy"] = int(counters["enemy"]) + 1
		enemies.append({"name": node.name, "pos": cur_pos})
		story_elements.append({"name": node.name, "pos": cur_pos})
		if en.data != null and en.data.is_boss and en.data.boss_flag != &"":
			_found_enemy_flags[str(en.data.boss_flag)] = true
	elif node is AmbientAnimal:
		story_elements.append({"name": node.name, "pos": cur_pos})
	elif node is BuildingProp or node is ModularHouse:
		story_elements.append({"name": node.name, "pos": cur_pos})
		obstacles.append({"name": node.name, "pos": cur_pos})
	elif node is NatureProp:
		story_elements.append({"name": node.name, "pos": cur_pos})
	elif node is SproutTree:
		obstacles.append({"name": node.name, "pos": cur_pos})

	for child: Node in node.get_children():
		_collect_nodes(child, cur_pos, spawns, portals, interactables, npcs, enemies, story_elements, obstacles, counters)
