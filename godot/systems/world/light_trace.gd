class_name LightTrace
extends Area2D
## Jejak Cahaya (Corpse Run — Pilar 1 GAME_DESIGN.md):
## Muncul di titik Arka gugur untuk memulihkan emas yang tertinggal beserta dorongan MP & Stamina.

const CRYSTAL_TEX: Texture2D = preload("res://assets/art/interior/int_lumina_crystal.png")
const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")
const REDRAW_STEP: float = 1.0 / 15.0

static var _shared_trace_crystal_mat: ShaderMaterial = null

var _time: float = 0.0
var _redraw_accum: float = 0.0
var _collected: bool = false
var _crystal_spr: Sprite2D = null


static func _get_shared_crystal_material() -> ShaderMaterial:
	if _shared_trace_crystal_mat == null:
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = SHIMMER_SHADER
		mat.set_shader_parameter(&"shine_color", Color(1.0, 0.98, 0.78, 1.0))
		mat.set_shader_parameter(&"shine_strength", 0.80)
		mat.set_shader_parameter(&"cycle_seconds", 2.2)
		mat.set_shader_parameter(&"band_width", 0.24)
		mat.set_shader_parameter(&"pulse_strength", 0.20)
		_shared_trace_crystal_mat = mat
	return _shared_trace_crystal_mat


func _ready() -> void:
	name = "LightTrace"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	material = NightLightFx.unshaded_material()
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false

	var cs: CollisionShape2D = CollisionShape2D.new()
	var cshape: CircleShape2D = CircleShape2D.new()
	cshape.radius = 18.0
	cs.shape = cshape
	add_child(cs)

	_crystal_spr = Sprite2D.new()
	_crystal_spr.name = "TraceCrystal"
	_crystal_spr.texture = CRYSTAL_TEX
	_crystal_spr.position = Vector2(0.0, -14.0)
	_crystal_spr.modulate = Color(1.0, 0.90, 0.42, 0.96)
	_crystal_spr.material = _get_shared_crystal_material()
	add_child(_crystal_spr)

	var inter: Interactable = Interactable.new()
	inter.name = "TraceInteractable"
	inter.prompt_key = "prompt_recover_trace"
	inter.collision_layer = 64
	inter.collision_mask = 0
	var ics: CollisionShape2D = CollisionShape2D.new()
	var icir: CircleShape2D = CircleShape2D.new()
	icir.radius = 22.0
	ics.shape = icir
	inter.add_child(ics)
	inter.interacted.connect(func(_by: Node) -> void: collect_trace())
	add_child(inter)

	body_entered.connect(_on_body_entered)
	if DisplayServer.get_name() == "headless":
		set_process(false)


func _process(delta: float) -> void:
	if _collected:
		set_process(false)
		return
	if not is_finite(delta) or delta <= 0.0:
		return
	_time = fmod(_time + delta, 3600.0)
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if _crystal_spr != null:
		_crystal_spr.position.y = -14.0 + roundf(sin(_time * 2.8) * 2.0)
	queue_redraw()


func _draw() -> void:
	if _collected:
		return
	# 100% piksel tajam (tanpa draw_circle/draw_arc anti-aliased):
	# 1) Lantai kilau elips bertingkat + cincin rune piksel 1-px ganda
	var pulse: float = 0.5 + 0.5 * sin(_time * 3.4)
	ExplorationJuiceFx.draw_pixel_filled_ellipse(self, Vector2(0.0, -1.0), 12.0 + pulse * 1.5, 5.5 + pulse * 0.5, Color(1.0, 0.84, 0.30, 0.18 + pulse * 0.08))
	ExplorationJuiceFx.draw_pixel_filled_ellipse(self, Vector2(0.0, -1.0), 7.0, 3.2, Color(1.0, 0.94, 0.58, 0.24 + pulse * 0.10))
	ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2(0.0, -1.0), 11.5 + pulse * 1.5, 5.2 + pulse * 0.6, Color(1.0, 0.94, 0.56, 0.78), 26)
	ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2(0.0, -1.0), 7.5, 3.4, Color(1.0, 0.98, 0.82, 0.55), 20)
	# 4 tanda rune kardinal berputar pelan di cincin luar
	for k: int in 4:
		var ka: float = _time * 0.75 + TAU * float(k) / 4.0
		var kx: float = roundf(cos(ka) * (11.5 + pulse * 1.5))
		var ky: float = roundf(-1.0 + sin(ka) * (5.2 + pulse * 0.6))
		draw_rect(Rect2(kx, ky, 1.0, 1.0), Color(1.0, 1.0, 0.90, 0.95))
	# 2) Bintang kilau 4-ujung & 6 butiran cahaya emas mengorbit di sekitar kristal
	var cry_y: float = -14.0 + roundf(sin(_time * 2.8) * 2.0)
	var arm: int = 3 if pulse > 0.5 else 2
	ExplorationJuiceFx.draw_pixel_star(self, Vector2(0.0, cry_y - 7.0), arm, Color(1.0, 0.94, 0.54, 0.85))
	for i: int in 6:
		var ang: float = _time * 1.9 + TAU * float(i) / 6.0
		var px: float = roundf(cos(ang) * 10.0)
		var py: float = roundf(-12.0 + sin(ang * 1.5) * 5.0)
		var sz: float = 2.0 if (i % 2 == 0) else 1.0
		draw_rect(Rect2(px, py, sz, sz), Color(1.0, 0.96, 0.68, 0.92))


func _on_body_entered(body: Node2D) -> void:
	if body != null and body.is_in_group(&"player"):
		collect_trace()


func collect_trace() -> int:
	if _collected:
		return 0
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.lost_gold_amount <= 0:
		_collected = true
		queue_free()
		return 0
	_collected = true
	set_process(false)
	var recovered: int = gs.recover_lost_gold()
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"heal")
		AudioService.ref.play_sfx_id(&"coin")
	if get_parent() != null:
		ExplorationJuiceFx.spawn_chest_reveal(get_parent(), global_position + Vector2(0.0, -8.0), &"coin", recovered)
		SlashVfx.spawn_skill_vfx(get_parent(), position, &"holy", 32.0, Color(1.0, 0.92, 0.45))
		if DisplayServer.get_name() != "headless":
			DamageNumber.spawn(get_parent(), position + Vector2(0.0, -32.0), "+%d G" % recovered, Color(1.0, 0.92, 0.38))
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_light_trace_recovered") % recovered)
	queue_free()
	return recovered
