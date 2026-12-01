extends Node3D
## Signalisation 3D implantée à partir des intersections OpenStreetMap.
## Les panneaux sont des modèles procéduraux originaux inspirés de la signalisation
## routière francophone : aucune ressource externe de licence incertaine n'est requise.

const ROADS_PATH := "res://data/osm/extended/roads.geojson"
const CENTER_LAT := 0.400
const CENTER_LON := 9.4475
const METERS_PER_DEG := 111320.0
const SEARCH_RADIUS := 9000.0
const MAX_STOP_SIGNS := 42
const MAX_CROSSING_SIGNS := 36
const MAX_TRAFFIC_LIGHTS := 24
const MAX_SPEED_SIGNS := 18
const MAX_ONE_WAY_SIGNS := 20
const MAX_NO_ENTRY_SIGNS := 20
const MAX_CALMING_SIGNS := 24
const MAX_PARKING_RESTRICTION_SIGNS := 24
const MAX_BUS_STOP_SIGNS := 30

var _world_map: Node3D
var _materials: Dictionary = {}
var _traffic_lights: Array[Dictionary] = []
var _crossings: Array[Vector3] = []
var _traffic_elapsed := 0.0


func _ready() -> void:
	_world_map = get_parent().get_node_or_null("WorldMap") as Node3D
	for frame in range(600):
		if _world_map != null and bool(_world_map.get("_dem_loaded")):
			break
		await get_tree().process_frame
	_build_signage()


func _traffic_phase(elapsed: float) -> int:
	# Cycle commune : rouge 6 s, vert 10 s, orange 2 s.
	# Toutes les têtes générées à un même carrefour restent synchronisées.
	var cycle := fposmod(elapsed, 18.0)
	if cycle < 6.0:
		return 0 # rouge
	if cycle < 16.0:
		return 2 # vert
	return 1 # orange


func _traffic_phase_remaining(elapsed: float) -> float:
	var cycle := fposmod(elapsed, 18.0)
	if cycle < 6.0:
		return 6.0 - cycle
	if cycle < 16.0:
		return 16.0 - cycle
	return 18.0 - cycle


func _process(delta: float) -> void:
	_traffic_elapsed += delta
	var colors: Array[Color] = [
		Color(0.95, 0.035, 0.018),
		Color(1.0, 0.56, 0.025),
		Color(0.04, 0.72, 0.18)
	]
	for signal_data in _traffic_lights:
		var active_index := _traffic_phase(_traffic_elapsed)
		var lenses: Array = signal_data.materials
		for lens_index in range(lenses.size()):
			var lens := lenses[lens_index] as StandardMaterial3D
			var active := lens_index == active_index
			lens.albedo_color = colors[lens_index] * (0.72 if active else 0.14)
			lens.emission_enabled = active
			lens.emission = colors[lens_index]
			lens.emission_energy_multiplier = 1.35 if active else 0.0
		var countdown := signal_data.get("countdown") as Label3D
		if countdown != null:
			countdown.text = "%02d" % maxi(1, ceili(_traffic_phase_remaining(_traffic_elapsed)))


func is_red_for_vehicle(vehicle_position: Vector3, vehicle_direction: Vector3) -> bool:
	var direction_2d := Vector2(vehicle_direction.x, vehicle_direction.z).normalized()
	if direction_2d.length_squared() < 0.1:
		return false
	for signal_data in _traffic_lights:
		var signal_position: Vector3 = signal_data.get("position", Vector3.ZERO)
		var to_signal := Vector2(signal_position.x - vehicle_position.x, signal_position.z - vehicle_position.z)
		var distance := to_signal.length()
		if distance < 2.0 or distance > 19.0:
			continue
		if direction_2d.dot(to_signal.normalized()) < 0.35:
			continue
		var signal_direction: Vector3 = signal_data.get("direction", Vector3.ZERO)
		var controlled_approach := Vector2(-signal_direction.x, -signal_direction.z).normalized()
		if controlled_approach.length_squared() > 0.1 and direction_2d.dot(controlled_approach) < 0.55:
			continue
		var active_phase := _traffic_phase(_traffic_elapsed)
		if active_phase == 0 or active_phase == 1:
			return true
	return false


func should_vehicle_yield(vehicle_position: Vector3, vehicle_direction: Vector3, pedestrian_positions: Array) -> bool:
	var direction_2d := Vector2(vehicle_direction.x, vehicle_direction.z).normalized()
	for crossing in _crossings:
		var to_crossing := Vector2(crossing.x - vehicle_position.x, crossing.z - vehicle_position.z)
		var distance := to_crossing.length()
		if distance < 2.0 or distance > 18.0 or direction_2d.dot(to_crossing.normalized()) < 0.45:
			continue
		for pedestrian_position in pedestrian_positions:
			var pedestrian := pedestrian_position as Vector3
			if Vector2(pedestrian.x - crossing.x, pedestrian.z - crossing.z).length() <= 3.8:
				return true
	return false


