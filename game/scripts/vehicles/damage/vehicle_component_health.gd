class_name VehicleComponentHealth
extends RefCounted

signal health_changed(component_id: StringName, previous: float, current: float)

var component_id: StringName = &""
var component_type: StringName = &"body"
var max_health: float = 100.0
var health: float = 100.0
var resistance_joules: float = 100000.0
var detached: bool = false
var state: StringName = &"intact"

func apply_damage(amount: float) -> float:
	var previous := health
	health = clampf(health - maxf(amount, 0.0), 0.0, max_health)
	if is_zero_approx(health):
		state = &"destroyed"
	if not is_equal_approx(previous, health):
		health_changed.emit(component_id, previous, health)
	return previous - health

func repair(amount: float = INF) -> void:
	var previous := health
	health = clampf(health + maxf(amount, 0.0), 0.0, max_health)
	if health > 0.0:
		state = &"intact"
	if not is_equal_approx(previous, health):
		health_changed.emit(component_id, previous, health)

func restore(data: Dictionary) -> void:
	var previous := health
	health = clampf(float(data.get("health", max_health)), 0.0, max_health)
	detached = bool(data.get("detached", false))
	state = StringName(data.get("state", "intact"))
	if not is_equal_approx(previous, health):
		health_changed.emit(component_id, previous, health)

func to_dict() -> Dictionary:
	return {"health": health, "max_health": max_health, "detached": detached, "state": String(state)}
