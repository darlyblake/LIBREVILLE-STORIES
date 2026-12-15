extends Node3D
## Remplace les silhouettes d'arbres provisoires du GLB par des arbres tropicaux
## procéduraux. Les positions et rotations existantes sont conservées : aucun arbre
## n'est inventé sur une route ou déplacé arbitrairement.
class_name TropicalVegetation

const TREE_HINTS := ["tree", "arbre", "palm", "coconut", "mango", "palmier"]
const PALM_HINTS := ["palm", "coconut", "cocotier"]
const MAX_TREES := 1800

var _root_map: Node3D


func replace_map_trees(root: Node3D) -> int:
	_root_map = root
	var candidates: Array[MeshInstance3D] = []
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		for child in node.get_children():
			pending.append(child)
		if not node is MeshInstance3D:
			continue
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		var label := mesh_node.name.to_lower()
		for hint in TREE_HINTS:
			if label.contains(hint):
				candidates.append(mesh_node)
				break

	var palm_transforms: Array[Transform3D] = []
	var broadleaf_transforms: Array[Transform3D] = []
	var occupied: Dictionary = {}
	for mesh_node in candidates:
		if palm_transforms.size() + broadleaf_transforms.size() >= MAX_TREES:
			break
		var local_transform := root.global_transform.affine_inverse() * mesh_node.global_transform
		var position := local_transform.origin
		var key := Vector2i(roundi(position.x / 1.8), roundi(position.z / 1.8))
		if occupied.has(key):
			mesh_node.visible = false
			continue
		occupied[key] = true
		var label := mesh_node.name.to_lower()
		if _contains_any(label, PALM_HINTS):
			palm_transforms.append(local_transform)
		else:
			broadleaf_transforms.append(local_transform)
		mesh_node.visible = false

	if not palm_transforms.is_empty():
		_add_tree_multimesh("Tropical_Palms", _build_palm_mesh(), palm_transforms)
	if not broadleaf_transforms.is_empty():
		_add_tree_multimesh("Tropical_Broadleaf", _build_broadleaf_mesh(), broadleaf_transforms)
	print("LIBREVILLE STORIES | arbres tropicaux remplacés : ", palm_transforms.size() + broadleaf_transforms.size(), " (palmiers ", palm_transforms.size(), ", feuillus ", broadleaf_transforms.size(), ")")
	if candidates.is_empty():
		push_warning("Végétation : aucun MeshInstance3D nommé comme un arbre/palmier dans le GLB. Aucun arbre n'a été supprimé.")
	return palm_transforms.size() + broadleaf_transforms.size()


func _contains_any(value: String, hints: Array[String]) -> bool:
	for hint in hints:
		if value.contains(hint):
			return true
	return false


func _add_tree_multimesh(node_name: String, mesh: ArrayMesh, transforms: Array[Transform3D]) -> void:
	# Sectorisation 800 m : le culling reste local, même sur une carte étendue.
	var sectors: Dictionary = {}
	for source_transform in transforms:
		var key := Vector2i(floori(source_transform.origin.x / 800.0), floori(source_transform.origin.z / 800.0))
		if not sectors.has(key):
			sectors[key] = []
		var local_transform := source_transform
		local_transform.origin -= Vector3((float(key.x) + 0.5) * 800.0, 0.0, (float(key.y) + 0.5) * 800.0)
		sectors[key].append(local_transform)

	var foliage_shader := Shader.new()
	foliage_shader.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
