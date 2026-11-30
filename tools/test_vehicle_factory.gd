extends SceneTree
## Vérifie que le catalogue peut instancier tous les modèles légers de circulation.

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
				get_root().add_child(traffic)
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
				var loader := drivable.get_node_or_null("VehicleModel")
				if loader == null or str(loader.get("vehicle_id")) != str(vehicle_id):
					failures.append("%s : le chargeur GLB n'a pas reçu le bon identifiant" % vehicle_id)
				drivable.free()
				drivable_count += 1

	if not failures.is_empty():
		for failure in failures:
			push_error(failure)
		quit(1)
		return

	print("VehicleFactory OK : %d visuels trafic, %d véhicules conduisibles." % [traffic_count, drivable_count])
	quit(0)