func _build_signage() -> void:
	if not FileAccess.file_exists(ROADS_PATH):
		push_warning("Signalisation : données routières OSM absentes.")
		return
	var file := FileAccess.open(ROADS_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not (parsed is Dictionary):
		push_warning("Signalisation : GeoJSON routier invalide.")
		return

	var player := get_parent().get_node_or_null("Player") as Node3D
	var origin := Vector2.ZERO
	if player != null:
		origin = Vector2(player.global_position.x, player.global_position.z)
	var junctions: Dictionary = {}
	var crossing_points: Array[Vector2] = []
	var road_segments: Array[Dictionary] = []
	var speed_sign_points: Array[Dictionary] = []
	var one_way_sign_points: Array[Dictionary] = []
	var no_entry_sign_points: Array[Dictionary] = []
	var calming_sign_points: Array[Dictionary] = []
	var bus_stop_points: Array[Vector2] = []
	var parking_restriction_points: Array[Dictionary] = []
	var features: Array = parsed.get("features", [])
	for feature_index in range(features.size()):
		var feature: Dictionary = features[feature_index]
		var props: Dictionary = feature.get("properties", {})
		var geometry: Dictionary = feature.get("geometry", {})
		var kind := str(props.get("highway", ""))
		var geometry_type := str(geometry.get("type", ""))
		var public_transport := str(props.get("public_transport", "")).strip_edges().to_lower()
		if geometry_type == "Point" and (kind == "bus_stop" or public_transport in ["platform", "stop_position"]):
			var bus_point := _geo_to_world(geometry.get("coordinates", []))
			if bus_point.distance_to(origin) <= SEARCH_RADIUS:
				bus_stop_points.append(bus_point)
			continue
		if kind == "crossing":
			if geometry_type == "Point":
				var point: Vector2 = _geo_to_world(geometry.get("coordinates", []))
				if point.distance_to(origin) <= SEARCH_RADIUS:
					crossing_points.append(point)
			continue
		if not kind in ["motorway", "trunk", "primary", "secondary", "tertiary", "residential", "unclassified", "service"]:
			continue

		var lines: Array = []
		if geometry_type == "LineString":
			lines.append(geometry.get("coordinates", []))
		elif geometry_type == "MultiLineString":
			lines = geometry.get("coordinates", [])
		else:
			continue

		var way_id := str(props.get("osm_id", props.get("@id", "way_%d" % feature_index)))
		var road_name := str(props.get("name:fr", props.get("name", "")))
		var maxspeed_value := str(props.get("maxspeed", "")).strip_edges().to_lower().replace(" km/h", "").replace("km/h", "")
		var oneway_value := str(props.get("oneway", "")).strip_edges().to_lower()
		var calming_value := str(props.get("traffic_calming", "")).strip_edges().to_lower()
		var parking_restriction := ""
		for parking_key in ["parking:lane:both", "parking:lane:left", "parking:lane:right"]:
			var parking_value := str(props.get(parking_key, "")).strip_edges().to_lower()
			if parking_value in ["no_parking", "no_stopping"]:
				parking_restriction = parking_value
				break
		for road_line in lines:
			if road_line.size() < 2:
				continue
			var first_world := _geo_to_world(road_line[0])
			var second_world := _geo_to_world(road_line[1])
			var travel_direction := (second_world - first_world).normalized()
			if not parking_restriction.is_empty():
				var restriction_point := first_world.lerp(_geo_to_world(road_line[road_line.size() - 1]), 0.5)
				if restriction_point.distance_to(origin) <= SEARCH_RADIUS:
					parking_restriction_points.append({"point": restriction_point, "direction": travel_direction, "kind": parking_restriction})
			if calming_value in ["bump", "hump", "table", "chicane", "cushion", "yes"]:
				var calming_point := first_world.lerp(_geo_to_world(road_line[road_line.size() - 1]), 0.5)
				if calming_point.distance_to(origin) <= SEARCH_RADIUS:
					calming_sign_points.append({"point": calming_point, "direction": travel_direction, "kind": calming_value})
			if maxspeed_value.is_valid_int():
				var speed_point := first_world.lerp(second_world, 0.5)
				if speed_point.distance_to(origin) <= SEARCH_RADIUS:
					speed_sign_points.append({"point": speed_point, "speed": int(maxspeed_value), "direction": travel_direction})
			if oneway_value in ["yes", "1", "true", "-1"]:
				var entry_world := first_world
				var exit_world := _geo_to_world(road_line[road_line.size() - 1])
				if oneway_value == "-1":
					travel_direction = -travel_direction
					entry_world = exit_world
					exit_world = first_world
				if entry_world.distance_to(origin) <= SEARCH_RADIUS:
					one_way_sign_points.append({"point": entry_world + travel_direction * 8.0, "direction": travel_direction})
				if exit_world.distance_to(origin) <= SEARCH_RADIUS:
					no_entry_sign_points.append({"point": exit_world - travel_direction * 5.0, "direction": -travel_direction})
		for line in lines:
			if line.size() < 2:
				continue
			for segment_index in range(line.size() - 1):
				var segment_start := _geo_to_world(line[segment_index])
				var segment_end := _geo_to_world(line[segment_index + 1])
				var segment_midpoint := (segment_start + segment_end) * 0.5
				if segment_midpoint.distance_to(origin) <= SEARCH_RADIUS:
					road_segments.append({"start": segment_start, "end": segment_end})
			for point_index in range(line.size()):
				var coordinate: Array = line[point_index]
				var world_point := _geo_to_world(coordinate)
				if world_point.distance_to(origin) > SEARCH_RADIUS:
					continue
				var key := "%.5f:%.5f" % [float(coordinate[0]), float(coordinate[1])]
				var entry: Dictionary = junctions.get(key, {
					"coordinate": coordinate,
					"ways": {},
					"approaches": []
				})
				var ways: Dictionary = entry.get("ways", {})
				ways[way_id] = true
				entry["ways"] = ways
				var neighbour_index := point_index - 1 if point_index > 0 else point_index + 1
				var neighbour: Array = line[neighbour_index]
				var neighbour_world := _geo_to_world(neighbour)
				var approaches: Array = entry.get("approaches", [])
				if not ways.has(way_id + "_approach"):
					approaches.append({
						"world": neighbour_world,
						"kind": kind,
						"name": road_name
					})
					ways[way_id + "_approach"] = true
				entry["approaches"] = approaches
				junctions[key] = entry
		if feature_index % 120 == 0:
			await get_tree().process_frame

	var stop_count := 0
	var traffic_light_count := 0
	for key in junctions:
		if stop_count >= MAX_STOP_SIGNS:
			break
		var entry: Dictionary = junctions[key]
		var ways: Dictionary = entry.get("ways", {})
		var way_count := 0
		for way_id in ways:
			if not str(way_id).ends_with("_approach"):
				way_count += 1
		if way_count < 3:
			continue
		var approaches: Array = entry.get("approaches", [])
		if approaches.is_empty():
			continue
		var intersection: Vector2 = _geo_to_world(entry.coordinate)
		var selected: Dictionary = approaches[0]
		var selected_score := 99
		for approach in approaches:
			var score := _road_priority(str(approach.kind))
			if score < selected_score:
				selected = approach
				selected_score = score
		var direction: Vector2 = (selected.world - intersection).normalized()
		if direction.length_squared() < 0.1:
			continue
		var side := Vector2(-direction.y, direction.x)
		var sign_position := intersection + direction * 6.5 + side * 3.0
		var terrain_y := _terrain_height(sign_position)
		if way_count >= 4 and selected_score >= 2 and traffic_light_count < MAX_TRAFFIC_LIGHTS:
			_add_traffic_light(intersection + direction * 5.0 + side * 4.0, terrain_y, direction)
			traffic_light_count += 1
		elif way_count == 3 and selected_score <= 2:
			_add_yield_sign(sign_position, terrain_y, direction)
		else:
			_add_stop_sign(sign_position, terrain_y, direction, str(selected.name))
			stop_count += 1

	var bus_stop_count := 0
	for bus_point in bus_stop_points:
		if bus_stop_count >= MAX_BUS_STOP_SIGNS:
			break
		var bus_direction := _nearest_road_direction(bus_point, road_segments)
		if bus_direction.length_squared() < 0.1:
			continue
		var bus_side := Vector2(-bus_direction.y, bus_direction.x)
		_add_bus_stop_sign(bus_point + bus_side * 3.0, _terrain_height(bus_point), bus_side)
		bus_stop_count += 1

	var crossing_count := 0
	for point in crossing_points:
		if crossing_count >= MAX_CROSSING_SIGNS:
			break
		var road_direction := _nearest_road_direction(point, road_segments)
		if road_direction.length_squared() < 0.1:
			continue
		var sign_direction := Vector2(-road_direction.y, road_direction.x).normalized()
		var crossing_y := _terrain_height(point)
		_crossings.append(Vector3(point.x, crossing_y, point.y))
		_add_crosswalk(point, crossing_y, road_direction)
		_add_pedestrian_sign(point + sign_direction * 3.0, crossing_y, sign_direction)
		crossing_count += 1

	_add_priority_signal_sites(junctions)
	var one_way_sign_count := 0
	for one_way_data in one_way_sign_points:
		if one_way_sign_count >= MAX_ONE_WAY_SIGNS:
			break
		var one_way_point: Vector2 = one_way_data.point
		var one_way_direction: Vector2 = one_way_data.direction
		if one_way_direction.length_squared() < 0.1:
			continue
		var one_way_side := Vector2(-one_way_direction.y, one_way_direction.x)
		_add_one_way_sign(one_way_point + one_way_side * 3.0, _terrain_height(one_way_point), one_way_side)
		one_way_sign_count += 1
	var no_entry_count := 0
	for no_entry_data in no_entry_sign_points:
		if no_entry_count >= MAX_NO_ENTRY_SIGNS:
			break
		var no_entry_point: Vector2 = no_entry_data.point
		var no_entry_direction: Vector2 = no_entry_data.direction
		if no_entry_direction.length_squared() < 0.1:
			continue
		var no_entry_side := Vector2(-no_entry_direction.y, no_entry_direction.x)
		_add_no_entry_sign(no_entry_point + no_entry_side * 3.0, _terrain_height(no_entry_point), no_entry_side)
		no_entry_count += 1
	var parking_restriction_count := 0
	for parking_data in parking_restriction_points:
		if parking_restriction_count >= MAX_PARKING_RESTRICTION_SIGNS:
			break
		var parking_point: Vector2 = parking_data.point
		var parking_direction: Vector2 = parking_data.direction
		if parking_direction.length_squared() < 0.1:
			continue
		var parking_side := Vector2(-parking_direction.y, parking_direction.x)
		_add_parking_restriction_sign(parking_point + parking_side * 3.0, _terrain_height(parking_point), parking_side, str(parking_data.kind))
		parking_restriction_count += 1

	var calming_sign_count := 0
	for calming_data in calming_sign_points:
		if calming_sign_count >= MAX_CALMING_SIGNS:
			break
		var calming_point: Vector2 = calming_data.point
		var calming_direction: Vector2 = calming_data.direction
		if calming_direction.length_squared() < 0.1:
			continue
		var calming_side := Vector2(-calming_direction.y, calming_direction.x)
		_add_road_hazard_sign(calming_point + calming_side * 3.0, _terrain_height(calming_point), calming_side, str(calming_data.kind))
		calming_sign_count += 1
	var speed_sign_count := 0
	for speed_data in speed_sign_points:
		if speed_sign_count >= MAX_SPEED_SIGNS:
			break
		var speed_point: Vector2 = speed_data.point
		var speed_direction: Vector2 = speed_data.direction
		if speed_direction.length_squared() < 0.1:
			continue
		var speed_side := Vector2(-speed_direction.y, speed_direction.x)
		_add_speed_limit_sign(speed_point + speed_side * 3.0, _terrain_height(speed_point), speed_side, int(speed_data.speed))
		speed_sign_count += 1
	print("LIBREVILLE STORIES | signalisation : %d STOP, %d feux tricolores, %d panneaux piétons issus des données OSM" % [stop_count, traffic_light_count, crossing_count])


func _road_priority(kind: String) -> int:
	match kind:
		"service", "residential", "unclassified":
			return 0
		"tertiary":
			return 1
		"secondary":
			return 2
		"primary":
			return 3
		"trunk":
			return 4
	return 5


func _geo_to_world(coordinate: Array) -> Vector2:
	if coordinate.size() < 2:
		return Vector2.ZERO
	var longitude := float(coordinate[0])
	var latitude := float(coordinate[1])
	var x := (longitude - CENTER_LON) * METERS_PER_DEG * cos(deg_to_rad(CENTER_LAT))
	var z := (CENTER_LAT - latitude) * METERS_PER_DEG
	return Vector2(x, z)


func _terrain_height(point: Vector2) -> float:
	if _world_map != null and _world_map.has_method("terrain_height_at_world"):
		return float(_world_map.call("terrain_height_at_world", point.x, point.y))
	return 0.0


func _material(key: String, color: Color, metallic: float = 0.0, roughness: float = 0.72) -> StandardMaterial3D:
	if _materials.has(key):
		return _materials[key] as StandardMaterial3D
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	_materials[key] = material
	return material


func _add_stop_sign(point: Vector2, ground_y: float, direction: Vector2, street_name: String) -> void:
	var root := Node3D.new()
	root.name = "Panneau_STOP_%02d" % get_child_count()
	root.position = Vector3(point.x, ground_y, point.y)
	root.rotation.y = atan2(direction.x, direction.y)
	add_child(root)

	var pole := MeshInstance3D.new()
	pole.name = "Poteau_galvanise"
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.035
	pole_mesh.bottom_radius = 0.055
	pole_mesh.height = 2.85
	pole.mesh = pole_mesh
	pole.position.y = 1.42
	pole.material_override = _material("galvanised", Color(0.48, 0.53, 0.55), 0.68, 0.38)
	root.add_child(pole)

	var border := MeshInstance3D.new()
	border.name = "Contour_blanc_octogonal"
	var border_mesh := CylinderMesh.new()
	border_mesh.top_radius = 0.61
	border_mesh.bottom_radius = 0.61
	border_mesh.height = 0.075
	border_mesh.radial_segments = 8
	border.mesh = border_mesh
	border.rotation.x = PI * 0.5
	border.position.y = 2.43
	border.material_override = _material("sign_white", Color(0.96, 0.96, 0.92), 0.0, 0.62)
	root.add_child(border)

	var face := MeshInstance3D.new()
	face.name = "Face_rouge_STOP"
	var face_mesh := CylinderMesh.new()
	face_mesh.top_radius = 0.54
	face_mesh.bottom_radius = 0.54
	face_mesh.height = 0.082
	face_mesh.radial_segments = 8
	face.mesh = face_mesh
	face.rotation.x = PI * 0.5
	face.position = Vector3(0, 2.43, 0.055)
	face.material_override = _material("sign_red", Color(0.76, 0.035, 0.025), 0.0, 0.52)
	root.add_child(face)

	var label := Label3D.new()
	label.name = "Texte_STOP"
	label.text = "STOP"
	label.font_size = 68
	label.pixel_size = 0.008
	label.position = Vector3(0, 2.43, 0.105)
	label.modulate = Color.WHITE
	label.outline_size = 5
	label.outline_modulate = Color(0.36, 0.015, 0.01)
	root.add_child(label)

	if not street_name.strip_edges().is_empty():
		var plate_width := clampf(float(mini(street_name.length(), 24)) * 0.105, 1.5, 2.7)
		var plate := MeshInstance3D.new()
		plate.name = "Plaque_nom_rue"
		var plate_mesh := BoxMesh.new()
		plate_mesh.size = Vector3(plate_width, 0.34, 0.07)
		plate.mesh = plate_mesh
		plate.position = Vector3(0, 3.05, 0.015)
		plate.material_override = _material("street_blue", Color(0.035, 0.20, 0.39), 0.0, 0.68)
		root.add_child(plate)
		var street_label := Label3D.new()
		street_label.text = street_name.substr(0, 24).to_upper()
		street_label.font_size = 25
		street_label.pixel_size = 0.005
		street_label.position = Vector3(0, 3.05, 0.065)
		street_label.modulate = Color.WHITE
		street_label.outline_size = 3
		street_label.outline_modulate = Color(0.02, 0.08, 0.16)
		root.add_child(street_label)


func _add_traffic_light(point: Vector2, ground_y: float, direction: Vector2) -> void:
	var root := Node3D.new()
	root.name = "Feu_tricolore_%02d" % get_child_count()
	root.position = Vector3(point.x, ground_y, point.y)
	root.rotation.y = atan2(direction.x, direction.y)
	add_child(root)

	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.055
	pole_mesh.bottom_radius = 0.09
	pole_mesh.height = 3.75
	pole.mesh = pole_mesh
	pole.position = Vector3(-1.35, 1.87, 0.0)
	pole.material_override = _material("traffic_pole", Color(0.18, 0.20, 0.21), 0.58, 0.42)
	root.add_child(pole)

	var housing := MeshInstance3D.new()
	housing.name = "Boitier_feu"
	var housing_mesh := BoxMesh.new()
	housing_mesh.size = Vector3(0.42, 1.16, 0.30)
	housing.mesh = housing_mesh
	housing.position = Vector3(1.15, 3.05, 0.02)
	housing.material_override = _material("traffic_housing", Color(0.055, 0.065, 0.07), 0.22, 0.58)
	root.add_child(housing)

	var light_colors: Array[Color] = [
		Color(0.95, 0.035, 0.018),
		Color(1.0, 0.56, 0.025),
		Color(0.04, 0.72, 0.18)
	]
	var signal_materials: Array[StandardMaterial3D] = []
	for light_index in range(3):
		var lamp := MeshInstance3D.new()
		lamp.name = ["Feu_rouge", "Feu_orange", "Feu_vert"][light_index]
		var sphere := SphereMesh.new()
		sphere.radius = 0.115
		sphere.height = 0.23
		sphere.radial_segments = 12
		sphere.rings = 6
		lamp.mesh = sphere
		lamp.position = Vector3(1.15, 3.42 - float(light_index) * 0.37, 0.19)
		var lens := StandardMaterial3D.new()
		lens.albedo_color = light_colors[light_index] * 0.52
		lens.emission_enabled = false
		lens.emission = light_colors[light_index]
		lens.emission_energy_multiplier = 0.0
		lens.roughness = 0.25
		lamp.material_override = lens
		root.add_child(lamp)
		signal_materials.append(lens)
	# Traverse métallique et afficheur rouge inspirés des installations vues dans le reportage.
	var arm := MeshInstance3D.new()
	arm.name = "Console_horizontale"
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(3.0, 0.13, 0.16)
	arm.mesh = arm_mesh
	arm.position = Vector3(0.2, 3.62, 0.0)
	arm.material_override = _material("traffic_arm", Color(0.20, 0.24, 0.25), 0.55, 0.4)
	root.add_child(arm)
	var countdown_case := MeshInstance3D.new()
	countdown_case.name = "Boitier_compte_a_rebours"
	var countdown_mesh := BoxMesh.new()
	countdown_mesh.size = Vector3(0.62, 0.48, 0.22)
	countdown_case.mesh = countdown_mesh
	countdown_case.position = Vector3(2.0, 3.62, 0.16)
	countdown_case.material_override = _material("countdown_case", Color(0.025, 0.03, 0.035), 0.2, 0.4)
	root.add_child(countdown_case)
	var countdown_label := Label3D.new()
	countdown_label.name = "Afficheur_numerique"
	countdown_label.text = "06"
	countdown_label.font_size = 84
	countdown_label.pixel_size = 0.006
	countdown_label.position = Vector3(2.0, 3.62, 0.29)
	countdown_label.modulate = Color(1.0, 0.025, 0.01)
	countdown_label.outline_size = 4
	countdown_label.outline_modulate = Color(0.1, 0.005, 0.0)
	root.add_child(countdown_label)

	_traffic_lights.append({
		"materials": signal_materials,
		"countdown": countdown_label,
		"phase_group": "global_synchronised",
		"position": Vector3(point.x, ground_y, point.y),
		"direction": Vector3(direction.x, 0.0, direction.y)
	})



func _nearest_road_direction(point: Vector2, segments: Array[Dictionary]) -> Vector2:
	var best_distance := INF
	var best_direction := Vector2.ZERO
	for segment in segments:
		var start: Vector2 = segment.start
		var finish: Vector2 = segment.end
		var delta := finish - start
		var length_squared := delta.length_squared()
		if length_squared < 0.01:
			continue
		var weight := clampf((point - start).dot(delta) / length_squared, 0.0, 1.0)
		var closest := start + delta * weight
		var distance := point.distance_to(closest)
		if distance < best_distance:
			best_distance = distance
			best_direction = delta.normalized()
	return best_direction if best_distance <= 14.0 else Vector2.ZERO


func _add_crosswalk(point: Vector2, ground_y: float, road_direction: Vector2) -> void:
	var root := Node3D.new()
	root.name = "Passage_pieton_%02d" % get_child_count()
	root.position = Vector3(point.x, ground_y + 0.045, point.y)
	root.rotation.y = atan2(road_direction.x, road_direction.y)
	add_child(root)
	var stripe_material := _material("crosswalk_white", Color(0.92, 0.93, 0.88), 0.0, 0.88)
	for stripe_index in range(7):
		var stripe := MeshInstance3D.new()
		stripe.name = "Bande_blanche_%02d" % stripe_index
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.34, 0.025, 4.8)
		stripe.mesh = mesh
		stripe.position = Vector3(-1.35 + float(stripe_index) * 0.45, 0.0, 0.0)
		stripe.material_override = stripe_material
		root.add_child(stripe)

