extends SceneTree
## Probe visual OpenGL3 Tugas 6: Keluarga Golem 2D Flat 1:1 (BossGolemK & GolemC1 di cave.tscn, GolemIce1 di snow.tscn, & Bestiary).

var _root_node: Node = null
var _t: float = 0.0
var _frames: int = 0


func _initialize() -> void:
	Engine.time_scale = 2.0


func _disable_enemy_ai(eb: EnemyBase) -> void:
	eb.set_physics_process(false)
	eb.set_process(false)
	for ch: Node in eb.find_children("*", "", true, false):
		if ch is StateMachine or ch is State:
			ch.set_physics_process(false)
			ch.set_process(false)


func _add_warm_cave_light(parent_n: Node2D, pos: Vector2) -> void:
	var torch: PointLight2D = PointLight2D.new()
	torch.position = pos
	torch.energy = 1.35
	torch.texture_scale = 3.2
	torch.color = Color(1.0, 0.90, 0.76, 1.0)
	var gtex: GradientTexture2D = GradientTexture2D.new()
	gtex.fill = GradientTexture2D.FILL_RADIAL
	gtex.fill_from = Vector2(0.5, 0.5)
	gtex.fill_to = Vector2(1.0, 0.5)
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	grad.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	gtex.gradient = grad
	torch.texture = gtex
	parent_n.add_child(torch)


func _process(delta: float) -> bool:
	if _root_node == null:
		NpcLife.clear_all()
		var gs: GameStateStore = GameStateStore.ref
		if gs != null:
			gs.world_hour = 12.0
			gs.set_flag(&"boss_golemk", false)
		var mode: String = OS.get_environment("PROBE_MODE")
		if mode.is_empty():
			mode = "cave_boss"
		if mode == "bestiary":
			_build_bestiary_strip()
		elif mode == "snow_golemi":
			_build_snow_shot()
		else:
			_build_cave_boss_shot()
		return false

	_t += delta
	_frames += 1
	if _frames >= 16 and _t >= 0.45:
		var out_file: String = OS.get_environment("PROBE_OUT")
		if out_file.is_empty():
			out_file = "/tmp/probe_golem_family.png"
		root.get_texture().get_image().save_png(out_file)
		print_rich("SAVED " + out_file)
		Engine.time_scale = 1.0
		if _root_node != null and is_instance_valid(_root_node):
			root.remove_child(_root_node)
			_root_node.free()
		quit(0)
		return true
	return false


func _build_cave_boss_shot() -> void:
	var cave_ps: PackedScene = ResourceLoader.load("res://maps/cave.tscn") as PackedScene
	var inst: Node2D = cave_ps.instantiate() as Node2D
	root.add_child(inst)
	_root_node = inst

	var ys: Node = inst.get_node_or_null(^"YSorted")
	var boss_k: EnemyBase = ys.get_node_or_null(^"BossGolemK") as EnemyBase if ys != null else null
	var golem_c1: EnemyBase = ys.get_node_or_null(^"GolemC1") as EnemyBase if ys != null else null
	if ys != null:
		for ch: Node in ys.get_children():
			if ch is EnemyBase:
				_disable_enemy_ai(ch as EnemyBase)

	var focus: Vector2 = boss_k.position if boss_k != null else Vector2(900.0, 465.0)
	var anim_s: String = OS.get_environment("PROBE_BOSS_ANIM")
	if anim_s.is_empty():
		anim_s = "wind"
	if boss_k != null:
		boss_k.sprite.flip_h = true  # Menghadap ke kiri ke arah Arka
		boss_k.sprite.play(StringName(anim_s))
		boss_k.sprite.pause()
		boss_k.sprite.frame = 3 if anim_s == "wind" else (0 if anim_s == "atk" else 0)
	if golem_c1 != null:
		# Dekatkan GolemC1 di sisi kanan-belakang BossGolemK agar hierarki 1:1 Boss (76x72) vs Biasa (56x54) langsung terbaca!
		golem_c1.position = focus + Vector2(58.0, 4.0)
		golem_c1.sprite.flip_h = true
		golem_c1.sprite.play(&"idle")
		golem_c1.sprite.pause()
		golem_c1.sprite.frame = 0

	var pl_sc: PackedScene = ResourceLoader.load("res://systems/player/player.tscn") as PackedScene
	if ys != null and pl_sc != null:
		var pl: Player = pl_sc.instantiate() as Player
		pl.position = focus + Vector2(-56.0, 8.0)
		pl.set_physics_process(false)
		pl.set_process(false)
		ys.add_child(pl)
		pl.facing = Vector2.RIGHT
		pl.play_directional_anim("idle", false)
		if pl.camera != null:
			pl.camera.enabled = false

	_add_warm_cave_light(inst, focus + Vector2(0.0, -24.0))
	var cam: Camera2D = Camera2D.new()
	cam.position = focus + Vector2(2.0, -18.0)
	cam.zoom = Vector2(2.0, 2.0)
	cam.enabled = true
	inst.add_child(cam)
	cam.make_current()


