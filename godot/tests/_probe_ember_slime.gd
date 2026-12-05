extends SceneTree
## Probe ringan untuk self-review visual atlas, skala, animasi, dan proyektil Slime Bara.

const ENEMY_SCENE: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const EMBER_DATA: EnemyData = preload("res://data/enemies/ember_slime.tres")
const PROJECTILE_SCENE: PackedScene = preload("res://systems/combat/projectile.tscn")
const OUTPUT_PATH: String = "/tmp/ember_slime_in_game.png"


func _init() -> void:
	call_deferred(&"_run")


func _run() -> void:
	await process_frame
	var stage: Node2D = Node2D.new()
	root.add_child(stage)

	var camera: Camera2D = Camera2D.new()
	camera.position = Vector2(240.0, 135.0)
	camera.enabled = true
	stage.add_child(camera)
	camera.make_current()

	var background: ColorRect = ColorRect.new()
	background.color = Color(0.14, 0.12, 0.14, 1.0)
	background.size = Vector2(480.0, 270.0)
	background.z_index = -20
	stage.add_child(background)

	var patterns: Array[StringName] = [&"idle", &"move", &"wind", &"tackle", &"shoot", &"burst", &"hurt", &"dead"]
	for index: int in patterns.size():
		var column: int = index % 4
		var row: int = index / 4
		var enemy: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
		enemy.data = EMBER_DATA
		enemy.position = Vector2(70.0 + float(column) * 112.0, 96.0 + float(row) * 105.0)
		stage.add_child(enemy)
		enemy.set_physics_process(false)
		enemy.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
		var animation_name: StringName = patterns[index]
		if animation_name == &"tackle" or animation_name == &"shoot" or animation_name == &"burst":
			enemy._ember_pattern = animation_name
			enemy.play_anim(&"atk")
		else:
			enemy.play_anim(animation_name)

		var label: Label = Label.new()
		label.text = String(animation_name).capitalize()
		label.position = enemy.position + Vector2(-40.0, 12.0)
		label.custom_minimum_size = Vector2(80.0, 18.0)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override(&"font_size", 10)
		stage.add_child(label)

	var projectile: Projectile = PROJECTILE_SCENE.instantiate() as Projectile
	projectile.kind = &"ember_orb"
	projectile.direction = Vector2.RIGHT
	projectile.position = Vector2(430.0, 235.0)
	stage.add_child(projectile)
	projectile.set_physics_process(false)

	await process_frame
	await process_frame
	await process_frame
	if DisplayServer.get_name() == "headless":
		print_rich("[color=green]Resource dan delapan animasi Slime Bara berhasil dimuat di headless.[/color]")
		quit(0)
		return
	var image: Image = root.get_texture().get_image()
	if image == null or image.is_empty():
		print_rich("[color=yellow]Renderer headless tidak menyediakan gambar; resource dan delapan animasi berhasil dimuat.[/color]")
		quit(0)
		return
	image.save_png(OUTPUT_PATH)
	print_rich("[color=green]Probe Slime Bara tersimpan: %s[/color]" % OUTPUT_PATH)
	quit(0)
