extends Node3D
class_name GrassGenerator
## Générateur d'herbe 3D légère pour les parcelles herbeuses OSM.
## Les touffes sont de vrais petits rubans triangulés, regroupés dans un MultiMesh
## pour limiter les draw calls sur les configurations modestes.

const MAX_GRASS_CLUMPS := 100000
const MAX_CLUMPS_PER_PATCH := 20000
const DENSITY_PER_SQUARE_METER := 24.0
const MIN_BLADE_SPACING := 0.10

var _transforms: Array[Transform3D] = []
var _colors: Array[Color] = []
var _built := false
var _grass_cells: Dictionary = {}
var _grass_materials: Array[ShaderMaterial] = []
const GRASS_CELL_SIZE := 1.5
const MAX_GRASS_CELLS := 50000


func add_patch(points: PackedVector2Array, osm_id: int, relief_center: Vector2, relief_radius: float, kind: String, ground_sampler: Callable = Callable(), road_exclusion: Callable = Callable()) -> void:
	if _built or points.size() < 3 or _transforms.size() >= MAX_GRASS_CLUMPS:
		return

	var min_x := points[0].x
	var max_x := points[0].x
	var min_z := points[0].y
	var max_z := points[0].y
	var twice_area := 0.0
	for i in range(points.size()):
		var a := points[i]
		var b := points[(i + 1) % points.size()]
		min_x = minf(min_x, a.x)
		max_x = maxf(max_x, a.x)
		min_z = minf(min_z, a.y)
		max_z = maxf(max_z, a.y)
		twice_area += a.x * b.y - b.x * a.y

	var area := absf(twice_area) * 0.5
	if area < 12.0:
		return

	var remaining := MAX_GRASS_CLUMPS - _transforms.size()
	var target := mini(ceili(area * DENSITY_PER_SQUARE_METER), MAX_CLUMPS_PER_PATCH)
	target = mini(target, remaining)
	if target <= 0:
		return

	var rng := RandomNumberGenerator.new()
	rng.seed = abs(osm_id) * 7919 + 20261118
	var min_spacing_sq := MIN_BLADE_SPACING * MIN_BLADE_SPACING
	var added := 0
	var attempts := 0
	var patch_positions: Array[Vector2] = []
	while added < target and attempts < target * 28:
		attempts += 1
		var candidate := Vector2(rng.randf_range(min_x, max_x), rng.randf_range(min_z, max_z))
		if not Geometry2D.is_point_in_polygon(candidate, points):
			continue
		if road_exclusion.is_valid() and bool(road_exclusion.call(candidate, 1.8)):
			continue

		var crowded := false
		for previous in patch_positions:
			if candidate.distance_squared_to(previous) < min_spacing_sq:
				crowded = true
				break
		if crowded:
			continue

		patch_positions.append(candidate)
		var ground_y := float(ground_sampler.call(candidate.x, candidate.y)) if ground_sampler.is_valid() else _relief_height(candidate, relief_center, relief_radius, kind)
		var height := rng.randf_range(0.24, 0.48)
		var width := rng.randf_range(0.72, 1.24)
		var yaw := rng.randf_range(0.0, TAU)
		var scale := Vector3(width, height / 0.36, width)
		var basis := Basis(Vector3.UP, yaw).scaled(scale)
		_transforms.append(Transform3D(basis, Vector3(candidate.x, ground_y + 0.008, candidate.y)))
		_colors.append(_grass_palette_color(rng))
		added += 1


