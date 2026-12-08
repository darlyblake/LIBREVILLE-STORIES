extends Node
class_name RaycastVehiclePhysics
## Simulation automobile personnalisée par ressorts, amortisseurs et forces de pneus.
## À placer comme enfant direct d'un RigidBody3D. Aucun déplacement direct du châssis.

enum DriveLayout { FWD, RWD, AWD }

@export_group("Géométrie")
@export var wheel_mounts: Array[Vector3] = [
	Vector3(-0.82, 0.12, -1.28),
	Vector3(0.82, 0.12, -1.28),
	Vector3(-0.82, 0.12, 1.28),
	Vector3(0.82, 0.12, 1.28)
]
@export var wheel_radius: float = 0.34
@export var suspension_rest_length: float = 0.32
@export var suspension_travel: float = 0.18
@export var spring_strength: float = 36000.0
@export var compression_damping: float = 4200.0
@export var rebound_damping: float = 5200.0

@export_group("Pneus et transmission")
@export var drive_layout: DriveLayout = DriveLayout.RWD
@export var engine_torque_nm: float = 280.0
@export var final_drive_ratio: float = 3.9
@export var gear_ratios: Array[float] = [3.6, 2.05, 1.4, 1.0, 0.78]
@export var tire_grip: float = 1.0
@export var lateral_stiffness: float = 8.5
@export var rolling_resistance: float = 0.015
@export var service_brake_force: float = 11500.0
@export var handbrake_force: float = 8500.0
@export_range(0.05, 0.8, 0.01) var max_steering_angle: float = 0.48
@export var high_speed_steering_factor: float = 0.38
@export var steering_response: float = 5.5
@export var max_forward_speed_kmh: float = 190.0
@export var max_reverse_speed_kmh: float = 35.0

@export_group("Commandes")
@export var read_player_input: bool = true
@export var throttle_override: float = 0.0
@export var brake_override: float = 0.0
@export var steering_override: float = 0.0
@export var handbrake_override: bool = false

var _body: RigidBody3D
var _wheel_contacts: Array[Dictionary] = []
var _steering_angle: float = 0.0
var _gear_index: int = 0
var _shift_timer: float = 0.0
var _engine_rpm: float = 900.0

func _ready() -> void:
	_body = get_parent() as RigidBody3D
	if _body == null:
		push_error("RaycastVehiclePhysics doit être enfant direct d'un RigidBody3D.")
		set_physics_process(false)
		return
	if wheel_mounts.size() < 4:
		push_warning("RaycastVehiclePhysics : quatre points de suspension au minimum sont requis.")
		set_physics_process(false)
		return
	_wheel_contacts.resize(wheel_mounts.size())
	_body.can_sleep = false

func _physics_process(delta: float) -> void:
	if _body == null or not is_instance_valid(_body):
		return
	var controls := _read_controls()
	var throttle: float = controls.x
	var brake_input: float = controls.y
	var steer_input: float = controls.z
	var handbrake: bool = controls.w > 0.5
	var speed_forward := _body.linear_velocity.dot(-_body.global_transform.basis.z)
	var speed_kmh := speed_forward * 3.6
	var steering_limit := lerpf(max_steering_angle, max_steering_angle * high_speed_steering_factor, clampf(absf(speed_forward) / 35.0, 0.0, 1.0))
	_steering_angle = move_toward(_steering_angle, steer_input * steering_limit, steering_response * delta)
	_update_engine_rpm(throttle, speed_forward, delta)

	var contacts := 0
	var total_normal_force := 0.0
	for i in range(wheel_mounts.size()):
		var contact := _simulate_wheel(i, throttle, brake_input, handbrake, speed_forward)
		_wheel_contacts[i] = contact
		if bool(contact.get("grounded", false)):
			contacts += 1
			total_normal_force += float(contact.get("normal_force", 0.0))

	if Engine.get_physics_frames() % 120 == 0:
		print("Physique véhicule | vitesse %.1f km/h | régime %.0f tr/min | roues au sol %d/%d | appui %.0f N" % [speed_kmh, _engine_rpm, contacts, wheel_mounts.size(), total_normal_force])

func _read_controls() -> Vector4:
	if not read_player_input:
		return Vector4(clampf(throttle_override, 0.0, 1.0), clampf(brake_override, 0.0, 1.0), clampf(steering_override, -1.0, 1.0), 1.0 if handbrake_override else 0.0)
	var throttle := Input.get_action_strength("vehicle_accelerate")
	var brake_input := Input.get_action_strength("vehicle_brake")
	var steer := Input.get_action_strength("vehicle_right") - Input.get_action_strength("vehicle_left")
	var handbrake := Input.is_action_pressed("vehicle_handbrake")
	for device in Input.get_connected_joypads():
		throttle = maxf(throttle, (Input.get_joy_axis(device, JOY_AXIS_TRIGGER_RIGHT) + 1.0) * 0.5)
		brake_input = maxf(brake_input, (Input.get_joy_axis(device, JOY_AXIS_TRIGGER_LEFT) + 1.0) * 0.5)
		var pad_steer := Input.get_joy_axis(device, JOY_AXIS_LEFT_X)
		if absf(pad_steer) > absf(steer):
			steer = pad_steer
	return Vector4(throttle, brake_input, clampf(steer, -1.0, 1.0), 1.0 if handbrake else 0.0)

