extends Node3D

const MOTION_PROFILE = preload("res://game/scripts/humanoid_motion_profile.gd")
## Population légère de Libreville : circulation visuelle et piétons animés.
## Les véhicules sont cinématiques (sans physique) pour préserver les performances.

const NPC_CHARACTER_SCENE := preload("res://game/scenes/npc_character.tscn")

const ROAD_PATH_A: Array[Vector3] = [
	Vector3(-1980.46, 0.0, -399.26),
	Vector3(-1971.59, 0.0, -413.77),
	Vector3(-1948.99, 0.0, -419.87),
	Vector3(-1931.77, 0.0, -424.52),
	Vector3(-1906.84, 0.0, -428.24),
	Vector3(-1880.79, 0.0, -431.12),
	Vector3(-1853.04, 0.0, -432.66),
	Vector3(-1826.51, 0.0, -432.77),
	Vector3(-1800.30, 0.0, -431.94)
]
const PEDESTRIAN_PATH_A: Array[Vector3] = [
	Vector3(-1931.77, 0.0, -424.52),
	Vector3(-1930.98, 0.0, -410.96),
	Vector3(-1928.93, 0.0, -392.10),
	Vector3(-1904.45, 0.0, -396.46),
	Vector3(-1885.44, 0.0, -399.41),
	Vector3(-1861.82, 0.0, -401.70),
	Vector3(-1846.16, 0.0, -402.28),
	Vector3(-1827.04, 0.0, -401.82)
]
const PEDESTRIAN_PATH_B: Array[Vector3] = [
	Vector3(-1953.45, 0.0, -557.50),
	Vector3(-1954.81, 0.0, -606.84),
	Vector3(-1954.05, 0.0, -634.48),
	Vector3(-1953.45, 0.0, -667.02),
	Vector3(-1951.55, 0.0, -692.76),
	Vector3(-1949.88, 0.0, -712.44),
	Vector3(-1946.96, 0.0, -735.38)
]

var _traffic: Array[Dictionary] = []
var _pedestrians: Array[Dictionary] = []
var _road_materials: Array[StandardMaterial3D] = []
var _skin_materials: Array[StandardMaterial3D] = []
var _clothing_materials: Array[StandardMaterial3D] = []
var _wheel_material: StandardMaterial3D
# Même repère géographique que TrafficManager et zone_world_root.gd.
const CENTER_LAT := 0.400
const CENTER_LON := 9.4475
const METERS_PER_DEG := 111320.0
const MAP_WORLD_ANCHOR := Vector2(-1790.0, -570.0)
const PLAYABLE_SOUTH := 0.355
const PLAYABLE_NORTH := 0.445
const PLAYABLE_WEST := 9.400
const PLAYABLE_EAST := 9.495

var _world_map: Node
var _traffic_signs: Node
var _location_catalog: Array[Dictionary] = []
var _pedestrian_astar: AStar2D
var _pedestrian_component_by_node: PackedInt32Array = PackedInt32Array()
var _pedestrian_network_loaded := false

func _ready() -> void:
	add_to_group("baie_des_rois_ambient_population")
	_world_map = get_parent().get_node_or_null("WorldMap")
	_traffic_signs = get_parent().get_node_or_null("TrafficSigns")
	# La carte V01 est chargée de façon asynchrone : ne jamais convertir ou
	# placer les piétons avant que son repère et ses collisions soient prêts.
	var terrain_ready := false
	for frame_index in range(1800):
		if _world_map != null and _world_map.has_method("is_terrain_ready"):
			terrain_ready = bool(_world_map.call("is_terrain_ready"))
			if terrain_ready:
				break
		await get_tree().process_frame
	if not is_inside_tree():
		return
	if _world_map == null or not terrain_ready:
		push_warning("Population ambiante : terrain non prêt, génération des piétons annulée.")
		return
	_create_materials()
	_load_pedestrian_network()
	_load_location_catalog()
	var life_simulation := get_node_or_null("/root/LifeSimulationManager")
	if life_simulation != null and life_simulation.has_signal("resident_activity_changed"):
		var activity_callback := Callable(self, "_on_resident_activity_changed")
		if not life_simulation.is_connected("resident_activity_changed", activity_callback):
			life_simulation.connect("resident_activity_changed", activity_callback)
	# Le trafic routier est géré exclusivement par TrafficManager.
	# Ce générateur conserve uniquement les piétons ambiants.
	_spawn_pedestrians()
	print("LIBREVILLE STORIES | population ambiante : %d piétons" % _pedestrians.size())

func _on_resident_activity_changed(resident_id: String, activity: String) -> void:
	var life_simulation := get_node_or_null("/root/LifeSimulationManager")
	var activity_state: Dictionary = {}
	if life_simulation != null and life_simulation.has_method("get_resident_activity"):
		var state: Variant = life_simulation.call("get_resident_activity", resident_id)
		if state is Dictionary:
			activity_state = state
	for actor in _pedestrians:
		if str(actor.get("resident_id", "")) != resident_id:
			continue
		actor["activity"] = activity
		actor["destination"] = str(activity_state.get("destination", "home"))
		_refresh_actor_destination(actor)
		var pedestrian := actor.get("node") as Node3D
		if is_instance_valid(pedestrian):
			pedestrian.set_meta("activity", activity)
			pedestrian.set_meta("destination", str(actor["destination"]))
		break

func _process(delta: float) -> void:
	for actor in _traffic:
		_advance_actor(actor, delta, false)
	for actor in _pedestrians:
		_advance_actor(actor, delta, true)

func _create_materials() -> void:
	for color in [Color(0.72, 0.12, 0.08), Color(0.12, 0.28, 0.62), Color(0.86, 0.78, 0.54), Color(0.12, 0.42, 0.30), Color(0.72, 0.72, 0.70)]:
		_road_materials.append(_material(color, 0.48))
	for color in [Color(0.48, 0.30, 0.20), Color(0.28, 0.18, 0.12), Color(0.72, 0.52, 0.36), Color(0.82, 0.67, 0.52)]:
		_skin_materials.append(_material(color, 0.9))
	for color in [Color(0.10, 0.24, 0.56), Color(0.72, 0.18, 0.12), Color(0.12, 0.38, 0.24), Color(0.82, 0.68, 0.20), Color(0.22, 0.20, 0.22), Color(0.72, 0.72, 0.68)]:
		_clothing_materials.append(_material(color, 0.85))
	_wheel_material = _material(Color(0.035, 0.04, 0.045), 0.95)

