class_name SeatInteractable
extends Interactable
## Interaksi duduk cozy di bangku kota/desa:
## Selain pose duduk, duduk beristirahat perlahan memulihkan HP, MP, dan Stamina
## disertai kepulan partikel istirahat hangat yang lembut.

@export var seat_offset: Vector2 = Vector2(0.0, -7.0)
@export var exit_offset: Vector2 = Vector2(0.0, 12.0)
@export var seat_facing: Vector2 = Vector2.DOWN
@export var seat_cushion_y: float = 0.0
@export var stand_on_move: bool = true

var _occupant: Player = null
var _stand_delay: float = 0.0
var _rest_accum: float = 0.0
var _rest_motes: CPUParticles2D = null
var _notified_rest: bool = false
## Jumlah NPC yang sedang duduk di bangku ini (NpcActor kehidupan); selama > 0 pemain tidak bisa duduk.
var _npc_seated: int = 0


func _ready() -> void:
	super._ready()
	prompt_key = "prompt_sit"
	interacted.connect(_on_interacted)
	set_process(false)


func _is_interaction_blocked() -> bool:
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return true
	if get_tree() != null and get_tree().paused:
		return true
	return false


func _release_occupant_silently() -> void:
	_occupant = null
	_stop_rest_motes()
	prompt_key = "prompt_sit"
	set_process(false)


func _exit_tree() -> void:
	if _occupant != null and is_instance_valid(_occupant):
		if _occupant.is_inside_tree() and _occupant.state_machine != null and _occupant.state_machine.is_in(&"Locked"):
			_occupant.end_sitting(_occupant.global_position)
	_release_occupant_silently()


func _process(delta: float) -> void:
	if _occupant == null or not is_instance_valid(_occupant):
		_release_occupant_silently()
		return
	var seat_pos: Vector2 = global_position + seat_offset
	var moved_far: bool = _occupant.global_position.distance_to(seat_pos) > 28.0
	var left_locked: bool = _occupant.state_machine != null and not _occupant.state_machine.is_in(&"Locked")
	if moved_far or left_locked:
		_release_occupant_silently()
		return
	_stand_delay = maxf(0.0, _stand_delay - delta)
	_tick_cozy_recovery(delta)
	if _stand_delay <= 0.0 and not _is_interaction_blocked():
		var want_stand: bool = Input.is_action_just_pressed(&"interact")
		if not want_stand and stand_on_move:
			want_stand = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down").length() > 0.35
		if want_stand:
			_stand_up()


func _tick_cozy_recovery(delta: float) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	_rest_accum += delta
	if _rest_accum < 1.25:
		return
	_rest_accum -= 1.25
	var need_hp: bool = gs.hp < gs.total_max_hp()
	var need_mp: bool = gs.mp < gs.total_max_mp()
	var need_st: bool = gs.stamina < gs.max_stamina
	if need_hp:
		gs.heal_player(4)
	if need_mp:
		gs.restore_mp(2)
	if need_st:
		gs.stamina = minf(gs.max_stamina, gs.stamina + 28.0)
		if EventsBus.ref != null:
			EventsBus.ref.player_stats_changed.emit()
	if (need_hp or need_mp) and _occupant != null and DisplayServer.get_name() != "headless":
		DamageNumber.spawn(
			_occupant.get_parent(),
			_occupant.global_position + Vector2(0.0, -24.0),
			"+4 HP" if need_hp else "+2 MP",
			Color(0.62, 0.96, 0.72) if need_hp else Color(0.62, 0.84, 1.0)
		)


func _start_rest_motes() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if _rest_motes == null:
		_rest_motes = CPUParticles2D.new()
		_rest_motes.name = "RestMotes"
		_rest_motes.position = seat_offset + Vector2(0.0, -14.0)
		_rest_motes.z_index = 4
		_rest_motes.amount = 4
		_rest_motes.lifetime = 1.4
		_rest_motes.direction = Vector2(0.0, -1.0)
		_rest_motes.spread = 35.0
		_rest_motes.gravity = Vector2(0.0, -8.0)
		_rest_motes.initial_velocity_min = 6.0
		_rest_motes.initial_velocity_max = 12.0
		_rest_motes.scale_amount_min = 1.4
		_rest_motes.scale_amount_max = 2.2
		_rest_motes.color = Color(0.82, 0.98, 0.76, 0.78)
		add_child(_rest_motes)
	_rest_motes.emitting = true


func _stop_rest_motes() -> void:
	if _rest_motes != null and is_instance_valid(_rest_motes):
		_rest_motes.emitting = false


func _on_interacted(by: Node) -> void:
	if _is_interaction_blocked():
		return
	var player: Player = by as Player
	if player == null or _occupant != null or _npc_seated > 0:
		return
	_occupant = player
	_stand_delay = 0.28
	_rest_accum = 0.35
	_notified_rest = false
	prompt_key = "prompt_stand"
	player.begin_sitting(global_position + seat_offset, seat_facing, seat_cushion_y)
	_start_rest_motes()
	if EventsBus.ref != null:
		if not _notified_rest:
			_notified_rest = true
			var gs: GameStateStore = GameStateStore.ref
			if gs != null and (gs.hp < gs.total_max_hp() or gs.mp < gs.total_max_mp()):
				EventsBus.ref.notification_requested.emit("Beristirahat sejenak... tenaga perlahan pulih.")
		EventsBus.ref.interact_prompt_changed.emit(prompt_key, true)
	set_process(true)


func stand_up() -> void:
	_stand_up()


func _stand_up() -> void:
	if _occupant == null:
		return
	var player: Player = _occupant
	_occupant = null
	_stop_rest_motes()
	prompt_key = "prompt_sit"
	if is_instance_valid(player):
		player.end_sitting(global_position + exit_offset)
	if EventsBus.ref != null:
		EventsBus.ref.interact_prompt_changed.emit(prompt_key, true)
	set_process(false)


func is_player_seated() -> bool:
	return _occupant != null and is_instance_valid(_occupant)


func set_npc_seated(on: bool) -> void:
	_npc_seated = maxi(0, _npc_seated + (1 if on else -1))
	set_deferred(&"monitorable", _npc_seated == 0)


func npc_seated_count() -> int:
	return _npc_seated