func _add_pedestrian_sign(point: Vector2, ground_y: float, direction: Vector2) -> void:
	var root := Node3D.new()
	root.name = "Panneau_Pietons_%02d" % get_child_count()
	root.position = Vector3(point.x, ground_y, point.y)
	root.rotation.y = atan2(direction.x, direction.y)
	add_child(root)
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.035
	pole_mesh.bottom_radius = 0.045
	pole_mesh.height = 2.45
	pole.mesh = pole_mesh
	pole.position.y = 1.22
	pole.material_override = _material("galvanised", Color(0.48, 0.53, 0.55), 0.68, 0.38)
	root.add_child(pole)
	var board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(0.78, 0.78, 0.08)
	board.mesh = board_mesh
	board.position.y = 2.15
	board.material_override = _material("pedestrian_blue", Color(0.025, 0.22, 0.56), 0.0, 0.62)
	root.add_child(board)
	var label := Label3D.new()
	label.text = "PIÉTONS"
	label.font_size = 25
	label.pixel_size = 0.005
	label.position = Vector3(0, 2.15, 0.055)
	label.modulate = Color.WHITE
	label.outline_size = 3
	label.outline_modulate = Color(0.02, 0.08, 0.16)
	root.add_child(label)

func _add_priority_signal_sites(junctions: Dictionary) -> void:
	# Coordonnées cartographiques des sites signalés/identifiés par sources publiques.
	# Le feu est accroché au nœud OSM le plus proche, sous réserve d'un snap court.
	var sites: Array[Dictionary] = [
		{"name": "Rond-point Acaé / Place Jean-François Aveyra", "lat": 0.34759, "lon": 9.47417, "max_snap": 190.0},
		{"name": "Carrefour face au Palais présidentiel", "lat": 0.39237, "lon": 9.44235, "max_snap": 180.0},
		{"name": "Feux tricolores d’Akébé", "lat": 0.38806, "lon": 9.45972, "max_snap": 260.0}
	]
	var added := 0
	for site in sites:
		var target := _geo_to_world([float(site.lon), float(site.lat)])
		var best_entry: Dictionary = {}
		var best_distance := INF
		for key in junctions:
			var entry: Dictionary = junctions[key]
			var distance := _geo_to_world(entry.coordinate).distance_to(target)
			if distance < best_distance:
				best_distance = distance
				best_entry = entry
		if best_entry.is_empty() or best_distance > float(site.max_snap):
			push_warning("Signalisation : carrefour OSM non trouvé près de %s (%.0f m)." % [site.name, best_distance])
			continue
		var approaches: Array = best_entry.get("approaches", [])
		if approaches.size() < 2:
			continue
		var intersection: Vector2 = _geo_to_world(best_entry.coordinate)
		var selected: Dictionary = approaches[0]
		var selected_priority := -1
		for approach in approaches:
			var priority := _road_priority(str(approach.kind))
			if priority > selected_priority:
				selected = approach
				selected_priority = priority
		var direction: Vector2 = (selected.world - intersection).normalized()
		var light_point := intersection + direction * 5.0
		var already_covered := false
		for existing in _traffic_lights:
			var existing_position: Vector3 = existing.get("position", Vector3.ZERO)
			if Vector2(existing_position.x, existing_position.z).distance_to(light_point) < 24.0:
				already_covered = true
				break
		if direction.length_squared() > 0.1 and not already_covered:
			_add_traffic_light(light_point, _terrain_height(intersection), direction)
			added += 1
	print("LIBREVILLE STORIES | sites prioritaires ajoutés : %d/%d" % [added, sites.size()])