## Distribue des touffes uniquement sur les triangles d'une surface réellement herbeuse.
## Les positions sont converties dans l'espace local du générateur.
func add_mesh_surface(mesh_instance: MeshInstance3D, surface_index: int) -> void:
	if _built or _transforms.size() >= MAX_GRASS_CLUMPS or mesh_instance == null or mesh_instance.mesh == null:
		return
	if surface_index < 0 or surface_index >= mesh_instance.mesh.get_surface_count():
		return
	var arrays: Array = mesh_instance.mesh.surface_get_arrays(surface_index)
	if arrays.is_empty():
		return
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if vertices.size() < 3:
		return
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var local_to_generator := global_transform.affine_inverse() * mesh_instance.global_transform
	var triangles: Array[Dictionary] = []
	var total_area := 0.0
	var triangle_count := indices.size() / 3 if not indices.is_empty() else vertices.size() / 3
	for tri in range(triangle_count):
		var ia := indices[tri * 3] if not indices.is_empty() else tri * 3
		var ib := indices[tri * 3 + 1] if not indices.is_empty() else tri * 3 + 1
		var ic := indices[tri * 3 + 2] if not indices.is_empty() else tri * 3 + 2
		if ia >= vertices.size() or ib >= vertices.size() or ic >= vertices.size():
			continue
		var a: Vector3 = local_to_generator * vertices[ia]
		var b: Vector3 = local_to_generator * vertices[ib]
		var c: Vector3 = local_to_generator * vertices[ic]
		var normal := (b - a).cross(c - a).normalized()
		if normal.y < 0.58:
			continue
		var area := (b - a).cross(c - a).length() * 0.5
		if area < 0.02:
			continue
		total_area += area
		triangles.append({"a": a, "b": b, "c": c, "area": total_area})
		_register_grass_triangle_cells(a, b, c)
	if triangles.is_empty():
		return
	var remaining := MAX_GRASS_CLUMPS - _transforms.size()
	var target := mini(remaining, mini(MAX_CLUMPS_PER_PATCH, ceili(total_area * DENSITY_PER_SQUARE_METER)))
	if target <= 0:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = mesh_instance.get_instance_id() * 7919 + surface_index * 104729
	for i in range(target):
		var pick := rng.randf() * total_area
		var selected: Dictionary = triangles.back()
		for triangle in triangles:
			if pick <= float(triangle.area):
				selected = triangle
				break
		var a: Vector3 = selected.a
		var b: Vector3 = selected.b
		var c: Vector3 = selected.c
		var r1 := sqrt(rng.randf())
		var r2 := rng.randf()
		var point := (1.0 - r1) * a + r1 * (1.0 - r2) * b + r1 * r2 * c
		var yaw := rng.randf_range(0.0, TAU)
		var height := rng.randf_range(0.22, 0.46)
		var width := rng.randf_range(0.72, 1.24)
		var basis := Basis(Vector3.UP, yaw).scaled(Vector3(width, height / 0.36, width))
		_transforms.append(Transform3D(basis, point + Vector3.UP * 0.008))
		_colors.append(_grass_palette_color(rng))


func _process(_delta: float) -> void:
	if _transforms.is_empty():
		return
	var points := PackedVector4Array()
	var player := get_tree().get_first_node_in_group("player")
	if player is Node3D:
		var p: Vector3 = (player as Node3D).global_position
		points.append(Vector4(p.x, p.y, p.z, 0.72))
	var vehicle := get_tree().get_first_node_in_group("player_vehicle")
	if vehicle is Node3D and vehicle.get("player_driving") == true:
		var v := vehicle as Node3D
		var forward := -v.global_transform.basis.z
		var right := v.global_transform.basis.x
		for offset in [
			-right * 0.82 - forward * 1.25,
			right * 0.82 - forward * 1.25,
			-right * 0.82 + forward * 1.25,
			right * 0.82 + forward * 1.25
		]:
			var p: Vector3 = v.global_position + offset
			points.append(Vector4(p.x, p.y, p.z, 1.0))
	for material in _grass_materials:
		if is_instance_valid(material):
			material.set_shader_parameter("interaction_points", points)
			material.set_shader_parameter("interaction_count", mini(points.size(), 8))


func _register_grass_triangle_cells(a: Vector3, b: Vector3, c: Vector3) -> void:
	if _grass_cells.size() >= MAX_GRASS_CELLS:
		return
	var polygon := PackedVector2Array([
		Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(c.x, c.z)
	])
	var min_x := minf(a.x, minf(b.x, c.x))
	var max_x := maxf(a.x, maxf(b.x, c.x))
	var min_z := minf(a.z, minf(b.z, c.z))
	var max_z := maxf(a.z, maxf(b.z, c.z))
	var first_x := floori(min_x / GRASS_CELL_SIZE)
	var last_x := floori(max_x / GRASS_CELL_SIZE)
	var first_z := floori(min_z / GRASS_CELL_SIZE)
	var last_z := floori(max_z / GRASS_CELL_SIZE)
	if (last_x - first_x + 1) * (last_z - first_z + 1) > 2500:
		return
	for x in range(first_x, last_x + 1):
		for z in range(first_z, last_z + 1):
			if _grass_cells.size() >= MAX_GRASS_CELLS:
				return
			var center := Vector2((float(x) + 0.5) * GRASS_CELL_SIZE, (float(z) + 0.5) * GRASS_CELL_SIZE)
			if Geometry2D.is_point_in_polygon(center, polygon):
				_grass_cells[Vector2i(x, z)] = true


