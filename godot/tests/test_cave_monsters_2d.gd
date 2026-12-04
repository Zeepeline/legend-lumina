extends SceneTree
## Suite tes headless mandiri Tugas 5: skel_archer_v7 (100% humanoid 2D Flat) & esh_mimic.png (Gua Batu).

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
	print_rich("Cave Monsters 2D Test: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _run_suite() -> void:
	var enemy_scene: PackedScene = ResourceLoader.load("res://systems/enemies/enemy_base.tscn") as PackedScene
	_assert(enemy_scene != null, "enemy_base.tscn dapat dimuat")
	if enemy_scene == null:
		return

	# --- Bagian A: skel.tres -> skel_archer_v7 (PixelKitRig 8 arah + bow_shoot + arrow) ---
	var skel_data: EnemyData = ResourceLoader.load("res://data/enemies/skel.tres") as EnemyData
	_assert(skel_data != null, "Load skel.tres")
	if skel_data != null:
		_assert(skel_data.rig_skin == "skel_archer_v7", "skel.tres rig_skin == skel_archer_v7")
		_assert(skel_data.rig_weapon == "bow", "skel.tres rig_weapon == bow")
		_assert(skel_data.projectile_kind == &"arrow", "skel.tres projectile_kind == arrow")
		_assert(skel_data.ai_type == "ranged", "skel.tres ai_type tetap ranged")
		_assert(skel_data.max_hp == 54 and skel_data.attack == 17, "skel.tres statistik tempur tidak berubah")

		var skel_best: AtlasTexture = BestiaryDatabase.preview_texture(skel_data) as AtlasTexture
		_assert(skel_best != null and skel_best.atlas != null and skel_best.atlas.resource_path == "res://assets/rig/skel_archer_v7/sheet.png",
			"Bestiary skel pakai res://assets/rig/skel_archer_v7/sheet.png")

		var skel_node: EnemyBase = enemy_scene.instantiate() as EnemyBase
		skel_node.data = skel_data
		root.add_child(skel_node)
		_assert(skel_node._pixel_rig != null and skel_node._pixel_rig.skin == "skel_archer_v7",
			"EnemyBase(skel) memuat PixelKitRig skel_archer_v7")
		if skel_node._pixel_rig != null:
			var vh: float = skel_node._pixel_rig.get_visual_height()
			_assert(vh >= 38.0 and vh <= 42.0, "Tinggi visual skel_archer_v7 (%.0f) dalam 38..42 px" % vh)
			_assert(skel_node._pixel_rig.has_action("bow_shoot"), "skel_archer_v7 punya aksi bow_shoot")
			for vdir: Vector2 in [Vector2.DOWN, Vector2(-1.0, 1.0), Vector2.LEFT, Vector2.UP, Vector2(1.0, -1.0)]:
				skel_node.face_toward(vdir)
			skel_node.play_anim(&"wind")
			_assert(skel_node._pixel_rig.current_action == "bow_shoot" and skel_node._pixel_rig.current_frame == 7,
				"skel menahan pose tarik panah bow_shoot f7 saat wind")
			skel_node.play_anim(&"atk")
			_assert(skel_node._pixel_rig.current_action == "bow_shoot" and skel_node._pixel_rig.current_frame == 8,
				"skel melepas panah bow_shoot mulai f8 saat atk")
			skel_node.play_anim(&"move")
			skel_node.play_anim(&"hurt")
			_assert(skel_node._pixel_rig._sprite.texture != null, "Tekstur skel_archer_v7 valid setelah siklus animasi")
		root.remove_child(skel_node)
		skel_node.free()

	# --- Bagian B: mimic.tres & esh_mimic.png (192x264 = 48x44 x 4x6, 0 #000000, bebas klip) ---
	var mimic_data: EnemyData = ResourceLoader.load("res://data/enemies/mimic.tres") as EnemyData
	_assert(mimic_data != null, "Load mimic.tres")
	if mimic_data != null:
		_assert(mimic_data.frame_size == Vector2i(48, 44), "mimic.tres frame_size == (48, 44)")
		_assert(is_equal_approx(mimic_data.sprite_scale, 1.0), "mimic.tres sprite_scale == 1.0")
		_assert(mimic_data.sprite_tint == Color(1.0, 1.0, 1.0, 1.0), "mimic.tres sprite_tint == putih murni")
		_assert(mimic_data.sprite_sheet != null, "mimic.tres sprite_sheet valid")

		var mimic_img: Image = mimic_data.sprite_sheet.get_image()
		_assert(mimic_img != null and mimic_img.get_width() == 192 and mimic_img.get_height() == 264,
			"esh_mimic.png tepat 192x264 (dapat %s)" % [str(mimic_img.get_size()) if mimic_img != null else "null"])
		if mimic_img != null:
			var black_px: int = 0
			var non_empty_cells: int = 0
			var unclipped_cells: int = 0
			for r: int in range(6):
				for c: int in range(4):
					var min_y: int = 999
					var max_x: int = -1
					var solid_cnt: int = 0
					for ly: int in range(44):
						for lx: int in range(48):
							var px: Color = mimic_img.get_pixel(c * 48 + lx, r * 44 + ly)
							if px.a > 0.01:
								solid_cnt += 1
								if ly < min_y:
									min_y = ly
								if lx > max_x:
									max_x = lx
								if px.r8 == 0 and px.g8 == 0 and px.b8 == 0:
									black_px += 1
					if solid_cnt > 40:
						non_empty_cells += 1
					if min_y >= 1 and max_x <= 46:
						unclipped_cells += 1
			_assert(black_px == 0, "esh_mimic.png memiliki 0 piksel hitam pekat #000000 (dapat %d)" % black_px)
			_assert(non_empty_cells == 24, "Semua 24 sel esh_mimic.png terisi (dapat %d)" % non_empty_cells)
			_assert(unclipped_cells == 24, "Semua 24 sel esh_mimic.png bebas kliping tepi atas/kanan (dapat %d)" % unclipped_cells)

		var mimic_best: AtlasTexture = BestiaryDatabase.preview_texture(mimic_data) as AtlasTexture
		_assert(mimic_best != null and mimic_best.region == Rect2(0.0, 0.0, 48.0, 44.0),
			"Bestiary mimic memakai crop frame 0 (48x44) dari esh_mimic.png")

		var mimic_node: EnemyBase = enemy_scene.instantiate() as EnemyBase
		mimic_node.data = mimic_data
		root.add_child(mimic_node)
		_assert(mimic_node._pixel_rig == null and mimic_node.sprite.sprite_frames != null,
			"EnemyBase(mimic) memakai AnimatedSprite2D baru")
		if mimic_node.sprite.sprite_frames != null:
			for anm: StringName in [&"idle", &"move", &"wind", &"atk", &"hurt", &"alert"]:
				_assert(mimic_node.sprite.sprite_frames.has_animation(anm), "Mimic punya animasi '%s'" % String(anm))
		root.remove_child(mimic_node)
		mimic_node.free()

	# --- Bagian C: Integrasi peta live Gua Batu (`cave.tscn`) ---
	var cave_ps: PackedScene = ResourceLoader.load("res://maps/cave.tscn") as PackedScene
	_assert(cave_ps != null, "Load res://maps/cave.tscn")
	if cave_ps != null:
		var cave_inst: Node2D = cave_ps.instantiate() as Node2D
		root.add_child(cave_inst)
		var ys: Node = cave_inst.get_node_or_null(^"YSorted")
		var skel_c1: EnemyBase = ys.get_node_or_null(^"SkelC1") as EnemyBase if ys != null else null
		var mimic_c1: EnemyBase = ys.get_node_or_null(^"MimicC1") as EnemyBase if ys != null else null
		_assert(skel_c1 != null and skel_c1._pixel_rig != null and skel_c1._pixel_rig.skin == "skel_archer_v7",
			"cave.tscn SkelC1 berjalan sebagai PixelKitRig skel_archer_v7")
		_assert(mimic_c1 != null and mimic_c1.data != null and mimic_c1.data.frame_size == Vector2i(48, 44),
			"cave.tscn MimicC1 berjalan dengan sprite baru 48x44")
		root.remove_child(cave_inst)
		cave_inst.free()