func _add_speed_limit_sign(point: Vector2, ground_y: float, direction: Vector2, speed: int) -> void:
	var root := Node3D.new()
	root.name = "Panneau_limitation_%02d" % get_child_count()
	root.position = Vector3(point.x, ground_y, point.y)
	root.rotation.y = atan2(direction.x, direction.y)
	add_child(root)
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.035
	pole_mesh.bottom_radius = 0.05
	pole_mesh.height = 2.65
	pole.mesh = pole_mesh
	pole.position.y = 1.32
	pole.material_override = _material("speed_pole", Color(0.48, 0.52, 0.54), 0.65, 0.4)
	root.add_child(pole)
	var outer := MeshInstance3D.new()
	outer.name = "Anneau_rouge_limitation"
	var outer_mesh := CylinderMesh.new()
	outer_mesh.top_radius = 0.48
	outer_mesh.bottom_radius = 0.48
	outer_mesh.height = 0.085
	outer_mesh.radial_segments = 32
	outer.mesh = outer_mesh
	outer.rotation.x = PI * 0.5
	outer.position = Vector3(0, 2.35, 0.02)
	outer.material_override = _material("speed_red", Color(0.82, 0.025, 0.02), 0.0, 0.48)
	root.add_child(outer)
	var face := MeshInstance3D.new()
	face.name = "Disque_blanc_limitation"
	var face_mesh := CylinderMesh.new()
	face_mesh.top_radius = 0.395
	face_mesh.bottom_radius = 0.395
	face_mesh.height = 0.09
	face_mesh.radial_segments = 32
	face.mesh = face_mesh
	face.rotation.x = PI * 0.5
	face.position = Vector3(0, 2.35, 0.075)
	face.material_override = _material("speed_white", Color(0.97, 0.97, 0.94), 0.0, 0.55)
	root.add_child(face)
	var label := Label3D.new()
	label.name = "Vitesse_kmh"
	label.text = str(speed)
	label.font_size = 66
	label.pixel_size = 0.008
	label.position = Vector3(0, 2.35, 0.135)
	label.modulate = Color(0.08, 0.08, 0.08)
	label.outline_size = 2
	label.outline_modulate = Color.WHITE
	root.add_child(label)

