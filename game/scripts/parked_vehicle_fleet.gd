extends Node3D
## Place la flotte de démonstration dans le parking intégré à la carte V01.
## Aucun véhicule n'est créé autour du joueur si aucun parking cartographié n'est détecté.

const FLEET: Array[String] = [
	"city_hatchback",
	"executive_sedan",
	"sport_sedan",
	"urban_suv",
	"offroad_4x4",
	"pickup_traffic",
	"luxury_limousine",
	"tipper_truck"
]

const PARKING_NAME_HINTS: Array[String] = [
	"parking", "carpark", "car_park", "parkinglot", "parking_lot", "stationnement"
]

@export var wait_for_world_seconds: float = 90.0
@export var vehicle_spacing_long: float = 6.2
@export var vehicle_spacing_wide: float = 3.4
@export var parking_margin_long: float = 4.0
@export var parking_margin_wide: float = 2.8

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
		push_warning("Flotte test : carte V01 non prête, aucun véhicule stationné.")
		return

	var map_root := world_map.call("get_loaded_map") as Node3D
	if map_root == null:
		push_warning("Flotte test : maillage de carte introuvable.")
		return

	var parking_bounds := _find_parking_bounds(map_root)
	if parking_bounds.size.length_squared() < 1.0:
		push_warning("Flotte test : aucun maillage nommé Parking détecté dans la carte V01. Les véhicules ne seront pas dispersés autour du joueur.")
		return

	var long_axis_is_x := parking_bounds.size.x >= parking_bounds.size.z
	var long_size := maxf(parking_bounds.size.x, parking_bounds.size.z)
	var wide_size := minf(parking_bounds.size.x, parking_bounds.size.z)
	if long_size < 10.0 or wide_size < 5.5:
		push_warning("Flotte test : la surface identifiée comme parking est trop petite pour recevoir les véhicules.")
		return

	var columns := clampi(floori((long_size - parking_margin_long) / vehicle_spacing_long) + 1, 1, 4)
	var rows := clampi(floori((wide_size - parking_margin_wide) / vehicle_spacing_wide) + 1, 1, 2)
	var capacity := mini(FLEET.size(), columns * rows)
	if capacity < FLEET.size():
		push_warning("Parking V01 : %d places de démonstration utilisables sur %d véhicules du catalogue." % [capacity, FLEET.size()])

	var center := parking_bounds.get_center()
	var spawned_count := 0
	for index in range(capacity):
		var row := index / columns
		var column := index % columns
		var long_offset := (float(column) - float(columns - 1) * 0.5) * vehicle_spacing_long
		var wide_offset := (float(row) - float(rows - 1) * 0.5) * vehicle_spacing_wide

		var slot_position := Vector3.ZERO
		var parking_yaw := 0.0
		if long_axis_is_x:
			slot_position = Vector3(center.x + long_offset, 0.0, center.z + wide_offset)
			parking_yaw = PI * 0.5
		else:
			slot_position = Vector3(center.x + wide_offset, 0.0, center.z + long_offset)
			parking_yaw = 0.0

		var vehicle := VehicleFactory.create_drivable_vehicle(FLEET[index]) as VehicleController
		if vehicle == null:
			push_warning("Flotte test : modèle conduisible indisponible pour %s." % FLEET[index])
			continue

		vehicle.name = "ParkedTest_%s" % FLEET[index]
		add_child(vehicle)
		var ground_y := 0.0
		if world_map.has_method("terrain_height_at_world"):
			ground_y = float(world_map.call("terrain_height_at_world", slot_position.x, slot_position.z))
		vehicle.global_position = Vector3(slot_position.x, ground_y + 0.55, slot_position.z)
		vehicle.global_rotation = Vector3(0.0, parking_yaw, 0.0)
		vehicle.freeze = false
		vehicle.can_sleep = true
		vehicle.sleeping = false
		vehicle.brake = vehicle.service_brake * 1.6
		vehicle.set_meta("parked_test_vehicle", true)
		spawned_count += 1

	print("LIBREVILLE STORIES | flotte stationnée dans le parking V01 : %d/%d véhicules" % [spawned_count, FLEET.size()])


func _find_parking_bounds(map_root: Node3D) -> AABB:
	var combined := AABB()
	var found := false
	var stack: Array[Node] = [map_root]

	while not stack.is_empty():
		var current: Node = stack.pop_back()
		for child in current.get_children():
			stack.append(child)
		if not current is MeshInstance3D:
			continue

		var mesh_instance := current as MeshInstance3D
		if mesh_instance.mesh == null or not _has_parking_ancestor(mesh_instance, map_root):
			continue

		var world_bounds: AABB = mesh_instance.get_aabb() * mesh_instance.global_transform
		if not found:
			combined = world_bounds
			found = true
		else:
			combined = combined.merge(world_bounds)

	return combined if found else AABB()


func _has_parking_ancestor(node: Node, map_root: Node) -> bool:
	var current: Node = node
	while current != null:
		if _is_parking_name(String(current.name)):
			return true
		if current == map_root:
			break
		current = current.get_parent()
	return false


func _is_parking_name(node_name: String) -> bool:
	var normalized := node_name.to_lower().replace(" ", "_").replace("-", "_")
	for hint in PARKING_NAME_HINTS:
		if normalized.contains(hint):
			return true
	return false
