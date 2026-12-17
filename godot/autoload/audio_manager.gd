class_name AudioService
extends Node

static var ref: AudioService = null

const SFX_POOL_SIZE: int = 14
const DEFAULT_FADE: float = 0.8
const SAMPLE_RATE: int = 22050
const AMBIENCE_FADE: float = 1.2
const AMBIENCE_CHECK_SEC: float = 1.0
const MUSIC_DUCK_DB: float = -4.5
const DIRECTOR_POLL_SEC: float = 0.25
const COMBAT_ENGAGE_RADIUS_SQ: float = 285.0 * 285.0
const COMBAT_EXIT_HOLD_SEC: float = 2.6
const POST_COMBAT_BREATH_SEC: float = 5.5
const POST_BOSS_BREATH_SEC: float = 7.5
const REGION_ARRIVAL_SWELL_SEC: float = 5.2
const IDLE_STILLNESS_SEC: float = 15.0
const BREATHING_SILENCE_DB: float = -48.0
const LPF_OPEN_HZ: float = 20500.0
const VOICE_PROFILES: Array[StringName] = [
	&"talk_youth",
	&"talk_warm",
	&"talk_adult",
	&"talk_elder",
	&"talk_guard",
	&"talk_mystic",
]

const BGM_DIR: String = "res://assets/audio/music/"

const BGM_VILLAGE: AudioStreamMP3 = preload("res://assets/audio/music/bgm_village.mp3")
const BGM_EXPLORATION: AudioStreamMP3 = preload("res://assets/audio/music/bgm_exploration.mp3")
const BGM_BATTLE: AudioStreamMP3 = preload("res://assets/audio/music/bgm_battle.mp3")
const BGM_BOSS: AudioStreamMP3 = preload("res://assets/audio/music/bgm_boss.mp3")

const BGM_FILES: Dictionary = {
	&"title": "bgm_title.mp3",
	&"village": "bgm_village.mp3",
	&"indoor": "bgm_indoor.mp3",
	&"meadow": "bgm_meadow.mp3",
	&"forest": "bgm_forest.mp3",
	&"deepwood": "bgm_deepwood.mp3",
	&"swamp": "bgm_swamp.mp3",
	&"snow": "bgm_snow.mp3",
	&"lake_temple": "bgm_lake_temple.mp3",
	&"city": "bgm_city.mp3",
	&"academy": "bgm_academy.mp3",
	&"battle": "bgm_battle.mp3",
	&"boss": "bgm_boss.mp3",
	&"exploration": "bgm_exploration.mp3",
}

const BGM_FALLBACK_STREAM_ID: Dictionary = {
	&"title": &"village",
	&"indoor": &"village",
	&"city": &"village",
	&"academy": &"city",
	&"meadow": &"exploration",
	&"forest": &"exploration",
	&"deepwood": &"exploration",
	&"swamp": &"deepwood",
	&"snow": &"title",
	&"lake_temple": &"title",
}

const MAP_BGM_IDS: Dictionary = {
	"village": &"village",
	"desa_pertanian": &"village",
	"desa_rempah": &"village",
	"desa_ternak": &"village",
	"desa_pesisir": &"village",
	"home": &"indoor",
	"home_gallery": &"indoor",
	"inn": &"indoor",
	"elderhome": &"indoor",
	"linahome": &"indoor",
	"kinn": &"indoor",
	"clinic_kitchen": &"indoor",
	"meadow": &"meadow",
	"road": &"meadow",
	"forest": &"forest",
	"river": &"forest",
	"deepwood": &"deepwood",
	"cave": &"deepwood",
	"swamp": &"swamp",
	"snow": &"snow",
	"lake": &"lake_temple",
	"temple": &"lake_temple",
	"cathedral_hall": &"lake_temple",
	"kgate": &"city",
	"kpasar": &"city",
	"kpermukiman": &"city",
	"kbawah": &"city",
	"ibu_kota": &"city",
	"garnisun_hall": &"city",
	"kakademi": &"academy",
	"arsip": &"academy",
	"balai_dewan": &"academy",
	"arena": &"battle",
	"training_glade": &"battle",
}

## Profil ambien & BGM organik untuk 8 bioma darat alami + pesisir di alam terbuka Benua Lumina.
const WILD_BIOME_AMBIENCE: Dictionary = {
	&"grassland": &"meadow",
	&"flower_meadow": &"flower_meadow",
	&"woodland": &"deepwood",
	&"autumn_woods": &"autumn_woods",
	&"pine_highlands": &"pine_highlands",
	&"golden_steppe": &"golden_steppe",
	&"river_valley": &"river",
	&"wetland": &"swamp",
	&"coastal": &"coastal",
}

const WILD_BIOME_BGM: Dictionary = {
	&"grassland": &"meadow",
	&"flower_meadow": &"meadow",
	&"woodland": &"deepwood",
	&"autumn_woods": &"forest",
	&"pine_highlands": &"exploration",
	&"golden_steppe": &"meadow",
	&"river_valley": &"forest",
	&"wetland": &"swamp",
	&"coastal": &"lake_temple",
}

const SFX_SWING_LIGHT: AudioStream = preload("res://assets/audio/sfx/swing_light.wav")
const SFX_SLASH_SLICE: AudioStream = preload("res://assets/audio/sfx/slash_slice.ogg")
const SFX_SWING_HEAVY: AudioStream = preload("res://assets/audio/sfx/swing_heavy.wav")
const SFX_SLASH_CHOP: AudioStream = preload("res://assets/audio/sfx/slash_chop.ogg")
const SFX_HIT_PUNCH_MED: AudioStream = preload("res://assets/audio/sfx/hit_punch_med.ogg")
const SFX_HIT_DEEP: AudioStream = preload("res://assets/audio/sfx/hit_deep.wav")
const SFX_HIT_HEAVY: AudioStream = preload("res://assets/audio/sfx/hit_heavy.wav")
const SFX_HIT_METAL: AudioStream = preload("res://assets/audio/sfx/hit_metal.ogg")
const SFX_HIT_PUNCH_HEAVY: AudioStream = preload("res://assets/audio/sfx/hit_punch_heavy.ogg")

var _music_a: AudioStreamPlayer = AudioStreamPlayer.new()
var _music_b: AudioStreamPlayer = AudioStreamPlayer.new()
var _active: AudioStreamPlayer = null
var _music_tween: Tween = null
var _duck_tween: Tween = null
var _music_ducked: bool = false
var _duck_offset_db: float = 0.0
var _last_unscaled_usec: int = 0
var _music_stack: Array[Dictionary] = []
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_next: int = 0
var _sfx_bank: Dictionary = {}
var _bgm_bank: Dictionary = {}
var _current_region_bgm: AudioStream = BGM_VILLAGE
var _current_region_bgm_id: StringName = &"village"
var _boss_bgm_active: bool = false
var _boss_phase2_active: bool = false
var _title_bgm_active: bool = false
var _open_world_combat_active: bool = false
var _combat_enemy_count: int = 0
var _combat_calm_timer: float = 0.0
var _manual_battle_bgm: bool = false
var _in_breathing_rest: bool = false
var _breath_timer: float = 0.0
var _breath_rest_target: float = 18.0
var _region_arrival_t: float = 0.0
var _fanfare_duck_t: float = 0.0
var _fanfare_duck_db: float = 0.0
var _player_idle_t: float = 0.0
var _last_player_pos: Vector2 = Vector2.ZERO
var _last_player_pos_valid: bool = false
var _last_time_band: int = -1
var _last_paused_state: bool = false
var _director_poll_t: float = 0.0
var _music_mood: StringName = &"explore_town"
var _dyn_target_db: float = -4.0
var _dyn_current_db: float = -4.0
var _dyn_target_cutoff: float = LPF_OPEN_HZ
var _dyn_current_cutoff: float = LPF_OPEN_HZ
var _dyn_target_amb_db: float = 0.0
var _dyn_current_amb_db: float = 0.0
var _dyn_target_pitch: float = 1.0
var _dyn_smooth_tau: float = 0.8
var _music_lpf_fx: AudioEffectLowPassFilter = null
var _music_amp_fx: AudioEffectAmplify = null
var _amb_amp_fx: AudioEffectAmplify = null
var _ambience_a: AudioStreamPlayer = AudioStreamPlayer.new()
var _ambience_b: AudioStreamPlayer = AudioStreamPlayer.new()
var _active_ambience: AudioStreamPlayer = null
var _ambience_tween: Tween = null
var _ambience_bank: Dictionary = {}
var _current_ambience_id: StringName = &""
var _wild_biome: StringName = &""
var _ambience_check_t: float = 0.0
var _last_academy_bell_slot: int = -1

const ACADEMY_BELL_MESSAGES: Dictionary = {
	8: "Lonceng Akademi berdentang - kelas mantra pagi dimulai.",
	12: "Lonceng Akademi berdentang - waktu istirahat & makan siang.",
	16: "Lonceng Akademi berdentang - kelas praktikum sore dimulai.",
	18: "Lonceng Akademi berdentang - jam kuliah hari ini usai.",
}


func _enter_tree() -> void:
	ref = self


func _exit_tree() -> void:
	_kill_tween()
	_kill_duck_tween()
	_duck_offset_db = 0.0
	_kill_ambience_tween()
	_teardown_dynamic_bus_effects()
	if EventsBus.ref != null:
		if EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.disconnect(_on_map_changed)
		if EventsBus.ref.boss_hp_changed.is_connected(_on_boss_hp_changed):
			EventsBus.ref.boss_hp_changed.disconnect(_on_boss_hp_changed)
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_of_day_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_of_day_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)
		if EventsBus.ref.quest_updated.is_connected(_on_quest_updated_fanfare):
			EventsBus.ref.quest_updated.disconnect(_on_quest_updated_fanfare)
	_music_stack.clear()
	_current_region_bgm = null
	for p: AudioStreamPlayer in [_music_a, _music_b]:
		if p != null:
			p.stop()
			p.stream = null
	for p: AudioStreamPlayer in _sfx_pool:
		if p != null:
			p.stop()
			p.stream = null
	_sfx_bank.clear()
	_bgm_bank.clear()
	_cloth_flap_stream = null
	for p: AudioStreamPlayer in [_ambience_a, _ambience_b]:
		if p != null:
			p.stop()
			p.stream = null
	_ambience_bank.clear()
	_wild_biome = &""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_last_unscaled_usec = Time.get_ticks_usec()
	for p: AudioStreamPlayer in [_music_a, _music_b]:
		p.bus = &"Music"
		p.volume_db = -80.0
		add_child(p)
	_active = _music_a
	for _i: int in SFX_POOL_SIZE:
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = &"SFX"
		add_child(p)
		_sfx_pool.append(p)
	_build_synth_bank()
	for p: AudioStreamPlayer in [_ambience_a, _ambience_b]:
		p.bus = &"Ambience"
		p.volume_db = -80.0
		add_child(p)
	_active_ambience = _ambience_a
	for base_bgm: AudioStreamMP3 in [BGM_VILLAGE, BGM_EXPLORATION, BGM_BATTLE, BGM_BOSS]:
		if base_bgm != null:
			base_bgm.loop = true
	if GameStateStore.ref != null:
		set_bus_volume(&"Music", GameStateStore.ref.music_volume)
		set_sfx_volume(GameStateStore.ref.sfx_volume)
	else:
		set_bus_volume(&"Music", GameStateStore.DEFAULT_MUSIC_VOLUME)
		set_sfx_volume(0.85)
	_setup_dynamic_bus_effects()
	if EventsBus.ref != null:
		if not EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.connect(_on_map_changed)
		if not EventsBus.ref.boss_hp_changed.is_connected(_on_boss_hp_changed):
			EventsBus.ref.boss_hp_changed.connect(_on_boss_hp_changed)
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_of_day_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_of_day_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if not EventsBus.ref.quest_updated.is_connected(_on_quest_updated_fanfare):
			EventsBus.ref.quest_updated.connect(_on_quest_updated_fanfare)
	_poll_music_director(0.0)
	_apply_dynamic_bus_values(true)
	call_deferred(&"_refresh_ambience")


func _on_weather_changed(_mode: StringName) -> void:
	_refresh_ambience()
	_poll_music_director(0.0)


func _on_time_of_day_changed(hour: float) -> void:
	check_academy_bell(hour)
	var band: int = _time_band_for_hour(hour)
	if _last_time_band != -1 and band != _last_time_band:
		# Pergantian fase waktu (subuh/pagi/senja/malam) membangunkan musik lembut & menyelaraskan ambien!
		if _in_breathing_rest and not _boss_bgm_active and not _open_world_combat_active:
			_in_breathing_rest = false
			_breath_timer = 0.0
		_refresh_ambience()
	_last_time_band = band


func _on_quest_updated_fanfare() -> void:
	if not _title_bgm_active:
		trigger_fanfare_duck(0.85, -3.2)


## Memeriksa apakah lonceng jam kuliah Akademi harus berdentang pada jam & wilayah saat ini.
func check_academy_bell(hour: float) -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or not gs.is_academy_study_day():
		return false
	var rid: StringName = WorldLayout.id_from_path(gs.current_map)
	var map_stem: String = gs.current_map.get_file().get_basename().to_lower()
	if rid != &"kakademi" and map_stem != "arsip":
		return false
	var hh: int = int(floor(fposmod(hour, 24.0)))
	if not ACADEMY_BELL_MESSAGES.has(hh):
		return false
	var frac: float = fposmod(hour, 1.0)
	if frac > 0.25:
		return false
	var slot_key: int = gs.world_day * 24 + hh
	if slot_key == _last_academy_bell_slot:
		return false
	_last_academy_bell_slot = slot_key
	play_sfx_id(&"academy_bell", &"Ambience", -7.5)
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(str(ACADEMY_BELL_MESSAGES[hh]))
	return true


func _process(delta: float) -> void:
	var now_usec: int = Time.get_ticks_usec()
	var wall_dt: float = float(now_usec - _last_unscaled_usec) * 0.000001 if _last_unscaled_usec > 0 else delta
	_last_unscaled_usec = now_usec
	var raw_dt: float = delta
	if Engine.time_scale < 0.99:
		var inv_scaled: float = (delta / Engine.time_scale) if Engine.time_scale > 0.0001 else wall_dt
		raw_dt = maxf(inv_scaled, wall_dt)
	var dt: float = clampf(raw_dt, 0.0, 0.1)
	if _region_arrival_t > 0.0:
		_region_arrival_t = maxf(0.0, _region_arrival_t - dt)
	if _fanfare_duck_t > 0.0:
		_fanfare_duck_t = maxf(0.0, _fanfare_duck_t - dt)
		if _fanfare_duck_t <= 0.0:
			_fanfare_duck_db = 0.0

	var paused_now: bool = get_tree() != null and get_tree().paused
	if paused_now != _last_paused_state:
		_last_paused_state = paused_now
		_director_poll_t = DIRECTOR_POLL_SEC
		_poll_music_director(0.0)
	else:
		_director_poll_t -= dt
		if _director_poll_t <= 0.0:
			_director_poll_t = DIRECTOR_POLL_SEC
			_poll_music_director(DIRECTOR_POLL_SEC)
	_step_dynamic_smoothing(dt)

	_ambience_check_t -= dt
	if _ambience_check_t <= 0.0:
		_ambience_check_t = AMBIENCE_CHECK_SEC
		_refresh_ambience()


