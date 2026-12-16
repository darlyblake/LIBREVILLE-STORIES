extends Node3D
## Flotte de démonstration stationnée sur l'aire de parking V01, près du bâtiment CLAUD.
## Les véhicules restent gelés tant que le joueur ne prend pas le volant.

const PARKING_SURFACE_NAME := "Parking_Nord_Enrobe"
const PARKING_MARKINGS_NAME := "Parking_Nord_Marquages_Blancs"
const PARKING_SPACING_X := 5.2
const PARKING_SPACING_Z := 7.4
const PARKING_COLUMNS := 6
const FLEET := [
	{"id": "city_hatchback"},
	{"id": "executive_sedan"},
	{"id": "sport_sedan"},
	{"id": "urban_suv"},
	{"id": "offroad_4x4"},
	{"id": "pickup_traffic"},
	{"id": "luxury_limousine"},
	{"id": "tipper_truck"},
	{"id": "street-motorcycle", "motorcycle": true},
	{"id": "scooter", "motorcycle": true},
	{"id": "sport-motorcycle", "motorcycle": true}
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
		push_warning("Flotte test : carte V01 non prête, aucun véhicule ne sera placé.")
		return

	var player := get_parent().get_node_or_null("Player") as Node3D
	if player == null:
		push_warning("Flotte test : joueur introuvable.")
		return

	elapsed = 0.0
	while player.get("_world_spawn_ready") != true and elapsed < wait_for_world_seconds:
		if not is_inside_tree() or not is_instance_valid(player):
			return
		await get_tree().create_timer(0.5).timeout
		elapsed += 0.5
	if player.get("_world_spawn_ready") != true:
		push_warning("Flotte test : placement du joueur non terminé.")
		return

	var map_root := world_map.get("_map_instance") as Node3D
	if map_root == null:
		push_warning("Flotte test : racine de la carte V01 introuvable.")
		return

	var parking_mesh := _find_mesh(map_root, PARKING_SURFACE_NAME)
	if parking_mesh == null:
		push_warning("Flotte test : surface Parking_Nord_Enrobe introuvable ; aucun véhicule ne sera placé au mauvais endroit.")
		return

	var layout_mesh := _find_mesh(map_root, PARKING_MARKINGS_NAME)
	var parking_bounds := layout_mesh.get_aabb() if layout_mesh != null else parking_mesh.get_aabb()
	var parking_center := parking_mesh.get_aabb().get_center()
	if layout_mesh != null:
		var markings_center_global := layout_mesh.global_transform * parking_bounds.get_center()
		parking_center = parking_mesh.global_transform.affine_inverse() * markings_center_global
	var parking_forward := -parking_mesh.global_transform.basis.z.normalized()
	var heading := atan2(-parking_forward.x, -parking_forward.z)

	var spawned_count := 0
	for index in range(FLEET.size()):
		var entry: Dictionary = FLEET[index]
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

		# Deux rangées dans l'emprise du parking existant. Les coordonnées sont
		# calculées depuis le mesh de marquage V01, jamais depuis le spawn du joueur.
		var row := int(index / PARKING_COLUMNS)
		var column := index % PARKING_COLUMNS
		var offset_x := (float(column) - 2.5) * PARKING_SPACING_X
		var offset_z := (float(row) - 0.5) * PARKING_SPACING_Z
		var local_spot := Vector3(
			parking_center.x + offset_x,
			parking_center.y,
			parking_center.z + offset_z
		)
		var world_spot := parking_mesh.global_transform * local_spot
		var ground_y := world_spot.y - 1.0
		if world_map.has_method("terrain_height_at_world"):
			ground_y = float(world_map.call("terrain_height_at_world", world_spot.x, world_spot.z))

		vehicle.global_position = Vector3(world_spot.x, ground_y + 0.85, world_spot.z)
		vehicle.global_rotation = Vector3(0.0, heading, 0.0)
		vehicle.freeze = true
		vehicle.can_sleep = true
		vehicle.brake = vehicle.service_brake * 1.6
		vehicle.set_meta("parked_test_vehicle", true)
		vehicle.set_meta("parking_surface", PARKING_SURFACE_NAME)
		spawned_count += 1

	print("LIBREVILLE STORIES | flotte stationnée sur le parking V01 : %d/%d véhicules | centre : %s | cap : %.3f" % [
		spawned_count, FLEET.size(), str(parking_mesh.global_transform * parking_center), heading
	])


func _find_mesh(root: Node, target_name: String) -> MeshInstance3D:
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D and current.name == target_name:
			return current as MeshInstance3D
		for child in current.get_children():
			pending.append(child)
	return null
