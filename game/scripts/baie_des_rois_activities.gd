extends Node3D
## Connecte les lieux déjà présents dans le GLB V01 aux systèmes de gameplay.
## Aucun bâtiment, terrain, chemin ou point GPS n'est recréé ici.

const RESTAURANT_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_restaurant.gd")
const KIOSK_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_kiosk.gd")
const PLAYGROUND_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_playground.gd")
const BASKETBALL_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_basketball.gd")
const CONSTRUCTION_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_construction.gd")
const SKATEPARK_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_skatepark.gd")
const PERFORMANCE_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_performance.gd")
const PUMPTRACK_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_pumptrack.gd")
const FAIR_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_fair.gd")

const KIOSKS: Array[Dictionary] = [
	{"node": "NW_Bras_Ouest_Kiosque_1", "manager": "Mireille"},
	{"node": "NW_Bras_Ouest_Kiosque_2", "manager": "Patrice"},
	{"node": "NW_Bras_Ouest_Kiosque_3", "manager": "Nadine"},
	{"node": "NW_Bras_Ouest_Kiosque_4", "manager": "Armel"},
	{"node": "NW_Kiosque_Courbe_Ouest", "manager": "Josiane"},
]

const RESTAURANTS: Array[Dictionary] = [
	{"node": "NW_Resto_La_Braise", "name": "La Braise", "manager": "Clarisse", "gender": "femme"},
	{"node": "NW_Resto_Le_Waze_du_BAGE", "name": "Le Waze du BAGE", "manager": "Patrick", "gender": "homme"},
	{"node": "NW_Resto_Morelli_Paille", "name": "Morelli Paille", "manager": "Odile", "gender": "femme"},
	{"node": "NW_Resto_Pavillon_Est", "name": "Pavillon Est", "manager": "Armand", "gender": "homme"},
	{"node": "NW_Resto_Pergola_Blanc", "name": "Pergola Blanche", "manager": "Carine", "gender": "femme"},
	{"node": "03_Batiment_CLAUD", "name": "Restaurant Claude", "manager": "Claude", "gender": "homme", "interior": false, "floor": false},
]
const PLAYGROUNDS: Array[String] = ["NW_Aire_de_Jeux_Nord", "NW_Aire_de_Jeux_Sud"]

var _integrated_kiosks := 0
var _integrated_restaurants := 0
var _integrated_playgrounds := 0
var _integrated_basketball := false
var _integrated_construction := false
var _integrated_construction_sites := 0
var _integrated_skatepark := false
var _integrated_performance := false
var _integrated_pumptrack := false
var _integrated_fairground := false


func _ready() -> void:
	name = "BaieDesRoisActivities"
	var world_map := get_parent().get_node_or_null("WorldMap")
	if world_map == null or not world_map.has_method("is_terrain_ready"):
		push_warning("Activités Baie des Rois : WorldMap ou is_terrain_ready() indisponible.")
		return
	var ready := false
	for frame_index in range(1800):
		if bool(world_map.call("is_terrain_ready")):
			ready = true
			break
		await get_tree().process_frame
	if not ready or not is_inside_tree():
		push_warning("Activités Baie des Rois : terrain non prêt, intégration annulée.")
		return
	var map_root: Node3D = world_map.call("get_loaded_map") as Node3D if world_map.has_method("get_loaded_map") else null
	if map_root == null:
		push_warning("Activités Baie des Rois : instance GLB V01 introuvable.")
		return
	_integrate_kiosks(map_root)
	_integrate_restaurants(map_root)
	_integrate_playgrounds(map_root)
	_integrate_basketball(map_root)
	_integrate_skatepark(map_root)
	_integrate_performance(map_root)
	_integrate_pumptrack(map_root)
	_integrate_fairground(map_root)
	_integrate_construction(map_root)
	print("LIBREVILLE STORIES | activités Baie des Rois : %d kiosques, %d restaurants, %d aires de jeux, basket=%s, skate=%s, pumptrack=%s, foire=%s, scène=%s, chantier=%s" % [
		_integrated_kiosks, _integrated_restaurants, _integrated_playgrounds, str(_integrated_basketball), str(_integrated_skatepark), str(_integrated_pumptrack), str(_integrated_fairground), str(_integrated_performance), str(_integrated_construction)
	])


