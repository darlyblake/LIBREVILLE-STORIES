extends RefCounted
## Détecte les rectangles des places peintes dans un mesh de marquages de parking.

const STALL_MIN_WIDTH := 1.8
const STALL_MAX_WIDTH := 2.6
const STALL_MIN_LENGTH := 4.0
const STALL_MAX_LENGTH := 5.3


static func extract_marked_stalls(markings_mesh: MeshInstance3D) -> Array[Dictionary]:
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


static func _quantized_vertex_key(point: Vector3) -> Vector3i:
	return Vector3i(roundi(point.x * 100.0), roundi(point.y * 100.0), roundi(point.z * 100.0))


static func _add_graph_edge(graph: Dictionary, a: Vector3i, b: Vector3i) -> void:
	if not graph.has(a):
		graph[a] = []
	if not graph.has(b):
		graph[b] = []
	if not graph[a].has(b):
		graph[a].append(b)
	if not graph[b].has(a):
		graph[b].append(a)
