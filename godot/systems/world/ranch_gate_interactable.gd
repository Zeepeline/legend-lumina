class_name RanchGateInteractable
extends Interactable
## Pintu pagar peternakan interaktif (`[E]`) yang menyinkronkan sprite buka/tutup, kolider gerbang,
## prompt sadar wilayah (Desa Lumina / Desa Ternak), dan efek debu jerami ringan.

signal gate_toggled(is_open: bool)

const DEFAULT_OPEN_PROMPT: String = "[E] Buka Pintu Pagar"
const DEFAULT_CLOSE_PROMPT: String = "[E] Tutup Pintu Pagar"
const PEN_OPEN_PROMPT: String = "[E] Buka Pintu Kandang"
const PEN_CLOSE_PROMPT: String = "[E] Tutup Pintu Kandang"
const DUST_DURATION: float = 0.28

@export var starts_open: bool = true
@export var open_prompt_text: String = DEFAULT_OPEN_PROMPT
@export var close_prompt_text: String = DEFAULT_CLOSE_PROMPT
@export var open_sprite_path: NodePath = NodePath()
@export var closed_sprite_path: NodePath = NodePath()
@export var closed_collider_path: NodePath = NodePath()
@export var sfx_id: StringName = &"door_open"
@export var push_clear_half_width: float = 36.0
@export var push_clear_half_depth: float = 14.0

var _is_open: bool = true
var _region_id: StringName = &""
var _bounce_tween: Tween = null
var _dust_t: float = 0.0
var _hint_shown: bool = false
var allow_headless_fx: bool = false


func _ready() -> void:
	super._ready()
	add_to_group(&"ranch_gate_interactable")
	_region_id = _resolve_region_id()
	set_process(false)
	set_gate_open(starts_open, false)


func _exit_tree() -> void:
	_kill_bounce_and_reset_scales()
	_dust_t = 0.0
	set_process(false)


func _kill_bounce_and_reset_scales() -> void:
	if _bounce_tween != null and is_instance_valid(_bounce_tween):
		_bounce_tween.kill()
	_bounce_tween = null
	var open_sp: Sprite2D = _get_sprite(open_sprite_path)
	if open_sp != null:
		open_sp.scale = Vector2.ONE
	var closed_sp: Sprite2D = _get_sprite(closed_sprite_path)
	if closed_sp != null:
		closed_sp.scale = Vector2.ONE


func is_gate_open() -> bool:
	return _is_open


func _resolve_region_id() -> StringName:
	var cur: Node = get_parent()
	while cur != null:
		if cur.has_meta("region_id"):
			var rid: StringName = StringName(str(cur.get_meta("region_id", "")))
			if rid != &"":
				return rid
		cur = cur.get_parent()
	if is_inside_tree():
		var by_pos: StringName = WorldLayout.region_at(global_position)
		if by_pos != &"":
			return by_pos
	if GameStateStore.ref != null:
		return WorldLayout.id_from_path(GameStateStore.ref.current_map)
	return &""


func _is_pen_gate() -> bool:
	return open_prompt_text == PEN_OPEN_PROMPT or close_prompt_text == PEN_CLOSE_PROMPT or String(name).to_lower().contains("pen")


func _resolved_prompt(open_state: bool) -> String:
	var is_custom: bool = (
		open_prompt_text != DEFAULT_OPEN_PROMPT
		and open_prompt_text != PEN_OPEN_PROMPT
	) or (
		close_prompt_text != DEFAULT_CLOSE_PROMPT
		and close_prompt_text != PEN_CLOSE_PROMPT
	)
	if is_custom:
		return close_prompt_text if open_state else open_prompt_text
	var pen: bool = _is_pen_gate()
	if _region_id == &"desa_ternak":
		if pen:
			return "[E] Tutup Pintu Kandang Ternak" if open_state else "[E] Buka Pintu Kandang Ternak"
		return "[E] Tutup Gerbang Kandang Timur" if open_state else "[E] Buka Gerbang Kandang Timur"
	if pen:
		return PEN_CLOSE_PROMPT if open_state else PEN_OPEN_PROMPT
	return "[E] Tutup Pintu Pagar Peternakan" if open_state else "[E] Buka Pintu Pagar Peternakan"


func interact(by: Node) -> void:
	if DialogueBox.ref != null and (DialogueBox.ref.visible or DialogueBox.ref.is_open()):
		return
	var next_open: bool = not _is_open
	set_gate_open(next_open, true)
	if not next_open:
		_push_actor_clear(by)
	_emit_first_atmosphere_hint(next_open)
	gate_toggled.emit(_is_open)
	super.interact(by)
	if is_instance_valid(by) and by.has_method(&"_refresh_interact_prompt"):
		by.call(&"_refresh_interact_prompt")


