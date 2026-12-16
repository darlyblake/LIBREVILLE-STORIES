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
	# Ce maillage regroupe les voies et trottoirs béton de l'ensemble Eden.
	# Il doit être prioritaire dans la découpe du DEM, quel que soit le nom
	# générique ou vide de ses matériaux exportés depuis Blender.
	if node_name == "nw_routes_et_trottoirs_eden":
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
				var result := _append_ground_triangle(tool, a, b, c, road_grid, 0)
				added += int(result.added)
				filtered += int(result.filtered)
		else:
			for i in range(0, vertices.size() - 2, 3):
				var a := relative * vertices[i]
				var b := relative * vertices[i + 1]
				var c := relative * vertices[i + 2]
				var result := _append_ground_triangle(tool, a, b, c, road_grid, 0)
				added += int(result.added)
				filtered += int(result.filtered)
	return {"added": added, "filtered": filtered}


# Découpe récursivement les grands triangles du DEM aux limites des routes et
# trottoirs. Un triangle SRTM de 30 m ne doit pas rester superposé à une dalle
# béton simplement parce que ses sommets sont hors du trottoir.
static func _append_ground_triangle(
	tool: SurfaceTool,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	grid: Dictionary,
	depth: int
) -> Dictionary:
	var ab := (a + b) * 0.5
	var bc := (b + c) * 0.5
	var ca := (c + a) * 0.5
	var center := (a + b + c) / 3.0
	var samples: Array[Vector3] = [a, b, c, ab, bc, ca, center]
	var covered_count := 0
	for sample in samples:
		if _point_covered_by_road(sample, grid):
			covered_count += 1

	if covered_count == samples.size():
		return {"added": 0, "filtered": 1}

	var may_overlap := covered_count > 0 or _triangle_may_overlap_road(a, b, c, grid)
	if not may_overlap:
		tool.add_vertex(a)
		tool.add_vertex(b)
		tool.add_vertex(c)
		return {"added": 1, "filtered": 0}

	# À environ 1 m de résolution, le centre décide du dernier petit morceau.
	if depth >= 5:
		if _point_covered_by_road(center, grid):
			return {"added": 0, "filtered": 1}
		tool.add_vertex(a)
		tool.add_vertex(b)
		tool.add_vertex(c)
		return {"added": 1, "filtered": 0}

	var first := _append_ground_triangle(tool, a, ab, ca, grid, depth + 1)
	var second := _append_ground_triangle(tool, ab, b, bc, grid, depth + 1)
	var third := _append_ground_triangle(tool, ca, bc, c, grid, depth + 1)
	var fourth := _append_ground_triangle(tool, ab, bc, ca, grid, depth + 1)
	return {
		"added": int(first.added) + int(second.added) + int(third.added) + int(fourth.added),
		"filtered": int(first.filtered) + int(second.filtered) + int(third.filtered) + int(fourth.filtered)
	}


static func _point_covered_by_road(point: Vector3, grid: Dictionary) -> bool:
	var cell_x := floori(point.x / GRID_CELL_SIZE)
	var cell_z := floori(point.z / GRID_CELL_SIZE)
	for road_triangle_value in grid.get(Vector2i(cell_x, cell_z), []):
		var road_triangle: Dictionary = road_triangle_value
		if _point_in_triangle_xz(point, road_triangle.a, road_triangle.b, road_triangle.c):
			return true
	return false


static func _triangle_may_overlap_road(a: Vector3, b: Vector3, c: Vector3, grid: Dictionary) -> bool:
	var min_x := floori(minf(a.x, minf(b.x, c.x)) / GRID_CELL_SIZE)
	var max_x := floori(maxf(a.x, maxf(b.x, c.x)) / GRID_CELL_SIZE)
	var min_z := floori(minf(a.z, minf(b.z, c.z)) / GRID_CELL_SIZE)
	var max_z := floori(maxf(a.z, maxf(b.z, c.z)) / GRID_CELL_SIZE)
	var ground_min_x := minf(a.x, minf(b.x, c.x))
	var ground_max_x := maxf(a.x, maxf(b.x, c.x))
	var ground_min_z := minf(a.z, minf(b.z, c.z))
	var ground_max_z := maxf(a.z, maxf(b.z, c.z))
	for cell_x in range(min_x, max_x + 1):
		for cell_z in range(min_z, max_z + 1):
			for road_triangle_value in grid.get(Vector2i(cell_x, cell_z), []):
				var road_triangle: Dictionary = road_triangle_value
				var road_a: Vector3 = road_triangle.a
				var road_b: Vector3 = road_triangle.b
				var road_c: Vector3 = road_triangle.c
				if ground_max_x < minf(road_a.x, minf(road_b.x, road_c.x)):
					continue
				if ground_min_x > maxf(road_a.x, maxf(road_b.x, road_c.x)):
					continue
				if ground_max_z < minf(road_a.z, minf(road_b.z, road_c.z)):
					continue
				if ground_min_z > maxf(road_a.z, maxf(road_b.z, road_c.z)):
					continue
				return true
	return false

static func _triangle_fully_covered_by_road(a: Vector3, b: Vector3, c: Vector3, grid: Dictionary) -> bool:
	# Ne retirer le triangle du DEM que si ses trois sommets ET son centre
	# reposent sur une emprise routière. L'ancien test supprimait un triangle
	# entier dès qu'il touchait un bout de trottoir : sur les grands triangles
	# du relief, cela créait des trous de collision autour des routes.
	var samples: Array[Vector3] = [a, b, c, (a + b + c) / 3.0]
	for sample in samples:
		var cell_x := floori(sample.x / GRID_CELL_SIZE)
		var cell_z := floori(sample.z / GRID_CELL_SIZE)
		var covered := false
		for road_triangle in grid.get(Vector2i(cell_x, cell_z), []):
			if _point_in_triangle_xz(sample, road_triangle.a, road_triangle.b, road_triangle.c):
				covered = true
				break
		if not covered:
			return false
	return true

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
