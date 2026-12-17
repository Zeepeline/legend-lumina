extends Node2D

@onready var area: Area2D = $RoofFadeArea
var fade: Tween = null


func _ready() -> void:
	add_to_group(&"rain_shelter_zone")
	area.body_entered.connect(_refresh)
	area.body_exited.connect(_refresh)


func get_rain_shelter_rects(player_level: int = 0) -> Array[Rect2]:
	if player_level != 0:
		return []
	# Hanya beranda depan di bawah tritisan atap (bukan RoofFadeArea di belakang gedung).
	return [Rect2(-84.0, -44.0, 168.0, 38.0)]


func _refresh(_body: Node2D) -> void:
	if fade != null:
		fade.kill()
	fade = create_tween()
	fade.tween_property($Roof, "modulate:a", 0.3 if area.has_overlapping_bodies() else 1.0, 0.18)