func set_gate_open(open_state: bool, play_fx: bool = false) -> void:
	_is_open = open_state
	dynamic_prompt = _resolved_prompt(_is_open)
	_kill_bounce_and_reset_scales()

	var open_sp: Sprite2D = _get_sprite(open_sprite_path)
	if open_sp != null:
		open_sp.visible = _is_open
	var closed_sp: Sprite2D = _get_sprite(closed_sprite_path)
	if closed_sp != null:
		closed_sp.visible = not _is_open

	var closed_col: CollisionShape2D = get_node_or_null(closed_collider_path) as CollisionShape2D
	if closed_col != null:
		closed_col.set_deferred(&"disabled", _is_open)

	if play_fx:
		_play_gate_fx(open_sp if _is_open else closed_sp)


func _emit_first_atmosphere_hint(now_open: bool) -> void:
	if _hint_shown or EventsBus.ref == null or DisplayServer.get_name() == "headless":
		return
	var gs: GameStateStore = GameStateStore.ref
	var hour: float = fposmod(gs.world_hour, 24.0) if gs != null else 9.0
	var is_night: bool = hour >= 18.0 or hour < 5.5
	var pen: bool = _is_pen_gate()
	var msg: String = ""
	if _region_id == &"desa_ternak":
		if pen and not now_open:
			msg = (
				"Palang kayu kandang terpasang rapi; ternak Juragan Mahesa aman dari angin malam."
				if is_night
				else "Palang pintu kandang tertutup rapat agar domba dan sapi tidak berkeliaran ke jalur kafilah."
			)
		elif not pen and now_open:
			msg = "Gerbang kayu Desa Ternak terbuka; aroma jerami segar dan lonceng kuda kafilah langsung terasa."
	elif pen and now_open:
		msg = "Palang pintu kandang terangkat; aroma jerami kering langsung terasa dari dalam kandang."
	if not msg.is_empty():
		_hint_shown = true
		EventsBus.ref.notification_requested.emit(msg)


func _get_sprite(path: NodePath) -> Sprite2D:
	if path.is_empty():
		return null
	return get_node_or_null(path) as Sprite2D


func _push_actor_clear(by: Node) -> void:
	if by == null or not is_instance_valid(by) or not (by is Node2D):
		return
	var actor: Node2D = by as Node2D
	var delta: Vector2 = actor.global_position - global_position
	if absf(delta.x) > push_clear_half_width or absf(delta.y) >= push_clear_half_depth:
		return
	var push_sign: float = 1.0 if delta.y >= 0.0 else -1.0
	actor.global_position.y = global_position.y + push_sign * push_clear_half_depth


func _play_gate_fx(active_sprite: Sprite2D) -> void:
	if AudioServer.get_driver_name() != "Dummy" and AudioService.ref != null and sfx_id != &"":
		AudioService.ref.play_sfx_id(sfx_id, &"SFX", -9.0)
	if DisplayServer.get_name() == "headless" and not allow_headless_fx:
		return
	var high_q: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if high_q:
		_dust_t = DUST_DURATION
		set_process(true)
		queue_redraw()
	if active_sprite == null:
		return
	_kill_bounce_and_reset_scales()
	if not is_inside_tree():
		return
	active_sprite.scale = Vector2(1.04, 0.94)
	_bounce_tween = create_tween()
	_bounce_tween.set_ignore_time_scale(true)
	_bounce_tween.tween_property(active_sprite, ^"scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if _dust_t <= 0.0:
		set_process(false)
		return
	var ts: float = Engine.time_scale
	var eff_dt: float = minf(delta / ts, 0.1) if (is_finite(ts) and ts > 0.001 and ts < 0.99) else delta
	_dust_t = maxf(0.0, _dust_t - eff_dt)
	queue_redraw()
	if _dust_t <= 0.0:
		set_process(false)


func _draw() -> void:
	if _dust_t <= 0.0:
		return
	var prog: float = 1.0 - (_dust_t / DUST_DURATION)
	var alpha: float = (1.0 - prog) * 0.65
	var dust_col: Color = Color(0.86, 0.78, 0.56, alpha)
	for i: int in 4:
		var side: float = -1.0 if (i % 2 == 0) else 1.0
		var spread: float = (6.0 + float(i) * 3.0) + prog * 10.0
		var dx: float = roundf(side * spread)
		var dy: float = roundf(2.0 - prog * (5.0 + float(i % 2) * 3.0))
		draw_rect(Rect2(dx, dy, 2.0, 1.0), dust_col)
