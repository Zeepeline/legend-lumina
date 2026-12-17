class_name PlayerLockedState
extends State


func enter(msg: Dictionary) -> void:
	var p: Player = actor as Player
	p.velocity = Vector2.ZERO
	p.deactivate_melee_hitbox()
	if not bool(msg.get("keep_anim", false)):
		p.play_directional_anim("idle", false)
