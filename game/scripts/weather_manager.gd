extends Node
## Météo dynamique de Libreville, synchronisée avec WorldClock.
## Le vent est exprimé en m/s ; wind_strength reste normalisé pour compatibilité.

signal weather_changed(state: Dictionary)
signal wind_changed(state: Dictionary)

const WEATHER_TYPES := ["sunny", "cloudy", "light_rain", "heavy_rain", "storm"]
const CHECK_INTERVAL_HOURS := 3
const GUST_INTERVAL_MIN := 7.0
const GUST_INTERVAL_MAX := 19.0

var current_weather := "cloudy"
var rain_intensity := 0.0
var wind_strength := 0.18
var wind_speed_mps := 3.0
var wind_gust_mps := 0.0
var _steady_wind_mps := 3.0
var wind_direction_degrees := 225.0
var wind_direction := Vector3(-0.707, 0.0, 0.707)
var cloud_cover := 0.45

var _rng := RandomNumberGenerator.new()
var _last_roll_key := ""
var _gust_timer := 0.0
var _gust_remaining := 0.0
var _gust_peak_mps := 0.0
var _gust_duration := 3.5
var _pre_storm := false
var _pre_storm_progress := 0.0
var _pre_storm_elapsed := 0.0
var _pre_storm_duration := 75.0
var _pending_weather := ""
var _wind_report_timer := 0.0
var _season_name := "petite_saison_seche"
var _base_wind_mps := 3.0
var _gust_chance := 0.18
var _storm_wind_direction := 135.0

func _ready() -> void:
	if OS.get_environment("BAIE_DES_ROIS_TEST") == "1":
		return
	_rng.randomize()
	var clock := get_node_or_null("/root/WorldClock")
	if clock == null:
		push_warning("WeatherManager : WorldClock introuvable.")
		return
	if not clock.minute_changed.is_connected(_on_clock_minute_changed):
		clock.minute_changed.connect(_on_clock_minute_changed)
	_roll_weather(clock.get_datetime(), true)
	_update_wind_profile(clock.get_datetime())
	_publish_wind()

func _process(delta: float) -> void:
	var clock := get_node_or_null("/root/WorldClock")
	if clock == null:
		return
	var date_time: Dictionary = clock.call("get_datetime")
	_update_wind_profile(date_time)
	if _pre_storm and not _pending_weather.is_empty():
		_pre_storm_elapsed += delta
		_pre_storm_progress = clampf(_pre_storm_elapsed / _pre_storm_duration, 0.0, 1.0)
		if _pre_storm_elapsed >= _pre_storm_duration:
			var arriving_weather := _pending_weather
			_pending_weather = ""
			_pre_storm = false
			_set_weather(arriving_weather)
	_update_wind_dynamics(delta, date_time)
	_wind_report_timer += delta
	if _wind_report_timer >= 1.0:
		_wind_report_timer = 0.0
		_publish_wind()

func _on_clock_minute_changed(date_time: Dictionary) -> void:
	var hour := int(date_time.get("hour", 0))
	var minute := int(date_time.get("minute", 0))
	if minute == 0 and hour % CHECK_INTERVAL_HOURS == 0:
		_roll_weather(date_time)

func _roll_weather(date_time: Dictionary, force: bool = false) -> void:
	var year := int(date_time.get("year", 2026))
	var month := int(date_time.get("month", 1))
	var day := int(date_time.get("day", 1))
	var hour := int(date_time.get("hour", 6))
	var roll_key := "%04d-%02d-%02d-%02d" % [year, month, day, hour]
	if not force and roll_key == _last_roll_key:
		return
	_last_roll_key = roll_key

	var weights := _season_weights(month, day)
	var total := 0.0
	for value in weights.values():
		total += float(value)
	var pick := _rng.randf() * total
	var selected := "cloudy"
	for weather_type in WEATHER_TYPES:
		pick -= float(weights.get(weather_type, 0.0))
		if pick <= 0.0:
			selected = weather_type
			break

	# Le vent annonce le grain : la pluie n'arrive qu'après une phase de rafales.
	if not force and (selected == "storm" or selected == "heavy_rain"):
		_pre_storm = true
		_pre_storm_progress = 0.0
		_pre_storm_elapsed = 0.0
		_pre_storm_duration = _rng.randf_range(55.0, 95.0)
		_pending_weather = selected
		return
	_pre_storm = false
	_pre_storm_progress = 0.0
	_pre_storm_elapsed = 0.0
	_pending_weather = ""
	_set_weather(selected)

