extends RefCounted
## Corrections géométriques ciblées appliquées au GLB V01 avant génération des collisions.
## Les lisses basses sont recalées sur la hauteur locale du tablier, pas sur sa hauteur maximale globale.

const BRIDGE_RAIL_NAME := "Pont_BDR_Haubans_et_Lisses"
const BRIDGE_DECK_NAME := "Pont_BDR_Tablier_et_Arche_Beton"
const MIN_RAIL_CLEARANCE := 0.12
const MIN_RAIL_COMPONENT_VERTICES := 100
const VERTEX_WELD_PRECISION := 200.0


static func apply(root: Node3D) -> void:
	var approximate_guardrail := _find_mesh(root, "Garde_corps_placement_approximatif")
	if approximate_guardrail != null:
		approximate_guardrail.visible = false
		approximate_guardrail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		print("Baie des Rois | ancien garde-corps approximatif masqué; garde-fou du quai conservé.")

	var route_barrier := _find_mesh(root, "Barriere_cote_route_approx")
	if route_barrier != null:
		route_barrier.visible = false
		route_barrier.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	_repair_bridge_rail_clearance(root)


static func _find_mesh(root: Node, target_name: String) -> MeshInstance3D:
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D and current.name == target_name:
			return current as MeshInstance3D
		for child in current.get_children():
			pending.append(child)
	return null


static func _repair_bridge_rail_clearance(root: Node3D) -> void:
	var rail := _find_mesh(root, BRIDGE_RAIL_NAME)
	var deck := _find_mesh(root, BRIDGE_DECK_NAME)
	if rail == null or deck == null:
		push_warning("Pont suspendu : garde-corps ou tablier béton introuvable, correction ignorée.")
		return
	if not rail.mesh is ArrayMesh:
		push_warning("Pont suspendu : le garde-corps n'est pas un ArrayMesh modifiable.")
		return

	var source := rail.mesh as ArrayMesh
	var deck_triangles := _build_upward_deck_triangles(deck)
	if deck_triangles.is_empty():
		push_warning("Pont suspendu : aucune face supérieure du tablier détectée.")
		return

	var rail_transform := rail.global_transform
	var rail_inverse := rail_transform.affine_inverse()
	var deck_transform := deck.global_transform
	var deck_inverse := deck_transform.affine_inverse()
	var repair_data: Dictionary = _build_low_rail_component_offsets(
		source, rail_transform, deck_inverse, deck_triangles
	)
	var component_offsets: Dictionary = repair_data.get("offsets", {})
	var components_adjusted := int(repair_data.get("components_adjusted", 0))
	if component_offsets.is_empty():
		rail.set_meta("bridge_rail_fix_applied", false)
		rail.set_meta("bridge_rail_vertices_moved", 0)
		print("Baie des Rois | garde-corps du pont : toutes les lisses disposent déjà d'un dégagement suffisant.")
		return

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
			var key := _quantized_vertex_key(vertices[vertex_index])
			if not component_offsets.has(key):
				continue
			var world_position := rail_transform * vertices[vertex_index]
			var deck_local := deck_inverse * world_position
			deck_local.y += float(component_offsets[key])
			var corrected_world := deck_transform * deck_local
			vertices[vertex_index] = rail_inverse * corrected_world
			moved_vertices += 1

		arrays[Mesh.ARRAY_VERTEX] = vertices
		adjusted.add_surface_from_arrays(source.surface_get_primitive_type(surface_index), arrays)
		adjusted.surface_set_material(surface_index, source.surface_get_material(surface_index))

	rail.mesh = adjusted
	rail.set_meta("bridge_rail_fix_applied", moved_vertices > 0)
	rail.set_meta("bridge_rail_vertices_moved", moved_vertices)
	rail.set_meta("bridge_rail_components_adjusted", components_adjusted)
	print(
		"Baie des Rois | lisses du pont recalées sur le tablier local : ",
		components_adjusted,
		" composants ajustés, ",
		moved_vertices,
		" sommets corrigés; dégagement minimal ",
		MIN_RAIL_CLEARANCE,
		" m."
	)


static func _build_upward_deck_triangles(deck: MeshInstance3D) -> Array[PackedVector3Array]:
	var triangles: Array[PackedVector3Array] = []
	var faces := deck.mesh.get_faces()
	for index in range(0, faces.size() - 2, 3):
		var a := faces[index]
		var b := faces[index + 1]
		var c := faces[index + 2]
		var normal := (b - a).cross(c - a).normalized()
		if normal.y < 0.5:
			continue
		triangles.append(PackedVector3Array([a, b, c]))
	return triangles


