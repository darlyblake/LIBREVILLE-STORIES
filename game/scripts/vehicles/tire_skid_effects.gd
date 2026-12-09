extends Node3D

const MAX_MARKS := 160
const MIN_SEGMENT := 0.18
const MAX_SEGMENT := 2.5

var vehicle: VehicleBody3D
var wheels: Array[VehicleWheel3D] = []
var previous_contacts: Dictionary = {}
var marks: Array[MeshInstance3D] = []
var material: StandardMaterial3D
var intensity := 0.0

func setup(body: VehicleBody3D, physics_wheels: Array[VehicleWheel3D]) -> void:
	vehicle = body
	wheels = physics_wheels
	material = StandardMaterial3D.new()
	material.albedo_color = Color(0.035, 0.035, 0.035, 0.55)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED

func update_skid(speed: float, brake_input: float, steering_input: float, handbrake: bool) -> void:
	var speed_factor := clampf((absf(speed) - 4.0) / 8.0, 0.0, 1.0)
	var braking := brake_input if speed > 0.45 else 0.0
	var turning := maxf(0.0, (absf(steering_input) - 0.55) / 0.45)
	var demand := maxf(braking if braking > 0.72 else 0.0, turning)
	if handbrake:
		demand = 1.0
	intensity = 0.0
	if speed_factor <= 0.0 or demand <= 0.0:
		previous_contacts.clear()
		return
	var space := vehicle.get_world_3d().direct_space_state
	for index in range(wheels.size()):
		var wheel := wheels[index]
		if not is_instance_valid(wheel) or not wheel.is_in_contact():
			previous_contacts.erase(index)
			continue
		var down := -vehicle.global_transform.basis.y.normalized()
		var query := PhysicsRayQueryParameters3D.create(wheel.global_position, wheel.global_position + down * (wheel.wheel_rest_length + wheel.wheel_radius + 0.35), vehicle.collision_mask, [vehicle.get_rid()])
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			previous_contacts.erase(index)
			continue
		var normal: Vector3 = hit.normal
		if normal.y < 0.45:
			previous_contacts.erase(index)
			continue
		intensity = maxf(intensity, speed_factor * demand)
		var point: Vector3 = hit.position + normal * 0.025
		if previous_contacts.has(index):
			var previous: Vector3 = previous_contacts[index]
			var distance := previous.distance_to(point)
			if distance >= MIN_SEGMENT and distance <= MAX_SEGMENT:
				_add_mark(previous, point, normal, 0.10 if wheels.size() <= 2 else 0.17)
				previous_contacts[index] = point
			elif distance > MAX_SEGMENT:
				previous_contacts[index] = point
		else:
			previous_contacts[index] = point

func _add_mark(start: Vector3, end: Vector3, normal: Vector3, width: float) -> void:
	var forward := (end - start).normalized()
	var side := normal.cross(forward).normalized()
	if side.length_squared() < 0.5:
		return
	forward = side.cross(normal).normalized()
	var plane := PlaneMesh.new()
	plane.size = Vector2(width, start.distance_to(end))
	var mark := MeshInstance3D.new()
	mark.mesh = plane
	mark.material_override = material
	add_child(mark)
	mark.top_level = true
	mark.global_transform = Transform3D(Basis(side, normal, forward), (start + end) * 0.5)
	marks.append(mark)
	if marks.size() > MAX_MARKS:
		marks.pop_front().queue_free()
