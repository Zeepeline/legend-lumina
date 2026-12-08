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
	_assert(leader.has_pack_coordination(), "Leader shroom memiliki pack_id aktif")

	var members: Array[EnemyBase] = leader.get_pack_members()
	_assert(members.size() == 4, "Koordinator gerombolan mencatat 4 anggota (%d)" % members.size())

	var all_same_pack: bool = true
	var min_pair_dist: float = 9999.0
	for i: int in members.size():
		if members[i].pack_id != leader.pack_id:
			all_same_pack = false
		for j: int in range(i + 1, members.size()):
			var d: float = members[i].position.distance_to(members[j].position)
			if d < min_pair_dist:
				min_pair_dist = d
	_assert(all_same_pack, "Ke-4 jamur berbagi pack_id yang sama")
	_assert(min_pair_dist >= 16.0 and min_pair_dist <= 45.0, "Ke-4 jamur bergerombol rapi tanpa bertumpuk (min_dist=%.1f)" % min_pair_dist)

	# 2. Pastikan bos squeen TIDAK memunculkan gerombolan 4
	var boss: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	boss.name = "SqueenTestBoss"
	boss.data = SQUEEN_DATA
	boss.position = Vector2(400.0, 200.0)
	arena.add_child(boss)
	await process_frame
	await process_frame
	_assert(not boss.has_pack_coordination(), "Bos squeen tidak ikut spawn gerombolan 4")

	# 3. Verifikasi giliran serangan bergantian: 0 -> 1 -> 2 -> 3 -> 0
	var pid: StringName = leader.pack_id
	for turn_step: int in 5:
		var expected_idx: int = turn_step % 4
		# Pastikan tidak terhalang jeda waktu di tes unit
		if EnemyBase._pack_states.has(pid):
			EnemyBase._pack_states[pid]["next_ready_ms"] = 0
		var holder: EnemyBase = members[expected_idx]
		_assert(holder.can_start_pack_attack(), "Giliran %d: anggota %d boleh menyerang" % [turn_step, expected_idx])
		_assert(holder.claim_pack_turn(), "Giliran %d: anggota %d berhasil mengklaim giliran" % [turn_step, expected_idx])
		for other_idx: int in 4:
			if other_idx == expected_idx:
				continue
			_assert(not members[other_idx].can_start_pack_attack(), "Saat anggota %d menyerang, anggota %d harus menunggu" % [expected_idx, other_idx])
			_assert(not members[other_idx].claim_pack_turn(), "Anggota %d tidak bisa menyerobot giliran anggota %d" % [other_idx, expected_idx])
		holder.release_pack_turn()

	# 4. Jika pemegang giliran mati/keluar di tengah serangan, giliran tetap lanjut tanpa macet
	EnemyBase._pack_states[pid]["next_ready_ms"] = 0
	var active_m: EnemyBase = members[1]
	_assert(active_m.claim_pack_turn(), "Anggota 1 mengklaim giliran sebelum gugur")
	active_m.queue_free()
	await process_frame
	await process_frame
	var remaining: Array[EnemyBase] = leader.get_pack_members()
	_assert(remaining.size() == 3, "Sisa anggota gerombolan menjadi 3 setelah 1 gugur (%d)" % remaining.size())
	EnemyBase._pack_states[pid]["next_ready_ms"] = 0
	var any_can_attack: bool = false
	for rem: EnemyBase in remaining:
		if rem.can_start_pack_attack():
			any_can_attack = true
			break
	_assert(any_can_attack, "Setelah pemegang giliran gugur, anggota tersisa tetap bisa melanjutkan giliran")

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

	# 6. Cleanup penuh -> state pack terhapus bersih
	arena.queue_free()
	await process_frame
	await process_frame
	_assert(not EnemyBase._pack_states.has(pid), "State gerombolan dibersihkan otomatis saat semua anggota keluar")

	print_rich("[color=green]Test Shroom Pack & Water VFX: %d lolos, %d gagal[/color]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
