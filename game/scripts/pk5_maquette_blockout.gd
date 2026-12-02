extends Node3D
## Blockout 3D autonome de l'échangeur du PK5.
## Géométrie de lecture uniquement : les coordonnées sont schématiques, non géoréférencées.
## Les axes et bretelles restent des meshes séparés pour faciliter les corrections.

const ROAD_YELLOW := Color(0.20, 0.22, 0.23)
const ROAD_UPPER := Color(0.24, 0.26, 0.28)
const ROAD_LOWER := Color(0.18, 0.20, 0.22)
const RAMP_COLOR := Color(0.28, 0.29, 0.28)
const LAND_COLOR := Color(0.30, 0.39, 0.24)
const EARTH_COLOR := Color(0.43, 0.31, 0.20)

func _ready() -> void:
	_build_ground()
	_build_earth_islands()
	# L'axe PK0-PK12 est continu et reste au-dessus du corridor bas.
	_add_road("AXE SUPERIEUR PK0 → PK12", [
		Vector3(-82, 8.0, -5), Vector3(-45, 8.0, -5),
		Vector3(0, 8.0, -5), Vector3(45, 8.0, -5), Vector3(82, 8.0, -5)
	], 12.0, ROAD_UPPER, Vector3(0, 4, -14))
	# Deux chaussées basses opposées : deux rubans distincts, même niveau.
	_add_road("BAS — AWENDJE → AKANDA / AEROPORT", [
		Vector3(-82, 0.25, 12), Vector3(-40, 0.25, 12),
		Vector3(0, 0.25, 12), Vector3(40, 0.25, 12), Vector3(82, 0.25, 12)
	], 7.0, ROAD_LOWER, Vector3(-48, 1.0, 20))
	_add_road("BAS — AKANDA / AEROPORT → AWENDJE", [
		Vector3(82, 0.25, 23), Vector3(40, 0.25, 23),
		Vector3(0, 0.25, 23), Vector3(-40, 0.25, 23), Vector3(-82, 0.25, 23)
	], 7.0, ROAD_LOWER, Vector3(48, 1.0, 31))
	# Bretelles latérales de principe. Leurs rayons et raccordements exacts
	# seront ajustés à partir de la photo et des corrections de l'utilisateur.
	_add_road("BRETELLE COURBE — MONTEE / RACCORDEMENT", [
		Vector3(-72, 0.35, 12), Vector3(-62, 1.0, 3),
		Vector3(-53, 3.0, -8), Vector3(-38, 6.0, -17),
		Vector3(-18, 8.0, -18)
	], 6.0, RAMP_COLOR, Vector3(-51, 4.5, -27))
	_add_road("BRETELLE COURBE — DESCENTE / RACCORDEMENT", [
		Vector3(18, 8.0, -18), Vector3(39, 6.0, -17),
		Vector3(55, 3.0, -8), Vector3(66, 1.0, 4),
		Vector3(76, 0.35, 23)
	], 6.0, RAMP_COLOR, Vector3(56, 4.5, -27))
	_add_road("BRETELLE LATERALE — MOUVEMENT A CONFIRMER", [
		Vector3(-78, 0.35, 23), Vector3(-66, 0.8, 36),
		Vector3(-48, 2.4, 43), Vector3(-25, 5.2, 40),
		Vector3(-10, 8.0, 25)
	], 5.5, RAMP_COLOR, Vector3(-47, 3.0, 51))
	_add_road("BRETELLE LATERALE — MOUVEMENT A CONFIRMER", [
		Vector3(10, 8.0, 25), Vector3(28, 5.2, 40),
		Vector3(50, 2.4, 43), Vector3(68, 0.8, 36),
		Vector3(80, 0.35, 23)
	], 5.5, RAMP_COLOR, Vector3(49, 3.0, 51))
	_add_label("VUE DE PRINCIPE — PAS A L'ECHELLE", Vector3(0, 14, -48), 2.0)
	_add_label("ESPACES DE TERRE / TALUS A CONSERVER — SANS BATIMENTS", Vector3(0, 0.5, 55), 1.1)
	_add_light()

func _build_ground() -> void:
	var ground := MeshInstance3D.new()
	ground.name = "Sol_de_reference"
	var plane := PlaneMesh.new()
	plane.size = Vector2(210, 145)
	ground.mesh = plane
	ground.position = Vector3(0, -0.25, 0)
	ground.material_override = _material(LAND_COLOR)
	add_child(ground)

func _build_earth_islands() -> void:
	# Les grands espaces centraux restent ouverts : aucun volume de bâtiment.
	_add_land_patch("Ilot_de_terre_central", Vector3(-25, 0.02, 8), Vector3(35, 0.15, 23), EARTH_COLOR)
	_add_land_patch("Espace_ouvert_est", Vector3(48, 0.02, -1), Vector3(24, 0.12, 19), LAND_COLOR)
	_add_land_patch("Espace_ouvert_ouest", Vector3(-56, 0.02, -2), Vector3(22, 0.12, 18), LAND_COLOR)

func _add_land_patch(node_name: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.position = pos
	mesh_instance.material_override = _material(color)
	add_child(mesh_instance)

func _add_road(label: String, points: Array[Vector3], width: float, color: Color, label_pos: Vector3) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label.replace(" ", "_").replace("/", "_")
	mesh_instance.mesh = _ribbon_mesh(points, width)
	mesh_instance.material_override = _material(color)
	add_child(mesh_instance)
	_add_label(label, label_pos, 1.0)

func _ribbon_mesh(points: Array[Vector3], width: float) -> ArrayMesh:
	var smooth_points := _smooth_path(points, 8)
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	for i in range(smooth_points.size()):
		var tangent: Vector3
		if i == 0:
			tangent = (smooth_points[1] - smooth_points[0]).normalized()
		elif i == smooth_points.size() - 1:
			tangent = (smooth_points[i] - smooth_points[i - 1]).normalized()
		else:
			tangent = (smooth_points[i + 1] - smooth_points[i - 1]).normalized()
		var side := Vector3(-tangent.z, 0.0, tangent.x).normalized() * width * 0.5
		vertices.append(smooth_points[i] - side)
		vertices.append(smooth_points[i] + side)
		normals.append(Vector3.UP)
		normals.append(Vector3.UP)
	for i in range(smooth_points.size() - 1):
		var a := i * 2
		indices.append_array(PackedInt32Array([a, a + 2, a + 1, a + 1, a + 2, a + 3]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _smooth_path(points: Array[Vector3], subdivisions: int) -> Array[Vector3]:
	var result: Array[Vector3] = []
	if points.size() < 3:
		return points
	for i in range(points.size() - 1):
		var p0: Vector3 = points[maxi(i - 1, 0)]
		var p1: Vector3 = points[i]
		var p2: Vector3 = points[i + 1]
		var p3: Vector3 = points[mini(i + 2, points.size() - 1)]
		for step in range(subdivisions):
			var t := float(step) / float(subdivisions)
			var t2 := t * t
			var t3 := t2 * t
			var point := 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
			result.append(point)
	result.append(points[points.size() - 1])
	return result

func _add_label(text_value: String, pos: Vector3, font_size: float) -> void:
	var label := Label3D.new()
	label.text = text_value
	label.position = pos
	label.font_size = int(32.0 * font_size)
	label.pixel_size = 0.012
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.modulate = Color(1.0, 0.95, 0.75)
	add_child(label)

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.95
	return mat

func _add_light() -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48, -28, 0)
	light.light_energy = 1.2
	add_child(light)
