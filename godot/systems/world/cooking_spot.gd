class_name CookingSpot
extends Interactable
## Titik memasak hangat di perapian Rumah Arka (`home`) dan api unggun (`CampfireRig`).
## Membuka CookingMenu saat berinteraksi, plus kepulan uap hangat halus ketika pemain mendekat.

@export var station_title_key: String = "ui_cook_campfire_title"
@export var interact_radius: float = 24.0


func _ready() -> void:
	super._ready()
	prompt_key = "prompt_cook"
	collision_layer = 64
	collision_mask = 0
	var cs: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs == null:
		cs = CollisionShape2D.new()
		cs.name = "CollisionShape2D"
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = interact_radius
		cs.shape = sh
		add_child(cs)
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


func _on_interacted(_by: Node) -> void:
	if EventsBus.ref != null:
		EventsBus.ref.cooking_requested.emit(station_title_key)
