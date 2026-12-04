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
	"engine": {"type": "engine", "health": 100.0, "resistance": 185000.0},
	"transmission": {"type": "transmission", "health": 100.0, "resistance": 220000.0},
	"steering": {"type": "steering", "health": 100.0, "resistance": 155000.0},
	"suspension_fl": {"type": "suspension", "health": 100.0, "resistance": 125000.0},
	"suspension_fr": {"type": "suspension", "health": 100.0, "resistance": 125000.0},
	"suspension_rl": {"type": "suspension", "health": 100.0, "resistance": 135000.0},
	"suspension_rr": {"type": "suspension", "health": 100.0, "resistance": 135000.0},
	"tire_fl": {"type": "tire", "health": 100.0, "resistance": 45000.0},
	"tire_fr": {"type": "tire", "health": 100.0, "resistance": 45000.0},
	"tire_rl": {"type": "tire", "health": 100.0, "resistance": 45000.0},
	"tire_rr": {"type": "tire", "health": 100.0, "resistance": 45000.0},
	"radiator": {"type": "cooling", "health": 100.0, "resistance": 95000.0},
	"body_front": {"type": "body", "health": 100.0, "resistance": 310000.0},
	"body_left": {"type": "body", "health": 100.0, "resistance": 340000.0},
	"body_right": {"type": "body", "health": 100.0, "resistance": 340000.0},
	"body_rear": {"type": "body", "health": 100.0, "resistance": 330000.0},
	"windshield": {"type": "glass", "health": 100.0, "resistance": 52000.0},
	"window_fl": {"type": "glass", "health": 100.0, "resistance": 30000.0},
	"window_fr": {"type": "glass", "health": 100.0, "resistance": 30000.0},
	"window_rl": {"type": "glass", "health": 100.0, "resistance": 28000.0},
	"window_rr": {"type": "glass", "health": 100.0, "resistance": 28000.0},
	"door_fl": {"type": "door", "health": 100.0, "resistance": 95000.0},
	"door_fr": {"type": "door", "health": 100.0, "resistance": 95000.0},
	"door_rl": {"type": "door", "health": 100.0, "resistance": 85000.0},
	"door_rr": {"type": "door", "health": 100.0, "resistance": 85000.0},
	"headlight_fl": {"type": "light", "health": 100.0, "resistance": 24000.0},
	"headlight_fr": {"type": "light", "health": 100.0, "resistance": 24000.0},
	"taillight_rl": {"type": "light", "health": 100.0, "resistance": 21000.0},
	"taillight_rr": {"type": "light", "health": 100.0, "resistance": 21000.0}
}

const CLASS_DURABILITY := {
	"compact": 0.82,
	"sedan": 0.95,
	"suv": 1.22,
	"pickup": 1.28,
	"truck": 1.72
}
const GLASS_CRACK_HEALTH := 70.0
const GLASS_BREAK_HEALTH := 28.0

@export var vehicle_id: String = "boxy-off-roader"
@export_enum("compact", "sedan", "suv", "pickup", "truck") var vehicle_class: String = "suv"
@export_range(300.0, 20000.0, 50.0) var vehicle_mass_kg: float = 1950.0
@export_range(0.0, 1.0, 0.01) var radiator_temperature: float = 0.0
@export var engine_running: bool = true

var components: Dictionary = {}
var impact_cooldown_seconds: float = 0.12
var _impact_cooldown := 0.0

func _ready() -> void:
	if components.is_empty():
		initialize_components()

func _process(delta: float) -> void:
	_impact_cooldown = maxf(_impact_cooldown - delta, 0.0)

func initialize_components() -> void:
	components.clear()
	for component_key in COMPONENT_SPECS:
		var spec: Dictionary = COMPONENT_SPECS[component_key]
		var component := VehicleComponentHealth.new()
		component.component_id = StringName(component_key)
		component.component_type = StringName(spec["type"])
		component.max_health = float(spec["health"])
		component.health = component.max_health
		component.resistance_joules = float(spec["resistance"])
		components[component.component_id] = component
		component.health_changed.connect(_on_component_health_changed)

