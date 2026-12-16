extends Node3D
## Trafic routier léger sur les axes OSM de l'emprise jouable de Libreville.
## Les véhicules du trafic utilisent le catalogue GLB léger partagé avec les véhicules conduisibles.

const VEHICLE_FACTORY: Script = preload("res://game/scripts/vehicle_factory.gd")
const ROADS_PATH := "res://data/osm/roads.geojson"
const CENTER_LAT := 0.400
const CENTER_LON := 9.4475
const METERS_PER_DEG := 111320.0
# Même repère que MAP_WORLD_ANCHOR dans zone_world_root.gd.
# Sans cet offset, les routes OSM sont construites autour de (0, 0)
# alors que la Baie des Rois et le joueur sont autour de (-1790, -570).
const MAP_WORLD_ANCHOR := Vector2(-1790.0, -570.0)
const PLAYABLE_SOUTH := 0.355
const PLAYABLE_NORTH := 0.445
const PLAYABLE_WEST := 9.400
const PLAYABLE_EAST := 9.495
const PLAYABLE_RADIUS := 1450.0
const MIN_ROUTE_LENGTH := 65.0
const MIN_SEGMENT_LENGTH := 0.8
const LANE_OFFSET := 1.35
const WHEEL_RADIUS := 0.34

@export_range(0, 40, 1) var max_vehicles := 12
@export_range(2.0, 18.0, 0.5) var traffic_speed_min := 6.0
@export_range(2.0, 18.0, 0.5) var traffic_speed_max := 11.5
@export var enable_traffic_lights := true

var _world_map: Node3D
var _traffic_signs: Node
var _rng := RandomNumberGenerator.new()
var _routes: Array[Dictionary] = []
var _agents: Array[Dictionary] = []
var _elapsed := 0.0


func _ready() -> void:
	_rng.randomize()
	_world_map = get_parent().get_node_or_null("WorldMap") as Node3D
	_traffic_signs = get_parent().get_node_or_null("TrafficSigns")
	# Le relief et les collisions routières sont construits de façon asynchrone.
	for frame_index in range(900):
		if _world_map != null and _world_map.get("_dem_loaded") == true:
			break
		await get_tree().process_frame
	if not is_inside_tree():
		return
	if _world_map == null or _world_map.get("_dem_loaded") != true:
		push_warning("Trafic : carte V01 non prête, génération du trafic annulée.")
		return
	await _load_road_routes()
	if not is_inside_tree():
		return
	_spawn_traffic()
	print("LIBREVILLE STORIES | trafic : %d véhicules actifs sur %d tronçons OSM jouables" % [_agents.size(), _routes.size()])


func _process(delta: float) -> void:
	_elapsed += delta
	for agent_index in range(_agents.size()):
		_update_agent(agent_index, delta)


