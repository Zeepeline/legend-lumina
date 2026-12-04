class_name LuminaCrystalRig
extends Node2D
## Altar Kristal Lumina suci dengan kristal melayang lembut, kilau diagonal shimmer_glow,
## dan partikel cahaya piksel mengorbit pelan (otomatis hemat CPU di mode Kualitas Hemat).

const PEDESTAL_TEX: Texture2D = preload("res://assets/art/interior/int_lumina_pedestal.png")
const CRYSTAL_TEX: Texture2D = preload("res://assets/art/interior/int_lumina_crystal.png")
const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")

@export var show_pedestal: bool = true
@export var interactive_altar: bool = false

var _time: float = 0.0
var _crystal_spr: Sprite2D = null
var _crystal_mat: ShaderMaterial = null
var _base_crystal_y: float = -22.0
var _motes: Array[Dictionary] = []
var _high_quality: bool = true
var _resonant: bool = false


func configure(with_pedestal: bool = true, with_altar_interact: bool = false) -> void:
	show_pedestal = with_pedestal
	interactive_altar = with_altar_interact


func is_resonant() -> bool:
	return GameStateStore.ref != null and GameStateStore.ref.story_stage >= 15


func _ready() -> void:
	if name.is_empty():
		name = "LuminaCrystalRig"
	if show_pedestal:
		var ped: Sprite2D = Sprite2D.new()
		ped.name = "Pedestal"
		ped.texture = PEDESTAL_TEX
		ped.position = Vector2(0.0, -4.0)
		add_child(ped)
		_base_crystal_y = -24.0
	else:
		_base_crystal_y = -12.0

	_crystal_spr = Sprite2D.new()
	_crystal_spr.name = "Crystal"
	_crystal_spr.texture = CRYSTAL_TEX
	_crystal_spr.position = Vector2(0.0, _base_crystal_y)
	_crystal_spr.z_index = 2
	_crystal_mat = ShaderMaterial.new()
	_crystal_mat.shader = SHIMMER_SHADER
	_crystal_mat.set_shader_parameter(&"shine_color", Color(0.84, 0.99, 1.0, 1.0))
	_crystal_mat.set_shader_parameter(&"shine_strength", 0.68)
	_crystal_mat.set_shader_parameter(&"cycle_seconds", 3.1)
	_crystal_mat.set_shader_parameter(&"band_width", 0.20)
	_crystal_mat.set_shader_parameter(&"pulse_strength", 0.14)
	_crystal_spr.material = _crystal_mat
	add_child(_crystal_spr)

	if interactive_altar:
		_setup_altar_interaction()

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7731
	_motes.clear()
	for i: int in 9:
		_motes.append({
			"ang": TAU * float(i) / 9.0,
			"rad": rng.randf_range(9.0, 17.0),
			"spd": rng.randf_range(0.65, 1.25) * (1.0 if (i % 2) == 0 else -1.0),
			"y_off": rng.randf_range(-6.0, 7.0),
			"ph": rng.randf_range(0.0, TAU),
			"gold": (i % 3) == 0,
		})

	if EventsBus.ref != null:
		if not EventsBus.ref.quest_updated.is_connected(_refresh_resonance):
			EventsBus.ref.quest_updated.connect(_refresh_resonance)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_refresh_resonance()
	_on_quality_changed(GameStateStore.ref == null or GameStateStore.ref.visual_quality_high)


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.quest_updated.is_connected(_refresh_resonance):
			EventsBus.ref.quest_updated.disconnect(_refresh_resonance)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _refresh_resonance() -> void:
	_resonant = is_resonant()
	if _crystal_mat != null:
		_crystal_mat.set_shader_parameter(&"shine_strength", 0.92 if _resonant else 0.68)
		_crystal_mat.set_shader_parameter(&"pulse_strength", 0.26 if _resonant else 0.14)
		_crystal_mat.set_shader_parameter(&"cycle_seconds", 2.1 if _resonant else 3.1)
	queue_redraw()


func _setup_altar_interaction() -> void:
	if get_node_or_null("AltarBody") == null:
		var body: StaticBody2D = StaticBody2D.new()
		body.name = "AltarBody"
		body.collision_layer = 1
		body.collision_mask = 0
		var bcs: CollisionShape2D = CollisionShape2D.new()
		var bsh: RectangleShape2D = RectangleShape2D.new()
		bsh.size = Vector2(20.0, 10.0)
		bcs.shape = bsh
		bcs.position = Vector2(0.0, -2.0)
		body.add_child(bcs)
		add_child(body)
	if get_node_or_null("AltarInteractable") == null:
		var ia: Interactable = Interactable.new()
		ia.name = "AltarInteractable"
		ia.collision_layer = 64
		ia.collision_mask = 0
		ia.prompt_key = "prompt_inspect_altar"
		var ics: CollisionShape2D = CollisionShape2D.new()
		var ish: CircleShape2D = CircleShape2D.new()
		ish.radius = 28.0
		ics.shape = ish
		ics.position = Vector2(0.0, -4.0)
		ia.add_child(ics)
		ia.interacted.connect(_on_altar_interacted)
		add_child(ia)


