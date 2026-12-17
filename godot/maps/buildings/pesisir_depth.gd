extends Node2D
## Pengatur kedalaman atap rumah panggung pesisir: menaikkan z_index di atas rig pemain saat berjalan di belakang atap.

@export var player_group: StringName = &"player"
var actor: Node2D = null


func _ready() -> void:
	add_to_group(&"rain_shelter_zone")


func get_rain_shelter_rects(player_level: int = 0) -> Array[Rect2]:
	if player_level != 0:
		return []
	# Hanya beranda depan di bawah atap rumbia/bambu (bukan area belakang atap y < 100).
	return [Rect2(36.0, 174.0, 248.0, 68.0)]


func _process(_delta: float) -> void:
	if not is_instance_valid(actor):
		actor = get_tree().get_first_node_in_group(player_group) as Node2D
	if actor != null:
		z_index = 7 if to_local(actor.global_position).y < 100.0 else 0
