extends Node3D
## Charge la carte V01 de la Baie des Rois et prépare un point de départ sûr.
## Le centre du GLB est aligné sur l'ancien repère de départ du monde.

const GRASS_GENERATOR_SCRIPT: Script = preload("res://game/scripts/grass_generator.gd")
const TROPICAL_VEGETATION_SCRIPT: Script = preload("res://game/scripts/tropical_vegetation.gd")
const SAND_INTERACTION_SCRIPT: Script = preload("res://game/scripts/sand_interaction_system.gd")
const BAIE_GEOMETRY_FIXES: Script = preload("res://game/scripts/baie_des_rois_geometry_fixes.gd")
const GROUND_ROAD_COLLISION_BUILDER: Script = preload("res://game/scripts/ground_road_collision_builder.gd")
const MATERIAL_ENHANCER: Script = preload("res://game/scripts/baie_des_rois_material_enhancer.gd")
const GRASS_ALBEDO: Texture2D = preload("res://assets/textures/pbr/leafy_grass/leafy_grass_diff.jpg")
const GRASS_NORMAL: Texture2D = preload("res://assets/textures/pbr/leafy_grass/leafy_grass_nor_gl.jpg")
const GRASS_ROUGHNESS: Texture2D = preload("res://assets/textures/pbr/leafy_grass/leafy_grass_rough.jpg")
const BAIE_DES_ROIS_SCENE: PackedScene = preload("res://baie des rois/Baie_des_Rois_reproduction_photos_corrigee.glb")
const MAP_WORLD_ANCHOR := Vector3(-1790.0, 0.0, -570.0)
const NON_SOLID_NAME_HINTS: Array[String] = [
	"tree", "palm", "coconut", "leaf", "leaves", "foliage",
	"grass", "canopy", "branch", "flower", "water", "ocean",
	"garde_corps_placement_approximatif", "barriere_cote_route_approx"
]

var _map_instance: Node3D
var _map_loaded: bool = false
var _collision_mesh_count: int = 0
var _grass_ground_material: StandardMaterial3D

## Compatibilité avec les anciens scripts qui attendent encore _dem_loaded.
var _dem_loaded: bool:
	get:
		return _map_loaded


func _ready() -> void:
	var vehicle := get_parent().get_node_or_null("Vehicle") if get_parent() != null else null
	if vehicle != null:
		vehicle.add_to_group("player_vehicle")
	_load_baie_des_rois_v01()


func _load_baie_des_rois_v01() -> void:
	if BAIE_DES_ROIS_SCENE == null:
		push_error("Baie des Rois V01 : scène GLB introuvable ou non importée.")
		return

	_map_instance = BAIE_DES_ROIS_SCENE.instantiate() as Node3D
	if _map_instance == null:
		push_error("Baie des Rois V01 : la racine du GLB doit être un Node3D.")
		return

	_map_instance.name = "BaieDesRois_V01"
	add_child(_map_instance)
	_align_map_to_world_anchor(_map_instance)
	_open_commercial_facades(_map_instance)
	_attach_restaurant_access(_map_instance)
	BAIE_GEOMETRY_FIXES.apply(_map_instance)
	var material_report: Dictionary = MATERIAL_ENHANCER.apply(_map_instance)
	print("Baie des Rois | amélioration PBR : ", material_report)
	_map_instance.visible = true
	_build_interactive_grass(_map_instance)
	_build_tropical_vegetation(_map_instance)
	_build_interactive_sand(_map_instance)

	# Les collisions sont créées sur les maillages statiques, hors végétation.
	_build_static_collisions(_map_instance)

	# Laisse le moteur physique enregistrer les StaticBody3D avant d'autoriser
	# le joueur et les systèmes de trafic à considérer la carte comme prête.
	await get_tree().physics_frame
	if not is_inside_tree():
		return

	_map_loaded = true
	print(
		"LIBREVILLE STORIES | Baie des Rois V01 prête. ",
		"Maillages de collision : ", _collision_mesh_count,
		" | repère monde : ", MAP_WORLD_ANCHOR
	)


