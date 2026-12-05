extends SceneTree
## Suite tes headless mandiri Tugas 6: Keluarga Golem 2D Flat 1:1 (golem, golemi, Bos golemk — 0 mixels, 0 #000000).

var _passed: int = 0
var _failed: int = 0
var _done: bool = false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL: %s[/color]" % msg)


func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	_run_suite()
	print_rich("Golem Family 2D Test: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _run_suite() -> void:
	var enemy_scene: PackedScene = ResourceLoader.load("res://systems/enemies/enemy_base.tscn") as PackedScene
	_assert(enemy_scene != null, "enemy_base.tscn dapat dimuat")
	if enemy_scene == null:
		return

	var prev_boss: bool = bool(GameStateStore.ref.get_flag(&"boss_golemk", false))
	GameStateStore.ref.set_flag(&"boss_golemk", false)

	var specs: Array[Array] = [
		["res://data/enemies/golem.tres",  "res://assets/art/monsters/esh_golem.png",  Vector2i(204, 136), 95,  22, false, &""],
		["res://data/enemies/golemi.tres", "res://assets/art/monsters/esh_golemi.png", Vector2i(56, 54),   155, 27, false, &""],
		["res://data/enemies/golemk.tres", "res://assets/art/monsters/esh_golemk.png", Vector2i(76, 72),   450, 25, true,  &"boss_golemk"],
	]
	var golem_row_counts: Array[int] = [4, 6, 2, 2, 4, 6, 6, 5, 6, 4, 3, 4, 4, 6]
	var f0_heights: Dictionary = {}

	for sp: Array in specs:
		var tres_path: String = str(sp[0])
		var tex_path: String = str(sp[1])
		var fsize: Vector2i = sp[2] as Vector2i
		var exp_hp: int = int(sp[3])
		var exp_atk: int = int(sp[4])
		var exp_boss: bool = bool(sp[5])
		var exp_flag: StringName = sp[6] as StringName

		var ed: EnemyData = ResourceLoader.load(tres_path) as EnemyData
		_assert(ed != null, "Load %s" % tres_path)
		if ed == null:
			continue
		var id_s: String = String(ed.id)
		_assert(ed.sprite_sheet != null and ed.sprite_sheet.resource_path == tex_path, "%s pakai %s" % [id_s, tex_path])
		_assert(ed.frame_size == fsize, "%s frame_size == %s" % [id_s, str(fsize)])
		_assert(is_equal_approx(ed.sprite_scale, 1.0), "%s sprite_scale == 1.0 (0 mixels)" % id_s)
		_assert(ed.sprite_tint == Color(1.0, 1.0, 1.0, 1.0), "%s sprite_tint == putih murni (0 tint recolor)" % id_s)
		_assert(ed.max_hp == exp_hp and ed.attack == exp_atk and ed.is_boss == exp_boss and ed.boss_flag == exp_flag,
			"%s stat tempur & boss_flag tetap utuh" % id_s)

		var img: Image = ed.sprite_sheet.get_image()
		var grid_cols: int = 6 if id_s == "golem" else 4
		var grid_rows: int = 14 if id_s == "golem" else 6
		var exp_w: int = fsize.x * grid_cols
		var exp_h: int = fsize.y * grid_rows
		_assert(img != null and img.get_width() == exp_w and img.get_height() == exp_h,
			"%s ukuran PNG tepat %dx%d" % [id_s, exp_w, exp_h])
		if img != null:
			var black_px: int = 0
			var non_empty: int = 0
			var unclipped: int = 0
			var expected_cells: int = 0
			for r: int in range(grid_rows):
				var cols_in_row: int = golem_row_counts[r] if id_s == "golem" else 4
				expected_cells += cols_in_row
				var min_solid_px: int = 16 if (id_s == "golem" and r >= 9) else 120
				for c: int in range(cols_in_row):
					var min_x: int = 999
					var max_x: int = -1
					var min_y: int = 999
					var max_y: int = -1
					var solid_cnt: int = 0
					for ly: int in range(fsize.y):
						for lx: int in range(fsize.x):
							var px: Color = img.get_pixel(c * fsize.x + lx, r * fsize.y + ly)
							if px.a > 0.01:
								solid_cnt += 1
								if lx < min_x:
									min_x = lx
								if lx > max_x:
									max_x = lx
								if ly < min_y:
									min_y = ly
								if ly > max_y:
									max_y = ly
								if px.r8 == 0 and px.g8 == 0 and px.b8 == 0:
									black_px += 1
					if solid_cnt >= min_solid_px:
						non_empty += 1
					if min_y >= 1 and min_x >= 1 and max_x <= fsize.x - 2:
						unclipped += 1
					if r == 0 and c == 0 and max_y >= min_y:
						f0_heights[id_s] = max_y - min_y + 1
			_assert(black_px == 0, "%s memiliki 0 piksel #000000 (dapat %d)" % [id_s, black_px])
			_assert(non_empty == expected_cells, "%s semua %d sel aktif terisi (dapat %d)" % [id_s, expected_cells, non_empty])
			_assert(unclipped == expected_cells, "%s semua %d sel aktif bebas kliping tepi (dapat %d)" % [id_s, expected_cells, unclipped])

		# BestiaryDatabase.preview_texture wajib cocok 1:1
		var btex: AtlasTexture = BestiaryDatabase.preview_texture(ed) as AtlasTexture
		_assert(btex != null and btex.atlas != null and btex.atlas.resource_path == tex_path and btex.region == Rect2(0.0, 0.0, float(fsize.x), float(fsize.y)),
			"Bestiary preview %s cocok 1:1 dengan %s (%s)" % [id_s, tex_path.get_file(), str(fsize)])

		# Instansiasi EnemyBase memiliki seluruh 6 animasi
		var eb: EnemyBase = enemy_scene.instantiate() as EnemyBase
		eb.data = ed
		root.add_child(eb)
		_assert(eb.sprite.sprite_frames != null, "EnemyBase(%s) punya SpriteFrames" % id_s)
		if eb.sprite.sprite_frames != null:
			for anm: StringName in [&"idle", &"move", &"wind", &"atk", &"hurt", &"alert"]:
				_assert(eb.sprite.sprite_frames.has_animation(anm), "%s punya animasi '%s'" % [id_s, String(anm)])
			if id_s == "golem":
				for g_anm: StringName in [&"punch", &"slam", &"throw", &"dead", &"dormant", &"awaken"]:
					_assert(eb.sprite.sprite_frames.has_animation(g_anm), "golem punya animasi aksi '%s'" % String(g_anm))
				_assert(eb.is_sleeping_golem() and eb.sprite.animation == &"dormant", "golem mulai dalam pose tidur gundukan batu (dormant)")
				var awk_dur: float = eb.start_golem_awaken()
				_assert(awk_dur > 0.8 and eb.is_waking_golem() and eb.sprite.animation == &"awaken", "start_golem_awaken memutar animasi menyusun tubuh (awaken)")
				eb._golem_waking_t = 0.0
				eb.prepare_attack_pattern()
				_assert(eb._golem_pattern == &"punch" and not eb.uses_ranged_attack(), "Pola serang ke-1 golem = punch (melee)")
				eb.prepare_attack_pattern()
				_assert(eb._golem_pattern == &"throw" and eb.uses_ranged_attack(), "Pola serang ke-2 golem = throw (lempar batu)")
				eb.fire_ranged_projectile()
				var spawned_boulder: bool = false
				for ch_r: Node in root.get_children():
					if ch_r is Projectile and (ch_r as Projectile).kind == &"golem_rock":
						spawned_boulder = true
						ch_r.free()
				_assert(spawned_boulder, "Rock Throw memunculkan Projectile kind == golem_rock")
				eb.prepare_attack_pattern()
				eb.prepare_attack_pattern()
				_assert(eb._golem_pattern == &"slam" and eb.uses_ranged_attack(), "Pola serang ke-4 golem = slam (Ground Slam AoE)")
				eb.fire_ranged_projectile()
				var spawned_slam_fissure: bool = false
				for ch_f: Node in root.get_children():
					if ch_f.name.begins_with("GroundFissure"):
						spawned_slam_fissure = true
				_assert(spawned_slam_fissure, "Ground Slam golem memunculkan VFX retakan tanah GroundFissure")
				eb._golem_pattern = &"punch"
				eb.trigger_melee_ground_impact()
				var fissure_cnt: int = 0
				for ch_f2: Node in root.get_children():
					if ch_f2 is SlashVfx.GroundFissureNode:
						fissure_cnt += 1
						ch_f2.free()
					elif ch_f2 is AnimatedSprite2D or (ch_f2.get_class() == "Node2D" and ch_f2 != eb):
						ch_f2.free()
				_assert(fissure_cnt == 2, "Punch Smash golem juga memunculkan VFX retakan tanah terarah (total %d)" % fissure_cnt)
		root.remove_child(eb)
		eb.free()

	# Skala Golem Batu raksasa (~5x badan MC sesuai konsep pemilik) & hierarki Bos Golem Purba > Golem Es
	var hk: int = int(f0_heights.get("golemk", 0))
	var hg: int = int(f0_heights.get("golem", 0))
	var hi: int = int(f0_heights.get("golemi", 99))
	_assert(hg >= 96,
		"Tinggi native 1:1 golem raksasa >= 96px (~5x badan MC, dapat %dpx)" % hg)
	_assert(hk >= hi + 14,
		"Hierarki tinggi native 1:1 golemk (%dpx) > golemi (%dpx)" % [hk, hi])

	# Verifikasi Bestiary & spawn live: BossGolemK di cave.tscn, Golem Batu berlumut di deepwood.tscn, & GolemIce1 di snow.tscn
	var golem_map_key: String = ""
	for b_ent: Dictionary in BestiaryDatabase.ENTRIES:
		if (b_ent["id"] as StringName) == &"golem":
			golem_map_key = str(b_ent["map_key"])
	_assert(golem_map_key == "map_deepwood", "Habitat Bestiary golem = map_deepwood (dapat '%s')" % golem_map_key)

	var cave_ps: PackedScene = ResourceLoader.load("res://maps/cave.tscn") as PackedScene
	_assert(cave_ps != null, "Load res://maps/cave.tscn")
	if cave_ps != null:
		var cave_i: Node2D = cave_ps.instantiate() as Node2D
		root.add_child(cave_i)
		var ys_c: Node = cave_i.get_node_or_null(^"YSorted")
		var boss_k: EnemyBase = ys_c.get_node_or_null(^"BossGolemK") as EnemyBase if ys_c != null else null
		var golem_c1: EnemyBase = ys_c.get_node_or_null(^"GolemC1") as EnemyBase if ys_c != null else null
		_assert(boss_k != null and boss_k.data != null and boss_k.data.frame_size == Vector2i(76, 72) and is_equal_approx(boss_k.sprite.scale.x, 1.0),
			"cave.tscn BossGolemK berjalan 1:1 (76x72, scale 1.0)")
		_assert(golem_c1 == null, "cave.tscn tidak lagi men-spawn GolemC1 (dipindah ke Hutan Dalam)")
		root.remove_child(cave_i)
		cave_i.free()

	var dw_ps: PackedScene = ResourceLoader.load("res://maps/deepwood.tscn") as PackedScene
	_assert(dw_ps != null, "Load res://maps/deepwood.tscn")
	if dw_ps != null:
		var dw_i: Node2D = dw_ps.instantiate() as Node2D
		root.add_child(dw_i)
		_assert(dw_i.get_node_or_null(^"GroundTerrain") != null, "deepwood.tscn mempertahankan GroundTerrain")
		var ys_dw: Node = dw_i.get_node_or_null(^"YSorted")
		var golem_dw1: EnemyBase = ys_dw.get_node_or_null(^"GolemDw1") as EnemyBase if ys_dw != null else null
		var golem_dw2: EnemyBase = ys_dw.get_node_or_null(^"GolemDw2") as EnemyBase if ys_dw != null else null
		_assert(golem_dw1 != null and golem_dw1.data != null and golem_dw1.data.frame_size == Vector2i(204, 136) and is_equal_approx(golem_dw1.sprite.scale.x, 1.0),
			"deepwood.tscn GolemDw1 berjalan 1:1 raksasa (204x136, scale 1.0)")
		_assert(golem_dw2 != null and golem_dw2.data != null and golem_dw2.data.id == &"golem",
			"deepwood.tscn GolemDw2 aktif di Hutan Dalam")
		root.remove_child(dw_i)
		dw_i.free()

	var snow_ps: PackedScene = ResourceLoader.load("res://maps/snow.tscn") as PackedScene
	_assert(snow_ps != null, "Load res://maps/snow.tscn")
	if snow_ps != null:
		var snow_i: Node2D = snow_ps.instantiate() as Node2D
		root.add_child(snow_i)
		var ys_s: Node = snow_i.get_node_or_null(^"YSorted")
		var golem_i1: EnemyBase = ys_s.get_node_or_null(^"GolemIce1") as EnemyBase if ys_s != null else null
		_assert(golem_i1 != null and golem_i1.data != null and golem_i1.data.sprite_sheet.resource_path == "res://assets/art/monsters/esh_golemi.png" and golem_i1.sprite.modulate == Color(1.0, 1.0, 1.0, 1.0),
			"snow.tscn GolemIce1 pakai esh_golemi.png tanpa tint biru murahan")
		root.remove_child(snow_i)
		snow_i.free()

	GameStateStore.ref.set_flag(&"boss_golemk", prev_boss)
