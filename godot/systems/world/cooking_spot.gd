class_name CookingSpot
extends Interactable
## Titik memasak hangat di perapian Rumah Arka (`home`), dapur klinik, dan api unggun lapangan (`CampfireRig`).
## Membuka CookingMenu saat berinteraksi, plus kepulan uap hangat halus ketika pemain mendekat.

const STEAM_REDRAW_STEP: float = 1.0 / 12.0
const STEAM_PROXIMITY_SQ: float = 84.0 * 84.0
const STEAM_COL_WARM: Color = Color(0.96, 0.93, 0.86, 1.0)
const STEAM_COL_HERBAL: Color = Color(0.84, 0.96, 0.88, 1.0)

@export var station_title_key: String = "ui_cook_campfire_title"
@export var interact_radius: float = 24.0

var _time: float = 0.0
var _phase: float = 0.0
var _redraw_accum: float = 0.0
var _on_screen: bool = true
var _player_near: bool = false
var _high_quality: bool = true
var _region_id: StringName = &""
var _vis_notifier: VisibleOnScreenNotifier2D = null


func _enter_tree() -> void:
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)
	if _vis_notifier != null and is_instance_valid(_vis_notifier):
		if not _vis_notifier.screen_entered.is_connected(_on_screen_entered):
			_vis_notifier.screen_entered.connect(_on_screen_entered)
		if not _vis_notifier.screen_exited.is_connected(_on_screen_exited):
			_vis_notifier.screen_exited.connect(_on_screen_exited)
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)


func _ready() -> void:
	super._ready()
	prompt_key = "prompt_cook"
	collision_layer = 64
	collision_mask = 0
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	material = NightLightFx.unshaded_material()
	_phase = fmod(absf(global_position.x * 0.05 + global_position.y * 0.09), TAU)
	_region_id = WorldLayout.region_at(global_position)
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
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "SteamVisNotifier"
	_vis_notifier.rect = Rect2(-32.0, -32.0, 64.0, 64.0)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_refresh_steam_process()


func _exit_tree() -> void:
	if interacted.is_connected(_on_interacted):
		interacted.disconnect(_on_interacted)
	if _vis_notifier != null and is_instance_valid(_vis_notifier):
		if _vis_notifier.screen_entered.is_connected(_on_screen_entered):
			_vis_notifier.screen_entered.disconnect(_on_screen_entered)
		if _vis_notifier.screen_exited.is_connected(_on_screen_exited):
			_vis_notifier.screen_exited.disconnect(_on_screen_exited)
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_screen_entered() -> void:
	_on_screen = true
	_refresh_steam_process()


func _on_screen_exited() -> void:
	_on_screen = false
	_player_near = false
	_refresh_steam_process()


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_refresh_steam_process()


func _refresh_steam_process() -> void:
	var active: bool = _high_quality and _on_screen and DisplayServer.get_name() != "headless"
	set_process(active)
	if not active:
		_player_near = false
		queue_redraw()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_time = fmod(_time + delta, 3600.0)
	var next_accum: float = _redraw_accum + delta
	if next_accum < STEAM_REDRAW_STEP:
		_redraw_accum = next_accum
		return
	_redraw_accum = fmod(next_accum, STEAM_REDRAW_STEP)
	var player: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	if player == null and is_inside_tree():
		player = get_tree().get_first_node_in_group(&"player") as Node2D
	var was_near: bool = _player_near
	_player_near = player != null and is_instance_valid(player) and global_position.distance_squared_to(player.global_position) <= STEAM_PROXIMITY_SQ
	if _player_near or was_near:
		queue_redraw()


func _draw() -> void:
	if not _player_near or not _high_quality:
		return
	var base_col: Color = STEAM_COL_HERBAL if station_title_key == "ui_cook_clinic_title" else STEAM_COL_WARM
	var t: float = _time + _phase
	for i: int in 3:
		var p: float = fmod(t * 0.42 + float(i) * 0.333, 1.0)
		var sx: float = roundf(float(i - 1) * 3.0 + sin(t * 2.2 + float(i) * 2.1) * 1.6)
		var sy: float = roundf(-10.0 - p * 11.0)
		var fade: float = sin(p * PI)
		var col: Color = Color(base_col.r, base_col.g, base_col.b, fade * 0.48)
		draw_rect(Rect2(sx, sy, 2.0 if p < 0.65 else 1.0, 2.0), col)


## Catatan suasana perapian/api unggun yang membumi sesuai lokasi dan perkembangan cerita.
func get_station_ambiance_note() -> String:
	if station_title_key == "ui_cook_hearth_title":
		return "Perapian kecil di rumah Arka membara tenang - panci besi siap merebus kuah hangat selepas berkelana."
	if station_title_key == "ui_cook_clinic_title":
		return "Tungku tembaga Klinik Timur beraroma daun rempah dan madu hutan, cocok untuk kaldu pemulih tenaga."
	var gs: GameStateStore = GameStateStore.ref
	var rid: StringName = _region_id
	if rid == &"" and gs != null:
		rid = WorldLayout.id_from_path(gs.current_map)
	if rid == &"swamp":
		var cleared: bool = gs != null and (bool(gs.flags.get("boss_witch", false)) or bool(gs.flags.get("boss_morgath", false)))
		if cleared:
			return "Api unggun Rawa Senja menyala lebih terang sejak kabut pekat surut; hawa lembap tak lagi menusuk."
		return "Bara kayu basah di Rawa Senja mengepul tipis, cukup untuk menghangatkan kaldu dan mengusir dingin kabut."
	if rid == &"snow":
		return "Api unggun di sela angin Puncak Beku ini jadi tumpuan para pemandu Tapal Salju sebelum menanjak lebih tinggi."
	if rid == &"desa_pertanian":
		return "Tungku batu Desa Pertanian menghangatkan bekal penggarap; karung gandum Lumbung Barat, wortel, dan kol segar siap dimasak menjadi roti atau sup panen."
	if rid == &"desa_rempah":
		return "Api unggun pelataran Desa Rempah mengepulkan wangi pucuk herba berundak dan madu hutan, cocok untuk meracik seduhan serta kaldu pemulih tenaga."
	if rid == &"desa_ternak":
		return "Perapian persinggahan Desa Ternak menyala hangat dekat gudang bal wol domba dan kandang kafilah timur, tempat kusir menyantap sup panas sebelum berangkat."
	if rid == &"desa_pesisir":
		return "Bara kayu dekat dermaga Desa Pesisir berbau garam teluk dan ikan asap - pas untuk memasak tangkapan segar."
	if rid == &"river" or rid == &"lake":
		return "Api unggun tepi perairan menghalau angin dingin arus; aroma ikan panggang di sini cepat mengundang lapar."
	if rid == &"meadow" or rid == &"road":
		return "Perapian pinggir jalur kafilah ini sering dipakai pelintas Padang Angin dan pengantar gandum untuk beristirahat."
	if rid == &"deepwood":
		return "Perapian kecil di bawah tajuk rapat Hutan Dalam memberi lingkaran hangat yang menenangkan di tengah rimba sunyi."
	if rid == &"village" or rid == &"forest":
		return "Bara ranting kering berderak pelan di tepi Hutan Lumina, cukup hangat untuk menyeduh teh daun atau memanggang ikan."
	return "Bara api unggun menyala rata, siap menyeduh teh hangat atau memasak bekal perjalanan."


func _on_interacted(_by: Node) -> void:
	HitStop.cancel()
	if EventsBus.ref != null:
		EventsBus.ref.cooking_requested.emit(station_title_key)
