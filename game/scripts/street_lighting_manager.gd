extends Node
## Allume les lampadaires présents dans le GLB de la carte lorsque la nuit tombe.
## Les sources sont créées uniquement sur les objets dont le nom identifie un luminaire.
## Le nombre de lumières actives est plafonné pour préserver les petites configurations.

const LAMP_NAME_HINTS: Array[String] = [
	"lampadaire", "lamp", "streetlight", "street_light", "streetlamp", "street_lamp",
	"lightpole", "light_pole", "lamp_post", "lamppost", "poteau_eclairage", "candela", "eclairage_public"
]

@export_range(4, 64, 1) var max_active_lights: int = 32
@export_range(30.0, 400.0, 10.0) var activation_radius: float = 220.0
@export_range(6.0, 28.0, 1.0) var light_range: float = 16.0
@export_range(0.2, 4.0, 0.1) var light_energy: float = 1.8
@export var night_start_hour: int = 18
@export var night_end_hour: int = 6

var _world_map: Node
var _player: Node3D
var _lights: Array[OmniLight3D] = []
var _last_night_state: bool = false
var _scan_complete: bool = false
var _refresh_elapsed: float = 0.0
var _weather_cloud_cover: float = 0.0
var _weather_rain_intensity: float = 0.0


func _ready() -> void:
	var scene_root := get_parent()
	_world_map = scene_root.get_node_or_null("WorldMap")
	_player = scene_root.get_node_or_null("Player") as Node3D
	var weather_manager := get_node_or_null("/root/WeatherManager")
	if weather_manager != null and weather_manager.has_signal("weather_changed"):
		if not weather_manager.weather_changed.is_connected(_on_weather_changed):
			weather_manager.weather_changed.connect(_on_weather_changed)
		if weather_manager.has_method("get_weather_state"):
			_on_weather_changed(weather_manager.call("get_weather_state"))
	call_deferred("_wait_and_scan_map")


func _process(delta: float) -> void:
	if not _scan_complete:
		return
	_refresh_elapsed += delta
	if _refresh_elapsed < 1.0:
		return
	_refresh_elapsed = 0.0
	_update_lights()


func _wait_and_scan_map() -> void:
	for frame_index in range(900):
		if not is_inside_tree():
			return
		if _world_map != null and _world_map.get("_dem_loaded") == true:
			break
		await get_tree().process_frame
	if not is_inside_tree():
		return
	if _world_map == null or _world_map.get("_dem_loaded") != true:
		push_warning("StreetLighting : carte non chargée, détection des lampadaires impossible.")
		return
	var map_root: Node3D = _world_map.call("get_loaded_map") as Node3D
	if map_root == null:
		push_warning("StreetLighting : racine de carte introuvable.")
		return
	_discover_lamp_posts(map_root)
	_scan_complete = true
	_update_lights()
	print("LIBREVILLE STORIES | éclairage public : %d lampadaires détectés (maximum actif : %d)" % [_lights.size(), max_active_lights])
	if _lights.is_empty():
		push_warning("StreetLighting : aucun nom de lampadaire reconnu dans le GLB. Les noms des objets du modèle doivent être audités avant de placer des lumières.")


func _discover_lamp_posts(map_root: Node3D) -> void:
	var candidates: Array[Node3D] = []
	var pending: Array[Node] = [map_root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		for child in current.get_children():
			pending.append(child)
		if not current is Node3D or current == map_root:
			continue
		if _is_lamp_name(str(current.name)):
			candidates.append(current as Node3D)

	for candidate in candidates:
		var bounds := _get_candidate_world_bounds(candidate)
		if bounds.size == Vector3.ZERO:
			continue
		var lamp := OmniLight3D.new()
		lamp.name = "RuntimeStreetLight"
		lamp.light_color = Color(1.0, 0.78, 0.48)
		lamp.light_energy = light_energy
		lamp.omni_range = light_range
		lamp.omni_attenuation = 1.35
		lamp.shadow_enabled = false
		add_child(lamp)
		lamp.global_position = Vector3(bounds.get_center().x, bounds.position.y + bounds.size.y * 0.88, bounds.get_center().z)
		lamp.visible = false
		_lights.append(lamp)


func _get_candidate_world_bounds(candidate: Node3D) -> AABB:
	var combined := AABB()
	var found := false
	var pending: Array[Node] = [candidate]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		for child in current.get_children():
			pending.append(child)
		if not current is MeshInstance3D:
			continue
		var mesh_instance := current as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var bounds: AABB = mesh_instance.get_aabb() * mesh_instance.global_transform
		if not found:
			combined = bounds
			found = true
		else:
			combined = combined.merge(bounds)
	return combined if found else AABB()


func _is_lamp_name(value: String) -> bool:
	var normalized := value.to_lower().replace(" ", "_").replace("-", "_")
	for hint in LAMP_NAME_HINTS:
		if normalized.contains(hint):
			return true
	return false


func _on_weather_changed(state: Dictionary) -> void:
	_weather_cloud_cover = clampf(float(state.get("cloud_cover", 0.0)), 0.0, 1.0)
	_weather_rain_intensity = clampf(float(state.get("rain_intensity", 0.0)), 0.0, 1.0)

func _update_lights() -> void:
	var clock := get_node_or_null("/root/WorldClock")
	if clock == null:
		return
	var hour := int(clock.get("hour"))
	var minute := int(clock.get("minute"))
	var time_of_day := float(hour) + float(minute) / 60.0
	# Extinction progressive au crepuscule et a l'aube.
	var evening_factor := clampf((time_of_day - float(night_start_hour - 1)) / 2.0, 0.0, 1.0)
	var morning_factor := 1.0 - clampf((time_of_day - float(night_end_hour - 1)) / 2.0, 0.0, 1.0)
	evening_factor = evening_factor * evening_factor * (3.0 - 2.0 * evening_factor)
	morning_factor = morning_factor * morning_factor * (3.0 - 2.0 * morning_factor)
	var twilight_factor := maxf(evening_factor, morning_factor)
	# Les averses et les nuages très denses peuvent déclencher un éclairage d’appoint en journée.
	var storm_darkness := maxf(_weather_cloud_cover * 0.24, _weather_rain_intensity * 0.38)
	var night_factor := maxf(twilight_factor, storm_darkness)
	var is_night := night_factor > 0.02
	var player_position := _player.global_position if is_instance_valid(_player) else Vector3.ZERO
	var nearby: Array[Dictionary] = []
	if is_night:
		for light in _lights:
			if not is_instance_valid(light):
				continue
			var distance := light.global_position.distance_to(player_position)
			if distance <= activation_radius:
				nearby.append({"light": light, "distance": distance})
		nearby.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return float(a.distance) < float(b.distance)
		)
	var active_count := mini(max_active_lights, nearby.size())
	var active_ids: Dictionary = {}
	for index in range(active_count):
		var light: OmniLight3D = nearby[index].light
		active_ids[light.get_instance_id()] = true
	for light in _lights:
		if is_instance_valid(light):
			var should_be_active := is_night and active_ids.has(light.get_instance_id())
			light.visible = should_be_active
			if should_be_active:
				light.light_energy = light_energy * night_factor
	_last_night_state = is_night