func _integrate_kiosks(map_root: Node3D) -> void:
	for index in range(KIOSKS.size()):
		var config: Dictionary = KIOSKS[index]
		var host := _find_node_recursive(map_root, str(config.node)) as Node3D
		if host == null:
			push_warning("Kiosque cartographié introuvable : %s" % config.node)
			continue
		if host.get_node_or_null("KioskGameplay") != null:
			continue
		var bounds: AABB
		if host is MeshInstance3D:
			bounds = (host as MeshInstance3D).get_aabb()
		else:
			bounds = _combined_aabb(host)
		if bounds.size == Vector3.ZERO:
			push_warning("Kiosque %s : limites géométriques indisponibles." % config.node)
			continue
		var kiosk := Node3D.new()
		kiosk.name = "KioskGameplay"
		kiosk.set_script(KIOSK_SCRIPT)
		kiosk.set("prefer_generated_model", false)
		kiosk.set("use_existing_geometry", true)
		kiosk.set("build_collision", false)
		kiosk.call("configure", index, str(config.manager), bounds)
		kiosk.set("manager_local_position", Vector3(bounds.get_center().x, bounds.position.y + 0.16, bounds.get_center().z))
		kiosk.set("interaction_local_position", Vector3(bounds.get_center().x, bounds.position.y + 1.0, bounds.get_center().z - 0.8))
		host.add_child(kiosk)
		_integrated_kiosks += 1


func _integrate_restaurants(map_root: Node3D) -> void:
	for index in range(RESTAURANTS.size()):
		var config: Dictionary = RESTAURANTS[index]
		var host := _find_node_recursive(map_root, str(config.node)) as Node3D
		if host == null:
			push_warning("Restaurant cartographié introuvable : %s" % config.node)
			continue
		if host.get_node_or_null("RestaurantGameplay") != null:
			continue
		var bounds: AABB
		if host is MeshInstance3D:
			bounds = (host as MeshInstance3D).get_aabb()
		else:
			bounds = _combined_aabb(host)
		if bounds.size == Vector3.ZERO:
			push_warning("Restaurant %s : limites géométriques indisponibles." % config.node)
			continue
		var center: Vector3 = bounds.get_center()
		var venue := Node3D.new()
		venue.name = "RestaurantGameplay"
		venue.set_script(RESTAURANT_SCRIPT)
		venue.set("restaurant_name", str(config.name))
		venue.set("manager_name", str(config.manager))
		venue.set("manager_gender", str(config.gender))
		venue.set("attach_to_existing_building", true)
		venue.set("load_generated_interior", bool(config.get("interior", true)))
		venue.set("build_existing_floor", bool(config.get("floor", true)))
		venue.set("manager_local_position", Vector3(center.x, bounds.position.y + 0.12, bounds.position.z + 2.0))
		venue.set("interaction_local_position", Vector3(center.x, bounds.position.y + 1.0, bounds.position.z - 0.75))
		host.add_child(venue)
		_integrated_restaurants += 1


func _integrate_playgrounds(map_root: Node3D) -> void:
	for index in range(PLAYGROUNDS.size()):
		var node_name := PLAYGROUNDS[index]
		var host := _find_node_recursive(map_root, node_name) as Node3D
		if host == null:
			push_warning("Aire de jeux cartographiée introuvable : %s" % node_name)
			continue
		if host.get_node_or_null("PlaygroundGameplay") != null:
			continue
		var bounds := (host as MeshInstance3D).get_aabb() if host is MeshInstance3D else _combined_aabb(host)
		if bounds.size == Vector3.ZERO:
			push_warning("Aire de jeux %s : limites géométriques introuvables." % node_name)
			continue
		var activity := Node3D.new()
		activity.name = "PlaygroundGameplay"
		activity.set_script(PLAYGROUND_SCRIPT)
		var label: String = ["Nord", "Sud", "Foire"][index]
		activity.call("configure", "Aire de jeux " + label, bounds, 100 + index)
		host.add_child(activity)
		_integrated_playgrounds += 1


func _integrate_basketball(map_root: Node3D) -> void:
	var court := _find_node_recursive(map_root, "Basket") as Node3D
	if court == null:
		push_warning("Terrain de basket cartographié introuvable.")
		return
	if court.get_node_or_null("BasketballGameplay") != null:
		return
	var bounds: AABB = _combined_aabb(court)
	if bounds.size == Vector3.ZERO:
		push_warning("Terrain de basket : limites géométriques introuvables.")
		return
	var activity := Node3D.new()
	activity.name = "BasketballGameplay"
	activity.set_script(BASKETBALL_SCRIPT)
	activity.call("configure", bounds)
	court.add_child(activity)
	_integrated_basketball = true



