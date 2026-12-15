extends RefCounted
## Corrections géométriques ciblées appliquées au GLB V01 avant génération des collisions.

const BRIDGE_RAIL_NAME := "Pont_BDR_Haubans_et_Lisses"
const BRIDGE_DECK_NAME := "Pont_BDR_Chaussee_Asphalte"
const RAISE_LOW_RAIL_BY := 0.85
const EDGE_BAND := 2.8

static func apply(root: Node3D) -> void:
	var approximate_guardrail := _find_mesh(root, "Garde_corps_placement_approximatif")
	if approximate_guardrail != null:
		# Ancien tracé provisoire en segments disjoints, remplacé visuellement
		# par le garde-fou réel NW_Garde_Fous_Mer déjà posé sur le quai.
		approximate_guardrail.visible = false
		approximate_guardrail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		print("Baie des Rois | ancien garde-corps approximatif masqué; garde-fou du quai conservé.")

	var route_barrier := _find_mesh(root, "Barriere_cote_route_approx")
	if route_barrier != null:
		# Ce tracé technique provisoire ne doit pas produire de collision invisible.
		route_barrier.visible = false
		route_barrier.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	_raise_bridge_lower_rails(root)


static func _find_mesh(root: Node, target_name: String) -> MeshInstance3D:
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D and current.name == target_name:
			return current as MeshInstance3D
		for child in current.get_children():
			pending.append(child)
	return null


static func _raise_bridge_lower_rails(root: Node3D) -> void:
	var rail := _find_mesh(root, BRIDGE_RAIL_NAME)
	var deck := _find_mesh(root, BRIDGE_DECK_NAME)
	if rail == null or deck == null:
		push_warning("Pont suspendu : garde-corps ou tablier introuvable, correction ignorée.")
		return
	if not rail.mesh is ArrayMesh:
		push_warning("Pont suspendu : le garde-corps n'est pas un ArrayMesh modifiable.")
		return

	var source := rail.mesh as ArrayMesh
	var deck_bounds := deck.get_aabb()
	var deck_top_local := deck_bounds.position.y + deck_bounds.size.y
	var deck_top_world := (deck.global_transform * Vector3(
		deck_bounds.get_center().x,
		deck_top_local,
		deck_bounds.get_center().z
	)).y
	var deck_inverse := deck.global_transform.affine_inverse()
	var rail_transform := rail.global_transform
	var rail_inverse := rail_transform.affine_inverse()
	var adjusted := ArrayMesh.new()
	var moved_vertices := 0

	for surface_index in range(source.get_surface_count()):
		var arrays: Array = source.surface_get_arrays(surface_index)
		if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX] == null:
			adjusted.add_surface_from_arrays(source.surface_get_primitive_type(surface_index), arrays)
			adjusted.surface_set_material(surface_index, source.surface_get_material(surface_index))
			continue

		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for vertex_index in range(vertices.size()):
			var world_position := rail_transform * vertices[vertex_index]
			var height_above_deck := world_position.y - deck_top_world
			# Seule la première lisse métallique, trop proche du tablier,
			# est relevée. Les haubans hauts et l'arche restent intacts.
			if height_above_deck < 0.06 or height_above_deck > 0.42:
				continue
			var deck_local := deck_inverse * world_position
			var min_x := deck_bounds.position.x
			var max_x := deck_bounds.position.x + deck_bounds.size.x
			var min_z := deck_bounds.position.z
			var max_z := deck_bounds.position.z + deck_bounds.size.z
			if deck_local.x < min_x - EDGE_BAND or deck_local.x > max_x + EDGE_BAND or deck_local.z < min_z - EDGE_BAND or deck_local.z > max_z + EDGE_BAND:
				continue
			var edge_x := minf(absf(deck_local.x - min_x), absf(deck_local.x - max_x))
			var edge_z := minf(absf(deck_local.z - min_z), absf(deck_local.z - max_z))
			if minf(edge_x, edge_z) > EDGE_BAND:
				continue
			world_position.y += RAISE_LOW_RAIL_BY
			vertices[vertex_index] = rail_inverse * world_position
			moved_vertices += 1
		arrays[Mesh.ARRAY_VERTEX] = vertices
		adjusted.add_surface_from_arrays(source.surface_get_primitive_type(surface_index), arrays)
		adjusted.surface_set_material(surface_index, source.surface_get_material(surface_index))

	rail.set_meta("bridge_rail_fix_applied", moved_vertices > 0)
	rail.set_meta("bridge_rail_vertices_moved", moved_vertices)
	if moved_vertices == 0:
		push_warning("Pont suspendu : aucune lisse basse détectée dans la bande du tablier.")
		return
	rail.mesh = adjusted
	rail.set_meta("bridge_rail_fix_applied", true)
	rail.set_meta("bridge_rail_vertices_moved", moved_vertices)
	print("Baie des Rois | lisse basse du pont relevée de %.2f m (%d sommets)." % [RAISE_LOW_RAIL_BY, moved_vertices])
