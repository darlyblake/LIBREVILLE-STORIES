extends SceneTree

const COLLISION_BUILDER := preload("res://game/scripts/ground_road_collision_builder.gd")
const GEOMETRY_FIXES := preload("res://game/scripts/baie_des_rois_geometry_fixes.gd")

func _initialize() -> void:
	var parked_fleet_script := load("res://game/scripts/parked_vehicle_fleet.gd")
	var traffic_manager_script := load("res://game/scripts/traffic_manager.gd")
	if COLLISION_BUILDER == null or GEOMETRY_FIXES == null or parked_fleet_script == null or traffic_manager_script == null:
		push_error("Baie des Rois : un des scripts de correction ne peut pas être chargé.")
		quit(1)
		return

	var test_root := Node3D.new()
	get_root().add_child(test_root)
	var ground := MeshInstance3D.new()
	ground.name = "Sol_OSM"
	ground.mesh = _triangle_mesh(
		Vector3(0.0, 0.0, 0.0),
		Vector3(10.0, 0.0, 0.0),
		Vector3(0.0, 0.0, 10.0)
	)
	test_root.add_child(ground)

	var road := MeshInstance3D.new()
	road.name = "Voie_OSM_Test"
	road.mesh = _triangle_mesh(
		Vector3(1.0, 0.05, 1.0),
		Vector3(3.0, 0.05, 1.0),
		Vector3(1.0, 0.05, 3.0)
	)
	test_root.add_child(road)

	print("BAIE_TEST_STAGE collision_builder_start")
	var report: Dictionary = COLLISION_BUILDER.build(test_root)
	print("BAIE_TEST_STAGE collision_builder_done %s" % str(report))
	var collision_mesh := report.get("mesh") as ArrayMesh
	if collision_mesh == null or int(report.get("filtered_ground_triangles", 0)) != 1 or int(report.get("road_footprint_triangles", 0)) != 1:
		push_error("Baie des Rois : le terrain n'a pas été découpé correctement sous la chaussée de test. Rapport : %s" % str(report))
		test_root.queue_free()
		quit(1)
		return

	print("BAIE_TEST_STAGE bridge_deck_sampling_start")
	var deck_test := MeshInstance3D.new()
	deck_test.mesh = _square_deck_mesh()
	var deck_triangles: Array[PackedVector3Array] = GEOMETRY_FIXES._build_upward_deck_triangles(deck_test)
	var deck_height := float(GEOMETRY_FIXES._sample_deck_height(1.0, 1.0, deck_triangles))
	var rail_test_mesh := _grid_rail_mesh()
	print("BAIE_TEST_STAGE bridge_rail_components_start")
	var rail_repair: Dictionary = GEOMETRY_FIXES._build_low_rail_component_offsets(
		rail_test_mesh, Transform3D.IDENTITY, Transform3D.IDENTITY, deck_triangles
	)
	var rail_offsets: Dictionary = rail_repair.get("offsets", {})
	if deck_triangles.size() != 2 or absf(deck_height) > 0.001 or rail_offsets.size() != 100 or int(rail_repair.get("components_adjusted", 0)) != 1:
		push_error("Baie des Rois : correction locale de la première lisse incorrecte. Rapport : %s" % str(rail_repair))
		deck_test.free()
		test_root.queue_free()
		quit(1)
		return
	deck_test.free()

	print("BAIE_TEST_STAGE bridge_rail_components_done %s" % str(rail_repair))
	var fleet_instance = parked_fleet_script.new()
	var markings := MeshInstance3D.new()
	markings.mesh = _rectangle_mesh(2.2, 4.72)
	print("BAIE_TEST_STAGE parking_stalls_start")
	var detected_stalls: Array = fleet_instance.call("_extract_marked_stalls", markings)
	print("BAIE_TEST_STAGE parking_stalls_done %d" % detected_stalls.size())
	if detected_stalls.size() != 1:
		push_error("Baie des Rois : détection des places peintes incorrecte (%d place(s))." % detected_stalls.size())
		test_root.queue_free()
		fleet_instance.free()
		quit(1)
		return

	print("BAIE_ROAD_GROUND_PARKING_AND_BRIDGE_TESTS_OK")
	test_root.queue_free()
	fleet_instance.free()
	quit(0)


func _triangle_mesh(a: Vector3, b: Vector3, c: Vector3) -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([a, b, c])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _square_deck_mesh() -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([
		Vector3(-1.0, 0.0, -1.0),
		Vector3(-1.0, 0.0, 11.0),
		Vector3(11.0, 0.0, 11.0),
		Vector3(11.0, 0.0, -1.0)
	])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _grid_rail_mesh() -> ArrayMesh:
	var vertices := PackedVector3Array()
	for z in range(10):
		for x in range(10):
			vertices.append(Vector3(float(x), 0.05, float(z)))
	var indices := PackedInt32Array()
	for z in range(9):
		for x in range(9):
			var base := z * 10 + x
			indices.append_array(PackedInt32Array([base, base + 1, base + 10, base + 1, base + 11, base + 10]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _rectangle_mesh(width: float, length: float) -> ArrayMesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([
		Vector3(0.0, 0.0, 0.0),
		Vector3(width, 0.0, 0.0),
		Vector3(width, 0.0, length),
		Vector3(0.0, 0.0, length)
	])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
