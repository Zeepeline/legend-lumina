class_name LuminaCrystalRig
extends Node2D
## Altar Kristal Lumina (paku segel) dengan kristal melayang lembut, kilau diagonal shimmer_glow,
## dan partikel cahaya piksel mengorbit pelan (otomatis hemat CPU di mode Kualitas Hemat).
## Reaktif terhadap kestabilan segel benua (`boss_golemk`, `boss_witch`, `boss_kryos`):
## saat segel masih tegang pendar memiliki kedip redup halus, lalu berangsur tenang dan stabil
## seiring ancaman di tiap wilayah mereda.

const PEDESTAL_TEX: Texture2D = preload("res://assets/art/interior/int_lumina_pedestal.png")
const CRYSTAL_TEX: Texture2D = preload("res://assets/art/interior/int_lumina_crystal.png")
const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")
const REDRAW_STEP: float = 0.066
const STABILITY_LERP_SPEED: float = 0.45

@export var show_pedestal: bool = true
@export var interactive_altar: bool = false

var _time: float = 0.0
var _crystal_spr: Sprite2D = null
var _crystal_mat: ShaderMaterial = null
var _base_crystal_y: float = -22.0
var _motes: Array[Dictionary] = []
var _high_quality: bool = true
var _resonant: bool = false
var _stability_k: float = 0.0
var _redraw_accum: float = 0.0
var _on_screen: bool = true
var _vis_notifier: VisibleOnScreenNotifier2D = null


func configure(with_pedestal: bool = true, with_altar_interact: bool = false) -> void:
	show_pedestal = with_pedestal
	interactive_altar = with_altar_interact


func is_resonant() -> bool:
	return GameStateStore.ref != null and GameStateStore.ref.story_stage >= 15


## Menghitung jumlah wilayah paku segel (Gua Batu, Rawa Senja, Puncak Beku) yang sudah mereda (0..3).
static func calmed_seal_count() -> int:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return 0
	var count: int = 0
	if bool(gs.get_flag(&"boss_golemk", false)):
		count += 1
	if bool(gs.get_flag(&"boss_witch", false)) or bool(gs.get_flag(&"boss_morgath", false)):
		count += 1
	if bool(gs.get_flag(&"boss_kryos", false)):
		count += 1
	return count