static func _build_low_rail_component_offsets(
	source: ArrayMesh,
	rail_transform: Transform3D,
	deck_inverse: Transform3D,
	deck_triangles: Array[PackedVector3Array]
) -> Dictionary:
	var adjacency: Dictionary = {}
	var positions: Dictionary = {}
	for surface_index in range(source.get_surface_count()):
		if source.surface_get_primitive_type(surface_index) != Mesh.PRIMITIVE_TRIANGLES:
			continue
		var arrays: Array = source.surface_get_arrays(surface_index)
		if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX] == null:
			continue
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices := PackedInt32Array()
		if arrays[Mesh.ARRAY_INDEX] != null:
			indices = arrays[Mesh.ARRAY_INDEX]
		if indices.size() >= 3:
			for index in range(0, indices.size() - 2, 3):
				_add_triangle_edges(adjacency, positions, vertices[indices[index]], vertices[indices[index + 1]], vertices[indices[index + 2]])
		else:
			for index in range(0, vertices.size() - 2, 3):
				_add_triangle_edges(adjacency, positions, vertices[index], vertices[index + 1], vertices[index + 2])

	var offsets: Dictionary = {}
	var components_adjusted := 0
	var visited: Dictionary = {}
	for start_key in adjacency.keys():
		if visited.has(start_key):
			continue
		var component: Array[Vector3i] = []
		var pending: Array[Vector3i] = [start_key]
		visited[start_key] = true
		while not pending.is_empty():
			var current_key: Vector3i = pending.pop_back()
			component.append(current_key)
			for neighbor_value in adjacency[current_key]:
				var neighbor: Vector3i = neighbor_value
				if visited.has(neighbor):
					continue
				visited[neighbor] = true
				pending.append(neighbor)

		# Les 24 haubans individuels ont 12 sommets; les lisses longitudinales
		# sont les grands composants continus (environ 200 sommets chacun).
		if component.size() < MIN_RAIL_COMPONENT_VERTICES:
			continue

		var min_clearance := INF
		for key in component:
			var world_position: Vector3 = rail_transform * positions[key]
			var deck_local := deck_inverse * world_position
			var deck_height := _sample_deck_height(deck_local.x, deck_local.z, deck_triangles)
			if deck_height == -INF:
				continue
			min_clearance = minf(min_clearance, deck_local.y - deck_height)

		if min_clearance < MIN_RAIL_CLEARANCE:
			var lift := MIN_RAIL_CLEARANCE - min_clearance
			for key in component:
				offsets[key] = lift
			components_adjusted += 1
	return {"offsets": offsets, "components_adjusted": components_adjusted}


static func _add_triangle_edges(
	adjacency: Dictionary,
	positions: Dictionary,
	a: Vector3,
	b: Vector3,
	c: Vector3
) -> void:
	var ka := _quantized_vertex_key(a)
	var kb := _quantized_vertex_key(b)
	var kc := _quantized_vertex_key(c)
	positions[ka] = a
	positions[kb] = b
	positions[kc] = c
	_add_graph_edge(adjacency, ka, kb)
	_add_graph_edge(adjacency, kb, kc)
	_add_graph_edge(adjacency, kc, ka)


static func _add_graph_edge(graph: Dictionary, a: Vector3i, b: Vector3i) -> void:
	if not graph.has(a):
		graph[a] = []
	if not graph.has(b):
		graph[b] = []
	if not graph[a].has(b):
		graph[a].append(b)
	if not graph[b].has(a):
		graph[b].append(a)


static func _quantized_vertex_key(point: Vector3) -> Vector3i:
	return Vector3i(
		roundi(point.x * VERTEX_WELD_PRECISION),
		roundi(point.y * VERTEX_WELD_PRECISION),
		roundi(point.z * VERTEX_WELD_PRECISION)
	)


static func _sample_deck_height(x: float, z: float, triangles: Array[PackedVector3Array]) -> float:
	var best_height := -INF
	for triangle in triangles:
		var a := triangle[0]
		var b := triangle[1]
		var c := triangle[2]
		if not _point_in_triangle_xz(Vector3(x, 0.0, z), a, b, c):
			continue
		var denominator := (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z)
		if absf(denominator) < 0.000001:
			continue
		var w1 := ((b.z - c.z) * (x - c.x) + (c.x - b.x) * (z - c.z)) / denominator
		var w2 := ((c.z - a.z) * (x - c.x) + (a.x - c.x) * (z - c.z)) / denominator
		var w3 := 1.0 - w1 - w2
		var height := w1 * a.y + w2 * b.y + w3 * c.y
		best_height = maxf(best_height, height)
	return best_height


static func _point_in_triangle_xz(point: Vector3, a: Vector3, b: Vector3, c: Vector3) -> bool:
	var d1 := _edge_sign(point, a, b)
	var d2 := _edge_sign(point, b, c)
	var d3 := _edge_sign(point, c, a)
	var has_negative := d1 < -0.0001 or d2 < -0.0001 or d3 < -0.0001
	var has_positive := d1 > 0.0001 or d2 > 0.0001 or d3 > 0.0001
	return not (has_negative and has_positive)


static func _edge_sign(point: Vector3, a: Vector3, b: Vector3) -> float:
	return (point.x - b.x) * (a.z - b.z) - (a.x - b.x) * (point.z - b.z)
