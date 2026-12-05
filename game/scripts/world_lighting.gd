extends Node
## Pilote l'éclairage de la scène selon l'heure du calendrier central.

@export var transition_speed: float = 1.8
@export var daylight_energy: float = 1.05
@export var night_energy: float = 0.10

var _world_environment: WorldEnvironment
var _sun: DirectionalLight3D
var _sky_material: ShaderMaterial
var _current_cloud_cover: float = 0.35
var _target_energy: float = 1.0
var _target_ambient: float = 0.7
var _target_color: Color = Color.WHITE
var _target_sun_color: Color = Color.WHITE
var _target_ambient_color: Color = Color(0.58, 0.65, 0.82)
var _lightning_light: OmniLight3D
var _lightning_anchor: Node3D
var _target_fog_density: float = 0.0
var _last_hour: int = -1
var _last_minute_of_day: int = -1
var _weather_type: String = "cloudy"
var _lightning_cooldown: float = 5.0
var _lightning_elapsed: float = 0.0
var _lightning_duration: float = 0.0
var _lightning_peak: float = 0.0
var _lightning_flash: float = 0.0
var _weather_cloud_cover: float = 0.0
var _weather_rain_intensity: float = 0.0
var _wind_direction_2d := Vector2(-0.707, 0.707)
var _wind_speed_mps: float = 3.0
var _daylight_factor: float = 0.0
var _pre_storm_factor: float = 0.0

func _ready() -> void:
	var scene_root := get_parent()
	_world_environment = scene_root.get_node_or_null("WorldEnvironment") as WorldEnvironment
	_sun = scene_root.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	_lightning_anchor = scene_root.get_node_or_null("Player") as Node3D
	_lightning_light = OmniLight3D.new()
	_lightning_light.name = "StormLightningFill"
	_lightning_light.light_color = Color(0.72, 0.82, 1.0)
	_lightning_light.omni_range = 150.0
	_lightning_light.omni_attenuation = 1.1
	_lightning_light.shadow_enabled = false
	_lightning_light.light_energy = 0.0
	scene_root.add_child(_lightning_light)
	if _world_environment != null and _world_environment.environment != null and _world_environment.environment.sky != null:
		_sky_material = _world_environment.environment.sky.sky_material as ShaderMaterial
	if _world_environment == null or _sun == null:
		push_warning("WorldLighting : WorldEnvironment ou DirectionalLight3D introuvable.")
		set_process(false)
		return
	var weather_manager := get_node_or_null("/root/WeatherManager")
	if weather_manager != null:
		if not weather_manager.weather_changed.is_connected(_on_weather_changed):
			weather_manager.weather_changed.connect(_on_weather_changed)
		if weather_manager.has_signal("wind_changed") and not weather_manager.wind_changed.is_connected(_on_wind_changed):
			weather_manager.wind_changed.connect(_on_wind_changed)
		if weather_manager.has_method("get_weather_state"):
			_on_weather_changed(weather_manager.call("get_weather_state"))
	_update_targets()
	_apply_immediately()

func _process(delta: float) -> void:
	if not is_instance_valid(_sun) or not is_instance_valid(_world_environment):
		return
	var clock := get_node_or_null("/root/WorldClock")
	if clock == null:
		return
	var current_hour := int(clock.hour)
	var minute_of_day := current_hour * 60 + int(clock.minute)
	if minute_of_day != _last_minute_of_day:
		_update_targets()
	_update_lightning(delta)
	_update_lightning_fill()
	_update_sky(delta)
	var weight := clampf(delta * transition_speed, 0.0, 1.0)
	_sun.light_energy = lerpf(_sun.light_energy, _target_energy + _lightning_flash, weight)
	_sun.light_color = _sun.light_color.lerp(_target_sun_color, weight)
	var environment := _world_environment.environment
	if environment != null:
		environment.ambient_light_energy = lerpf(environment.ambient_light_energy, _target_ambient + _lightning_flash * 0.42, weight)
		environment.ambient_light_color = environment.ambient_light_color.lerp(_target_ambient_color, weight)
		environment.background_color = environment.background_color.lerp(_target_color, weight)
		environment.fog_light_color = environment.fog_light_color.lerp(_target_color.darkened(0.18), weight)
		environment.fog_enabled = _target_fog_density > 0.0001
		environment.fog_density = lerpf(environment.fog_density, _target_fog_density, weight)
		if _target_fog_density > 0.0001:
			environment.fog_depth_begin = 45.0
			environment.fog_depth_end = 260.0

