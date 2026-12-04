class_name VehicleRepairSystem
extends Node

const COST_PER_HEALTH := {"engine": 42.0, "transmission": 36.0, "steering": 31.0, "suspension": 26.0, "tire": 18.0, "cooling": 24.0, "body": 12.0, "glass": 16.0, "door": 21.0, "light": 10.0}
const CLASS_MULTIPLIER := {"compact": 0.85, "sedan": 1.0, "suv": 1.2, "pickup": 1.25, "truck": 1.75}
signal estimate_ready(estimate: Dictionary)
signal repair_completed(receipt: Dictionary)
@export var damage_manager: VehicleDamageManager
@export_range(0.0, 10000000.0, 100.0) var diagnostic_fee := 250.0

func _ready() -> void:
	if damage_manager == null:
		damage_manager = get_parent() as VehicleDamageManager

func inspect_damage() -> Dictionary:
	if damage_manager == null:
		return {"available": false, "reason": "damage_manager_missing"}
	var items: Array[Dictionary] = []
	var subtotal := 0.0
	for id in damage_manager.components:
		var c: VehicleComponentHealth = damage_manager.components[id]
		if c.health < c.max_health or c.detached:
			var missing := c.max_health - c.health
			var cost := _cost(c, missing)
			items.append({"component_id": String(c.component_id), "type": String(c.component_type), "health": c.health, "max_health": c.max_health, "detached": c.detached, "estimated_cost": cost})
			subtotal += cost
	var quote := {"available": true, "vehicle_id": damage_manager.vehicle_id, "items": items, "subtotal": subtotal, "diagnostic_fee": diagnostic_fee if not items.is_empty() else 0.0, "total": subtotal + (diagnostic_fee if not items.is_empty() else 0.0)}
	estimate_ready.emit(quote)
	return quote

func repair_components(ids: Array[StringName], budget: float = INF) -> Dictionary:
	if damage_manager == null:
		return {"success": false, "reason": "damage_manager_missing", "cost": 0.0}
	var repaired: Array[String] = []
	var total := 0.0
	for id in ids:
		var c := damage_manager.get_component(id)
		if c == null:
			continue
		var missing := c.max_health - c.health
		if missing <= 0.0 and not c.detached:
			continue
		var cost := _cost(c, missing)
		if total + cost > budget:
			continue
		total += cost
		c.repair(missing)
		c.detached = false
		if c.component_type == &"glass":
			c.state = &"intact"
			damage_manager.glass_state_changed.emit(id, &"intact")
		if id == &"engine" and c.health > 0.0 and damage_manager.radiator_temperature < 1.0:
			damage_manager.engine_running = true
		damage_manager.component_state_changed.emit(id)
		repaired.append(String(id))
	if not repaired.is_empty():
		damage_manager.drivetrain_state_changed.emit(damage_manager.get_driving_modifiers())
	var receipt := {"success": not repaired.is_empty(), "repaired": repaired, "cost": total}
	if repaired.is_empty():
		receipt["reason"] = "nothing_repaired_or_budget_too_low"
	repair_completed.emit(receipt)
	return receipt

func repair_all(budget: float = INF) -> Dictionary:
	if damage_manager == null:
		return {"success": false, "reason": "damage_manager_missing", "cost": 0.0}
	var ids: Array[StringName] = []
	for id in damage_manager.components:
		ids.append(StringName(id))
	return repair_components(ids, budget)

func _cost(c: VehicleComponentHealth, missing: float) -> float:
	var rate := float(COST_PER_HEALTH.get(String(c.component_type), 15.0))
	var multiplier := float(CLASS_MULTIPLIER.get(damage_manager.vehicle_class, 1.0))
	var detachment := 1.35 if c.detached else 1.0
	return snappedf(maxf(missing, 0.0) * rate * multiplier * detachment, 1.0)