func _add_yield_sign(point: Vector2, ground_y: float, direction: Vector2) -> void:
	var root := Node3D.new()
	root.name = "Panneau_CEDEZ_LE_PASSAGE_%02d" % get_child_count()
	root.position = Vector3(point.x, ground_y, point.y)
	root.rotation.y = atan2(direction.x, direction.y)
	add_child(root)
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.035
	pole_mesh.bottom_radius = 0.05
	pole_mesh.height = 2.55
	pole.mesh = pole_mesh
	pole.position.y = 1.27
	pole.material_override = _material("yield_pole", Color(0.48, 0.52, 0.54), 0.65, 0.4)
	root.add_child(pole)
	var border := MeshInstance3D.new()
	border.name = "Triangle_rouge"
	var border_mesh := CylinderMesh.new()
	border_mesh.top_radius = 0.62
	border_mesh.bottom_radius = 0.62
	border_mesh.height = 0.085
	border_mesh.radial_segments = 3
	border.mesh = border_mesh
	border.rotation = Vector3(PI * 0.5, 0.0, PI)
	border.position = Vector3(0, 2.22, 0.02)
	border.material_override = _material("yield_red", Color(0.82, 0.025, 0.02), 0.0, 0.48)
	root.add_child(border)
	var face := MeshInstance3D.new()
	face.name = "Triangle_blanc"
	var face_mesh := CylinderMesh.new()
	face_mesh.top_radius = 0.49
	face_mesh.bottom_radius = 0.49
	face_mesh.height = 0.09
	face_mesh.radial_segments = 3
	face.mesh = face_mesh
	face.rotation = Vector3(PI * 0.5, 0.0, PI)
	face.position = Vector3(0, 2.22, 0.075)
	face.material_override = _material("yield_white", Color(0.97, 0.97, 0.94), 0.0, 0.55)
	root.add_child(face)
	var label := Label3D.new()
	label.name = "Texte_CEDEZ_LE_PASSAGE"
	label.text = "CEDEZ"
	label.font_size = 25
	label.pixel_size = 0.006
	label.position = Vector3(0, 2.22, 0.14)
	label.modulate = Color(0.12, 0.12, 0.12)
	label.outline_size = 2
	label.outline_modulate = Color.WHITE
	root.add_child(label)


