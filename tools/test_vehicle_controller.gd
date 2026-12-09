extends SceneTree

const Controller = preload("res://game/scripts/vehicle_controller.gd")
const Profiles = preload("res://game/scripts/vehicles/vehicle_profile_database.gd")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run_tests")

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _run_tests() -> void:
	var world := Node3D.new()
	get_root().add_child(world)
	var floor_body := StaticBody3D.new()
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(200.0, 1.0, 200.0)
	floor_collision.shape = floor_shape
	floor_collision.position.y = -0.5
	floor_body.add_child(floor_collision)
	world.add_child(floor_body)

	var profile_file := FileAccess.open("res://data/vehicles/vehicle_profiles.json", FileAccess.READ)
	var profile_data: Dictionary = JSON.parse_string(profile_file.get_as_text())
	var profiles: Dictionary = profile_data["vehicles"]
	for profile_id in profiles:
		var vehicle = Controller.new()
		vehicle.vehicle_profile_id = profile_id
		vehicle.vehicle_model_path = ^"MissingModel"
		vehicle.position = Vector3(0.0, 1.0, 0.0)
		vehicle.set_physics_process(false)
		var chassis := CollisionShape3D.new()
		var chassis_shape := BoxShape3D.new()
		chassis_shape.size = Vector3(1.4, 0.5, 2.4)
		chassis.shape = chassis_shape
		vehicle.add_child(chassis)
		for wheel_pos in [Vector3(-0.75, -0.1, -1.0), Vector3(0.75, -0.1, -1.0), Vector3(-0.75, -0.1, 1.0), Vector3(0.75, -0.1, 1.0)]:
			var wheel := VehicleWheel3D.new()
			wheel.position = wheel_pos
			vehicle.add_child(wheel)
		world.add_child(vehicle)
		await process_frame
		await physics_frame
		await physics_frame
		vehicle.set_physics_process(false)
		var profile: Dictionary = profiles[profile_id]
		for wheel_pos in [Vector3(-0.75, -0.1, -1.0), Vector3(0.75, -0.1, -1.0), Vector3(-0.75, -0.1, 1.0), Vector3(0.75, -0.1, 1.0)]:
			var visual := Node3D.new()
			vehicle.add_child(visual)
			vehicle._wheel_nodes.append(visual)
			vehicle._wheel_base_basis.append(Basis.IDENTITY)
			vehicle._wheel_local_positions.append(wheel_pos)
			vehicle._wheel_visual_radii.append(float(profile["wheel_radius_m"]))
		vehicle._classify_wheels()
		vehicle._steering_angle = 0.3
		vehicle._update_wheel_animation()
		_check((-vehicle._wheel_nodes[0].basis.z).x < 0.0, "%s : roue avant gauche visuellement inversée" % profile_id)
		_check(absf(vehicle._ackermann_angle(true, vehicle.front_track)) > absf(vehicle._ackermann_angle(false, vehicle.front_track)), "%s : géométrie Ackermann inversée" % profile_id)
		vehicle._steering_angle = -0.3
		vehicle._update_wheel_animation()
		_check((-vehicle._wheel_nodes[1].basis.z).x > 0.0, "%s : roue avant droite visuellement inversée" % profile_id)
		vehicle._smoothed_throttle = 0.0
		var early_throttle: float = vehicle._update_throttle(1.0, 0.1)
		var later_throttle: float = vehicle._update_throttle(1.0, 0.5)
		_check(early_throttle > 0.0 and later_throttle > early_throttle and later_throttle < 1.0, "%s : accélération non progressive" % profile_id)
		vehicle._smoothed_throttle = 0.0
		vehicle._configure_physics_wheels()
		await process_frame
		await physics_frame
		var wheels: Array = vehicle.get("_physics_wheels")
		_check(wheels.size() == 4, "%s : quatre roues attendues" % profile_id)
		var light_model := Node3D.new()
		var body_mesh := MeshInstance3D.new()
		var box_mesh := BoxMesh.new()
		box_mesh.size = Vector3(2.0, 1.5, 4.0)
		body_mesh.mesh = box_mesh
		light_model.add_child(body_mesh)
		vehicle.add_child(light_model)
		vehicle._setup_brake_lights(light_model)
		vehicle.player_driving = true
		vehicle.current_speed = 2.0
		vehicle._update_brake_lights(1.0, 2.0, 1.0 / 60.0)
		_check(vehicle._headlights.size() == 2 and vehicle._headlights[0].light_energy > 0.0, "%s : phares éteints" % profile_id)
		_check(vehicle._brake_lights.size() == 2 and vehicle._brake_lights[0].light_energy > 2.0, "%s : feux de freinage éteints" % profile_id)
		_check(vehicle._headlamp_materials.size() == 2 and vehicle._headlamp_materials[0].emission_energy_multiplier > 0.0, "%s : optiques avant invisibles" % profile_id)
		vehicle.player_driving = false
		vehicle._update_brake_lights(0.0, 0.0, 1.0 / 60.0)
		_check(vehicle._headlights[0].light_energy == 0.0 and vehicle._brake_lights[0].light_energy == 0.0, "%s : feux actifs après sortie" % profile_id)
		light_model.queue_free()
		for wheel in wheels:
			var front: bool = wheel.position.z < 0.0
			var drive: int = int(profile["drive_axle"])
			var should_drive: bool = drive == 2 or (drive == 0 and front) or (drive == 1 and not front)
			_check(wheel.use_as_traction == should_drive, "%s : essieu moteur incorrect" % profile_id)

		vehicle.linear_velocity = Vector3.ZERO
		vehicle._update_longitudinal_speed(1.0, 0.0, 1.0 / 60.0)
		_check(vehicle.engine_force < 0.0 and vehicle.brake == 0.0, "%s : accélération avant incorrecte" % profile_id)
		vehicle.linear_velocity = Vector3(0.0, 0.0, 2.0)
		vehicle._update_longitudinal_speed(0.0, 1.0, 1.0 / 60.0)
		_check(vehicle.engine_force > 0.0 and vehicle.brake == 0.0, "%s : marche arrière interrompue" % profile_id)
		vehicle.linear_velocity = Vector3(0.0, 0.0, -2.0)
		vehicle._update_longitudinal_speed(0.0, 1.0, 1.0 / 60.0)
		_check(vehicle.engine_force == 0.0 and vehicle.brake > 0.0, "%s : freinage avant incorrect" % profile_id)
		vehicle._handbrake_active = true
		vehicle._update_longitudinal_speed(1.0, 0.0, 1.0 / 60.0)
		vehicle._apply_handbrake()
		_check(vehicle.engine_force == 0.0, "%s : moteur actif pendant le frein à main" % profile_id)
		_check(wheels[2].brake > wheels[0].brake, "%s : frein à main arrière absent" % profile_id)
		vehicle._handbrake_active = false
		vehicle._rain_splash_intensity = 0.0
		vehicle._update_tire_grip()
		var dry_friction: float = wheels[0].wheel_friction_slip
		vehicle._rain_splash_intensity = 1.0
		vehicle._update_tire_grip()
		_check(wheels[0].wheel_friction_slip < dry_friction, "%s : adhérence sur pluie incorrecte" % profile_id)

		if profile_id in ["city_hatchback", "sedan", "offroad_4x4", "rigid_truck"]:
			vehicle.position = Vector3(0.0, 1.0, 0.0)
			vehicle.linear_velocity = Vector3.ZERO
			vehicle.angular_velocity = Vector3.ZERO
			vehicle._rain_splash_intensity = 0.0
			vehicle._update_tire_grip()
			for frame in range(90):
				vehicle._update_longitudinal_speed(0.0, 0.0, 1.0 / 60.0)
				await physics_frame
			var contacts := 0
			for wheel in wheels:
				if wheel.is_in_contact():
					contacts += 1
			_check(contacts >= 2, "%s : suspensions sans appui sur sol plat" % profile_id)
			var starting_z: float = vehicle.global_position.z
			for frame in range(120):
				vehicle._update_longitudinal_speed(1.0, 0.0, 1.0 / 60.0)
				await physics_frame
			_check(vehicle.global_position.z < starting_z - 0.1, "%s : ne démarre pas vers l'avant sur sol plat" % profile_id)
			for frame in range(240):
				vehicle._update_longitudinal_speed(0.0, 1.0, 1.0 / 60.0)
				await physics_frame
			_check(vehicle.linear_velocity.dot(-vehicle.global_transform.basis.z) < -0.2, "%s : freinage ou marche arrière physique incorrects" % profile_id)
		vehicle.queue_free()
		await process_frame

	world.queue_free()
	if not failures.is_empty():
		for failure in failures:
			push_error(failure)
		quit(1)
		return
	print("VehicleController OK : %d profils, transmission, commandes, freinage et adhérence ; quatre profils testés en physique." % profiles.size())
	quit(0)
