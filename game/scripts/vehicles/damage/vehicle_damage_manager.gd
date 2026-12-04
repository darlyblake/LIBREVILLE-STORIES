class_name VehicleDamageManager
extends Node3D

signal impact_processed(impact: Dictionary)
signal component_damaged(component_id: StringName, damage: float, health: float)
signal drivetrain_state_changed(state: Dictionary)
signal glass_state_changed(component_id: StringName, state: StringName)
signal part_detached(component_id: StringName)
signal component_state_changed(component_id: StringName)
signal damage_state_restored

const COMPONENT_SPECS := {
	"engine": ["engine", 100.0, 185000.0],
	"transmission": ["transmission", 100.0, 220000.0],
	"steering": ["steering", 100.0, 155000.0],
	"suspension_fl": ["suspension", 100.0, 125000.0],
	"suspension_fr": ["suspension", 100.0, 125000.0],
	"suspension_rl": ["suspension", 100.0, 135000.0],
	"suspension_rr": ["suspension", 100.0, 135000.0],
	"tire_fl": ["tire", 100.0, 45000.0],
	"tire_fr": ["tire", 100.0, 45000.0],
	"tire_rl": ["tire", 100.0, 45000.0],
	"tire_rr": ["tire", 100.0, 45000.0],
	"radiator": ["cooling", 100.0, 95000.0],
	"body_front": ["body", 100.0, 310000.0],
	"body_left": ["body", 100.0, 340000.0],
	"body_right": ["body", 100.0, 340000.0],
	"body_rear": ["body", 100.0, 330000.0],
	"windshield": ["glass", 100.0, 52000.0],
	"headlight_fl": ["light", 100.0, 24000.0],
	"headlight_fr": ["light", 100.0, 24000.0],
	"taillight_rl": ["light", 100.0, 21000.0],
	"taillight_rr": ["light", 100.0, 21000.0]
}
const DURABILITY := {"compact": 0.82, "sedan": 0.95, "suv": 1.22, "pickup": 1.28, "truck": 1.72}
const DOOR_PATTERNS := ["door", "porte", "driver_door", "passenger_door"]
const GLASS_PATTERNS := ["window", "glass", "vitre", "windshield", "windscreen", "parebrise"]

@export var vehicle_id := "vehicle"
@export_enum("compact", "sedan", "suv", "pickup", "truck") var vehicle_class := "sedan"
@export_range(300.0, 30000.0, 50.0) var vehicle_mass_kg := 1500.0
@export var vehicle_model_path: NodePath = ^"../VehicleModel"
@export var impact_cooldown_seconds := 0.12
var components: Dictionary = {}
var radiator_temperature := 0.0
var engine_running := true
var _impact_cooldown := 0.0
var detected_door_count := 0
var detected_glass_count := 0
var door_local_positions: Dictionary = {}

func _ready() -> void:
	_sync_vehicle_identity()
	initialize_components()

func _sync_vehicle_identity() -> void:
	var vehicle := get_parent()
	if vehicle == null:
		return
	if vehicle is VehicleBody3D:
		vehicle_mass_kg = (vehicle as VehicleBody3D).mass
	var profile := String(vehicle.get("vehicle_profile_id")) if vehicle.get("vehicle_profile_id") != null else ""
	if profile.contains("compact") or profile.contains("hatch") or profile.contains("city"):
		vehicle_class = "compact"
	elif profile.contains("suv") or profile.contains("offroad") or profile.contains("4x4"):
		vehicle_class = "suv"
	elif profile.contains("pickup"):
		vehicle_class = "pickup"
	elif profile.contains("truck") or profile.contains("tractor") or profile.contains("tipper"):
		vehicle_class = "truck"
	elif not profile.is_empty():
		vehicle_class = "sedan"
	var model := vehicle.get_node_or_null("VehicleModel")
	if model != null and model.get("vehicle_id") != null:
		vehicle_id = String(model.get("vehicle_id"))
	elif not profile.is_empty():
		vehicle_id = profile

func _process(delta: float) -> void:
	_impact_cooldown = maxf(_impact_cooldown - delta, 0.0)

func initialize_components() -> void:
	components.clear()
	for key in COMPONENT_SPECS:
		_add_component(StringName(key), COMPONENT_SPECS[key][0], COMPONENT_SPECS[key][1], COMPONENT_SPECS[key][2])
	detected_door_count = 0
	detected_glass_count = 0
	door_local_positions.clear()
	var model := get_node_or_null(vehicle_model_path)
	if model != null:
		_scan_model(model)
	print("Dégâts véhicule %s : %d portière(s), %d élément(s) vitré(s), %d composants" % [vehicle_id, detected_door_count, detected_glass_count, components.size()])

