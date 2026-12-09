extends Node3D
## Flotte de démonstration stationnée près du point de départ, dans la zone déjà jouable.
## Les véhicules restent gelés tant que le joueur ne prend pas le volant.

const FLEET := [
	{"id": "city_hatchback", "offset": Vector3(-9.0, 0.0, -8.0)},
	{"id": "executive_sedan", "offset": Vector3(-3.0, 0.0, -8.0)},
	{"id": "sport_sedan", "offset": Vector3(3.0, 0.0, -8.0)},
	{"id": "urban_suv", "offset": Vector3(9.0, 0.0, -8.0)},
	{"id": "offroad_4x4", "offset": Vector3(-9.0, 0.0, -18.0)},
	{"id": "pickup_traffic", "offset": Vector3(-3.0, 0.0, -18.0)},
	{"id": "luxury_limousine", "offset": Vector3(3.0, 0.0, -18.0)},
	{"id": "tipper_truck", "offset": Vector3(10.0, 0.0, -20.0)},
	{"id": "street-motorcycle", "offset": Vector3(-9.0, 0.0, -27.0), "motorcycle": true},
	{"id": "scooter", "offset": Vector3(-4.0, 0.0, -27.0), "motorcycle": true},
	{"id": "sport-motorcycle", "offset": Vector3(1.0, 0.0, -27.0), "motorcycle": true}
]

@export var wait_for_world_seconds := 90.0

func _ready() -> void:
	call_deferred("_spawn_test_fleet")


func _spawn_test_fleet() -> void:
	var world_map := get_parent().get_node_or_null("WorldMap")
	var elapsed := 0.0

	while elapsed < wait_for_world_seconds:
		if not is_inside_tree():
			return
		if world_map != null and world_map.get("_dem_loaded") == true:
			break
		await get_tree().create_timer(0.5).timeout
		elapsed += 0.5

	if world_map == null or world_map.get("_dem_loaded") != true:
		push_warning("Flotte test : carte V01 non prête, aucun véhicule ne sera placé dans le vide.")
		return

	var player := get_parent().get_node_or_null("Player") as Node3D
	if player == null:
		push_warning("Flotte test : joueur introuvable, véhicules stationnés non créés.")
		return

	elapsed = 0.0
	while player.get("_world_spawn_ready") != true and elapsed < wait_for_world_seconds:
		if not is_inside_tree() or not is_instance_valid(player):
			return
		await get_tree().create_timer(0.5).timeout
		elapsed += 0.5
	if player.get("_world_spawn_ready") != true:
		push_warning("Flotte test : placement du joueur non terminé, génération annulée.")
		return

	var origin := player.global_position
	var spawned_count := 0
	for entry in FLEET:
		var vehicle: VehicleController
		if entry.get("motorcycle", false):
			vehicle = VehicleFactory.create_motorcycle(str(entry.id)) as VehicleController
		else:
			vehicle = VehicleFactory.create_drivable_vehicle(str(entry.id)) as VehicleController
		if vehicle == null:
			push_warning("Flotte test : modèle conduisible indisponible pour %s." % str(entry.id))
			continue

		vehicle.name = "ParkedTest_%s" % str(entry.id)
		add_child(vehicle)
		var offset: Vector3 = entry.offset
		var spawn_position := origin + player.global_transform.basis * offset
		var ground_y := spawn_position.y - 1.0
		if world_map.has_method("terrain_height_at_world"):
			ground_y = float(world_map.call("terrain_height_at_world", spawn_position.x, spawn_position.z))
		vehicle.global_position = Vector3(spawn_position.x, ground_y + 0.85, spawn_position.z)
		vehicle.global_rotation = Vector3(0.0, player.global_rotation.y, 0.0)
		vehicle.freeze = true
		vehicle.can_sleep = true
		vehicle.brake = vehicle.service_brake * 1.6
		vehicle.set_meta("parked_test_vehicle", true)
		spawned_count += 1

	print("LIBREVILLE STORIES | flotte stationnée prête : %d/%d véhicules conduisibles" % [spawned_count, FLEET.size()])