func _material(color: Color, roughness_value: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness_value
	return material

func _spawn_traffic() -> void:
	var routes := _load_osm_routes(["motorway", "trunk", "primary", "secondary", "tertiary", "residential", "unclassified", "service"], 75.0, 1500.0)
	if routes.is_empty():
		push_warning("Routes OSM absentes dans le secteur : circulation non instanciée.")
		return
	# Répartition volontaire : petits taxis et taxi-bus des trois communes,
	# puis clandos sans livrée municipale.
	for index in range(9):
		var route: Array[Vector3] = routes[index % routes.size()]["points"].duplicate()
		if index % 2 == 1:
			route.reverse()
		var car := _build_car("TrafficCar_%02d" % index, index)
		add_child(car)
		var length := _route_length(route)
		var cruise := 5.4 + float(index % 4) * 0.55
		_traffic.append({"node": car, "route": route, "distance": fposmod(float(index) * 27.0, maxf(length, 1.0)), "speed": cruise, "cruise_speed": cruise, "lane_offset": -1.25, "phase": float(index) * 0.8})


func _build_car(car_name: String, vehicle_index: int) -> Node3D:
	var car := Node3D.new()
	car.name = car_name
	var is_clando := vehicle_index >= 6
	var is_minibus := vehicle_index >= 3 and vehicle_index <= 5
	var commune_color := Color(0.78, 0.055, 0.045) # Libreville : rouge et blanc
	if vehicle_index % 3 == 1:
		commune_color = Color(0.10, 0.43, 0.20) # Akanda : vert et blanc
	elif vehicle_index % 3 == 2:
		commune_color = Color(0.055, 0.22, 0.72) # Owendo : bleu et blanc
	var body_color := Color(0.91, 0.91, 0.87)
	if is_clando:
		var clando_colors := [Color(0.55, 0.57, 0.54), Color(0.66, 0.57, 0.43), Color(0.34, 0.38, 0.40)]
		body_color = clando_colors[(vehicle_index - 6) % clando_colors.size()]
	var paint := _material(body_color, 0.58 if is_clando else 0.42)
	var accent := _material(commune_color if not is_clando else Color(0.25, 0.25, 0.23), 0.62)
	var body_length := 4.9 if is_minibus else 4.0
	var body_width := 1.88 if is_minibus else 1.78
	var cabin_length := 2.85 if is_minibus else 2.05
	var cabin_height := 0.98 if is_minibus else 0.78
	_add_box(car, "Body", Vector3(body_length, 0.82, body_width), Vector3(0.0, 0.82, 0.0), paint)
	_add_box(car, "Cabin", Vector3(cabin_length, cabin_height, 1.62 if is_minibus else 1.55), Vector3(-0.12, 1.62 if is_minibus else 1.55, 0.0), paint)
	if not is_clando:
		# Bande latérale bicolore, visible sur les deux flancs comme livrée communale.
		for side in [-1.0, 1.0]:
			_add_box(car, "CommuneStripe", Vector3(body_length * 0.72, 0.22, 0.035), Vector3(-0.02, 0.78, side * (body_width * 0.5 + 0.02)), accent)
		var taxi_sign_material := _material(Color(0.92, 0.91, 0.83), 0.55)
		var taxi_sign := _add_box(car, "TaxiRoofSign", Vector3(0.66 if is_minibus else 0.54, 0.16, 0.32), Vector3(-0.18, 2.16 if is_minibus else 2.04, 0.0), accent)
		var taxi_label := Label3D.new()
		taxi_label.name = "TaxiLabel"
		taxi_label.text = "TAXI-BUS" if is_minibus else "TAXI"
		taxi_label.font_size = 18 if is_minibus else 22
		taxi_label.pixel_size = 0.004
		taxi_label.position = Vector3(0.0, 0.0, 0.18)
		taxi_label.modulate = Color(1.0, 1.0, 1.0)
		taxi_sign.add_child(taxi_label)
	var glass := _material(Color(0.055, 0.12, 0.16), 0.16)
	_add_box(car, "Windshield", Vector3(0.06, 0.55, 1.42), Vector3(0.88, 1.57, 0.0), glass)
	_add_box(car, "RearWindow", Vector3(0.06, 0.52, 1.38), Vector3(-1.22, 1.57, 0.0), glass)
	# Vitres latérales distinctes ; le taxi-bus reçoit une rangée de fenêtres plus longue.
	var window_positions := [-0.72, 0.30, 1.05] if is_minibus else [-0.55, 0.55]
	for side in [-1.0, 1.0]:
		for window_x in window_positions:
			_add_box(car, "SideWindow", Vector3(0.72 if is_minibus else 0.62, 0.43, 0.035), Vector3(window_x, 1.62 if is_minibus else 1.57, side * 0.82), glass)
		if is_minibus:
			# Trait de porte coulissante caractéristique du taxi-bus.
			var door_line := _material(Color(0.34, 0.35, 0.33), 0.75)
			_add_box(car, "SlidingDoorSeam", Vector3(0.025, 0.68, 0.025), Vector3(-0.12, 0.96, side * 0.96), door_line)
	# Les taxis du quotidien ne sortent pas tous du garage : poussière,
	# peinture ternie, petites rayures et quelques bosses discrètes.
	_add_vehicle_wear(car, vehicle_index, body_length, body_width, is_clando, is_minibus)
	var lamp := _material(Color(1.0, 0.86, 0.56), 0.3)
	var tail := _material(Color(0.72, 0.035, 0.025), 0.35)
	var brake := _material(Color(0.95, 0.025, 0.012), 0.28)
	brake.emission_enabled = true
	brake.emission = Color(1.0, 0.015, 0.005)
	brake.emission_energy_multiplier = 0.0
	for side in [-1.0, 1.0]:
		var indicator := _material(Color(1.0, 0.32, 0.015), 0.32)
		indicator.emission_enabled = true
		indicator.emission = Color(1.0, 0.22, 0.005)
		indicator.emission_energy_multiplier = 0.0
		_add_box(car, "Headlight", Vector3(0.10, 0.20, 0.34), Vector3(body_length * 0.5 + 0.02, 0.82, side * 0.58), lamp)
		_add_box(car, "Taillight", Vector3(0.10, 0.20, 0.34), Vector3(-body_length * 0.5 - 0.02, 0.82, side * 0.58), tail)
		var brake_lamp := _add_box(car, "BrakeLight_%s" % str(side), Vector3(0.09, 0.14, 0.24), Vector3(-body_length * 0.5 - 0.075, 0.82, side * 0.58), brake)
		brake_lamp.set_meta("lamp_material", brake)
		var front_indicator := _add_box(car, "FrontIndicator_%s" % str(side), Vector3(0.08, 0.10, 0.22), Vector3(body_length * 0.5 + 0.075, 0.83, side * 0.72), indicator)
		front_indicator.set_meta("indicator_material", indicator)
		front_indicator.set_meta("indicator_side", side)
		var rear_indicator := _add_box(car, "RearIndicator_%s" % str(side), Vector3(0.08, 0.10, 0.22), Vector3(-body_length * 0.5 - 0.075, 0.83, side * 0.72), indicator)
		rear_indicator.set_meta("indicator_material", indicator)
		rear_indicator.set_meta("indicator_side", side)
		for axle in ([-1.65, 1.65] if is_minibus else [-1.25, 1.25]):
			var wheel := MeshInstance3D.new()
			wheel.name = "Wheel"
			var mesh := CylinderMesh.new()
			mesh.top_radius = 0.38
			mesh.bottom_radius = 0.38
			mesh.height = 0.22
			mesh.radial_segments = 10
			wheel.mesh = mesh
			wheel.material_override = _wheel_material
			wheel.rotation.z = PI * 0.5
			wheel.position = Vector3(axle, 0.38, side * 0.88)
			car.add_child(wheel)
	return car


func _add_vehicle_wear(car: Node3D, vehicle_index: int, body_length: float, body_width: float, is_clando: bool, is_minibus: bool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8300 + vehicle_index * 97
	var dusty_material := _material(Color(0.39, 0.34, 0.27), 0.96)
	var scratch_material := _material(Color(0.30, 0.29, 0.26), 0.9)
	var faded_material := _material(Color(0.68, 0.66, 0.59) if not is_clando else Color(0.43, 0.43, 0.40), 0.88)
	var wear_level := 0.38 + float(vehicle_index % 4) * 0.16
	if is_clando:
		wear_level = 0.72
	# Bande de poussière et de boue légère au bas des portières.
	for side in [-1.0, 1.0]:
		var dirt := _add_box(car, "RoadDust", Vector3(body_length * 0.70, 0.10 + wear_level * 0.06, 0.025), Vector3(0.0, 0.48, side * (body_width * 0.5 + 0.025)), dusty_material)
		dirt.rotation.x = rng.randf_range(-0.035, 0.035)
		var marks := 1 + int(wear_level * 3.0)
		for mark_index in range(marks):
			var x := rng.randf_range(-body_length * 0.38, body_length * 0.38)
			var y := rng.randf_range(0.62, 0.91)
			var length := rng.randf_range(0.10, 0.34)
			var scratch := _add_box(car, "PaintScuff", Vector3(length, rng.randf_range(0.018, 0.045), 0.018), Vector3(x, y, side * (body_width * 0.5 + 0.027)), faded_material if mark_index % 2 == 0 else scratch_material)
			scratch.rotation.z = rng.randf_range(-0.12, 0.12)
	# Quelques impacts de pare-chocs et panneaux légèrement cabossés.
	if vehicle_index % 3 != 1 or is_clando:
		var bumper_scuff := _add_box(car, "BumperScuff", Vector3(rng.randf_range(0.30, 0.62), 0.12, 0.025), Vector3(-body_length * 0.5 - 0.035, 0.70, rng.randf_range(-0.48, 0.48)), scratch_material)
		bumper_scuff.rotation.y = rng.randf_range(-0.18, 0.18)
	if vehicle_index % 2 == 0 or is_clando:
		var dent_side := -1.0 if vehicle_index % 2 == 0 else 1.0
		var dent := _add_box(car, "SmallDentShadow", Vector3(rng.randf_range(0.18, 0.32), 0.07, 0.018), Vector3(rng.randf_range(-0.75, 0.65), rng.randf_range(0.70, 0.88), dent_side * (body_width * 0.5 + 0.03)), scratch_material)
		dent.rotation.z = rng.randf_range(-0.16, 0.16)
	# Le taxi-bus ancien peut avoir une carrosserie plus marquée, sans devenir une épave.
	if is_minibus and vehicle_index % 2 == 1:
		var faded_panel := _add_box(car, "FadedSlidingDoor", Vector3(0.62, 0.40, 0.02), Vector3(-0.12, 0.90, body_width * 0.5 + 0.035), faded_material)
		faded_panel.rotation.z = -0.025

const MAX_VISIBLE_RESIDENTS := 12

func _spawn_pedestrians() -> void:
	var routes := _load_osm_routes(["footway", "pedestrian", "path", "steps", "living_street"], 22.0, 1100.0)
	if routes.is_empty():
		routes = [{"points": PEDESTRIAN_PATH_A}, {"points": PEDESTRIAN_PATH_B}]
	var population := get_node_or_null("/root/PopulationManager")
	if population == null or not population.get("residents") is Dictionary:
		push_warning("Population ambiante : PopulationManager indisponible, aucun résident réel à instancier.")
		return
	var resident_ids: Array[String] = []
	var residents: Dictionary = population.get("residents")
	for resident_key in residents:
		var resident: Dictionary = residents[resident_key]
		if bool(resident.get("alive", false)):
			resident_ids.append(str(resident_key))
	resident_ids.sort()
	if resident_ids.is_empty():
		push_warning("Population ambiante : aucun résident vivant disponible.")
		return

	# Garantit une présence visible d'enfants dans la foule quand la population
	# en contient, sans remplacer les autres résidents ni modifier leurs identités.
	var child_ids: Array[String] = []
	var senior_male_ids: Array[String] = []
	var other_ids: Array[String] = []
	for candidate_id in resident_ids:
		var candidate: Dictionary = residents[candidate_id]
		var candidate_age := int(candidate.get("age_years", candidate.get("age", 28)))
		var candidate_gender := str(candidate.get("gender", candidate.get("sex", ""))).to_lower()
		if candidate_age < 13:
			child_ids.append(candidate_id)
		elif candidate_age >= 65 and candidate_gender in ["homme", "male", "man"]:
			senior_male_ids.append(candidate_id)
		else:
			other_ids.append(candidate_id)
	senior_male_ids.sort_custom(func(a, b):
		return int(residents[a].get("age_years", 0)) > int(residents[b].get("age_years", 0))
	)

	var visible_resident_ids: Array[String] = []
	var visible_count := mini(MAX_VISIBLE_RESIDENTS, resident_ids.size())
	var child_cursor := 0
	var senior_cursor := 0
	var other_cursor := 0
	# Réserve une place à un homme âgé pour rendre le gabarit Ernest visible
	# dans le monde vivant, sans fabriquer un résident ni modifier son identité.
	if visible_count > 0 and not senior_male_ids.is_empty():
		visible_resident_ids.append(senior_male_ids[0])
		senior_cursor = 1
	while visible_resident_ids.size() < visible_count:
		var reserve_child_slot := visible_resident_ids.size() % 4 == 3
		if reserve_child_slot and child_cursor < child_ids.size():
			visible_resident_ids.append(child_ids[child_cursor])
			child_cursor += 1
		elif other_cursor < other_ids.size():
			visible_resident_ids.append(other_ids[other_cursor])
			other_cursor += 1
		elif senior_cursor < senior_male_ids.size():
			visible_resident_ids.append(senior_male_ids[senior_cursor])
			senior_cursor += 1
		elif child_cursor < child_ids.size():
			visible_resident_ids.append(child_ids[child_cursor])
			child_cursor += 1
		else:
			break

	var life_simulation := get_node_or_null("/root/LifeSimulationManager")
	for index in range(visible_resident_ids.size()):
		var resident_id := visible_resident_ids[index]
		var resident: Dictionary = residents[resident_id]
		var route: Array[Vector3] = routes[index % routes.size()]["points"].duplicate()
		if index % 2 == 1:
			route.reverse()
		var actor_name := "Resident_%s" % resident_id
		# Le modèle GLB est choisi de façon stable depuis l'identité du résident.
		# En cas de GLB absent/invalide, on conserve le personnage procédural de secours.
		var pedestrian: Node3D
		var model_library := get_node_or_null("/root/NPCModelLibrary")
		if model_library != null and model_library.has_method("instantiate_for_resident"):
			pedestrian = model_library.call("instantiate_for_resident", resident) as Node3D
			if pedestrian != null:
				pedestrian.set_meta("npc_glb_model", true)
		if pedestrian == null:
			pedestrian = NPC_CHARACTER_SCENE.instantiate() as Node3D
			if pedestrian != null and pedestrian.has_method("configure"):
				pedestrian.call("configure", resident)
		if pedestrian == null:
			pedestrian = _build_pedestrian(actor_name, index)
		var age_years := int(resident.get("age_years", resident.get("age", 28)))
		var gender := str(resident.get("gender", resident.get("sex", "homme")))
		var motion_profile: Dictionary = MOTION_PROFILE.build(gender, age_years, resident_id.hash())
		pedestrian.name = actor_name
		pedestrian.set_meta("resident_id", resident_id)
		pedestrian.add_to_group("baie_des_rois_activity_resident")
		pedestrian.set_meta("resident_name", str(resident.get("first_name", "")) + " " + str(resident.get("last_name", "")))
		pedestrian.set_meta("district", str(resident.get("district", "")))
		pedestrian.set_meta("job", str(resident.get("job", "")))
		pedestrian.set_meta("age_years", age_years)
		pedestrian.set_meta("gender", gender)
		pedestrian.set_meta("motion_profile", motion_profile)
		add_child(pedestrian)
		var length := _route_length(route)
		var activity: Dictionary = {}
		if life_simulation != null and life_simulation.has_method("get_resident_activity"):
			var activity_value: Variant = life_simulation.call("get_resident_activity", resident_id)
			if activity_value is Dictionary:
				activity = activity_value
		var current_activity := str(activity.get("activity", "maison"))
		var current_destination := str(activity.get("destination", "home"))
		pedestrian.set_meta("activity", current_activity)
		pedestrian.set_meta("destination", current_destination)
		var speed := 0.72 + float(index % 3) * 0.16 # Le profil d’âge est appliqué une seule fois pendant la navigation.
		var initial_distance := fposmod(float(index) * 13.0, maxf(length, 1.0))
		var initial_sample := _sample_route(route, initial_distance)
		var initial_position: Vector3 = initial_sample["position"]
		initial_position.y = _ground_height(initial_position.x, initial_position.z) + 0.02
		pedestrian.global_position = initial_position
		var initial_direction: Vector3 = initial_sample["direction"]
		if initial_direction.length_squared() > 0.001:
			pedestrian.rotation.y = atan2(initial_direction.x, initial_direction.z)
		_pedestrians.append({
			"node": pedestrian,
			"resident_id": resident_id,
			"age_years": age_years,
			"gender": gender,
			"motion_profile": motion_profile,
			"district": str(resident.get("district", "")),
			"job": str(resident.get("job", "")),
			"activity": current_activity,
			"destination": current_destination,
			"route": route,
			"distance": initial_distance,
			"speed": speed,
			"cruise_speed": speed,
			"phase": float(index) * 1.3
		})
		_refresh_actor_destination(_pedestrians.back())

func _load_location_catalog() -> void:
	const CATALOG_PATH := "res://data/simulation/location_catalog.json"
	if not FileAccess.file_exists(CATALOG_PATH):
		push_warning("Catalogue des lieux absent : les destinations physiques restent désactivées.")
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
	if not parsed is Dictionary:
		push_warning("Catalogue des lieux illisible.")
		return
	var entries: Variant = parsed.get("locations", [])
	if not entries is Array:
		push_warning("Catalogue des lieux : champ locations invalide.")
		return
	for entry in entries:
		if not entry is Dictionary or not entry.has("latitude") or not entry.has("longitude"):
			continue
		var indexed_entry: Dictionary = entry.duplicate(true)
		indexed_entry["network_node_id"] = -1
		indexed_entry["network_snap_distance"] = INF
		if _pedestrian_network_loaded and _pedestrian_astar != null:
			var longitude := float(indexed_entry.get("longitude", 0.0))
			var latitude := float(indexed_entry.get("latitude", 0.0))
			var world_position := _geo_to_world(longitude, latitude)
			var world_x := world_position.x
			var world_z := world_position.y
			var nearest_id := _pedestrian_astar.get_closest_point(Vector2(world_x, world_z))
			if nearest_id >= 0:
				indexed_entry["network_node_id"] = nearest_id
				indexed_entry["network_snap_distance"] = _pedestrian_astar.get_point_position(nearest_id).distance_to(Vector2(world_x, world_z))
		_location_catalog.append(indexed_entry)
	print("AMBIENT POPULATION | %d lieux réels indexés sur le réseau piéton" % _location_catalog.size())

func _refresh_actor_destination(actor: Dictionary) -> void:
	var destination_type := str(actor.get("destination", "home"))
	var previous_navigation: Array = actor.get("navigation_path", [])
	var was_navigating := previous_navigation.size() > 1 or bool(actor.get("navigation_arrived", false))
	var categories: Array[String] = []
	match destination_type:
		"work":
			var job := str(actor.get("job", ""))
			match job:
				"médecin", "infirmier", "sage-femme", "pharmacien", "ambulancier", "psychologue", "travailleur social":
					categories = ["healthcare"]
				"enseignant", "éducateur", "professeur université":
					categories = ["school"]
				"policier", "gendarme", "pompier", "agent municipal", "magistrat", "fonctionnaire":
					categories = ["public_service"]
				"chauffeur taxi", "chauffeur bus", "livreur":
					categories = ["transport"]
				"restaurateur", "cuisinier", "serveur", "boulanger":
					categories = ["food"]
				"commerçant", "vendeur marché", "coiffeur", "couturier":
					categories = ["commerce"]
				_:
					categories = ["work", "commerce"]
		"school":
			categories = ["school"]
		"restaurant":
			categories = ["food"]
		"nightlife":
			categories = ["nightlife"]
		"leisure":
			categories = ["leisure", "food", "commerce"]
		_:
			actor["destination_location"] = {}
			actor["destination_world_position"] = Vector3.ZERO
			actor["destination_network_node_id"] = -1
			_clear_actor_navigation_path(actor)
			actor["navigation_arrived"] = was_navigating
			return
	var pedestrian := actor.get("node") as Node3D
	if not _pedestrian_network_loaded or _pedestrian_astar == null or not is_instance_valid(pedestrian):
		actor["destination_location"] = {}
		actor["destination_world_position"] = Vector3.ZERO
		actor["destination_network_node_id"] = -1
		_clear_actor_navigation_path(actor)
		actor["navigation_arrived"] = was_navigating
		return
	var start_position := pedestrian.global_position
	var start_id := _pedestrian_astar.get_closest_point(Vector2(start_position.x, start_position.z))
	if start_id < 0 or _pedestrian_astar.get_point_position(start_id).distance_to(Vector2(start_position.x, start_position.z)) > 35.0:
		actor["destination_location"] = {}
		actor["destination_world_position"] = Vector3.ZERO
		actor["destination_network_node_id"] = -1
		_clear_actor_navigation_path(actor)
		actor["navigation_arrived"] = was_navigating
		return
	var start_component := _pedestrian_component_by_node[start_id]
	var ranked_candidates: Array[Dictionary] = []
	for location in _location_catalog:
		if not categories.has(str(location.get("category", ""))):
			continue
		var target_id := int(location.get("network_node_id", -1))
		if target_id < 0 or target_id >= _pedestrian_component_by_node.size():
			continue
		if float(location.get("network_snap_distance", INF)) > 35.0:
			continue
		if _pedestrian_component_by_node[target_id] != start_component:
			continue
		var graph_path := _pedestrian_astar.get_point_path(start_id, target_id)
		if graph_path.size() < 2:
			continue
		var route_distance := 0.0
		for path_index in range(1, graph_path.size()):
			route_distance += graph_path[path_index - 1].distance_to(graph_path[path_index])
		if route_distance <= 5000.0:
			ranked_candidates.append({"location": location, "route_distance": route_distance})
	if ranked_candidates.is_empty():
		actor["destination_location"] = {}
		actor["destination_world_position"] = Vector3.ZERO
		actor["destination_network_node_id"] = -1
		_clear_actor_navigation_path(actor)
		actor["navigation_arrived"] = was_navigating
		return
	ranked_candidates.sort_custom(func(left: Dictionary, right: Dictionary) -> bool: return float(left["route_distance"]) < float(right["route_distance"]))
	var resident_id := str(actor.get("resident_id", ""))
	var stable_key := resident_id + "|" + destination_type
	var choice_count := mini(3, ranked_candidates.size())
	var selected_index := posmod(hash(stable_key), choice_count)
	var selected: Dictionary = ranked_candidates[selected_index]["location"]
	var target_node_id := int(selected.get("network_node_id", -1))
	var target_point := _pedestrian_astar.get_point_position(target_node_id)
	var world_position := Vector3(target_point.x, _ground_height(target_point.x, target_point.y) + 0.02, target_point.y)
	actor["destination_location"] = selected
	actor["destination_world_position"] = world_position
	actor["destination_network_node_id"] = target_node_id
	actor["navigation_arrived"] = was_navigating
	pedestrian.set_meta("destination_location_id", str(selected.get("id", "")))
	pedestrian.set_meta("destination_location_name", str(selected.get("name", "")))
	pedestrian.set_meta("destination_world_position", world_position)
	_build_actor_navigation_path(actor)

func _load_pedestrian_network() -> void:
	const NETWORK_PATH := "res://data/simulation/pedestrian_network.json"
	if not FileAccess.file_exists(NETWORK_PATH):
		push_warning("Réseau piéton absent : déplacement vers les POI désactivé.")
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(NETWORK_PATH))
	if not parsed is Dictionary:
		push_warning("Réseau piéton illisible : format JSON invalide.")
		return
	var nodes: Variant = parsed.get("nodes", [])
	var adjacency: Variant = parsed.get("adjacency", [])
	if not nodes is Array or not adjacency is Array or nodes.is_empty() or nodes.size() != adjacency.size():
		push_warning("Réseau piéton invalide : nœuds et connexions incohérents.")
		return
	_pedestrian_astar = AStar2D.new()
	for node_id in range(nodes.size()):
		var coordinate: Variant = nodes[node_id]
		if not coordinate is Array or coordinate.size() < 2:
			_pedestrian_astar = null
			push_warning("Réseau piéton invalide : coordonnées incorrectes.")
			return
		var longitude := float(coordinate[0])
		var latitude := float(coordinate[1])
		if not _coordinate_inside_playable(longitude, latitude):
			_pedestrian_astar = null
			push_warning("Réseau piéton invalide : un nœud sort de l'emprise jouable.")
			return
		var world_position := _geo_to_world(longitude, latitude)
		_pedestrian_astar.add_point(node_id, world_position)
	for node_id in range(adjacency.size()):
		var neighbours: Variant = adjacency[node_id]
		if not neighbours is Array:
			_pedestrian_astar = null
			push_warning("Réseau piéton invalide : connexions incorrectes.")
			return
		for neighbour_value in neighbours:
			var neighbour_id := int(neighbour_value)
			if neighbour_id <= node_id or neighbour_id >= nodes.size():
				continue
			_pedestrian_astar.connect_points(node_id, neighbour_id, true)
	_pedestrian_component_by_node.resize(nodes.size())
	for node_id in range(nodes.size()):
		_pedestrian_component_by_node[node_id] = -1
	var component_count := 0
	for start_id in range(nodes.size()):
		if _pedestrian_component_by_node[start_id] >= 0:
			continue
		var stack: Array[int] = [start_id]
		_pedestrian_component_by_node[start_id] = component_count
		while not stack.is_empty():
			var current_id: int = stack.pop_back()
			for neighbour_value in adjacency[current_id]:
				var neighbour_id := int(neighbour_value)
				if _pedestrian_component_by_node[neighbour_id] >= 0:
					continue
				_pedestrian_component_by_node[neighbour_id] = component_count
				stack.append(neighbour_id)
		component_count += 1
	_pedestrian_network_loaded = true
	print("PEDESTRIAN NETWORK | %d nœuds | %d composantes" % [nodes.size(), component_count])

func _clear_actor_navigation_path(actor: Dictionary) -> void:
	actor["navigation_path"] = []
	actor["navigation_index"] = 1
	actor["navigation_arrived"] = false

func _build_actor_navigation_path(actor: Dictionary) -> void:
	var hold_position := bool(actor.get("navigation_arrived", false))
	_clear_actor_navigation_path(actor)
	actor["navigation_arrived"] = hold_position
	if not _pedestrian_network_loaded or _pedestrian_astar == null:
		return
	var pedestrian := actor.get("node") as Node3D
	var destination: Vector3 = actor.get("destination_world_position", Vector3.ZERO)
	if not is_instance_valid(pedestrian) or destination == Vector3.ZERO:
		return
	var start_position := pedestrian.global_position
	var start_id := _pedestrian_astar.get_closest_point(Vector2(start_position.x, start_position.z))
	var target_id := int(actor.get("destination_network_node_id", -1))
	if target_id < 0:
		target_id = _pedestrian_astar.get_closest_point(Vector2(destination.x, destination.z))
	if start_id < 0 or target_id < 0 or target_id >= _pedestrian_component_by_node.size():
		return
	if _pedestrian_component_by_node[start_id] != _pedestrian_component_by_node[target_id]:
		return
	var start_snap := _pedestrian_astar.get_point_position(start_id)
	var target_snap := _pedestrian_astar.get_point_position(target_id)
	if start_snap.distance_to(Vector2(start_position.x, start_position.z)) > 35.0:
		return
	if target_snap.distance_to(Vector2(destination.x, destination.z)) > 35.0:
		return
	var graph_path: PackedVector2Array = _pedestrian_astar.get_point_path(start_id, target_id)
	if graph_path.size() < 2:
		return
	var navigation_path: Array[Vector3] = []
	navigation_path.append(start_position)
	for point in graph_path:
		var waypoint := Vector3(point.x, _ground_height(point.x, point.y) + 0.02, point.y)
		if navigation_path.back().distance_to(waypoint) > 0.5:
			navigation_path.append(waypoint)
	if navigation_path.size() < 2:
		return
	actor["navigation_path"] = navigation_path
	actor["navigation_index"] = 1
	actor["navigation_arrived"] = false
	print("PEDESTRIAN ROUTE | %s : %d points" % [str(actor.get("resident_id", "?")), navigation_path.size()])

func _set_pedestrian_motion(pedestrian: Node3D, moving: bool, speed_ratio: float = 1.0) -> void:
	if not is_instance_valid(pedestrian) or not bool(pedestrian.get_meta("npc_glb_model", false)):
		return
	var model_library := get_node_or_null("/root/NPCModelLibrary")
	if model_library != null and model_library.has_method("play_motion"):
		model_library.call("play_motion", pedestrian, "walk" if moving else "idle", speed_ratio)


func _advance_pedestrian_navigation(actor: Dictionary, delta: float) -> void:
	var pedestrian := actor.get("node") as Node3D
	if not is_instance_valid(pedestrian):
		return
	var path: Array = actor.get("navigation_path", [])
	var path_index := int(actor.get("navigation_index", 1))
	if path_index >= path.size():
		actor["navigation_arrived"] = true
		actor["speed"] = 0.0
		_set_pedestrian_motion(pedestrian, false)
		return
	var target: Vector3 = path[path_index]
	var current := pedestrian.global_position
	var offset := Vector3(target.x - current.x, 0.0, target.z - current.z)
	var remaining := offset.length()
	var profile: Dictionary = actor.get("motion_profile", {})
	var cruise_speed := float(actor.get("cruise_speed", 0.8)) * float(profile.get("walk_speed", 1.0))
	var desired_speed := cruise_speed
	var clock := get_node_or_null("/root/WorldClock")
	if clock != null:
		var game_hour := int(clock.hour)
		if game_hour < 6 or game_hour >= 21:
			desired_speed *= 0.35
		elif game_hour < 7 or game_hour >= 19:
			desired_speed *= 0.70
	if _is_vehicle_near(current, 5.0):
		desired_speed = 0.0
	# Freinage anticipé : le PNJ ralentit avant un waypoint au lieu de s'y
	# téléporter ou de s'arrêter brutalement. La distance de freinage dépend
	# de sa vitesse courante et de son équilibre individuel.
	var braking := 2.8 * float(profile.get("balance", 1.0))
	var braking_speed := sqrt(maxf(0.0, 2.0 * braking * maxf(remaining - 0.08, 0.0)))
	desired_speed = minf(desired_speed, braking_speed)
	var previous_speed := float(actor.get("speed", 0.0))
	var acceleration := 1.65 if desired_speed > previous_speed else braking
	var current_speed := move_toward(previous_speed, desired_speed, acceleration * delta)
	actor["speed"] = current_speed
	if remaining <= 0.10 and current_speed <= 0.18:
		pedestrian.global_position = target
		actor["speed"] = 0.0
		path_index += 1
		actor["navigation_index"] = path_index
		if path_index >= path.size():
			actor["navigation_arrived"] = true
			_set_pedestrian_motion(pedestrian, false)
		return
	if current_speed <= 0.025:
		_set_pedestrian_motion(pedestrian, false)
		return
	var direction := offset / maxf(remaining, 0.001)
	var step := minf(current_speed * delta, remaining)
	var next_position := current + direction * step
	next_position.y = _ground_height(next_position.x, next_position.z) + 0.02
	pedestrian.global_position = next_position
	var target_yaw := atan2(direction.x, direction.z)
	var turn_rate := 6.0 * float(profile.get("turn_speed", 1.0))
	pedestrian.rotation.y = lerp_angle(pedestrian.rotation.y, target_yaw, clampf(turn_rate * delta, 0.0, 1.0))
	_set_pedestrian_motion(pedestrian, true, current_speed / maxf(cruise_speed, 0.1))

func _load_osm_routes(highway_types: Array, minimum_length: float, maximum_distance: float) -> Array[Dictionary]:
	var path := "res://data/osm/extended/roads.geojson"
	if not FileAccess.file_exists(path):
		path = "res://data/osm/roads.geojson"
	if not FileAccess.file_exists(path):
		return []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary or not parsed.has("features"):
		push_warning("GeoJSON des routes illisible.")
		return []
	var candidates: Array[Dictionary] = []
	var player := get_parent().get_node_or_null("Player") as Node3D
	var origin := MAP_WORLD_ANCHOR
	if player != null:
		origin = Vector2(player.global_position.x, player.global_position.z)
	for feature in parsed["features"]:
		var properties: Dictionary = feature.get("properties", {})
		if not highway_types.has(str(properties.get("highway", ""))):
			continue
		var geometry: Dictionary = feature.get("geometry", {})
		var lines: Array = []
		if geometry.get("type", "") == "LineString":
			lines.append(geometry.get("coordinates", []))
		elif geometry.get("type", "") == "MultiLineString":
			lines = geometry.get("coordinates", [])
		for coordinates in lines:
			var points: Array[Vector3] = []
			var nearest := INF
			for coordinate in coordinates:
				if coordinate.size() < 2:
					continue
				var longitude := float(coordinate[0])
				var latitude := float(coordinate[1])
				if not _coordinate_inside_playable(longitude, latitude):
					continue
				var world_position := _geo_to_world(longitude, latitude)
				var x := world_position.x
				var z := world_position.y
				points.append(Vector3(x, 0.0, z))
				nearest = minf(nearest, Vector2(x - origin.x, z - origin.y).length())
			if points.size() < 2 or nearest > maximum_distance or _route_length(points) < minimum_length:
				continue
			var sampled: Array[Vector3] = []
			var stride := maxi(1, int(ceil(float(points.size()) / 24.0)))
			for point_index in range(0, points.size(), stride):
				sampled.append(points[point_index])
			if sampled.back() != points.back():
				sampled.append(points.back())
			candidates.append({"points": sampled, "score": nearest})
	candidates.sort_custom(func(left: Dictionary, right: Dictionary) -> bool: return float(left["score"]) < float(right["score"]))
	var selected: Array[Dictionary] = []
	for candidate in candidates:
		var center: Vector3 = candidate["points"][candidate["points"].size() / 2]
		var duplicate := false
		for chosen in selected:
			var chosen_center: Vector3 = chosen["points"][chosen["points"].size() / 2]
			if center.distance_to(chosen_center) < 18.0:
				duplicate = true
				break
		if not duplicate:
			selected.append(candidate)
		if selected.size() >= 8:
			break
	return selected

func _coordinate_inside_playable(longitude: float, latitude: float) -> bool:
	return longitude >= PLAYABLE_WEST and longitude <= PLAYABLE_EAST and latitude >= PLAYABLE_SOUTH and latitude <= PLAYABLE_NORTH


func _geo_to_world(longitude: float, latitude: float) -> Vector2:
	var x := MAP_WORLD_ANCHOR.x + (longitude - CENTER_LON) * METERS_PER_DEG * cos(deg_to_rad(CENTER_LAT))
	var z := MAP_WORLD_ANCHOR.y + (CENTER_LAT - latitude) * METERS_PER_DEG
	return Vector2(x, z)


func _route_length(route: Array) -> float:
	var total := 0.0
	for index in range(route.size() - 1):
		var first: Vector3 = route[index]
		var second: Vector3 = route[index + 1]
		total += first.distance_to(second)
	return total


func _build_pedestrian(actor_name: String, index: int) -> Node3D:
	var actor := Node3D.new()
	actor.name = actor_name
	var shirt := _clothing_materials[index % _clothing_materials.size()]
	var skin := _skin_materials[index % _skin_materials.size()]
	var pants := _clothing_materials[(index + 2) % _clothing_materials.size()]
	_add_capsule(actor, "Torso", 0.23, 0.68, Vector3(0.0, 1.18, 0.0), shirt)
	_add_sphere(actor, "Head", 0.17, Vector3(0.0, 1.72, 0.0), skin)
	_add_box(actor, "LeftLeg", Vector3(0.16, 0.55, 0.18), Vector3(-0.12, 0.43, 0.0), pants)
	_add_box(actor, "RightLeg", Vector3(0.16, 0.55, 0.18), Vector3(0.12, 0.43, 0.0), pants)
	_add_box(actor, "LeftArm", Vector3(0.13, 0.52, 0.14), Vector3(-0.30, 1.15, 0.0), skin)
	_add_box(actor, "RightArm", Vector3(0.13, 0.52, 0.14), Vector3(0.30, 1.15, 0.0), skin)
	return actor

func _add_box(parent: Node3D, node_name: String, size: Vector3, position: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = position
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _add_capsule(parent: Node3D, node_name: String, radius: float, height: float, position: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	instance.mesh = mesh
	instance.position = position
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _add_sphere(parent: Node3D, node_name: String, radius: float, position: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	instance.mesh = mesh
	instance.position = position
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _advance_actor(actor: Dictionary, delta: float, is_pedestrian: bool) -> void:
	if is_pedestrian:
		if bool(actor.get("navigation_arrived", false)):
			return
		var navigation_path: Array = actor.get("navigation_path", [])
		if navigation_path.size() > 1:
			_advance_pedestrian_navigation(actor, delta)
			return
	var route: Array = actor["route"]
	var route_length := _route_length(route)
	if route_length <= 0.1:
		return
	var node: Node3D = actor["node"]
	var current_sample := _sample_route(route, float(actor["distance"]))
	var current_position: Vector3 = current_sample["position"]
	var current_direction: Vector3 = current_sample["direction"]
	var cruise_speed := float(actor.get("cruise_speed", actor["speed"]))
	var desired_speed := cruise_speed
	if is_pedestrian:
		var actor_profile: Dictionary = actor.get("motion_profile", {})
		desired_speed *= float(actor_profile.get("walk_speed", 1.0))
	var clock := get_node_or_null("/root/WorldClock")
	if clock != null:
		var game_hour := int(clock.hour)
		if is_pedestrian:
			if game_hour < 6 or game_hour >= 21:
				desired_speed *= 0.35
			elif game_hour < 7 or game_hour >= 19:
				desired_speed *= 0.70
		else:
			if game_hour < 5 or game_hour >= 23:
				desired_speed *= 0.60
	if not is_pedestrian and is_instance_valid(_traffic_signs):
		if _traffic_signs.has_method("is_red_for_vehicle") and bool(_traffic_signs.call("is_red_for_vehicle", current_position, current_direction)):
			desired_speed = 0.0
		elif _traffic_signs.has_method("should_vehicle_yield"):
			var pedestrian_positions: Array = []
			for pedestrian_actor in _pedestrians:
				var pedestrian_node := pedestrian_actor.get("node") as Node3D
				if is_instance_valid(pedestrian_node):
					pedestrian_positions.append(pedestrian_node.global_position)
			if bool(_traffic_signs.call("should_vehicle_yield", current_position, current_direction, pedestrian_positions)):
				desired_speed = 0.0
	elif is_pedestrian and _is_vehicle_near(current_position, 5.0):
		desired_speed = 0.0
	var acceleration := 10.0 if desired_speed < float(actor["speed"]) else 2.0
	var previous_speed := float(actor["speed"])
	actor["speed"] = move_toward(previous_speed, desired_speed, acceleration * delta)
	if not is_pedestrian:
		_update_vehicle_lights(node, previous_speed, float(actor["speed"]), current_direction, route, float(actor["distance"]))
	var distance := fposmod(float(actor["distance"]) + float(actor["speed"]) * delta, route_length)
	actor["distance"] = distance
	var sample := _sample_route(route, distance)
	var position: Vector3 = sample["position"]
	var direction: Vector3 = sample["direction"]
	if not is_pedestrian and direction.length_squared() > 0.001:
		var lateral := Vector3(-direction.z, 0.0, direction.x)
		position += lateral * float(actor.get("lane_offset", 0.0))
	position.y = _ground_height(position.x, position.z) + (0.04 if not is_pedestrian else 0.02)
	node.global_position = position
	if direction.length_squared() > 0.001:
		node.rotation.y = atan2(direction.x, direction.z)
	if not is_pedestrian:
		for wheel in node.get_children():
			if wheel is MeshInstance3D and wheel.name == "Wheel":
				wheel.rotation.x += float(actor["speed"]) * delta / 0.38
	if is_pedestrian:
		_set_pedestrian_motion(node, float(actor["speed"]) > 0.08, float(actor["speed"]) / maxf(cruise_speed, 0.1))



func _is_vehicle_near(position: Vector3, radius: float) -> bool:
	for vehicle in _traffic:
		var vehicle_node := vehicle.get("node") as Node3D
		if is_instance_valid(vehicle_node) and vehicle_node.global_position.distance_to(position) < radius:
			return true
	return false

func _update_vehicle_lights(car: Node3D, previous_speed: float, current_speed: float, current_direction: Vector3, route: Array, distance: float) -> void:
	var braking := current_speed < previous_speed - 0.025 or current_speed < 0.8
	var brake_materials: Array[StandardMaterial3D] = []
	var indicator_materials: Array[Dictionary] = []
	for child in car.get_children():
		if child is MeshInstance3D:
			if str(child.name).begins_with("BrakeLight"):
				var brake_material := child.get_meta("lamp_material", null) as StandardMaterial3D
				if brake_material != null and not brake_materials.has(brake_material):
					brake_materials.append(brake_material)
			elif str(child.name).begins_with("FrontIndicator") or str(child.name).begins_with("RearIndicator"):
				var indicator_material := child.get_meta("indicator_material", null) as StandardMaterial3D
				if indicator_material != null:
					var indicator_entry := {"material": indicator_material, "side": float(child.get_meta("indicator_side", 0.0))}
					if not indicator_materials.has(indicator_entry):
						indicator_materials.append(indicator_entry)
	for material in brake_materials:
		material.emission_energy_multiplier = 2.0 if braking else 0.0
	var next_sample := _sample_route(route, fposmod(distance + 7.0, _route_length(route)))
	var next_direction: Vector3 = next_sample.direction
	var turn_cross := current_direction.x * next_direction.z - current_direction.z * next_direction.x
	var turn_dot := current_direction.dot(next_direction)
	var turning := absf(turn_cross) > 0.12 and turn_dot > 0.45
	var flash_on := turning and fposmod(float(Time.get_ticks_msec()) / 1000.0, 0.9) < 0.42
	var turn_side := -1.0 if turn_cross > 0.0 else 1.0
	for entry in indicator_materials:
		var material: StandardMaterial3D = entry.material
		var selected_side := is_equal_approx(float(entry.side), turn_side)
		material.emission_energy_multiplier = 1.7 if flash_on and selected_side else 0.0

func _sample_route(route: Array, distance: float) -> Dictionary:
	var remaining := distance
	for index in range(route.size() - 1):
		var start: Vector3 = route[index]
		var finish: Vector3 = route[index + 1]
		var segment_length := start.distance_to(finish)
		if remaining <= segment_length:
			var direction := (finish - start).normalized()
			return {"position": start.lerp(finish, remaining / maxf(segment_length, 0.001)), "direction": direction}
		remaining -= segment_length
	var last: Vector3 = route[route.size() - 1]
	return {"position": last, "direction": (last - route[route.size() - 2]).normalized()}

func _ground_height(x: float, z: float) -> float:
	if is_instance_valid(_world_map) and _world_map.has_method("terrain_height_at_world"):
		return float(_world_map.call("terrain_height_at_world", x, z))
	return 0.0
