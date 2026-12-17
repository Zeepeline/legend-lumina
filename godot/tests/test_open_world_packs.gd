extends SceneTree
## Kawanan di medan terbuka: batas per ekor, pewarisan slot, cooldown saat habis, dan pembersihan.

# Dirakit saat jalan, dan berkas ini sengaja tidak menyebut tipe EnemyBase: keduanya membuat
# enemy_base.gd dimuat sebelum enemy_base.tscn sehingga scene-nya kosong.
const FAKE: String = """
extends "res://systems/world/open_world_mob_spawner.gd"

func can_spawn_at(_point: Vector2) -> bool:
	return true

func _ground_ready(_point: Vector2) -> bool:
	return true

func _on_screen(_point: Vector2, _player_point: Vector2) -> bool:
	return false

func _is_sand(_point: Vector2) -> bool:
	return false

func _enemy_data(_key: Vector2i, _point: Vector2) -> EnemyData:
	return MOSS_BALL

func _cooldown(key: Vector2i) -> float:
	return 99.0 if beaten.has(key) else 0.0

func _record_defeat(key: Vector2i) -> void:
	beaten[key] = true

var beaten: Dictionary = {}
"""

var _failed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failed += 1
		print("FAIL: ", msg)


func _initialize() -> void:
	call_deferred(&"_run")


func _mobs(sp: Node) -> Array[Node]:
	var out: Array[Node] = []
	for child: Node in sp.get_children():
		if not child.is_queued_for_deletion() and int(child.get(&"hp")) > 0:
			out.append(child)
	return out


func _run() -> void:
	var script: GDScript = GDScript.new()
	script.source_code = FAKE
	script.reload()
	var sp: Node2D = script.new() as Node2D
	root.add_child(sp)
	sp.set_physics_process(false)
	for i: int in 8:
		sp._update_at(Vector2.ZERO)
		await process_frame
		await process_frame
	_assert(_mobs(sp).size() == 6, "batas 6 ekor, bukan 6 kawanan: %d" % _mobs(sp).size())
	_assert(sp._active.size() == 2, "dua kawanan: %d" % sp._active.size())
	var key: Vector2i = sp._active.keys()[0]
	var pack: Array = sp._active[key].get_pack_members()
	pack[0].apply_direct_damage(9999, false, Vector2.ZERO)
	await create_timer(0.8).timeout # larut lalu keluar sebelum pemeriksaan berikutnya
	_assert(not sp.beaten.has(key), "slot belum kalah selama masih ada anggota")
	_assert(sp._active.get(key) == pack[1], "slot diwariskan")
	sp._update_at(Vector2.ZERO)
	pack[1].apply_direct_damage(9999, false, Vector2.ZERO)
	pack[2].apply_direct_damage(9999, false, Vector2.ZERO)
	await create_timer(0.8).timeout
	_assert(sp.beaten.has(key) and not sp._active.has(key), "cooldown mulai saat sekawanan habis")
	sp._update_at(Vector2(9000, 9000))
	await process_frame
	await process_frame
	_assert(_mobs(sp).filter(func(m: Node2D) -> bool: return m.global_position.length() < 2000.0).is_empty(), "sekawanan ikut dilepas saat pemain jauh")
	sp.shutdown()
	await process_frame
	await process_frame
	_assert(_mobs(sp).is_empty(), "shutdown bersih")
	sp.queue_free()
	await process_frame
	print("Test Open World Packs: %d gagal" % _failed)
	quit(0 if _failed == 0 else 1)
