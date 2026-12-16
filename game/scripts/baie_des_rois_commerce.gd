extends Node3D
## Active les neuf kiosques déjà modélisés dans le GLB V01.
## Aucun nouveau kiosque ni aucune coordonnée géographique approximative n'est créé.

const KIOSK_SCRIPT = preload("res://game/scripts/baie_des_rois_kiosk.gd")

const KIOSK_HOSTS: Array[Dictionary] = [
	{"node": "Kiosque_1_Amphi", "name": "Kiosque Amphithéâtre"},
	{"node": "Kiosque_2", "name": "Kiosque Central 2"},
	{"node": "Kiosque_3", "name": "Kiosque Central 3"},
	{"node": "Kiosque_4_Mer", "name": "Kiosque du Bord de Mer"},
	{"node": "NW_Bras_Ouest_Kiosque_1", "name": "Kiosque Promenade Ouest 1"},
	{"node": "NW_Bras_Ouest_Kiosque_2", "name": "Kiosque Promenade Ouest 2"},
	{"node": "NW_Bras_Ouest_Kiosque_3", "name": "Kiosque Promenade Ouest 3"},
	{"node": "NW_Bras_Ouest_Kiosque_4", "name": "Kiosque Promenade Ouest 4"},
	{"node": "NW_Kiosque_Courbe_Ouest", "name": "Kiosque Courbe Ouest"},
]

var _integrated_count := 0


func _ready() -> void:
	name = "BaieDesRoisCommerce"
	var world_map := get_parent().get_node_or_null("WorldMap")
	if world_map == null or not world_map.has_method("is_terrain_ready"):
		push_warning("Commerce Baie des Rois : WorldMap indisponible.")
		return
	var ready := false
	for frame_index in range(1800):
		if bool(world_map.call("is_terrain_ready")):
			ready = true
			break
		await get_tree().process_frame
	if not ready or not is_inside_tree():
		push_warning("Commerce Baie des Rois : carte V01 non prête.")
		return
	var map_root: Node3D = world_map.call("get_loaded_map") as Node3D if world_map.has_method("get_loaded_map") else null
	if map_root == null:
		push_warning("Commerce Baie des Rois : instance V01 introuvable.")
		return
	for index in range(KIOSK_HOSTS.size()):
		_attach_kiosk(map_root, index, KIOSK_HOSTS[index])
	print("LIBREVILLE STORIES | commerces Baie des Rois : %d kiosques V01 rendus interactifs." % _integrated_count)


func _attach_kiosk(map_root: Node3D, index: int, config: Dictionary) -> void:
	var host := _find_node_recursive(map_root, str(config.node)) as Node3D
	if host == null:
		push_warning("Kiosque cartographié introuvable : %s" % config.node)
		return
	if host.get_node_or_null("CommerceGameplay") != null:
		return
	var bounds: AABB
	if host is MeshInstance3D:
		bounds = (host as MeshInstance3D).get_aabb()
	else:
		bounds = _combined_aabb(host)
	if bounds.size == Vector3.ZERO:
		push_warning("Kiosque %s : limites géométriques indisponibles." % config.node)
		return
	var center: Vector3 = bounds.get_center()
	var kiosk := Node3D.new()
	kiosk.name = "CommerceGameplay"
	kiosk.set_script(KIOSK_SCRIPT)
	kiosk.set("use_existing_geometry", true)
	kiosk.set("build_collision", false)
	kiosk.set("prefer_generated_model", false)
	kiosk.set("manager_local_position", Vector3(center.x + bounds.size.x * 0.34, bounds.position.y + 0.14, bounds.position.z + minf(1.8, bounds.size.z * 0.30)))
	kiosk.set("interaction_local_position", Vector3(center.x, bounds.position.y + 1.0, bounds.position.z - 0.65))
	kiosk.call("configure", index, str(config.name), bounds)
	host.add_child(kiosk)
	_integrated_count += 1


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
		var relative := root.global_transform.affine_inverse() * mesh_instance.global_transform
		var bounds: AABB = mesh_instance.get_aabb() * relative
		if not has_bounds:
			combined = bounds
			has_bounds = true
		else:
			combined = combined.merge(bounds)
	return combined