func _add_component(id: StringName, kind: String, health: float, resistance: float) -> void:
	var component := VehicleComponentHealth.new()
	component.component_id = id
	component.component_type = StringName(kind)
	component.max_health = health
	component.health = health
	component.resistance_joules = resistance
	component.health_changed.connect(_on_component_health_changed)
	components[id] = component

func _scan_model(node: Node, parent_is_door: bool = false, parent_is_glass: bool = false) -> void:
	var normalized := String(node.name).to_lower().replace("-", "_").replace(" ", "_")
	var is_door := _is_door_name(normalized) and not _is_detail_name(normalized)
	var is_glass := _is_glass_name(normalized) and not _is_detail_name(normalized)
	if is_door and not parent_is_door:
		var id := _make_component_id(normalized, "door")
		if not components.has(id):
			_add_component(id, "door", 100.0, 90000.0)
			door_local_positions[id] = to_local(node.global_position)
			detected_door_count += 1
	if is_glass and not parent_is_glass:
		var id := _make_component_id(normalized, "glass")
		if not components.has(id):
			_add_component(id, "glass", 100.0, 35000.0)
			detected_glass_count += 1
	for child in node.get_children():
		_scan_model(child, parent_is_door or is_door, parent_is_glass or is_glass)

func _is_door_name(value: String) -> bool:
	for pattern in DOOR_PATTERNS:
		if value.contains(pattern):
			return true
	return false

func _is_glass_name(value: String) -> bool:
	for pattern in GLASS_PATTERNS:
		if value.contains(pattern):
			return true
	return false

func _is_detail_name(value: String) -> bool:
	return value.contains("handle") or value.contains("hinge") or value.contains("poignee") or value.contains("wiper") or value.contains("essuie")

func _make_component_id(value: String, prefix: String) -> StringName:
	var clean := value.to_lower().replace(" ", "_").replace("-", "_")
	clean = clean.replace("mesh", "").replace("geometry", "").strip_edges()
	return StringName(prefix + "_" + clean)

func get_component(id: StringName) -> VehicleComponentHealth:
	return components.get(id) as VehicleComponentHealth

func apply_collision(relative_speed_mps: float, impact_normal: Vector3, local_point: Vector3, other_mass_kg: float = 0.0, explicit_component: StringName = &"") -> Dictionary:
	if _impact_cooldown > 0.0 or relative_speed_mps < 2.5:
		return {"applied": false, "reason": "threshold_or_cooldown", "damage": 0.0}
	var effective_mass := vehicle_mass_kg
	if other_mass_kg > 0.0:
		effective_mass = vehicle_mass_kg * other_mass_kg / (vehicle_mass_kg + other_mass_kg)
	var energy := 0.5 * effective_mass * pow(relative_speed_mps, 2.0)
	var id := explicit_component if not explicit_component.is_empty() else resolve_impact_component(local_point, impact_normal)
	var component := get_component(id)
	if component == null:
		return {"applied": false, "reason": "component_not_found", "component_id": String(id), "damage": 0.0}
	var durability := float(DURABILITY.get(vehicle_class, 1.0))
	var normalized := energy / maxf(component.resistance_joules * durability, 1.0)
	var amount := clampf((normalized - 0.035) * 72.0, 0.0, 62.0)
	if amount <= 0.0:
		return {"applied": false, "reason": "minor_contact", "damage": 0.0}
	var applied := component.apply_damage(amount)
	_impact_cooldown = impact_cooldown_seconds
	_update_runtime_state(id)
	var result := {"applied": applied > 0.0, "component_id": String(id), "damage": applied, "health": component.health, "energy_joules": energy, "impact_point": local_point, "impact_normal": impact_normal.normalized(), "relative_speed_mps": relative_speed_mps}
	impact_processed.emit(result)
	return result

func resolve_impact_component(point: Vector3, normal: Vector3) -> StringName:
	if absf(normal.x) > absf(normal.z) * 1.25:
		var nearest_id: StringName = &""
		var nearest_distance := INF
		for door_id in door_local_positions:
			var door_position: Vector3 = door_local_positions[door_id]
			if signf(door_position.x) != signf(point.x):
				continue
			var distance := absf(door_position.z - point.z)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_id = door_id
		if not nearest_id.is_empty() and nearest_distance < 1.35:
			return nearest_id
		return &"body_left" if point.x < 0.0 else &"body_right"
	if point.z < -0.15:
		return &"body_front"
	if point.z > 0.15:
		return &"body_rear"
	return &"body_left" if point.x < 0.0 else &"body_right"