func _load_road_routes() -> void:
	_routes.clear()
	if not FileAccess.file_exists(ROADS_PATH):
		push_warning("Trafic : roads.geojson absent, aucun véhicule ne sera généré.")
		return
	var file := FileAccess.open(ROADS_PATH, FileAccess.READ)
	if file == null:
		push_warning("Trafic : impossible d'ouvrir roads.geojson.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not (parsed is Dictionary):
		push_warning("Trafic : GeoJSON routier invalide.")
		return

	var player := get_parent().get_node_or_null("Player") as Node3D
	var origin := MAP_WORLD_ANCHOR
	if player != null:
		origin = Vector2(player.global_position.x, player.global_position.z)
	var features: Array = parsed.get("features", [])
	for feature_index in range(features.size()):
		var feature: Dictionary = features[feature_index]
		var properties: Dictionary = feature.get("properties", {})
		var kind := str(properties.get("highway", ""))
		if not kind in ["primary", "secondary", "tertiary", "residential", "unclassified", "service"]:
			continue
		# Les voies piétonnes, pistes et ouvrages non vérifiés ne reçoivent pas de trafic.
		if str(properties.get("bridge", "no")) not in ["", "no"] or str(properties.get("tunnel", "no")) not in ["", "no"]:
			continue
		if str(properties.get("access", "")).to_lower() in ["no", "private"] or str(properties.get("motor_vehicle", "")).to_lower() in ["no", "private"]:
			continue

		var geometry: Dictionary = feature.get("geometry", {})
		var lines: Array = []
		match str(geometry.get("type", "")):
			"LineString":
				lines.append(geometry.get("coordinates", []))
			"MultiLineString":
				lines = geometry.get("coordinates", [])
			_:
				continue
		for line in lines:
			if line.size() < 2:
				continue
			var current_points: Array[Vector3] = []
			for coordinate in line:
				if not _coordinate_inside_playable(coordinate):
					if current_points.size() >= 2:
						_add_route_if_valid(current_points, origin)
					current_points = []
					continue
				var world_point := _geo_to_world(coordinate)
				if Vector2(world_point.x - origin.x, world_point.z - origin.y).length() > PLAYABLE_RADIUS:
					if current_points.size() >= 2:
						_add_route_if_valid(current_points, origin)
					current_points = []
					continue
				if current_points.is_empty() or Vector2(world_point.x - current_points[-1].x, world_point.z - current_points[-1].z).length() > 0.8:
					current_points.append(world_point)
			if current_points.size() >= 2:
				_add_route_if_valid(current_points, origin)
		if feature_index % 180 == 0:
			await get_tree().process_frame


func _coordinate_inside_playable(coordinate: Array) -> bool:
	if coordinate.size() < 2:
		return false
	var lon := float(coordinate[0])
	var lat := float(coordinate[1])
	return lon >= PLAYABLE_WEST and lon <= PLAYABLE_EAST and lat >= PLAYABLE_SOUTH and lat <= PLAYABLE_NORTH


func _geo_to_world(coordinate: Array) -> Vector3:
	var lon := float(coordinate[0])
	var lat := float(coordinate[1])
	var x := MAP_WORLD_ANCHOR.x + (lon - CENTER_LON) * METERS_PER_DEG * cos(deg_to_rad(CENTER_LAT))
	var z := MAP_WORLD_ANCHOR.y + (CENTER_LAT - lat) * METERS_PER_DEG
	var ground_y := 0.0
	if _world_map != null and _world_map.has_method("terrain_height_at_world"):
		ground_y = float(_world_map.call("terrain_height_at_world", x, z))
	return Vector3(x, ground_y, z)


func _add_route_if_valid(points: Array[Vector3], origin: Vector2) -> void:
	if points.size() < 2:
		return
	var clean_points: Array[Vector3] = []
	var total_length := 0.0
	for point_index in range(points.size()):
		var point := points[point_index]
		if not clean_points.is_empty():
			var segment_length := Vector2(point.x - clean_points[-1].x, point.z - clean_points[-1].z).length()
			if segment_length < MIN_SEGMENT_LENGTH:
				continue
			total_length += segment_length
		clean_points.append(point)
	if clean_points.size() < 2 or total_length < MIN_ROUTE_LENGTH:
		return
	var center := Vector2.ZERO
	var nearest_distance := INF
	for point in clean_points:
		var point_xz := Vector2(point.x, point.z)
		center += point_xz
		nearest_distance = minf(nearest_distance, point_xz.distance_to(origin))
	center /= float(clean_points.size())
	if center.distance_to(origin) > PLAYABLE_RADIUS:
		return
	_routes.append({
		"points": clean_points,
		"length": total_length,
		"nearest_distance": nearest_distance
	})


func _spawn_traffic() -> void:
	if _routes.is_empty() or max_vehicles <= 0:
		push_warning("Trafic : aucun axe routier admissible dans le rayon de la zone jouable.")
		return

	# Le trafic doit être visible autour du joueur, pas dispersé au hasard
	# sur tout le rayon de 1,45 km de la carte.
	var player := get_parent().get_node_or_null("Player") as Node3D
	var origin := Vector2.ZERO
	if player != null:
		origin = Vector2(player.global_position.x, player.global_position.z)
	var candidates: Array[Dictionary] = []
	for route_index in range(_routes.size()):
		var points: Array[Vector3] = _routes[route_index].points
		var nearest := _find_nearest_route_segment(points, origin)
		if nearest.is_empty() or float(nearest.distance) > 520.0:
			continue
		candidates.append({"route_index": route_index, "nearest": nearest})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["nearest"]["distance"]) < float(b["nearest"]["distance"])
	)

	var occupied_positions: Array[Vector2] = []
	var spawned := 0
	for candidate in candidates:
		if spawned >= max_vehicles:
			break
		var nearest: Dictionary = candidate.nearest
		var nearest_position: Vector2 = nearest.position
		var too_close := false
		for occupied in occupied_positions:
			if occupied.distance_to(nearest_position) < 22.0:
				too_close = true
				break
		if too_close:
			continue

		var route_index := int(candidate.route_index)
		var points: Array[Vector3] = _routes[route_index].points
		var direction := -1 if _rng.randf() < 0.5 else 1
		var segment_index := int(nearest.segment_index)
		var segment_length := float(nearest.segment_length)
		var ratio := float(nearest.progress_ratio)
		var point_index := segment_index if direction > 0 else segment_index + 1
		var progress := segment_length * ratio if direction > 0 else segment_length * (1.0 - ratio)
		# Évite de faire apparaître une voiture exactement sur le joueur ou au même point.
		progress += _rng.randf_range(18.0, 42.0)

		var vehicle := _build_vehicle(spawned, points[point_index])
		if vehicle.is_empty() or vehicle.get("root") == null:
			continue
		var root := vehicle.root as Node3D
		var forward: Vector2 = nearest.direction
		var lane_side := Vector2(forward.y, -forward.x)
		var lane_offset := LANE_OFFSET if direction > 0 else -LANE_OFFSET
		root.global_position = Vector3(
			nearest_position.x + lane_side.x * lane_offset,
			float(nearest.position_y) + 0.08,
			nearest_position.y + lane_side.y * lane_offset
		)
		root.rotation.y = atan2(-forward.x, -forward.y)
		add_child(root)
		_agents.append({
			"root": root,
			"wheels": vehicle.wheels,
			"route_index": route_index,
			"point_index": point_index,
			"direction": direction,
			"progress": progress,
			"speed": _rng.randf_range(traffic_speed_min, traffic_speed_max),
			"current_speed": 0.0,
			"lane": lane_offset,
			"vehicle_id": vehicle.vehicle_id
		})
		occupied_positions.append(nearest_position)
		spawned += 1

	if spawned == 0:
		push_warning("Trafic : aucun véhicule n'a pu être créé sur les axes proches du joueur.")


