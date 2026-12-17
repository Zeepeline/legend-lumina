class_name WoodLogPile
extends Interactable
## Potongan kayu hasil tebangan yang menunggu dipungut. Jumlahnya tersimpan di flags["wood_piles"]
## (kunci = id pohon), jadi tidak hilang saat peta dilepas atau game disimpan.

const FLAG: String = "wood_piles"
const TEX_LOG: Texture2D = preload("res://assets/art/props/farm/wood_log.png")
const LOG_SPOTS: Array[Vector2] = [Vector2(-6.0, 1.0), Vector2(8.0, 4.0), Vector2(1.0, -4.0)]

var pile_id: String = ""
var _working: bool = false


static func store(gs: GameStateStore, id: String, qty: int) -> void:
	if gs == null or id.is_empty() or qty <= 0:
		return
	if not gs.flags.get(FLAG) is Dictionary:
		gs.flags[FLAG] = {}
	var all: Dictionary = gs.flags[FLAG] as Dictionary
	all[id] = int(all.get(id, 0)) + qty


static func stored(gs: GameStateStore, id: String) -> int:
	if gs == null or id.is_empty():
		return 0
	var all: Variant = gs.flags.get(FLAG, {})
	return int((all as Dictionary).get(id, 0)) if all is Dictionary else 0


func _ready() -> void:
	super._ready()
	collision_layer = 64
	collision_mask = 0
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 24.0
	var cs: CollisionShape2D = CollisionShape2D.new()
	cs.shape = circle
	add_child(cs)
	for i: int in clampi(stored(GameStateStore.ref, pile_id), 1, LOG_SPOTS.size()):
		var spr: Sprite2D = Sprite2D.new()
		spr.texture = TEX_LOG
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = LOG_SPOTS[i]
		add_child(spr)


func _exit_tree() -> void:
	_working = false


func get_prompt_text() -> String:
	return tr("act_pick_wood")


func interact(by: Node) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _working or gs == null:
		return
	_working = true
	var finished: bool = true
	if by is Player:
		finished = await FarmWork.perform(by as Player, &"wood", global_position, 0)
	_working = false
	if not finished or not is_inside_tree():
		return
	var qty: int = stored(gs, pile_id)
	if qty > 0:
		if gs.flags.get(FLAG) is Dictionary:
			var piles: Dictionary = gs.flags[FLAG] as Dictionary
			piles.erase(pile_id)
			if piles.is_empty():
				gs.flags.erase(FLAG)
		gs.add_item(&"wood", qty)
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"pickup")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_wood_picked") % [qty, ItemDatabase.display_name(&"wood")])
	super.interact(by)
	queue_free()
