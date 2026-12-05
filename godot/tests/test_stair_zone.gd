extends SceneTree
## Unit test komprehensif untuk StairZone:
## 1) Pace multiplier asimetris (mendaki lebih berat ~0.78x, menuruni lebih ringan ~0.96x, menyamping 1.0x).
## 2) Pixel step-hop bulat (-1..-2 px) pada visual karakter + skala bayangan mengecil tanpa menggeser Camera2D.
## 3) Per-rung footstep audio ber-pitch naik saat mendaki & turun saat menuruni tangga (0 leak di Dummy).
## 4) Reset bersih visual & pelepasan sinyal saat keluar tangga / _exit_tree().
## 5) Keberadaan seluruh 4 StairZone di village.tscn & 2 StairZone di kakademi.tscn.

const PLAYER_SCENE: PackedScene = preload("res://systems/player/player.tscn")
const VILLAGE_SCENE: PackedScene = preload("res://maps/village.tscn")
const KAKADEMI_SCENE: PackedScene = preload("res://maps/kakademi.tscn")

var _passed: int = 0
var _failed: int = 0


func _initialize() -> void:
	call_deferred("_run_all")


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("FAIL: " + msg)


func _run_all() -> void:
	await _test_math_and_pace()
	await _test_live_player_climb_and_reset()
	_test_scene_placement()
	print_rich("[color=green]test_stair_zone: %d passed, %d failed[/color]" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _test_math_and_pace() -> void:
	var zone: StairZone = StairZone.new()
	zone.configure(Vector2(30.0, 28.0), 4, &"wood", 2.0)
	root.add_child(zone)
	await process_frame

	_assert(is_equal_approx(zone.compute_pace_multiplier(Vector2.UP), 0.78), "mendaki lurus ke atas memakai 0.78x")
	_assert(is_equal_approx(zone.compute_pace_multiplier(Vector2.DOWN), 0.96), "menuruni lurus ke bawah memakai 0.96x")
	_assert(is_equal_approx(zone.compute_pace_multiplier(Vector2.RIGHT), 1.0), "jalan menyamping tetap 1.0x")
	_assert(zone.compute_pace_multiplier(Vector2(0.5, -0.86)) < 0.90, "mendaki serong ikut melambat proporsional")

	# Cek indeks anak tangga (0 = paling atas, 3 = paling bawah)
	_assert(zone.compute_rung_index(-13.0) == 0, "bibir atas = anak tangga 0")
	_assert(zone.compute_rung_index(13.0) == 3, "bibir bawah = anak tangga 3")

	# Cek step-hop selalu bilangan piksel bulat <= 0 dan puncak mencapai -2 px
	var hop_mid: float = zone.compute_hop_offset_px(-10.5, 60.0)
	_assert(is_equal_approx(hop_mid, roundf(hop_mid)), "hop offset wajib piksel bulat (tanpa sub-piksel)")
	_assert(hop_mid <= -1.0 and hop_mid >= -2.0, "tengah undakan menghasilkan angkatan -1..-2 px")
	_assert(is_equal_approx(zone.compute_hop_offset_px(-10.5, 0.0), 0.0), "berhenti diam di tangga menghasilkan hop 0 px")

	zone.queue_free()
	await process_frame


func _test_live_player_climb_and_reset() -> void:
	var stage: Node2D = Node2D.new()
	root.add_child(stage)

	var zone: StairZone = StairZone.new()
	zone.position = Vector2(200.0, 200.0)
	zone.configure(Vector2(40.0, 40.0), 5, &"stone", 2.0)
	stage.add_child(zone)

	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(200.0, 218.0)
	stage.add_child(player)

	for _i: int in 3:
		await physics_frame

	_assert(StairZone.is_actor_on_stairs(player), "Player terdeteksi berada di dalam StairZone")
	_assert(is_equal_approx(StairZone.get_pace_multiplier(player, Vector2.UP), 0.78), "StairZone.get_pace_multiplier aktif untuk Player")

	var cam_base_pos: Vector2 = player.camera.position

	# Simulasikan Arka mendaki dari bawah (y=218) ke atas (y=182) melewati beberapa anak tangga
	var pitches_up: Array[float] = []
	var saw_hop: bool = false
	var saw_shadow_shrink: bool = false
	var shd: Polygon2D = player.get_node_or_null("Shadow") as Polygon2D
	for step_i: int in 12:
		player.velocity = Vector2(0.0, -72.0)
		player.global_position += Vector2(0.0, -3.0)
		var prev_cnt: int = zone.get_step_trigger_count()
		await physics_frame
		if zone.get_step_trigger_count() > prev_cnt:
			pitches_up.append(zone.get_last_step_pitch())
		if shd != null and shd.scale.x < 0.98:
			saw_shadow_shrink = true
		for ch: Node in player.get_children():
			if ch is PixelKitRig:
				var pkr: PixelKitRig = ch as PixelKitRig
				if pkr.get_child_count() > 0:
					var sp: Sprite2D = pkr.get_child(0) as Sprite2D
					if sp != null and sp.offset.y <= -1.0:
						saw_hop = true
		if player.sprite != null and player.sprite.position.y <= -1.0:
			saw_hop = true

	_assert(saw_hop, "Visual karakter mengalami pixel step-hop saat meniti tangga")
	_assert(saw_shadow_shrink, "Bayangan kaki mengecil sesaat ketika melangkahi undakan")
	_assert(player.camera.position == cam_base_pos, "Camera2D tidak ikut berguncang oleh step-hop")
	_assert(pitches_up.size() >= 3, "Melintasi anak tangga memicu SFX per undakan (%d kali)" % pitches_up.size())
	if pitches_up.size() >= 2:
		_assert(pitches_up[pitches_up.size() - 1] > pitches_up[0], "Pitch langkah naik bertahap saat mendaki tangga")

	# Simulasikan menuruni tangga: pitch harus turun bertahap
	var pitches_dn: Array[float] = []
	for step_j: int in 12:
		player.velocity = Vector2(0.0, 72.0)
		player.global_position += Vector2(0.0, 3.0)
		var prev_cnt2: int = zone.get_step_trigger_count()
		await physics_frame
		if zone.get_step_trigger_count() > prev_cnt2:
			pitches_dn.append(zone.get_last_step_pitch())
	if pitches_dn.size() >= 2:
		_assert(pitches_dn[pitches_dn.size() - 1] < pitches_dn[0], "Pitch langkah turun bertahap saat menuruni tangga")

	# Keluar dari tangga -> semua offset & skala wajib pulih ke bawaan
	player.velocity = Vector2.ZERO
	player.global_position = Vector2(200.0, 290.0)
	for _k: int in 3:
		await physics_frame

	_assert(not StairZone.is_actor_on_stairs(player), "Player dilepas dari StairZone setelah keluar area")
	_assert(is_equal_approx(StairZone.get_pace_multiplier(player, Vector2.UP), 1.0), "Pace kembali 1.0x di luar tangga")
	if shd != null:
		_assert(shd.scale.is_equal_approx(Vector2.ONE), "Skala bayangan kembali 1.0x setelah keluar tangga")
	for ch2: Node in player.get_children():
		if ch2 is PixelKitRig:
			var pkr2: PixelKitRig = ch2 as PixelKitRig
			if pkr2.get_child_count() > 0:
				var sp2: Sprite2D = pkr2.get_child(0) as Sprite2D
				if sp2 != null:
					_assert(sp2.offset.is_equal_approx(Vector2.ZERO), "Offset PixelKitRig kembali (0,0) setelah keluar tangga")

	stage.queue_free()
	for _m: int in 2:
		await process_frame


func _test_scene_placement() -> void:
	var vil: Node2D = VILLAGE_SCENE.instantiate() as Node2D
	var vil_ys: Node = vil.get_node_or_null("YSorted")
	_assert(vil_ys != null, "village.tscn memiliki YSorted")
	var v_zones: int = 0
	if vil_ys != null:
		for i: int in 4:
			var zn: StairZone = vil_ys.get_node_or_null("VillageStairZone_%d" % i) as StairZone
			if zn != null and zn.surface_type == &"wood" and zn.rung_count == 4:
				v_zones += 1
	_assert(v_zones == 4, "village.tscn memiliki 4 VillageStairZone_0..3 bertipe wood (ditemukan %d)" % v_zones)
	vil.free()

	var kak: Node2D = KAKADEMI_SCENE.instantiate() as Node2D
	var kak_ys: Node = kak.get_node_or_null("YSorted")
	_assert(kak_ys != null, "kakademi.tscn memiliki YSorted")
	if kak_ys != null:
		var ez: StairZone = kak_ys.get_node_or_null("AcadEntryStairZone") as StairZone
		var tz: StairZone = kak_ys.get_node_or_null("AcadTerraceStairZone") as StairZone
		_assert(ez != null and ez.surface_type == &"stone" and ez.rung_count == 9, "kakademi.tscn memiliki AcadEntryStairZone (9 undakan batu)")
		_assert(tz != null and tz.surface_type == &"stone" and tz.rung_count == 15, "kakademi.tscn memiliki AcadTerraceStairZone (15 undakan batu)")
	kak.free()