void vertex() {
	float height_mask = clamp(VERTEX.y / 6.0, 0.0, 1.0);
	float phase = TIME * 0.75 + dot((MODEL_MATRIX * vec4(VERTEX, 1.0)).xz, vec2(0.013, 0.017));
	float sway = sin(phase) * 0.035 + sin(phase * 1.73) * 0.018;
	VERTEX.x += sway * height_mask * height_mask;
	VERTEX.z += cos(phase * 0.83) * 0.025 * height_mask * height_mask;
}
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.92;
}
"""
	var material := ShaderMaterial.new()
	material.shader = foliage_shader

	for key in sectors.keys():
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_colors = true
		multi.mesh = mesh
		var instances: Array = sectors[key]
		multi.instance_count = instances.size()
		for index in range(instances.size()):
			multi.set_instance_transform(index, instances[index])
			var variation := 0.92 + float((index * 37) % 13) / 100.0
			multi.set_instance_color(index, Color(variation, variation, variation, 1.0))
		var instance := MultiMeshInstance3D.new()
		instance.name = "%s_%d_%d" % [node_name, key.x, key.y]
		instance.multimesh = multi
		instance.material_override = material
		instance.position = Vector3((float(key.x) + 0.5) * 800.0, 0.0, (float(key.y) + 0.5) * 800.0)
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		instance.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		_root_map.add_child(instance)
		var world_map := _root_map.get_parent()
		var streaming_manager := world_map.get_parent().get_node_or_null("WorldStreamingManager") if world_map != null and world_map.get_parent() != null else null
		if streaming_manager != null:
			streaming_manager.register_node(instance, "Vegetation", instance.position)


func _build_broadleaf_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bark := Color(0.20, 0.105, 0.055, 1.0)
	var bark_light := Color(0.31, 0.17, 0.085, 1.0)
	_add_tapered_trunk(surface, 0.0, 4.2, 0.24, 0.11, bark, bark_light)
	# Couronne irrégulière : plusieurs masses de feuilles pour éviter la sphère parfaite.
	var greens: Array[Color] = [
		Color(0.075, 0.22, 0.075, 1.0),
		Color(0.10, 0.29, 0.085, 1.0),
		Color(0.16, 0.34, 0.095, 1.0),
		Color(0.21, 0.39, 0.12, 1.0),
		Color(0.08, 0.26, 0.11, 1.0)
	]
	var clusters := [
		[Vector3(0.0, 4.45, 0.0), Vector3(1.45, 1.05, 1.25)],
		[Vector3(-0.92, 4.05, 0.12), Vector3(1.05, 0.85, 1.1)],
		[Vector3(0.88, 4.10, -0.18), Vector3(1.12, 0.92, 1.0)],
		[Vector3(0.12, 4.08, 0.92), Vector3(1.05, 0.82, 0.95)],
		[Vector3(-0.18, 4.18, -0.92), Vector3(1.12, 0.9, 0.92)],
		[Vector3(0.05, 5.02, 0.05), Vector3(0.98, 0.82, 0.92)]
	]
	for index in range(clusters.size()):
		_add_ellipsoid(surface, clusters[index][0], clusters[index][1], greens[index % greens.size()])
	surface.generate_normals()
	return surface.commit()


func _build_palm_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_tapered_trunk(surface, 0.0, 6.0, 0.22, 0.105, Color(0.28, 0.16, 0.085, 1.0), Color(0.42, 0.25, 0.12, 1.0))
	# Couronne de palmes longues et arquées, chaque palme est segmentée et effilée.
	for frond in range(9):
		var angle := TAU * float(frond) / 9.0
		var direction := Vector3(cos(angle), 0.0, sin(angle))
		var side := Vector3(-direction.z, 0.0, direction.x)
		var previous := Vector3(0.0, 6.0, 0.0)
		for segment in range(1, 8):
			var t := float(segment) / 7.0
			var distance := 2.55 * t
			var height := 6.0 + 0.42 * sin(t * PI) - 1.08 * t * t
			var center := direction * distance + Vector3.UP * height
			var width := 0.19 * (1.0 - t) + 0.018
			var next_t := minf(1.0, t + 0.13)
			var next_center := direction * (2.55 * next_t) + Vector3.UP * (6.0 + 0.42 * sin(next_t * PI) - 1.08 * next_t * next_t)
			var color := Color(0.055 + 0.035 * t, 0.24 + 0.13 * t, 0.075, 1.0)
			_add_triangle(surface, previous - side * width, center, previous + side * width, color.darkened(0.12), color, color.darkened(0.08))
			_add_triangle(surface, previous + side * width, center, next_center, color.darkened(0.08), color.lightened(0.12), color)
			previous = center
	surface.generate_normals()
	return surface.commit()


func _add_tapered_trunk(surface: SurfaceTool, base_y: float, height: float, radius_bottom: float, radius_top: float, dark: Color, light: Color) -> void:
	const SIDES := 9
	for side in range(SIDES):
		var a0 := TAU * float(side) / SIDES
		var a1 := TAU * float(side + 1) / SIDES
		var p0 := Vector3(cos(a0) * radius_bottom, base_y, sin(a0) * radius_bottom)
		var p1 := Vector3(cos(a1) * radius_bottom, base_y, sin(a1) * radius_bottom)
		var p2 := Vector3(cos(a1) * radius_top, base_y + height, sin(a1) * radius_top)
		var p3 := Vector3(cos(a0) * radius_top, base_y + height, sin(a0) * radius_top)
		var color := light if side % 3 == 0 else dark
		_add_triangle(surface, p0, p2, p1, dark, color, dark)
		_add_triangle(surface, p0, p3, p2, dark, light, color)


func _add_ellipsoid(surface: SurfaceTool, center: Vector3, scale: Vector3, color: Color) -> void:
	const LAT := 7
	const LON := 12
	for lat in range(LAT):
		var theta0 := PI * float(lat) / LAT
		var theta1 := PI * float(lat + 1) / LAT
		for lon in range(LON):
			var phi0 := TAU * float(lon) / LON
			var phi1 := TAU * float(lon + 1) / LON
			var p00 := center + Vector3(sin(theta0) * cos(phi0) * scale.x, cos(theta0) * scale.y, sin(theta0) * sin(phi0) * scale.z)
			var p01 := center + Vector3(sin(theta0) * cos(phi1) * scale.x, cos(theta0) * scale.y, sin(theta0) * sin(phi1) * scale.z)
			var p10 := center + Vector3(sin(theta1) * cos(phi0) * scale.x, cos(theta1) * scale.y, sin(theta1) * sin(phi0) * scale.z)
			var p11 := center + Vector3(sin(theta1) * cos(phi1) * scale.x, cos(theta1) * scale.y, sin(theta1) * sin(phi1) * scale.z)
			var shade := color.darkened(0.10) if (lon + lat) % 4 == 0 else color
			_add_triangle(surface, p00, p10, p11, shade, color, color.lightened(0.08))
			_add_triangle(surface, p00, p11, p01, shade, color.lightened(0.08), color)


func _add_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	surface.set_color(ca)
	surface.add_vertex(a)
	surface.set_color(cb)
	surface.add_vertex(b)
	surface.set_color(cc)
	surface.add_vertex(c)
