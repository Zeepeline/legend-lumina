class_name AudioService
extends Node

static var ref: AudioService = null

const SFX_POOL_SIZE: int = 14
const DEFAULT_FADE: float = 0.8
const SAMPLE_RATE: int = 22050
const AMBIENCE_FADE: float = 1.2
const AMBIENCE_CHECK_SEC: float = 1.0
const MUSIC_DUCK_DB: float = -4.5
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
	"garnisun_hall": &"city",
	"kakademi": &"academy",
	"arsip": &"academy",
	"balai_dewan": &"academy",
	"arena": &"battle",
	"training_glade": &"battle",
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
var _music_stack: Array[Dictionary] = []
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_next: int = 0
var _sfx_bank: Dictionary = {}
var _bgm_bank: Dictionary = {}
var _current_region_bgm: AudioStream = BGM_VILLAGE
var _boss_bgm_active: bool = false
var _title_bgm_active: bool = false
var _ambience_a: AudioStreamPlayer = AudioStreamPlayer.new()
var _ambience_b: AudioStreamPlayer = AudioStreamPlayer.new()
var _active_ambience: AudioStreamPlayer = null
var _ambience_tween: Tween = null
var _ambience_bank: Dictionary = {}
var _current_ambience_id: StringName = &""
var _ambience_check_t: float = 0.0
var _last_academy_bell_slot: int = -1

const ACADEMY_BELL_MESSAGES: Dictionary = {
	8: "Lonceng Akademi berdentang — kelas mantra pagi dimulai.",
	12: "Lonceng Akademi berdentang — waktu istirahat & makan siang.",
	16: "Lonceng Akademi berdentang — kelas praktikum sore dimulai.",
	18: "Lonceng Akademi berdentang — jam kuliah hari ini usai.",
}


func _enter_tree() -> void:
	ref = self


func _exit_tree() -> void:
	_kill_tween()
	_kill_duck_tween()
	_kill_ambience_tween()
	if EventsBus.ref != null:
		if EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.disconnect(_on_map_changed)
		if EventsBus.ref.boss_hp_changed.is_connected(_on_boss_hp_changed):
			EventsBus.ref.boss_hp_changed.disconnect(_on_boss_hp_changed)
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_of_day_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_of_day_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)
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
	for p: AudioStreamPlayer in [_ambience_a, _ambience_b]:
		if p != null:
			p.stop()
			p.stream = null
	_ambience_bank.clear()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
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
		set_bus_volume(&"SFX", GameStateStore.ref.sfx_volume)
		set_bus_volume(&"Ambience", GameStateStore.ref.sfx_volume)
	else:
		set_bus_volume(&"Music", GameStateStore.DEFAULT_MUSIC_VOLUME)
	if EventsBus.ref != null:
		if not EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.connect(_on_map_changed)
		if not EventsBus.ref.boss_hp_changed.is_connected(_on_boss_hp_changed):
			EventsBus.ref.boss_hp_changed.connect(_on_boss_hp_changed)
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_of_day_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_of_day_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
	call_deferred(&"_refresh_ambience")


func _on_weather_changed(_mode: StringName) -> void:
	_refresh_ambience()


func _on_time_of_day_changed(hour: float) -> void:
	check_academy_bell(hour)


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
	_ambience_check_t -= delta
	if _ambience_check_t <= 0.0:
		_ambience_check_t = AMBIENCE_CHECK_SEC
		_refresh_ambience()