func get_driving_modifiers() -> Dictionary:
	var engine := _health_ratio(&"engine")
	var transmission := _health_ratio(&"transmission")
	var steering := _health_ratio(&"steering")
	var tires := _average_health([&"tire_fl", &"tire_fr", &"tire_rl", &"tire_rr"])
	var suspension := _average_health([&"suspension_fl", &"suspension_fr", &"suspension_rl", &"suspension_rr"])
	var radiator := _health_ratio(&"radiator")
	return {"engine_power": 0.0 if not engine_running or engine <= 0.0 else lerpf(0.35, 1.0, engine), "transmission_efficiency": lerpf(0.42, 1.0, transmission), "steering_response": lerpf(0.5, 1.0, steering), "suspension_stability": lerpf(0.55, 1.0, suspension), "tire_grip": lerpf(0.2, 1.0, tires), "overheating": radiator <= 0.0 or radiator_temperature >= 1.0, "engine_stalled": not engine_running or engine <= 0.0}

func update_thermal_state(delta: float, engine_load: float, cooling_factor: float = 0.22) -> void:
	var radiator := _health_ratio(&"radiator")
	radiator_temperature = clampf(radiator_temperature + (maxf(engine_load, 0.0) * (0.09 + (1.0 - radiator) * 0.12) - maxf(cooling_factor, 0.0) * radiator) * delta, 0.0, 1.25)
	if radiator_temperature >= 1.0:
		engine_running = false

func puncture_tire(corner: StringName) -> bool:
	var component := get_component(StringName("tire_" + String(corner).to_lower()))
	if component == null: return false
	component.apply_damage(component.health)
	_update_runtime_state(component.component_id)
	return true

func set_component_detached(id: StringName, detached: bool = true) -> bool:
	var component := get_component(id)
	if component == null or component.detached == detached: return false
	component.detached = detached
	if detached: part_detached.emit(id)
	component_state_changed.emit(id)
	return true

func get_damage_summary() -> Dictionary:
	var result := {}
	for id in components:
		var c: VehicleComponentHealth = components[id]
		result[String(id)] = {"health": c.health, "max_health": c.max_health, "type": String(c.component_type), "state": String(c.state), "detached": c.detached}
	return result

func to_save_data() -> Dictionary:
	var saved := {}
	for id in components:
		saved[String(id)] = (components[id] as VehicleComponentHealth).to_dict()
	return {"schema_version": 2, "vehicle_id": vehicle_id, "vehicle_class": vehicle_class, "vehicle_mass_kg": vehicle_mass_kg, "engine_running": engine_running, "radiator_temperature": radiator_temperature, "components": saved}

func load_save_data(data: Dictionary) -> bool:
	if int(data.get("schema_version", 0)) not in [1, 2] or String(data.get("vehicle_id", "")) != vehicle_id: return false
	var saved: Dictionary = data.get("components", {})
	for key in saved:
		var c := get_component(StringName(key))
		if c == null and String(key).begins_with("door_"):
			_add_component(StringName(key), "door", 100.0, 90000.0)
			c = get_component(StringName(key))
		if c != null and saved[key] is Dictionary:
			c.restore(saved[key])
			component_state_changed.emit(c.component_id)
	vehicle_class = String(data.get("vehicle_class", vehicle_class))
	vehicle_mass_kg = maxf(float(data.get("vehicle_mass_kg", vehicle_mass_kg)), 300.0)
	engine_running = bool(data.get("engine_running", engine_running))
	radiator_temperature = clampf(float(data.get("radiator_temperature", 0.0)), 0.0, 1.25)
	drivetrain_state_changed.emit(get_driving_modifiers())
	damage_state_restored.emit()
	return true

func _health_ratio(id: StringName) -> float:
	var c := get_component(id)
	return 1.0 if c == null else c.health / maxf(c.max_health, 0.001)

func _average_health(ids: Array[StringName]) -> float:
	var sum := 0.0
	var count := 0
	for id in ids:
		var c := get_component(id)
		if c != null:
			sum += c.health / maxf(c.max_health, 0.001)
			count += 1
	return 1.0 if count == 0 else sum / float(count)

func _update_runtime_state(id: StringName) -> void:
	var c := get_component(id)
	if c == null: return
	if c.component_type == &"glass":
		var state: StringName = &"broken" if c.health <= 28.0 else (&"cracked" if c.health <= 70.0 else &"intact")
		c.state = state
		glass_state_changed.emit(id, state)
	if id == &"engine" and c.health <= 0.0:
		engine_running = false
	drivetrain_state_changed.emit(get_driving_modifiers())
	component_state_changed.emit(id)

func _on_component_health_changed(id: StringName, previous: float, current: float) -> void:
	if current < previous:
		component_damaged.emit(id, previous - current, current)
