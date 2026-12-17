extends Node2D

@export_range(-48.0,48.0,0.5) var frames_per_second := 12.5
var phase := 0.0

func _process(delta: float) -> void:
 phase = fposmod(phase + delta * frames_per_second,24.0)
 $Wheel.frame = int(phase)
