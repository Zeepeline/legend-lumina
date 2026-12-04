extends SceneTree
## Tes mandiri Musuh & Bos 2D Flat (Bandit, Ronin Siber, Morgath) + Regresi Shader RGB^2 + Bestiary.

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
	print_rich("Bandit 2D Skins Test: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _run_suite() -> void:
	# Regresi bug shader RGB^2 di seluruh 4 shader global (combat_sprite, peek_through, wind_sway, npc_cloth_tint)
	var combat_sh_txt: String = FileAccess.get_file_as_string("res://systems/combat/combat_sprite.gdshader")
	_assert(not combat_sh_txt.contains("tex * COLOR") and not combat_sh_txt.contains("texture(TEXTURE, UV) * COLOR"),
		"combat_sprite.gdshader bebas bug double-multiply RGB^2")
	var peek_sh_txt: String = FileAccess.get_file_as_string("res://systems/world/peek_through.gdshader")
	_assert(not peek_sh_txt.contains("texture(TEXTURE, UV) * COLOR"),
		"peek_through.gdshader bebas bug double-multiply RGB^2")
	var wind_sh_txt: String = FileAccess.get_file_as_string("res://systems/world/wind_sway.gdshader")
	_assert(not wind_sh_txt.contains("texture(TEXTURE, UV) * COLOR"),
		"wind_sway.gdshader bebas bug double-multiply RGB^2")
	var cloth_sh_txt: String = FileAccess.get_file_as_string("res://systems/npc/npc_cloth_tint.gdshader")
	_assert(not cloth_sh_txt.contains("col * COLOR") and cloth_sh_txt.contains("v_modulate"),
		"npc_cloth_tint.gdshader bebas bug double-multiply RGB^2 (pakai v_modulate)")

	var enemy_scene: PackedScene = ResourceLoader.load("res://systems/enemies/enemy_base.tscn") as PackedScene
	_assert(enemy_scene != null, "enemy_base.tscn loadable")
	if enemy_scene == null:
		return

	var prev_flags: Dictionary = {}
	for bflag: StringName in [&"boss_slaver_captain", &"boss_samurai", &"boss_witch"]:
		prev_flags[bflag] = bool(GameStateStore.ref.get_flag(bflag, false))
		GameStateStore.ref.set_flag(bflag, false)

	var specs: Array[Array] = [
		["res://data/enemies/slaver.tres", "bandit_melee_v7", "sturdy"],
		["res://data/enemies/bandit_archer.tres", "bandit_archer_v7", "normal"],
		["res://data/enemies/slaver_captain.tres", "bandit2_v7", "hulking"],
		["res://data/enemies/samurai.tres", "ronin_boss_v7", "sturdy"],
		["res://data/enemies/witch.tres", "morgath_boss_v7", "tall_slim"],
	]
	var heights: Dictionary = {}

	for sp: Array in specs:
		var edata: EnemyData = ResourceLoader.load(str(sp[0])) as EnemyData
		_assert(edata != null, "Load %s" % str(sp[0]))
		if edata == null:
			continue
		var expected_skin: String = str(sp[1])
		var expected_build: String = str(sp[2])
		# BestiaryDatabase.preview_texture wajib memakai sheet.png PixelKitRig 2D (bukan esh_* lama)
		var btex: Texture2D = BestiaryDatabase.preview_texture(edata)
		var bat: AtlasTexture = btex as AtlasTexture
		var expected_sheet: String = "res://assets/rig/%s/sheet.png" % expected_skin
		_assert(bat != null and bat.atlas != null and bat.atlas.resource_path == expected_sheet,
			"Bestiary preview %s pakai %s (bukan esh_*)" % [String(edata.id), expected_sheet])

		var enemy: EnemyBase = enemy_scene.instantiate() as EnemyBase
		enemy.data = edata
		root.add_child(enemy)
		_assert(enemy._pixel_rig != null and enemy._pixel_rig.skin == expected_skin, "%s pakai PixelKitRig %s" % [String(edata.id), expected_skin])
		_assert(enemy._pixel_rig != null and enemy._pixel_rig.get_build_id() == expected_build, "%s build == %s" % [String(edata.id), expected_build])
		_assert(enemy._combat_mat != null, "%s punya _combat_mat (combat_sprite.gdshader)" % String(edata.id))
		if enemy._pixel_rig != null:
			heights[String(edata.id)] = enemy._pixel_rig.get_visual_height()
			for vdir: Vector2 in [Vector2.DOWN, Vector2(-1.0, 1.0), Vector2.LEFT, Vector2.UP, Vector2(1.0, -1.0)]:
				enemy.face_toward(vdir)
			enemy.play_anim(&"wind")
			if edata.id == &"bandit_archer":
				_assert(enemy._pixel_rig.has_action("bow_shoot"), "bandit_archer_v7 punya aksi bow_shoot")
				_assert(enemy._pixel_rig.current_action == "bow_shoot" and enemy._pixel_rig.current_frame == 7,
					"bandit_archer menahan pose tarik panah bow_shoot f7 saat wind")
			elif edata.id == &"witch":
				_assert(enemy._pixel_rig.has_action("staff_cast"), "morgath_boss_v7 punya aksi staff_cast")
				_assert(enemy._pixel_rig.current_action == "staff_cast" and enemy._pixel_rig.current_frame == 7,
					"witch menahan pose rapal tongkat staff_cast f7 saat wind")
			enemy.play_anim(&"atk")
			if edata.id == &"bandit_archer":
				_assert(enemy._pixel_rig.current_action == "bow_shoot" and enemy._pixel_rig.current_frame == 8,
					"bandit_archer melepas panah bow_shoot mulai f8 saat atk")
			elif edata.id == &"witch":
				_assert(enemy._pixel_rig.current_action == "staff_cast" and enemy._pixel_rig.current_frame == 8,
					"witch melepas sihir staff_cast mulai f8 saat atk")
			elif edata.id in [&"slaver", &"samurai"]:
				_assert(enemy._pixel_rig.current_action == "chop", "%s bersenjata mengawali kombo senjata dengan chop" % String(edata.id))
			enemy.play_anim(&"move")
			enemy.play_anim(&"hurt")
			_assert(enemy._pixel_rig._sprite.texture != null, "%s tekstur tetap valid setelah siklus animasi" % String(edata.id))
		root.remove_child(enemy)
		enemy.free()

	_assert(float(heights.get("slaver_captain", 0.0)) >= float(heights.get("slaver", 99.0)) + 5.0,
		"slaver_captain (%.0f) >= slaver (%.0f) + 5" % [float(heights.get("slaver_captain", 0.0)), float(heights.get("slaver", 0.0))])
	_assert(float(heights.get("slaver_captain", 0.0)) >= float(heights.get("bandit_archer", 99.0)) + 5.0,
		"slaver_captain (%.0f) >= bandit_archer (%.0f) + 5" % [float(heights.get("slaver_captain", 0.0)), float(heights.get("bandit_archer", 0.0))])
	_assert(float(heights.get("samurai", 0.0)) >= float(heights.get("slaver", 99.0)) + 2.0,
		"samurai (%.0f) >= slaver (%.0f) + 2" % [float(heights.get("samurai", 0.0)), float(heights.get("slaver", 0.0))])
	_assert(float(heights.get("witch", 0.0)) >= float(heights.get("bandit_archer", 99.0)) + 5.0,
		"witch (%.0f) >= bandit_archer (%.0f) + 5" % [float(heights.get("witch", 0.0)), float(heights.get("bandit_archer", 0.0))])

	# Verifikasi peta deepwood, arena, meadow, & swamp memuat musuh bandit + bos humanoid sebagai PixelKitRig
	var map_checks: Array[Array] = [
		["res://maps/deepwood.tscn", [&"slaver", &"bandit_archer", &"slaver_captain"]],
		["res://maps/interiors/arena.tscn", [&"slaver", &"bandit_archer", &"slaver_captain"]],
		["res://maps/meadow.tscn", [&"samurai"]],
		["res://maps/swamp.tscn", [&"witch"]],
	]
	for mc: Array in map_checks:
		var mpath: String = str(mc[0])
		var wanted: Array = mc[1] as Array
		var mps: PackedScene = ResourceLoader.load(mpath) as PackedScene
		_assert(mps != null, "Load %s" % mpath)
		if mps != null:
			var minst: Node2D = mps.instantiate() as Node2D
			root.add_child(minst)
			var ys: Node = minst.get_node_or_null(^"YSorted")
			var found_ok: int = 0
			if ys != null:
				for ch: Node in ys.get_children():
					if ch is EnemyBase:
						var eb: EnemyBase = ch as EnemyBase
						if eb.data != null and eb.data.id in wanted:
							_assert(eb._pixel_rig != null, "%s di %s pakai PixelKitRig" % [String(eb.name), mpath.get_file()])
							found_ok += 1
			_assert(found_ok >= 1, "%s memuat minimal 1 musuh/bos PixelKitRig target (%d)" % [mpath.get_file(), found_ok])
			root.remove_child(minst)
			minst.free()

	for bflag: StringName in prev_flags:
		GameStateStore.ref.set_flag(bflag, bool(prev_flags[bflag]))