func _build_synth_bank() -> void:
	_sfx_bank[&"swing"] = _make_randomizer_multi([SFX_SWING_LIGHT, SFX_SLASH_SLICE], 1.11, 0.8)
	_sfx_bank[&"swing_heavy"] = _make_randomizer_multi([SFX_SWING_HEAVY, SFX_SLASH_CHOP], 1.09, 0.8)
	_sfx_bank[&"hit"] = _make_randomizer_multi([SFX_HIT_PUNCH_MED, SFX_HIT_DEEP], 1.06)
	_sfx_bank[&"crit"] = _make_randomizer_multi([SFX_HIT_HEAVY, SFX_HIT_METAL, SFX_HIT_PUNCH_HEAVY], 1.04)
	_sfx_bank[&"roll"] = _make_randomizer(_synth_roll_whoosh(), 1.07)
	_sfx_bank[&"heal"] = _make_randomizer(_synth_chime_arpeggio([783.99, 987.77, 1174.66], 0.055, 0.34, 0.28), 1.02)
	_sfx_bank[&"ui_click"] = _make_randomizer_multi([_synth_ivory_click(0), _synth_ivory_click(1), _synth_ivory_click(2)], 1.045, 0.6)
	_sfx_bank[&"ui_hover"] = _make_randomizer(_synth_ivory_click(2), 1.06)
	_sfx_bank[&"ui_open"] = _make_randomizer(_synth_page_flip(true), 1.04)
	_sfx_bank[&"ui_close"] = _make_randomizer(_synth_page_flip(false), 1.04)
	_sfx_bank[&"ui_buy"] = _make_randomizer(_synth_gold_coin(), 1.053, 0.7)
	_sfx_bank[&"equip"] = _make_randomizer(_synth_forge_anvil(), 1.12)
	_sfx_bank[&"slash"] = _make_randomizer_multi([SFX_SLASH_SLICE, SFX_SLASH_CHOP], 1.06)
	_sfx_bank[&"forge_hit"] = _make_randomizer(_synth_forge_anvil(), 1.04)
	_sfx_bank[&"talk"] = _make_randomizer(_synth_tone(320.0, 380.0, 0.04, 0.18, false), 1.10)
	_sfx_bank[&"talk_youth"] = _make_randomizer_multi([_synth_voice_blip(&"talk_youth", 0), _synth_voice_blip(&"talk_youth", 1), _synth_voice_blip(&"talk_youth", 2)], 1.07)
	_sfx_bank[&"talk_warm"] = _make_randomizer_multi([_synth_voice_blip(&"talk_warm", 0), _synth_voice_blip(&"talk_warm", 1), _synth_voice_blip(&"talk_warm", 2)], 1.06)
	_sfx_bank[&"talk_adult"] = _make_randomizer_multi([_synth_voice_blip(&"talk_adult", 0), _synth_voice_blip(&"talk_adult", 1), _synth_voice_blip(&"talk_adult", 2)], 1.07)
	_sfx_bank[&"talk_elder"] = _make_randomizer_multi([_synth_voice_blip(&"talk_elder", 0), _synth_voice_blip(&"talk_elder", 1), _synth_voice_blip(&"talk_elder", 2)], 1.05)
	_sfx_bank[&"talk_guard"] = _make_randomizer_multi([_synth_voice_blip(&"talk_guard", 0), _synth_voice_blip(&"talk_guard", 1), _synth_voice_blip(&"talk_guard", 2)], 1.05)
	_sfx_bank[&"talk_mystic"] = _make_randomizer_multi([_synth_voice_blip(&"talk_mystic", 0), _synth_voice_blip(&"talk_mystic", 1), _synth_voice_blip(&"talk_mystic", 2)], 1.04)
	_sfx_bank[&"level_up"] = _make_randomizer(_synth_chime_arpeggio([523.25, 659.25, 783.99, 987.77, 1046.50], 0.075, 0.62, 0.34), 1.0)
	_sfx_bank[&"fireball"] = _make_randomizer(_synth_fire_whoosh(), 1.05)
	_sfx_bank[&"spin"] = _make_randomizer_multi([SFX_SWING_HEAVY, SFX_SLASH_CHOP], 1.06)
	_sfx_bank[&"pet_happy"] = _make_randomizer(_synth_chime_arpeggio([659.25, 880.0], 0.06, 0.22, 0.22), 1.06)
	_sfx_bank[&"cook_sizzle"] = _make_randomizer(_synth_cook_sizzle(), 1.04)
	_sfx_bank[&"pot_break"] = _make_randomizer(_synth_pot_break(), 1.09)
	_sfx_bank[&"bush_cut"] = _make_randomizer(_synth_bush_cut(), 1.08)
	_sfx_bank[&"chest"] = _make_randomizer(_synth_chime_arpeggio([587.33, 739.99, 880.0, 1174.66], 0.065, 0.48, 0.32), 1.01)
	_sfx_bank[&"coin"] = _make_randomizer(_synth_gold_coin(), 1.053, 0.9)
	_sfx_bank[&"pickup"] = _make_randomizer(_synth_chime_arpeggio([659.25, 987.77], 0.045, 0.20, 0.24), 1.03)
	_sfx_bank[&"boss_roar"] = _make_randomizer(_synth_boss_roar(), 1.03)
	_sfx_bank[&"door_open"] = _make_randomizer(_synth_door_open(), 1.04)
	_sfx_bank[&"step_dirt"] = _make_randomizer_multi([_synth_footstep(&"dirt", 0), _synth_footstep(&"dirt", 1), _synth_footstep(&"dirt", 2)], 1.09)
	_sfx_bank[&"step_grass"] = _make_randomizer_multi([_synth_footstep(&"grass", 0), _synth_footstep(&"grass", 1), _synth_footstep(&"grass", 2)], 1.08)
	_sfx_bank[&"step_stone"] = _make_randomizer_multi([_synth_footstep(&"stone", 0), _synth_footstep(&"stone", 1), _synth_footstep(&"stone", 2)], 1.06)
	_sfx_bank[&"step_water"] = _make_randomizer_multi([_synth_footstep(&"water", 0), _synth_footstep(&"water", 1), _synth_footstep(&"water", 2)], 1.09)
	_sfx_bank[&"step_sand"] = _make_randomizer_multi([_synth_footstep(&"sand", 0), _synth_footstep(&"sand", 1), _synth_footstep(&"sand", 2)], 1.08)
	_sfx_bank[&"step_snow"] = _make_randomizer_multi([_synth_footstep(&"snow", 0), _synth_footstep(&"snow", 1), _synth_footstep(&"snow", 2)], 1.07)
	_sfx_bank[&"step_wood"] = _make_randomizer_multi([_synth_footstep(&"wood", 0), _synth_footstep(&"wood", 1), _synth_footstep(&"wood", 2)], 1.06)
	_sfx_bank[&"step_swamp"] = _make_randomizer_multi([_synth_footstep(&"swamp", 0), _synth_footstep(&"swamp", 1), _synth_footstep(&"swamp", 2)], 1.08)
	_sfx_bank[&"step_leaves"] = _make_randomizer_multi([_synth_footstep(&"leaves", 0), _synth_footstep(&"leaves", 1), _synth_footstep(&"leaves", 2)], 1.09)
	_sfx_bank[&"step_pine"] = _make_randomizer_multi([_synth_footstep(&"pine", 0), _synth_footstep(&"pine", 1), _synth_footstep(&"pine", 2)], 1.08)
	_sfx_bank[&"foliage_rustle_fresh"] = _make_randomizer_multi([_synth_foliage_rustle(&"fresh", 0), _synth_foliage_rustle(&"fresh", 1)], 1.09)
	_sfx_bank[&"foliage_rustle_dry"] = _make_randomizer_multi([_synth_foliage_rustle(&"dry", 0), _synth_foliage_rustle(&"dry", 1)], 1.10)
	_sfx_bank[&"foliage_rustle_wet"] = _make_randomizer_multi([_synth_foliage_rustle(&"wet", 0), _synth_foliage_rustle(&"wet", 1)], 1.08)
	_sfx_bank[&"bio_wing_flap"] = _make_randomizer(_synth_bio_oneshot(&"wing_flap"), 1.08)
	_sfx_bank[&"bio_frog_croak"] = _make_randomizer(_synth_bio_oneshot(&"frog_croak"), 1.10)
	_sfx_bank[&"bio_owl_hoot"] = _make_randomizer(_synth_bio_oneshot(&"owl_hoot"), 1.05)
	_sfx_bank[&"academy_bell"] = _synth_academy_bell()
	_sfx_bank[&"tree_chop"] = _make_randomizer_multi([_synth_tree_chop(0), _synth_tree_chop(1), _synth_tree_chop(2)], 1.08)
	_sfx_bank[&"tree_fall"] = _make_randomizer(_synth_tree_fall(), 1.04)
	_sfx_bank[&"combo_hit3"] = _make_randomizer(_synth_combo_hit3(), 1.05)
	_sfx_bank[&"swing_sword"] = _make_randomizer(_synth_swing_sword(), 1.11, 0.8)
	_sfx_bank[&"swing_axe"] = _make_randomizer(_synth_swing_axe(), 1.10, 0.8)
	_sfx_bank[&"swing_hammer"] = _make_randomizer(_synth_swing_hammer(), 1.09, 0.8)
	_sfx_bank[&"swing_spear"] = _make_randomizer(_synth_swing_spear(), 1.11, 0.8)
	_sfx_bank[&"swing_fist"] = _make_randomizer(_synth_swing_fist(), 1.12, 0.8)
	_sfx_bank[&"bow_shoot"] = _make_randomizer(_synth_bow_shoot(), 1.07)
	_sfx_bank[&"staff_cast"] = _make_randomizer(_synth_staff_cast(), 1.06)
	_sfx_bank[&"ulti_hammer"] = _make_randomizer(_synth_ulti_hammer(), 1.03)
	_sfx_bank[&"ulti_spear"] = _make_randomizer(_synth_ulti_spear(), 1.04)
	_sfx_bank[&"ulti_fire"] = _make_randomizer(_synth_ulti_fire(), 1.03)
	_sfx_bank[&"ulti_wind"] = _make_randomizer(_synth_ulti_wind(), 1.04)
	_sfx_bank[&"ulti_water"] = _make_randomizer(_synth_ulti_water(), 1.04)
	_sfx_bank[&"ulti_lightning"] = _make_randomizer(_synth_ulti_lightning(), 1.04)
	_sfx_bank[&"ulti_light"] = _make_randomizer(_synth_ulti_light(), 1.03)
	_sfx_bank[&"ulti_shadow"] = _make_randomizer(_synth_ulti_shadow(), 1.03)
	_sfx_bank[&"swim_splash"] = _make_randomizer(_synth_swim_splash(), 1.08)
	_sfx_bank[&"mantle_climb"] = _make_randomizer(_synth_mantle_climb(), 1.06)
	_sfx_bank[&"perfect_dodge"] = _make_randomizer(_synth_perfect_dodge(), 1.03)
	_sfx_bank[&"stagger_break"] = _make_randomizer(_synth_stagger_break(), 1.04)
	_sfx_bank[&"elemental_react"] = _make_randomizer(_synth_elemental_react(), 1.04)
	_sfx_bank[&"piercing_shot"] = _make_randomizer(_synth_piercing_shot(), 1.05)
	_sfx_bank[&"arcane_nova"] = _make_randomizer(_synth_arcane_nova(), 1.02)
	_sfx_bank[&"heavy_cleave"] = _make_randomizer(_synth_heavy_cleave(), 1.04)


var _cloth_flap_stream: AudioStreamWAV = null


func get_cloth_flap_stream() -> AudioStream:
	if _cloth_flap_stream == null:
		_cloth_flap_stream = _synth_cloth_flap()
	return _cloth_flap_stream


