extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run_tests")

func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run_tests() -> void:
	for action in ["vehicle_camera_next", "camera_look_left", "camera_look_right", "camera_look_up", "camera_look_down", "vehicle_left", "vehicle_right", "vehicle_accelerate", "vehicle_brake", "vehicle_handbrake"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var world := Node3D.new()
	root.add_child(world)
	var floor_body := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(200, 1, 200)
	collision.shape = shape
	collision.position.y = -0.5
	floor_body.add_child(collision)
	world.add_child(floor_body)
	for id in ["street-motorcycle", "scooter", "sport-motorcycle"]:
		var motorcycle := VehicleFactory.create_motorcycle(id) as VehicleController
		check(motorcycle != null, "%s : création impossible" % id)
		if motorcycle == null:
			continue
		motorcycle.position = Vector3(0, 0.85, 0)
		world.add_child(motorcycle)
		await process_frame
		for frame in range(150):
			await physics_frame
		check(motorcycle._wheel_nodes.size() == 2, "%s : deux roues visuelles attendues, obtenu %d" % [id, motorcycle._wheel_nodes.size()])
		check(motorcycle._physics_wheels.size() == 2, "%s : deux roues physiques attendues" % id)
		var contacts := 0
		for wheel in motorcycle._physics_wheels:
			if wheel.is_in_contact():
				contacts += 1
		check(contacts >= 1, "%s : aucune roue au sol" % id)
		check(motorcycle.global_transform.basis.y.dot(Vector3.UP) > 0.7, "%s : moto instable à l'arrêt" % id)
		motorcycle.player_driving = true
		var start := motorcycle.global_position.z
		Input.action_press("vehicle_accelerate")
		for frame in range(150):
			await physics_frame
		Input.action_release("vehicle_accelerate")
		check(motorcycle.global_position.z < start - 0.05, "%s : la moto n'avance pas" % id)
		motorcycle.player_driving = false
		motorcycle.queue_free()
		await process_frame

	for id in ["adventure-motorcycle", "cafe-racer", "chopper", "cruiser-motorcycle", "enduro-motorcycle", "moped", "police-motorcycle", "touring-motorcycle", "vintage-motorcycle"]:
		var motorcycle := VehicleFactory.create_motorcycle(id) as VehicleController
		check(motorcycle != null, "%s : création impossible" % id)
		if motorcycle == null:
			continue
		motorcycle.position = Vector3(0, 0.85, 0)
		world.add_child(motorcycle)
		await process_frame
		await process_frame
		check(motorcycle._wheel_nodes.size() == 2, "%s : deux roues visuelles attendues, obtenu %d" % [id, motorcycle._wheel_nodes.size()])
		check(motorcycle._physics_wheels.size() == 2, "%s : deux roues physiques attendues" % id)
		motorcycle.queue_free()
		await process_frame

	var car := VehicleFactory.create_drivable_vehicle("city_hatchback") as VehicleController
	car.position = Vector3(0, 0.85, 0)
	world.add_child(car)
	for frame in range(150):
		await physics_frame
	car.player_driving = true
	car.linear_velocity = Vector3(0, 0, -14)
	Input.action_press("vehicle_brake")
	for frame in range(15):
		await physics_frame
	check(car._tire_skid_effects.marks.size() > 0, "Freinage : aucune trace de pneu")
	check(car._brake_audio.playing, "Freinage : son de dérapage absent")
	Input.action_release("vehicle_brake")
	car.linear_velocity = Vector3(0, 0, -14)
	var previous_marks: int = car._tire_skid_effects.marks.size()
	Input.action_press("vehicle_left")
	for frame in range(15):
		await physics_frame
	check(car._tire_skid_effects.marks.size() > previous_marks, "Virage serré : aucune nouvelle trace")
	check(car._brake_audio.playing, "Virage serré : son de dérapage absent")
	Input.action_release("vehicle_left")
	car.linear_velocity = Vector3.ZERO
	for frame in range(3):
		await physics_frame
	check(not car._brake_audio.playing, "Son de dérapage actif à l'arrêt")
	car.queue_free()
	await process_frame
	world.queue_free()
	if not failures.is_empty():
		for failure in failures:
			push_error(failure)
		quit(1)
		return
	print("Motos OK : modèles, roues, équilibre et accélération.")
	quit(0)