func is_position_on_grass(world_position: Vector3) -> bool:
	var local_position := to_local(world_position)
	var key := Vector2i(
		floori(local_position.x / GRASS_CELL_SIZE),
		floori(local_position.z / GRASS_CELL_SIZE)
	)
	return _grass_cells.has(key)


func build() -> void:
	if _built:
		return
	_built = true
	if _transforms.is_empty():
		return

	var grass_mesh := _create_blade_cluster_mesh()
	var grass_shader := Shader.new()
	grass_shader.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec2 wind_direction = vec2(-0.707, 0.707);
uniform float wind_strength = 0.15;
uniform float gust_strength = 0.0;
uniform float wind_speed = 3.0;
uniform vec4 interaction_points[8];
uniform int interaction_count = 0;
void vertex() {
	float height_mask = clamp(VERTEX.y / 0.36, 0.0, 1.0);
	vec3 world_position = (MODEL_MATRIX * INSTANCE_TRANSFORM * vec4(VERTEX, 1.0)).xyz;
	float phase = TIME * (1.0 + wind_speed * 0.12) + dot(world_position.xz, wind_direction) * 0.035;
	float flutter = sin(phase) * 0.025 + sin(phase * 2.3) * gust_strength * 0.035;
	vec2 wind_bend = wind_direction * (wind_strength * 0.16 + gust_strength * 0.10) * height_mask * height_mask;
	vec2 contact_bend = vec2(0.0);
	for (int i = 0; i < 8; i++) {
		if (i < interaction_count) {
			vec2 away = world_position.xz - interaction_points[i].xz;
			float distance_to_contact = length(away);
			float radius = interaction_points[i].w;
			float influence = 1.0 - smoothstep(radius * 0.25, radius, distance_to_contact);
			if (distance_to_contact > 0.001) {
				contact_bend += normalize(away) * influence * 0.34;
			}
		}
	}
	VERTEX.xz += wind_bend + wind_direction * flutter * height_mask + contact_bend * height_mask * height_mask;
}
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 1.0;
}
"""
	var grass_material := ShaderMaterial.new()
	grass_material.shader = grass_shader
	_grass_materials.append(grass_material)
	grass_material.set_shader_parameter("wind_direction", Vector2(-0.707, 0.707))
	grass_material.set_shader_parameter("wind_strength", 0.15)
	grass_material.set_shader_parameter("gust_strength", 0.0)
	grass_material.set_shader_parameter("wind_speed", 3.0)
	add_to_group("wind_affected")

	# Des MultiMeshes indépendants par secteur évitent un unique volume d'herbe
	# qui englobe toute la carte et reste considéré visible en permanence.
	var sectors: Dictionary = {}
	for index in range(_transforms.size()):
		var origin := _transforms[index].origin
		var key := Vector2i(floori(origin.x / 800.0), floori(origin.z / 800.0))
		if not sectors.has(key):
			sectors[key] = []
		sectors[key].append(index)
	for key in sectors.keys():
		var tile_origin := Vector3((float(key.x) + 0.5) * 800.0, 0.0, (float(key.y) + 0.5) * 800.0)
		var indices: Array = sectors[key]
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.use_colors = true
		multimesh.mesh = grass_mesh
		multimesh.instance_count = indices.size()
		for local_index in range(indices.size()):
			var source_index: int = indices[local_index]
			var local_transform: Transform3D = _transforms[source_index]
			local_transform.origin -= tile_origin
			multimesh.set_instance_transform(local_index, local_transform)
			multimesh.set_instance_color(local_index, _colors[source_index])
		var instance := MultiMeshInstance3D.new()
		instance.name = "Grass_Sector_%d_%d" % [key.x, key.y]
		instance.multimesh = multimesh
		instance.position = tile_origin
		instance.material_override = grass_material
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		instance.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(instance)
		# Même grille de 800 m que les routes, bâtiments et autres couches.
		# Le gestionnaire masque le MultiMesh et coupe ses éventuelles collisions
		# avec le secteur lorsqu'il sort du rayon actif.
		var world_map := get_parent()
		var streaming_manager := world_map.get_parent().get_node_or_null("WorldStreamingManager") if world_map != null and world_map.get_parent() != null else null
		if streaming_manager != null:
			streaming_manager.register_node(instance, "Vegetation", tile_origin)
	print("LIBREVILLE STORIES | touffes d'herbe réparties en %d secteurs de 800 m (%d touffes)" % [sectors.size(), _transforms.size()])


func _create_blade_cluster_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Touffe de 5 lames courbes, avec base large, nervure et pointe fine.
	for blade_index in range(8):
		var angle := TAU * float(blade_index) / 8.0 + float(blade_index % 3) * 0.13
		var direction := Vector3(cos(angle), 0.0, sin(angle))
		var side := Vector3(-direction.z, 0.0, direction.x)
		var height: float = [0.28, 0.36, 0.45, 0.33, 0.41, 0.49, 0.31, 0.39][blade_index]
		var lean := 0.075 + float(blade_index % 3) * 0.022
		var half_width := 0.030 + float(blade_index % 2) * 0.009
		var base := Vector3.ZERO
		var p1: Vector3 = direction * (lean * 0.18) + Vector3.UP * (height * 0.34)
		var p2: Vector3 = direction * (lean * 0.62) + Vector3.UP * (height * 0.72)
		var tip: Vector3 = direction * lean + Vector3.UP * height
		var base_left := base - side * half_width
		var base_right := base + side * half_width
		var mid_left: Vector3 = p1 - side * half_width * 0.68
		var mid_right: Vector3 = p1 + side * half_width * 0.68
		var upper_left: Vector3 = p2 - side * half_width * 0.34
		var upper_right: Vector3 = p2 + side * half_width * 0.34
		var dark := Color(0.025, 0.095, 0.018, 1.0)
		var middle := Color(0.075, 0.27, 0.035, 1.0)
		var sunlit := Color(0.16, 0.43, 0.055, 1.0)
		_add_triangle(surface, base_left, mid_left, mid_right, dark, middle, middle)
		_add_triangle(surface, base_left, mid_right, base_right, dark, middle, dark)
		_add_triangle(surface, mid_left, upper_left, upper_right, middle, sunlit, middle)
		_add_triangle(surface, mid_left, upper_right, mid_right, middle, middle, middle)
		_add_triangle(surface, upper_left, tip, upper_right, sunlit, sunlit, middle)
		var vein_left: Vector3 = p1 - side * 0.0025
		var vein_right: Vector3 = p1 + side * 0.0025
		_add_triangle(surface, vein_left, tip, vein_right, middle, Color(0.24, 0.48, 0.075, 1.0), middle)
	surface.generate_normals()
	var mesh := surface.commit()
	return mesh if mesh != null else ArrayMesh.new()


func _add_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color_a: Color, color_b: Color, color_c: Color) -> void:
	surface.set_color(color_a)
	surface.add_vertex(a)
	surface.set_color(color_b)
	surface.add_vertex(b)
	surface.set_color(color_c)
	surface.add_vertex(c)


func _grass_palette_color(rng: RandomNumberGenerator) -> Color:
	# Palette tropicale saturée : vert naturel, sans dominante jaune pâle.
	var palette: Array[Color] = [
		Color(0.54, 0.78, 0.34),
		Color(0.48, 0.72, 0.27),
		Color(0.62, 0.82, 0.38),
		Color(0.40, 0.66, 0.22),
		Color(0.58, 0.76, 0.31),
		Color(0.36, 0.61, 0.19)
	]
	return palette[rng.randi_range(0, palette.size() - 1)]


func _relief_height(point: Vector2, center: Vector2, radius: float, kind: String) -> float:
	var max_height := 0.65 if kind == "green_space" else 0.38
	var normalized_distance := clampf(point.distance_to(center) / maxf(radius, 1.0), 0.0, 1.0)
	var mound := pow(1.0 - normalized_distance, 1.45)
	var broad := sin(point.x * 0.075 + center.y * 0.031) * cos(point.y * 0.082 - center.x * 0.027)
	var fine := sin(point.x * 0.19 + point.y * 0.13) * 0.35
	var variation := (broad * 0.045 + fine * 0.018) * mound
	return maxf(0.012, 0.035 + max_height * mound + variation)


func set_wind(direction: Vector3, speed_mps: float, gust_mps: float) -> void:
	var horizontal := Vector2(direction.x, direction.z).normalized()
	# Les instances sont déplacées dans les conteneurs de streaming après leur création :
	# conserver les matériaux ici évite de perdre le contrôle du vent et des contacts.
	for material in _grass_materials:
		if not is_instance_valid(material):
			continue
		material.set_shader_parameter("wind_direction", horizontal)
		var steady_speed := maxf(0.0, speed_mps - gust_mps)
		material.set_shader_parameter("wind_strength", clampf(steady_speed / 20.0, 0.0, 1.0))
		material.set_shader_parameter("gust_strength", clampf(gust_mps / 20.0, 0.0, 1.0))
		material.set_shader_parameter("wind_speed", clampf(speed_mps, 0.0, 20.0))