func _on_altar_interacted(_by: Node) -> void:
	if (DialogueBox.ref != null and DialogueBox.ref.is_open()) or (get_tree() != null and get_tree().paused):
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or EventsBus.ref == null:
		return
	var first_time: bool = not bool(gs.flags.get("temple_altar_inspected", false))
	if first_time:
		gs.set_flag(&"temple_altar_inspected", true)
		var levels_gained: int = gs.grant_rewards(10, 0)
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"heal", &"SFX", -4.0)
			if levels_gained > 0:
				AudioService.ref.play_sfx_id(&"level_up")
		if levels_gained > 0:
			EventsBus.ref.notification_requested.emit(tr("msg_level_up") % gs.level)
	var lines: PackedStringArray = PackedStringArray()
	if is_resonant():
		lines.append("Kristal utama Kuil Penjaga Cahaya berdenyut terang dengan pendaran emas-sian yang hangat.")
		lines.append("Begitu tanganmu mendekat, tanda Penjaga Cahaya ikut beresonansi pelan—seolah mengenali pewaris janjinya.")
	else:
		lines.append("Sebongkah Kristal Lumina murni melayang tenang di atas alas batu suci kuil.")
		lines.append("Aliran cahayanya terasa sejuk dan menenteramkan; menurut legenda, kristal ini hanya beresonansi penuh pada pewaris Ordo Penjaga Cahaya.")
	var dlg: DialogueData = DialogueData.new()
	dlg.id = &"temple_altar_inspect"
	dlg.speaker_key = "Altar Kristal Lumina"
	dlg.line_keys = lines
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	EventsBus.ref.dialogue_requested.emit(dlg)


const REDRAW_STEP: float = 0.066

var _redraw_accum: float = 0.0
var _on_screen: bool = true
var _vis_notifier: VisibleOnScreenNotifier2D = null


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	if _vis_notifier == null and is_inside_tree():
		_vis_notifier = VisibleOnScreenNotifier2D.new()
		_vis_notifier.name = "VisibilityNotifier"
		_vis_notifier.rect = Rect2(-48.0, -72.0, 96.0, 96.0)
		_vis_notifier.screen_entered.connect(func() -> void: _on_screen = true; set_process(_high_quality); queue_redraw())
		_vis_notifier.screen_exited.connect(func() -> void: _on_screen = false; set_process(false))
		add_child(_vis_notifier)
		_on_screen = _vis_notifier.is_on_screen()
	set_process(high and _on_screen)
	if _crystal_spr != null:
		_crystal_spr.material = _crystal_mat if high else null
		if not high:
			_crystal_spr.position.y = _base_crystal_y
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if _crystal_spr != null:
		_crystal_spr.position.y = _base_crystal_y + roundf(sin(_time * 1.9) * 1.6)
	queue_redraw()


func _draw() -> void:
	if not _high_quality:
		return
	var cy: float = roundf(_crystal_spr.position.y if _crystal_spr != null else _base_crystal_y)
	# Aura pendar piksel bertingkat tajam di sekitar kristal (0 draw_circle buram)
	var glow_boost: float = 1.55 if _resonant else 1.0
	var pulse: float = 0.5 + 0.5 * sin(_time * (3.4 if _resonant else 2.6))
	var glow_a: float = (0.12 + 0.05 * pulse) * glow_boost
	var center: Vector2 = Vector2(0.0, cy)
	if _resonant:
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, 18.0, 17.0, Color(1.0, 0.90, 0.50, minf(0.28, glow_a * 0.55)))
		ExplorationJuiceFx.draw_pixel_ellipse(self, center, 19.0, 18.0, Color(1.0, 0.94, 0.62, 0.28 + pulse * 0.22), 28)
	ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, 13.0, 12.0, Color(0.42, 0.90, 1.0, minf(0.32, glow_a)))
	ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, 7.0, 7.0, Color(0.78, 0.98, 1.0, minf(0.46, glow_a * 1.25)))
	# Butiran cahaya piksel mengorbit kristal
	for m: Dictionary in _motes:
		var ang: float = float(m["ang"]) + _time * float(m["spd"])
		var rad: float = float(m["rad"])
		var ph: float = float(m["ph"])
		var px: float = roundf(cos(ang) * rad)
		var py: float = roundf(cy + float(m["y_off"]) + sin(ang) * (rad * 0.32) + sin(_time * 2.2 + ph) * 2.0)
		var blink: float = 0.40 + 0.60 * (0.5 + 0.5 * sin(_time * 3.1 + ph))
		var col: Color = Color(1.0, 0.95, 0.72, blink * 0.92) if bool(m["gold"]) else Color(0.70, 0.97, 1.0, blink * 0.92)
		draw_rect(Rect2(px, py, 1.0, 1.0), col)