func get_component(component_id: StringName) -> VehicleComponentHealth:
	return components.get(component_id) as VehicleComponentHealth

func apply_collision(relative_speed_mps: float, impact_normal: Vector3, local_impact_point: Vector3, other_mass_kg: float = 0.0, explicit_component: StringName = &"") -> Dictionary:
	if _impact_cooldown > 0.0 or relative_speed_mps < 2.5:
		return {"applied": false, "reason": "below_threshold_or_cooldown", "damage": 0.0}
	var effective_mass := vehicle_mass_kg
	if other_mass_kg > 0.0:
		effective_mass = (vehicle_mass_kg * other_mass_kg) / (vehicle_mass_kg + other_mass_kg)
	var energy_joules := 0.5 * effective_mass * pow(relative_speed_mps, 2.0)
	var component_id := explicit_component if not explicit_component.is_empty() else resolve_impact_component(local_impact_point, impact_normal)
	var component := get_component(component_id)
	if component == null:
		return {"applied": false, "reason": "unknown_component", "component_id": String(component_id), "damage": 0.0}
	var durability: float = CLASS_DURABILITY.get(vehicle_class, 1.0)
	var normalized_load := energy_joules / maxf(component.resistance_joules * durability, 1.0)
	var damage := clampf((normalized_load - 0.035) * 72.0, 0.0, 62.0)
	if damage <= 0.0:
		return {"applied": false, "reason": "minor_contact", "component_id": String(component_id), "energy_joules": energy_joules, "damage": 0.0}
	var applied_damage := component.apply_damage(damage)
	_impact_cooldown = impact_cooldown_seconds
	_update_runtime_state(component_id)
	var result := {
		"applied": applied_damage > 0.0,
		"component_id": String(component_id),
		"damage": applied_damage,
		"health": component.health,
		"energy_joules": energy_joules,
		"impact_point": local_impact_point,
		"impact_normal": impact_normal.normalized(),
		"relative_speed_mps": relative_speed_mps
	}
	impact_processed.emit(result)
	return result

func resolve_impact_component(point: Vector3, normal: Vector3) -> StringName:
	var from_front := point.z <= -0.15
	var from_rear := point.z >= 0.15
	if absf(normal.x) > absf(normal.z) * 1.25:
		if point.x < 0.0:
			return &"body_left"
		return &"body_right"
	if from_front:
		return &"body_front"
	if from_rear:
		return &"body_rear"
	return &"body_left" if point.x < 0.0 else &"body_right"

func puncture_tire(corner: StringName) -> bool:
	var component := get_component(StringName("tire_" + String(corner).to_lower()))
	if component == null:
		return false
	component.apply_damage(component.health)
	_update_runtime_state(component.component_id)
	return true

func set_component_detached(component_id: StringName, detached: bool = true) -> bool:
	var component := get_component(component_id)
	if component == null or component.detached == detached:
		return false
	component.detached = detached
	if detached:
		part_detached.emit(component_id)
	component_state_changed.emit(component_id)
	return true

func get_driving_modifiers() -> Dictionary:
	var engine := _health_ratio(&"engine")
	var transmission := _health_ratio(&"transmission")
	var steering := _health_ratio(&"steering")
	var suspension := _average_health([&"suspension_fl", &"suspension_fr", &"suspension_rl", &"suspension_rr"])
	var tire_grip := _average_health([&"tire_fl", &"tire_fr", &"tire_rl", &"tire_rr"])
	var radiator := _health_ratio(&"radiator")
	var overheating := radiator <= 0.0 or radiator_temperature >= 1.0
	return {
		"engine_power": 0.0 if not engine_running or engine <= 0.0 else lerpf(0.35, 1.0, engine),
		"transmission_efficiency": lerpf(0.42, 1.0, transmission),
		"steering_response": lerpf(0.5, 1.0, steering),
		"suspension_stability": lerpf(0.55, 1.0, suspension),
		"tire_grip": lerpf(0.2, 1.0, tire_grip),
		"overheating": overheating,
		"engine_stalled": not engine_running or engine <= 0.0
	}