func _update_targets() -> void:
	var clock := get_node_or_null("/root/WorldClock")
	if clock == null:
		return
	_last_hour = int(clock.hour)
	_last_minute_of_day = _last_hour * 60 + int(clock.minute)
	var h := float(clock.hour) + float(clock.minute) / 60.0
	var date_time: Dictionary = clock.call("get_datetime")
	var solar_times := _get_solar_times(date_time)
	var sunrise := float(solar_times.get("sunrise", 6.0))
	var sunset := float(solar_times.get("sunset", 18.0))
	var daylight_duration := maxf(1.0, sunset - sunrise)
	var daylight := clampf(sin((h - sunrise) * PI / daylight_duration), 0.0, 1.0)
	_daylight_factor = daylight
	_target_energy = lerpf(night_energy, daylight_energy, daylight)
	_target_ambient = lerpf(0.16, 0.78, daylight)
	_target_ambient_color = Color(0.24, 0.31, 0.48).lerp(Color(0.78, 0.82, 0.86), daylight)

	# À Libreville, proche de l'équateur, l'aube et le crépuscule varient peu
	# selon les saisons. Les fenêtres suivent néanmoins le calcul solaire annuel.
	var night_color := Color(0.055, 0.085, 0.16)
	var dawn_color := Color(0.95, 0.48, 0.30)
	var noon_color := Color(0.62, 0.76, 0.88)
	var dawn_start := sunrise - 0.70
	var dawn_end := sunrise + 1.00
	var dusk_start := sunset - 1.00
	var dusk_end := sunset + 0.70
	if h < dawn_start or h >= dusk_end:
		_target_color = night_color
	elif h < dawn_end:
		_target_color = night_color.lerp(dawn_color, _smooth_curve((h - dawn_start) / maxf(0.01, dawn_end - dawn_start)))
	elif h < dusk_start:
		var midday := (sunrise + sunset) * 0.5
		if h < midday:
			var morning_progress := (h - dawn_end) / maxf(0.01, midday - dawn_end)
			_target_color = dawn_color.lerp(noon_color, _smooth_curve(morning_progress))
		else:
			var evening_progress := (h - midday) / maxf(0.01, dusk_start - midday)
			_target_color = noon_color.lerp(dawn_color, _smooth_curve(evening_progress))
	else:
		_target_color = dawn_color.lerp(night_color, _smooth_curve((h - dusk_start) / maxf(0.01, dusk_end - dusk_start)))

	var sun_warmth := 1.0 - _smooth_curve(clampf(daylight * 1.8, 0.0, 1.0))
	_target_sun_color = Color(1.0, 0.72, 0.50).lerp(Color(1.0, 0.96, 0.86), 1.0 - sun_warmth)
	_apply_weather_to_targets()
	if _sun != null:
		_sun.rotation_degrees.x = ((h - sunrise) / daylight_duration) * 180.0 - 90.0

