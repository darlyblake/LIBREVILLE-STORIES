extends "res://game/scripts/vehicle_controller.gd"
class_name MotorcycleController

func _load_vehicle_profile() -> void:
	_vehicle_profile = {
		"mass_kg": 220.0,
		"center_of_mass_y": 0.0,
		"linear_damp": 0.08,
		"angular_damp": 2.0,
		"max_speed_mps": 42.0,
		"reverse_speed_mps": 3.0,
		"acceleration_mps2": 5.2,
		"reverse_acceleration_mps2": 1.4,
		"brake_force": 32.0,
		"steering_angle_rad": 0.48,
		"high_speed_steering_rad": 0.12,
		"steering_response": 4.0,
		"wheel_friction_slip": 3.8,
		"wheel_rest_length_m": 0.18,
		"suspension_travel_m": 0.18,
		"steering_axle": 0,
		"drive_axle": 1,
		"tire_grip": {"asphalt": 1.0, "wet": 0.72}
	}
	minimum_wheel_dimension = 0.06

func _collect_door_nodes(_model: Node) -> void:
	pass

func _configure_vehicle_collision_shape(_model: Node3D) -> void:
	var collision := get_node("CollisionShape3D") as CollisionShape3D
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.48, 0.55, 1.25)
	collision.shape = shape
	collision.position = Vector3(0.0, 0.18, 0.0)

func _apply_stability_assists() -> void:
	if _physics_wheels.is_empty():
		return
	var grounded := false
	for wheel in _physics_wheels:
		grounded = grounded or wheel.is_in_contact()
	if not grounded:
		return
	var basis := global_transform.basis.orthonormalized()
	var roll := atan2(basis.x.dot(Vector3.UP), basis.y.dot(Vector3.UP))
	var lean := -_steering_input * clampf(absf(current_speed) / 15.0, 0.0, 1.0) * 0.28 if player_driving else 0.0
	var roll_rate := angular_velocity.dot(basis.z)
	apply_torque(basis.z * (-mass * 18.0 * (roll - lean) - mass * 5.0 * roll_rate))

func get_driver_seat_position() -> Vector3:
	return to_global(Vector3(0.0, 0.30, 0.0))
