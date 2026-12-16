extends SceneTree

const COLLISION_BUILDER := preload("res://game/scripts/ground_road_collision_builder.gd")

func _initialize() -> void:
	var parked_fleet_script := load("res://game/scripts/parked_vehicle_fleet.gd")
	var traffic_manager_script := load("res://game/scripts/traffic_manager.gd")
	if COLLISION_BUILDER == null or parked_fleet_script == null or traffic_manager_script == null:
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

	var report: Dictionary = COLLISION_BUILDER.build(test_root)
	var collision_mesh := report.get("mesh") as ArrayMesh
	if collision_mesh == null or int(report.get("filtered_ground_triangles", 0)) != 1 or int(report.get("road_footprint_triangles", 0)) != 1:
		push_error("Baie des Rois : le terrain n'a pas été découpé correctement sous la chaussée de test. Rapport : %s" % str(report))
		test_root.queue_free()
		quit(1)
		return

	var fleet_instance = parked_fleet_script.new()
	var markings := MeshInstance3D.new()
	markings.mesh = _rectangle_mesh(2.2, 4.72)
	var detected_stalls: Array = fleet_instance.call("_extract_marked_stalls", markings)
	if detected_stalls.size() != 1:
		push_error("Baie des Rois : détection des places peintes incorrecte (%d place(s))." % detected_stalls.size())
		test_root.queue_free()
		fleet_instance.free()
		quit(1)
		return

	print("BAIE_ROAD_GROUND_COLLISION_AND_PARKING_TESTS_OK")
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