func _get_solar_times(date_time: Dictionary) -> Dictionary:
	# Approximation solaire pour Libreville (0,39° N ; 9,45° E), fuseau UTC+1.
	# Elle tient compte de la déclinaison annuelle et de l'équation du temps.
	var year := int(date_time.get("year", 2026))
	var month := int(date_time.get("month", 1))
	var day := int(date_time.get("day", 1))
	var month_days := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	if year % 4 == 0 and (year % 100 != 0 or year % 400 == 0):
		month_days[1] = 29
	var day_of_year := day
	for index in range(clampi(month - 1, 0, 11)):
		day_of_year += int(month_days[index])
	var annual_angle := TAU * float(day_of_year - 1) / 365.2422
	var declination := deg_to_rad(23.439) * sin(TAU * float(284 + day_of_year) / 365.2422)
	var equation_angle := TAU * float(day_of_year - 81) / 364.0
	var equation_of_time := 9.87 * sin(2.0 * equation_angle) - 7.53 * cos(equation_angle) - 1.5 * sin(equation_angle)
	var latitude := deg_to_rad(0.39)
	var hour_angle_cos := clampf(-tan(latitude) * tan(declination), -1.0, 1.0)
	var hour_angle_degrees := rad_to_deg(acos(hour_angle_cos))
	var solar_noon_local := 12.0 - (4.0 * (9.45 - 15.0) + equation_of_time) / 60.0
	var half_day := hour_angle_degrees / 15.0
	return {
		"sunrise": solar_noon_local - half_day,
		"sunset": solar_noon_local + half_day
	}

func _smooth_curve(value: float) -> float:
	var t := clampf(value, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)



func _update_sky(delta: float) -> void:
	if _sky_material == null:
		return
	var approaching_storm_cover := 0.42 + _pre_storm_factor * 0.48 if _pre_storm_factor > 0.0 else _weather_cloud_cover
	var target_cloud_cover := maxf(_weather_cloud_cover, approaching_storm_cover)
	_current_cloud_cover = lerpf(_current_cloud_cover, target_cloud_cover, clampf(delta * 0.32, 0.0, 1.0))
	_sky_material.set_shader_parameter("cloud_cover", _current_cloud_cover)
	_sky_material.set_shader_parameter("zenith_color", _target_color.darkened(0.28))
	_sky_material.set_shader_parameter("horizon_color", _target_color)
	_sky_material.set_shader_parameter("cloud_opacity", clampf(0.72 + _weather_rain_intensity * 0.25, 0.0, 1.0))
	var night_cloud := Color(0.16, 0.19, 0.27)
	var daylight_cloud := Color(0.88, 0.91, 0.93)
	_sky_material.set_shader_parameter("cloud_color", night_cloud.lerp(daylight_cloud, _daylight_factor))
	_sky_material.set_shader_parameter("cloud_wind_direction", _wind_direction_2d)
	_sky_material.set_shader_parameter("cloud_speed", 0.002 + _wind_speed_mps * 0.0018)
	_sky_material.set_shader_parameter("night_factor", 1.0 - smoothstep(0.02, 0.32, _daylight_factor))
	var clock := get_node_or_null("/root/WorldClock")
	if clock != null:
		var hour_angle := (float(clock.hour) + float(clock.minute) / 60.0 - 18.0) * TAU / 24.0
		var moon_direction := Vector3(cos(hour_angle) * 0.42, sin(hour_angle) * 0.78, -0.46).normalized()
		_sky_material.set_shader_parameter("moon_direction", moon_direction)
		var date_time: Dictionary = clock.call("get_datetime")
		_sky_material.set_shader_parameter("moon_phase", _get_lunar_phase(date_time))

func _get_lunar_phase(date_time: Dictionary) -> float:
	# Approximation astronomique basée sur le jour julien et le cycle synodique moyen.
	var year := int(date_time.get("year", 2026))
	var month := int(date_time.get("month", 1))
	var day := int(date_time.get("day", 1))
	var a := int((14 - month) / 12)
	var adjusted_year := year + 4800 - a
	var adjusted_month := month + 12 * a - 3
	var julian_day := day + int((153 * adjusted_month + 2) / 5) + 365 * adjusted_year + int(adjusted_year / 4) - int(adjusted_year / 100) + int(adjusted_year / 400) - 32045
	return fposmod(float(julian_day) - 2451550.1, 29.530588853) / 29.530588853

