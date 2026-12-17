class_name EnemyDeadState
extends State

var _done: bool = false


func enter(_msg: Dictionary) -> void:
	if _done:
		return
	_done = true
	var e: EnemyBase = actor as EnemyBase
	CombatDirector.release_all(e)
	e.strike = {}
	if e.pack_brain != null: # tumbang oleh racun/api, bukan pukulan langsung
		e.pack_brain.remove(e, true)
	e.velocity = Vector2.ZERO
	e.set_attack_hitbox(false)
	e.hurtbox.set_invulnerable(true)
	e.body_shape.set_deferred("disabled", true)
	e.set_telegraph_glow(false)
	e.clear_active_telegraph()
	e.set_punishable(false)
	e._sync_combat_fx()
	e.notify_boss_hp(false)

	if e.data != null:
		var gold_gain: int = e.rng.randi_range(e.data.gold_min, e.data.gold_max)
		var exp_gain: int = e.data.exp_reward
		var gs: GameStateStore = GameStateStore.ref
		var levels_gained: int = 0
		if gs != null:
			gs.record_enemy_kill(e.data.id)
			levels_gained = gs.grant_rewards(exp_gain, gold_gain)
			# Set boss_flag SEBELUM enemy_defeated agar seluruh pendengar reaktivitas dunia langsung melihat bos sudah tumbang.
			if e.data.is_boss and not String(e.data.boss_flag).is_empty():
				gs.set_flag(e.data.boss_flag, true)
				if EventsBus.ref != null:
					EventsBus.ref.notification_requested.emit(tr("msg_boss_down") % tr(e.data.name_key))
		if EventsBus.ref != null:
			EventsBus.ref.enemy_defeated.emit(e.data.id, exp_gain, gold_gain)
		var dropped_id: StringName = &""
		var extra_slime_id: StringName = &""
		if gs != null and not String(e.data.drop_item_id).is_empty() and e.rng.randf() < e.data.drop_chance:
			dropped_id = e.data.drop_item_id
			gs.add_item(dropped_id, 1)
			if EventsBus.ref != null:
				EventsBus.ref.notification_requested.emit(tr("msg_drop_item") % ItemDatabase.display_name(dropped_id))
		if gs != null:
			extra_slime_id = ItemDatabase.roll_extra_slime_loot(e.data.id, e.rng)
			if extra_slime_id != &"":
				gs.add_item(extra_slime_id, 1)
				if EventsBus.ref != null:
					EventsBus.ref.notification_requested.emit(tr("msg_drop_item") % ItemDatabase.display_name(extra_slime_id))
		if e.get_parent() != null:
			DamageNumber.spawn_styled(e.get_parent(), e.global_position, "+%d EXP  +%d G" % [exp_gain, gold_gain], &"normal", Color(1.0, 0.9, 0.45))
			var primary_vis_id: StringName = dropped_id if dropped_id != &"" else extra_slime_id
			if gold_gain > 0 or primary_vis_id != &"":
				var pl: Node2D = e.find_player()
				var loot_target: Vector2 = pl.global_position if (pl != null and is_instance_valid(pl)) else (e.global_position + Vector2(22.0, 4.0))
				EnemyCombatFx.spawn_enemy_loot_drop(e.get_parent(), e.global_position + Vector2(0.0, -8.0), loot_target, gold_gain, primary_vis_id)
				if dropped_id != &"" and extra_slime_id != &"":
					EnemyCombatFx.spawn_enemy_loot_drop(e.get_parent(), e.global_position + Vector2(6.0, -10.0), loot_target, 0, extra_slime_id)
		if gs != null and levels_gained > 0:
			if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
				AudioService.ref.play_sfx_id(&"level_up")
			if EventsBus.ref != null:
				EventsBus.ref.notification_requested.emit(tr("msg_level_up") % gs.level)

	if e.begin_yield():
		return
	var tw: Tween = e.play_death_dissolve(0.38)
	if tw != null:
		tw.tween_callback(e.queue_free)
	else:
		e.queue_free()
