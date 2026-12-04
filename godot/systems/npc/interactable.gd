class_name Interactable
extends Area2D

signal interacted(by: Node)

@export var prompt_key: String = "prompt_talk"
var dynamic_prompt: String = ""


func _ready() -> void:
	monitorable = true
	monitoring = false


func get_prompt_text() -> String:
	if not dynamic_prompt.is_empty():
		return dynamic_prompt
	return prompt_key


func interact(by: Node) -> void:
	interacted.emit(by)