func _build_synth_bank() -> void:
	_sfx_bank[&"swing"] = _make_randomizer_multi([SFX_SWING_LIGHT, SFX_SLASH_SLICE], 1.07)
	_sfx_bank[&"swing_heavy"] = _make_randomizer_multi([SFX_SWING_HEAVY, SFX_SLASH_CHOP], 1.05)
	_sfx_bank[&"hit"] = _make_randomizer_multi([SFX_HIT_PUNCH_MED, SFX_HIT_DEEP], 1.06)
	_sfx_bank[&"crit"] = _make_randomizer_multi([SFX_HIT_HEAVY, SFX_HIT_METAL, SFX_HIT_PUNCH_HEAVY], 1.04)
	_sfx_bank[&"roll"] = _make_randomizer(_synth_tone(240.0, 120.0, 0.12, 0.28, true), 1.08)
	_sfx_bank[&"heal"] = _make_randomizer(_synth_tone(440.0, 760.0, 0.24, 0.35, false), 1.03)
	_sfx_bank[&"ui_click"] = _make_randomizer(_synth_tone(640.0, 780.0, 0.05, 0.25, false), 1.04)
	_sfx_bank[&"talk"] = _make_randomizer(_synth_tone(320.0, 380.0, 0.04, 0.18, false), 1.10)
	_sfx_bank[&"talk_youth"] = _make_randomizer_multi([_synth_voice_blip(&"talk_youth", 0), _synth_voice_blip(&"talk_youth", 1), _synth_voice_blip(&"talk_youth", 2)], 1.07)
	_sfx_bank[&"talk_warm"] = _make_randomizer_multi([_synth_voice_blip(&"talk_warm", 0), _synth_voice_blip(&"talk_warm", 1), _synth_voice_blip(&"talk_warm", 2)], 1.06)
	_sfx_bank[&"talk_adult"] = _make_randomizer_multi([_synth_voice_blip(&"talk_adult", 0), _synth_voice_blip(&"talk_adult", 1), _synth_voice_blip(&"talk_adult", 2)], 1.07)
	_sfx_bank[&"talk_elder"] = _make_randomizer_multi([_synth_voice_blip(&"talk_elder", 0), _synth_voice_blip(&"talk_elder", 1), _synth_voice_blip(&"talk_elder", 2)], 1.05)
	_sfx_bank[&"talk_guard"] = _make_randomizer_multi([_synth_voice_blip(&"talk_guard", 0), _synth_voice_blip(&"talk_guard", 1), _synth_voice_blip(&"talk_guard", 2)], 1.05)
	_sfx_bank[&"talk_mystic"] = _make_randomizer_multi([_synth_voice_blip(&"talk_mystic", 0), _synth_voice_blip(&"talk_mystic", 1), _synth_voice_blip(&"talk_mystic", 2)], 1.04)
	_sfx_bank[&"level_up"] = _make_randomizer(_synth_tone(523.0, 988.0, 0.35, 0.40, false), 1.0)
	_sfx_bank[&"fireball"] = _make_randomizer(_synth_tone(620.0, 210.0, 0.18, 0.38, true), 1.06)
	_sfx_bank[&"spin"] = _make_randomizer_multi([SFX_SWING_HEAVY, SFX_SLASH_CHOP], 1.06)
	_sfx_bank[&"pet_happy"] = _make_randomizer(_synth_tone(540.0, 820.0, 0.16, 0.24, false), 1.08)
	_sfx_bank[&"cook_sizzle"] = _make_randomizer(_synth_tone(380.0, 690.0, 0.28, 0.30, true), 1.05)
	_sfx_bank[&"pot_break"] = _make_randomizer(_synth_tone(420.0, 115.0, 0.14, 0.34, true), 1.12)
	_sfx_bank[&"bush_cut"] = _make_randomizer(_synth_tone(680.0, 240.0, 0.10, 0.22, true), 1.10)
	_sfx_bank[&"chest"] = _make_randomizer(_synth_tone(587.0, 880.0, 0.22, 0.36, false), 1.02)
	_sfx_bank[&"coin"] = _make_randomizer(_synth_tone(920.0, 1320.0, 0.10, 0.28, false), 1.03)
	_sfx_bank[&"pickup"] = _make_randomizer(_synth_tone(660.0, 990.0, 0.12, 0.28, false), 1.04)
	_sfx_bank[&"boss_roar"] = _make_randomizer(_synth_tone(140.0, 62.0, 0.38, 0.50, true), 1.03)
	_sfx_bank[&"door_open"] = _make_randomizer(_synth_tone(118.0, 72.0, 0.20, 0.24, true), 1.04)
	_sfx_bank[&"step_dirt"] = _make_randomizer_multi([_synth_footstep(&"dirt", 0), _synth_footstep(&"dirt", 1), _synth_footstep(&"dirt", 2)], 1.09)
	_sfx_bank[&"step_grass"] = _make_randomizer_multi([_synth_footstep(&"grass", 0), _synth_footstep(&"grass", 1), _synth_footstep(&"grass", 2)], 1.08)
	_sfx_bank[&"step_stone"] = _make_randomizer_multi([_synth_footstep(&"stone", 0), _synth_footstep(&"stone", 1), _synth_footstep(&"stone", 2)], 1.06)
	_sfx_bank[&"step_water"] = _make_randomizer_multi([_synth_footstep(&"water", 0), _synth_footstep(&"water", 1), _synth_footstep(&"water", 2)], 1.09)
	_sfx_bank[&"step_sand"] = _make_randomizer_multi([_synth_footstep(&"sand", 0), _synth_footstep(&"sand", 1), _synth_footstep(&"sand", 2)], 1.08)
	_sfx_bank[&"step_snow"] = _make_randomizer_multi([_synth_footstep(&"snow", 0), _synth_footstep(&"snow", 1), _synth_footstep(&"snow", 2)], 1.07)
	_sfx_bank[&"step_wood"] = _make_randomizer_multi([_synth_footstep(&"wood", 0), _synth_footstep(&"wood", 1), _synth_footstep(&"wood", 2)], 1.06)
	_sfx_bank[&"step_swamp"] = _make_randomizer_multi([_synth_footstep(&"swamp", 0), _synth_footstep(&"swamp", 1), _synth_footstep(&"swamp", 2)], 1.08)
	_sfx_bank[&"academy_bell"] = _synth_academy_bell()