func _simulate_wheel(index: int, throttle: float, brake_input: float, handbrake: bool, speed_forward: float) -> Dictionary:
	var local_mount: Vector3 = wheel_mounts[index]
	var mount_world := _body.global_transform * local_mount
	var down := -_body.global_transform.basis.y.normalized()
	var ray_length := suspension_rest_length + suspension_travel + wheel_radius
	var ray_end := mount_world + down * ray_length
	var query := PhysicsRayQueryParameters3D.create(mount_world, ray_end, _body.collision_mask, [_body.get_rid()])
	query.collide_with_areas = false
	var hit := _body.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return {"grounded": false, "normal_force": 0.0}

	var hit_position: Vector3 = hit["position"]
	var surface_normal: Vector3 = hit["normal"].normalized()
	var distance := mount_world.distance_to(hit_position) - wheel_radius
	var compression := clampf(suspension_rest_length - distance, 0.0, suspension_travel + suspension_rest_length)
	var point_velocity := _body.linear_velocity + _body.angular_velocity.cross(hit_position - _body.global_position)
	var suspension_velocity := point_velocity.dot(-down)
	var damping := compression_damping if suspension_velocity > 0.0 else rebound_damping
	var normal_force := maxf(0.0, spring_strength * compression - damping * suspension_velocity)
	if normal_force <= 0.0:
		return {"grounded": true, "normal_force": 0.0}

	_body.apply_force(surface_normal * normal_force, hit_position - _body.global_position)

	var is_front := local_mount.z < 0.0
	var steer_angle := _steering_angle if is_front else 0.0
	var wheel_forward := -_body.global_transform.basis.z
	wheel_forward = wheel_forward.rotated(_body.global_transform.basis.y.normalized(), steer_angle)
	wheel_forward = (wheel_forward - surface_normal * wheel_forward.dot(surface_normal)).normalized()
	var wheel_right := wheel_forward.cross(surface_normal).normalized()
	var longitudinal_speed := point_velocity.dot(wheel_forward)
	var lateral_speed := point_velocity.dot(wheel_right)

	var driven := (
		(drive_layout == DriveLayout.FWD and is_front)
		or (drive_layout == DriveLayout.RWD and not is_front)
		or drive_layout == DriveLayout.AWD
	)
	var driven_wheel_count := 2.0 if drive_layout != DriveLayout.AWD else 4.0
	var gear_ratio := gear_ratios[clampi(_gear_index, 0, gear_ratios.size() - 1)] if not gear_ratios.is_empty() else 1.0
	var reverse_request := brake_input > 0.05 and absf(speed_forward) < 0.6 and throttle < 0.02
	var drive_force := 0.0
	if driven and throttle > 0.01:
		drive_force = engine_torque_nm * _engine_torque_factor() * gear_ratio * final_drive_ratio * throttle / maxf(wheel_radius * driven_wheel_count, 0.1)
	elif driven and reverse_request:
		drive_force = -engine_torque_nm * 0.42 * brake_input / maxf(wheel_radius * driven_wheel_count, 0.1)

	if speed_forward * 3.6 >= max_forward_speed_kmh and drive_force > 0.0:
		drive_force = 0.0
	elif speed_forward * 3.6 <= -max_reverse_speed_kmh and drive_force < 0.0:
		drive_force = 0.0

	var brake_force := 0.0
	if brake_input > 0.01 and not reverse_request:
		brake_force = service_brake_force * brake_input
	if handbrake and not is_front:
		brake_force = maxf(brake_force, handbrake_force)
	var longitudinal_force := drive_force
	if brake_force > 0.0:
		longitudinal_force -= signf(longitudinal_speed) * brake_force
	longitudinal_force -= longitudinal_speed * rolling_resistance * _body.mass
	var lateral_force := -lateral_speed * lateral_stiffness * _body.mass
	var friction_limit := normal_force * tire_grip
	var combined_force := Vector2(longitudinal_force, lateral_force)
	if combined_force.length() > friction_limit:
		combined_force = combined_force.normalized() * friction_limit
	_body.apply_force(wheel_forward * combined_force.x + wheel_right * combined_force.y, hit_position - _body.global_position)

	return {"grounded": true, "normal_force": normal_force, "position": hit_position, "compression": compression, "longitudinal_speed": longitudinal_speed, "lateral_speed": lateral_speed}

func _update_engine_rpm(throttle: float, speed_forward: float, delta: float) -> void:
	if _shift_timer > 0.0:
		_shift_timer = maxf(0.0, _shift_timer - delta)
	var ratio := gear_ratios[clampi(_gear_index, 0, gear_ratios.size() - 1)] if not gear_ratios.is_empty() else 1.0
	var wheel_rpm := absf(speed_forward) / maxf(wheel_radius, 0.1) * 60.0 / TAU
	var target_rpm := clampf(wheel_rpm * ratio * final_drive_ratio, 850.0, 6500.0)
	if absf(speed_forward) < 0.5:
		target_rpm = lerpf(850.0, 4200.0, throttle)
	_engine_rpm = move_toward(_engine_rpm, target_rpm, 5000.0 * delta)
	if _shift_timer <= 0.0 and _gear_index < gear_ratios.size() - 1 and _engine_rpm > 5900.0:
		_gear_index += 1
		_shift_timer = 0.35
	elif _shift_timer <= 0.0 and _gear_index > 0 and _engine_rpm < 1800.0 and absf(speed_forward) > 5.0:
		_gear_index -= 1
		_shift_timer = 0.28

func _engine_torque_factor() -> float:
	var rpm_ratio := clampf((_engine_rpm - 850.0) / 5000.0, 0.0, 1.0)
	return clampf(0.72 + sin(rpm_ratio * PI) * 0.28, 0.55, 1.0)