func _add_one_way_sign(point: Vector2, ground_y: float, facing: Vector2) -> void:
	var root := Node3D.new()
	root.name = "Panneau_sens_unique_%02d" % get_child_count()
	root.position = Vector3(point.x, ground_y, point.y)
	root.rotation.y = atan2(facing.x, facing.y)
	add_child(root)
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.035
	pole_mesh.bottom_radius = 0.05
	pole_mesh.height = 2.55
	pole.mesh = pole_mesh
	pole.position.y = 1.27
	pole.material_override = _material("oneway_pole", Color(0.48, 0.52, 0.54), 0.65, 0.4)
	root.add_child(pole)
	var board := MeshInstance3D.new()
	board.name = "Panneau_bleu_sens_unique"
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(0.72, 0.95, 0.09)
	board.mesh = board_mesh
	board.position = Vector3(0, 2.2, 0.025)
	board.material_override = _material("oneway_blue", Color(0.025, 0.20, 0.55), 0.0, 0.55)
	root.add_child(board)
	var arrow := Label3D.new()
	arrow.name = "Fleche_sens_circulation"
	arrow.text = "↑"
	arrow.font_size = 112
	arrow.pixel_size = 0.008
	arrow.position = Vector3(0, 2.2, 0.085)
	arrow.modulate = Color.WHITE
	arrow.outline_size = 3
	arrow.outline_modulate = Color(0.01, 0.08, 0.25)
	root.add_child(arrow)


