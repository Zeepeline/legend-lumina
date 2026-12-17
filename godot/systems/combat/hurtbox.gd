class_name Hurtbox
extends Area2D

signal hurt(hitbox: Hitbox)

var _invulnerable: bool = false
var _grace_timer: float = 0.0


func _ready() -> void:
	monitorable = false
	monitoring = not is_invulnerable()
	set_physics_process(_grace_timer > 0.0)
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	if _grace_timer <= 0.0:
		set_physics_process(false)
		return
	_grace_timer = maxf(0.0, _grace_timer - delta)
	if _grace_timer <= 0.0:
		set_physics_process(false)
		if not _invulnerable:
			set_deferred("monitoring", true)


func is_invulnerable() -> bool:
	return _invulnerable or _grace_timer > 0.0


func can_receive_hit() -> bool:
	return not is_invulnerable()


## Memberikan jendela kebal singkat (grace i-frame) yang meluruh otomatis tanpa perlu dikelola pemanggil.
func grant_grace(duration_s: float) -> void:
	if duration_s <= 0.0:
		return
	_grace_timer = maxf(_grace_timer, duration_s)
	set_physics_process(true)
	set_deferred("monitoring", false)


func set_invulnerable(invuln: bool) -> void:
	_invulnerable = invuln
	if not invuln:
		if _grace_timer > 0.0:
			set_physics_process(true)
			set_deferred("monitoring", false)
		else:
			set_physics_process(false)
			set_deferred("monitoring", true)
	else:
		set_deferred("monitoring", false)


func _on_area_entered(area: Area2D) -> void:
	if is_invulnerable():
		return
	if area is Hitbox:
		var hb: Hitbox = area as Hitbox
		var owner_node: Node = get_parent()
		if hb.can_hit(owner_node):
			hb.register_hit(owner_node)
			hurt.emit(hb)
