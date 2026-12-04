extends SceneTree

const DAMAGE_MANAGER_SCRIPT := preload("res://scripts/vehicle_damage_manager.gd")
const COMPONENT_SCRIPT := preload("res://scripts/vehicle_component_health.gd")
const REPAIR_SCRIPT := preload("res://scripts/vehicle_repair_system.gd")
const SAVE_SCRIPT := preload("res://scripts/vehicle_damage_save.gd")
const COLLISION_ADAPTER_SCRIPT := preload("res://scripts/vehicle_collision_damage.gd")
const VISUAL_DAMAGE_SCRIPT := preload("res://scripts/vehicle_visual_damage.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var manager := DAMAGE_MANAGER_SCRIPT.new() as VehicleDamageManager
	root.add_child(manager)
	manager.initialize_components()
	_assert(manager.components.size() >= 24, "component registry initialized")
	var low_impact := manager.apply_collision(1.0, Vector3.FORWARD, Vector3(0.0, 0.0, -1.0))
	_assert(not low_impact["applied"], "low speed contact causes no damage")
	var frontal := manager.apply_collision(20.0, Vector3.FORWARD, Vector3(0.0, 0.0, -1.0))
	_assert(frontal["applied"] and frontal["component_id"] == "body_front", "frontal collision damages front zone")
	_assert(manager.get_component(&"body_front").health < 100.0, "collision reduces part health")
	var adapter_manager := DAMAGE_MANAGER_SCRIPT.new() as VehicleDamageManager
	root.add_child(adapter_manager)
	adapter_manager.initialize_components()
	var collision_adapter := COLLISION_ADAPTER_SCRIPT.new() as VehicleCollisionDamage
	root.add_child(collision_adapter)
	collision_adapter.damage_manager = adapter_manager
	var contact_body := Node3D.new()
	var side_impact := collision_adapter.report_body_contact(contact_body, Vector3(10.0, 0.0, 0.0), Vector3(1.0, 0.0, 0.0), Vector3.RIGHT)
	contact_body.free()
	_assert(side_impact["applied"] and side_impact["component_id"] == "body_right", "collision adapter maps world contact into local damage zone")
	var radiator_before := manager.radiator_temperature
	manager.get_component(&"radiator").apply_damage(65.0)
	manager.update_thermal_state(2.0, 1.0)
	_assert(manager.radiator_temperature > radiator_before, "damaged radiator increases heat")
	manager.puncture_tire(&"fl")
	_assert(manager.get_driving_modifiers()["tire_grip"] < 1.0, "punctured tire reduces grip")
	manager.engine_running = false
	var saved := manager.to_save_data()
	var restored := DAMAGE_MANAGER_SCRIPT.new() as VehicleDamageManager
	root.add_child(restored)
	restored.initialize_components()
	var restored_visual_state: Array[bool] = []
	restored.damage_state_restored.connect(func() -> void: restored_visual_state.append(true))
	_assert(restored.load_save_data(saved), "save state restores for matching vehicle")
	_assert(not restored_visual_state.is_empty(), "restoring a save refreshes attached visual damage")
	var component_state_events: Array[StringName] = []
	restored.component_state_changed.connect(func(component_id: StringName) -> void: component_state_events.append(component_id))
	_assert(restored.set_component_detached(&"door_fl"), "damaged door can be marked detached")
	_assert(component_state_events.has(&"door_fl"), "detachment notifies the visual damage component")
	_assert(restored.get_component(&"body_front").health == manager.get_component(&"body_front").health, "body health persists")
	_assert(restored.get_component(&"tire_fl").health == 0.0, "puncture state persists")
	var repairs := REPAIR_SCRIPT.new() as VehicleRepairSystem
	root.add_child(repairs)
	repairs.damage_manager = restored
	var quote := repairs.inspect_damage()
	_assert(float(quote["total"]) > 0.0, "garage returns a cost estimate")
	var repair := repairs.repair_components([&"tire_fl", &"body_front", &"door_fl"])
	_assert(repair["success"], "selected components can be repaired")
	_assert(not restored.get_component(&"door_fl").detached, "repaired door reattaches")
	_assert(component_state_events.size() >= 2, "repair notifies the visual damage component")
	_assert(restored.get_component(&"tire_fl").health == 100.0, "repaired tire restored")
	_assert(restored.get_component(&"engine").health == 100.0, "unselected components remain unchanged")
	var save_node := SAVE_SCRIPT.new() as VehicleDamageSave
	root.add_child(save_node)
	save_node.damage_manager = restored
	var save_path := "user://damage-test-%s.json" % str(Time.get_ticks_usec())
	_assert(save_node.save_to_path(save_path), "JSON save writes to user data")
	var third := DAMAGE_MANAGER_SCRIPT.new() as VehicleDamageManager
	root.add_child(third)
	third.initialize_components()
	var loader := SAVE_SCRIPT.new() as VehicleDamageSave
	root.add_child(loader)
	loader.damage_manager = third
	_assert(loader.load_from_path(save_path), "JSON save reloads")
	_assert(third.get_component(&"tire_fl").health == 100.0, "repaired state survives JSON roundtrip")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	print("VEHICLE_DAMAGE_TESTS_PASS")
	quit(0)

func _assert(condition: bool, label: String) -> void:
	if not condition:
		push_error("ASSERTION_FAILED: " + label)
		quit(1)