func update_thermal_state(delta: float, engine_load: float, cooling_factor: float = 0.22) -> void:
	var radiator := _health_ratio(&"radiator")
	var damage_heat := (1.0 - radiator) * 0.12
	var heat_rate := maxf(engine_load, 0.0) * (0.09 + damage_heat)
	var cooling_rate := maxf(cooling_factor, 0.0) * radiator
	radiator_temperature = clampf(radiator_temperature + (heat_rate - cooling_rate) * delta, 0.0, 1.25)
	if radiator_temperature >= 1.0:
		engine_running = false

func stop_engine() -> void:
	engine_running = false
	drivetrain_state_changed.emit(get_driving_modifiers())

func start_engine() -> bool:
	if _health_ratio(&"engine") <= 0.0 or radiator_temperature >= 1.0:
		return false
	engine_running = true
	drivetrain_state_changed.emit(get_driving_modifiers())
	return true

func get_damage_summary() -> Dictionary:
	var result := {}
	for component_id in components:
		var component: VehicleComponentHealth = components[component_id]
		result[String(component_id)] = {
			"health": component.health,
			"max_health": component.max_health,
			"type": String(component.component_type),
			"state": String(component.state),
			"detached": component.detached
		}
	return result

func to_save_data() -> Dictionary:
	var component_data := {}
	for component_id in components:
		component_data[String(component_id)] = (components[component_id] as VehicleComponentHealth).to_dict()
	return {
		"schema_version": 1,
		"vehicle_id": vehicle_id,
		"vehicle_class": vehicle_class,
		"vehicle_mass_kg": vehicle_mass_kg,
		"engine_running": engine_running,
		"radiator_temperature": radiator_temperature,
		"components": component_data
	}

func load_save_data(data: Dictionary) -> bool:
	if int(data.get("schema_version", 0)) != 1 or String(data.get("vehicle_id", "")) != vehicle_id:
		return false
	if components.is_empty():
		initialize_components()
	var component_data: Dictionary = data.get("components", {})
	for key in component_data:
		var component := get_component(StringName(key))
		if component != null and component_data[key] is Dictionary:
			component.restore(component_data[key])
			component_state_changed.emit(component.component_id)
	vehicle_class = String(data.get("vehicle_class", vehicle_class))
	vehicle_mass_kg = maxf(float(data.get("vehicle_mass_kg", vehicle_mass_kg)), 300.0)
	engine_running = bool(data.get("engine_running", engine_running))
	radiator_temperature = clampf(float(data.get("radiator_temperature", 0.0)), 0.0, 1.25)
	drivetrain_state_changed.emit(get_driving_modifiers())
	damage_state_restored.emit()
	return true

func _health_ratio(component_id: StringName) -> float:
	var component := get_component(component_id)
	return 1.0 if component == null else component.health / component.max_health

func _average_health(component_ids: Array[StringName]) -> float:
	var total := 0.0
	var count := 0
	for component_id in component_ids:
		var component := get_component(component_id)
		if component != null:
			total += component.health / component.max_health
			count += 1
	return 1.0 if count == 0 else total / float(count)

func _update_runtime_state(component_id: StringName) -> void:
	var component := get_component(component_id)
	if component == null:
		return
	if component.component_type == &"glass":
		var next_state: StringName = &"broken" if component.health <= GLASS_BREAK_HEALTH else (&"cracked" if component.health <= GLASS_CRACK_HEALTH else &"intact")
		component.state = next_state
		glass_state_changed.emit(component_id, next_state)
	if component.component_type == &"engine" and component.health <= 0.0:
		engine_running = false
	drivetrain_state_changed.emit(get_driving_modifiers())

func _on_component_health_changed(component_id: StringName, previous: float, current: float) -> void:
	var component := get_component(component_id)
	if component != null and current < previous:
		component_damaged.emit(component_id, previous - current, current)
