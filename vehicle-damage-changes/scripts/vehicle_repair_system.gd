class_name VehicleRepairSystem
extends Node

const COMPONENT_COST_PER_POINT := {
	"engine": 42.0,
	"transmission": 36.0,
	"steering": 31.0,
	"suspension": 26.0,
	"tire": 18.0,
	"cooling": 24.0,
	"body": 12.0,
	"glass": 16.0,
	"door": 21.0,
	"light": 10.0
}
const VEHICLE_COST_MULTIPLIER := {
	"compact": 0.85,
	"sedan": 1.0,
	"suv": 1.2,
	"pickup": 1.25,
	"truck": 1.75
}

signal estimate_ready(estimate: Dictionary)
signal repair_completed(receipt: Dictionary)

@export var damage_manager: VehicleDamageManager
@export_range(0.0, 10000000.0, 100.0) var diagnostic_fee: float = 250.0

func _ready() -> void:
	if damage_manager == null:
		damage_manager = get_parent() as VehicleDamageManager

func inspect_damage() -> Dictionary:
	if damage_manager == null:
		return {"available": false, "reason": "damage_manager_missing"}
	var damaged: Array[Dictionary] = []
	for component_id in damage_manager.components:
		var component: VehicleComponentHealth = damage_manager.components[component_id]
		if component.health < component.max_health or component.detached:
			var missing := component.max_health - component.health
			var cost := _component_repair_cost(component, missing)
			damaged.append({
				"component_id": String(component.component_id),
				"type": String(component.component_type),
				"health": component.health,
				"max_health": component.max_health,
				"detached": component.detached,
				"estimated_cost": cost
			})
	var estimate := {"available": true, "vehicle_id": damage_manager.vehicle_id, "items": damaged, "subtotal": _estimate(damaged), "diagnostic_fee": diagnostic_fee if not damaged.is_empty() else 0.0}
	estimate["total"] = float(estimate["subtotal"]) + float(estimate["diagnostic_fee"])
	estimate_ready.emit(estimate)
	return estimate

func repair_components(component_ids: Array[StringName], budget: float = INF) -> Dictionary:
	if damage_manager == null:
		return {"success": false, "reason": "damage_manager_missing", "cost": 0.0}
	var repaired: Array[String] = []
	var total_cost := 0.0
	for component_id in component_ids:
		var component := damage_manager.get_component(component_id)
		if component == null:
			continue
		var missing := component.max_health - component.health
		if missing <= 0.0 and not component.detached:
			continue
		var cost := _component_repair_cost(component, missing)
		if total_cost + cost > budget:
			continue
		total_cost += cost
		component.repair(missing)
		component.detached = false
		damage_manager.component_state_changed.emit(component_id)
		if component.component_type == &"glass":
			component.state = &"intact"
			damage_manager.glass_state_changed.emit(component_id, &"intact")
		if component_id == &"engine" and component.health > 0.0 and damage_manager.radiator_temperature < 1.0:
			damage_manager.engine_running = true
		repaired.append(String(component_id))
	var receipt := {"success": not repaired.is_empty(), "repaired": repaired, "cost": total_cost}
	if repaired.is_empty():
		receipt["reason"] = "nothing_repaired_or_budget_too_low"
	else:
		damage_manager.drivetrain_state_changed.emit(damage_manager.get_driving_modifiers())
	repair_completed.emit(receipt)
	return receipt

func repair_all(budget: float = INF) -> Dictionary:
	if damage_manager == null:
		return {"success": false, "reason": "damage_manager_missing", "cost": 0.0}
	var component_ids: Array[StringName] = []
	for component_id in damage_manager.components:
		component_ids.append(StringName(component_id))
	return repair_components(component_ids, budget)

func _component_repair_cost(component: VehicleComponentHealth, missing_health: float) -> float:
	var rate: float = COMPONENT_COST_PER_POINT.get(String(component.component_type), 15.0)
	var vehicle_multiplier: float = VEHICLE_COST_MULTIPLIER.get(damage_manager.vehicle_class, 1.0)
	var detachment_surcharge := 1.35 if component.detached else 1.0
	var labor := 1.0 if missing_health <= 0.0 else 0.8 + (missing_health / component.max_health) * 0.2
	return snappedf(missing_health * rate * vehicle_multiplier * detachment_surcharge * labor, 1.0)

func _estimate(items: Array[Dictionary]) -> float:
	var total := 0.0
	for item in items:
		total += float(item["estimated_cost"])
	return total
