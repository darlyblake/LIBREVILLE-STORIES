extends Node3D
## Charge la première carte V01 de la Baie des Rois.
## Le GLB reste la source de vérité : aucune géométrie n'est reconstruite ici.

const BAIE_DES_ROIS_SCENE: PackedScene = preload("res://baie des rois/Baie_des_Rois_reproduction_photos_corrigee.glb")

const NON_SOLID_NAME_HINTS: Array[String] = [
	"tree", "palm", "coconut", "leaf", "leaves", "foliage",
	"grass", "canopy", "branch", "flower"
]

var _map_instance: Node3D
var _map_loaded: bool = false
var _collision_mesh_count: int = 0

func _ready() -> void:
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
	_map_instance.owner = self

	# Les collisions sont générées une seule fois au chargement pour les
	# surfaces statiques. La végétation est exclue pour éviter des obstacles
	# invisibles et des centaines de collisions inutiles.
	_build_static_collisions(_map_instance)
	_map_loaded = true

	print(
		"LIBREVILLE STORIES | Baie des Rois V01 chargée. ",
		"Maillages de collision créés : ", _collision_mesh_count,
		". Les coordonnées de départ restent à valider dans Godot."
	)

func _build_static_collisions(root: Node) -> void:
	var pending: Array[MeshInstance3D] = []
	var stack: Array[Node] = [root]

	while not stack.is_empty():
		var current: Node = stack.pop_back()
		for child in current.get_children():
			stack.append(child)
			if child is MeshInstance3D:
				var mesh_instance := child as MeshInstance3D
				if mesh_instance.mesh == null:
					continue
				if mesh_instance.mesh.get_surface_count() == 0:
					continue
				if _is_non_solid_visual(mesh_instance.name):
					continue
				pending.append(mesh_instance)

	for mesh_instance in pending:
		mesh_instance.create_trimesh_collision()
		_collision_mesh_count += 1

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
	return Vector3(hit.get("position", Vector3.ZERO)).y

func get_locality_destinations() -> Array[Dictionary]:
	return []

func has_geographic_data() -> bool:
	return _map_loaded

func get_loaded_map() -> Node3D:
	return _map_instance
