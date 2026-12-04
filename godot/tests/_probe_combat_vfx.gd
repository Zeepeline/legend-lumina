extends SceneTree
## Probe visual OpenGL 4 panel (peak-frame deterministik) untuk self-review T3.

const OUT_DIR: String = "/Users/herlambang/.gemini/antigravity/brain/9e32426a-e30e-4618-9b3f-de87b5a11574/scratch"


func _init() -> void:
	call_deferred("_run")


func _make_bg(parent: Node2D, title: String, labels: Array[String], cols: int, cell_w: float, cell_h: float) -> void:
	var total_w: float = float(cols) * cell_w
	var rows: int = ceili(float(labels.size()) / float(cols))
	var total_h: float = float(rows) * cell_h + 26.0
	var bg: ColorRect = ColorRect.new()
	bg.color = Color(0.14, 0.16, 0.21, 1.0)
	bg.position = Vector2.ZERO
	bg.size = Vector2(total_w, total_h)
	bg.z_index = -10
	parent.add_child(bg)

	var hdr: Label = Label.new()
	hdr.text = title
	hdr.position = Vector2(8.0, 4.0)
	hdr.add_theme_font_size_override(&"font_size", 10)
	hdr.add_theme_color_override(&"font_color", Color(1.0, 0.94, 0.72))
	parent.add_child(hdr)

	for i: int in labels.size():
		var col_i: int = i % cols
		var row_i: int = i / cols
		var box: ColorRect = ColorRect.new()
		box.color = Color(0.19, 0.22, 0.28, 1.0)
		box.position = Vector2(float(col_i) * cell_w + 4.0, 22.0 + float(row_i) * cell_h + 4.0)
		box.size = Vector2(cell_w - 8.0, cell_h - 8.0)
		box.z_index = -9
		parent.add_child(box)

		var floor_r: ColorRect = ColorRect.new()
		floor_r.color = Color(0.27, 0.34, 0.25, 1.0)
		floor_r.position = Vector2(box.position.x + 8.0, box.position.y + box.size.y - 26.0)
		floor_r.size = Vector2(box.size.x - 16.0, 18.0)
		floor_r.z_index = -8
		parent.add_child(floor_r)

		var lbl: Label = Label.new()
		lbl.text = labels[i]
		lbl.position = Vector2(box.position.x + 4.0, box.position.y + 3.0)
		lbl.add_theme_font_size_override(&"font_size", 9)
		lbl.add_theme_color_override(&"font_color", Color(0.92, 0.94, 0.98))
		parent.add_child(lbl)


func _freeze_vfx_peak(node: Node, target_elapsed: float, sprite_frame: int) -> void:
	for ch: Node in node.get_children():
		if ch is SlashVfx.PixelVfxCanvas:
			var cv: SlashVfx.PixelVfxCanvas = ch as SlashVfx.PixelVfxCanvas
			cv.set_process(false)
			var step: float = 0.016
			var cur: float = 0.0
			while cur < target_elapsed:
				cv._process(step)
				cur += step
			cv.queue_redraw()
		elif ch is SlashVfx:
			var sv: SlashVfx = ch as SlashVfx
			sv.pause()
			if sv.sprite_frames != null and sv.sprite_frames.has_animation(sv.animation):
				var cnt: int = sv.sprite_frames.get_frame_count(sv.animation)
				sv.frame = clampi(sprite_frame, 0, maxi(0, cnt - 1))
		_freeze_vfx_peak(ch, target_elapsed, sprite_frame)


func _snap(cam: Camera2D, center: Vector2, zoom_v: float, fname: String) -> void:
	cam.position = center
	cam.zoom = Vector2(zoom_v, zoom_v)
	await process_frame
	await process_frame
	var img: Image = root.get_texture().get_image()
	img.resize(960, 540, Image.INTERPOLATE_NEAREST)
	img.save_png("%s/%s" % [OUT_DIR, fname])
	print_rich("SAVED ", fname)


