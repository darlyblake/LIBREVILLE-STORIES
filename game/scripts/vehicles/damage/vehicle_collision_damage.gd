class_name VehicleCollisionDamage
extends Area3D

@export var vehicle_body: VehicleBody3D
@export var damage_manager: VehicleDamageManager
@export_range(2.5, 30.0, 0.5) var minimum_impact_speed_mps := 2.5
var _last_contact_usec := 0

func _ready() -> void:
	if vehicle_body == null:
		vehicle_body = get_parent() as VehicleBody3D
	if damage_manager == null and vehicle_body != null:
		damage_manager = vehicle_body.get_node_or_null("VehicleDamageManager") as VehicleDamageManager
	body_entered.connect(_on_body_entered)

func report_body_contact(other: Node3D, relative_velocity: Vector3, world_point: Vector3, world_normal: Vector3) -> Dictionary:
	if vehicle_body == null or damage_manager == null:
		return {"applied": false, "reason": "missing_vehicle_or_damage_manager"}
	var speed := relative_velocity.length()
	if speed < minimum_impact_speed_mps:
		return {"applied": false, "reason": "below_threshold", "damage": 0.0}
	var local_point := vehicle_body.to_local(world_point)
	var local_normal := vehicle_body.global_transform.basis.inverse() * world_normal
	var other_mass := 0.0
	if other is RigidBody3D:
		other_mass = (other as RigidBody3D).mass
	return damage_manager.apply_collision(speed, local_normal, local_point, other_mass)

func _on_body_entered(other: Node3D) -> void:
	if not is_instance_valid(other) or vehicle_body == null:
		return
	var relative := vehicle_body.linear_velocity
	if other is RigidBody3D:
		relative -= (other as RigidBody3D).linear_velocity
	elif other is CharacterBody3D:
		relative -= (other as CharacterBody3D).velocity
	if relative.length() < minimum_impact_speed_mps:
		return
	var point := other.global_position
	var normal := (vehicle_body.global_position - point).normalized()
	if normal.length_squared() < 0.01:
		normal = -vehicle_body.global_transform.basis.z
	report_body_contact(other, relative, point, normal)
