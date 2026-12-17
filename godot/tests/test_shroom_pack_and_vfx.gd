extends SceneTree

const ENEMY_SCENE: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const SHROOM_DATA: EnemyData = preload("res://data/enemies/shroom.tres")
const SQUEEN_DATA: EnemyData = preload("res://data/enemies/squeen.tres")

var _passed: int = 0
var _failed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % msg)


func _initialize() -> void:
	call_deferred(&"_run")


func _run() -> void:
	var arena: Node2D = Node2D.new()
	arena.name = "TestShroomArena"
	root.add_child(arena)

	# 1. Spawn 1 shroom -> otomatis jadi gerombolan 4 jamur tanpa rekursi
	var leader: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	leader.name = "ShroomTestLeader"
	leader.data = SHROOM_DATA
	leader.position = Vector2(200.0, 200.0)
	arena.add_child(leader)

	await process_frame
	await process_frame

	var shrooms: Array[EnemyBase] = []
	for child: Node in arena.get_children():
		var eb: EnemyBase = child as EnemyBase
		if eb != null and eb.data != null and eb.data.id == &"shroom":
			shrooms.append(eb)

	_assert(shrooms.size() == 4, "1 spawn shroom memunculkan tepat 4 jamur (ditemukan %d)" % shrooms.size())
	_assert(leader.pack_brain != null, "Leader shroom memiliki otak kawanan")

	var members: Array[EnemyBase] = leader.get_pack_members()
	_assert(members.size() == 4, "Koordinator gerombolan mencatat 4 anggota (%d)" % members.size())

	var all_same_pack: bool = true
	var min_pair_dist: float = 9999.0
	for i: int in members.size():
		if members[i].pack_brain != leader.pack_brain:
			all_same_pack = false
		for j: int in range(i + 1, members.size()):
			var d: float = members[i].position.distance_to(members[j].position)
			if d < min_pair_dist:
				min_pair_dist = d
	_assert(all_same_pack, "Ke-4 jamur berbagi otak kawanan yang sama")
	_assert(min_pair_dist >= 16.0 and min_pair_dist <= 45.0, "Ke-4 jamur bergerombol rapi tanpa bertumpuk (min_dist=%.1f)" % min_pair_dist)

	# 2. Pastikan bos squeen TIDAK memunculkan gerombolan 4
	var boss: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	boss.name = "SqueenTestBoss"
	boss.data = SQUEEN_DATA
	boss.position = Vector2(400.0, 200.0)
	arena.add_child(boss)
	await process_frame
	await process_frame
	_assert(boss.pack_brain == null, "Bos squeen tidak ikut spawn gerombolan 4")

	# 3. Anggota yang keluar tidak membuat kawanan macet (perilaku lain: test_pack_brain.gd)
	members[1].queue_free()
	await process_frame
	await process_frame
	_assert(leader.get_pack_members().size() == 3, "Sisa anggota kawanan menjadi 3 setelah 1 keluar")

	# 5. Verifikasi VFX elemen air (windup, dash, impact, step)
	var vfx_holder: Node2D = Node2D.new()
	arena.add_child(vfx_holder)
	SlashVfx.spawn_water_shroom_vfx(vfx_holder, Vector2(100.0, 100.0), &"windup", Vector2.RIGHT)
	var c_wind: int = vfx_holder.get_child_count()
	_assert(c_wind >= 2, "VFX windup air memunculkan cincin + gelembung (%d node)" % c_wind)

	SlashVfx.spawn_water_shroom_vfx(vfx_holder, Vector2(120.0, 100.0), &"dash", Vector2.RIGHT)
	var c_dash: int = vfx_holder.get_child_count() - c_wind
	_assert(c_dash >= 2, "VFX dash Aqua Rush memunculkan semprotan buih + tetes air (%d node)" % c_dash)

	SlashVfx.spawn_water_shroom_vfx(vfx_holder, Vector2(140.0, 100.0), &"impact", Vector2.RIGHT)
	var c_imp: int = vfx_holder.get_child_count() - c_wind - c_dash
	_assert(c_imp >= 2, "VFX impact air memunculkan riak + cipratan (%d node)" % c_imp)

	SlashVfx.spawn_water_shroom_vfx(vfx_holder, Vector2(160.0, 100.0), &"step", Vector2.RIGHT)
	var c_step: int = vfx_holder.get_child_count() - c_wind - c_dash - c_imp
	_assert(c_step >= 1, "VFX langkah air memunculkan percikan kaki (%d node)" % c_step)

	arena.queue_free()
	await process_frame
	await process_frame
	print_rich("[color=green]Test Shroom Pack & Water VFX: %d lolos, %d gagal[/color]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
