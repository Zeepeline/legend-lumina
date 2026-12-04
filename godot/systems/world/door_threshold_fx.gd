class_name DoorThresholdFx
extends Node2D
## Penanda halus untuk pintu bangunan yang bisa dimasuki (Portal "Door*" -> /interiors/):
## Menampilkan pendar cahaya hangat di ambang pintu (lebih terang saat senja/malam)
## serta panah emas kecil berdenyut lembut di atas pintu saat pemain mendekat (< 78 px).

const REDRAW_STEP: float = 0.066

var _time: float = 0.0
var _redraw_accum: float = 0.0
var _night_k: float = 0.0
var _high_quality: bool = true
var _player_near: bool = false
var _on_screen: bool = true
var _vis_notifier: VisibleOnScreenNotifier2D = null
var _player_cache: Node2D = null


func _ready() -> void:
	name = "DoorThresholdFx"
	z_index = 4
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisibilityNotifier"
	_vis_notifier.rect = Rect2(-48.0, -48.0, 96.0, 80.0)
	_vis_notifier.screen_entered.connect(func() -> void: _on_screen = true; set_process(_high_quality); queue_redraw())
	_vis_notifier.screen_exited.connect(func() -> void: _on_screen = false; set_process(false))
	add_child(_vis_notifier)
	_on_screen = _vis_notifier.is_on_screen()
	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	var h: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
	_night_k = NightLightFx.night_factor(h)
	_on_quality_changed(GameStateStore.ref == null or GameStateStore.ref.visual_quality_high)


func _exit_tree() -> void:
	_player_cache = null
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_time_changed(hour: float) -> void:
	_night_k = NightLightFx.night_factor(hour)
	queue_redraw()


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	set_process(high and _on_screen)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	var near_now: bool = false
	var p: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	if p == null:
		if _player_cache != null and is_instance_valid(_player_cache) and _player_cache.is_inside_tree():
			p = _player_cache
		elif is_inside_tree():
			_player_cache = get_tree().get_first_node_in_group(&"player") as Node2D
			p = _player_cache
	if p != null and is_instance_valid(p):
		near_now = p.global_position.distance_squared_to(global_position) <= 6084.0 # 78^2
	_player_near = near_now
	queue_redraw()


func _draw() -> void:
	# 1. Pendar cahaya hangat di ambang pintu (halus siang hari, hangat menyala saat senja/malam)
	var pulse: float = 0.86 + 0.14 * sin(_time * 2.4)
	var spill_a: float = lerpf(0.18, 0.46, _night_k) * pulse
	draw_rect(Rect2(-9.0, 2.0, 18.0, 6.0), Color(1.0, 0.84, 0.46, spill_a * 0.42))
	draw_rect(Rect2(-6.0, 3.0, 12.0, 4.0), Color(1.0, 0.92, 0.62, spill_a * 0.72))
	draw_rect(Rect2(-4.0, 4.0, 8.0, 2.0), Color(1.0, 0.98, 0.82, spill_a * 0.88))

	# 2. Indikator panah emas mungil melayang di atas ambang pintu saat pemain mendekat
	if _high_quality and _player_near:
		var bob: float = roundf(sin(_time * 4.5) * 1.4)
		var ay: float = -20.0 + bob
		var out_c: Color = Color(0.18, 0.10, 0.05, 0.92)
		var gld_c: Color = Color(1.0, 0.92, 0.50, 0.98)
		var hi_c: Color = Color(1.0, 0.99, 0.84, 0.98)
		# Panah ke atas (masuk pintu) 7x4 px ber-outline tajam
		draw_rect(Rect2(-4.0, ay + 1.0, 9.0, 3.0), out_c)
		draw_rect(Rect2(-3.0, ay, 7.0, 2.0), out_c)
		draw_rect(Rect2(-2.0, ay - 1.0, 5.0, 2.0), out_c)
		draw_rect(Rect2(-1.0, ay - 2.0, 3.0, 2.0), out_c)
		draw_rect(Rect2(0.0, ay - 1.0, 1.0, 1.0), hi_c)
		draw_rect(Rect2(-1.0, ay, 3.0, 1.0), hi_c)
		draw_rect(Rect2(-2.0, ay + 1.0, 5.0, 1.0), gld_c)
		draw_rect(Rect2(-3.0, ay + 2.0, 7.0, 1.0), gld_c)