func _build_interactive_grass(root: Node3D) -> void:
	var generator := GRASS_GENERATOR_SCRIPT.new() as Node3D
	if generator == null:
		push_error("Végétation : impossible de créer GrassGenerator.")
		return
	generator.name = "InteractiveGrass"
	generator.add_to_group("interactive_grass")
	add_child(generator)
	var stack: Array[Node] = [root]
	var detected_surfaces := 0
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		for child in current.get_children():
			stack.append(child)
		if not current is MeshInstance3D:
			continue
		var mesh_instance := current as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		for surface_index in range(mesh_instance.mesh.get_surface_count()):
			var material := mesh_instance.get_active_material(surface_index)
			if not _is_grass_surface(mesh_instance, material):
				continue
			# La couche PBR couvre toute la surface au sol : les touffes 3D
			# ajoutent ensuite le volume sans laisser apparaître un sol nu.
			mesh_instance.set_surface_override_material(surface_index, _get_grass_ground_material())
			generator.call("add_mesh_surface", mesh_instance, surface_index)
			detected_surfaces += 1
	if detected_surfaces == 0:
		generator.queue_free()
		push_warning("Végétation : aucune surface de gazon/herbe détectée dans la carte GLB.")
		return
	generator.call("build")
	print("LIBREVILLE STORIES | surfaces de gazon détectées : ", detected_surfaces)


func _get_grass_ground_material() -> StandardMaterial3D:
	if _grass_ground_material != null:
		return _grass_ground_material
	var ground := StandardMaterial3D.new()
	ground.resource_name = "Libreville_Leafy_Grass_Ground"
	ground.albedo_texture = GRASS_ALBEDO
	ground.albedo_color = Color(0.66, 0.88, 0.56, 1.0)
	ground.normal_enabled = true
	ground.normal_texture = GRASS_NORMAL
	ground.normal_scale = 0.42
	ground.roughness_texture = GRASS_ROUGHNESS
	ground.roughness = 1.0
	# Répétition maîtrisée pour éviter une texture géante étirée sur la parcelle.
	ground.uv1_scale = Vector3(6.0, 6.0, 1.0)
	ground.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_grass_ground_material = ground
	return _grass_ground_material


func _is_grass_surface(mesh_instance: MeshInstance3D, material: Material) -> bool:
	# Un parking ne doit jamais être requalifié en pelouse, même si ses matériaux
	# sont verts ou si le nom contient "park" (parking contient aussi ce terme).
	var mesh_name := mesh_instance.name.to_lower()
	if mesh_name.contains("parking") or mesh_name.contains("stationnement"):
		return false
	# La distribution 3D suit uniquement les matériaux verts des vraies parcelles.
	if material == null:
		return false
	var material_clues := material.resource_name.to_lower()
	if material is StandardMaterial3D:
		var standard := material as StandardMaterial3D
		if standard.albedo_texture != null:
			material_clues += " " + standard.albedo_texture.resource_path.to_lower()
		for token in ["grass", "gazon", "lawn", "meadow", "turf", "herbe", "park_grass"]:
			if material_clues.contains(token):
				return true
		# Certains matériaux de pelouse du GLB ont un nom générique :
		# on ne les accepte que si leur teinte est clairement verte.
		var tint := standard.albedo_color
		var visibly_green := tint.g > tint.r * 1.12 and tint.g > tint.b * 1.08 and tint.g >= 0.18
		if visibly_green:
			for token in ["grass", "gazon", "lawn", "meadow", "turf", "herbe", "park_grass"]:
				if mesh_name.contains(token):
					return true
	return false