## Rasio kestabilan paku segel benua (0.0 = tegang penuh, 1.0 = ketiga wilayah telah tenang).
static func seal_stability() -> float:
	return float(calmed_seal_count()) / 3.0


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

	_stability_k = seal_stability()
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

	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisibilityNotifier"
	_vis_notifier.rect = Rect2(-48.0, -72.0, 96.0, 96.0)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	_on_screen = DisplayServer.get_name() == "headless" or _vis_notifier.is_on_screen()

	if EventsBus.ref != null:
		if not EventsBus.ref.quest_updated.is_connected(_refresh_resonance):
			EventsBus.ref.quest_updated.connect(_refresh_resonance)
		if not EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
			EventsBus.ref.enemy_defeated.connect(_on_enemy_defeated)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_refresh_resonance()
	_on_quality_changed(GameStateStore.ref == null or GameStateStore.ref.visual_quality_high)


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.quest_updated.is_connected(_refresh_resonance):
			EventsBus.ref.quest_updated.disconnect(_refresh_resonance)
		if EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
			EventsBus.ref.enemy_defeated.disconnect(_on_enemy_defeated)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_enemy_defeated(_enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	_refresh_resonance()


func _refresh_resonance() -> void:
	_resonant = is_resonant()
	var stab: float = seal_stability()
	if not is_processing():
		_stability_k = stab
	if _crystal_mat != null:
		var shine_col: Color = Color(0.76, 0.91, 1.0, 1.0).lerp(Color(0.88, 0.99, 1.0, 1.0), stab)
		var shine_str: float = lerpf(0.84, 0.96, stab) if _resonant else lerpf(0.58, 0.76, stab)
		var pulse_str: float = lerpf(0.28, 0.18, stab) if _resonant else lerpf(0.20, 0.10, stab)
		var cyc_sec: float = lerpf(2.0, 2.6, stab) if _resonant else lerpf(2.7, 3.8, stab)
		_crystal_mat.set_shader_parameter(&"shine_color", shine_col)
		_crystal_mat.set_shader_parameter(&"shine_strength", shine_str)
		_crystal_mat.set_shader_parameter(&"pulse_strength", pulse_str)
		_crystal_mat.set_shader_parameter(&"cycle_seconds", cyc_sec)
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
	var calmed: int = calmed_seal_count()
	var lines: PackedStringArray = PackedStringArray()
	if is_resonant():
		lines.append("Kristal utama Kuil Penjaga Cahaya berdenyut hangat dengan pendar sian keemasan setelah lencana kuningan cocok pada lekukan altar batu.")
		if calmed >= 3:
			lines.append("Paku segel di gua, rawa, dan puncak beku sudah lebih tenang; pendar kristal utama ini pun mengalir stabil tanpa getar.")
		else:
			lines.append("Sebagai poros pengawas paku-paku segel di penjuru benua, getar tipis pada kristal ini masih memantulkan tekanan dari bawah akar.")
	else:
		lines.append("Sebongkah Kristal Lumina purba melayang di atas alas batu berukir lekukan kecil, sejajar dengan jaringan paku segel di bawah tanah.")
		if calmed == 0:
			lines.append("Pendar birunya sesekali meredup pelan dengan getar tipis, tanda tekanan dari bawah akar masih terasa di penjuru benua.")
		elif calmed < 3:
			lines.append("Pendar birunya mulai lebih tenang dibanding sebelumnya, meski getar tipis di intinya menandakan sebagian wilayah masih bergejolak.")
		else:
			lines.append("Pendar birunya mengalir jernih dan stabil, seolah tekanan pada paku-paku segel di wilayah sekitar sudah jauh mereda.")
	var dlg: DialogueData = DialogueData.new()
	dlg.id = &"temple_altar_inspect"
	dlg.speaker_key = "Altar Kristal Lumina"
	dlg.line_keys = lines
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	EventsBus.ref.dialogue_requested.emit(dlg)


func _on_screen_entered() -> void:
	_on_screen = true
	set_process(_high_quality)
	if _high_quality:
		queue_redraw()


func _on_screen_exited() -> void:
	if DisplayServer.get_name() == "headless":
		_on_screen = true
		return
	_on_screen = false
	set_process(false)


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	var on_scr: bool = DisplayServer.get_name() == "headless" or _on_screen
	set_process(high and on_scr)
	if _crystal_spr != null:
		_crystal_spr.material = _crystal_mat if high else null
		if not high:
			_crystal_spr.position.y = _base_crystal_y
			_crystal_spr.modulate = Color.WHITE
	queue_redraw()


func _process(delta: float) -> void:
	_time = fmod(_time + delta, 3600.0)
	var target_stab: float = seal_stability()
	_stability_k = move_toward(_stability_k, target_stab, delta * STABILITY_LERP_SPEED)
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	var tension: float = 1.0 - _stability_k
	if _crystal_spr != null:
		var hover_spd: float = lerpf(2.15, 1.55, _stability_k)
		var hover_amp: float = lerpf(1.65, 1.35, _stability_k)
		var micro_tremor: float = sin(_time * 6.3) * 0.35 * tension
		_crystal_spr.position.y = _base_crystal_y + roundf(sin(_time * hover_spd) * hover_amp + micro_tremor)
		var dip: float = _seal_dim_dip(tension)
		_crystal_spr.modulate = Color(1.0 - dip * 0.22, 1.0 - dip * 0.14, 1.0 - dip * 0.06, 1.0)
	queue_redraw()


func _seal_dim_dip(tension: float) -> float:
	if tension <= 0.005:
		return 0.0
	var wobble: float = sin(_time * 4.7) * sin(_time * 1.9 + 0.8)
	return maxf(0.0, wobble) * 0.24 * tension


func _draw() -> void:
	if not _high_quality:
		return
	var cy: float = roundf(_crystal_spr.position.y if _crystal_spr != null else _base_crystal_y)
	var tension: float = 1.0 - _stability_k
	var dim_factor: float = 1.0 - _seal_dim_dip(tension)
	# Aura pendar piksel bertingkat tajam di sekitar kristal (0 draw_circle buram)
	var glow_boost: float = 1.55 if _resonant else 1.0
	var pulse_spd: float = lerpf(3.2, 2.0, _stability_k) if not _resonant else lerpf(3.6, 2.5, _stability_k)
	var pulse: float = 0.5 + 0.5 * sin(_time * pulse_spd)
	var glow_a: float = (lerpf(0.11, 0.14, _stability_k) + lerpf(0.055, 0.032, _stability_k) * pulse) * glow_boost * dim_factor
	var center: Vector2 = Vector2(0.0, cy)
	var outer_col: Color = Color(0.46, 0.78, 0.98).lerp(Color(0.44, 0.93, 1.0), _stability_k)
	var inner_col: Color = Color(0.74, 0.92, 1.0).lerp(Color(0.82, 0.99, 1.0), _stability_k)
	if _resonant:
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, 18.0, 17.0, Color(1.0, 0.90, 0.50, minf(0.28, glow_a * 0.55)))
		ExplorationJuiceFx.draw_pixel_ellipse(self, center, 19.0, 18.0, Color(1.0, 0.94, 0.62, (0.28 + pulse * 0.22) * dim_factor), 28)
	ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, 13.0, 12.0, Color(outer_col.r, outer_col.g, outer_col.b, minf(0.32, glow_a)))
	ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, 7.0, 7.0, Color(inner_col.r, inner_col.g, inner_col.b, minf(0.46, glow_a * 1.25)))
	# Butiran cahaya piksel mengorbit kristal (lebih tenang dan rata seiring segel stabil)
	var orbit_scale: float = lerpf(1.14, 0.86, _stability_k)
	for m: Dictionary in _motes:
		var ang: float = float(m["ang"]) + _time * float(m["spd"]) * orbit_scale
		var rad: float = float(m["rad"])
		var ph: float = float(m["ph"])
		var px: float = roundf(cos(ang) * rad)
		var py: float = roundf(cy + float(m["y_off"]) + sin(ang) * (rad * 0.32) + sin(_time * 2.2 + ph) * 2.0)
		var blink_floor: float = lerpf(0.32, 0.56, _stability_k)
		var blink: float = (blink_floor + (1.0 - blink_floor) * (0.5 + 0.5 * sin(_time * 3.1 + ph))) * dim_factor
		var col: Color = Color(1.0, 0.95, 0.72, blink * 0.92) if bool(m["gold"]) else Color(0.70, 0.97, 1.0, blink * 0.92)
		draw_rect(Rect2(px, py, 1.0, 1.0), col)
