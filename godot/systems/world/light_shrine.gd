class_name LightShrine
extends StaticBody2D
## Patung / Altar Kristal Cahaya di wilayah penjelajahan (Pilar 1 GAME_DESIGN.md):
## Memulihkan penuh HP/MP/Stamina, mengisi ulang Botol Cahaya, & menyimpan petualangan di slot aktif.

const AMBIENT_RANGE_SQ: float = 280.0 * 280.0
const REDRAW_STEP: float = 1.0 / 15.0

const SHRINE_TEXTS: Dictionary = {
	&"shrine_deepwood": {
		"title": "Altar Cahaya Hutan Dalam",
		"blessing": "Hening rimba memulihkan napasmu. HP, MP, dan Botol Cahaya terisi penuh (Slot %d).",
		"prayer": [
			"Di tengah rimba yang lembap, batu altar tua ini masih menyimpan hangat paku kristal di bawah akar.",
			"Kamu menarik napas panjang, membiarkan lelah di bahu mereda sejenak sebelum melangkah lagi.",
		],
	},
	&"shrine_cave": {
		"title": "Altar Cahaya Gua Batu",
		"boss_flag": &"boss_golemk",
		"blessing": "Hangat kristal gua memulihkan tenagamu. HP, MP, dan Botol Cahaya terisi penuh (Slot %d).",
		"prayer": [
			"Pendar kristal di ceruk tambang tua ini bergetar tipis, menahan dingin dan guncangan dari lorong dalam.",
			"Kamu menunduk sejenak, menghangatkan jemari yang kaku sebelum kembali menyusuri terowongan.",
		],
		"prayer_calm": [
			"Guncangan di lorong tambang telah mereda, dan pendar batu altar kini mengalir lebih tenang.",
			"Kamu beristirahat sejenak di sisi paku cahaya ini, memulihkan tenaga untuk perjalanan berikutnya.",
		],
	},
	&"shrine_swamp": {
		"title": "Altar Cahaya Rawa Senja",
		"boss_flag": &"boss_witch",
		"blessing": "Teduh altar rawa menjernihkan napasmu. HP, MP, dan Botol Cahaya terisi penuh (Slot %d).",
		"prayer": [
			"Di tepi kabut rawa yang pekat, altar kecil ini menjaga sepetak udara tetap jernih.",
			"Kamu memejamkan mata sejenak, menenangkan detak napas di antara bau lumut dan lumpur.",
		],
		"prayer_calm": [
			"Kabut racun di rawa mulai menyurut, menyisakan pendar altar yang jernih dan teduh.",
			"Kamu berhenti sejenak, membiarkan hawa sejuk rawa yang pulih mengembalikan tenagamu.",
		],
	},
	&"shrine_snow": {
		"title": "Altar Cahaya Puncak Beku",
		"boss_flag": &"boss_kryos",
		"blessing": "Bara lembut altar puncak menghangatkanmu. HP, MP, dan Botol Cahaya terisi penuh (Slot %d).",
		"prayer": [
			"Di tengah angin gunung yang menggigit, pendar altar ini menjadi bara kecil yang tak padam.",
			"Kamu menautkan tangan dekat batu hangat itu, mengumpulkan tenaga untuk menembus lereng es.",
		],
		"prayer_calm": [
			"Angin di puncak mulai mereda, dan cahaya altar memantul jernih di atas salju.",
			"Kamu menarik napas dalam di udara dingin yang kini tenang, bersiap melanjutkan langkah.",
		],
	},
}

var shrine_id: StringName = &"shrine_default"
var _time: float = 0.0
var _check_cd: float = 0.0
var _redraw_accum: float = 0.0
var _near_player: bool = true
var _on_screen: bool = true
var _high_quality: bool = true
var _vis_notifier: VisibleOnScreenNotifier2D = null
var _player_ref: Node2D = null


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
	_on_screen = DisplayServer.get_name() == "headless" or _vis_notifier.is_on_screen()

	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_sync_process_state()
	queue_redraw()


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_screen_entered() -> void:
	_on_screen = true
	_sync_process_state()
	if _high_quality:
		queue_redraw()


func _on_screen_exited() -> void:
	if DisplayServer.get_name() == "headless":
		_on_screen = true
		return
	_on_screen = false
	_sync_process_state()


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_sync_process_state()
	queue_redraw()


func _sync_process_state() -> void:
	var on_scr: bool = DisplayServer.get_name() == "headless" or _on_screen
	set_process(_high_quality and on_scr)


