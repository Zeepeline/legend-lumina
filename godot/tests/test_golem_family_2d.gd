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
		["res://data/enemies/golem.tres",  "res://assets/art/monsters/esh_golem.png",  Vector2i(56, 54), 95,  22, false, &""],
		["res://data/enemies/golemi.tres", "res://assets/art/monsters/esh_golemi.png", Vector2i(56, 54), 155, 27, false, &""],
		["res://data/enemies/golemk.tres", "res://assets/art/monsters/esh_golemk.png", Vector2i(76, 72), 450, 25, true,  &"boss_golemk"],
	]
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
		var exp_w: int = fsize.x * 4
		var exp_h: int = fsize.y * 6
		_assert(img != null and img.get_width() == exp_w and img.get_height() == exp_h,
			"%s ukuran PNG tepat %dx%d" % [id_s, exp_w, exp_h])
		if img != null:
			var black_px: int = 0
			var non_empty: int = 0
			var unclipped: int = 0
			for r: int in range(6):
				for c: int in range(4):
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
					if solid_cnt > 120:
						non_empty += 1
					if min_y >= 1 and min_x >= 1 and max_x <= fsize.x - 2:
						unclipped += 1
					if r == 0 and c == 0 and max_y >= min_y:
						f0_heights[id_s] = max_y - min_y + 1
			_assert(black_px == 0, "%s memiliki 0 piksel #000000 (dapat %d)" % [id_s, black_px])
			_assert(non_empty == 24, "%s semua 24 sel terisi (dapat %d)" % [id_s, non_empty])
			_assert(unclipped == 24, "%s semua 24 sel bebas kliping tepi (dapat %d)" % [id_s, unclipped])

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
		root.remove_child(eb)
		eb.free()

	# Hierarki tinggi visual native 1:1 Bos Golem Purba > Golem biasa & Golem Es
	var hk: int = int(f0_heights.get("golemk", 0))
	var hg: int = int(f0_heights.get("golem", 99))
	var hi: int = int(f0_heights.get("golemi", 99))
	_assert(hk >= hg + 14 and hk >= hi + 14,
		"Hierarki tinggi native 1:1 golemk (%dpx) >= golem (%dpx) + 14 & golemi (%dpx) + 14" % [hk, hg, hi])

	# Verifikasi spawn live di cave.tscn & snow.tscn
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
		_assert(golem_c1 != null and golem_c1.data != null and golem_c1.data.frame_size == Vector2i(56, 54) and is_equal_approx(golem_c1.sprite.scale.x, 1.0),
			"cave.tscn GolemC1 berjalan 1:1 (56x54, scale 1.0)")
		root.remove_child(cave_i)
		cave_i.free()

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
