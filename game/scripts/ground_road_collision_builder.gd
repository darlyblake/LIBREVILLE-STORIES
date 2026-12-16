extends RefCounted
## Construit une collision de sol sans superposer le DEM sous les routes et les promenades.
## Les meshes visuels V01 restent intacts : seules les triangles de collision du terrain
## recouverts par une chaussée/promenade sont retirés. La chaussée garde sa propre collision.

const GROUND_MESH_NAME := "Sol_OSM"
const GRID_CELL_SIZE := 8.0
const EPSILON := 0.0001


static func build(root: Node3D) -> Dictionary:
	var road_grid := _build_road_footprint_grid(root)
	var merged := SurfaceTool.new()
	merged.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mesh_count := 0
	var filtered_ground_triangles := 0
	var stack: Array[Node] = [root]

	while not stack.is_empty():
		var current: Node = stack.pop_back()
		for child in current.get_children():
			stack.append(child)
		if not current is MeshInstance3D:
			continue

		var instance := current as MeshInstance3D
		if instance.mesh == null or not instance.is_visible_in_tree():
			continue
		if _is_non_solid_visual(instance.name):
			continue

		var relative := root.global_transform.affine_inverse() * instance.global_transform
		var added_for_mesh := false

		if instance.name == GROUND_MESH_NAME and not road_grid.is_empty():
			var removed := _append_ground_without_road_overlap(merged, instance, relative, road_grid)
			filtered_ground_triangles += removed.filtered
			added_for_mesh = removed.added > 0
		else:
			for surface_index in range(instance.mesh.get_surface_count()):
				if not _surface_is_triangles(instance.mesh, surface_index):
					continue
				merged.append_from(instance.mesh, surface_index, relative)
				added_for_mesh = true

		if added_for_mesh:
			mesh_count += 1

	if mesh_count == 0:
		return {"mesh": null, "mesh_count": 0, "filtered_ground_triangles": 0, "road_footprint_triangles": 0}

	var result := merged.commit()
	return {
		"mesh": result,
		"mesh_count": mesh_count,
		"filtered_ground_triangles": filtered_ground_triangles,
		"road_footprint_triangles": int(road_grid.get("_triangle_count", 0))
	}


static func _build_road_footprint_grid(root: Node3D) -> Dictionary:
	var grid: Dictionary = {}
	var triangle_id := 0
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		for child in current.get_children():
			stack.append(child)
		if not current is MeshInstance3D:
			continue

		var instance := current as MeshInstance3D
		if instance.mesh == null or not instance.is_visible_in_tree():
			continue
		var relative := root.global_transform.affine_inverse() * instance.global_transform

		for surface_index in range(instance.mesh.get_surface_count()):
			if not _surface_is_triangles(instance.mesh, surface_index):
				continue
			if not _is_road_collision_surface(instance, surface_index):
				continue

			var arrays := instance.mesh.surface_get_arrays(surface_index)
			if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX] == null:
				continue
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var indices := PackedInt32Array()
			if arrays[Mesh.ARRAY_INDEX] != null:
				indices = arrays[Mesh.ARRAY_INDEX]
			if indices.size() >= 3:
				for i in range(0, indices.size() - 2, 3):
					var a := relative * vertices[indices[i]]
					var b := relative * vertices[indices[i + 1]]
					var c := relative * vertices[indices[i + 2]]
					_insert_road_triangle(grid, triangle_id, a, b, c)
					triangle_id += 1
			else:
				for i in range(0, vertices.size() - 2, 3):
					var a := relative * vertices[i]
					var b := relative * vertices[i + 1]
					var c := relative * vertices[i + 2]
					_insert_road_triangle(grid, triangle_id, a, b, c)
					triangle_id += 1

	grid["_triangle_count"] = triangle_id
	return grid


static func _is_road_collision_surface(instance: MeshInstance3D, surface_index: int) -> bool:
	var node_name := instance.name.to_lower()
	if node_name.begins_with("voie_osm_") or node_name.begins_with("promenade_osm_"):
		return true
	if node_name in [
		"parking_nord_enrobe",
		"route_est_chaussee_asphalte",
		"route_est_trottoirs_beton",
		"pont_bdr_chaussee_asphalte",
		"pont_bdr_promenades_ocre",
		"nw_chenal_promenade_dalle",
		"nw_bandes_paves_sombres",
		"bdr_plaza_pierre_dallee"
	]:
		return true
	# Les trottoirs en béton/pavés doivent eux aussi retirer le DEM sous leur
	# emprise. Sinon le personnage touche deux collisions à des hauteurs différentes
	# et accroche le rebord, alors que l'herbe et la chaussée restent praticables.
	for token in ["trottoir", "sidewalk", "footpath", "pavement", "paving", "paved_walk", "cheminement_pieton"]:
		if node_name.contains(token):
			return true
	var material := instance.get_active_material(surface_index)
	var material_name := material.resource_name.to_lower() if material != null else ""
	if node_name == "nw_routes_et_trottoirs_eden":
		return material_name.contains("asphalte") or material_name.contains("route") or material_name.contains("promenade") or material_name.contains("marquage") or material_name.contains("beton") or material_name.contains("concrete")
	# Certains exports donnent un nom générique au mesh mais conservent un
	# matériau explicite de trottoir/dallage.
	var has_walkway_name := node_name.contains("promenade") or node_name.contains("walkway") or node_name.contains("cheminement") or node_name.contains("dalle_pietonne")
	var has_walkway_material := material_name.contains("trottoir") or material_name.contains("sidewalk") or material_name.contains("pavement") or material_name.contains("paving") or material_name.contains("concrete_walk") or material_name.contains("beton_pieton")
	return has_walkway_name and (has_walkway_material or material_name.contains("concrete") or material_name.contains("beton") or material_name.contains("pave")) or has_walkway_material