func _find_nearest_route_segment(points: Array[Vector3], origin: Vector2) -> Dictionary:
	var best_distance := INF
	var best: Dictionary = {}
	for index in range(points.size() - 1):
		var start := Vector2(points[index].x, points[index].z)
		var finish := Vector2(points[index + 1].x, points[index + 1].z)
		var segment := finish - start
		var segment_length_squared := segment.length_squared()
		if segment_length_squared < 0.01:
			continue
		var ratio := clampf((origin - start).dot(segment) / segment_length_squared, 0.0, 1.0)
		var projected := start + segment * ratio
		var distance := projected.distance_to(origin)
		if distance >= best_distance:
			continue
		best_distance = distance
		best = {
			"distance": distance,
			"segment_index": index,
			"progress_ratio": ratio,
			"segment_length": sqrt(segment_length_squared),
			"position": projected,
			"position_y": lerpf(points[index].y, points[index + 1].y, ratio),
			"direction": segment.normalized()
		}
	return best


func _choose_traffic_vehicle_id(_road_point: Vector3) -> String:
	var roll := _rng.randf()
	if roll < 0.32:
		# Le périmètre jouable actuel couvre le cœur de Libreville.
		# Akanda et Owendo auront leurs livrées quand leurs secteurs seront intégrés.
		return "taxi_libreville"
	if roll < 0.35:
		return "police_sedan"
	if roll < 0.43:
		return ["pickup_traffic", "box_truck_traffic"][_rng.randi_range(0, 1)]
	if roll < 0.48:
		return "city_bus"
	if roll < 0.54:
		return "delivery_van"
	var civilian_ids := [
		"executive_sedan", "sport_sedan", "offroad_4x4",
		"urban_suv", "city_hatchback", "hot_hatchback"
	]
	return civilian_ids[_rng.randi_range(0, civilian_ids.size() - 1)]