func _open_commercial_facades(root: Node3D) -> void:
	var kiosk_names := [
		"Kiosque_1_Amphi", "Kiosque_2", "Kiosque_3", "Kiosque_4_Mer",
		"NW_Bras_Ouest_Kiosque_1", "NW_Bras_Ouest_Kiosque_2",
		"NW_Bras_Ouest_Kiosque_3", "NW_Bras_Ouest_Kiosque_4",
		"NW_Kiosque_Courbe_Ouest"
	]
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		var node_name := current.name.to_lower()
		var is_known_kiosk := kiosk_names.has(current.name)
		var is_commercial := is_known_kiosk
		for hint in ["kiosque", "kiosk", "boutique", "shop", "store", "commerce", "restaurant", "resto", "brasserie", "cafe", "café"]:
			if node_name.contains(hint):
				is_commercial = true
				break
		if is_commercial:
			_hide_named_door_panels(current)
			if is_known_kiosk or node_name.contains("kiosque") or node_name.contains("kiosk"):
				_hide_old_kiosk_counters(current)
			print("Baie des Rois | façade commerciale préparée : ", current.name)
		for child in current.get_children():
			stack.append(child)


func _hide_old_kiosk_counters(host: Node) -> void:
	var stack: Array[Node] = []
	for child in host.get_children():
		stack.append(child)
	var counter_hints := ["comptoir", "counter", "barre_service", "service_bar"]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		for child in current.get_children():
			stack.append(child)
		var node_name := current.name.to_lower()
		var is_old_counter := false
		for hint in counter_hints:
			if node_name.contains(hint):
				is_old_counter = true
				break
		if not is_old_counter:
			continue
		if current is VisualInstance3D:
			(current as VisualInstance3D).visible = false
		elif current is Node3D:
			(current as Node3D).visible = false
		if current is CollisionObject3D:
			(current as CollisionObject3D).collision_layer = 0
			(current as CollisionObject3D).collision_mask = 0
		for descendant in current.get_children():
			if descendant is CollisionShape3D:
				(descendant as CollisionShape3D).disabled = true


func _hide_named_door_panels(host: Node) -> void:
	var stack: Array[Node] = []
	for child in host.get_children():
		stack.append(child)
	var door_hints := ["door", "porte", "volet", "shutter", "rideau", "fermeture", "gate_panel"]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		for child in current.get_children():
			stack.append(child)
		var node_name := current.name.to_lower()
		var is_door_panel := false
		for hint in door_hints:
			if node_name.contains(hint):
				is_door_panel = true
				break
		if not is_door_panel:
			continue
		if current is VisualInstance3D:
			(current as VisualInstance3D).visible = false
		elif current is Node3D:
			(current as Node3D).visible = false
		if current is CollisionObject3D:
			(current as CollisionObject3D).collision_layer = 0
			(current as CollisionObject3D).collision_mask = 0
		for descendant in current.get_children():
			if descendant is CollisionShape3D:
				(descendant as CollisionShape3D).disabled = true


func _attach_restaurant_access(root: Node3D) -> void:
	var restaurant_script: Script = load("res://game/scripts/baie_des_rois_restaurant.gd")
	if restaurant_script == null:
		push_warning("Restaurants Baie des Rois : script d'accès indisponible.")
		return
	var stack: Array[Node] = [root]
	var attached := 0
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		var node_name := current.name.to_lower()
		var is_restaurant := false
		for hint in ["restaurant", "resto", "brasserie", "cafe", "café"]:
			if node_name.contains(hint):
				is_restaurant = true
				break
		if is_restaurant and current is Node3D and current.get_node_or_null("RestaurantGameplay") == null:
			_hide_named_door_panels(current)
			var gameplay := Node3D.new()
			gameplay.name = "RestaurantGameplay"
			gameplay.set_script(restaurant_script)
			gameplay.set("restaurant_name", str(current.name).replace("_", " "))
			gameplay.set("attach_to_existing_building", true)
			gameplay.set("load_generated_interior", true)
			gameplay.set("build_existing_floor", true)
			current.add_child(gameplay)
			attached += 1
			continue
		for child in current.get_children():
			stack.append(child)
	if attached == 0:
		print("Baie des Rois | aucun bâtiment nommé restaurant/resto/brasserie/café détecté dans V01.")
	else:
		print("Baie des Rois | accès préparés pour ", attached, " restaurant(s).")


func _find_node_recursive(root: Node, target_name: String) -> Node:
	if root.name == target_name:
		return root
	for child in root.get_children():
		var found := _find_node_recursive(child, target_name)
		if found != null:
			return found
	return null