func _make_randomizer(stream: AudioStream, pitch_spread: float) -> AudioStreamRandomizer:
	var rnd: AudioStreamRandomizer = AudioStreamRandomizer.new()
	rnd.add_stream(0, stream)
	rnd.random_pitch = pitch_spread
	rnd.random_volume_offset_db = 1.5
	return rnd


func _make_randomizer_multi(streams: Array[AudioStream], pitch_spread: float) -> AudioStreamRandomizer:
	var rnd: AudioStreamRandomizer = AudioStreamRandomizer.new()
	for i: int in streams.size():
		rnd.add_stream(i, streams[i])
	rnd.random_pitch = pitch_spread
	rnd.random_volume_offset_db = 1.2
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
		play_music(get_bgm_stream(&"title"), fade)
	else:
		var target: AudioStream = BGM_BOSS if _boss_bgm_active else _current_region_bgm
		play_music(target, fade)


func clear_title_mode_flag() -> void:
	_title_bgm_active = false


func _on_map_changed(map_path: String, _spawn_id: StringName) -> void:
	_boss_bgm_active = false
	_current_region_bgm = region_bgm_for_map(map_path)
	if not _title_bgm_active:
		play_music(_current_region_bgm, DEFAULT_FADE)
	call_deferred(&"_refresh_ambience")


func _on_boss_hp_changed(_boss_name: String, cur_hp: int, _cap_hp: int, active: bool) -> void:
	var want_boss: bool = active and cur_hp > 0
	if want_boss == _boss_bgm_active:
		return
	_boss_bgm_active = want_boss
	if _title_bgm_active:
		return
	if _boss_bgm_active:
		play_music(BGM_BOSS, 0.45)
	else:
		play_music(_current_region_bgm, 0.8)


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
		&"snow":
			duration_sec = 0.115
		&"wood":
			duration_sec = 0.095
		&"stone":
			duration_sec = 0.085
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
				# Gesekan helai rumput pita menengah + sentuhan lembut tanah
				var rustle: float = (lp1 - lp2 * 0.65)
				var blade_env: float = pow(1.0 - t, 1.8) * minf(1.0, t * 18.0)
				phase += TAU * (105.0 * pitch_k) / float(SAMPLE_RATE)
				sample_val = (rustle * 0.82 + sin(phase) * 0.18 * (1.0 - t)) * blade_env / maxf(0.001, env)
			&"stone":
				# Ketukan sepatu tegas di batu/paving (transient klik tajam + resonansi batu singkat)
				phase += TAU * lerpf(320.0, 145.0, t) * pitch_k / float(SAMPLE_RATE)
				phase2 += TAU * lerpf(780.0, 360.0, t) * pitch_k / float(SAMPLE_RATE)
				var click: float = (white - lp1) * pow(1.0 - t, 5.5) * 0.65
				sample_val = sin(phase) * 0.52 + sin(phase2) * 0.24 * (1.0 - t) + click
			&"wood":
				# Resonansi papan kayu berongga (jembatan / lantai rumah)
				phase += TAU * lerpf(168.0, 88.0, t) * pitch_k / float(SAMPLE_RATE)
				phase2 += TAU * lerpf(336.0, 182.0, t) * pitch_k / float(SAMPLE_RATE)
				var knock: float = (lp1 - lp2) * pow(1.0 - t, 3.8) * 0.42
				sample_val = sin(phase) * 0.66 + sin(phase2) * 0.28 * (1.0 - t) + knock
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
				# Geseran butiran pasir halus
				sample_val = (lp1 - lp2 * 0.5) * 0.78 + lp2 * 0.24
			_:
				# Tanah padat / jalan desa
				phase += TAU * lerpf(112.0, 62.0, t) * pitch_k / float(SAMPLE_RATE)
				sample_val = sin(phase) * 0.42 + lp1 * 0.62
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
			&"city":
				lp1 += (white - lp1) * 0.10
				lp2 += (lp1 - lp2) * 0.06
				sample_val = lp2 * 0.70 * swell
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
	if BGM_FILES.has(bgm_id):
		play_music(get_bgm_stream(bgm_id), fade)
	else:
		play_music(_current_region_bgm, fade)


