extends SceneTree
## Suite tes khusus T3: Identitas VFX tempur per jenis senjata, Charge Attack berkarakter, & EnemyStatusVfx.

var _passed: int = 0
var _failed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("FAIL [T3]: " + msg)


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_hitbox_and_rig_trail_styles()
	_test_slash_vfx_weapons_and_elements()
	_test_charge_aura_and_spin_variants()
	_test_enemy_status_vfx_lifecycle()
	_test_projectile_elemental_impact()

	print_rich("[color=lime]T3 Combat VFX Test Summary: %d passed, %d failed[/color]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_hitbox_and_rig_trail_styles() -> void:
	var hb: Hitbox = Hitbox.new()
	_assert(hb.weapon_type == "" and hb.weapon_id == &"" and hb.element_id == &"", "Hitbox default metadata kosong (kompatibel mundur)")
	hb.weapon_type = "sword"
	hb.weapon_id = &"crystal_sword"
	hb.element_id = &"holy"
	_assert(hb.weapon_id == &"crystal_sword" and hb.element_id == &"holy", "Hitbox menyimpan metadata senjata & elemen")
	hb.free()

	var trail: RigTrail = RigTrail.new()
	for spec: Array in [
		["starter_sword", &"sword", 2.0],
		["steel_sword", &"steel", 2.4],
		["crystal_sword", &"crystal", 2.5],
		["iron_spear", &"spear", 1.35],
		["battle_axe", &"axe", 3.5],
	]:
		trail.configure_weapon(str(spec[0]))
		_assert(trail.weapon_style == (spec[1] as StringName), "RigTrail style untuk %s" % str(spec[0]))
		_assert(is_equal_approx(trail.outer_boost, float(spec[2])), "RigTrail outer_boost untuk %s" % str(spec[0]))
		# Pastikan warna tetap melewati pengecualian outline rig_outline.gdshader (b > 0.97 && g > 0.78)
		_assert(trail.tail_color.b > 0.97 and trail.tail_color.g > 0.78, "RigTrail %s lolos pengecualian shader outline" % str(spec[0]))
	trail.free()


func _test_slash_vfx_weapons_and_elements() -> void:
	var host: Node2D = Node2D.new()
	root.add_child(host)

	# 1. Semua 6 senjata + unarmed untuk kombo 1 & finisher kombo 3
	var combos: Array[Array] = [
		["sword", &"starter_sword"],
		["sword", &"iron_sword"],
		["sword", &"steel_sword"],
		["sword", &"crystal_sword"],
		["spear", &"iron_spear"],
		["axe", &"battle_axe"],
		["unarmed", &""],
	]
	for item: Array in combos:
		var wt: String = str(item[0])
		var wid: StringName = item[1] as StringName
		for step: int in [1, 3]:
			var before: int = host.get_child_count()
			SlashVfx.spawn_weapon_accent(host, Vector2(64, 64), Vector2.RIGHT, step, wt, wid)
			_assert(host.get_child_count() > before, "spawn_weapon_accent (%s/%s step %d) membuat node VFX" % [wt, String(wid), step])

	# 2. On-hit impact per senjata & elemen (0 Polygon2D/Line2D, semua memakai AnimatedSprite2D + PixelVfxCanvas)
	for wt_i: String in ["sword", "spear", "axe", "unarmed"]:
		var box_w: Node2D = Node2D.new()
		host.add_child(box_w)
		SlashVfx.spawn_impact(box_w, Vector2(40, 40), false, Vector2.RIGHT, wt_i, &"")
		_assert(box_w.get_child_count() >= 2, "spawn_impact senjata %s membuat sprite + kanvas piksel" % wt_i)
		var has_bad: bool = false
		for ch: Node in box_w.get_children():
			if ch is Polygon2D or ch is Line2D:
				has_bad = true
		_assert(not has_bad, "spawn_impact senjata %s bebas Polygon2D/Line2D" % wt_i)

	for el_i: StringName in [&"burn", &"poison", &"freeze", &"holy"]:
		var box_e: Node2D = Node2D.new()
		host.add_child(box_e)
		SlashVfx.spawn_impact(box_e, Vector2(40, 40), el_i == &"holy", Vector2.RIGHT, "sword", el_i)
		_assert(box_e.get_child_count() >= 2, "spawn_impact elemen %s membuat sprite + kanvas piksel" % String(el_i))

	root.remove_child(host)
	host.free()


func _test_charge_aura_and_spin_variants() -> void:
	var aura: SlashVfx.ChargeAuraNode = SlashVfx.create_charge_aura()
	root.add_child(aura)
	for pair: Array in [
		["battle_axe", &"axe"],
		["iron_spear", &"spear"],
		["crystal_sword", &"crystal"],
		["iron_sword", &"sword"],
	]:
		aura.set_weapon_style(str(pair[0]))
		aura.hold_ratio = 0.95
		_assert(aura.weapon_style == (pair[1] as StringName) and aura.visible, "ChargeAuraNode style %s aktif" % str(pair[0]))
	aura.hold_ratio = 0.0
	_assert(not aura.visible, "ChargeAuraNode bersembunyi saat hold_ratio = 0")
	root.remove_child(aura)
	aura.free()

	var host: Node2D = Node2D.new()
	root.add_child(host)
	for sp: Array in [
		["sword", &"iron_sword"],
		["sword", &"crystal_sword"],
		["spear", &"iron_spear"],
		["axe", &"battle_axe"],
	]:
		var before: int = host.get_child_count()
		SlashVfx.spawn_charge_spin(host, Vector2(100, 100), null, str(sp[0]), sp[1] as StringName)
		_assert(host.get_child_count() >= before + 3, "spawn_charge_spin %s membuat spiral + aksen senjata" % String(sp[1]))
	root.remove_child(host)
	host.free()


func _test_enemy_status_vfx_lifecycle() -> void:
	var enemy_scene: PackedScene = ResourceLoader.load("res://systems/enemies/enemy_base.tscn") as PackedScene
	var boar_data: EnemyData = ResourceLoader.load("res://data/enemies/boar.tres") as EnemyData
	_assert(enemy_scene != null and boar_data != null, "enemy_base.tscn & boar.tres dapat dimuat")
	if enemy_scene == null or boar_data == null:
		return

	var host: Node2D = Node2D.new()
	root.add_child(host)
	var en: EnemyBase = enemy_scene.instantiate() as EnemyBase
	en.data = boar_data
	host.add_child(en)

	_assert(en._status_vfx == null, "EnemyBase sehat tidak mengalokasikan EnemyStatusVfx sebelum terkena status")

	# Terkena 2 status sekaligus: burn + poison
	_assert(en.apply_status(&"burn", 2.0), "apply_status burn berhasil")
	_assert(en.apply_status(&"poison", 3.0), "apply_status poison berhasil")
	_assert(en._status_vfx != null and en._status_vfx.visible and en._status_vfx.is_processing(), "EnemyStatusVfx aktif & terlihat saat terkena status")
	_assert(en._status_vfx.active_ids.size() == 2 and en._status_vfx.active_ids.has(&"burn") and en._status_vfx.active_ids.has(&"poison"), "EnemyStatusVfx menampilkan 2 lencana (burn & poison)")

	# Tambah freeze -> 3 lencana
	_assert(en.apply_status(&"freeze", 1.0), "apply_status freeze berhasil")
	_assert(en._status_vfx.active_ids.size() == 3, "EnemyStatusVfx menampilkan 3 lencana bersamaan")

	# Habiskan durasi semua status -> otomatis mati & bebas proses
	en.tick_statuses(1.5)
	_assert(not en._status_vfx.active_ids.has(&"freeze"), "freeze kedaluwarsa hilang dari EnemyStatusVfx")
	en.tick_statuses(2.5)
	_assert(en._status_vfx.active_ids.is_empty() and not en._status_vfx.visible and not en._status_vfx.is_processing(), "EnemyStatusVfx nonaktif bersih saat semua status selesai")

	# Terkena status lagi lalu mati -> wajib bersih seketika
	en.apply_status(&"burn", 4.0)
	_assert(en._status_vfx.visible, "EnemyStatusVfx menyala kembali saat burn baru")
	en.apply_direct_damage(9999, true, Vector2.RIGHT * 120.0, "axe", &"")
	_assert(en.hp == 0 and not en._status_vfx.visible and not en._status_vfx.is_processing(), "EnemyStatusVfx bersih saat musuh mati")

	root.remove_child(host)
	host.free()


func _test_projectile_elemental_impact() -> void:
	var proj_scene: PackedScene = ResourceLoader.load("res://systems/combat/projectile.tscn") as PackedScene
	_assert(proj_scene != null, "projectile.tscn dapat dimuat")
	if proj_scene == null:
		return
	var host: Node2D = Node2D.new()
	root.add_child(host)
	for pk: StringName in [&"ice_shard", &"wind_blade", &"rock", &"arrow"]:
		var p: Projectile = proj_scene.instantiate() as Projectile
		p.kind = pk
		p.direction = Vector2.RIGHT
		host.add_child(p)
		var before: int = host.get_child_count()
		p._trigger_impact_vfx()
		_assert(host.get_child_count() >= before + 2, "Projectile %s memicu impact VFX berkarakter" % String(pk))
	root.remove_child(host)
	host.free()