func _build_tropical_vegetation(root: Node3D) -> void:
	var builder := TROPICAL_VEGETATION_SCRIPT.new() as Node3D
	if builder == null:
		push_error("Végétation tropicale : impossible de créer le générateur.")
		return
	builder.name = "TropicalVegetation"
	add_child(builder)
	var replaced: int = int(builder.call("replace_map_trees", root))
	if int(replaced) == 0:
		builder.queue_free()


func _build_interactive_sand(root: Node3D) -> void:
	var system := SAND_INTERACTION_SCRIPT.new() as Node3D
	if system == null:
		push_error("Sable : impossible de créer SandInteractionSystem.")
		return
	system.name = "InteractiveSand"
	system.add_to_group("interactive_sand")
	add_child(system)
	var stack: Array[Node] = [root]
	var detected_surfaces := 0
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		for child in current.get_children():
			stack.append(child)
		if not current is MeshInstance3D:
			continue
		var mesh_instance := current as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		for surface_index in range(mesh_instance.mesh.get_surface_count()):
			var material := mesh_instance.get_active_material(surface_index)
			if not _is_sand_surface(mesh_instance, material):
				continue
			system.call("add_mesh_surface", mesh_instance, surface_index)
			detected_surfaces += 1
	if detected_surfaces == 0:
		system.queue_free()
		push_warning("Sable : aucune surface de sable/chantier reconnue dans le GLB.")
		return
	print("LIBREVILLE STORIES | surfaces de sable de chantier détectées : ", detected_surfaces)


func _is_sand_surface(mesh_instance: MeshInstance3D, material: Material) -> bool:
	var clues := mesh_instance.name.to_lower()
	if material != null:
		clues += " " + material.resource_name.to_lower()
		if material is StandardMaterial3D:
			var standard := material as StandardMaterial3D
			if standard.albedo_texture != null:
				clues += " " + standard.albedo_texture.resource_path.to_lower()
	for token in ["sand", "sable", "chantier", "construction", "worksite", "site_sand"]:
		if clues.contains(token):
			return true
	return false


func _align_map_to_world_anchor(root: Node3D) -> void:
	var bounds := _get_map_local_bounds(root)
	if bounds.size == Vector3.ZERO:
		push_warning("Baie des Rois V01 : aucun MeshInstance3D trouvé pour calculer l'emprise.")
		return

	# Le GLB est un asset autonome : on centre son emprise X/Z sur le repère
	# de départ historique du projet, sans changer son échelle ni son relief.
	var center := bounds.get_center()
	root.position.x += MAP_WORLD_ANCHOR.x - center.x
	root.position.z += MAP_WORLD_ANCHOR.z - center.z
	print(
		"Baie des Rois V01 | emprise locale : ", bounds,
		" | centre aligné sur : ", MAP_WORLD_ANCHOR
	)


func _get_map_local_bounds(root: Node3D) -> AABB:
	var combined := AABB()
	var has_bounds := false
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		for child in current.get_children():
			pending.append(child)
		if current is MeshInstance3D:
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


func _build_static_collisions(root: Node) -> void:
	# Le terrain Sol_OSM et les meshes de chaussée étaient fusionnés tels quels.
	# Leurs triangles superposés pouvaient accrocher le CharacterBody3D et les roues.
	# Le builder retire donc du collider terrain les triangles recouverts par les
	# meshes de routes/promenades, tout en conservant la collision de ces surfaces.
	var root_3d := root as Node3D
	if root_3d == null:
		push_error("Carte V01 : racine 3D invalide pour construire les collisions.")
		return

	var report: Dictionary = GROUND_ROAD_COLLISION_BUILDER.build(root_3d)
	var merged_mesh := report.get("mesh") as ArrayMesh
	var appended_meshes := int(report.get("mesh_count", 0))
	if merged_mesh == null or merged_mesh.get_surface_count() == 0:
		push_error("Carte V01 : échec de construction de la collision terrain/routes.")
		return

	var collision_shape := merged_mesh.create_trimesh_shape()
	if collision_shape == null:
		push_error("Carte V01 : impossible de créer la forme de collision fusionnée.")
		return

	var static_body := StaticBody3D.new()
	static_body.name = "WorldUnifiedCollision"
	static_body.collision_layer = 1
	static_body.collision_mask = 1
	root.add_child(static_body)

	var shape_node := CollisionShape3D.new()
	shape_node.name = "UnifiedGroundAndRoadsShape"
	shape_node.shape = collision_shape
	static_body.add_child(shape_node)

	_collision_mesh_count = appended_meshes
	print(
		"LIBREVILLE STORIES | collisions terrain/routes fusionnées : ",
		appended_meshes,
		" maillages | triangles terrain écartés sous les surfaces routières : ",
		int(report.get("filtered_ground_triangles", 0)),
		" | triangles de chaussée analysés : ",
		int(report.get("road_footprint_triangles", 0))
	)


