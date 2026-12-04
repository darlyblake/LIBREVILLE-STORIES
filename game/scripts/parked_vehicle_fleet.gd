extends Node3D
## Flotte de démonstration stationnée près du point de départ, dans la zone déjà jouable.

const FLEET := [
	{"id": "city_hatchback", "offset": Vector3(-9.0, 0.0, -8.0)},
	{"id": "executive_sedan", "offset": Vector3(-3.0, 0.0, -8.0)},
	{"id": "sport_sedan", "offset": Vector3(3.0, 0.0, -8.0)},
	{"id": "urban_suv", "offset": Vector3(9.0, 0.0, -8.0)},
	{"id": "offroad_4x4", "offset": Vector3(-9.0, 0.0, -18.0)},
	{"id": "pickup_traffic", "offset": Vector3(-3.0, 0.0, -18.0)},
	{"id": "luxury_limousine", "offset": Vector3(3.0, 0.0, -18.0)},
	{"id": "tipper_truck", "offset": Vector3(10.0, 0.0, -20.0)}
]

@export var wait_for_world_seconds := 90.0
@export var spawn_distance_from_player := 0.0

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

	var origin: Vector3 = player.global_position
	var terrain_y: float = origin.y - 1.0

	if world_map != null and world_map.has_method("terrain_height_at_world"):
		terrain_y = float(world_map.call("terrain_height_at_world", origin.x, origin.z))

	var spawned_count := 0

	for entry in FLEET:
		var vehicle := VehicleFactory.create_drivable_vehicle(str(entry.id)) as VehicleController

		if vehicle == null:
			push_warning("Flotte test : modèle conduisible indisponible pour %s." % str(entry.id))
			continue

		vehicle.name = "ParkedTest_%s" % str(entry.id)
		add_child(vehicle)

		var offset: Vector3 = entry.offset
		var spawn_position: Vector3 = origin + offset
		var ground: float = terrain_y

		if world_map != null and world_map.has_method("terrain_height_at_world"):
			ground = float(world_map.call("terrain_height_at_world", spawn_position.x, spawn_position.z))

		vehicle.global_position = Vector3(spawn_position.x, ground + 0.55, spawn_position.z)
		vehicle.global_rotation.y = player.global_rotation.y
		vehicle.freeze = true
		vehicle.set_meta("parked_test_vehicle", true)
		spawned_count += 1

	print("LIBREVILLE STORIES | flotte stationnée prête : %d véhicules conduisibles" % spawned_count)
