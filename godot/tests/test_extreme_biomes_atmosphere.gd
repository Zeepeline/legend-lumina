extends SceneTree
## Suite tes otomatis T-29: Audit Visual & Polish Atmosfer 4 Wilayah Ekstrem
## (`deepwood`, `swamp`, `snow`, `river`) Saat Siang, Senja, Malam, & Hujan.

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL: %s[/color]" % msg)


func _lum(c: Color) -> float:
	return 0.299 * c.r + 0.587 * c.g + 0.114 * c.b


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true

	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "GameStateStore aktif")
	if gs == null:
		quit(1)
		return true

	gs.reset()
	gs.is_indoor = false
	gs.is_dark_cave = false
	gs.visual_quality_high = true

	var stage: Node2D = Node2D.new()
	var dn: DayNightController = DayNightController.new()
	var atmo: AtmosphereController = AtmosphereController.new()
	var weather: WeatherOverlay = WeatherOverlay.new()
	var dw_atmo: DeepwoodAtmosphere = DeepwoodAtmosphere.new()
	stage.add_child(dn)
	stage.add_child(atmo)
	stage.add_child(weather)
	stage.add_child(dw_atmo)
	root.add_child(stage)

	# 1. DayNightController: siang cerah deepwood tetap eksak & malam+hujan bebas triple-darkening
	gs.current_map = "res://maps/deepwood.tscn"
	weather.set_weather(&"clear", true, true)
	var dw_day: Color = dn._compute_target_color(11.0)
	var dw_base: Color = dn._color_for_hour(11.0)
	var dw_bt: Color = DayNightController.BIOME_TINTS[&"deepwood"] as Color
	_assert(is_equal_approx(dw_day.r, dw_base.r * dw_bt.r), "Siang cerah deepwood tetap cocok eksak dengan BIOME_TINTS")

	weather.set_weather(&"rain", true, true)
	var dw_night_rain: Color = dn._compute_target_color(22.0)
	_assert(dw_night_rain.r >= 0.33 and _lum(dw_night_rain) >= 0.39,
		"Malam + Hujan deepwood di atas lantai keterbacaan (r=%.2f lum=%.2f, jauh di atas gua 0.28)" % [dw_night_rain.r, _lum(dw_night_rain)])

	gs.current_map = "res://maps/swamp.tscn"
	var sw_night_rain: Color = dn._compute_target_color(22.0)
	_assert(sw_night_rain.r >= 0.33 and _lum(sw_night_rain) >= 0.39,
		"Malam + Hujan swamp di atas lantai keterbacaan (r=%.2f lum=%.2f)" % [sw_night_rain.r, _lum(sw_night_rain)])

	gs.current_map = "res://maps/snow.tscn"
	weather.set_weather(&"snow", true, true)
	var snow_night: Color = dn._compute_target_color(22.0)
	gs.current_map = "res://maps/forest.tscn"
	weather.set_weather(&"clear", true, true)
	var forest_night: Color = dn._compute_target_color(22.0)
	_assert(_lum(snow_night) > _lum(forest_night) and snow_night.b > forest_night.b,
		"Salju malam punya pantulan bulan es-perak lebih jernih dari hutan malam (%.2f > %.2f)" % [_lum(snow_night), _lum(forest_night)])

	gs.current_map = "res://maps/river.tscn"
	var river_dusk: Color = dn._compute_target_color(17.5)
	_assert(river_dusk.r > river_dusk.b, "Jalur Sungai Senja pukul 17:30 bernuansa hangat golden-hour")
	weather.set_weather(&"rain", true, true)
	var river_night_rain: Color = dn._compute_target_color(22.0)
	_assert(_lum(river_night_rain) >= 0.39, "Malam + Hujan river tetap terbaca jernih")

	# 2. DeepwoodAtmosphere: 0 sunbeam jam 23:00 malam, moonbeam malam cerah, fireflies hanya malam cerah, Hemat = tidur
	gs.current_map = "res://maps/deepwood.tscn"
	gs.visual_quality_high = true
	gs.world_hour = 12.0
	weather.set_weather(&"clear", true, true)
	dw_atmo.sync_atmosphere_state()
	var s_day: Dictionary = dw_atmo.get_visual_state_snapshot()
	_assert(bool(s_day["sunbeam_active"]), "Deepwood siang cerah memancarkan sunbeam")
	_assert(not bool(s_day["moonbeam_active"]), "Deepwood siang cerah tidak memancarkan moonbeam")
	_assert(not bool(s_day["fireflies_active"]), "Deepwood kunang-kunang MATI di siang bolong (12:00)")

	gs.world_hour = 23.0
	dw_atmo.sync_atmosphere_state()
	var s_night: Dictionary = dw_atmo.get_visual_state_snapshot()
	_assert(not bool(s_night["sunbeam_active"]), "Deepwood pukul 23:00 malam TIDAK memancarkan sunbeam kuning")
	_assert(bool(s_night["moonbeam_active"]), "Deepwood malam cerah memancarkan moonbeam perak lembut")
	_assert(bool(s_night["fireflies_active"]), "Deepwood kunang-kunang AKTIF pada malam cerah (23:00)")

	weather.set_weather(&"rain", true, true)
	dw_atmo.sync_atmosphere_state()
	var s_nrain: Dictionary = dw_atmo.get_visual_state_snapshot()
	_assert(not bool(s_nrain["sunbeam_active"]) and not bool(s_nrain["moonbeam_active"]),
		"Deepwood malam hujan menyembunyikan berkas cahaya")
	_assert(not bool(s_nrain["fireflies_active"]), "Deepwood kunang-kunang berteduh saat hujan deras")

	gs.visual_quality_high = false
	dw_atmo.sync_atmosphere_state()
	var s_low: Dictionary = dw_atmo.get_visual_state_snapshot()
	_assert(not dw_atmo.visible and not bool(s_low["fireflies_active"]) and not bool(s_low["spores_active"]),
		"DeepwoodAtmosphere tidur 0% di mode Hemat")
	gs.visual_quality_high = true
	dw_atmo.sync_atmosphere_state()

	# 3. AtmosphereController: cap vignette <= 0.28 pada 4 bioma ekstrem malam+hujan, karakter snow & river
	for bmap: String in ["res://maps/deepwood.tscn", "res://maps/swamp.tscn", "res://maps/snow.tscn", "res://maps/river.tscn"]:
		gs.current_map = bmap
		gs.world_hour = 22.0
		weather.set_weather(&"snow" if bmap.contains("snow") else &"rain", true, true)
		atmo._dirty = true
		var snap_a: Dictionary = atmo.get_target_snapshot()
		_assert(float(snap_a["vig"]) <= 0.281, "%s malam+cuaca menjaga vignette <= 0.28 (%.3f)" % [bmap, float(snap_a["vig"])])

	gs.current_map = "res://maps/snow.tscn"
	gs.world_hour = 22.0
	weather.set_weather(&"snow", true, true)
	atmo._dirty = true
	var snap_snow_n: Dictionary = atmo.get_target_snapshot()
	_assert(float(snap_snow_n["vig"]) <= 0.221 and (snap_snow_n["hi_tint"] as Vector3).z >= 1.02,
		"Atmosphere snow malam menjaga kejernihan highlight biru-perak & vignette <= 0.22")

	gs.current_map = "res://maps/river.tscn"
	gs.world_hour = 17.3
	weather.set_weather(&"clear", true, true)
	atmo._dirty = true
	var snap_riv_d: Dictionary = atmo.get_target_snapshot()
	_assert(float(snap_riv_d["beam_a"]) > 0.5 and (snap_riv_d["hi_tint"] as Vector3).x > 1.06,
		"Atmosphere river senja cerah menonjolkan golden-hour & berkas senja hangat")

	gs.world_hour = 22.0
	atmo._dirty = true
	var snap_riv_n: Dictionary = atmo.get_target_snapshot()
	_assert(float(snap_riv_n["beam_a"]) > 0.2, "Atmosphere river malam cerah memancarkan sorot bulan lembut")

	# 4. WeatherOverlay: proses hujan & salju (badai & tenang) aman tanpa error
	weather.set_weather(&"rain", true, true)
	weather._process(0.04)
	weather._process(0.04)
	weather.set_weather(&"snow", true, true)
	weather._snow_calm = false
	weather._process(0.04)
	weather._snow_calm = true
	weather._process(0.04)
	_assert(weather.get_snow_intensity() > 0.9 and weather.is_snow_calm(), "WeatherOverlay mode salju badai & tenang berjalan mulus")

	root.remove_child(stage)
	stage.free()
	gs.reset()
	print_rich("[b]Extreme Biomes Atmosphere T-29 Test: %d passed, %d failed[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true