func play_music(stream: AudioStream, fade: float = DEFAULT_FADE, from_position: float = 0.0) -> void:
	if stream == null:
		stop_music(fade)
		return
	if _active.playing and _active.stream == stream:
		return
	var incoming: AudioStreamPlayer = _music_b if _active == _music_a else _music_a
	var outgoing: AudioStreamPlayer = _active
	incoming.stream = stream
	incoming.volume_db = -80.0
	if AudioServer.get_driver_name() != "Dummy":
		incoming.play(from_position)
	_active = incoming
	_crossfade(outgoing, incoming, fade)


func stop_music(fade: float = DEFAULT_FADE) -> void:
	_kill_tween()
	_music_tween = create_tween()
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
	_kill_duck_tween()
	_music_tween = create_tween().set_parallel(true)
	_music_tween.tween_property(incoming, "volume_db", music_target_db(), fade)
	if outgoing.playing:
		_music_tween.tween_property(outgoing, "volume_db", -80.0, fade)
	_music_tween.chain().tween_callback(_on_crossfade_finished.bind(outgoing))


func _on_crossfade_finished(outgoing: AudioStreamPlayer) -> void:
	if outgoing != null:
		outgoing.stop()
	if _active != null:
		_active.volume_db = music_target_db()


func _kill_tween() -> void:
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()


func _kill_duck_tween() -> void:
	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()


func is_music_ducked() -> bool:
	return _music_ducked


func music_target_db() -> float:
	return MUSIC_DUCK_DB if _music_ducked else 0.0


func set_music_duck(ducked: bool, fade: float = 0.22) -> void:
	if _music_ducked == ducked:
		return
	_music_ducked = ducked
	_kill_duck_tween()
	if _active == null:
		return
	var target_db: float = music_target_db()
	if _music_tween != null and _music_tween.is_valid():
		return
	if not _active.playing or fade <= 0.01 or DisplayServer.get_name() == "headless":
		_active.volume_db = target_db
		return
	_duck_tween = create_tween()
	_duck_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_duck_tween.tween_property(_active, "volume_db", target_db, fade).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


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
	_ambience_tween = create_tween().set_parallel(true)
	_ambience_tween.tween_property(incoming, "volume_db", -13.0, AMBIENCE_FADE)
	if outgoing != null and outgoing.playing:
		_ambience_tween.tween_property(outgoing, "volume_db", -80.0, AMBIENCE_FADE)
		_ambience_tween.chain().tween_callback(outgoing.stop)


func _ambience_id_for_world() -> StringName:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return &"meadow"
	var is_raining: bool = WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"rain"
	return ambience_id_for_map(gs.current_map, gs.world_hour, is_raining, gs.is_market_day(), gs.is_indoor, gs.is_dark_cave)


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
	if rid == &"village":
		return &"village"
	if rid in [&"kgate", &"kpasar", &"kpermukiman", &"kakademi", &"kbawah"]:
		return &"city"
	if rid == &"lake":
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


func play_sfx(stream: AudioStream, bus: StringName = &"SFX", volume_db: float = 0.0) -> void:
	if stream == null or _sfx_pool.is_empty():
		return
	var p: AudioStreamPlayer = _sfx_pool[_sfx_next]
	_sfx_next = (_sfx_next + 1) % _sfx_pool.size()
	p.stop()
	p.stream = stream
	p.bus = bus
	p.volume_db = volume_db
	if AudioServer.get_driver_name() != "Dummy":
		p.play()


func play_sfx_id(sfx_id: StringName, bus: StringName = &"SFX", volume_db: float = -6.0) -> void:
	if _sfx_bank.has(sfx_id):
		var stream: AudioStream = _sfx_bank[sfx_id]
		play_sfx(stream, bus, volume_db)


func get_voice_profiles() -> Array[StringName]:
	return VOICE_PROFILES.duplicate()


func play_talk_blip(profile: StringName = &"talk_adult", volume_db: float = -12.0) -> void:
	var key: StringName = profile if _sfx_bank.has(profile) else &"talk_adult"
	play_sfx_id(key, &"UI", volume_db)


func play_footstep(surface: StringName, is_running: bool = false) -> void:
	var normalized: StringName = surface
	if normalized not in [&"dirt", &"grass", &"stone", &"water", &"sand", &"snow", &"wood", &"swamp"]:
		normalized = &"dirt"
	play_sfx_id(StringName("step_%s" % normalized), &"SFX", -10.5 if is_running else -13.5)


func play_ui(stream: AudioStream) -> void:
	play_sfx(stream, &"UI")


func play_ui_id(sfx_id: StringName) -> void:
	play_sfx_id(sfx_id, &"UI", -8.0)


func set_bus_volume(bus_name: StringName, linear: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		push_warning("AudioService: bus '%s' not found" % bus_name)
		return
	var clamped: float = clampf(linear, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, clamped <= 0.0)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(clamped, 0.0001)))