func _integrate_skatepark(map_root: Node3D) -> void:
	var host := _find_node_recursive(map_root, "Skatepark") as Node3D
	if host == null:
		push_warning("Skatepark cartographié introuvable.")
		return
	if host.get_node_or_null("SkateparkGameplay") != null:
		return
	var bounds: AABB = _combined_aabb(host)
	if bounds.size == Vector3.ZERO:
		push_warning("Skatepark : limites géométriques introuvables.")
		return
	var activity := Node3D.new()
	activity.name = "SkateparkGameplay"
	activity.set_script(SKATEPARK_SCRIPT)
	activity.call("configure", bounds)
	host.add_child(activity)
	_integrated_skatepark = true


func _integrate_performance(map_root: Node3D) -> void:
	var host := _find_node_recursive(map_root, "Amphi") as Node3D
	if host == null:
		push_warning("Scène/amphithéâtre cartographié introuvable.")
		return
	if host.get_node_or_null("PerformanceGameplay") != null:
		return
	var bounds: AABB = _combined_aabb(host)
	if bounds.size == Vector3.ZERO:
		push_warning("Amphithéâtre : limites géométriques introuvables.")
		return
	var activity := Node3D.new()
	activity.name = "PerformanceGameplay"
	activity.set_script(PERFORMANCE_SCRIPT)
	activity.call("configure", bounds)
	host.add_child(activity)
	_integrated_performance = true


func _integrate_pumptrack(map_root: Node3D) -> void:
	var host := _find_node_recursive(map_root, "Pumptrack") as Node3D
	if host == null:
		push_warning("Pumptrack cartographié introuvable.")
		return
	if host.get_node_or_null("PumptrackGameplay") != null:
		return
	var bounds := _combined_aabb(host)
	if bounds.size == Vector3.ZERO:
		push_warning("Pumptrack : limites géométriques introuvables.")
		return
	var activity := Node3D.new()
	activity.name = "PumptrackGameplay"
	activity.set_script(PUMPTRACK_SCRIPT)
	activity.call("configure", bounds)
	host.add_child(activity)
	_integrated_pumptrack = true


func _integrate_fairground(map_root: Node3D) -> void:
	var host := _find_node_recursive(map_root, "Evenement_Foire") as Node3D
	if host == null:
		push_warning("Espace événementiel cartographié introuvable.")
		return
	if host.get_node_or_null("FairgroundGameplay") != null:
		return
	var bounds := _combined_aabb(host)
	if bounds.size == Vector3.ZERO:
		push_warning("Espace événementiel : limites géométriques introuvables.")
		return
	var activity := Node3D.new()
	activity.name = "FairgroundGameplay"
	activity.set_script(FAIR_SCRIPT)
	activity.call("configure", bounds)
	host.add_child(activity)
	_integrated_fairground = true

func _integrate_construction(map_root: Node3D) -> void:
	_attach_construction_site(map_root, "Complexe_Baie_des_Rois_Nord", "Complexe Baie des Rois Nord")
	_attach_construction_site(map_root, "NW_Siege_COMILOG_Chantier", "Chantier COMILOG")
	_integrated_construction = _integrated_construction_sites > 0


func _attach_construction_site(map_root: Node3D, node_name: String, display_name: String) -> void:
	var site := _find_node_recursive(map_root, node_name) as Node3D
	if site == null:
		push_warning("Emprise de chantier cartographiée introuvable : %s" % node_name)
		return
	var activity_name := "ConstructionGameplay_" + display_name.to_snake_case()
	if site.get_node_or_null(activity_name) != null:
		return
	var bounds: AABB
	if site is MeshInstance3D:
		bounds = (site as MeshInstance3D).get_aabb()
	else:
		bounds = _combined_aabb(site)
	if bounds.size == Vector3.ZERO:
		push_warning("Chantier %s : limites géométriques indisponibles." % display_name)
		return
	var activity := Node3D.new()
	activity.name = activity_name
	activity.set_script(CONSTRUCTION_SCRIPT)
	activity.call("configure", bounds, display_name)
	site.add_child(activity)
	_integrated_construction_sites += 1

func _find_node_recursive(root: Node, target_name: String) -> Node:
	if root.name == target_name:
		return root
	for child in root.get_children():
		var found := _find_node_recursive(child, target_name)
		if found != null:
			return found
	return null


func _combined_aabb(root: Node3D) -> AABB:
	var combined := AABB()
	var has_bounds := false
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		for child in current.get_children():
			stack.append(child)
		if not current is MeshInstance3D:
			continue
		var mesh_instance := current as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var relative_transform := root.global_transform.affine_inverse() * mesh_instance.global_transform
		var mesh_bounds: AABB = mesh_instance.get_aabb() * relative_transform
		if not has_bounds:
			combined = mesh_bounds
			has_bounds = true
		else:
			combined = combined.merge(mesh_bounds)
	return combined