func _synth_cloth_flap() -> AudioStreamWAV:
	var sr: int = 22050
	var dur: float = 1.6
	var n: int = int(dur * sr)
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(n * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 94173
	var lp: float = 0.0
	var hp: float = 0.0
	for i: int in n:
		var t: float = float(i) / float(sr)
		var ph: float = TAU * t / dur
		# Gelombang kibaran kain organik (2-3 ketukan lembut per loop 1.6 dtk)
		var gust: float = 0.35 + 0.65 * pow(maxf(0.0, sin(ph * 2.0 + 0.4)), 2.0)
		var flutter: float = 0.55 + 0.45 * sin(ph * 7.0 + sin(ph * 3.0) * 1.4)
		var white: float = rng.randf_range(-1.0, 1.0)
		lp = lp * 0.86 + white * 0.14
		hp = hp * 0.96 + lp * 0.04
		var band: float = lp - hp
		var s: float = band * gust * flutter * 0.42
		var iv: int = clampi(int(s * 32767.0), -32768, 32767)
		bytes[i * 2] = iv & 0xFF
		bytes[i * 2 + 1] = (iv >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sr
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = n
	wav.data = bytes
	return wav


func _make_randomizer(stream: AudioStream, pitch_spread: float, vol_offset_db: float = 1.5) -> AudioStreamRandomizer:
	var rnd: AudioStreamRandomizer = AudioStreamRandomizer.new()
	rnd.add_stream(0, stream)
	rnd.random_pitch = pitch_spread
	rnd.random_volume_offset_db = vol_offset_db
	return rnd


func _make_randomizer_multi(streams: Array[AudioStream], pitch_spread: float, vol_offset_db: float = 1.2) -> AudioStreamRandomizer:
	var rnd: AudioStreamRandomizer = AudioStreamRandomizer.new()
	for i: int in streams.size():
		rnd.add_stream(i, streams[i])
	rnd.random_pitch = pitch_spread
	rnd.random_volume_offset_db = vol_offset_db
	return rnd


func get_bgm_stream(bgm_id: StringName) -> AudioStream:
	match bgm_id:
		&"village":
			return BGM_VILLAGE
		&"exploration":
			return BGM_EXPLORATION
		&"battle":
			return BGM_BATTLE
		&"boss":
			return BGM_BOSS
	if _bgm_bank.has(bgm_id):
		return _bgm_bank[bgm_id] as AudioStream
	var file_name: String = str(BGM_FILES.get(bgm_id, ""))
	if not file_name.is_empty():
		var full_path: String = BGM_DIR + file_name
		if ResourceLoader.exists(full_path):
			var loaded: Resource = ResourceLoader.load(full_path)
			if loaded is AudioStream:
				if loaded is AudioStreamMP3:
					(loaded as AudioStreamMP3).loop = true
				var stream: AudioStream = loaded as AudioStream
				_bgm_bank[bgm_id] = stream
				return stream
	var fallback_id: StringName = BGM_FALLBACK_STREAM_ID.get(bgm_id, &"exploration") as StringName
	if fallback_id != bgm_id:
		return get_bgm_stream(fallback_id)
	return BGM_EXPLORATION


func reload_bgm_bank() -> void:
	_bgm_bank.clear()


func region_bgm_id_for_map(map_path: String) -> StringName:
	var base: String = map_path.get_file().get_basename().to_lower()
	if MAP_BGM_IDS.has(base):
		return MAP_BGM_IDS[base] as StringName
	return &"exploration"


func region_bgm_for_map(map_path: String) -> AudioStream:
	return get_bgm_stream(region_bgm_id_for_map(map_path))


func set_title_mode(active: bool, fade: float = DEFAULT_FADE) -> void:
	_title_bgm_active = active
	if active:
		_boss_bgm_active = false
		_boss_phase2_active = false
		_open_world_combat_active = false
		_manual_battle_bgm = false
		_in_breathing_rest = false
		_breath_timer = 0.0
		play_music(get_bgm_stream(&"title"), fade)
	else:
		var target: AudioStream = BGM_BOSS if _boss_bgm_active else _current_region_bgm
		play_music(target, fade)
	_poll_music_director(0.0)


func clear_title_mode_flag() -> void:
	_title_bgm_active = false


func _on_map_changed(map_path: String, _spawn_id: StringName) -> void:
	_wild_biome = &""
	var next_id: StringName = region_bgm_id_for_map(map_path)
	var changed_track: bool = next_id != _current_region_bgm_id
	_boss_bgm_active = false
	_boss_phase2_active = false
	_open_world_combat_active = false
	_combat_enemy_count = 0
	_combat_calm_timer = 0.0
	_manual_battle_bgm = false
	_current_region_bgm_id = next_id
	_current_region_bgm = get_bgm_stream(next_id)
	_player_idle_t = 0.0
	_last_player_pos_valid = false
	# Tiba di wilayah baru: bangun dari jeda hening + swell penemuan singkat ala Genshin Impact!
	if changed_track or _in_breathing_rest:
		var was_resting: bool = _in_breathing_rest
		_in_breathing_rest = false
		_breath_timer = 0.0
		_region_arrival_t = REGION_ARRIVAL_SWELL_SEC
		if was_resting and changed_track:
			_dyn_current_db = maxf(_dyn_current_db, -12.0)
	if not _title_bgm_active:
		play_music(_current_region_bgm, 1.35 if changed_track else DEFAULT_FADE)
	_poll_music_director(0.0)
	call_deferred(&"_refresh_ambience")


func _on_boss_hp_changed(_boss_name: String, cur_hp: int, cap_hp: int, active: bool) -> void:
	var want_boss: bool = active and cur_hp > 0
	var want_phase2: bool = want_boss and cap_hp > 0 and (float(cur_hp) / float(cap_hp)) <= 0.50
	_boss_phase2_active = want_phase2
	if want_boss == _boss_bgm_active:
		_poll_music_director(0.0)
		return
	_boss_bgm_active = want_boss
	if _title_bgm_active:
		return
	if _boss_bgm_active:
		_open_world_combat_active = false
		var was_resting: bool = _in_breathing_rest
		_in_breathing_rest = false
		_breath_timer = 0.0
		_region_arrival_t = 0.0
		if was_resting:
			_dyn_current_db = maxf(_dyn_current_db, -10.0)
			_dyn_current_cutoff = LPF_OPEN_HZ
			_apply_dynamic_bus_values(false)
		play_music(BGM_BOSS, 0.45)
	else:
		# Kemenangan bos: meluruh ke jeda hening haru sebelum musik wilayah mengalun masuk lagi!
		_boss_phase2_active = false
		_in_breathing_rest = true
		_breath_timer = 0.0
		_breath_rest_target = POST_BOSS_BREATH_SEC
		play_music(_current_region_bgm, 2.2)
	_poll_music_director(0.0)


func _synth_tone(
	freq_start: float,
	freq_end: float,
	duration_sec: float,
	amp: float,
	add_noise: bool
) -> AudioStreamWAV:
	var count: int = maxi(1, int(SAMPLE_RATE * duration_sec))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var phase: float = 0.0
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = int(freq_start * 13.0 + freq_end)
	for i: int in count:
		var t: float = float(i) / float(count)
		var freq: float = lerpf(freq_start, freq_end, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var env: float = (1.0 - t) * (1.0 - t)
		var sample_val: float = sin(phase) * 0.7
		if add_noise:
			sample_val += rng.randf_range(-0.45, 0.45)
		var pcm: int = clampi(int(sample_val * env * amp * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	return wav


func _pack_wav(bytes: PackedByteArray) -> AudioStreamWAV:
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	return wav


## Ketukan batu gading & perkamen taktil untuk klik UI (tanpa bunyi bip elektronik tajam).
func _synth_ivory_click(variant: int = 0) -> AudioStreamWAV:
	var dur: float = 0.055
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 410 + variant * 37
	var base_f: float = 510.0 + float(variant) * 32.0
	var lp: float = 0.0
	for i: int in count:
		var t: float = float(i) / float(SAMPLE_RATE)
		var env_body: float = exp(-t * 78.0)
		var env_tap: float = exp(-t * 210.0)
		var body: float = sin(TAU * base_f * t) * 0.55 + sin(TAU * (base_f * 2.18) * t) * 0.28
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.35)
		var s: float = body * env_body * 0.55 + lp * env_tap * 0.45
		var pcm: int = clampi(int(s * 0.42 * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Gesekan kertas perkamen lembut saat membuka/menutup panel menu.
func _synth_page_flip(opening: bool) -> AudioStreamWAV:
	var dur: float = 0.11
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 701 if opening else 709
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var env: float = sin(u * PI) * exp(-u * 1.4)
		var n: float = rng.randf_range(-1.0, 1.0)
		var cutoff: float = lerpf(0.18, 0.48, u if opening else (1.0 - u))
		lp1 = lerpf(lp1, n, cutoff)
		lp2 = lerpf(lp2, lp1, 0.22)
		var s: float = (lp1 - lp2 * 0.65) * env * 0.48
		var pcm: int = clampi(int(s * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Arpeggio lonceng kristal Lumina (untuk level_up, chest, heal, pickup, pet_happy).
func _synth_chime_arpeggio(notes: Array[float], step_sec: float, tail_sec: float, amp: float) -> AudioStreamWAV:
	var dur: float = float(maxi(0, notes.size() - 1)) * step_sec + tail_sec
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	for i: int in count:
		var t: float = float(i) / float(SAMPLE_RATE)
		var sum: float = 0.0
		for ni: int in notes.size():
			var lt: float = t - float(ni) * step_sec
			if lt < 0.0:
				continue
			var f: float = notes[ni]
			var atk: float = minf(1.0, lt / 0.006)
			var dec: float = exp(-lt * 6.5)
			var tone: float = sin(TAU * f * lt) * 0.62 + sin(TAU * f * 2.0 * lt) * 0.24 * exp(-lt * 10.0) + sin(TAU * f * 3.0 * lt) * 0.10 * exp(-lt * 15.0)
			sum += tone * atk * dec
		var pcm: int = clampi(int(clampf(sum * amp, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Denting koin emas ganda dengan harmonik logam jernih.
func _synth_gold_coin() -> AudioStreamWAV:
	var dur: float = 0.24
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	for i: int in count:
		var t: float = float(i) / float(SAMPLE_RATE)
		var s: float = (sin(TAU * 1396.9 * t) * 0.55 + sin(TAU * 2093.0 * t) * 0.32) * exp(-t * 24.0)
		var t2: float = t - 0.055
		if t2 >= 0.0:
			s += (sin(TAU * 1760.0 * t2) * 0.58 + sin(TAU * 2637.0 * t2) * 0.34) * exp(-t2 * 18.0)
		var pcm: int = clampi(int(clampf(s * 0.34, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Dentang paron Pandai Besi + desis bara api saat menempa.
func _synth_forge_anvil() -> AudioStreamWAV:
	var dur: float = 0.42
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 919
	var lp: float = 0.0
	for i: int in count:
		var t: float = float(i) / float(SAMPLE_RATE)
		var ring: float = (sin(TAU * 880.0 * t) * 0.50 + sin(TAU * 1412.0 * t) * 0.34 + sin(TAU * 2245.0 * t) * 0.20) * exp(-t * 9.5)
		var clang: float = sin(TAU * 290.0 * t) * exp(-t * 48.0) * 0.45
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.28)
		var hiss: float = lp * exp(-maxf(0.0, t - 0.04) * 7.5) * (1.0 if t > 0.04 else t / 0.04) * 0.22
		var pcm: int = clampi(int(clampf((ring + clang + hiss) * 0.40, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Semburan bola api hangat (sub punch + desau api terfilter).
func _synth_fire_whoosh() -> AudioStreamWAV:
	var dur: float = 0.26
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 612
	var lp: float = 0.0
	var phase: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		phase += TAU * lerpf(210.0, 72.0, u) / float(SAMPLE_RATE)
		var punch: float = sin(phase) * exp(-t * 18.0) * 0.55
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), lerpf(0.32, 0.08, u))
		var whoosh: float = lp * sin(minf(1.0, u * 1.15) * PI) * 0.65
		var pcm: int = clampi(int(clampf((punch + whoosh) * 0.44, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Auman bos batu purba berlapis sub-bass + geraman harmonik.
func _synth_boss_roar() -> AudioStreamWAV:
	var dur: float = 0.52
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 808
	var lp: float = 0.0
	var phase: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var env: float = minf(1.0, u / 0.08) * pow(1.0 - u, 1.35)
		var f: float = lerpf(118.0, 46.0, u)
		phase += TAU * f / float(SAMPLE_RATE)
		var growl: float = tanh(sin(phase) * 2.2 + sin(phase * 1.51) * 1.1) * 0.52
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.14)
		var s: float = (growl + lp * 0.45) * env * 0.52
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Pintu kayu rumah terbuka (klik grendel logam + decit kayu lembut + dentum pelan).
func _synth_door_open() -> AudioStreamWAV:
	var dur: float = 0.26
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 311
	var lp: float = 0.0
	var ph: float = 0.0
	for i: int in count:
		var t: float = float(i) / float(SAMPLE_RATE)
		var latch: float = (sin(TAU * 920.0 * t) * 0.45 + sin(TAU * 1480.0 * t) * 0.3) * exp(-t * 140.0)
		var ct: float = t - 0.03
		var creak: float = 0.0
		if ct > 0.0 and ct < 0.16:
			var u: float = ct / 0.16
			ph += TAU * lerpf(165.0, 245.0, u) / float(SAMPLE_RATE)
			creak = (sin(ph) * 0.42 + sin(ph * 2.03) * 0.22) * sin(u * PI) * 0.48
		var tt: float = t - 0.17
		var thud: float = sin(TAU * 96.0 * tt) * exp(-tt * 42.0) * 0.55 if tt > 0.0 else 0.0
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.18)
		var pcm: int = clampi(int(clampf((latch + creak + thud + lp * 0.06) * 0.46, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Desau kain & udara cepat saat Arka berguling (dash/roll).
func _synth_roll_whoosh() -> AudioStreamWAV:
	var dur: float = 0.16
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 502
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var env: float = sin(u * PI) * exp(-u * 0.9)
		var cut: float = lerpf(0.38, 0.10, u)
		lp1 = lerpf(lp1, rng.randf_range(-1.0, 1.0), cut)
		lp2 = lerpf(lp2, lp1, 0.22)
		var s: float = (lp1 - lp2 * 0.55) * env * 0.58
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Pecahan pot tembikar/keramik (benturan awal + serpihan pecah berjatuhan).
func _synth_pot_break() -> AudioStreamWAV:
	var dur: float = 0.22
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 644
	for i: int in count:
		var t: float = float(i) / float(SAMPLE_RATE)
		var crack: float = (sin(TAU * 680.0 * t) * 0.4 + sin(TAU * 1190.0 * t) * 0.35 + rng.randf_range(-0.6, 0.6)) * exp(-t * 44.0)
		var sh1: float = (sin(TAU * 1640.0 * (t - 0.045)) + sin(TAU * 2310.0 * (t - 0.045)) * 0.6) * exp(-(t - 0.045) * 36.0) * 0.32 if t > 0.045 else 0.0
		var sh2: float = (sin(TAU * 1920.0 * (t - 0.095)) + sin(TAU * 2780.0 * (t - 0.095)) * 0.5) * exp(-(t - 0.095) * 40.0) * 0.26 if t > 0.095 else 0.0
		var pcm: int = clampi(int(clampf((crack + sh1 + sh2) * 0.42, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Tebasan semak dedaunan segar (desir cepat bernada tinggi).
func _synth_bush_cut() -> AudioStreamWAV:
	var dur: float = 0.13
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 733
	var lp: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var env: float = sin(minf(1.0, u * 1.3) * PI) * (1.0 - u * 0.65)
		var raw: float = rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, raw, 0.32)
		var hp: float = raw - lp
		var pcm: int = clampi(int(clampf(hp * env * 0.42, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Desis wajan masak + letupan minyak hangat.
func _synth_cook_sizzle() -> AudioStreamWAV:
	var dur: float = 0.36
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 855
	var lp: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var env: float = minf(1.0, u / 0.12) * pow(1.0 - u, 0.9)
		var raw: float = rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, raw, 0.25)
		var sizzle: float = (raw - lp * 0.75) * 0.48
		var pop: float = rng.randf_range(-0.9, 0.9) if rng.randf() < 0.015 else 0.0
		var pcm: int = clampi(int(clampf((sizzle + pop) * env * 0.36, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Hentakan berat pukulan/tendangan ke-3 Basic Atk.
func _synth_combo_hit3() -> AudioStreamWAV:
	var dur: float = 0.22
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 901
	var lp: float = 0.0
	var ph: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		ph += TAU * lerpf(260.0, 68.0, u) / float(SAMPLE_RATE)
		var snap: float = sin(ph) * exp(-t * 22.0) * 0.65
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), lerpf(0.42, 0.12, u))
		var whoosh: float = lp * sin(minf(1.0, u * 1.25) * PI) * 0.52
		var pcm: int = clampi(int(clampf((snap + whoosh) * 0.48, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Ayunan Pedang: desis baja tajam & ringan (air-slice pita tinggi + kilau harmonik bilah).
func _synth_swing_sword() -> AudioStreamWAV:
	var dur: float = 0.16
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 902
	var lp1: float = 0.0
	var lp2: float = 0.0
	var ph1: float = 0.0
	var ph2: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var raw: float = rng.randf_range(-1.0, 1.0)
		var cut: float = lerpf(0.54, 0.18, u)
		lp1 = lerpf(lp1, raw, cut)
		lp2 = lerpf(lp2, lp1, 0.24)
		var air_env: float = sin(minf(1.0, u * 1.15) * PI) * pow(1.0 - u, 0.65)
		var air_slice: float = (lp1 - lp2 * 0.68) * air_env * 0.78
		ph1 += TAU * lerpf(1920.0, 1180.0, u) / float(SAMPLE_RATE)
		ph2 += TAU * lerpf(2980.0, 2040.0, u) / float(SAMPLE_RATE)
		var shimmer: float = (sin(ph1) * 0.55 + sin(ph2) * 0.35) * exp(-t * 28.0) * 0.22
		var snap: float = raw * exp(-t * 115.0) * 0.28
		var s: float = (air_slice + shimmer + snap) * 0.50
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Ayunan Kapak: deru angin dalam + bobot berat membelah udara.
func _synth_swing_axe() -> AudioStreamWAV:
	var dur: float = 0.25
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 903
	var lp1: float = 0.0
	var lp2: float = 0.0
	var ph_body: float = 0.0
	var ph_edge: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var raw: float = rng.randf_range(-1.0, 1.0)
		var cut: float = lerpf(0.28, 0.075, u)
		lp1 = lerpf(lp1, raw, cut)
		lp2 = lerpf(lp2, lp1, 0.14)
		var env: float = pow(sin(u * PI), 1.15) * pow(1.0 - u * 0.45, 0.85)
		var whoosh: float = (lp1 * 0.82 - lp2 * 0.28) * env * 0.85
		ph_body += TAU * lerpf(182.0, 62.0, u) / float(SAMPLE_RATE)
		var body: float = tanh(sin(ph_body) * 1.8) * exp(-t * 11.5) * minf(1.0, u * 9.0) * 0.46
		ph_edge += TAU * lerpf(540.0, 230.0, u) / float(SAMPLE_RATE)
		var edge: float = sin(ph_edge) * env * 0.14
		var s: float = (whoosh + body + edge) * 0.52
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Ayunan Palu Perang: hembusan angin sangat berat + gaung sub-bass besi pejal.
func _synth_swing_hammer() -> AudioStreamWAV:
	var dur: float = 0.31
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 904
	var lp1: float = 0.0
	var lp2: float = 0.0
	var ph_sub: float = 0.0
	var ph_iron: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var raw: float = rng.randf_range(-1.0, 1.0)
		var cut: float = lerpf(0.19, 0.048, u)
		lp1 = lerpf(lp1, raw, cut)
		lp2 = lerpf(lp2, lp1, 0.10)
		var env: float = pow(sin(u * PI), 1.25) * (1.0 - u * 0.35)
		var heavy_air: float = (lp1 * 0.72 + lp2 * 0.55) * env * 0.88
		ph_sub += TAU * lerpf(132.0, 42.0, u) / float(SAMPLE_RATE)
		var sub_weight: float = tanh(sin(ph_sub) * 2.1) * minf(1.0, u * 7.5) * exp(-t * 8.2) * 0.56
		ph_iron += TAU * lerpf(245.0, 165.0, u) / float(SAMPLE_RATE)
		var iron_hum: float = (sin(ph_iron) * 0.55 + sin(ph_iron * 1.54) * 0.30) * env * 0.18
		var s: float = (heavy_air + sub_weight + iron_hum) * 0.54
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Pamungkas Palu (Gempa Langit): dentuman gempa sub-bass + dentang besi + retakan batu.
func _synth_ulti_hammer() -> AudioStreamWAV:
	var dur: float = 0.56
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 905
	var lp1: float = 0.0
	var lp2: float = 0.0
	var ph_sub: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var raw: float = rng.randf_range(-1.0, 1.0)
		ph_sub += TAU * lerpf(142.0, 34.0, minf(1.0, u * 1.35)) / float(SAMPLE_RATE)
		var quake: float = tanh(sin(ph_sub) * 2.5) * exp(-t * 5.6) * 0.68
		var clang: float = (
			sin(TAU * 312.0 * t) * 0.42
			+ sin(TAU * 548.0 * t) * 0.30
			+ sin(TAU * 910.0 * t) * 0.22
			+ sin(TAU * 1445.0 * t) * 0.14
		) * exp(-t * 13.5) * 0.44
		lp1 = lerpf(lp1, raw, lerpf(0.46, 0.06, u))
		lp2 = lerpf(lp2, lp1, 0.12)
		var crack: float = raw * exp(-t * 36.0) * 0.46
		var rubble: float = (lp1 - lp2 * 0.35) * exp(-maxf(0.0, t - 0.02) * 5.2) * 0.52
		var gravel: float = rng.randf_range(-0.65, 0.65) * (1.0 - u) if (t > 0.04 and rng.randf() < 0.022) else 0.0
		var s: float = (quake + clang + crack + rubble + gravel) * 0.52
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Ayunan/Tusukan Tombak: pecut udara cepat & tajam menembus lurus.
func _synth_swing_spear() -> AudioStreamWAV:
	var dur: float = 0.14
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 906
	var lp1: float = 0.0
	var lp2: float = 0.0
	var ph_tip: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var raw: float = rng.randf_range(-1.0, 1.0)
		var cut: float = lerpf(0.60, 0.16, u)
		lp1 = lerpf(lp1, raw, cut)
		lp2 = lerpf(lp2, lp1, 0.28)
		var whip_env: float = minf(1.0, u / 0.07) * pow(1.0 - u, 1.45)
		var whip: float = (lp1 - lp2 * 0.72) * whip_env * 0.90
		ph_tip += TAU * lerpf(1040.0, 320.0, u) / float(SAMPLE_RATE)
		var pierce: float = sin(ph_tip) * exp(-t * 34.0) * 0.26
		var shaft_snap: float = sin(TAU * 265.0 * t) * exp(-t * 88.0) * 0.30
		var s: float = (whip + pierce + shaft_snap) * 0.50
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Pamungkas Tombak: terjunan tajam memecah angin + hantaman tusuk berresonansi logam.
func _synth_ulti_spear() -> AudioStreamWAV:
	var dur: float = 0.44
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 907
	var lp1: float = 0.0
	var lp2: float = 0.0
	var ph_dive: float = 0.0
	var ph_sub: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var raw: float = rng.randf_range(-1.0, 1.0)
		ph_dive += TAU * lerpf(1460.0, 310.0, minf(1.0, u * 3.0)) / float(SAMPLE_RATE)
		var dive: float = sin(ph_dive) * exp(-t * 24.0) * 0.28
		var t_imp: float = maxf(0.0, t - 0.035)
		var imp_gate: float = 1.0 if t >= 0.035 else 0.0
		ph_sub += TAU * lerpf(185.0, 48.0, minf(1.0, t_imp / 0.22)) / float(SAMPLE_RATE)
		var impact: float = tanh(sin(ph_sub) * 2.0) * exp(-t_imp * 10.5) * imp_gate * 0.58
		var spear_ring: float = (
			sin(TAU * 740.0 * t_imp) * 0.42
			+ sin(TAU * 1190.0 * t_imp) * 0.30
			+ sin(TAU * 1885.0 * t_imp) * 0.18
		) * exp(-t_imp * 9.5) * imp_gate * 0.34
		lp1 = lerpf(lp1, raw, lerpf(0.48, 0.09, u))
		lp2 = lerpf(lp2, lp1, 0.20)
		var burst: float = (lp1 - lp2 * 0.52) * sin(minf(1.0, u * 1.2) * PI) * pow(1.0 - u, 0.75) * 0.68
		var s: float = (dive + impact + spear_ring + burst) * 0.48
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Ayunan Tinju: jentikan udara rapat & hentakan otot cepat bertenaga.
func _synth_swing_fist() -> AudioStreamWAV:
	var dur: float = 0.12
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 908
	var lp1: float = 0.0
	var lp2: float = 0.0
	var ph: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var raw: float = rng.randf_range(-1.0, 1.0)
		lp1 = lerpf(lp1, raw, lerpf(0.42, 0.14, u))
		lp2 = lerpf(lp2, lp1, 0.22)
		var snap_env: float = sin(minf(1.0, u * 1.25) * PI) * pow(1.0 - u, 1.2)
		var air_snap: float = (lp1 - lp2 * 0.58) * snap_env * 0.78
		ph += TAU * lerpf(225.0, 78.0, u) / float(SAMPLE_RATE)
		var punch_thump: float = sin(ph) * exp(-t * 36.0) * 0.52
		var cuff: float = raw * exp(-t * 130.0) * 0.22
		var s: float = (air_snap + punch_thump + cuff) * 0.52
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Petikan tali busur tegang + desingan anak panah melesat tajam.
func _synth_bow_shoot() -> AudioStreamWAV:
	var dur: float = 0.17
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 909
	var lp1: float = 0.0
	var lp2: float = 0.0
	var ph_str: float = 0.0
	var ph_over: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var raw: float = rng.randf_range(-1.0, 1.0)
		var str_freq: float = lerpf(315.0, 162.0, minf(1.0, u * 1.9))
		ph_str += TAU * str_freq / float(SAMPLE_RATE)
		ph_over += TAU * (str_freq * 2.04) / float(SAMPLE_RATE)
		var atk: float = minf(1.0, t / 0.0035)
		var twang: float = (sin(ph_str) * 0.62 + sin(ph_over) * 0.28) * atk * exp(-t * 25.0) * 0.56
		var limb_knock: float = sin(TAU * 118.0 * t) * exp(-t * 68.0) * 0.24
		var release_snap: float = raw * exp(-t * 160.0) * 0.26
		var t_zip: float = maxf(0.0, t - 0.010)
		var zip_gate: float = 1.0 if t >= 0.010 else 0.0
		var uz: float = clampf(t_zip / maxf(0.01, dur - 0.010), 0.0, 1.0)
		var cut: float = lerpf(0.68, 0.22, uz)
		lp1 = lerpf(lp1, raw, cut)
		lp2 = lerpf(lp2, lp1, 0.30)
		var zip_env: float = sin(minf(1.0, uz * 1.25) * PI) * pow(1.0 - uz, 1.15) * zip_gate
		var arrow_zip: float = (lp1 - lp2 * 0.74) * zip_env * 0.82
		var s: float = (twang + limb_knock + release_snap + arrow_zip) * 0.52
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Tembakan bola kristal tongkat sihir (dering kristal arkan + hembusan energi sihir).
func _synth_staff_cast() -> AudioStreamWAV:
	var dur: float = 0.25
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 907
	var lp1: float = 0.0
	var lp2: float = 0.0
	var ph_sweep: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var atk: float = minf(1.0, t / 0.005)
		var crystal: float = (
			sin(TAU * 987.77 * t) * 0.44
			+ sin(TAU * 1479.98 * t) * 0.30 * exp(-t * 14.0)
			+ sin(TAU * 1975.53 * t) * 0.18 * exp(-t * 20.0)
		) * atk * exp(-t * 11.5)
		var sweep_f: float = lerpf(540.0, 1180.0, minf(1.0, u * 1.45))
		ph_sweep += TAU * sweep_f / float(SAMPLE_RATE)
		var arcane_pulse: float = sin(ph_sweep) * atk * exp(-t * 17.0) * 0.30
		var raw: float = rng.randf_range(-1.0, 1.0)
		var cut: float = lerpf(0.52, 0.14, u)
		lp1 = lerpf(lp1, raw, cut)
		lp2 = lerpf(lp2, lp1, 0.24)
		var whoosh_env: float = sin(minf(1.0, u * 1.15) * PI) * pow(1.0 - u, 0.9)
		var magic_whoosh: float = (lp1 - lp2 * 0.62) * whoosh_env * 0.56
		var s: float = (crystal + arcane_pulse + magic_whoosh) * 0.46
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Ulti Api (Komet Senja / Amukan Naga / Meteor): ledakan bass + gemuruh bara.
func _synth_ulti_fire() -> AudioStreamWAV:
	var dur: float = 0.46
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 911
	var lp: float = 0.0
	var ph: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		ph += TAU * lerpf(160.0, 42.0, u) / float(SAMPLE_RATE)
		var boom: float = tanh(sin(ph) * 2.0) * exp(-t * 8.5) * 0.62
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), lerpf(0.36, 0.07, u))
		var roar: float = lp * sin(minf(1.0, u * 1.1) * PI) * exp(-u * 1.2) * 0.68
		var crackle: float = rng.randf_range(-0.6, 0.6) if rng.randf() < 0.02 else 0.0
		var pcm: int = clampi(int(clampf((boom + roar + crackle * (1.0 - u)) * 0.48, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Ulti Angin (Mata Topan / Langit): pusaran angin melengking + sapuan tajam.
func _synth_ulti_wind() -> AudioStreamWAV:
	var dur: float = 0.42
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 922
	var lp1: float = 0.0
	var lp2: float = 0.0
	var ph: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var env: float = sin(u * PI) * exp(-u * 0.6)
		var cut: float = 0.14 + 0.24 * sin(u * PI * 2.5) * 0.5 + 0.12
		lp1 = lerpf(lp1, rng.randf_range(-1.0, 1.0), clampf(cut, 0.05, 0.55))
		lp2 = lerpf(lp2, lp1, 0.20)
		ph += TAU * lerpf(420.0, 860.0, sin(u * PI)) / float(SAMPLE_RATE)
		var whistle: float = sin(ph) * 0.22 * env
		var s: float = ((lp1 - lp2 * 0.6) * 0.72 * env + whistle) * 0.48
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Ulti Air (Telapak Pasang): hempasan gelombang pasang + cipratan buih.
func _synth_ulti_water() -> AudioStreamWAV:
	var dur: float = 0.44
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 933
	var lp1: float = 0.0
	var lp2: float = 0.0
	var ph: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		ph += TAU * lerpf(190.0, 85.0, u) / float(SAMPLE_RATE)
		var surge: float = sin(ph) * exp(-t * 10.0) * 0.45
		var raw: float = rng.randf_range(-1.0, 1.0)
		lp1 = lerpf(lp1, raw, lerpf(0.45, 0.14, u))
		lp2 = lerpf(lp2, lp1, 0.16)
		var splash: float = (raw - lp2 * 0.4) * sin(minf(1.0, u * 1.2) * PI) * 0.58
		var pcm: int = clampi(int(clampf((surge + splash) * 0.44, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Ulti Petir (Secepat Kilat): sambaran listrik tajam + guntur singkat.
func _synth_ulti_lightning() -> AudioStreamWAV:
	var dur: float = 0.36
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 944
	var lp: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var zap: float = (1.0 if sin(TAU * lerpf(1400.0, 260.0, u) * t) > 0.0 else -1.0) * exp(-t * 28.0) * 0.36
		var raw: float = rng.randf_range(-1.0, 1.0)
		var crack: float = raw * exp(-t * 22.0) * 0.55
		lp = lerpf(lp, raw, 0.09)
		var thunder: float = lp * exp(-maxf(0.0, t - 0.03) * 6.5) * 0.65
		var pcm: int = clampi(int(clampf((zap + crack + thunder) * 0.46, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Ulti Cahaya (Sabit Fajar / Bangkit / Sanca): tebasan emas resonan + kilau kristal.
func _synth_ulti_light() -> AudioStreamWAV:
	var dur: float = 0.45
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	for i: int in count:
		var t: float = float(i) / float(SAMPLE_RATE)
		var ring: float = (sin(TAU * 659.25 * t) * 0.42 + sin(TAU * 987.77 * t) * 0.32 + sin(TAU * 1318.5 * t) * 0.24 + sin(TAU * 1975.5 * t) * 0.14) * exp(-t * 6.8)
		var sweep: float = sin(TAU * lerpf(1200.0, 440.0, minf(1.0, t / 0.14)) * t) * exp(-t * 18.0) * 0.35
		var pcm: int = clampi(int(clampf((ring + sweep) * 0.40, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Ulti Bayangan / Gema (Gerhana Kembar / Gema): denyut sub rendah + resonansi mistis.
func _synth_ulti_shadow() -> AudioStreamWAV:
	var dur: float = 0.44
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var ph: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		ph += TAU * lerpf(145.0, 58.0, u) / float(SAMPLE_RATE)
		var sub: float = sin(ph) * exp(-t * 6.2) * 0.56
		var shimmer: float = sin(TAU * 311.13 * t) * sin(TAU * 7.5 * t) * exp(-t * 5.0) * 0.34
		var pcm: int = clampi(int(clampf((sub + shimmer) * 0.48, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Cipratan air saat masuk / mengayuh berenang (player_swim).
func _synth_swim_splash() -> AudioStreamWAV:
	var dur: float = 0.24
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 955
	var lp: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var raw: float = rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, raw, lerpf(0.40, 0.12, u))
		var plop: float = sin(TAU * lerpf(280.0, 520.0, minf(1.0, u * 2.2)) * t) * exp(-t * 26.0) * 0.35
		var s: float = (lp * sin(minf(1.0, u * 1.15) * PI) * 0.60 + plop) * 0.42
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Suara genggaman & panjat naik ke tepi sungai/tebing (player_mantle).
func _synth_mantle_climb() -> AudioStreamWAV:
	var dur: float = 0.22
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 966
	var lp: float = 0.0
	for i: int in count:
		var t: float = float(i) / float(SAMPLE_RATE)
		var grip: float = sin(TAU * 155.0 * t) * exp(-t * 55.0) * 0.48
		var t2: float = t - 0.11
		var step_up: float = sin(TAU * 128.0 * t2) * exp(-t2 * 44.0) * 0.52 if t2 > 0.0 else 0.0
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.22)
		var scuff: float = lp * exp(-t * 14.0) * 0.26
		var pcm: int = clampi(int(clampf((grip + step_up + scuff) * 0.46, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Hindaran Sempurna (Perfect Dodge): kilatan kristal naik cepat (880->1320->1760 Hz) + hembusan angin halus.
func _synth_perfect_dodge() -> AudioStreamWAV:
	var dur: float = 0.22
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 971
	var lp1: float = 0.0
	var lp2: float = 0.0
	var notes: Array[float] = [880.0, 1320.0, 1760.0]
	var step_sec: float = 0.036
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var chime: float = 0.0
		for ni: int in notes.size():
			var lt: float = t - float(ni) * step_sec
			if lt < 0.0:
				continue
			var f: float = notes[ni]
			var atk: float = minf(1.0, lt / 0.004)
			var dec: float = exp(-lt * 15.5)
			var tone: float = (
				sin(TAU * f * lt) * 0.62
				+ sin(TAU * f * 2.0 * lt) * 0.24 * exp(-lt * 22.0)
				+ sin(TAU * f * 3.0 * lt) * 0.08 * exp(-lt * 30.0)
			)
			chime += tone * atk * dec
		var raw: float = rng.randf_range(-1.0, 1.0)
		lp1 = lerpf(lp1, raw, lerpf(0.50, 0.16, u))
		lp2 = lerpf(lp2, lp1, 0.24)
		var wind_env: float = sin(minf(1.0, u * 1.15) * PI) * pow(1.0 - u, 0.85)
		var wind: float = (lp1 - lp2 * 0.65) * wind_env * 0.44
		var s: float = (chime * 0.42 + wind) * 0.56
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Pecah Postur (Stagger Break): retakan perisai/batu tajam + drop bass 190->72 Hz + resonansi logam 420 Hz.
func _synth_stagger_break() -> AudioStreamWAV:
	var dur: float = 0.34
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 972
	var lp1: float = 0.0
	var lp2: float = 0.0
	var ph_bass: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var raw: float = rng.randf_range(-1.0, 1.0)
		lp1 = lerpf(lp1, raw, lerpf(0.58, 0.12, u))
		lp2 = lerpf(lp2, lp1, 0.20)
		var burst: float = raw * exp(-t * 62.0) * 0.54 + (lp1 - lp2 * 0.55) * exp(-t * 22.0) * 0.48
		ph_bass += TAU * lerpf(190.0, 72.0, minf(1.0, u * 1.35)) / float(SAMPLE_RATE)
		var bass: float = tanh(sin(ph_bass) * 2.1) * minf(1.0, t / 0.005) * exp(-t * 10.5) * 0.62
		var metal: float = (
			sin(TAU * 420.0 * t) * 0.50
			+ sin(TAU * 735.0 * t) * 0.28 * exp(-t * 14.0)
			+ sin(TAU * 1120.0 * t) * 0.16 * exp(-t * 20.0)
		) * exp(-t * 10.0) * 0.42
		var s: float = (burst + bass + metal) * 0.48
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Reaksi Elemen (Elemental React): ledakan harmonik kord 520+780+1040 Hz + desis uap/kilau meluruh.
func _synth_elemental_react() -> AudioStreamWAV:
	var dur: float = 0.36
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 973
	var lp1: float = 0.0
	var ph_punch: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var atk: float = minf(1.0, t / 0.008)
		var chord: float = (
			sin(TAU * 520.0 * t) * 0.44
			+ sin(TAU * 780.0 * t) * 0.34
			+ sin(TAU * 1040.0 * t) * 0.26
			+ sin(TAU * 1560.0 * t) * 0.14 * exp(-t * 13.0)
		) * atk * exp(-t * 7.8) * 0.56
		ph_punch += TAU * lerpf(210.0, 88.0, minf(1.0, u * 1.6)) / float(SAMPLE_RATE)
		var punch: float = sin(ph_punch) * exp(-t * 19.0) * 0.34
		var raw: float = rng.randf_range(-1.0, 1.0)
		lp1 = lerpf(lp1, raw, lerpf(0.35, 0.12, u))
		var hiss_env: float = sin(minf(1.0, u * 1.25) * PI) * pow(1.0 - u, 1.05)
		var steam: float = (raw - lp1 * 0.68) * hiss_env * 0.46
		var sparkle: float = sin(TAU * (2080.0 + 420.0 * sin(t * 46.0)) * t) * exp(-t * 11.5) * 0.16
		var s: float = (chord + punch + steam + sparkle) * 0.48
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Tembakan Penembus (Piercing Shot): tarikan kencang + siulan angin 1400->520 Hz + noise angin tajam.
func _synth_piercing_shot() -> AudioStreamWAV:
	var dur: float = 0.28
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 974
	var lp1: float = 0.0
	var lp2: float = 0.0
	var ph_pull: float = 0.0
	var ph_whistle: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var raw: float = rng.randf_range(-1.0, 1.0)
		var pull: float = 0.0
		if t < 0.048:
			var up: float = t / 0.048
			ph_pull += TAU * lerpf(340.0, 620.0, up) / float(SAMPLE_RATE)
			pull = (sin(ph_pull) * 0.58 + sin(ph_pull * 2.02) * 0.24) * sin(up * PI) * 0.36
		var t_rel: float = maxf(0.0, t - 0.028)
		var rel_gate: float = 1.0 if t >= 0.028 else 0.0
		var snap: float = raw * exp(-t_rel * 135.0) * rel_gate * 0.30
		var ur: float = clampf(t_rel / maxf(0.01, dur - 0.028), 0.0, 1.0)
		ph_whistle += TAU * lerpf(1400.0, 520.0, ur) / float(SAMPLE_RATE)
		var whistle_env: float = minf(1.0, ur / 0.08) * exp(-t_rel * 9.5) * rel_gate
		var whistle: float = (sin(ph_whistle) * 0.46 + sin(ph_whistle * 1.5) * 0.16) * whistle_env
		lp1 = lerpf(lp1, raw, lerpf(0.72, 0.18, ur))
		lp2 = lerpf(lp2, lp1, 0.28)
		var air_env: float = sin(minf(1.0, ur * 1.2) * PI) * pow(1.0 - ur, 0.9) * rel_gate
		var air_cut: float = (lp1 - lp2 * 0.74) * air_env * 0.80
		var s: float = (pull + snap + whistle + air_cut) * 0.48
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Nova Arkan (Arcane Nova): gelombang cahaya kord emas 440+660+880+1320 Hz + sub-boom halus 110->55 Hz.
func _synth_arcane_nova() -> AudioStreamWAV:
	var dur: float = 0.42
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 975
	var lp1: float = 0.0
	var lp2: float = 0.0
	var ph_sub: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var swell: float = minf(1.0, t / 0.028) * exp(-t * 5.6)
		var shimmer_mod: float = 0.90 + 0.10 * sin(TAU * 9.0 * t)
		var chord: float = (
			sin(TAU * 440.0 * t) * 0.36
			+ sin(TAU * 660.0 * t) * 0.30
			+ sin(TAU * 880.0 * t) * 0.24
			+ sin(TAU * 1320.0 * t) * 0.18 * shimmer_mod
		) * swell * 0.62
		ph_sub += TAU * lerpf(110.0, 55.0, u) / float(SAMPLE_RATE)
		var sub_boom: float = tanh(sin(ph_sub) * 1.7) * minf(1.0, t / 0.012) * exp(-t * 7.2) * 0.56
		var raw: float = rng.randf_range(-1.0, 1.0)
		lp1 = lerpf(lp1, raw, lerpf(0.42, 0.10, u))
		lp2 = lerpf(lp2, lp1, 0.22)
		var aura_wash: float = (lp1 - lp2 * 0.60) * sin(minf(1.0, u * 1.1) * PI) * pow(1.0 - u, 0.8) * 0.30
		var s: float = (chord + sub_boom + aura_wash) * 0.46
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Tebasan Berat (Heavy Cleave): hempasan senjata berat + impact bass 140->42 Hz + derak logam & kerikil.
func _synth_heavy_cleave() -> AudioStreamWAV:
	var dur: float = 0.36
	var count: int = maxi(1, int(SAMPLE_RATE * dur))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 976
	var lp1: float = 0.0
	var lp2: float = 0.0
	var ph_sub: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var t: float = float(i) / float(SAMPLE_RATE)
		var raw: float = rng.randf_range(-1.0, 1.0)
		ph_sub += TAU * lerpf(140.0, 42.0, minf(1.0, u * 1.35)) / float(SAMPLE_RATE)
		var impact_bass: float = tanh(sin(ph_sub) * 2.35) * minf(1.0, t / 0.005) * exp(-t * 7.4) * 0.68
		var metal_crunch: float = (
			sin(TAU * 285.0 * t) * 0.44
			+ sin(TAU * 498.0 * t) * 0.30
			+ sin(TAU * 830.0 * t) * 0.20
		) * exp(-t * 15.0) * 0.40
		lp1 = lerpf(lp1, raw, lerpf(0.44, 0.07, u))
		lp2 = lerpf(lp2, lp1, 0.14)
		var cleave_air: float = (lp1 * 0.78 - lp2 * 0.28) * exp(-t * 7.0) * 0.54
		var crack: float = raw * exp(-t * 48.0) * 0.36
		var gravel: float = rng.randf_range(-0.62, 0.62) * (1.0 - u) if (t > 0.032 and rng.randf() < 0.024) else 0.0
		var s: float = (impact_bass + metal_crunch + cleave_air + crack + gravel) * 0.50
		var pcm: int = clampi(int(clampf(s, -1.0, 1.0) * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	return _pack_wav(bytes)


## Sintesis voice blip organik bergaya JRPG (6 arketipe x 3 variasi) dengan amplop halus tanpa klik.
func _synth_voice_blip(profile: StringName, variant: int = 0) -> AudioStreamWAV:
	var f0: float = 300.0
	var f1: float = 325.0
	var duration_sec: float = 0.044
	var amp: float = 0.20
	var overtone_ratio: float = 2.0
	var overtone_mix: float = 0.18
	var breath_amt: float = 0.0
	var v_shift: float = float(variant - 1) * 14.0
	match profile:
		&"talk_youth":
			f0 = 455.0 + v_shift * 1.4
			f1 = f0 + 48.0
			duration_sec = 0.042
			amp = 0.19
			overtone_ratio = 2.0
			overtone_mix = 0.22
		&"talk_warm":
			f0 = 385.0 + v_shift * 1.1
			f1 = f0 + 28.0
			duration_sec = 0.048
			amp = 0.19
			overtone_ratio = 2.0
			overtone_mix = 0.16
		&"talk_adult":
			f0 = 298.0 + v_shift
			f1 = f0 + 22.0
			duration_sec = 0.045
			amp = 0.20
			overtone_ratio = 2.0
			overtone_mix = 0.20
		&"talk_elder":
			f0 = 205.0 + v_shift * 0.7
			f1 = f0 - 12.0
			duration_sec = 0.056
			amp = 0.22
			overtone_ratio = 1.5
			overtone_mix = 0.24
			breath_amt = 0.05
		&"talk_guard":
			f0 = 182.0 + v_shift * 0.7
			f1 = f0 - 20.0
			duration_sec = 0.038
			amp = 0.23
			overtone_ratio = 2.0
			overtone_mix = 0.28
			breath_amt = 0.06
		&"talk_mystic":
			f0 = 595.0 + v_shift * 2.0
			f1 = f0 + 62.0
			duration_sec = 0.062
			amp = 0.18
			overtone_ratio = 1.5
			overtone_mix = 0.34
	var count: int = maxi(1, int(SAMPLE_RATE * duration_sec))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var phase: float = 0.0
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = abs(String(profile).hash()) + variant * 97
	var smooth_noise: float = 0.0
	for i: int in count:
		var t: float = float(i) / float(count)
		var freq: float = lerpf(f0, f1, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var attack: float = minf(1.0, t / 0.14)
		var decay: float = (1.0 - t) * (1.0 - t)
		var env: float = attack * decay
		var tone: float = sin(phase) * (1.0 - overtone_mix) + sin(phase * overtone_ratio) * overtone_mix
		if profile == &"talk_mystic":
			tone += sin(phase * 3.0) * 0.10
		if breath_amt > 0.0:
			smooth_noise = smooth_noise * 0.72 + rng.randf_range(-1.0, 1.0) * 0.28
			tone += smooth_noise * breath_amt
		var pcm: int = clampi(int(tone * env * amp * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	return wav


## Sintesis lonceng menara Akademi 2 nada hangat (C5 -> G4 dengan harmonik lembut).
func _synth_academy_bell() -> AudioStreamWAV:
	var duration_sec: float = 1.65
	var count: int = maxi(1, int(SAMPLE_RATE * duration_sec))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var split_i: int = int(SAMPLE_RATE * 0.68)
	for i: int in count:
		var t: float = float(i) / float(SAMPLE_RATE)
		var sample_val: float = 0.0
		# Dentang pertama: C5 (523.25 Hz) + overtone
		var env1: float = exp(-t * 2.8) * minf(1.0, t * 45.0)
		sample_val += (sin(TAU * 523.25 * t) * 0.62 + sin(TAU * 1046.5 * t) * 0.24 + sin(TAU * 1568.0 * t) * 0.10) * env1
		# Dentang kedua: G4 (392.0 Hz)
		if i >= split_i:
			var t2: float = float(i - split_i) / float(SAMPLE_RATE)
			var env2: float = exp(-t2 * 2.4) * minf(1.0, t2 * 45.0)
			sample_val += (sin(TAU * 392.0 * t2) * 0.65 + sin(TAU * 784.0 * t2) * 0.22 + sin(TAU * 1176.0 * t2) * 0.08) * env2
		var pcm: int = clampi(int(sample_val * 0.34 * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	return wav


func _synth_footstep(surface: StringName, variant: int = 0) -> AudioStreamWAV:
	var duration_sec: float = 0.11
	match surface:
		&"water":
			duration_sec = 0.165
		&"swamp":
			duration_sec = 0.15
		&"sand":
			duration_sec = 0.135
		&"grass":
			duration_sec = 0.12
		&"snow":
			duration_sec = 0.115
		&"wood":
			duration_sec = 0.098
		&"stone":
			duration_sec = 0.078
		&"leaves":
			duration_sec = 0.145
		&"pine":
			duration_sec = 0.125
	var count: int = maxi(1, int(SAMPLE_RATE * duration_sec))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = absi(surface.hash()) + variant * 997 + 17
	var phase: float = 0.0
	var phase2: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	var pitch_k: float = 0.94 if variant == 2 else (1.0 if variant == 0 else 1.08)
	for i: int in count:
		var t: float = float(i) / float(count)
		var env: float = pow(1.0 - t, 2.3) * minf(1.0, t * 26.0)
		var white: float = rng.randf_range(-1.0, 1.0)
		lp1 += (white - lp1) * 0.28
		lp2 += (lp1 - lp2) * 0.14
		var sample_val: float = 0.0
		match surface:
			&"grass":
				# Gesekan helai rumput pita menengah-tinggi yang ringan & lembut
				var rustle: float = (lp1 - lp2 * 0.72)
				var blade_env: float = pow(1.0 - t, 1.6) * minf(1.0, t * 14.0)
				phase += TAU * (96.0 * pitch_k) / float(SAMPLE_RATE)
				sample_val = (rustle * 0.92 + sin(phase) * 0.12 * (1.0 - t)) * blade_env / maxf(0.001, env)
			&"stone":
				# Ketukan sepatu tegas di batu/paving (klik mineral tajam + resonansi singkat)
				phase += TAU * lerpf(460.0, 195.0, t) * pitch_k / float(SAMPLE_RATE)
				phase2 += TAU * lerpf(1150.0, 520.0, t) * pitch_k / float(SAMPLE_RATE)
				var click: float = (white - lp1) * pow(1.0 - t, 6.2) * 0.85
				sample_val = sin(phase) * 0.42 + sin(phase2) * 0.30 * (1.0 - t) + click
			&"wood":
				# Resonansi papan kayu berongga hangat (jembatan / lantai tavern & rumah)
				phase += TAU * lerpf(185.0, 92.0, t) * pitch_k / float(SAMPLE_RATE)
				phase2 += TAU * lerpf(370.0, 190.0, t) * pitch_k / float(SAMPLE_RATE)
				var knock: float = (lp1 - lp2) * pow(1.0 - t, 4.2) * 0.38
				sample_val = sin(phase) * 0.74 + sin(phase2) * 0.32 * (1.0 - t) + knock
			&"snow":
				# Remasan salju renyah dua lapis (kompresi kristal es)
				var crunch_gate: float = 0.55 + 0.45 * sin(t * PI * 3.0)
				var crisp_hi: float = (white - lp1 * 0.75) * crunch_gate
				sample_val = crisp_hi * 0.72 + lp2 * 0.35
			&"water":
				# Cipratan air dangkal / genangan hujan (buih + tetes tinggi)
				phase += TAU * lerpf(420.0, 165.0, t) * pitch_k / float(SAMPLE_RATE)
				var splash: float = (lp1 - lp2 * 0.45) * (0.45 + 0.55 * sin(t * PI))
				sample_val = sin(phase) * 0.26 * (1.0 - t) + splash * 0.85
			&"swamp":
				# Langkah lumpur lembap (isapan frekuensi rendah + cipratan lembut)
				phase += TAU * lerpf(115.0, 240.0, t) * pitch_k / float(SAMPLE_RATE)
				sample_val = sin(phase) * 0.36 + lp1 * 0.56
			&"sand":
				# Geseran butiran pasir kering renyah (pita frekuensi tinggi + ayunan tumit-ujung)
				var grit: float = (white - lp1 * 0.82) * (0.60 + 0.40 * sin(t * PI * 2.0))
				sample_val = grit * 0.86 + (lp1 - lp2) * 0.34
			&"leaves":
				# Remasan daun gugur kering kres-kres (3 ledakan mikro pita tinggi + gesekan serat)
				var crinkle: float = 0.45 + 0.55 * absf(sin(t * PI * 4.5 + float(variant) * 0.7))
				var crisp_leaf: float = (white - lp1 * 0.78) * crinkle
				var body_leaf: float = (lp1 - lp2) * 0.55
				sample_val = crisp_leaf * 0.84 + body_leaf * 0.42
			&"pine":
				# Lapisan jarum pinus empuk di atas tanah gunung (desis halus + sedikit kerikil)
				var cushion: float = (lp1 - lp2 * 0.65) * 0.76
				var needle_tick: float = (white - lp1) * pow(1.0 - t, 3.2) * 0.46
				phase += TAU * (112.0 * pitch_k) / float(SAMPLE_RATE)
				sample_val = cushion + needle_tick + sin(phase) * 0.18 * (1.0 - t)
			_:
				# Tanah padat / jalan desa (dentuman lembut + taburan tanah)
				phase += TAU * lerpf(118.0, 56.0, t) * pitch_k / float(SAMPLE_RATE)
				sample_val = sin(phase) * 0.48 + lp1 * 0.58
		var amp: float = 0.20 if surface in [&"water", &"swamp"] else 0.24
		var pcm: int = clampi(int(sample_val * env * amp * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	return wav


## Sintesis bunyi semak / rumput / daun tersibak (fresh, dry, wet) tanpa berkas WAV eksternal.
func _synth_foliage_rustle(kind: StringName, variant: int = 0) -> AudioStreamWAV:
	var duration_sec: float = 0.22 if kind == &"dry" else 0.19
	var count: int = maxi(1, int(SAMPLE_RATE * duration_sec))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = absi(kind.hash()) + variant * 613 + 91
	var lp1: float = 0.0
	var lp2: float = 0.0
	var phase: float = 0.0
	for i: int in count:
		var t: float = float(i) / float(count)
		var env: float = sin(t * PI) * pow(1.0 - t, 0.75)
		var white: float = rng.randf_range(-1.0, 1.0)
		lp1 += (white - lp1) * (0.34 if kind == &"dry" else 0.24)
		lp2 += (lp1 - lp2) * 0.11
		var sample_val: float = 0.0
		if kind == &"dry":
			var crackle: float = 0.50 + 0.50 * absf(sin(t * PI * 5.0 + float(variant)))
			sample_val = ((white - lp1 * 0.72) * 0.72 + (lp1 - lp2) * 0.54) * crackle
		elif kind == &"wet":
			phase += TAU * lerpf(540.0, 290.0, t) / float(SAMPLE_RATE)
			var drop: float = sin(phase) * exp(-t * 12.0) * 0.28
			sample_val = (lp1 - lp2 * 0.55) * 0.85 + drop
		else:
			sample_val = (lp1 - lp2 * 0.68) * 0.92 + (white - lp1) * 0.22
		var pcm: int = clampi(int(sample_val * env * 0.22 * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	return wav


## Sintesis suara satwa mikro satu-tembakan (kepakan sayap burung, krok katak rawa, burung hantu malam).
func _synth_bio_oneshot(kind: StringName) -> AudioStreamWAV:
	var duration_sec: float = 0.28 if kind == &"wing_flap" else (0.32 if kind == &"frog_croak" else 0.52)
	var count: int = maxi(1, int(SAMPLE_RATE * duration_sec))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = absi(kind.hash()) + 409
	var lp1: float = 0.0
	var phase: float = 0.0
	for i: int in count:
		var t: float = float(i) / float(count)
		var sample_val: float = 0.0
		match kind:
			&"wing_flap":
				var white: float = rng.randf_range(-1.0, 1.0)
				lp1 += (white - lp1) * 0.22
				var flap_env: float = pow(absf(sin(t * PI * 3.0)), 1.6) * (1.0 - t * 0.55)
				sample_val = lp1 * flap_env * 0.82
			&"frog_croak":
				var ribbit: float = pow(absf(sin(t * PI * 2.0)), 1.4) * sin(t * PI)
				var f_hz: float = lerpf(195.0, 320.0, fmod(t * 2.0, 1.0))
				phase += TAU * f_hz / float(SAMPLE_RATE)
				sample_val = (sin(phase) * 0.65 + sin(phase * 2.0) * 0.28) * ribbit * 0.58
			_:
				# Burung hantu kejauhan lembut ("hu-huuu")
				var seg: float = 0.0
				if t < 0.24:
					seg = sin((t / 0.24) * PI) * 0.62
				elif t > 0.34 and t < 0.92:
					seg = sin(((t - 0.34) / 0.58) * PI) * 0.85
				var ohz: float = 415.0 if t < 0.28 else lerpf(390.0, 345.0, clampf((t - 0.34) / 0.58, 0.0, 1.0))
				phase += TAU * ohz / float(SAMPLE_RATE)
				sample_val = sin(phase) * seg * 0.42
		var pcm: int = clampi(int(sample_val * 0.26 * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	return wav


## Sintesis bunyi hantaman kapak ke batang kayu (resonansi kayu + retakan serat tajam 0,14 dtk).
func _synth_tree_chop(variant: int = 0) -> AudioStreamWAV:
	var duration_sec: float = 0.14
	var count: int = maxi(1, int(SAMPLE_RATE * duration_sec))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4401 + variant * 613
	var pitch_k: float = 0.94 if variant == 2 else (1.0 if variant == 0 else 1.08)
	var phase: float = 0.0
	var phase2: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i: int in count:
		var u: float = float(i) / float(count)
		var sec: float = float(i) / float(SAMPLE_RATE)
		var white: float = rng.randf_range(-1.0, 1.0)
		lp1 += (white - lp1) * 0.34
		lp2 += (lp1 - lp2) * 0.14
		var bend: float = minf(1.0, u * 1.45)
		phase += TAU * lerpf(190.0, 92.0, bend) * pitch_k / float(SAMPLE_RATE)
		phase2 += TAU * lerpf(380.0, 178.0, bend) * pitch_k / float(SAMPLE_RATE)
		var thump_env: float = pow(1.0 - u, 2.3) * minf(1.0, u * 42.0)
		var thump: float = (sin(phase) * 0.68 + sin(phase2) * 0.26) * thump_env
		var crack_env: float = exp(-sec * 185.0) if sec < 0.035 else 0.0
		var crack: float = (lp1 - lp2) * 0.95 * crack_env
		var sample_val: float = (thump + crack) * 0.42
		var pcm: int = clampi(int(sample_val * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	return wav


## Sintesis bunyi pohon tumbang (derit kayu pecah -> dentuman berat -> gemerisik daun).
func _synth_tree_fall() -> AudioStreamWAV:
	var duration_sec: float = 0.55
	var count: int = maxi(1, int(SAMPLE_RATE * duration_sec))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 8191
	var phase_creak: float = 0.0
	var phase_thud: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	for i: int in count:
		var sec: float = float(i) / float(SAMPLE_RATE)
		var white: float = rng.randf_range(-1.0, 1.0)
		lp1 += (white - lp1) * 0.28
		lp2 += (lp1 - lp2) * 0.12
		var sample_val: float = 0.0
		if sec <= 0.18:
			var cu: float = sec / 0.18
			var pulse: float = 0.5 + 0.5 * sin(cu * PI * 5.0)
			phase_creak += TAU * lerpf(155.0, 96.0, cu) / float(SAMPLE_RATE)
			var creak_env: float = sin(cu * PI) * 0.45
			sample_val += (sin(phase_creak) * 0.55 + (lp1 - lp2) * 0.55 * pulse) * creak_env
		if sec >= 0.17 and sec <= 0.42:
			var tu: float = (sec - 0.17) / 0.25
			phase_thud += TAU * lerpf(115.0, 44.0, minf(1.0, tu * 1.5)) / float(SAMPLE_RATE)
			var thud_env: float = pow(1.0 - tu, 2.0) * minf(1.0, tu * 32.0)
			sample_val += (sin(phase_thud) * 0.85 + lp2 * 0.35) * thud_env * 0.72
		if sec >= 0.21 and sec <= 0.54:
			var lu: float = (sec - 0.21) / 0.33
			var leaf_env: float = sin(lu * PI) * pow(1.0 - lu, 0.75) * 0.38
			sample_val += (lp1 - lp2 * 0.55) * leaf_env
		var pcm: int = clampi(int(sample_val * 0.44 * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	return wav


func _synth_ambience(profile: StringName) -> AudioStreamWAV:
	var duration_sec: float = 4.0
	var count: int = int(SAMPLE_RATE * duration_sec)
	var fade_len: int = 2205
	var total_gen: int = count + fade_len
	var buf: PackedFloat32Array = PackedFloat32Array()
	buf.resize(total_gen)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = absi(profile.hash()) + 1337
	var lp1: float = 0.0
	var lp2: float = 0.0
	var hp_prev: float = 0.0
	var crackle_env: float = 0.0
	var drop_env: float = 0.0

	for i: int in total_gen:
		var t: float = float(i) / float(SAMPLE_RATE)
		var cycle: float = fmod(t, duration_sec) / duration_sec
		var white: float = rng.randf_range(-1.0, 1.0)
		var swell: float = 0.76 + 0.16 * sin(TAU * cycle) + 0.08 * sin(TAU * 2.0 * cycle + 0.7)
		var sample_val: float = 0.0

		match profile:
			&"rain":
				# Hujan luar ruangan: filtered pink-like rain hiss + percikan halus non-sinus
				lp1 += (white - lp1) * 0.28
				lp2 += (lp1 - lp2) * 0.16
				var mid_rain: float = (lp1 - lp2 * 0.55)
				if rng.randf() < 0.0022:
					drop_env = rng.randf_range(0.18, 0.38)
				drop_env *= 0.96
				sample_val = mid_rain * (0.68 + 0.14 * sin(TAU * cycle)) + white * drop_env * 0.35
			&"indoor_rain":
				# Hujan teredam di atap kayu (heavy low-pass) + derak perapian hangat!
				lp1 += (white - lp1) * 0.055
				lp2 += (lp1 - lp2) * 0.045
				if rng.randf() < 0.00055:
					crackle_env = rng.randf_range(0.28, 0.62)
				crackle_env *= 0.91
				var crackle: float = (white - hp_prev) * crackle_env * 0.42
				hp_prev = white
				var hearth_hum: float = sin(TAU * 72.0 * t) * 0.04
				sample_val = lp2 * 1.65 * swell + crackle + hearth_hum
			&"indoor_hearth":
				# Ruangan rumah/penginapan hangat cerah: senyap lembut + bara perapian kayu
				lp1 += (white - lp1) * 0.038
				lp2 += (lp1 - lp2) * 0.032
				if rng.randf() < 0.00065:
					crackle_env = rng.randf_range(0.25, 0.58)
				crackle_env *= 0.90
				var crackle: float = (white - hp_prev) * crackle_env * 0.45
				hp_prev = white
				sample_val = lp2 * 0.62 + crackle + sin(TAU * 68.0 * t) * 0.035
			&"night":
				# Angin malam lembut + jangkrik berirama halus + samar suara burung hantu
				lp1 += (white - lp1) * 0.05
				lp2 += (lp1 - lp2) * 0.04
				var c_mod: float = fmod(t, 1.333)
				var cricket_gate: float = 0.0
				if c_mod < 0.36:
					cricket_gate = maxf(0.0, sin(TAU * 14.0 * c_mod))
				var cricket: float = sin(TAU * 3850.0 * t) * cricket_gate * 0.048
				var owl_t: float = fmod(t + 1.4, 4.0)
				var owl: float = 0.0
				if owl_t < 0.28:
					var op: float = owl_t / 0.28
					var o_env: float = sin(PI * op)
					owl = sin(TAU * lerpf(390.0, 315.0, op) * t) * o_env * 0.065
				sample_val = lp2 * 0.85 * swell + cricket + owl
			&"forest":
				# Desir dedaunan lembut + kicau burung alami singkat
				lp1 += (white - lp1) * 0.14
				lp2 += (lp1 - lp2) * 0.08
				var leaves: float = (lp1 - lp2 * 0.4) * swell
				var bt: float = fmod(t + 0.5, 2.0)
				var bird: float = 0.0
				if bt < 0.14:
					var bp: float = bt / 0.14
					var b_env: float = sin(PI * bp)
					bird = sin(TAU * (1520.0 + sin(bp * PI) * 420.0) * t) * b_env * 0.075
				sample_val = leaves * 0.58 + bird
			&"deepwood":
				# Rimba gelap lembap: desir kanopi rendah + gema kayu halus yang misterius
				lp1 += (white - lp1) * 0.085
				lp2 += (lp1 - lp2) * 0.045
				var hush: float = lp2 * 0.82 * swell + (lp1 - lp2) * 0.28
				var wood_tone: float = sin(TAU * lerpf(155.0, 128.0, 0.5 + 0.5 * sin(TAU * cycle)) * t) * 0.04
				sample_val = hush + wood_tone
			&"lake":
				# Ombak lembut tepian Danau Cermin + semilir air tenang
				lp1 += (white - lp1) * 0.13
				lp2 += (lp1 - lp2) * 0.055
				var lap: float = 0.52 + 0.48 * sin(TAU * cycle * 2.0)
				sample_val = lp2 * 0.78 * lap + (lp1 - lp2) * 0.30 * lap
			&"river", &"water":
				# Gemericik arus Sungai Senja mengalir deras dual-band
				lp1 += (white - lp1) * 0.22
				lp2 += (lp1 - lp2) * 0.08
				var stream_hi: float = (lp1 - lp2) * (0.74 + 0.24 * sin(TAU * 2.0 * cycle))
				sample_val = lp2 * 0.85 * swell + stream_hi * 0.48
			&"snow":
				# Angin dingin Puncak Beku berlapis (deru rendah + desis salju halus + kilau es tipis)
				lp1 += (white - lp1) * 0.16
				lp2 += (lp1 - lp2) * 0.055
				var howl: float = sin(TAU * lerpf(210.0, 295.0, 0.5 + 0.5 * sin(TAU * cycle)) * t) * 0.065 * swell
				var ice_t: float = fmod(t + 0.8, 2.0)
				var ice_glint: float = sin(TAU * 2349.3 * t) * exp(-ice_t * 16.0) * 0.032 if ice_t < 0.22 else 0.0
				sample_val = lp2 * 0.92 * swell + (lp1 - lp2) * 0.38 + howl + ice_glint
			&"meadow":
				# Semilir padang rumput cerah + kicau burung padang lembut
				lp1 += (white - lp1) * 0.11
				lp2 += (lp1 - lp2) * 0.055
				var breeze: float = (lp1 * 0.45 + lp2 * 0.55) * swell
				var lt: float = fmod(t + 0.3, 2.0)
				var lark: float = 0.0
				if lt < 0.16:
					var lp_p: float = lt / 0.16
					lark = sin(TAU * lerpf(1860.0, 2380.0, sin(lp_p * PI)) * t) * sin(PI * lp_p) * 0.055
				sample_val = breeze * 0.68 + lark
			&"flower_meadow":
				# Padang bunga hangat: angin ringan + dengung lebah sangat halus + kicau dua nada ceria
				lp1 += (white - lp1) * 0.10
				lp2 += (lp1 - lp2) * 0.05
				var bee_env: float = 0.5 + 0.5 * sin(TAU * cycle * 2.0 + 0.4)
				var bee: float = (sin(TAU * 148.0 * t) * 0.022 + sin(TAU * 296.0 * t) * 0.011) * bee_env
				var ft: float = fmod(t + 0.4, 2.0)
				var finch: float = 0.0
				if ft < 0.12:
					var fp: float = ft / 0.12
					finch = sin(TAU * lerpf(1980.0, 2460.0, fp) * t) * sin(PI * fp) * 0.050
				elif ft > 0.18 and ft < 0.29:
					var fp2: float = (ft - 0.18) / 0.11
					finch = sin(TAU * lerpf(2320.0, 1880.0, fp2) * t) * sin(PI * fp2) * 0.044
				sample_val = lp2 * 0.60 * swell + bee + finch
			&"autumn_woods":
				# Hutan gugur keemasan: desir dedaunan kering berbisik + kicau burung hutan sore yang teduh
				lp1 += (white - lp1) * 0.21
				lp2 += (lp1 - lp2) * 0.09
				var rustle_mod: float = 0.66 + 0.34 * sin(TAU * cycle * 2.0 + 1.1)
				var dry_leaves: float = (lp1 - lp2 * 0.62) * rustle_mod
				var at: float = fmod(t + 0.9, 4.0)
				var thrush: float = 0.0
				if at < 0.22:
					var ap: float = at / 0.22
					thrush = sin(TAU * lerpf(1460.0, 1120.0, ap) * t) * sin(PI * ap) * 0.056
				sample_val = lp2 * 0.52 * swell + dry_leaves * 0.44 + thrush
			&"pine_highlands":
				# Dataran tinggi pinus sejuk (0% salju/es): desau angin pegunungan menembus jarum pinus
				lp1 += (white - lp1) * 0.15
				lp2 += (lp1 - lp2) * 0.06
				var pine_gust: float = 0.64 + 0.36 * sin(TAU * cycle + 0.5)
				var sough: float = sin(TAU * lerpf(248.0, 325.0, 0.5 + 0.5 * sin(TAU * cycle)) * t) * 0.046 * pine_gust
				sample_val = lp2 * 0.78 * pine_gust + (lp1 - lp2) * 0.34 * swell + sough
			&"golden_steppe":
				# Sabana keemasan luas: hembusan angin lebar berombak + gesekan alang-alang + belalang siang
				lp1 += (white - lp1) * 0.19
				lp2 += (lp1 - lp2) * 0.07
				var gust: float = 0.58 + 0.30 * sin(TAU * cycle) + 0.12 * sin(TAU * cycle * 3.0 + 0.9)
				var reeds: float = (lp1 - lp2 * 0.52) * gust
				var gt: float = fmod(t + 0.6, 1.0)
				var cicada: float = 0.0
				if gt < 0.22:
					cicada = sin(TAU * 3120.0 * t) * maxf(0.0, sin(TAU * 18.0 * gt)) * 0.030
				sample_val = lp2 * 0.74 * gust + reeds * 0.40 + cicada
			&"coastal":
				# Pesisir teluk kelapa: debur ombak pantai lambat berirama + semilir garam + camar kejauhan
				lp1 += (white - lp1) * 0.23
				lp2 += (lp1 - lp2) * 0.065
				var surf: float = 0.36 + 0.64 * pow(0.5 + 0.5 * sin(TAU * cycle - 0.8), 1.6)
				var foam: float = (lp1 - lp2) * surf * 0.46
				var gt_c: float = fmod(t + 1.7, 4.0)
				var gull: float = 0.0
				if gt_c < 0.26:
					var gp: float = gt_c / 0.26
					gull = sin(TAU * lerpf(2120.0, 1460.0, gp) * t) * sin(PI * gp) * 0.036
				sample_val = lp2 * 0.86 * surf + foam + gull
			&"coastal_night":
				# Pesisir malam: debur ombak tenang + semilir garam malam (0 suara camar siang!)
				lp1 += (white - lp1) * 0.18
				lp2 += (lp1 - lp2) * 0.055
				var surf_n: float = 0.32 + 0.68 * pow(0.5 + 0.5 * sin(TAU * cycle - 0.6), 1.8)
				var cr_n: float = sin(TAU * 3650.0 * t) * (1.0 if fmod(t, 0.35) < 0.09 else 0.0) * 0.022
				sample_val = lp2 * 0.78 * surf_n + (lp1 - lp2) * surf_n * 0.28 + cr_n
			&"river_night":
				# Lembah sungai malam: gemericik arus lembut + jangkrik tepi sungai
				lp1 += (white - lp1) * 0.16
				lp2 += (lp1 - lp2) * 0.06
				var flow_n: float = 0.62 + 0.26 * sin(TAU * cycle * 2.0)
				var cr_r: float = sin(TAU * 3820.0 * t) * (1.0 if fmod(t + 0.12, 0.30) < 0.08 else 0.0) * 0.028
				sample_val = lp2 * 0.72 * flow_n + (lp1 - lp2) * 0.24 + cr_r
			&"wetland_night":
				# Rawa malam: semilir lembap + serangga malam + suara katak kejauhan halus
				lp1 += (white - lp1) * 0.08
				lp2 += (lp1 - lp2) * 0.045
				var cr_w: float = sin(TAU * 2950.0 * t) * (1.0 if fmod(t, 0.42) < 0.11 else 0.0) * 0.032
				var ft_w: float = fmod(t + 1.4, 4.0)
				var frog_w: float = sin(TAU * lerpf(210.0, 290.0, ft_w / 0.22) * t) * sin(PI * ft_w / 0.22) * 0.044 if ft_w < 0.22 else 0.0
				sample_val = lp2 * 0.64 * swell + cr_w + frog_w
			&"village":
				# Suasana Desa Lumina yang damai: angin hangat + kicau ringan pagi/siang
				lp1 += (white - lp1) * 0.10
				lp2 += (lp1 - lp2) * 0.05
				var vt: float = fmod(t + 1.1, 2.0)
				var chirp: float = sin(TAU * (1740.0 + sin(vt * 28.0) * 260.0) * t) * sin(PI * vt / 0.11) * 0.052 if vt < 0.11 else 0.0
				sample_val = lp2 * 0.64 * swell + chirp
			&"city":
				# Kota Lumina berbatu: hembusan lorong batu + gumaman jauh aktivitas distrik
				lp1 += (white - lp1) * 0.12
				lp2 += (lp1 - lp2) * 0.065
				var bustle: float = (lp1 - lp2 * 0.50) * (0.72 + 0.20 * sin(TAU * 2.0 * cycle))
				sample_val = lp2 * 0.66 * swell + bustle * 0.34
			&"indoor_temple":
				# Kuil Cahaya & Katedral: hening suci + dengung kristal harmonik lembut
				lp1 += (white - lp1) * 0.03
				lp2 += (lp1 - lp2) * 0.022
				var hum: float = (sin(TAU * 220.0 * t) * 0.035 + sin(TAU * 330.0 * t) * 0.020) * (0.82 + 0.18 * sin(TAU * cycle))
				sample_val = lp2 * 0.32 + hum
			&"swamp":
				lp1 += (white - lp1) * 0.09
				lp2 += (lp1 - lp2) * 0.05
				var insect_gate: float = 1.0 if fmod(t, 0.50) < 0.14 else 0.0
				var insect: float = sin(TAU * 2450.0 * t) * insect_gate * 0.042
				sample_val = lp2 * 0.72 * swell + insect
			&"cave":
				lp1 += (white - lp1) * 0.035
				lp2 += (lp1 - lp2) * 0.025
				var dt: float = fmod(t, 2.0)
				var drip: float = 0.0
				if dt < 0.07:
					var dp: float = dt / 0.07
					drip = sin(TAU * lerpf(1040.0, 260.0, dp) * t) * (1.0 - dp) * 0.14
				sample_val = lp2 * 0.65 + sin(TAU * 52.0 * t) * 0.05 + drip
			&"market":
				# Riuh halus pasar siang: gumaman lembut berpita rendah + denting koin/peti sesekali
				lp1 += (white - lp1) * 0.14
				lp2 += (lp1 - lp2) * 0.07
				var murmur: float = (lp1 - lp2 * 0.45) * (0.76 + 0.24 * sin(TAU * 3.0 * cycle))
				var coin_gate: float = 1.0 if fmod(t + 0.3, 1.5) < 0.018 else 0.0
				var chime: float = sin(TAU * 1680.0 * t) * coin_gate * 0.045
				sample_val = murmur * 0.80 + chime
			&"academy":
				# Semilir halaman kampus tenang + denting lonceng angin kaca sangat halus
				lp1 += (white - lp1) * 0.07
				lp2 += (lp1 - lp2) * 0.04
				var wind_chime_t: float = fmod(t + 0.5, 2.0)
				var wind_chime: float = sin(TAU * 1046.5 * t) * exp(-wind_chime_t * 14.0) * 0.045 if wind_chime_t < 0.28 else 0.0
				sample_val = lp2 * 0.62 * swell + wind_chime
			&"indoor":
				lp1 += (white - lp1) * 0.03
				lp2 += (lp1 - lp2) * 0.025
				sample_val = lp2 * 0.36
			&"house":
				lp1 += (white - lp1) * 0.045
				lp2 += (lp1 - lp2) * 0.035
				var clink: float = sin(TAU * 1340.0 * t) * 0.06 if fmod(t + 0.7, 2.0) < 0.02 else 0.0
				sample_val = lp2 * 0.55 + clink
			_:
				lp1 += (white - lp1) * 0.11
				lp2 += (lp1 - lp2) * 0.06
				sample_val = lp2 * 0.78 * swell
		buf[i] = sample_val

	# Crossfade mulus ujung loop agar tidak ada bunyi klik saat berulang
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	for i: int in count:
		var s: float = buf[i]
		if i < fade_len:
			var k: float = float(i) / float(fade_len)
			s = lerpf(buf[count + i], buf[i], k)
		var pcm: int = clampi(int(s * 0.22 * 32767.0), -32767, 32767)
		bytes[i * 2] = pcm & 0xFF
		bytes[i * 2 + 1] = (pcm >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = count
	wav.data = bytes
	return wav


func house_interior_stream() -> AudioStream:
	if not _ambience_bank.has(&"house"):
		_ambience_bank[&"house"] = _synth_ambience(&"house")
	return _ambience_bank[&"house"] as AudioStream


func play_bgm_id(bgm_id: StringName, fade: float = DEFAULT_FADE) -> void:
	_manual_battle_bgm = bgm_id == &"battle"
	if _manual_battle_bgm:
		_in_breathing_rest = false
		_breath_timer = 0.0
	if BGM_FILES.has(bgm_id):
		play_music(get_bgm_stream(bgm_id), fade)
	else:
		play_music(_current_region_bgm, fade)
	_poll_music_director(0.0)


func play_music(stream: AudioStream, fade: float = DEFAULT_FADE, from_position: float = 0.0) -> void:
	if stream == null:
		stop_music(fade)
		return
	if _active.playing and _active.stream == stream:
		return
	var incoming: AudioStreamPlayer = _music_b if _active == _music_a else _music_a
	var outgoing: AudioStreamPlayer = _active
	incoming.stream = stream
	incoming.pitch_scale = 1.0
	incoming.volume_db = -80.0
	if AudioServer.get_driver_name() != "Dummy":
		incoming.play(from_position)
	_active = incoming
	_crossfade(outgoing, incoming, fade)


func stop_music(fade: float = DEFAULT_FADE) -> void:
	_kill_tween()
	if _active == null:
		return
	if fade <= 0.001 or not is_inside_tree():
		_active.volume_db = -80.0
		_active.stop()
		return
	_music_tween = create_tween()
	_music_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_music_tween.set_ignore_time_scale(true)
	_music_tween.tween_property(_active, "volume_db", -80.0, fade)
	_music_tween.tween_callback(_active.stop)


func push_music(stream: AudioStream, fade: float = 0.3) -> void:
	_music_stack.push_back({
		"stream": _active.stream,
		"position": _active.get_playback_position() if _active.playing else 0.0,
	})
	play_music(stream, fade)


func pop_music(fade: float = DEFAULT_FADE) -> void:
	if _music_stack.is_empty():
		return
	var prev: Dictionary = _music_stack.pop_back()
	var prev_stream: AudioStream = prev.get("stream", null)
	var prev_pos: float = float(prev.get("position", 0.0))
	play_music(prev_stream, fade, prev_pos)


func _crossfade(outgoing: AudioStreamPlayer, incoming: AudioStreamPlayer, fade: float) -> void:
	_kill_tween()
	var track_target_db: float = 0.0 if _music_amp_fx != null else _duck_offset_db
	if fade <= 0.001 or not is_inside_tree():
		incoming.volume_db = track_target_db
		if outgoing != null:
			outgoing.volume_db = -80.0
			outgoing.stop()
		return
	_music_tween = create_tween().set_parallel(true)
	_music_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_music_tween.set_ignore_time_scale(true)
	_music_tween.tween_property(incoming, "volume_db", track_target_db, fade)
	if outgoing != null and outgoing.playing:
		_music_tween.tween_property(outgoing, "volume_db", -80.0, fade)
	_music_tween.chain().tween_callback(_on_crossfade_finished.bind(outgoing))


func _on_crossfade_finished(outgoing: AudioStreamPlayer) -> void:
	if outgoing != null:
		outgoing.stop()
	if _active != null:
		_active.volume_db = 0.0 if _music_amp_fx != null else _duck_offset_db


func _kill_tween() -> void:
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()


func _kill_duck_tween() -> void:
	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()


func is_music_ducked() -> bool:
	return _music_ducked


func get_duck_offset_db() -> float:
	return _duck_offset_db


func is_crossfade_active() -> bool:
	return _music_tween != null and _music_tween.is_valid() and _music_tween.is_running()


func music_target_db() -> float:
	return MUSIC_DUCK_DB if _music_ducked else 0.0


func _set_duck_offset_db(offset_db: float) -> void:
	_duck_offset_db = offset_db
	if _music_amp_fx != null:
		_music_amp_fx.volume_db = _dyn_current_db + _duck_offset_db
	elif _active != null and not is_crossfade_active():
		_active.volume_db = _duck_offset_db


func set_music_duck(ducked: bool, fade: float = 0.22) -> void:
	var target_db: float = MUSIC_DUCK_DB if ducked else 0.0
	if _music_ducked == ducked:
		if fade <= 0.001 and not is_equal_approx(_duck_offset_db, target_db):
			_kill_duck_tween()
			_set_duck_offset_db(target_db)
		return
	_music_ducked = ducked
	_poll_music_director(0.0)
	_kill_duck_tween()
	if fade <= 0.001 or not is_inside_tree():
		_set_duck_offset_db(target_db)
		return
	_duck_tween = create_tween()
	_duck_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_duck_tween.set_ignore_time_scale(true)
	_duck_tween.tween_method(_set_duck_offset_db, _duck_offset_db, target_db, fade).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _refresh_ambience() -> void:
	var next_id: StringName = _ambience_id_for_world()
	if next_id == _current_ambience_id:
		return
	if not _ambience_bank.has(next_id):
		_ambience_bank[next_id] = _synth_ambience(next_id)
	_current_ambience_id = next_id
	var incoming: AudioStreamPlayer = _ambience_b if _active_ambience == _ambience_a else _ambience_a
	var outgoing: AudioStreamPlayer = _active_ambience
	incoming.stream = _ambience_bank[next_id] as AudioStream
	incoming.volume_db = -80.0
	if AudioServer.get_driver_name() != "Dummy":
		incoming.play()
	_active_ambience = incoming
	_kill_ambience_tween()
	if not is_inside_tree():
		incoming.volume_db = -13.0
		if outgoing != null:
			outgoing.volume_db = -80.0
			outgoing.stop()
		return
	_ambience_tween = create_tween().set_parallel(true)
	_ambience_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_ambience_tween.set_ignore_time_scale(true)
	_ambience_tween.tween_property(incoming, "volume_db", -13.0, AMBIENCE_FADE)
	if outgoing != null and outgoing.playing:
		_ambience_tween.tween_property(outgoing, "volume_db", -80.0, AMBIENCE_FADE)
		_ambience_tween.chain().tween_callback(outgoing.stop)


func get_wild_biome() -> StringName:
	return _wild_biome


## Sinkronkan ambien alam & BGM jelajah saat pemain menjelajah bioma terbuka di luar scene wilayah.
func set_wild_biome(biome_id: StringName) -> void:
	if biome_id == _wild_biome:
		return
	_wild_biome = biome_id
	_refresh_ambience()
	if biome_id == &"":
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and (gs.is_indoor or gs.is_dark_cave):
		return
	if _title_bgm_active or _boss_bgm_active or _open_world_combat_active or _manual_battle_bgm:
		return
	var next_bgm_id: StringName = WILD_BIOME_BGM.get(biome_id, &"exploration") as StringName
	if next_bgm_id != _current_region_bgm_id:
		_current_region_bgm_id = next_bgm_id
		_current_region_bgm = get_bgm_stream(next_bgm_id)
		play_music(_current_region_bgm, 2.0)


func _ambience_id_for_world() -> StringName:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return &"meadow"
	var is_raining: bool = WeatherOverlay.ref != null and WeatherOverlay.ref.is_raining_active()
	if _wild_biome != &"" and not gs.is_indoor and not gs.is_dark_cave and not is_raining:
		return ambience_id_for_wild_biome(_wild_biome, gs.world_hour)
	return ambience_id_for_map(gs.current_map, gs.world_hour, is_raining, gs.is_market_day(), gs.is_indoor, gs.is_dark_cave)


## Menentukan profil ambien untuk bioma alam terbuka (siang = khas bioma; malam = jangkrik atau versi malam perairan).
static func ambience_id_for_wild_biome(biome_id: StringName, world_hour: float) -> StringName:
	if WorldMicroclimate.is_night_ambience_hour(world_hour):
		match biome_id:
			&"coastal":
				return &"coastal_night"
			&"river_valley":
				return &"river_night"
			&"wetland":
				return &"wetland_night"
			_:
				return &"night"
	return WILD_BIOME_AMBIENCE.get(biome_id, &"meadow") as StringName


## Menentukan profil ambien bioma secara deterministik untuk setiap peta (T6).
static func ambience_id_for_map(
	map_path: String,
	world_hour: float,
	is_raining: bool,
	is_market_day: bool = false,
	is_indoor_flag: bool = false,
	is_dark_cave_flag: bool = false
) -> StringName:
	var map_file: String = map_path.get_file().get_basename().to_lower()
	if is_dark_cave_flag or map_file == "cave":
		return &"cave"
	var indoor_now: bool = is_indoor_flag or map_path.contains("/interiors/")
	if indoor_now:
		if is_raining:
			return &"indoor_rain"
		if map_file in ["temple", "cathedral_hall"]:
			return &"indoor_temple"
		if map_file in ["home", "home_gallery", "inn", "kinn", "linahome", "elderhome", "clinic_kitchen"]:
			return &"indoor_hearth"
		return &"indoor"
	var rid: StringName = WorldLayout.id_from_path(map_path)
	if rid == &"" and not map_file.is_empty():
		rid = StringName(map_file)
	if rid == &"snow":
		return &"snow"
	if is_raining:
		return &"rain"
	if rid == &"swamp":
		return &"swamp"
	var h: float = fposmod(world_hour, 24.0)
	if h >= 19.5 or h < 5.0:
		return &"night"
	if (rid == &"kpasar" or (rid == &"village" and is_market_day)) and h >= 6.5 and h < 19.5:
		return &"market"
	if rid == &"kakademi" and h >= 6.0 and h < 19.5:
		return &"academy"
	if rid in [&"village", &"desa_pertanian", &"desa_rempah", &"desa_ternak"]:
		return &"village"
	if rid in [&"kgate", &"kpasar", &"kpermukiman", &"kakademi", &"kbawah", &"ibu_kota"]:
		return &"city"
	if rid in [&"lake", &"desa_pesisir"]:
		return &"lake"
	if rid == &"river":
		return &"river"
	if rid == &"deepwood":
		return &"deepwood"
	if rid == &"forest":
		return &"forest"
	return &"meadow"


func _kill_ambience_tween() -> void:
	if _ambience_tween != null and _ambience_tween.is_valid():
		_ambience_tween.kill()


func play_sfx(stream: AudioStream, bus: StringName = &"SFX", volume_db: float = 0.0, pitch_scale: float = 1.0) -> void:
	if stream == null or _sfx_pool.is_empty():
		return
	var p: AudioStreamPlayer = _sfx_pool[_sfx_next]
	_sfx_next = (_sfx_next + 1) % _sfx_pool.size()
	p.stop()
	p.stream = stream
	p.bus = bus
	p.volume_db = volume_db
	p.pitch_scale = clampf(pitch_scale, 0.5, 2.0)
	if AudioServer.get_driver_name() != "Dummy":
		p.play()


func play_sfx_id(sfx_id: StringName, bus: StringName = &"SFX", volume_db: float = -6.0, pitch_scale: float = 1.0) -> void:
	if sfx_id == &"level_up" or sfx_id == &"chest":
		trigger_fanfare_duck(0.95, -3.8)
	if _sfx_bank.has(sfx_id):
		var stream: AudioStream = _sfx_bank[sfx_id]
		play_sfx(stream, bus, volume_db, pitch_scale)


func get_voice_profiles() -> Array[StringName]:
	return VOICE_PROFILES.duplicate()


func play_talk_blip(profile: StringName = &"talk_adult", volume_db: float = -12.0) -> void:
	var key: StringName = profile if _sfx_bank.has(profile) else &"talk_adult"
	play_sfx_id(key, &"UI", volume_db)


func play_footstep(surface: StringName, is_running: bool = false, biome: StringName = &"") -> void:
	var normalized: StringName = surface
	if biome == &"autumn_woods" and normalized in [&"grass", &"dirt"]:
		normalized = &"leaves"
	elif biome == &"pine_highlands" and normalized == &"grass":
		normalized = &"pine"
	elif biome == &"wetland" and normalized == &"grass":
		normalized = &"swamp"
	if normalized not in [&"dirt", &"grass", &"stone", &"water", &"sand", &"snow", &"wood", &"swamp", &"leaves", &"pine"]:
		normalized = &"dirt"
	play_sfx_id(StringName("step_%s" % normalized), &"SFX", -10.5 if is_running else -13.5, 1.0)


func play_footstep_pitched(surface: StringName, pitch: float = 1.0, volume_db: float = -12.0) -> void:
	var normalized: StringName = surface
	if normalized not in [&"dirt", &"grass", &"stone", &"water", &"sand", &"snow", &"wood", &"swamp"]:
		normalized = &"dirt"
	play_sfx_id(StringName("step_%s" % normalized), &"SFX", volume_db, pitch)


func play_ui(stream: AudioStream) -> void:
	play_sfx(stream, &"UI")


func play_ui_id(sfx_id: StringName) -> void:
	play_sfx_id(sfx_id, &"UI", -8.0)


func set_sfx_volume(linear: float) -> void:
	set_bus_volume(&"SFX", linear)
	set_bus_volume(&"UI", linear)
	set_bus_volume(&"Ambience", linear)


func _apply_single_bus_volume(bus_name: StringName, clamped: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		push_warning("AudioService: bus '%s' not found" % bus_name)
		return
	if clamped <= 0.001:
		AudioServer.set_bus_mute(idx, true)
		AudioServer.set_bus_volume_db(idx, -80.0)
		return
	var gain_sq: float = clamped * clamped
	AudioServer.set_bus_mute(idx, false)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(gain_sq, 0.0001)))


func set_bus_volume(bus_name: StringName, linear: float) -> void:
	var clamped: float = clampf(linear, 0.0, 1.0)
	_apply_single_bus_volume(bus_name, clamped)
	if bus_name == &"SFX":
		_apply_single_bus_volume(&"UI", clamped)


# =========================================================================
# ADAPTIVE MUSIC DIRECTOR (DINAMIKA KOMPOSISI ALA GENSHIN IMPACT)
# =========================================================================

func get_music_mood() -> StringName:
	return _music_mood


func get_dynamic_music_db() -> float:
	return _dyn_current_db


func get_dynamic_music_cutoff_hz() -> float:
	return _dyn_current_cutoff


func get_dynamic_ambience_db() -> float:
	return _dyn_current_amb_db


func is_in_breathing_rest() -> bool:
	return _in_breathing_rest


func is_open_world_combat_music_active() -> bool:
	return _open_world_combat_active


func trigger_fanfare_duck(duration: float = 0.95, dip_db: float = -3.8) -> void:
	_fanfare_duck_t = maxf(_fanfare_duck_t, maxf(0.15, duration))
	_fanfare_duck_db = minf(_fanfare_duck_db, clampf(dip_db, -12.0, 0.0))


func _setup_dynamic_bus_effects() -> void:
	var m_idx: int = AudioServer.get_bus_index(&"Music")
	if m_idx != -1:
		_music_lpf_fx = AudioEffectLowPassFilter.new()
		_music_lpf_fx.cutoff_hz = LPF_OPEN_HZ
		_music_lpf_fx.resonance = 0.5
		AudioServer.add_bus_effect(m_idx, _music_lpf_fx)
		_music_amp_fx = AudioEffectAmplify.new()
		_music_amp_fx.volume_db = 0.0
		AudioServer.add_bus_effect(m_idx, _music_amp_fx)
	var a_idx: int = AudioServer.get_bus_index(&"Ambience")
	if a_idx != -1:
		_amb_amp_fx = AudioEffectAmplify.new()
		_amb_amp_fx.volume_db = 0.0
		AudioServer.add_bus_effect(a_idx, _amb_amp_fx)


func _teardown_dynamic_bus_effects() -> void:
	var m_idx: int = AudioServer.get_bus_index(&"Music")
	if m_idx != -1:
		for i: int in range(AudioServer.get_bus_effect_count(m_idx) - 1, -1, -1):
			var fx: AudioEffect = AudioServer.get_bus_effect(m_idx, i)
			if fx == _music_amp_fx or fx == _music_lpf_fx:
				AudioServer.remove_bus_effect(m_idx, i)
	var a_idx: int = AudioServer.get_bus_index(&"Ambience")
	if a_idx != -1:
		for i: int in range(AudioServer.get_bus_effect_count(a_idx) - 1, -1, -1):
			if AudioServer.get_bus_effect(a_idx, i) == _amb_amp_fx:
				AudioServer.remove_bus_effect(a_idx, i)
	_music_lpf_fx = null
	_music_amp_fx = null
	_amb_amp_fx = null


static func _time_band_for_hour(world_hour: float) -> int:
	var h: float = fposmod(world_hour, 24.0)
	if h >= 19.5 or h < 5.0:
		return 3 # Malam & dini hari
	if h >= 16.5:
		return 2 # Senja / Golden Hour
	if h >= 10.5:
		return 1 # Siang cerah
	return 0 # Pagi / Fajar


func _count_active_engaging_enemies(player: Node2D) -> int:
	if player == null or not is_instance_valid(player) or get_tree() == null:
		return 0
	var count: int = 0
	var ppos: Vector2 = player.global_position
	for n: Node in get_tree().get_nodes_in_group(&"enemies"):
		if not (n is EnemyBase) or not is_instance_valid(n):
			continue
		var eb: EnemyBase = n as EnemyBase
		if eb.hp <= 0 or not eb.is_visible_in_tree():
			continue
		if eb.global_position.distance_squared_to(ppos) > COMBAT_ENGAGE_RADIUS_SQ:
			continue
		if eb.state_machine != null:
			var sname: StringName = eb.state_machine.current_state_name()
			if sname in [&"Chase", &"Windup", &"Attack", &"Recover", &"Hurt"]:
				count += 1
	return count


func _exploration_phrase_durations(bgm_id: StringName, is_night: bool, is_rain: bool, is_dark_cave: bool) -> Vector2:
	# x = durasi main musik tenang (dtk), y = durasi jeda hening bernapas (dtk) ala Genshin Impact
	var play_sec: float = 78.0
	var rest_sec: float = 20.0
	if bgm_id in [&"village", &"city", &"academy"]:
		play_sec = 95.0
		rest_sec = 15.0
	elif is_dark_cave or bgm_id in [&"deepwood", &"swamp", &"snow", &"indoor"]:
		play_sec = 64.0
		rest_sec = 25.0
	if is_night or is_rain:
		play_sec = minf(play_sec, 68.0)
		rest_sec += 5.0
	return Vector2(play_sec, rest_sec)


## Fungsi komposisi murni: menentukan target dB musik, LowPass cutoff, dB ambien, pitch, & kelancaran transisi.
static func compute_music_dynamics(params: Dictionary) -> Dictionary:
	var is_title: bool = bool(params.get("is_title", false))
	var is_paused: bool = bool(params.get("is_paused", false))
	var is_dialogue: bool = bool(params.get("is_dialogue", false))
	var is_boss: bool = bool(params.get("is_boss", false))
	var is_boss_p2: bool = bool(params.get("is_boss_phase2", false))
	var is_combat: bool = bool(params.get("is_combat", false))
	var combat_count: int = int(params.get("combat_count", 0))
	var low_hp: bool = bool(params.get("low_hp", false))
	var is_rest: bool = bool(params.get("is_breathing_rest", false))
	var region_bgm_id: StringName = params.get("region_bgm_id", &"village") as StringName
	var world_hour: float = float(params.get("world_hour", 12.0))
	var is_rain: bool = bool(params.get("is_rain", false))
	var is_indoor: bool = bool(params.get("is_indoor", false))
	var is_dark_cave: bool = bool(params.get("is_dark_cave", false))
	var arrival_ratio: float = clampf(float(params.get("arrival_ratio", 0.0)), 0.0, 1.0)
	var is_still_idle: bool = bool(params.get("is_still_idle", false))
	var fanfare_db: float = float(params.get("fanfare_db", 0.0))

	var mood: StringName = &"explore_wild"
	var music_db: float = -5.2
	var cutoff_hz: float = LPF_OPEN_HZ
	var amb_db: float = 0.0
	var pitch: float = 1.0
	var smooth_tau: float = 0.9

	if is_title:
		mood = &"title"
		music_db = -1.5
		cutoff_hz = LPF_OPEN_HZ
		amb_db = -12.0
		smooth_tau = 0.65
	elif is_boss:
		if is_boss_p2:
			mood = &"boss_phase2"
			music_db = 0.0
			amb_db = -10.0
			pitch = 1.025
			smooth_tau = 0.45
		else:
			mood = &"boss_phase1"
			music_db = -1.0
			amb_db = -8.0
			smooth_tau = 0.40
		cutoff_hz = LPF_OPEN_HZ
	elif is_combat or region_bgm_id == &"battle":
		if combat_count >= 2 or low_hp:
			mood = &"combat_intense"
			music_db = -0.8
			amb_db = -7.0
		else:
			mood = &"combat"
			music_db = -1.8
			amb_db = -5.5
		cutoff_hz = LPF_OPEN_HZ
		smooth_tau = 0.35
	elif is_rest:
		mood = &"breathing_rest"
		music_db = BREATHING_SILENCE_DB
		cutoff_hz = 3200.0
		amb_db = 2.5
		smooth_tau = 1.45
	else:
		# Eksplorasi damai: komposisi organik berdasarkan lokasi, waktu hari, cuaca, kedatangan, & keheningan!
		var tband: int = _time_band_for_hour(world_hour)
		if is_dark_cave:
			mood = &"cave_mystery"
			music_db = -8.5
			cutoff_hz = 4600.0
			amb_db = 2.0
			smooth_tau = 1.15
		elif is_indoor:
			mood = &"indoor"
			music_db = -7.2
			cutoff_hz = 7200.0
			amb_db = 0.5
			smooth_tau = 0.90
		elif tband == 3:
			mood = &"night"
			music_db = -9.2
			cutoff_hz = 4800.0
			amb_db = 2.4
			smooth_tau = 1.40
		elif tband == 2:
			mood = &"sunset"
			music_db = -6.5
			cutoff_hz = 10500.0
			amb_db = 1.0
			smooth_tau = 1.25
		elif region_bgm_id in [&"village", &"city", &"academy"]:
			mood = &"explore_town"
			music_db = -4.0
			cutoff_hz = 18500.0
			amb_db = -1.0
			smooth_tau = 1.05
		else:
			mood = &"explore_wild"
			music_db = -5.2
			cutoff_hz = 18500.0
			amb_db = 0.5
			smooth_tau = 1.05

		if region_bgm_id in [&"deepwood", &"swamp"] and not is_dark_cave and not is_indoor:
			music_db -= 2.0
			cutoff_hz = minf(cutoff_hz, 6800.0)
			amb_db += 1.2
		if is_rain and not is_indoor and not is_dark_cave:
			mood = &"rain"
			music_db -= 2.4
			cutoff_hz = minf(cutoff_hz, 5800.0)
			amb_db += 2.5
		if arrival_ratio > 0.01 and not is_dark_cave:
			# Region Discovery Swell ala Genshin: musik mengembang hangat sesaat saat menginjak wilayah baru!
			music_db = minf(music_db + 1.6 * arrival_ratio, -1.5)
			cutoff_hz = lerpf(cutoff_hz, LPF_OPEN_HZ, arrival_ratio * 0.65)
			if mood in [&"explore_town", &"explore_wild"]:
				mood = &"region_arrival"
		elif is_still_idle and not is_indoor:
			# Pemain diam menikmati pemandangan > 15 dtk: musik melandai memberi ruang ke suara alam
			mood = &"stillness"
			music_db -= 2.2
			cutoff_hz = minf(cutoff_hz, 6500.0)
			amb_db += 1.5
			smooth_tau = 1.60

	# Lapisan overlay: Menu Jeda / Modal (muffled khas Genshin!) & Dialog NPC & Fanfare Hadiah
	if is_paused and not is_title:
		mood = &"paused"
		if music_db > BREATHING_SILENCE_DB + 6.0:
			music_db = minf(music_db - 4.5, -9.5)
		cutoff_hz = minf(cutoff_hz, 2400.0)
		amb_db = minf(amb_db, -5.0)
		pitch = 1.0
		smooth_tau = 0.18
	elif is_dialogue and not is_title:
		mood = &"dialogue"
		cutoff_hz = minf(cutoff_hz, 3600.0)
		amb_db = minf(amb_db, -3.5)
		smooth_tau = 0.22

	if fanfare_db < -0.05 and music_db > BREATHING_SILENCE_DB + 6.0:
		music_db += fanfare_db
		smooth_tau = minf(smooth_tau, 0.14)

	return {
		"mood": mood,
		"music_db": clampf(music_db, BREATHING_SILENCE_DB, 0.5),
		"cutoff_hz": clampf(cutoff_hz, 1800.0, LPF_OPEN_HZ),
		"ambience_db": clampf(amb_db, -14.0, 4.0),
		"pitch": clampf(pitch, 0.95, 1.06),
		"smooth_tau": clampf(smooth_tau, 0.12, 2.0),
	}


func _poll_music_director(step_sec: float) -> void:
	var gs: GameStateStore = GameStateStore.ref
	var tree_paused: bool = get_tree() != null and get_tree().paused
	var world_hour: float = gs.world_hour if gs != null else 12.0
	var is_indoor: bool = gs.is_indoor if gs != null else false
	var is_dark_cave: bool = gs.is_dark_cave if gs != null else false
	var is_rain: bool = WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"rain"
	var low_hp: bool = gs != null and gs.max_hp > 0 and (float(gs.hp) / float(gs.max_hp)) <= 0.30

	var player: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	if not tree_paused and not _title_bgm_active and player != null and is_instance_valid(player):
		if _last_player_pos_valid and player.global_position.distance_squared_to(_last_player_pos) <= 4.0:
			_player_idle_t = minf(_player_idle_t + step_sec, IDLE_STILLNESS_SEC + 5.0)
		else:
			_player_idle_t = 0.0
		_last_player_pos = player.global_position
		_last_player_pos_valid = true
	elif tree_paused:
		pass
	else:
		_player_idle_t = 0.0

	# 1. Deteksi pertempuran dunia terbuka otomatis -> crossfade cepat ke `bgm_battle.mp3` (kecuali saat Boss/Title/Indoor!)
	if not tree_paused and not _title_bgm_active and not is_indoor:
		var valid_player: Node2D = player if (player != null and is_instance_valid(player)) else null
		_combat_enemy_count = _count_active_engaging_enemies(valid_player)
		if not _boss_bgm_active and _current_region_bgm_id != &"battle":
			if _combat_enemy_count > 0:
				_combat_calm_timer = 0.0
				if not _open_world_combat_active:
					_open_world_combat_active = true
					var was_resting: bool = _in_breathing_rest
					_in_breathing_rest = false
					_breath_timer = 0.0
					_region_arrival_t = 0.0
					if was_resting:
						_dyn_current_db = maxf(_dyn_current_db, -10.0)
						_dyn_current_cutoff = LPF_OPEN_HZ
						_apply_dynamic_bus_values(false)
					play_music(BGM_BATTLE, 0.45)
			elif _open_world_combat_active:
				_combat_calm_timer += step_sec
				if _combat_calm_timer >= COMBAT_EXIT_HOLD_SEC:
					_open_world_combat_active = false
					_combat_calm_timer = 0.0
					# Pasca-tempur ala Genshin: meluruh lembut ke jeda napas 5,5 dtk sebelum musik wilayah kembali!
					_in_breathing_rest = true
					_breath_timer = 0.0
					_breath_rest_target = POST_COMBAT_BREATH_SEC
					play_music(_current_region_bgm, 2.2)
	else:
		_combat_enemy_count = 0

	# 2. Siklus napas eksplorasi damai (main 64-95 dtk -> hening alami 15-30 dtk -> mengembang kembali)
	var in_calm_explore: bool = (
		not tree_paused
		and not _title_bgm_active
		and not _boss_bgm_active
		and not _open_world_combat_active
		and not _manual_battle_bgm
		and not _music_ducked
		and _current_region_bgm_id != &"battle"
	)
	if in_calm_explore and step_sec > 0.0:
		var is_night_now: bool = _time_band_for_hour(world_hour) == 3
		var dur: Vector2 = _exploration_phrase_durations(_current_region_bgm_id, is_night_now, is_rain, is_dark_cave)
		_breath_timer += step_sec
		if _in_breathing_rest:
			if _breath_timer >= _breath_rest_target:
				_in_breathing_rest = false
				_breath_timer = 0.0
		else:
			if _breath_timer >= dur.x:
				_in_breathing_rest = true
				_breath_timer = 0.0
				_breath_rest_target = dur.y

	var arrival_ratio: float = clampf(_region_arrival_t / REGION_ARRIVAL_SWELL_SEC, 0.0, 1.0)
	var res: Dictionary = compute_music_dynamics({
		"is_title": _title_bgm_active,
		"is_paused": tree_paused,
		"is_dialogue": _music_ducked,
		"is_boss": _boss_bgm_active,
		"is_boss_phase2": _boss_phase2_active,
		"is_combat": _open_world_combat_active or _manual_battle_bgm,
		"combat_count": _combat_enemy_count,
		"low_hp": low_hp,
		"is_breathing_rest": _in_breathing_rest,
		"region_bgm_id": _current_region_bgm_id,
		"world_hour": world_hour,
		"is_rain": is_rain,
		"is_indoor": is_indoor,
		"is_dark_cave": is_dark_cave,
		"arrival_ratio": arrival_ratio,
		"is_still_idle": _player_idle_t >= IDLE_STILLNESS_SEC,
		"fanfare_db": _fanfare_duck_db if _fanfare_duck_t > 0.0 else 0.0,
	})
	_music_mood = res["mood"] as StringName
	_dyn_target_db = float(res["music_db"])
	_dyn_target_cutoff = float(res["cutoff_hz"])
	_dyn_target_amb_db = float(res["ambience_db"])
	_dyn_target_pitch = float(res["pitch"])
	_dyn_smooth_tau = float(res["smooth_tau"])


func _step_dynamic_smoothing(dt: float) -> void:
	var alpha: float = 1.0 - exp(-dt / maxf(0.05, _dyn_smooth_tau))
	var changed: bool = false
	if absf(_dyn_target_db - _dyn_current_db) > 0.02:
		_dyn_current_db = lerpf(_dyn_current_db, _dyn_target_db, alpha)
		changed = true
	if absf(_dyn_target_cutoff - _dyn_current_cutoff) > 18.0:
		_dyn_current_cutoff = lerpf(_dyn_current_cutoff, _dyn_target_cutoff, alpha)
		changed = true
	if absf(_dyn_target_amb_db - _dyn_current_amb_db) > 0.02:
		_dyn_current_amb_db = lerpf(_dyn_current_amb_db, _dyn_target_amb_db, alpha)
		changed = true
	if _active != null and absf(_dyn_target_pitch - _active.pitch_scale) > 0.0008:
		_active.pitch_scale = lerpf(_active.pitch_scale, _dyn_target_pitch, alpha)
	if changed:
		_apply_dynamic_bus_values(false)


func _apply_dynamic_bus_values(force: bool) -> void:
	if force:
		_dyn_current_db = _dyn_target_db
		_dyn_current_cutoff = _dyn_target_cutoff
		_dyn_current_amb_db = _dyn_target_amb_db
	if _music_amp_fx != null:
		_music_amp_fx.volume_db = _dyn_current_db + _duck_offset_db
	if _music_lpf_fx != null:
		_music_lpf_fx.cutoff_hz = _dyn_current_cutoff
	if _amb_amp_fx != null:
		_amb_amp_fx.volume_db = _dyn_current_amb_db