func _add_no_entry_sign(point: Vector2, ground_y: float, facing: Vector2) -> void:
	var root := Node3D.new()
	root.name = "Panneau_sens_interdit_%02d" % get_child_count()
	root.position = Vector3(point.x, ground_y, point.y)
	root.rotation.y = atan2(facing.x, facing.y)
	add_child(root)
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.035
	pole_mesh.bottom_radius = 0.05
	pole_mesh.height = 2.5
	pole.mesh = pole_mesh
	pole.position.y = 1.25
	pole.material_override = _material("no_entry_pole", Color(0.48, 0.52, 0.54), 0.65, 0.4)
	root.add_child(pole)
	var rim := MeshInstance3D.new()
	rim.name = "Disque_rouge_sens_interdit"
	var rim_mesh := CylinderMesh.new()
	rim_mesh.top_radius = 0.48
	rim_mesh.bottom_radius = 0.48
	rim_mesh.height = 0.085
	rim_mesh.radial_segments = 32
	rim.mesh = rim_mesh
	rim.rotation.x = PI * 0.5
	rim.position = Vector3(0, 2.22, 0.02)
	rim.material_override = _material("no_entry_red", Color(0.82, 0.025, 0.02), 0.0, 0.48)
	root.add_child(rim)
	var bar := MeshInstance3D.new()
	bar.name = "Barre_blanche_interdiction"
	var bar_mesh := BoxMesh.new()
	bar_mesh.size = Vector3(0.62, 0.13, 0.10)
	bar.mesh = bar_mesh
	bar.position = Vector3(0, 2.22, 0.085)
	bar.material_override = _material("no_entry_white", Color(0.97, 0.97, 0.94), 0.0, 0.55)
	root.add_child(bar)