static func _insert_road_triangle(grid: Dictionary, triangle_id: int, a: Vector3, b: Vector3, c: Vector3) -> void:
	var min_x := floori(minf(a.x, minf(b.x, c.x)) / GRID_CELL_SIZE)
	var max_x := floori(maxf(a.x, maxf(b.x, c.x)) / GRID_CELL_SIZE)
	var min_z := floori(minf(a.z, minf(b.z, c.z)) / GRID_CELL_SIZE)
	var max_z := floori(maxf(a.z, maxf(b.z, c.z)) / GRID_CELL_SIZE)
	var triangle := {"id": triangle_id, "a": a, "b": b, "c": c}
	for cell_x in range(min_x, max_x + 1):
		for cell_z in range(min_z, max_z + 1):
			var key := Vector2i(cell_x, cell_z)
			if not grid.has(key):
				grid[key] = []
			grid[key].append(triangle)


static func _append_ground_without_road_overlap(
	tool: SurfaceTool,
	instance: MeshInstance3D,
	relative: Transform3D,
	road_grid: Dictionary
) -> Dictionary:
	var added := 0
	var filtered := 0
	for surface_index in range(instance.mesh.get_surface_count()):
		if not _surface_is_triangles(instance.mesh, surface_index):
			continue
		var arrays := instance.mesh.surface_get_arrays(surface_index)
		if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX] == null:
			continue
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices := PackedInt32Array()
		if arrays[Mesh.ARRAY_INDEX] != null:
			indices = arrays[Mesh.ARRAY_INDEX]
		if indices.size() >= 3:
			for i in range(0, indices.size() - 2, 3):
				var a := relative * vertices[indices[i]]
				var b := relative * vertices[indices[i + 1]]
				var c := relative * vertices[indices[i + 2]]
				if _triangle_overlaps_road(a, b, c, road_grid):
					filtered += 1
					continue
				tool.add_vertex(a)
				tool.add_vertex(b)
				tool.add_vertex(c)
				added += 1
		else:
			for i in range(0, vertices.size() - 2, 3):
				var a := relative * vertices[i]
				var b := relative * vertices[i + 1]
				var c := relative * vertices[i + 2]
				if _triangle_overlaps_road(a, b, c, road_grid):
					filtered += 1
					continue
				tool.add_vertex(a)
				tool.add_vertex(b)
				tool.add_vertex(c)
				added += 1
	return {"added": added, "filtered": filtered}


static func _triangle_overlaps_road(a: Vector3, b: Vector3, c: Vector3, grid: Dictionary) -> bool:
	var min_x := floori(minf(a.x, minf(b.x, c.x)) / GRID_CELL_SIZE)
	var max_x := floori(maxf(a.x, maxf(b.x, c.x)) / GRID_CELL_SIZE)
	var min_z := floori(minf(a.z, minf(b.z, c.z)) / GRID_CELL_SIZE)
	var max_z := floori(maxf(a.z, maxf(b.z, c.z)) / GRID_CELL_SIZE)
	var candidates: Dictionary = {}
	for cell_x in range(min_x, max_x + 1):
		for cell_z in range(min_z, max_z + 1):
			for road_triangle in grid.get(Vector2i(cell_x, cell_z), []):
				candidates[int(road_triangle.id)] = road_triangle

	if candidates.is_empty():
		return false

	for road_triangle in candidates.values():
		var ra: Vector3 = road_triangle.a
		var rb: Vector3 = road_triangle.b
		var rc: Vector3 = road_triangle.c
		var centroid := (a + b + c) / 3.0
		if _point_in_triangle_xz(centroid, ra, rb, rc):
			return true
		if _point_in_triangle_xz(a, ra, rb, rc) or _point_in_triangle_xz(b, ra, rb, rc) or _point_in_triangle_xz(c, ra, rb, rc):
			return true
		if _point_in_triangle_xz(ra, a, b, c) or _point_in_triangle_xz(rb, a, b, c) or _point_in_triangle_xz(rc, a, b, c):
			return true
	return false


static func _point_in_triangle_xz(point: Vector3, a: Vector3, b: Vector3, c: Vector3) -> bool:
	var d1 := _edge_sign(point, a, b)
	var d2 := _edge_sign(point, b, c)
	var d3 := _edge_sign(point, c, a)
	var has_negative := d1 < -EPSILON or d2 < -EPSILON or d3 < -EPSILON
	var has_positive := d1 > EPSILON or d2 > EPSILON or d3 > EPSILON
	return not (has_negative and has_positive)


static func _edge_sign(point: Vector3, a: Vector3, b: Vector3) -> float:
	return (point.x - b.x) * (a.z - b.z) - (a.x - b.x) * (point.z - b.z)


static func _surface_is_triangles(mesh: Mesh, surface_index: int) -> bool:
	# Les PrimitiveMesh (SphereMesh, BoxMesh, CylinderMesh, etc.) exposent
	# directement leur géométrie triangulée mais pas surface_get_primitive_type().
	if mesh is PrimitiveMesh:
		return true
	if mesh is ArrayMesh:
		return mesh.surface_get_primitive_type(surface_index) == Mesh.PRIMITIVE_TRIANGLES
	return false

static func _is_non_solid_visual(node_name: String) -> bool:
	var normalized := node_name.to_lower()
	for hint in ["tree", "palm", "coconut", "leaf", "leaves", "foliage", "grass", "canopy", "branch", "flower", "water", "ocean", "garde_corps_placement_approximatif", "barriere_cote_route_approx"]:
		if normalized.contains(hint):
			return true
	return false