func _update_lightning(delta: float) -> void:
	if _weather_type != "storm":
		_lightning_flash = 0.0
		_lightning_elapsed = 0.0
		_lightning_duration = 0.0
		_lightning_cooldown = maxf(_lightning_cooldown, 4.0)
		return
	if _lightning_duration <= 0.0:
		_lightning_cooldown -= delta
		if _lightning_cooldown <= 0.0:
			_lightning_cooldown = randf_range(8.0, 22.0)
			_lightning_duration = randf_range(0.22, 0.48)
			_lightning_elapsed = 0.0
			_lightning_peak = randf_range(3.5, 6.5)
			return
	_lightning_elapsed += delta
	if _lightning_elapsed >= _lightning_duration:
		_lightning_duration = 0.0
		_lightning_flash = 0.0
		return
	# Éclair bref, avec une seconde pulsation irrégulière.
	var decay := exp(-_lightning_elapsed * 13.0)
	var flicker := 0.68 + 0.32 * pow(sin(_lightning_elapsed * 31.0), 2.0)
	_lightning_flash = _lightning_peak * decay * flicker

func _update_lightning_fill() -> void:
	if _lightning_light == null:
		return
	_lightning_light.light_energy = _lightning_flash * 1.8
	if is_instance_valid(_lightning_anchor):
		_lightning_light.global_position = _lightning_anchor.global_position + Vector3(0.0, 38.0, 0.0)

func _on_weather_changed(state: Dictionary) -> void:
	_weather_type = str(state.get("type", "cloudy"))
	var wind_direction: Variant = state.get("wind_direction", Vector3(-0.707, 0.0, 0.707))
	if wind_direction is Vector3:
		_wind_direction_2d = Vector2((wind_direction as Vector3).x, (wind_direction as Vector3).z).normalized()
	_wind_speed_mps = clampf(float(state.get("wind_speed_mps", 3.0)), 0.0, 20.0)
	_weather_cloud_cover = clampf(float(state.get("cloud_cover", 0.0)), 0.0, 1.0)
	_weather_rain_intensity = clampf(float(state.get("rain_intensity", 0.0)), 0.0, 1.0)
	_update_targets()

func _on_wind_changed(state: Dictionary) -> void:
	_pre_storm_factor = clampf(float(state.get("pre_storm_progress", 0.0)), 0.0, 1.0) if bool(state.get("pre_storm", false)) else 0.0
	_update_targets()

func _apply_weather_to_targets() -> void:
	# Les nuages et les averses atténuent la lumière directe sans éteindre le jour.
	var cloud_dim := _weather_cloud_cover * 0.34
	var rain_dim := _weather_rain_intensity * 0.18
	_target_energy *= 1.0 - cloud_dim - rain_dim - _pre_storm_factor * 0.14
	_target_ambient *= 1.0 - _weather_cloud_cover * 0.16 - _pre_storm_factor * 0.08
	_target_ambient_color = _target_ambient_color.lerp(Color(0.58, 0.64, 0.70), _weather_cloud_cover * 0.34)
	# Brume tropicale légère, renforcée par les nuages et les précipitations.
	# Le seuil évite d'activer un brouillard visible par temps clair.
	_target_fog_density = 0.00006 + _weather_cloud_cover * 0.00032 + _weather_rain_intensity * 0.00090
	var overcast := Color(0.48, 0.55, 0.60)
	_target_color = _target_color.lerp(overcast, _weather_cloud_cover * 0.42)
	_target_sun_color = _target_sun_color.lerp(Color(0.68, 0.73, 0.78), _weather_cloud_cover * 0.58)

func _apply_immediately() -> void:
	if _sun == null or _world_environment == null:
		return
	_sun.light_energy = _target_energy
	_sun.light_color = _target_sun_color
	if _world_environment.environment != null:
		_world_environment.environment.ambient_light_energy = _target_ambient
		_world_environment.environment.ambient_light_color = _target_ambient_color
		_world_environment.environment.background_color = _target_color
		_world_environment.environment.fog_light_color = _target_color.darkened(0.18)
		_world_environment.environment.fog_enabled = _target_fog_density > 0.0001
		_world_environment.environment.fog_density = _target_fog_density
		if _target_fog_density > 0.0001:
			_world_environment.environment.fog_depth_begin = 45.0
			_world_environment.environment.fog_depth_end = 260.0