func _build_vehicle(vehicle_index: int, _road_point: Vector3) -> Dictionary:
	var vehicle_id := _choose_traffic_vehicle_id(_road_point)
	var visual: Node3D = VEHICLE_FACTORY.create_traffic_visual(vehicle_id)
	if visual == null:
		push_warning("Trafic : impossible de créer le modèle %s (index %d)." % [vehicle_id, vehicle_index])
		return {}
	var root := Node3D.new()
	root.name = "TrafficVehicle_%02d_%s" % [vehicle_index, vehicle_id]
	root.add_to_group("traffic_vehicle")
	root.set_meta("traffic_speed", 0.0)
	root.add_child(visual)
	var wheels: Array[Node3D] = []
	for node in visual.find_children("*", "Node3D", true, false):
		var node_name := str(node.name).to_lower()
		if node_name.contains("wheel") or node_name.contains("tire") or node_name.contains("tyre"):
			wheels.append(node as Node3D)
	root.set_meta("vehicle_id", vehicle_id)
	root.set_meta("traffic_livery", str(VEHICLE_FACTORY.get_catalog_entry(vehicle_id).get("traffic_livery", "civilian")))
	return {"root": root, "wheels": wheels, "vehicle_id": vehicle_id}


func _update_agent(agent_index: int, delta: float) -> void:
	var agent: Dictionary = _agents[agent_index]
	var route: Dictionary = _routes[int(agent.route_index)]
	var points: Array[Vector3] = route.points
	var point_index := int(agent.point_index)
	var direction := int(agent.direction)
	if point_index < 0 or point_index >= points.size():
		return
	var next_index := point_index + direction
	if next_index < 0 or next_index >= points.size():
		direction *= -1
		next_index = point_index + direction
		if next_index < 0 or next_index >= points.size():
			return
		agent.direction = direction
	var start := points[point_index]
	var finish := points[next_index]
	var segment_length := Vector2(finish.x - start.x, finish.z - start.z).length()
	if segment_length < 0.05:
		return

	var target_speed := float(agent.speed)
	var forward := Vector3(finish.x - start.x, 0.0, finish.z - start.z).normalized()
	var root := agent.root as Node3D
	if enable_traffic_lights and _traffic_signs != null and _traffic_signs.has_method("is_red_for_vehicle"):
		if bool(_traffic_signs.call("is_red_for_vehicle", root.global_position, forward)):
			target_speed = 0.0
	var current_speed := move_toward(float(agent.current_speed), target_speed, 4.5 * delta)
	var progress := float(agent.progress) + current_speed * delta
	var guard := 0
	while progress >= segment_length and guard < 8:
		progress -= segment_length
		point_index = next_index
		next_index = point_index + direction
		if next_index < 0 or next_index >= points.size():
			direction *= -1
			next_index = point_index + direction
			if next_index < 0 or next_index >= points.size():
				break
			agent.direction = direction
		start = points[point_index]
		finish = points[next_index]
		segment_length = Vector2(finish.x - start.x, finish.z - start.z).length()
		guard += 1
	var t := clampf(progress / maxf(segment_length, 0.01), 0.0, 1.0)
	var road_position := start.lerp(finish, t)
	forward = Vector3(finish.x - start.x, 0.0, finish.z - start.z).normalized()
	var right := Vector2(forward.z, -forward.x)
	var lane := LANE_OFFSET if direction > 0 else -LANE_OFFSET
	var world_x := road_position.x + right.x * lane
	var world_z := road_position.z + right.y * lane
	var ground_y := road_position.y
	if _world_map != null and _world_map.has_method("terrain_height_at_world"):
		ground_y = float(_world_map.call("terrain_height_at_world", world_x, world_z))
	root.global_position = Vector3(world_x, ground_y + 0.08, world_z)
	root.set_meta("traffic_speed", current_speed)
	# Les modèles véhicules ont leur avant sur -Z : orienter cet axe vers le segment.
	root.rotation.y = atan2(-forward.x, -forward.z)
	for wheel in agent.wheels:
		(wheel as Node3D).rotation.x += current_speed * delta / WHEEL_RADIUS
	agent.point_index = point_index
	agent.progress = progress
	agent.direction = direction
	agent.current_speed = current_speed
	_agents[agent_index] = agent