func _season_weights(month: int, day: int) -> Dictionary:
	# Les saisons basculent vers le milieu des mois de transition.
	if (month == 5 and day >= 16) or month == 6 or month == 7 or month == 8 or (month == 9 and day < 15):
		return {"sunny": 48.0, "cloudy": 34.0, "light_rain": 13.0, "heavy_rain": 4.0, "storm": 1.0}
	if (month == 9 and day >= 15) or month == 10 or month == 11 or (month == 12 and day < 15):
		return {"sunny": 8.0, "cloudy": 24.0, "light_rain": 34.0, "heavy_rain": 25.0, "storm": 9.0}
	if (month == 12 and day >= 15) or month == 1 or (month == 2 and day < 15):
		return {"sunny": 42.0, "cloudy": 34.0, "light_rain": 17.0, "heavy_rain": 6.0, "storm": 1.0}
	return {"sunny": 14.0, "cloudy": 28.0, "light_rain": 34.0, "heavy_rain": 19.0, "storm": 5.0}

func _update_wind_profile(date_time: Dictionary) -> void:
	var month := int(date_time.get("month", 1))
	var day := int(date_time.get("day", 1))
	var hour := int(date_time.get("hour", 12))
	var night := hour >= 20 or hour < 6

	# Cycle saisonnier de Libreville, avec bascules autour du 15 des mois charnières.
	# En saison sèche, les alizés côtiers viennent surtout du sud / sud-ouest.
	if (month == 5 and day >= 16) or month == 6 or month == 7 or month == 8 or (month == 9 and day < 15):
		_season_name = "grande_saison_seche"
		_base_wind_mps = 4.8 if not night else 3.0
		wind_direction_degrees = 205.0 if not night else 215.0
		_gust_chance = 0.12
		_storm_wind_direction = 145.0
	elif (month == 9 and day >= 15) or month == 10 or month == 11 or (month == 12 and day < 15):
		_season_name = "petite_saison_pluies"
		_base_wind_mps = 3.6 if not night else 2.5
		wind_direction_degrees = 225.0
		_gust_chance = 0.28
		_storm_wind_direction = 125.0
	elif (month == 12 and day >= 15) or month == 1 or (month == 2 and day < 15):
		_season_name = "petite_saison_seche"
		_base_wind_mps = 3.2 if not night else 2.3
		wind_direction_degrees = 220.0
		_gust_chance = 0.14
		_storm_wind_direction = 140.0
	else:
		_season_name = "grande_saison_pluies"
		_base_wind_mps = 3.8 if not night else 2.7
		wind_direction_degrees = 225.0
		_gust_chance = 0.38
		_storm_wind_direction = 135.0

	if _pre_storm:
		wind_direction_degrees = lerp_angle(deg_to_rad(wind_direction_degrees), deg_to_rad(_storm_wind_direction), _pre_storm_progress) * 180.0 / PI
	_update_direction_vector()

