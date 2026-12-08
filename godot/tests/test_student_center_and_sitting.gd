extends SceneTree
## Suite tes E2E Student Center 4-layer, pohon sakura tree_tall, 10 kursi kafe modular,
## serta pose duduk 3D `sit` pada 5 hero playable & NPC Akademi.

const KAKADEMI_PATH: String = "res://maps/kakademi.tscn"
const PLAYER_SCENE: PackedScene = preload("res://systems/player/player.tscn")
const PIXEL_KIT_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")
const SPROUT_TREE_SCENE: PackedScene = preload("res://systems/world/sprout_tree.tscn")

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	TranslationServer.set_locale("id")
	_test_rig_sit_animations()
	_test_sakura_tall_tree()
	_test_kakademi_student_center_and_sitting()
	print_rich("[b]=== test_student_center_and_sitting: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _test_rig_sit_animations() -> void:
	var rig: PixelKitRig = PIXEL_KIT_SCENE.instantiate() as PixelKitRig
	root.add_child(rig)
	var skins: Array[String] = [
		"hero_arka_v7",
		"hero_knight_v7",
		"hero_academy_v7",
		"hero_ranger_v7",
		"hero_frost_v7",
		"hero_knight_helm_v7",
		"outlander_m_v7",
		"acad_student_m_v7",
		"acad_student_f_v7",
		"healer_sage_v7",
		"archivist_v7",
	]
	for sk: String in skins:
		rig.set_skin(sk)
		_check(rig._ready_ok, "%s siap dimuat PixelKitRig" % sk)
		_check(rig.is_action_looping("sit"), "%s aksi sit looping == true" % sk)
		var seat_y: float = rig.get_sit_seat_y()
		_check(seat_y >= 54.0 and seat_y <= 70.0, "%s sit_seat_y valid (%.1f)" % [sk, seat_y])
		for d: String in PixelKitRig.DIRS:
			rig.face_dir(d)
			_check(rig.has_action("sit"), "%s punya aksi sit pada arah %s" % [sk, d])
	root.remove_child(rig)
	rig.free()


func _test_sakura_tall_tree() -> void:
	for young_flag: bool in [false, true]:
		var t: SproutTree = SPROUT_TREE_SCENE.instantiate() as SproutTree
		t.variant = "sakura_tall"
		t.young = young_flag
		root.add_child(t)
		var spr: Sprite2D = t.get_node_or_null(^"Sprite2D") as Sprite2D
		_check(spr != null and spr.texture != null, "SproutTree sakura_tall (young=%s) punya tekstur" % str(young_flag))
		if spr != null and spr.texture != null:
			var expect_w: int = 384 if young_flag else 512
			var expect_h: int = 92 if young_flag else 124
			_check(
				spr.texture.get_width() == expect_w and spr.texture.get_height() == expect_h,
				"SproutTree sakura_tall (young=%s) berukuran 8-frame %dx%d" % [str(young_flag), expect_w, expect_h]
			)
			_check(spr.hframes == 8, "SproutTree sakura_tall hframes == 8")
		root.remove_child(t)
		t.free()


func _collect_solids(node: Node, xf_in: Transform2D, out_solids: Array[Dictionary]) -> void:
	var xf: Transform2D = xf_in * (node as Node2D).transform if node is Node2D else xf_in
	if node is StaticBody2D:
		var sb: StaticBody2D = node as StaticBody2D
		if (sb.collision_layer & 1) != 0:
			for ch: Node in sb.get_children():
				if ch is CollisionShape2D:
					var cs: CollisionShape2D = ch as CollisionShape2D
					if cs.disabled or cs.shape == null:
						continue
					var cx: Transform2D = xf * cs.transform
					if cs.shape is RectangleShape2D:
						var sz: Vector2 = (cs.shape as RectangleShape2D).size * cx.get_scale().abs()
						out_solids.append({"name": String(sb.name) + "/" + String(cs.name), "rect": Rect2(cx.origin - sz * 0.5, sz)})
	for ch: Node in node.get_children():
		_collect_solids(ch, xf, out_solids)


func _test_kakademi_student_center_and_sitting() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var eb: EventsBus = EventsBus.ref
	_check(gs != null and eb != null, "Autoload GameStateStore & EventsBus aktif")
	if gs == null or eb == null:
		return
	gs.reset()
	paused = false

	var ps: PackedScene = ResourceLoader.load(KAKADEMI_PATH) as PackedScene
	_check(ps != null, "kakademi.tscn dapat dimuat")
	if ps == null:
		return
	var acad: Node2D = ps.instantiate() as Node2D
	root.add_child(acad)
	WorldEnvBinder.attach_to_region(acad, &"kakademi")

	var ysorted: Node2D = acad.get_node_or_null(^"YSorted") as Node2D
	_check(ysorted != null, "kakademi memiliki YSorted")
	if ysorted == null:
		root.remove_child(acad)
		acad.free()
		return

	var sc: LayeredBuilding = ysorted.get_node_or_null(^"StudentCenter") as LayeredBuilding
	_check(sc != null, "StudentCenter (LayeredBuilding) terpasang di YSorted")
	if sc != null:
		_check(sc.get_node_or_null(^"PorchFloor") != null, "StudentCenter punya PorchFloor")
		_check(sc.get_node_or_null(^"Body/Sprite2D") != null, "StudentCenter punya Body/Sprite2D")
		_check(sc.get_node_or_null(^"FrontRailing/Sprite2D") != null, "StudentCenter punya FrontRailing/Sprite2D")
		_check(sc.get_roof_sprite() != null, "StudentCenter punya Roof")
		_check(sc.get_node_or_null(^"RoofFadeArea") != null, "StudentCenter punya RoofFadeArea")
		var door: StudentCenterDoor = sc.get_node_or_null(^"DoorInteractable") as StudentCenterDoor
		_check(door != null and door.get_prompt_text() == "[E] Masuk Student Center", "DoorInteractable punya prompt '[E] Masuk Student Center'")
		var bspr: Sprite2D = sc.get_body_sprite()
		_check(bspr != null and bspr.texture != null and NightLightFx.window_glow_for(bspr.texture) != null, "NightLightFx mendeteksi kaca malam Student Center")

		var dlg_seen: Array[bool] = [false]
		var dlg_cb: Callable = func(d: DialogueData) -> void:
			if d != null and d.id == &"student_center_door":
				dlg_seen[0] = true
		eb.dialogue_requested.connect(dlg_cb)
		if door != null:
			door.interact(null)
		eb.dialogue_requested.disconnect(dlg_cb)
		_check(dlg_seen[0], "DoorInteractable memancarkan dialog sambutan Student Center")

	var lrig: LivedInPropsRig = acad.get_node_or_null(^"LivedInPropsRig") as LivedInPropsRig
	_check(lrig != null and lrig.get_cafe_count() == 5, "LivedInPropsRig mendeteksi seluruh 5 meja kafe Student Center")

	for ti: int in 5:
		_check(ysorted.get_node_or_null(NodePath("AcadCafeTable%d" % ti)) != null, "AcadCafeTable%d ada di YSorted" % ti)
		if ti < 4:
			_check(ysorted.get_node_or_null(NodePath("CafeCanopy_%d" % ti)) != null, "CafeCanopy_%d ada di YSorted" % ti)
		else:
			_check(ysorted.get_node_or_null(^"CafeCanopy_4") == null, "Meja bistro (4) tidak berpayung")

	var solids: Array[Dictionary] = []
	_collect_solids(acad, Transform2D.IDENTITY, solids)

	var seats: Array[SeatInteractable] = []
	for ti2: int in 5:
		for side: String in ["e", "w"]:
			var ch_node: Node = ysorted.get_node_or_null(NodePath("CafeChair_sc_seat_%d_%s" % [ti2, side]))
			var st_node: SeatInteractable = ysorted.get_node_or_null(NodePath("Seat_sc_seat_%d_%s" % [ti2, side])) as SeatInteractable
			_check(ch_node != null, "CafeChair_sc_seat_%d_%s ada" % [ti2, side])
			_check(st_node != null and st_node.seat_cushion_y < 0.0, "Seat_sc_seat_%d_%s ada dengan seat_cushion_y < 0" % [ti2, side])
			if st_node != null:
				seats.append(st_node)
				var exit_pt: Vector2 = st_node.global_position + st_node.exit_offset
				var hit_exit: String = ""
				for sr: Dictionary in solids:
					var r: Rect2 = (sr["rect"] as Rect2).grow(2.0)
					if r.has_point(exit_pt):
						hit_exit = str(sr["name"])
						break
				_check(hit_exit.is_empty(), "Exit seat_%d_%s (%s) bebas tabrakan (hit=%s)" % [ti2, side, str(exit_pt), hit_exit])

	_check(seats.size() == 10, "Tersedia tepat 10 kursi duduk modular Student Center (got %d)" % seats.size())

	# Uji pemain duduk & berdiri serta RoofFadeArea
	var pl: Player = PLAYER_SCENE.instantiate() as Player
	ysorted.add_child(pl)
	pl.global_position = Vector2(920.0, 816.0)
	if sc != null:
		sc._on_roof_area_entered(pl)
		_check(sc.is_roof_faded() and is_equal_approx(sc.get_roof_sprite().modulate.a, sc.roof_fade_alpha), "Atap Student Center memudar ke %.2f saat pemain di belakang" % sc.roof_fade_alpha)
		sc._on_roof_area_exited(pl)
		_check(not sc.is_roof_faded() and is_equal_approx(sc.get_roof_sprite().modulate.a, 1.0), "Atap Student Center pulih ke alpha 1.0 setelah keluar")

	if not seats.is_empty():
		var s0: SeatInteractable = seats[0]
		var expected_exit: Vector2 = s0.global_position + s0.exit_offset
		s0._on_interacted(pl)
		_check(s0.is_player_seated() and pl._is_sitting, "Pemain berhasil duduk di Seat_sc_seat_0_e")
		_check(pl.state_machine.is_in(&"Locked"), "State pemain Locked saat duduk di kafe")
		_check(pl._pixel_rig != null and pl._pixel_rig.current_action == "sit", "PixelKitRig memainkan animasi 'sit' saat duduk di kafe")
		_check(pl.facing == Vector2.RIGHT, "Arah hadap pemain menghadap Timur (meja) di kursi kiri")
		var expect_rig_y: float = s0.seat_cushion_y - (pl._pixel_rig.get_sit_seat_y() - float(pl._pixel_rig.get_cell_size()) * 0.5)
		_check(absf(pl._pixel_rig.position.y - expect_rig_y) < 0.05, "Tinggi _pixel_rig sejajar bantal kursi (%.1f vs %.1f)" % [pl._pixel_rig.position.y, expect_rig_y])
		s0.stand_up()
		_check(not s0.is_player_seated() and not pl._is_sitting, "Pemain berdiri dari kursi kafe")
		_check(pl.state_machine.is_in(&"Idle"), "State pemain kembali Idle setelah berdiri")
		_check(pl.global_position.distance_to(expected_exit) < 0.5, "Pemain turun ke titik aman di samping kursi")

	root.remove_child(acad)
	acad.free()
