extends SceneTree

const COLLISION_BUILDER := preload("res://game/scripts/ground_road_collision_builder.gd")

func _initialize() -> void:
	var parked_fleet := load("res://game/scripts/parked_vehicle_fleet.gd")
	var traffic_manager := load("res://game/scripts/traffic_manager.gd")
	if COLLISION_BUILDER == null or parked_fleet == null or traffic_manager == null:
		push_error("Baie des Rois : un des scripts de correction ne peut pas être chargé.")
		quit(1)
		return
	print("BAIE_ROAD_GROUND_SCRIPTS_PARSE_OK")
	quit(0)