func _update_wind_dynamics(delta: float, date_time: Dictionary) -> void:
	var target_speed := _base_wind_mps
	if current_weather == "heavy_rain":
		target_speed += 1.2
	elif current_weather == "storm":
		target_speed += 3.0

	if _pre_storm:
		target_speed += lerpf(0.0, 4.0, _pre_storm_progress)

	_gust_timer -= delta
	if _gust_timer <= 0.0:
		_gust_timer = _rng.randf_range(GUST_INTERVAL_MIN, GUST_INTERVAL_MAX)
		if _rng.randf() < _gust_chance or _pre_storm or current_weather == "storm":
			_gust_duration = _rng.randf_range(2.0, 5.5)
			_gust_remaining = _gust_duration
			var max_gust := 8.0
			if _season_name == "grande_saison_pluies" or _season_name == "petite_saison_pluies":
				max_gust = 15.0
			if current_weather == "storm" or _pre_storm:
				max_gust = 20.0
			_gust_peak_mps = _rng.randf_range(6.0, max_gust)

	if _gust_remaining > 0.0:
		_gust_remaining = maxf(0.0, _gust_remaining - delta)
		var gust_progress := 1.0 - (_gust_remaining / maxf(_gust_duration, 0.1))
		var gust_envelope := sin(PI * gust_progress)
		wind_gust_mps = _gust_peak_mps * maxf(0.0, gust_envelope)
	else:
		wind_gust_mps = move_toward(wind_gust_mps, 0.0, delta * 3.0)

	_steady_wind_mps = lerpf(_steady_wind_mps, target_speed, minf(1.0, delta * 0.18))
	wind_speed_mps = minf(20.0, maxf(0.0, _steady_wind_mps + wind_gust_mps))
	# L'intensité normalisée reste bornée pour les anciens effets de pluie.
	wind_strength = clampf(wind_speed_mps / 20.0, 0.0, 1.0)

func _update_direction_vector() -> void:
	var angle := deg_to_rad(wind_direction_degrees)
	# Convention : 0° = nord, 90° = est.
	wind_direction = Vector3(sin(angle), 0.0, -cos(angle)).normalized()

func _set_weather(weather_type: String) -> void:
	current_weather = weather_type
	match weather_type:
		"sunny":
			rain_intensity = 0.0
			cloud_cover = 0.12
		"cloudy":
			rain_intensity = 0.0
			cloud_cover = 0.72
		"light_rain":
			rain_intensity = 0.32
			cloud_cover = 0.86
		"heavy_rain":
			rain_intensity = 0.72
			cloud_cover = 0.96
		"storm":
			rain_intensity = 1.0
			cloud_cover = 1.0
	_apply_to_world()
	weather_changed.emit(get_weather_state())
	print("WEATHER | %s | rain %.2f | wind %.1f m/s | gust %.1f m/s" % [current_weather, rain_intensity, wind_speed_mps, wind_gust_mps])

func register_bay_water_controller(controller: Node) -> void:
	if controller != null and controller.has_method("set_bay_rain_intensity"):
		controller.call("set_bay_rain_intensity", rain_intensity, 0.0)

func _apply_to_world() -> void:
	for controller in get_tree().get_nodes_in_group("bay_water_controller"):
		if controller.has_method("set_bay_rain_intensity"):
			controller.call("set_bay_rain_intensity", rain_intensity, 3.0)

func _apply_wind_to_world() -> void:
	for node in get_tree().get_nodes_in_group("wind_affected"):
		if node.has_method("set_wind"):
			node.call("set_wind", wind_direction, wind_speed_mps, wind_gust_mps)

func _publish_wind() -> void:
	var state := get_wind_state()
	wind_changed.emit(state)
	_apply_wind_to_world()

func get_wind_state() -> Dictionary:
	return {
		"season": _season_name,
		"speed_mps": wind_speed_mps,
		"gust_mps": wind_gust_mps,
		"direction_degrees": wind_direction_degrees,
		"direction": wind_direction,
		"strength": wind_strength,
		"pre_storm": _pre_storm,
		"pre_storm_progress": _pre_storm_progress
	}

func get_weather_state() -> Dictionary:
	return {
		"type": current_weather,
		"rain_intensity": rain_intensity,
		"cloud_cover": cloud_cover,
		"wind_strength": wind_strength,
		"wind_speed_mps": wind_speed_mps,
		"wind_gust_mps": wind_gust_mps,
		"wind_direction_degrees": wind_direction_degrees,
		"wind_direction": wind_direction,
		"season": _season_name,
		"pre_storm": _pre_storm
	}