func _process(delta: float) -> void:
	_check_cd -= delta
	if _check_cd <= 0.0:
		_check_cd = 0.35
		if _player_ref == null or not is_instance_valid(_player_ref) or not _player_ref.is_inside_tree():
			var tree: SceneTree = get_tree()
			_player_ref = tree.get_first_node_in_group(&"player") as Node2D if tree != null else null
		_near_player = _player_ref == null or not is_instance_valid(_player_ref) or global_position.distance_squared_to(_player_ref.global_position) <= AMBIENT_RANGE_SQ
	if not _near_player:
		return
	_time = fmod(_time + delta, 3600.0)
	_redraw_accum += delta
	if _redraw_accum >= REDRAW_STEP:
		_redraw_accum = 0.0
		queue_redraw()


func _draw() -> void:
	# Cincin rune lantai 1-px + 4 butiran cahaya naik lembut di sekeliling altar (mote dilewati di Mode Hemat)
	var stab: float = LuminaCrystalRig.seal_stability()
	var pulse: float = (0.5 + 0.5 * sin(_time * lerpf(2.7, 1.9, stab))) if _high_quality else 0.5
	var ring_col: Color = Color(0.56, 0.86, 1.0).lerp(Color(0.60, 0.94, 1.0), stab)
	ExplorationJuiceFx.draw_pixel_filled_ellipse(self, Vector2(0.0, 1.0), 15.0, 6.5, Color(ring_col.r, ring_col.g, ring_col.b, 0.12 + pulse * 0.06))
	ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2(0.0, 1.0), 16.0 + pulse * 1.0, 7.0 + pulse * 0.5, Color(0.72, 0.96, 1.0, 0.45 + pulse * 0.20), 28)
	ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2(0.0, 1.0), 10.5, 4.5, Color(1.0, 0.92, 0.56, 0.38 + pulse * 0.18), 20)
	for k: int in 4:
		var ang: float = TAU * float(k) / 4.0 + (_time * 0.45 if _high_quality else 0.0)
		var rx: float = roundf(cos(ang) * 16.0)
		var ry: float = roundf(1.0 + sin(ang) * 7.0)
		draw_rect(Rect2(rx, ry, 1.0, 1.0), Color(1.0, 0.96, 0.72, 0.85))
		if not _high_quality:
			continue
		var mp: float = fmod(_time * 0.36 + float(k) * 0.25, 1.0)
		var mx: float = roundf(cos(ang + 0.6) * 11.0)
		var my: float = roundf(-2.0 - mp * 26.0)
		var ma: float = sin(mp * PI) * 0.82
		var mc: Color = Color(1.0, 0.94, 0.58, ma) if (k % 2 == 0) else Color(0.72, 0.98, 1.0, ma)
		var mote_size: Vector2 = Vector2(2.0, 2.0) if (k % 2 == 0) else Vector2(1.0, 1.0)
		draw_rect(Rect2(Vector2(mx, my), mote_size), mc)


func get_shrine_blessing_text(saved_slot: int) -> String:
	var cfg: Dictionary = SHRINE_TEXTS.get(shrine_id, {}) as Dictionary
	if cfg.has("blessing"):
		return str(cfg["blessing"]) % saved_slot
	return "Tenagamu pulih di Altar Cahaya. HP, MP, dan Botol Cahaya terisi penuh (Slot %d)." % saved_slot


func _build_first_prayer_dialogue(gs: GameStateStore) -> DialogueData:
	var cfg: Dictionary = SHRINE_TEXTS.get(shrine_id, {}) as Dictionary
	if cfg.is_empty():
		return null
	var use_calm: bool = false
	if cfg.has("boss_flag"):
		var bflag: StringName = cfg["boss_flag"] as StringName
		use_calm = bool(gs.get_flag(bflag, false))
	var src_lines: Array = (cfg.get("prayer_calm", cfg.get("prayer", [])) as Array) if use_calm else (cfg.get("prayer", []) as Array)
	if src_lines.is_empty():
		return null
	var lines: PackedStringArray = PackedStringArray()
	for line_v: Variant in src_lines:
		lines.append(str(line_v))
	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("shrine_prayer_%s" % String(shrine_id))
	dlg.speaker_key = str(cfg.get("title", "Altar Cahaya"))
	dlg.line_keys = lines
	return dlg


func pray_at_shrine() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.refill_flask()
	var visit_flag: StringName = StringName("shrine_prayed_%s" % String(shrine_id))
	var first_visit: bool = SHRINE_TEXTS.has(shrine_id) and not bool(gs.get_flag(visit_flag, false))
	if first_visit:
		gs.set_flag(visit_flag, true)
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
		EventsBus.ref.notification_requested.emit(get_shrine_blessing_text(saved_slot))
		if first_visit and DialogueBox.ref != null and not DialogueBox.ref.is_open():
			var dlg: DialogueData = _build_first_prayer_dialogue(gs)
			if dlg != null:
				DialogueBox.pending_sheet = null
				DialogueBox.pending_portrait_rect = Rect2()
				DialogueBox.pending_activity = ""
				EventsBus.ref.dialogue_requested.emit(dlg)
