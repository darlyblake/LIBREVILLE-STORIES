extends SceneTree
## Vérifie les modèles de circulation et les châssis conduisibles du catalogue.

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var file := FileAccess.open("res://data/vehicles/vehicle_catalog.json", FileAccess.READ)
	if file == null:
		push_error("Catalogue véhicules inaccessible.")
		quit(1)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Catalogue véhicules invalide.")
		quit(1)
		return

	var test_root := Node3D.new()
	test_root.name = "VehicleFactoryTestRoot"
	get_root().add_child(test_root)

	var vehicles: Dictionary = parsed.get("vehicles", {})
	var failures: Array[String] = []
	var traffic_count := 0
	var drivable_count := 0

	for vehicle_id in vehicles.keys():
		var entry: Dictionary = vehicles[vehicle_id]
		var traffic_path := str(entry.get("traffic_model_path", ""))
		if not traffic_path.is_empty():
			var traffic := VehicleFactory.create_traffic_visual(str(vehicle_id))
			if traffic == null:
				failures.append("%s : impossible de créer le visuel de trafic" % vehicle_id)
			else:
				test_root.add_child(traffic)
				await process_frame
				if traffic.get_meta("vehicle_id", "") != vehicle_id:
					failures.append("%s : identifiant de trafic incorrect" % vehicle_id)
				traffic.queue_free()
				await process_frame
				traffic_count += 1

		var player_path := str(entry.get("player_model_path", ""))
		if not player_path.is_empty():
			var drivable := VehicleFactory.create_drivable_vehicle(str(vehicle_id))
			if drivable == null:
				failures.append("%s : impossible de créer le véhicule conduisible" % vehicle_id)
			else:
				test_root.add_child(drivable)
				await process_frame
				var visual_wheels: Array = drivable.get("_wheel_nodes")
				var physical_wheels := drivable.find_children("*", "VehicleWheel3D", true, false)
				if visual_wheels.size() < 4:
					failures.append("%s : seulement %d roues visuelles" % [vehicle_id, visual_wheels.size()])
				if physical_wheels.size() != visual_wheels.size():
					failures.append("%s : %d roues physiques pour %d roues visuelles" % [vehicle_id, physical_wheels.size(), visual_wheels.size()])
				var collision := drivable.get_node_or_null("CollisionShape3D") as CollisionShape3D
				if collision == null or collision.shape == null:
					failures.append("%s : collision du châssis absente" % vehicle_id)
				drivable.queue_free()
				await process_frame
				drivable_count += 1

	test_root.queue_free()
	if not failures.is_empty():
		for failure in failures:
			push_error(failure)
		quit(1)
		return

	print("VehicleFactory OK : %d visuels trafic, %d véhicules conduisibles avec roues/collisions." % [traffic_count, drivable_count])
	quit(0)