func _build_snow_shot() -> void:
	var snow_ps: PackedScene = ResourceLoader.load("res://maps/snow.tscn") as PackedScene
	var inst: Node2D = snow_ps.instantiate() as Node2D
	root.add_child(inst)
	_root_node = inst

	var ys: Node = inst.get_node_or_null(^"YSorted")
	var golem_i: EnemyBase = ys.get_node_or_null(^"GolemIce1") as EnemyBase if ys != null else null
	if ys != null:
		for ch: Node in ys.get_children():
			if ch is EnemyBase:
				_disable_enemy_ai(ch as EnemyBase)

	var focus: Vector2 = golem_i.position if golem_i != null else Vector2(560.0, 600.0)
	if golem_i != null:
		golem_i.sprite.flip_h = true
		golem_i.sprite.play(&"idle")
		golem_i.sprite.pause()
		golem_i.sprite.frame = 1

	var pl_sc: PackedScene = ResourceLoader.load("res://systems/player/player.tscn") as PackedScene
	if ys != null and pl_sc != null:
		var pl: Player = pl_sc.instantiate() as Player
		pl.position = focus + Vector2(-46.0, 6.0)
		pl.set_physics_process(false)
		pl.set_process(false)
		ys.add_child(pl)
		pl.facing = Vector2.RIGHT
		pl.play_directional_anim("idle", false)
		if pl.camera != null:
			pl.camera.enabled = false

	var cam: Camera2D = Camera2D.new()
	cam.position = focus + Vector2(-18.0, -12.0)
	cam.zoom = Vector2(2.0, 2.0)
	cam.enabled = true
	inst.add_child(cam)
	cam.make_current()


func _build_bestiary_strip() -> void:
	var cl: CanvasLayer = CanvasLayer.new()
	root.add_child(cl)
	_root_node = cl

	var bg: ColorRect = ColorRect.new()
	bg.color = Color(0.14, 0.13, 0.17, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cl.add_child(bg)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cl.add_child(center)

	var outer: PanelContainer = PanelContainer.new()
	outer.theme_type_variation = &"ParchmentPanel"
	center.add_child(outer)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	outer.add_child(vb)

	var title: Label = Label.new()
	title.text = "Bestiary Keluarga Golem — 2D Flat 1:1"
	title.theme_type_variation = &"TitleLabel"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(title)

	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	vb.add_child(hb)

	var items: Array[Array] = [
		["res://data/enemies/golem.tres",  "Golem Batu"],
		["res://data/enemies/golemi.tres", "Golem Es"],
		["res://data/enemies/golemk.tres", "Golem Purba"],
		["res://data/enemies/mimic.tres",  "Peti Mimic (Ref)"],
	]
	for it: Array in items:
		var ed: EnemyData = ResourceLoader.load(str(it[0])) as EnemyData
		var card: PanelContainer = PanelContainer.new()
		card.theme_type_variation = &"SlotPanel"
		hb.add_child(card)
		var cv: VBoxContainer = VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 4)
		card.add_child(cv)
		var tr: TextureRect = TextureRect.new()
		tr.texture = BestiaryDatabase.preview_texture(ed)
		tr.custom_minimum_size = Vector2(72.0, 72.0)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cv.add_child(tr)
		var lb: Label = Label.new()
		lb.text = str(it[1])
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cv.add_child(lb)
