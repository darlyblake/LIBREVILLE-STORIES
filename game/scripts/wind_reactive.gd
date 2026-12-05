extends Node3D
## Pivot de vent pour végétation et petits éléments extérieurs.
## Le modèle enfant doit avoir son origine au pied de l'arbre / poteau.

@export_range(0.0, 18.0, 0.5) var max_bend_degrees: float = 8.0
@export_range(0.0, 1.0, 0.05) var gust_sway_degrees: float = 3.0
@export var response_speed: float = 2.8
@export var phase_offset: float = 0.0

var _wind_direction := Vector3(-0.707, 0.0, 0.707)
var _wind_speed_mps := 3.0
var _wind_gust_mps := 0.0
var _current_bend := Vector2.ZERO
var _clock := 0.0

func _ready() -> void:
	add_to_group("wind_affected")
	if phase_offset == 0.0:
		phase_offset = randf_range(0.0, TAU)
	var manager := get_node_or_null("/root/WeatherManager")
	if manager != null:
		if manager.has_signal("wind_changed"):
			manager.wind_changed.connect(_on_wind_changed)
		if manager.has_method("get_wind_state"):
			_on_wind_changed(manager.call("get_wind_state"))

func set_wind(direction: Vector3, speed_mps: float, gust_mps: float) -> void:
	_wind_direction = Vector3(direction.x, 0.0, direction.z).normalized()
	if _wind_direction.length_squared() < 0.001:
		_wind_direction = Vector3(-0.707, 0.0, 0.707)
	_wind_speed_mps = clampf(speed_mps, 0.0, 20.0)
	_wind_gust_mps = clampf(gust_mps, 0.0, 20.0)

func _on_wind_changed(state: Dictionary) -> void:
	var direction: Variant = state.get("direction", _wind_direction)
	if direction is Vector3:
		_wind_direction = (direction as Vector3).normalized()
	_wind_speed_mps = clampf(float(state.get("speed_mps", _wind_speed_mps)), 0.0, 20.0)
	_wind_gust_mps = clampf(float(state.get("gust_mps", _wind_gust_mps)), 0.0, 20.0)

func _process(delta: float) -> void:
	_clock += delta
	# speed_mps inclut déjà la rafale dans WeatherManager : ne pas la compter deux fois.
	var total_wind := clampf(_wind_speed_mps / 20.0, 0.0, 1.0)
	var target_angle := deg_to_rad(max_bend_degrees) * total_wind
	var sway := sin(_clock * (1.2 + _wind_speed_mps * 0.22) + phase_offset)
	var gust_sway := sin(_clock * 3.1 + phase_offset * 1.7) * clampf(_wind_gust_mps / 20.0, 0.0, 1.0)
	var target_x := -_wind_direction.z * target_angle + sway * deg_to_rad(gust_sway_degrees) * total_wind * 0.35 + gust_sway * deg_to_rad(gust_sway_degrees) * 0.45
	var target_z := _wind_direction.x * target_angle + sway * deg_to_rad(gust_sway_degrees) * total_wind * 0.2
	var weight := clampf(delta * response_speed, 0.0, 1.0)
	_current_bend.x = lerpf(_current_bend.x, target_x, weight)
	_current_bend.y = lerpf(_current_bend.y, target_z, weight)
	rotation.x = _current_bend.x
	rotation.z = _current_bend.y
