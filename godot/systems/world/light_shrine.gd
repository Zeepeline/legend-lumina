class_name LightShrine
extends StaticBody2D
## Patung / Altar Kristal Cahaya di wilayah penjelajahan (Pilar 1 GAME_DESIGN.md):
## Memulihkan penuh HP/MP/Stamina, mengisi ulang Botol Cahaya, & menyimpan petualangan di slot aktif.

const AMBIENT_RANGE_SQ: float = 280.0 * 280.0
const REDRAW_STEP: float = 1.0 / 15.0

var shrine_id: StringName = &"shrine_default"
var _time: float = 0.0
var _check_cd: float = 0.0
var _redraw_accum: float = 0.0
var _near_player: bool = true
var _on_screen: bool = true
var _high_quality: bool = true
var _vis_notifier: VisibleOnScreenNotifier2D = null


func configure(id: StringName) -> void:
	shrine_id = id


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	collision_layer = 1
	collision_mask = 0

	var bcs: CollisionShape2D = CollisionShape2D.new()
	bcs.name = "CollisionShape2D"
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(14.0, 7.0)
	bcs.shape = rect
	bcs.position = Vector2(0.0, -3.0)
	add_child(bcs)

	var rig: LuminaCrystalRig = LuminaCrystalRig.new()
	rig.configure(true)
	rig.scale = Vector2(0.75, 0.75)
	add_child(rig)

	var inter: Interactable = Interactable.new()
	inter.name = "ShrineInteractable"
	inter.prompt_key = "prompt_pray_shrine"
	inter.collision_layer = 64
	inter.collision_mask = 0
	var ics: CollisionShape2D = CollisionShape2D.new()
	var icir: CircleShape2D = CircleShape2D.new()
	icir.radius = 25.0
	ics.shape = icir
	inter.add_child(ics)
	inter.interacted.connect(func(_by: Node) -> void: pray_at_shrine())
	add_child(inter)

	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisNotifier"
	_vis_notifier.rect = Rect2(-28.0, -42.0, 56.0, 56.0)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)

	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_sync_process_state()


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_screen_entered() -> void:
	_on_screen = true
	_sync_process_state()


func _on_screen_exited() -> void:
	_on_screen = false
	_sync_process_state()


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_sync_process_state()


func _sync_process_state() -> void:
	set_process(_high_quality and _on_screen)


func _process(delta: float) -> void:
	_check_cd -= delta
	if _check_cd <= 0.0:
		_check_cd = 0.35
		var tree: SceneTree = get_tree()
		var pl: Node2D = tree.get_first_node_in_group(&"player") as Node2D if tree != null else null
		_near_player = pl == null or not is_instance_valid(pl) or global_position.distance_squared_to(pl.global_position) <= AMBIENT_RANGE_SQ
	if not _near_player:
		return
	_time += delta
	_redraw_accum += delta
	if _redraw_accum >= REDRAW_STEP:
		_redraw_accum = 0.0
		queue_redraw()


func _draw() -> void:
	# Cincin rune lantai suci 1-px + 4 butiran cahaya naik lembut di sekeliling altar
	var pulse: float = 0.5 + 0.5 * sin(_time * 2.4)
	ExplorationJuiceFx.draw_pixel_filled_ellipse(self, Vector2(0.0, 1.0), 15.0, 6.5, Color(0.56, 0.90, 1.0, 0.12 + pulse * 0.06))
	ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2(0.0, 1.0), 16.0 + pulse * 1.0, 7.0 + pulse * 0.5, Color(0.72, 0.96, 1.0, 0.45 + pulse * 0.20), 28)
	ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2(0.0, 1.0), 10.5, 4.5, Color(1.0, 0.92, 0.56, 0.38 + pulse * 0.18), 20)
	for k: int in 4:
		var ang: float = TAU * float(k) / 4.0 + _time * 0.45
		var rx: float = roundf(cos(ang) * 16.0)
		var ry: float = roundf(1.0 + sin(ang) * 7.0)
		draw_rect(Rect2(rx, ry, 1.0, 1.0), Color(1.0, 0.96, 0.72, 0.85))
		var mp: float = fmod(_time * 0.36 + float(k) * 0.25, 1.0)
		var mx: float = roundf(cos(ang + 0.6) * 11.0)
		var my: float = roundf(-2.0 - mp * 26.0)
		var ma: float = sin(mp * PI) * 0.82
		var mc: Color = Color(1.0, 0.94, 0.58, ma) if (k % 2 == 0) else Color(0.72, 0.98, 1.0, ma)
		draw_rect(Rect2(mx, my, 1.5, 1.5), mc)


func pray_at_shrine() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.refill_flask()
	var saved_slot: int = 1
	if SaveService.ref != null:
		saved_slot = SaveService.ref.active_slot
		if not SaveService.ref.auto_save_suppressed:
			SaveService.ref.save_slot(saved_slot)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"heal")
	if get_parent() != null:
		ExplorationJuiceFx.spawn_shrine_blessing(get_parent(), global_position)
		SlashVfx.spawn_skill_vfx(get_parent(), position, &"holy", 38.0, Color(0.75, 0.98, 1.0))
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_shrine_blessed") % saved_slot)
