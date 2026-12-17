extends SceneTree
## Inspeksi headless terbatas terhadap reaksi damage pada scene musuh nyata.
const ENEMY: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const Reaction = preload("res://systems/combat/enemy_hit_reaction.gd")
var _issues: Array[String] = []

func _init() -> void:
	_run.call_deferred()

func _require(ok: bool, text: String) -> void:
	if not ok:
		_issues.append(text)
		push_error(text)

func _run() -> void:
	var scene: Node2D = Node2D.new()
	root.add_child(scene)
	current_scene = scene
	for id: String in ["ember_slime", "slaver", "golem", "golemk"]:
		var enemy: EnemyBase = ENEMY.instantiate() as EnemyBase
		enemy.data = ResourceLoader.load("res://data/enemies/%s.tres" % id) as EnemyData
		scene.add_child(enemy)
		await process_frame
		enemy.set_physics_process(false)
		enemy.state_machine.set_physics_process(false)
		enemy.state_machine.set_process(false)
		enemy.hp = 10000
		enemy.max_hp = 10000
		var resistant: bool = id in ["golem", "golemk"]
		var distances: Array[float] = []
		for stage: int in range(1, 4):
			enemy.state_machine.transition_to(&"Idle")
			enemy.set("_stagger_guard", 0.0)
			enemy.position = Vector2.ZERO
			enemy.apply_direct_damage(1, false, Vector2.RIGHT * 140, "sword", &"", Callable(), stage)
			_require(enemy.hp > 0, "Musuh mati saat inspeksi: " + id)
			var hurt: bool = enemy.state_machine.is_in(&"Hurt")
			_require(hurt == (not resistant or stage == 3), "Ketahanan stagger salah: %s tahap %d" % [id, stage])
			var target: Node2D = enemy.get("_recoil_target") as Node2D
			var rest: Vector2 = enemy.get("_recoil_rest") as Vector2
			var scale_before: Vector2 = target.scale
			_require(target.position.x > rest.x, "Sentakan tidak terlihat/searah: " + id)
			_require((target.position - rest).is_equal_approx((target.position - rest).round()), "Sentakan keluar grid piksel")
			if hurt:
				var state: EnemyHurtState = enemy.state_machine.current as EnemyHurtState
				var duration: float = float(state.get("_timer"))
				for index: int in range(ceili(duration * 60.0) + 1):
					await physics_frame
					if enemy.state_machine.is_in(&"Hurt"):
						state.physics_update(1.0 / 60.0)
				_require(not enemy.state_machine.is_in(&"Hurt"), "Stun tidak selesai: " + id)
				distances.append(enemy.position.x)
			else:
				distances.append(0.0)
			enemy.call("_reset_hit_recoil")
			_require(target.position.is_equal_approx(rest) and target.scale.is_equal_approx(scale_before), "Recoil mengubah ukuran/posisi dasar: " + id)
			await process_frame
		if not resistant:
			_require(distances[0] < distances[1] and distances[1] < distances[2], "Dorongan kombo tidak meningkat: " + id)
			enemy.state_machine.transition_to(&"Idle")
			enemy.set("_stagger_guard", 0.0)
			var incoming: Hitbox = Hitbox.new()
			incoming.position = enemy.position + Vector2.RIGHT * 20.0
			incoming.damage = 1
			incoming.knockback = 140.0
			incoming.combo_stage = 2
			incoming.push_direction = Vector2.RIGHT
			scene.add_child(incoming)
			enemy.call("_on_hurtbox_hurt", incoming)
			_require(enemy.velocity.x > 0.0, "Hitbox melewati badan membalik arah dorongan: " + id)
			incoming.queue_free()
		if resistant:
			enemy.state_machine.transition_to(&"Idle")
			enemy.set("_stagger_guard", 0.0)
			enemy.apply_direct_damage(1, false, Vector2.RIGHT * 140, "sword", &"", Callable(), 3)
			var timer: float = float(enemy.state_machine.current.get("_timer"))
			enemy.state_machine.current.physics_update(0.03)
			enemy.apply_direct_damage(1, false, Vector2.RIGHT * 140, "sword", &"", Callable(), 3)
			_require(float(enemy.state_machine.current.get("_timer")) < timer, "Finisher mereset stun terus-menerus: " + id)
		if id == "slaver":
			var rig: PixelKitRig = enemy.get("_pixel_rig") as PixelKitRig
			var checks: int = 0
			for direction: String in PixelKitRig.DIRS:
				enemy.face_toward(Vector2.DOWN.rotated(float(PixelKitRig.DIRS.find(direction)) * PI / 4.0))
				for stage: int in range(1, 4):
					enemy.state_machine.transition_to(&"Hurt", {"duration": 0.11, "combo_stage": stage})
					var pose: Sprite2D = enemy.get("_hurt_pose") as Sprite2D
					_require(is_instance_valid(pose), "Pose hurt bandit tidak dibuat")
					pose.set_process(false)
					var body: Sprite2D = rig.get("_sprite") as Sprite2D
					_require(pose.visible and not body.visible, "Sprite lama tergambar di bawah pose baru")
					_require(pose.texture.resource_path.ends_with("hurt_combo.png"), "Gameplay tidak memakai aset pose baru")
					_require(pose.material == body.material, "Flash tidak mengikuti pose baru")
					var total: float = [0.17, 0.25, 0.36][stage - 1]
					var weights: Array[float] = [0.14, 0.24, 0.20, 0.18, 0.16, 0.08]
					var elapsed: float = 0.0
					var before: float = 0.0
					for frame: int in range(6):
						var target: float = elapsed + total * weights[frame] * 0.5
						pose.call("advance", target - before)
						_require(int(pose.get("phase")) == frame, "Urutan fase hurt salah")
						_require(pose.region_rect.position == Vector2(frame * 88, (PixelKitRig.DIRS.find(direction) * 3 + stage - 1) * 88), "Arah/tahap atlas hurt salah")
						before = target
						elapsed += total * weights[frame]
						checks += 1
					pose.call("advance", total - before + 0.001)
					_require(not bool(pose.get("active")) and body.visible and not pose.visible, "Pose tidak memulihkan sprite normal")
				enemy.state_machine.transition_to(&"Idle")
			for next_anim: StringName in [&"wind", &"atk"]:
				enemy.start_hit_pose(3)
				enemy.play_anim(next_anim)
				_require(not bool((enemy.get("_hurt_pose") as Sprite2D).get("active")), "Pose tertinggal saat menyerang")
			enemy.play_anim(&"idle")
			enemy.start_hit_pose(3)
			enemy.apply_direct_damage(20000, false, Vector2.RIGHT)
			_require(enemy.state_machine.is_in(&"Dead") and not bool((enemy.get("_hurt_pose") as Sprite2D).get("active")), "Pose tidak dibatalkan saat mati")
			print_rich("Pose bandit gameplay: %d fase × arah/tahap diperiksa." % checks)
		if id == "golemk":
			enemy.state_machine.transition_to(&"Attack")
			enemy.set("_stagger_guard", 0.0)
			enemy.apply_direct_damage(1, false, Vector2.RIGHT * 140, "sword", &"", Callable(), 3)
			_require(enemy.state_machine.is_in(&"Attack"), "Finisher membatalkan serangan bos yang terlindungi")
			enemy.set_punishable(true)
			enemy.apply_direct_damage(1, false, Vector2.RIGHT * 140, "sword", &"", Callable(), 3)
			_require(enemy.state_machine.is_in(&"Hurt"), "Celah pemulihan bos tidak bisa dihukum")
			enemy.apply_direct_damage(20000, false, Vector2.RIGHT * 140)
			_require(enemy.state_machine.is_in(&"Dead"), "Ketahanan bos menghalangi kematian")
		print_rich("Reaksi %s: jarak dorong per tahap %s" % [id, distances])
		enemy.queue_free()
		await process_frame
	_require(Reaction.profile(1, false, false, false)["duration"] < Reaction.profile(3, false, false, false)["duration"], "Durasi finisher tidak berbeda")
	print_rich("Inspeksi reaksi musuh: %d masalah." % _issues.size())
	scene.queue_free()
	await process_frame
	quit(0 if _issues.is_empty() else 1)
