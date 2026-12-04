extends SceneTree
## Probe visual OpenGL3 Gua Batu (`cave.tscn`) untuk Tugas 5: SkelC1 (`skel_archer_v7`) & MimicC1 (`esh_mimic.png`) + CaveChest2.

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


func _process(delta: float) -> bool:
	if _root_node == null:
		NpcLife.clear_all()
		var mode: String = OS.get_environment("PROBE_MODE")
		if mode.is_empty():
			mode = "mimic_chest"
		if mode == "bestiary":
			_build_bestiary_pair()
		else:
			_build_cave_shot(mode)
		return false

	_t += delta
	_frames += 1
	if _frames >= 16 and _t >= 0.45:
		var out_file: String = OS.get_environment("PROBE_OUT")
		if out_file.is_empty():
			out_file = "/tmp/probe_cave_monsters.png"
		root.get_texture().get_image().save_png(out_file)
		print_rich("SAVED " + out_file)
		Engine.time_scale = 1.0
		if _root_node != null and is_instance_valid(_root_node):
			root.remove_child(_root_node)
			_root_node.free()
		quit(0)
		return true
	return false


func _build_cave_shot(mode: String) -> void:
	var cave_ps: PackedScene = ResourceLoader.load("res://maps/cave.tscn") as PackedScene
	var inst: Node2D = cave_ps.instantiate() as Node2D
	root.add_child(inst)
	_root_node = inst

	var ys: Node = inst.get_node_or_null(^"YSorted")
	var skel_c1: EnemyBase = ys.get_node_or_null(^"SkelC1") as EnemyBase if ys != null else null
	var mimic_c1: EnemyBase = ys.get_node_or_null(^"MimicC1") as EnemyBase if ys != null else null
	if ys != null:
		for ch: Node in ys.get_children():
			if ch is EnemyBase:
				_disable_enemy_ai(ch as EnemyBase)

	var focus: Vector2 = Vector2(875.0, 785.0)
	var pl_pos: Vector2 = Vector2(822.0, 792.0)

	if mode == "skel_cave" and skel_c1 != null:
		focus = skel_c1.position + Vector2(-18.0, -8.0)
		pl_pos = skel_c1.position + Vector2(-46.0, 4.0)
		skel_c1.face_toward(Vector2.LEFT)
		skel_c1.play_anim(&"wind")  # Tahan bow_shoot f7 membidik Arka!
	elif mimic_c1 != null:
		focus = mimic_c1.position + Vector2(-12.0, -8.0)
		pl_pos = mimic_c1.position + Vector2(-62.0, 6.0)
		var anm_s: String = OS.get_environment("PROBE_MIMIC_ANIM")
		if anm_s.is_empty():
			anm_s = "atk"
		mimic_c1.sprite.flip_h = false
		mimic_c1.sprite.play(StringName(anm_s))
		mimic_c1.sprite.pause()
		mimic_c1.sprite.frame = 0 if anm_s == "atk" else (3 if anm_s == "wind" else 0)
		# Tambahkan cahaya obor hangat kecil agar warna kayu & besi peti vs mimic terbaca jelas di Gua Batu
		var torch: PointLight2D = PointLight2D.new()
		torch.position = focus + Vector2(0.0, -18.0)
		torch.energy = 1.25
		torch.texture_scale = 2.6
		torch.color = Color(1.0, 0.88, 0.72, 1.0)
		var gtex: GradientTexture2D = GradientTexture2D.new()
		gtex.fill = GradientTexture2D.FILL_RADIAL
		gtex.fill_from = Vector2(0.5, 0.5)
		gtex.fill_to = Vector2(1.0, 0.5)
		var grad: Gradient = Gradient.new()
		grad.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
		grad.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
		gtex.gradient = grad
		torch.texture = gtex
		inst.add_child(torch)

	# Pastikan obor hangat kecil juga menerangi area SkelC1 agar siluet tulang & mata amber jelas
	if mode == "skel_cave":
		var torch2: PointLight2D = PointLight2D.new()
		torch2.position = focus + Vector2(0.0, -14.0)
		torch2.energy = 1.25
		torch2.texture_scale = 2.6
		torch2.color = Color(1.0, 0.88, 0.72, 1.0)
		var gtex2: GradientTexture2D = GradientTexture2D.new()
		gtex2.fill = GradientTexture2D.FILL_RADIAL
		gtex2.fill_from = Vector2(0.5, 0.5)
		gtex2.fill_to = Vector2(1.0, 0.5)
		var grad2: Gradient = Gradient.new()
		grad2.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
		grad2.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
		gtex2.gradient = grad2
		torch2.texture = gtex2
		inst.add_child(torch2)

	var pl_sc: PackedScene = ResourceLoader.load("res://systems/player/player.tscn") as PackedScene
	if ys != null and pl_sc != null:
		var pl: Player = pl_sc.instantiate() as Player
		pl.position = pl_pos
		pl.set_physics_process(false)
		pl.set_process(false)
		ys.add_child(pl)
		pl.facing = Vector2.RIGHT
		pl.play_directional_anim("idle", false)
		if pl.camera != null:
			pl.camera.enabled = false

	var cam: Camera2D = Camera2D.new()
	cam.position = focus
	cam.zoom = Vector2(2.2, 2.2)
	cam.enabled = true
	inst.add_child(cam)
	cam.make_current()


func _build_bestiary_pair() -> void:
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
	title.text = "Bestiary Gua Batu — 2D Flat"
	title.theme_type_variation = &"TitleLabel"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(title)

	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	vb.add_child(hb)

	var items: Array[Array] = [
		["res://data/enemies/skel.tres", "Tengkorak Pemanah"],
		["res://data/enemies/mimic.tres", "Peti Mimic"],
		["res://data/enemies/bandit_archer.tres", "Pemanah Bandit (Ref)"],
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