func _run() -> void:
	var cam: Camera2D = Camera2D.new()
	root.add_child(cam)
	cam.make_current()

	var rig_scene: PackedScene = ResourceLoader.load("res://systems/player/player_rig.tscn") as PackedScene
	var enemy_scene: PackedScene = ResourceLoader.load("res://systems/enemies/enemy_base.tscn") as PackedScene
	var boar_data: EnemyData = ResourceLoader.load("res://data/enemies/boar.tres") as EnemyData
	var bandit_data: EnemyData = ResourceLoader.load("res://data/enemies/slaver.tres") as EnemyData

	var p1_specs: Array[Array] = [
		["iron_sword", "sword", &"iron_sword"],
		["crystal_sword", "sword", &"crystal_sword"],
		["iron_spear", "spear", &"iron_spear"],
		["battle_axe", "axe", &"battle_axe"],
	]

	# === PANEL 1: Kombo 1 (Atas) & Finisher 3 (Bawah) ===
	var p1: Node2D = Node2D.new()
	root.add_child(p1)
	_make_bg(p1, "PANEL 1 — Kombo 1 (Atas) & Finisher 3 (Bawah) 4 Kelas Senjata", [
		"K1: Pedang Besi", "K1: Pedang Kristal", "K1: Tombak Besi", "K1: Kapak Perang",
		"Fin: Pedang Besi", "Fin: Pedang Kristal", "Fin: Tombak Besi", "Fin: Kapak Perang",
	], 4, 118.0, 116.0)
	var rigs_p1: Array[Node2D] = []
	for i: int in 4:
		var cx: float = float(i) * 118.0 + 40.0
		var r1: Node2D = rig_scene.instantiate() as Node2D
		r1.set(&"controlled", false)
		r1.set(&"weapon", str(p1_specs[i][0]))
		r1.position = Vector2(cx, 22.0 + 88.0)
		p1.add_child(r1)
		rigs_p1.append(r1)

		var r3: Node2D = rig_scene.instantiate() as Node2D
		r3.set(&"controlled", false)
		r3.set(&"weapon", str(p1_specs[i][0]))
		r3.position = Vector2(cx, 22.0 + 116.0 + 88.0)
		p1.add_child(r3)
		rigs_p1.append(r3)
	await process_frame
	for i: int in 4:
		var cx: float = float(i) * 118.0 + 40.0
		var r1: Node2D = rigs_p1[i * 2]
		r1.call(&"face", Vector2.RIGHT)
		r1.call(&"play_attack_step", 0, 0.0)
		var ap1: AnimationPlayer = r1.get_node(^"AnimationPlayer") as AnimationPlayer
		if ap1 != null:
			for st: float in [0.11, 0.13, 0.15, 0.17]:
				ap1.seek(st, true)
				r1.call(&"sync_external", 0.016, true, false, false)
		SlashVfx.spawn_weapon_accent(p1, Vector2(cx, 22.0 + 76.0), Vector2.RIGHT, 1, str(p1_specs[i][1]), p1_specs[i][2] as StringName)

		var r3: Node2D = rigs_p1[i * 2 + 1]
		r3.call(&"face", Vector2.RIGHT)
		r3.call(&"play_attack_step", 2, 0.0)
		var ap3: AnimationPlayer = r3.get_node(^"AnimationPlayer") as AnimationPlayer
		if ap3 != null:
			for st3: float in [0.21, 0.23, 0.25, 0.27]:
				ap3.seek(st3, true)
				r3.call(&"sync_external", 0.016, true, false, true)
		SlashVfx.spawn_weapon_accent(p1, Vector2(cx, 22.0 + 116.0 + 76.0), Vector2.RIGHT, 3, str(p1_specs[i][1]), p1_specs[i][2] as StringName)
	_freeze_vfx_peak(p1, 0.064, 1)
	await _snap(cam, Vector2(236.0, 130.0), 1.0, "t3_panel1_combo.png")
	root.remove_child(p1)
	p1.free()

	# === PANEL 2: Charge Hold & Charge Spin 360° ===
	var p2: Node2D = Node2D.new()
	root.add_child(p2)
	_make_bg(p2, "PANEL 2 — Charge Hold (Atas) & Charge Spin 360 (Bawah)", [
		"Hold: Pedang", "Hold: Kristal", "Hold: Tombak", "Hold: Kapak",
		"Spin: Pedang", "Spin: Kristal", "Spin: Tombak", "Spin: Kapak",
	], 4, 118.0, 116.0)
	for i: int in 4:
		var cx: float = float(i) * 118.0 + 59.0
		var r_hold: Node2D = rig_scene.instantiate() as Node2D
		r_hold.set(&"controlled", false)
		r_hold.set(&"weapon", str(p1_specs[i][0]))
		r_hold.position = Vector2(cx, 22.0 + 88.0)
		p2.add_child(r_hold)
		r_hold.call(&"face", Vector2.RIGHT)
		r_hold.call(&"hold_weapon_windup")
		r_hold.call(&"update_charge_hold", 0.96)

		var r_spin: Node2D = rig_scene.instantiate() as Node2D
		r_spin.set(&"controlled", false)
		r_spin.set(&"weapon", str(p1_specs[i][0]))
		r_spin.position = Vector2(cx, 22.0 + 116.0 + 88.0)
		p2.add_child(r_spin)
		r_spin.call(&"face", Vector2.RIGHT)
		r_spin.call(&"play_charge_spin")
	_freeze_vfx_peak(p2, 0.096, 2)
	await _snap(cam, Vector2(236.0, 130.0), 1.0, "t3_panel2_charge.png")
	root.remove_child(p2)
	p2.free()

	# === PANEL 3: On-Hit Impact Senjata & Elemen ===
	var p3: Node2D = Node2D.new()
	root.add_child(p3)
	_make_bg(p3, "PANEL 3 — On-Hit Impact Senjata (Atas) & Elemen (Bawah)", [
		"Hit: Pedang", "Hit: Tombak", "Hit: Kapak", "Hit: Kritikal",
		"Elem: Terbakar", "Elem: Racun", "Elem: Beku", "Elem: Kristal/Holy",
	], 4, 118.0, 116.0)
	var p3_specs: Array[Array] = [
		[false, "sword", &""],
		[false, "spear", &""],
		[false, "axe", &""],
		[true, "sword", &""],
		[false, "sword", &"burn"],
		[false, "sword", &"poison"],
		[false, "spear", &"freeze"],
		[false, "sword", &"holy"],
	]
	for i: int in p3_specs.size():
		var col_i: int = i % 4
		var row_i: int = i / 4
		var cx: float = float(col_i) * 118.0 + 52.0
		var cy: float = 22.0 + float(row_i) * 116.0 + 84.0
		var en: EnemyBase = enemy_scene.instantiate() as EnemyBase
		en.data = boar_data
		en.position = Vector2(cx, cy)
		p3.add_child(en)
		en.set_physics_process(false)
		if en.state_machine != null:
			en.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
		SlashVfx.spawn_impact(p3, Vector2(cx, cy - 10.0), bool(p3_specs[i][0]), Vector2.RIGHT, str(p3_specs[i][1]), p3_specs[i][2] as StringName)
	_freeze_vfx_peak(p3, 0.064, 1)
	await _snap(cam, Vector2(236.0, 130.0), 1.0, "t3_panel3_impact.png")
	root.remove_child(p3)
	p3.free()

	# === PANEL 4: Aura & Lencana Status Musuh ===
	var p4: Node2D = Node2D.new()
	root.add_child(p4)
	_make_bg(p4, "PANEL 4 — Lencana & Aura Status Musuh (EnemyStatusVfx)", [
		"Status: Terbakar", "Status: Racun", "Status: Beku", "Kombo: 3 Status",
	], 4, 118.0, 136.0)
	var p4_sets: Array[Array] = [
		[&"burn"],
		[&"poison"],
		[&"freeze"],
		[&"burn", &"poison", &"freeze"],
	]
	for i: int in p4_sets.size():
		var cx: float = float(i) * 118.0 + 59.0
		var cy: float = 22.0 + 108.0
		var en: EnemyBase = enemy_scene.instantiate() as EnemyBase
		en.data = bandit_data if (bandit_data != null and i % 2 == 1) else boar_data
		en.position = Vector2(cx, cy)
		p4.add_child(en)
		en.set_physics_process(false)
		if en.state_machine != null:
			en.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
		en.hp = int(float(en.max_hp) * 0.65)
		en._update_hp_bar()
		for sid: Variant in p4_sets[i]:
			en.apply_status(sid as StringName, 6.0)
		if en._status_vfx != null:
			for _sp: int in 6:
				en._status_vfx._process(0.18)
	await _snap(cam, Vector2(236.0, 90.0), 1.0, "t3_panel4_status.png")
	root.remove_child(p4)
	p4.free()

	quit(0)
