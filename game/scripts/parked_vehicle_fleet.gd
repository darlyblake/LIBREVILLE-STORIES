extends Node3D
## Flotte de démonstration stationnée dans les vraies places peintes du parking V01.
## Les véhicules restent gelés tant que le joueur ne prend pas le volant.

const PARKING_SURFACE_NAME := "Parking_Nord_Enrobe"
const PARKING_MARKINGS_NAME := "Parking_Nord_Marquages_Blancs"
const STALL_MIN_WIDTH := 1.8
const STALL_MAX_WIDTH := 2.6
const STALL_MIN_LENGTH := 4.0
const STALL_MAX_LENGTH := 5.3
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
	var markings_mesh := _find_mesh(map_root, PARKING_MARKINGS_NAME)
	if parking_mesh == null or markings_mesh == null:
		push_warning("Flotte test : enrobé ou marquages du parking V01 introuvables ; aucun véhicule ne sera placé ailleurs.")
		return

	var parking_center_global := parking_mesh.global_transform * parking_mesh.get_aabb().get_center()
	var parking_center_in_markings := markings_mesh.global_transform.affine_inverse() * parking_center_global
	var stalls := _extract_marked_stalls(markings_mesh)
	if stalls.size() < FLEET.size():
		push_warning("Flotte test : seulement %d places valides détectées dans les marquages ; flotte non déplacée pour éviter un placement approximatif." % stalls.size())
		return

	stalls.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var center_a: Vector3 = a["center"]
		var center_b: Vector3 = b["center"]
		return center_a.distance_squared_to(parking_center_in_markings) < center_b.distance_squared_to(parking_center_in_markings)
	)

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

		var stall: Dictionary = stalls[index]
		var world_spot: Vector3 = markings_mesh.global_transform * (stall.center as Vector3)
		var local_forward: Vector3 = stall.forward
		var forward_world := (markings_mesh.global_transform.basis * local_forward).normalized()
		var heading := atan2(-forward_world.x, -forward_world.z)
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
		vehicle.set_meta("parking_stall_index", index)
		spawned_count += 1

	print("LIBREVILLE STORIES | flotte stationnée dans les places peintes V01 : %d/%d véhicules | places détectées : %d" % [
		spawned_count, FLEET.size(), stalls.size()
	])


func _extract_marked_stalls(markings_mesh: MeshInstance3D) -> Array[Dictionary]:
	var faces := markings_mesh.mesh.get_faces()
	var adjacency: Dictionary = {}
	var positions: Dictionary = {}
	for face_index in range(0, faces.size() - 2, 3):
		var a := faces[face_index]
		var b := faces[face_index + 1]
		var c := faces[face_index + 2]
		var ka := _quantized_vertex_key(a)
		var kb := _quantized_vertex_key(b)
		var kc := _quantized_vertex_key(c)
		positions[ka] = a
		positions[kb] = b
		positions[kc] = c
		_add_graph_edge(adjacency, ka, kb)
		_add_graph_edge(adjacency, kb, kc)
		_add_graph_edge(adjacency, kc, ka)

	var visited: Dictionary = {}
	var stalls: Array[Dictionary] = []
	for start_key in adjacency.keys():
		if visited.has(start_key):
			continue
		var pending: Array[Vector3i] = [start_key]
		visited[start_key] = true
		var min_point := Vector3(INF, INF, INF)
		var max_point := Vector3(-INF, -INF, -INF)
		while not pending.is_empty():
			var current_key: Vector3i = pending.pop_back()
			var point: Vector3 = positions[current_key]
			min_point.x = minf(min_point.x, point.x)
			min_point.y = minf(min_point.y, point.y)
			min_point.z = minf(min_point.z, point.z)
			max_point.x = maxf(max_point.x, point.x)
			max_point.y = maxf(max_point.y, point.y)
			max_point.z = maxf(max_point.z, point.z)
			for neighbor_value in adjacency[current_key]:
				var neighbor: Vector3i = neighbor_value
				if visited.has(neighbor):
					continue
				visited[neighbor] = true
				pending.append(neighbor)

		var size := max_point - min_point
		var short_side := minf(size.x, size.z)
		var long_side := maxf(size.x, size.z)
		if short_side < STALL_MIN_WIDTH or short_side > STALL_MAX_WIDTH:
			continue
		if long_side < STALL_MIN_LENGTH or long_side > STALL_MAX_LENGTH:
			continue
		var center := (min_point + max_point) * 0.5
		var forward := Vector3.RIGHT if size.x > size.z else Vector3.FORWARD
		stalls.append({"center": center, "forward": forward})

	return stalls


func _quantized_vertex_key(point: Vector3) -> Vector3i:
	return Vector3i(roundi(point.x * 100.0), roundi(point.y * 100.0), roundi(point.z * 100.0))


func _add_graph_edge(graph: Dictionary, a: Vector3i, b: Vector3i) -> void:
	if not graph.has(a):
		graph[a] = []
	if not graph.has(b):
		graph[b] = []
	if not graph[a].has(b):
		graph[a].append(b)
	if not graph[b].has(a):
		graph[b].append(a)


func _find_mesh(root: Node, target_name: String) -> MeshInstance3D:
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D and current.name == target_name:
			return current as MeshInstance3D
		for child in current.get_children():
			pending.append(child)
	return null