func _add_road_hazard_sign(point: Vector2, ground_y: float, facing: Vector2, hazard_kind: String) -> void:
	var root := Node3D.new()
	root.name = "Panneau_alerte_ralentisseur_%02d" % get_child_count()
	root.position = Vector3(point.x, ground_y, point.y)
	root.rotation.y = atan2(facing.x, facing.y)
	add_child(root)
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.035
	pole_mesh.bottom_radius = 0.05
	pole_mesh.height = 2.5
	pole.mesh = pole_mesh
	pole.position.y = 1.25
	pole.material_override = _material("hazard_pole", Color(0.48, 0.52, 0.54), 0.65, 0.4)
	root.add_child(pole)
	var border := MeshInstance3D.new()
	border.name = "Triangle_alerte_rouge"
	var border_mesh := CylinderMesh.new()
	border_mesh.top_radius = 0.57
	border_mesh.bottom_radius = 0.57
	border_mesh.height = 0.085
	border_mesh.radial_segments = 3
	border.mesh = border_mesh
	border.rotation = Vector3(PI * 0.5, 0.0, PI)
	border.position = Vector3(0, 2.18, 0.02)
	border.material_override = _material("hazard_red", Color(0.82, 0.025, 0.02), 0.0, 0.48)
	root.add_child(border)
	var face := MeshInstance3D.new()
	face.name = "Triangle_alerte_blanc"
	var face_mesh := CylinderMesh.new()
	face_mesh.top_radius = 0.46
	face_mesh.bottom_radius = 0.46
	face_mesh.height = 0.09
	face_mesh.radial_segments = 3
	face.mesh = face_mesh
	face.rotation = Vector3(PI * 0.5, 0.0, PI)
	face.position = Vector3(0, 2.18, 0.075)
	face.material_override = _material("hazard_white", Color(0.97, 0.97, 0.94), 0.0, 0.55)
	root.add_child(face)
	var pictogram := Label3D.new()
	pictogram.name = "Symbole_ralentisseur"
	pictogram.text = "!"
	if hazard_kind in ["bump", "hump", "table", "cushion"]:
		pictogram.text = "∩"
	elif hazard_kind == "chicane":
		pictogram.text = "↝"
	pictogram.font_size = 86
	pictogram.pixel_size = 0.008
	pictogram.position = Vector3(0, 2.18, 0.14)
	pictogram.modulate = Color(0.12, 0.12, 0.12)
	pictogram.outline_size = 2
	pictogram.outline_modulate = Color.WHITE
	root.add_child(pictogram)


func _add_bus_stop_sign(point: Vector2, ground_y: float, facing: Vector2) -> void:
	var root := Node3D.new()
	root.name = "Panneau_arret_bus_%02d" % get_child_count()
	root.position = Vector3(point.x, ground_y, point.y)
	root.rotation.y = atan2(facing.x, facing.y)
	add_child(root)
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.035
	pole_mesh.bottom_radius = 0.05
	pole_mesh.height = 2.65
	pole.mesh = pole_mesh
	pole.position.y = 1.32
	pole.material_override = _material("bus_stop_pole", Color(0.48, 0.52, 0.54), 0.65, 0.4)
	root.add_child(pole)
	var board := MeshInstance3D.new()
	board.name = "Panneau_bleu_arret_bus"
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(0.72, 0.9, 0.09)
	board.mesh = board_mesh
	board.position = Vector3(0, 2.25, 0.025)
	board.material_override = _material("bus_stop_blue", Color(0.025, 0.20, 0.55), 0.0, 0.55)
	root.add_child(board)
	var label := Label3D.new()
	label.name = "Pictogramme_bus"
	label.text = "BUS"
	label.font_size = 62
	label.pixel_size = 0.008
	label.position = Vector3(0, 2.25, 0.085)
	label.modulate = Color.WHITE
	label.outline_size = 3
	label.outline_modulate = Color(0.01, 0.08, 0.25)
	root.add_child(label)


func _add_parking_restriction_sign(point: Vector2, ground_y: float, facing: Vector2, restriction_kind: String) -> void:
	var root := Node3D.new()
	root.name = "Panneau_%s_%02d" % ["arret_interdit" if restriction_kind == "no_stopping" else "stationnement_interdit", get_child_count()]
	root.position = Vector3(point.x, ground_y, point.y)
	root.rotation.y = atan2(facing.x, facing.y)
	add_child(root)
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.035
	pole_mesh.bottom_radius = 0.05
	pole_mesh.height = 2.55
	pole.mesh = pole_mesh
	pole.position.y = 1.27
	pole.material_override = _material("parking_pole", Color(0.48, 0.52, 0.54), 0.65, 0.4)
	root.add_child(pole)
	var disc := MeshInstance3D.new()
	disc.name = "Disque_interdiction_bleu"
	var disc_mesh := CylinderMesh.new()
	disc_mesh.top_radius = 0.46
	disc_mesh.bottom_radius = 0.46
	disc_mesh.height = 0.085
	disc_mesh.radial_segments = 32
	disc.mesh = disc_mesh
	disc.rotation.x = PI * 0.5
	disc.position = Vector3(0, 2.25, 0.02)
	disc.material_override = _material("parking_blue", Color(0.025, 0.16, 0.48), 0.0, 0.48)
	root.add_child(disc)
	var slash := MeshInstance3D.new()
	slash.name = "Bande_interdiction_rouge"
	var slash_mesh := BoxMesh.new()
	slash_mesh.size = Vector3(0.78, 0.105, 0.10)
	slash.mesh = slash_mesh
	slash.position = Vector3(0, 2.25, 0.085)
	slash.rotation.z = deg_to_rad(-35.0)
	slash.material_override = _material("parking_red", Color(0.88, 0.025, 0.02), 0.0, 0.42)
	root.add_child(slash)
	if restriction_kind == "no_stopping":
		var second_slash := MeshInstance3D.new()
		second_slash.name = "Seconde_bande_interdiction"
		var second_mesh := BoxMesh.new()
		second_mesh.size = Vector3(0.78, 0.105, 0.10)
		second_slash.mesh = second_mesh
		second_slash.position = Vector3(0, 2.25, 0.09)
		second_slash.rotation.z = deg_to_rad(35.0)
		second_slash.material_override = _material("parking_red", Color(0.88, 0.025, 0.02), 0.0, 0.42)
		root.add_child(second_slash)