func _is_non_solid_visual(node_name: String) -> bool:
	var normalized_name := node_name.to_lower()
	for hint in NON_SOLID_NAME_HINTS:
		if normalized_name.contains(hint):
			return true
	return false


func is_terrain_ready() -> bool:
	return _map_loaded


func terrain_height_at_world(x: float, z: float) -> float:
	if not _map_loaded or get_world_3d() == null:
		return 0.0
	var query := PhysicsRayQueryParameters3D.create(
		Vector3(x, 10000.0, z),
		Vector3(x, -10000.0, z)
	)
	query.collision_mask = 1
	query.collide_with_areas = false
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return 0.0
	var hit_position: Vector3 = hit["position"]
	return hit_position.y


## Renvoie le premier sol collisionné proche du point de départ souhaité.
## Le joueur est placé au-dessus du sol, jamais au niveau zéro par défaut.
func get_spawn_position(preferred_position: Vector3) -> Vector3:
	if not _map_loaded or get_world_3d() == null:
		return Vector3.INF

	var candidates: Array[Vector2] = [Vector2(preferred_position.x, preferred_position.z)]
	for radius in [5.0, 10.0, 15.0, 20.0, 30.0, 45.0, 60.0]:
		for step in range(8):
			var angle := TAU * float(step) / 8.0
			candidates.append(Vector2(
				MAP_WORLD_ANCHOR.x + cos(angle) * radius,
				MAP_WORLD_ANCHOR.z + sin(angle) * radius
			))

	for candidate in candidates:
		var query := PhysicsRayQueryParameters3D.create(
			Vector3(candidate.x, 10000.0, candidate.y),
			Vector3(candidate.x, -10000.0, candidate.y)
		)
		query.collision_mask = 1
		query.collide_with_areas = false
		var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			var ground_position: Vector3 = hit["position"]
			return ground_position + Vector3.UP * 1.05

	push_error("Baie des Rois V01 : aucun sol collisionné trouvé autour du point de départ.")
	return Vector3.INF


func get_locality_destinations() -> Array[Dictionary]:
	return []


func has_geographic_data() -> bool:
	return _map_loaded


func get_loaded_map() -> Node3D:
	return _map_instance


## Récupération de sécurité si le joueur tombe à travers une jonction de route.
## Cherche d'abord un sol autour de sa position actuelle pour éviter de le renvoyer
## systématiquement au point de départ.
func recover_from_void(position: Vector3) -> Vector3:
	if not _map_loaded or get_world_3d() == null:
		return Vector3.INF
	var candidates: Array[Vector2] = [Vector2(position.x, position.z)]
	for radius in [2.0, 4.0, 7.0, 10.0, 14.0, 20.0]:
		for step in range(12):
			var angle := TAU * float(step) / 12.0
			candidates.append(Vector2(position.x + cos(angle) * radius, position.z + sin(angle) * radius))
	for candidate in candidates:
		var query := PhysicsRayQueryParameters3D.create(
			Vector3(candidate.x, 10000.0, candidate.y),
			Vector3(candidate.x, -10000.0, candidate.y)
		)
		query.collision_mask = 1
		query.collide_with_areas = false
		var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			var ground_position: Vector3 = hit["position"]
			return ground_position + Vector3.UP * 1.05
	return get_spawn_position(position)
