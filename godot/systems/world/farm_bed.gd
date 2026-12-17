class_name FarmBed
extends Interactable
## Satu petak guludan: cabut rumput -> cangkul -> tanam -> siram -> tunggu -> panen.

const TEX_SOIL: Texture2D = preload("res://assets/art/props/farm/farm_soil_ridge.png")
const TEX_CROPS: Texture2D = preload("res://assets/art/props/farm/farm_crops.png")
const TEX_WEEDS: Texture2D = preload("res://assets/art/props/farm/farm_weeds.png")
const TILE: float = 16.0
const SOIL_Z: int = -4
const CROP_Z: int = -1
## [kotak farm_weeds, posisi dari pojok kiri atas petak]
const WEED_SPOTS: Array = [
	[0, Vector2(4, 0)], [2, Vector2(20, 6)], [1, Vector2(30, 14)], [0, Vector2(12, 18)], [2, Vector2(2, 12)],
]

var bed_idx: int = 0
var _soil: Sprite2D = null
var _plants: Node2D = null
var _working: bool = false
var _last_visual_state: int = -1
var _last_visual_growth: int = -1
var _last_visual_bed_idx: int = -1


func _ready() -> void:
	super._ready()
	collision_layer = 64
	collision_mask = 0
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = HomeFarmDatabase.BED_SIZE + Vector2(8.0, 8.0)
	var cs: CollisionShape2D = CollisionShape2D.new()
	cs.shape = shape
	add_child(cs)
	var corner: Vector2 = -HomeFarmDatabase.BED_SIZE * 0.5
	_soil = Sprite2D.new()
	_soil.name = "Soil"
	_soil.centered = false
	_soil.position = corner
	_soil.z_index = SOIL_Z
	_soil.texture = TEX_SOIL
	_soil.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_soil.hframes = 4
	_soil.vframes = 2
	add_child(_soil)
	_plants = Node2D.new()
	_plants.name = "Plants"
	_plants.position = corner
	_plants.z_index = CROP_Z
	add_child(_plants)
	refresh()


func _exit_tree() -> void:
	_working = false


func get_prompt_text() -> String:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return ""
	var action: StringName = HomeFarmDatabase.next_action(gs, bed_idx)
	var text: String = tr("farm_act_%s" % action)
	return text % crop_name() if text.contains("%s") else text


func crop_name() -> String:
	return ItemDatabase.display_name(HomeFarmDatabase.BED_CROPS[bed_idx])


func interact(by: Node) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _working or not HomeFarmDatabase.is_open(gs):
		return
	var action: StringName = HomeFarmDatabase.next_action(gs, bed_idx)
	if action == &"look":
		var days_text: String = tr("farm_grow_days") % [crop_name(), HomeFarmDatabase.days_left(gs, bed_idx)]
		if not _show_lore(HomeFarm.look_lines(gs, bed_idx, days_text), &"farm_bed_look"):
			_notify(days_text)
		return
	_working = true
	var finished: bool = true
	if by is Player:
		finished = await FarmWork.perform(by as Player, action, global_position, _crop_frame(3))
	_working = false
	# Batal bila pemain dipukul di tengah kerja atau peta sudah dilepas.
	if not finished or not is_inside_tree():
		return
	HomeFarmDatabase.apply_next(gs, bed_idx)
	refresh()
	if action == &"harvest":
		_notify(tr("farm_harvested") % [HomeFarmDatabase.CROPS_PER_BED, crop_name()])
	elif action == &"water":
		var grow_txt: String = HomeFarmDatabase.growth_note(gs, bed_idx)
		if not grow_txt.is_empty():
			_notify(grow_txt)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"pickup")
	super.interact(by)
	# Catatan kebun hanya tampilan; mekanik tanam/panen & flag save tidak berubah.
	if action != &"water" and _show_lore(HomeFarm.action_lines(bed_idx, action), StringName("farm_bed_%s" % action)):
		HomeFarm.mark_action_shown(bed_idx, action)
	if EventsBus.ref != null:
		EventsBus.ref.farm_bed_changed.emit(bed_idx, action)


func refresh() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or _soil == null or _plants == null:
		return
	set_deferred(&"monitorable", HomeFarmDatabase.is_open(gs))
	var state: HomeFarmDatabase.BedState = HomeFarmDatabase.state_of(gs, bed_idx)
	var growth: int = HomeFarmDatabase.growth_of(gs, bed_idx)
	var is_wet: bool = state == HomeFarmDatabase.BedState.GROWING and growth < 3
	_soil.visible = state >= HomeFarmDatabase.BedState.TILLED
	_soil.frame = bed_idx + (4 if is_wet else 0)
	var state_i: int = int(state)
	if state_i == _last_visual_state and growth == _last_visual_growth and bed_idx == _last_visual_bed_idx:
		return
	_last_visual_state = state_i
	_last_visual_growth = growth
	_last_visual_bed_idx = bed_idx
	var old_plants: Array[Node] = []
	for old: Node in _plants.get_children():
		old_plants.append(old)
	for old: Node in old_plants:
		_plants.remove_child(old)
		old.queue_free()
	if state == HomeFarmDatabase.BedState.WILD:
		for spot: Array in WEED_SPOTS:
			_add_plant(TEX_WEEDS, 3, 1, int(spot[0]), spot[1] as Vector2)
	elif state >= HomeFarmDatabase.BedState.SEEDED:
		for i: int in HomeFarmDatabase.CROPS_PER_BED:
			_add_plant(TEX_CROPS, 4, 2, _crop_frame(growth), Vector2(i % 3, floori(i / 3.0)) * TILE + Vector2(0.0, -1.0))


func _crop_frame(growth: int) -> int:
	return growth + (4 if HomeFarmDatabase.BED_CROPS[bed_idx] == &"cabbage" else 0)


func _add_plant(tex: Texture2D, cols: int, rows: int, frame_idx: int, pos: Vector2) -> void:
	var spr: Sprite2D = Sprite2D.new()
	spr.centered = false
	spr.texture = tex
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.hframes = cols
	spr.vframes = rows
	spr.frame = frame_idx
	spr.position = pos
	_plants.add_child(spr)


## Buka kotak dialog berisi catatan kebun. Mengembalikan false bila tidak bisa ditampilkan
## (tidak ada DialogueBox, dialog lain sedang terbuka, cutscene berjalan, atau mode uji cepat).
func _show_lore(lines: PackedStringArray, dlg_id: StringName) -> bool:
	if lines.is_empty() or EventsBus.ref == null:
		return false
	if DialogueBox.ref == null or DialogueBox.ref.is_open():
		return false
	var sm: StoryManager = StoryManager.ref
	if sm != null and (sm._busy or sm.headless_fast_mode):
		return false
	var dlg: DialogueData = DialogueData.new()
	dlg.id = dlg_id
	dlg.speaker_key = HomeFarm.LORE_SPEAKER
	dlg.line_keys = lines
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = "Petak %d - %s" % [bed_idx + 1, crop_name()]
	EventsBus.ref.dialogue_requested.emit(dlg)
	return true


func _notify(text: String) -> void:
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(text)
