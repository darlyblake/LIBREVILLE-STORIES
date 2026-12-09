extends VehicleBody3D
class_name VehicleController
## Conduite arcade, caméras multiples et tableau de bord.

@export_group("Motorisation")
@export var acceleration: float = 5.8
@export var reverse_acceleration: float = 3.8
@export var max_speed: float = 42.0
@export var reverse_speed: float = 12.0
@export var service_brake: float = 32.0
@export var coast_deceleration: float = 1.15
@export var rolling_resistance: float = 0.12

@export_group("Direction et adhérence")
@export var wheel_base: float = 3.0
@export var front_track: float = 1.62
@export var rear_track: float = 1.48
@export var max_steering_angle: float = 0.52
@export var high_speed_steering_angle: float = 0.15
@export var steering_response: float = 4.8
@export var lateral_grip: float = 8.5
@export var gamepad_deadzone: float = 0.14

@export_group("Stabilité et frein à main")
@export_range(0.0, 60.0, 0.5) var anti_roll_strength: float = 20.0
@export_range(0.0, 2.0, 0.01) var downforce_factor: float = 0.35
@export_range(0.0, 1.0, 0.01) var downforce_limit_g: float = 0.45
@export_range(0.0, 120.0, 1.0) var handbrake_force: float = 48.0

@export_group("Animation des roues")
@export var wheel_radius: float = 0.43
@export var wheel_spin_axis: Vector3 = Vector3.RIGHT
@export var wheel_steer_axis: Vector3 = Vector3.UP
@export var wheel_steer_visual_multiplier: float = 1.0

@export_group("Détection des roues")
@export var minimum_wheel_dimension: float = 0.06
@export var maximum_wheel_dimension: float = 1.4

@export_group("Architecture du véhicule")
@export var vehicle_model_path: NodePath = ^"VehicleModel"
@export_enum("Avant", "Arrière", "Aucun") var steering_axle: int = 0
@export_enum("Avant", "Arrière", "Intégrale", "Aucune") var drive_axle: int = 1

var player_driving := false
var current_speed := 0.0
var odometer_meters := 0.0
var _last_odometer_position := Vector3.ZERO
var _wheel_nodes: Array[Node3D] = []
var _wheel_base_basis: Array[Basis] = []
var _wheel_local_positions: Array[Vector3] = []
var _wheel_visual_radii: Array[float] = []
var _wheel_is_front: Array[bool] = []
var _wheel_is_steering: Array[bool] = []
var _wheel_is_driven: Array[bool] = []
var _wheel_is_left: Array[bool] = []
var _wheel_rays: Array[RayCast3D] = []
var _physics_wheels: Array[VehicleWheel3D] = []
var _handbrake_active := false
var _engine_rpm_ratio: float = 0.0
var _wheel_grounded_count := 0
var _average_surface_grip := 1.0
var _door_nodes: Array[Node3D] = []
var _driver_door_nodes: Array[Node3D] = []
var _passenger_door_nodes: Array[Node3D] = []
var _trunk_door_nodes: Array[Node3D] = []
var _driver_door_open := false
var _passenger_door_open := false
var _trunk_open := false
var _door_closed_rotations: Array[Vector3] = []
var _wheel_roll_angle := 0.0
var _steering_input := 0.0
var _steering_angle := 0.0
var _planar_velocity := Vector3.ZERO
var _camera_pivot: Node3D
var _camera_arm: SpringArm3D
var _hud_layer: CanvasLayer
var _chase_camera: Camera3D
var _cockpit_camera: Camera3D
var _camera_mode := 0
var _camera_chase_position := Vector3(0.0, 1.65, 0.25)
var _camera_cockpit_position := Vector3(-0.38, 1.38, 0.28)
var _camera_default_distance: float = 4.8
var _hud_speed: Label
var _hud_odo: Label
var _hud_camera: Label
var _cinematic_time := 0.0
var _engine_audio: AudioStreamPlayer
var _starter_audio: AudioStreamPlayer
var _brake_audio: AudioStreamPlayer
var _tire_skid_effects: Node3D
var _tutorial_panel: PanelContainer
var _tutorial_label: Label
var _tutorial_index := 0
var _tutorial_steps: Array[String] = []
var _brake_lights: Array[OmniLight3D] = []
var _brake_lamp_materials: Array[StandardMaterial3D] = []
var _headlamp_materials: Array[StandardMaterial3D] = []
var _reverse_lights: Array[OmniLight3D] = []
var _headlights: Array[SpotLight3D] = []
var _camera_orbit_yaw: float = 0.0
var _camera_orbit_pitch: float = -0.12
var _camera_look_sensitivity: float = 2.6
var _smoothed_throttle: float = 0.0
var _rain_splash_emitters: Array[CPUParticles3D] = []
var _rain_splash_intensity: float = 0.0
var _body_rain_emitters: Array[CPUParticles3D] = []
var _glass_rain_emitters: Array[CPUParticles3D] = []
var _wiper_nodes: Array[Node3D] = []
var _wiper_rest_rotations: Array[float] = []
var _wiper_phase: float = 0.0

const CAMERA_NAMES := ["EXTÉRIEURE PROCHE", "EXTÉRIEURE ÉLOIGNÉE", "COCKPIT", "CINÉMATIQUE"]
const VehicleProfiles = preload("res://game/scripts/vehicles/vehicle_profile_database.gd")

@export_group("Profil véhicule")
@export var vehicle_profile_id: String = "offroad_4x4"
var _vehicle_profile: Dictionary = {}

func _ready() -> void:
	add_to_group("drivable_vehicle")
	add_to_group("world_interactables")
	# Le GLB est instancié dans VehicleModel._ready(), après le _ready du châssis.
	# On bloque seulement pendant la construction des roues et de la collision.
	freeze = true
	can_sleep = false
	await get_tree().process_frame
	if not is_inside_tree():
		return

	# VehicleModel a maintenant chargé le GLB et transmis son profil au parent.
	_load_vehicle_profile()
	_last_odometer_position = global_position
	mass = float(_vehicle_profile.get("mass_kg", 1850.0))
	center_of_mass_mode = 1
	center_of_mass = Vector3(0.0, float(_vehicle_profile.get("center_of_mass_y", 0.28)), 0.0)
	linear_damp = float(_vehicle_profile.get("linear_damp", 0.08))
	angular_damp = float(_vehicle_profile.get("angular_damp", 1.4))
	_apply_vehicle_profile()
	brake = service_brake * 1.6

	var vehicle_model := get_node_or_null(vehicle_model_path) as Node3D
	if vehicle_model != null:
		_collect_wheel_nodes(vehicle_model, false)
		_classify_wheels()
		_derive_wheel_geometry()
		_configure_physics_wheels()
		_configure_vehicle_collision_shape(vehicle_model)
		_setup_brake_lights(vehicle_model)
	else:
		push_warning("Véhicule : modèle introuvable au chemin configuré (%s)." % str(vehicle_model_path))
		_configure_physics_wheels()
	_collect_door_nodes(vehicle_model)
	_setup_vehicle_cameras()
	_setup_rain_splashes()
	_setup_body_rain_runoff()
	_setup_windshield_rain()
	_setup_vehicle_hud()
	_setup_vehicle_audio()
	_tire_skid_effects = preload("res://game/scripts/vehicles/tire_skid_effects.gd").new()
	add_child(_tire_skid_effects)
	_tire_skid_effects.setup(self, _physics_wheels)
	_setup_driving_lesson()

	# IMPORTANT : ne pas laisser les véhicules stationnés gelés en l'air.
	# La suspension doit prendre son appui sur le sol dès le spawn ; sinon
	# le premier dégel à l'entrée du joueur provoque une chute brutale.
	engine_force = 0.0
	brake = service_brake * 1.8
	freeze = false
	can_sleep = true
	sleeping = false
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	var grounded_count := 0
	for physics_wheel in _physics_wheels:
		if physics_wheel.is_in_contact():
			grounded_count += 1
	print("Véhicule prêt | roues en contact : %d/%d | position : %s | collision_mask : %d" % [grounded_count, _physics_wheels.size(), str(global_position), collision_mask])
	if grounded_count == 0 and not _physics_wheels.is_empty():
		push_warning("Véhicule : aucune roue ne touche le sol après initialisation. Vérifier collision du terrain/route et hauteur des roues.")

func _physics_process(delta: float) -> void:
	_update_rain_splashes()
	_update_body_rain_runoff()
	_update_windshield_rain(delta)
	current_speed = linear_velocity.dot(-global_transform.basis.z)
	if not player_driving:
		engine_force = 0.0
		brake = service_brake * 1.6
		_smoothed_throttle = 0.0
		_update_brake_lights(0.0, absf(current_speed), delta)
		_handbrake_active = false
		_apply_handbrake()
		steering = move_toward(steering, 0.0, steering_response * delta)
		_steering_angle = move_toward(_steering_angle, 0.0, steering_response * delta)
		_update_wheel_animation()
		_update_wheel_visual_suspension()
		_apply_stability_assists()
		_last_odometer_position = global_position
		return

	if Input.is_action_just_pressed("vehicle_camera_next"):
		_set_camera_mode((_camera_mode + 1) % CAMERA_NAMES.size())
	_update_vehicle_camera(delta)

	var controls := _read_drive_controls()
	_handbrake_active = Input.is_action_pressed("vehicle_handbrake")
	controls.x = _update_throttle(controls.x, delta)
	var speed_before_update := absf(current_speed)
	_update_longitudinal_speed(controls.x, controls.y, delta)
	_apply_handbrake()
	_update_brake_lights(controls.y, speed_before_update, delta)
	_steering_input = controls.z
	_update_steering_and_heading(delta)
	_update_tire_grip()
	_apply_low_obstacle_assist()
	_apply_stability_assists()

	current_speed = linear_velocity.dot(-global_transform.basis.z)
	_wheel_roll_angle = fposmod(_wheel_roll_angle + current_speed * delta / maxf(wheel_radius, 0.1), TAU)
	_update_wheel_animation()
	_update_wheel_visual_suspension()
	odometer_meters += Vector2(global_position.x - _last_odometer_position.x, global_position.z - _last_odometer_position.z).length()
	_last_odometer_position = global_position
	_update_vehicle_hud()
	_tire_skid_effects.update_skid(current_speed, controls.y, _steering_input, _handbrake_active)
	_update_vehicle_audio(controls.x, controls.y)
	if _camera_mode == 3:
		_cinematic_time += delta
		_camera_pivot.rotation.y = sin(_cinematic_time * 0.22) * 0.72


func _configure_physics_wheels() -> void:
	# Les meshes GLB déterminent le nombre et la position des roues physiques.
	# Cela couvre berlines, SUV, pickups et camions à plusieurs essieux sans
	# ajouter des roues cylindriques artificielles au modèle visuel.
	var physics_wheels: Array[VehicleWheel3D] = []
	for candidate in find_children("*", "VehicleWheel3D", true, false):
		var wheel := candidate as VehicleWheel3D
		if wheel != null:
			physics_wheels.append(wheel)

	if not _wheel_local_positions.is_empty():
		# Les anciennes roues statiques de scène sont remplacées par une roue
		# physique par roue réelle détectée dans le GLB.
		for old_wheel in physics_wheels:
			old_wheel.queue_free()
		physics_wheels.clear()
		for wheel_index in range(_wheel_local_positions.size()):
			var wheel := VehicleWheel3D.new()
			wheel.name = "PhysicsWheel_%02d" % wheel_index
			# Godot mémorise le point d'ancrage lorsque la roue entre dans l'arbre.
			wheel.position = _wheel_local_positions[wheel_index] + Vector3.UP * float(_vehicle_profile.get("wheel_rest_length_m", 0.22))
			add_child(wheel)
			physics_wheels.append(wheel)

	if physics_wheels.is_empty():
		push_warning("Véhicule : aucune roue physique disponible ; vérifiez les nœuds Wheel_* du GLB.")
		return

	_physics_wheels = physics_wheels
	var stiffness := float(_vehicle_profile.get("suspension_stiffness", 1.0))
	var travel := float(_vehicle_profile.get("suspension_travel_m", 0.20))
	var compression := float(_vehicle_profile.get("suspension_compression", 1.0))
	var relaxation := float(_vehicle_profile.get("suspension_relaxation", 1.4))
	var friction := float(_vehicle_profile.get("wheel_friction_slip", 3.8)) * 1.18
	var rest_length := float(_vehicle_profile.get("wheel_rest_length_m", 0.22))
	# Une marge de force évite que le châssis lourd traverse la course de
	# suspension lorsque le véhicule se défige à l'entrée du joueur.
	var max_force := maxf(9000.0, mass * 9.81 / float(physics_wheels.size()) * 4.0)

	for wheel_index in range(physics_wheels.size()):
		var wheel := physics_wheels[wheel_index]
		var visual_radius := wheel_radius
		if wheel_index < _wheel_visual_radii.size():
			# Chaque roue utilise son propre rayon mesuré sur le GLB :
			# un rayon moyen unique peut laisser les petits pneus sans contact.
			visual_radius = clampf(_wheel_visual_radii[wheel_index], 0.18, 0.85)
		wheel.wheel_radius = visual_radius
		wheel.wheel_rest_length = rest_length
		wheel.wheel_friction_slip = friction
		wheel.suspension_travel = travel
		# Le tutoriel conseille une raideur de l'ordre de 50 à 100.
		# Les profils multiplient cette base selon la masse et le type du véhicule.
		wheel.suspension_stiffness = 70.0 * stiffness
		wheel.suspension_max_force = max_force
		wheel.damping_compression = compression
		wheel.damping_relaxation = relaxation
		# Godot 4.3 : une influence plus proche de 1 réduit le roulis du châssis.
		wheel.wheel_roll_influence = clampf(float(_vehicle_profile.get("wheel_roll_influence", 0.82)), 0.0, 1.0)
		if wheel_index < _wheel_is_steering.size():
			wheel.use_as_steering = _wheel_is_steering[wheel_index]
			wheel.use_as_traction = _wheel_is_driven[wheel_index]
		else:
			var is_front := wheel.position.z < 0.0
			wheel.use_as_steering = (steering_axle == 0 and is_front) or (steering_axle == 1 and not is_front)
			wheel.use_as_traction = drive_axle == 2 or (drive_axle == 0 and is_front) or (drive_axle == 1 and not is_front)


func _apply_handbrake() -> void:
	# L'API du châssis réécrit les freins de toutes les roues ; appliquer le frein à main après.
	if _handbrake_active:
		engine_force = 0.0
	for wheel_index in range(_physics_wheels.size()):
		var wheel := _physics_wheels[wheel_index]
		var is_rear := not _wheel_is_front[wheel_index] if wheel_index < _wheel_is_front.size() else wheel.position.z > 0.0
		if _handbrake_active and is_rear:
			wheel.brake = maxf(brake, handbrake_force * mass / 1500.0 * 4.0 / maxf(float(_physics_wheels.size()), 1.0))
		else:
			wheel.brake = brake


func _apply_stability_assists() -> void:
	if _physics_wheels.is_empty():
		return

	# L'anti-roulis ne corrige le châssis que lorsque plusieurs roues touchent le sol.
	var grounded_wheels := 0
	for wheel in _physics_wheels:
		if wheel.is_in_contact():
			grounded_wheels += 1
	if grounded_wheels >= 2 and anti_roll_strength > 0.0:
		var vehicle_basis := global_transform.basis.orthonormalized()
		var vehicle_up := vehicle_basis.y.normalized()
		var vehicle_right := vehicle_basis.x.normalized()
		var roll_angle := atan2(vehicle_right.dot(Vector3.UP), vehicle_up.dot(Vector3.UP))
		var roll_torque := -vehicle_basis.z.normalized() * roll_angle * anti_roll_strength * maxf(max_speed, 1.0)
		apply_torque(roll_torque)

	# Appui aérodynamique progressif, plafonné pour ne pas écraser la suspension.
	if downforce_factor > 0.0:
		var speed_squared := linear_velocity.length_squared()
		var maximum_downforce := mass * 9.81 * downforce_limit_g
		var downforce_magnitude := minf(speed_squared * downforce_factor, maximum_downforce)
		apply_central_force(Vector3.DOWN * downforce_magnitude)


func _apply_low_obstacle_assist() -> void:
	# Aide limitée au franchissement de bordures basses : elle ne doit pas
	# transformer un mur ou une barrière en rampe.
	if current_speed < 1.2 or _wheel_local_positions.is_empty():
		return
	var max_step := float(_vehicle_profile.get("max_step_height_m", 0.16))
	if max_step <= 0.04:
		return
	var space := get_world_3d().direct_space_state
	var forward := -global_transform.basis.z
	var assist_force := mass * 9.81 * 0.48
	var assisted_wheels := 0
	for index in range(_wheel_local_positions.size()):
		if index >= _wheel_is_front.size() or not _wheel_is_front[index]:
			continue
		var wheel_world := global_transform * _wheel_local_positions[index]
		var ray_origin := wheel_world + Vector3.UP * wheel_radius * 0.42
		var ray_end := ray_origin + forward * maxf(0.28, wheel_radius * 1.05)
		var face_query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end, collision_mask, [get_rid()])
		face_query.collide_with_areas = false
		var face_hit := space.intersect_ray(face_query)
		if face_hit.is_empty():
			continue
		var face_normal := Vector3(face_hit.get("normal", Vector3.UP))
		# Une normale presque horizontale indique une face verticale.
		if face_normal.y > 0.28:
			continue
		var face_position := Vector3(face_hit.get("position", ray_end))
		# Mesure la hauteur réelle de l'obstacle entre le sol devant la roue
		# et le dessus de la bordure, plutôt que de déduire sa hauteur du rayon horizontal.
		var ground_origin := wheel_world + Vector3.UP * (wheel_radius * 0.55)
		var ground_end := wheel_world - Vector3.UP * (wheel_radius + 0.45)
		var ground_query := PhysicsRayQueryParameters3D.create(ground_origin, ground_end, collision_mask, [get_rid()])
		ground_query.collide_with_areas = false
		var ground_hit := space.intersect_ray(ground_query)
		if ground_hit.is_empty():
			continue
		var top_origin := face_position + forward * 0.04 + Vector3.UP * (max_step + 0.06)
		var top_end := face_position + forward * 0.04 - Vector3.UP * 0.08
		var top_query := PhysicsRayQueryParameters3D.create(top_origin, top_end, collision_mask, [get_rid()])
		top_query.collide_with_areas = false
		var top_hit := space.intersect_ray(top_query)
		if top_hit.is_empty():
			continue
		var top_normal := Vector3(top_hit.get("normal", Vector3.UP))
		if top_normal.y < 0.65:
			continue
		var top_position := Vector3(top_hit.get("position", top_end))
		var ground_position := Vector3(ground_hit.get("position", ground_end))
		var step_height := top_position.y - ground_position.y
		if step_height < 0.025 or step_height > max_step:
			continue
		apply_force(Vector3.UP * assist_force, wheel_world - global_position)
		assisted_wheels += 1
		if assisted_wheels >= 2:
			break

func _configure_vehicle_collision_shape(model: Node3D) -> void:
	var collision := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if collision == null:
		collision = CollisionShape3D.new()
		collision.name = "CollisionShape3D"
		add_child(collision)

	# Utilise le nœud Body du GLB lorsqu'il existe afin d'exclure les pneus
	# et de calculer une collision adaptée au gabarit réel du véhicule.
	var body_node := model.find_child("Body", true, false)
	var bounds := _get_subtree_vehicle_local_aabb(body_node if body_node != null else model)
	if bounds.size.length_squared() < 0.01:
		push_warning("Véhicule : dimensions du châssis indisponibles pour la collision.")
		return

	var box := BoxShape3D.new()
	box.size = Vector3(
		maxf(1.2, bounds.size.x * 0.92),
		maxf(0.62, bounds.size.y * 0.82),
		maxf(2.0, bounds.size.z * 0.94)
	)
	collision.shape = box
	collision.position = bounds.get_center()


func _load_vehicle_profile() -> void:
	_vehicle_profile = VehicleProfiles.get_profile(vehicle_profile_id)
	if _vehicle_profile.is_empty():
		push_warning("Profil véhicule introuvable: %s — paramètres de secours utilisés." % vehicle_profile_id)


func _apply_vehicle_profile() -> void:
	if _vehicle_profile.is_empty():
		return
	# Toutes les valeurs physiques sont chargées depuis le profil du véhicule.
	max_speed = float(_vehicle_profile.get("max_speed_mps", max_speed))
	reverse_speed = float(_vehicle_profile.get("reverse_speed_mps", reverse_speed))
	acceleration = float(_vehicle_profile.get("acceleration_mps2", acceleration))
	reverse_acceleration = float(_vehicle_profile.get("reverse_acceleration_mps2", reverse_acceleration))
	service_brake = float(_vehicle_profile.get("brake_force", service_brake))
	coast_deceleration = float(_vehicle_profile.get("engine_braking", coast_deceleration))
	rolling_resistance = float(_vehicle_profile.get("rolling_resistance", rolling_resistance))
	wheel_base = float(_vehicle_profile.get("wheel_base_m", wheel_base))
	front_track = float(_vehicle_profile.get("front_track_m", front_track))
	rear_track = float(_vehicle_profile.get("rear_track_m", rear_track))
	max_steering_angle = float(_vehicle_profile.get("steering_angle_rad", max_steering_angle))
	high_speed_steering_angle = float(_vehicle_profile.get("high_speed_steering_rad", high_speed_steering_angle))
	steering_response = float(_vehicle_profile.get("steering_response", steering_response))
	lateral_grip = float(_vehicle_profile.get("lateral_grip", lateral_grip))
	wheel_radius = float(_vehicle_profile.get("wheel_radius_m", wheel_radius))
	steering_axle = int(_vehicle_profile.get("steering_axle", steering_axle))
	drive_axle = int(_vehicle_profile.get("drive_axle", drive_axle))
	# Centre de gravité haut sur bus/camions : roulis et transfert de charge plus marqués.
	center_of_mass = Vector3(0.0, float(_vehicle_profile.get("center_of_mass_y", center_of_mass.y)), 0.0)
	# Configure aussi la physique réelle des quatre VehicleWheel3D, pas seulement les meshes.
	for child in get_children():
		if child is VehicleWheel3D:
			var wheel := child as VehicleWheel3D
			var is_front := wheel.position.z < 0.0
			wheel.use_as_steering = (steering_axle == 0 and is_front) or (steering_axle == 1 and not is_front)
			wheel.use_as_traction = drive_axle == 2 or (drive_axle == 0 and is_front) or (drive_axle == 1 and not is_front)
			wheel.wheel_friction_slip = float(_vehicle_profile.get("wheel_friction_slip", 3.8))
			wheel.suspension_travel = float(_vehicle_profile.get("suspension_travel_m", 0.20))
			wheel.suspension_stiffness = 42.0 * float(_vehicle_profile.get("suspension_stiffness", 1.0))
			wheel.damping_compression = float(_vehicle_profile.get("suspension_compression", 1.0))
			wheel.damping_relaxation = float(_vehicle_profile.get("suspension_relaxation", 1.4))
	print("Véhicule chargé: %s | %.0f kg | %.0f km/h max" % [str(_vehicle_profile.get("display_name", vehicle_profile_id)), mass, max_speed * 3.6])


func _setup_rain_splashes() -> void:
	var weather := get_node_or_null("/root/WeatherManager")
	if weather != null:
		if weather.has_signal("weather_changed"):
			weather.weather_changed.connect(_on_vehicle_weather_changed)
		if weather.has_method("get_weather_state"):
			_on_vehicle_weather_changed(weather.call("get_weather_state"))
	var rear_wheel_positions: Array[Vector3] = []
	for wheel_index in range(_wheel_local_positions.size()):
		if not _wheel_is_front[wheel_index]:
			rear_wheel_positions.append(_wheel_local_positions[wheel_index])
	if rear_wheel_positions.is_empty():
		rear_wheel_positions = [Vector3(-rear_track * 0.5, -wheel_radius * 0.6, wheel_base * 0.5), Vector3(rear_track * 0.5, -wheel_radius * 0.6, wheel_base * 0.5)]
	for wheel_index in range(mini(rear_wheel_positions.size(), 4)):
		var wheel_position := rear_wheel_positions[wheel_index]
		var spray := CPUParticles3D.new()
		spray.name = "RearWheelRainSpray_%d" % wheel_index
		spray.position = wheel_position + Vector3(0.0, -wheel_radius * 0.08, wheel_radius * 0.3)
		spray.amount = 42
		spray.lifetime = 0.48
		spray.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		spray.emission_box_extents = Vector3(maxf(0.08, wheel_radius * 0.42), 0.08, 0.12)
		spray.local_coords = true
		spray.emitting = false
		spray.direction = Vector3(0.0, 0.25, 1.0)
		spray.spread = 38.0
		spray.initial_velocity_min = 2.0
		spray.initial_velocity_max = 5.5
		spray.gravity = Vector3(0.0, -5.0, 0.0)
		spray.scale_amount_min = 0.035
		spray.scale_amount_max = 0.09
		var droplet := SphereMesh.new()
		droplet.radius = 0.025
		droplet.height = 0.05
		var droplet_material := StandardMaterial3D.new()
		droplet_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		droplet_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		droplet_material.albedo_color = Color(0.65, 0.78, 0.9, 0.55)
		droplet.material = droplet_material
		spray.mesh = droplet
		add_child(spray)
		_rain_splash_emitters.append(spray)



func _setup_body_rain_runoff() -> void:
	# Positionne le ruissellement à partir des dimensions du GLB, quel que soit le gabarit.
	var model := get_node_or_null(vehicle_model_path) as Node3D
	if model == null:
		return
	var bounds := _get_subtree_vehicle_local_aabb(model)
	if bounds.size.length_squared() < 0.01:
		return
	var roof_y := bounds.position.y + bounds.size.y * 0.94
	var hood_z := bounds.position.z + bounds.size.z * 0.26
	var roof_z := bounds.position.z + bounds.size.z * 0.55
	var runoff_locations := [
		Vector3(0.0, roof_y - bounds.size.y * 0.12, hood_z),
		Vector3(0.0, roof_y, roof_z),
	]
	for location in runoff_locations:
		var runoff := CPUParticles3D.new()
		runoff.name = "BodyRainRunoff"
		runoff.position = location
		runoff.amount = 20
		runoff.lifetime = 0.72
		runoff.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		runoff.emission_box_extents = Vector3(maxf(0.2, bounds.size.x * 0.25), 0.025, maxf(0.12, bounds.size.z * 0.07))
		runoff.local_coords = true
		runoff.emitting = false
		runoff.direction = Vector3(0.0, -1.0, 0.08)
		runoff.spread = 12.0
		runoff.initial_velocity_min = 0.12
		runoff.initial_velocity_max = 0.42
		runoff.gravity = Vector3(0.0, -0.65, 0.0)
		runoff.scale_amount_min = 0.018
		runoff.scale_amount_max = 0.045
		var droplet := SphereMesh.new()
		droplet.radius = 0.014
		droplet.height = 0.028
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color = Color(0.62, 0.78, 0.9, 0.48)
		droplet.material = material
		runoff.mesh = droplet
		add_child(runoff)
		_body_rain_emitters.append(runoff)


func _update_body_rain_runoff() -> void:
	var active := _rain_splash_intensity > 0.12
	for runoff in _body_rain_emitters:
		if is_instance_valid(runoff):
			runoff.emitting = active
			runoff.amount = maxi(1, roundi(20.0 * clampf(_rain_splash_intensity * 0.8, 0.0, 1.0)))



func _setup_windshield_rain() -> void:
	var vehicle_model := get_node_or_null(vehicle_model_path) as Node3D
	if vehicle_model == null:
		return
	_find_glass_and_wipers(vehicle_model)


func _find_glass_and_wipers(node: Node) -> void:
	var lower_name := String(node.name).to_lower()
	if node is Node3D and (
		lower_name.contains("wiper") or lower_name.contains("essuie_glace")
		or lower_name.contains("essuie-glace")
	):
		var wiper := node as Node3D
		if not _wiper_nodes.has(wiper):
			_wiper_nodes.append(wiper)
			_wiper_rest_rotations.append(wiper.rotation.z)
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		var glass_name := (
			lower_name.contains("windshield") or lower_name.contains("windscreen")
			or lower_name.contains("front_glass") or lower_name.contains("glass_front")
			or lower_name.contains("parebrise")
		)
		if glass_name and mesh_node.mesh != null:
			_create_glass_rain_emitter(mesh_node)
	for child in node.get_children():
		_find_glass_and_wipers(child)


func _create_glass_rain_emitter(glass: MeshInstance3D) -> void:
	var bounds := glass.mesh.get_aabb()
	if bounds.size.x < 0.08 or bounds.size.y < 0.08:
		return
	var rain := CPUParticles3D.new()
	rain.name = "WindshieldRainDroplets"
	rain.position = bounds.position + bounds.size * 0.5
	rain.amount = 36
	rain.lifetime = 1.15
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(bounds.size.x * 0.44, bounds.size.y * 0.44, maxf(0.008, bounds.size.z * 0.12))
	rain.local_coords = true
	rain.emitting = false
	rain.direction = Vector3(0.0, -1.0, 0.0)
	rain.spread = 3.0
	rain.initial_velocity_min = 0.035
	rain.initial_velocity_max = 0.12
	rain.gravity = Vector3(0.0, -0.025, 0.0)
	rain.scale_amount_min = 0.012
	rain.scale_amount_max = 0.035
	var droplet := SphereMesh.new()
	droplet.radius = 0.012
	droplet.height = 0.024
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.72, 0.84, 0.94, 0.52)
	droplet.material = material
	rain.mesh = droplet
	glass.add_child(rain)
	_glass_rain_emitters.append(rain)


func _update_windshield_rain(delta: float) -> void:
	var raining := _rain_splash_intensity > 0.12
	for rain in _glass_rain_emitters:
		if is_instance_valid(rain):
			rain.emitting = raining
			rain.amount = maxi(1, roundi(36.0 * clampf(_rain_splash_intensity, 0.0, 1.0)))
	# Le mouvement n'est appliqué qu'aux bras explicitement nommés dans le GLB.
	if not _wiper_nodes.is_empty():
		_wiper_phase += delta * (2.2 + _rain_splash_intensity * 4.8) if raining else -delta * 4.0
		for index in range(_wiper_nodes.size()):
			var wiper := _wiper_nodes[index]
			if not is_instance_valid(wiper):
				continue
			var sweep := sin(_wiper_phase) * 0.42 if raining else 0.0
			wiper.rotation.z = _wiper_rest_rotations[index] + sweep


func _on_vehicle_weather_changed(state: Dictionary) -> void:
	_rain_splash_intensity = clampf(float(state.get("rain_intensity", 0.0)), 0.0, 1.0)


func _update_rain_splashes() -> void:
	var active := _rain_splash_intensity > 0.08 and absf(current_speed) > 3.0
	for spray in _rain_splash_emitters:
		if is_instance_valid(spray):
			spray.emitting = active
			var intensity := clampf(_rain_splash_intensity * (absf(current_speed) / 18.0), 0.0, 1.0)
			spray.amount = maxi(1, roundi(42.0 * intensity))


func _read_drive_controls() -> Vector3:
	# Actions InputMap + secours clavier physique pour les configurations personnalisées.
	var steer := -Input.get_axis("vehicle_left", "vehicle_right")
	var throttle := Input.get_action_strength("vehicle_accelerate")
	var brake := Input.get_action_strength("vehicle_brake")
	if Input.is_physical_key_pressed(KEY_W):
		throttle = 1.0
	if Input.is_physical_key_pressed(KEY_S):
		brake = 1.0
	if Input.is_physical_key_pressed(KEY_A):
		steer = 1.0
	elif Input.is_physical_key_pressed(KEY_D):
		steer = -1.0
	# Les gâchettes et le joystick utilisent les actions configurables de InputConfig.
	return Vector3(clampf(throttle, 0.0, 1.0), clampf(brake, 0.0, 1.0), clampf(steer, -1.0, 1.0))

func _update_throttle(target: float, delta: float) -> float:
	_smoothed_throttle = move_toward(_smoothed_throttle, clampf(target, 0.0, 1.0), (0.8 if target > _smoothed_throttle else 2.5) * delta)
	return _smoothed_throttle


func _update_longitudinal_speed(throttle: float, brake_input: float, _delta: float) -> void:
	current_speed = linear_velocity.dot(-global_transform.basis.z.normalized())
	engine_force = 0.0
	brake = 0.0
	var driven_count := 0
	for wheel in _physics_wheels:
		if wheel.use_as_traction:
			driven_count += 1
	var brake_scale := mass / 1500.0 * 4.0 / maxf(float(_physics_wheels.size()), 1.0)
	var force_per_wheel := mass / maxf(float(driven_count), 1.0)

	# Godot propulse vers +Z avec une force positive ; nos modèles regardent -Z.
	if brake_input > 0.03:
		if current_speed > 0.45 or throttle > 0.03:
			brake = service_brake * brake_scale * brake_input
		elif current_speed > -reverse_speed:
			engine_force = reverse_acceleration * force_per_wheel * brake_input
	elif throttle > 0.03:
		if current_speed < -0.45:
			brake = service_brake * brake_scale * throttle
		elif current_speed < max_speed:
			var speed_ratio := clampf(maxf(current_speed, 0.0) / maxf(max_speed, 0.1), 0.0, 1.0)
			var torque_factor := 1.0 - 0.48 * pow(speed_ratio, 1.35)
			engine_force = -acceleration * force_per_wheel * torque_factor * throttle
	else:
		brake = (coast_deceleration + absf(current_speed) * rolling_resistance) * brake_scale

	if (current_speed >= max_speed and throttle > 0.03) or (current_speed <= -reverse_speed and brake_input > 0.03):
		engine_force = 0.0
		brake = maxf(brake, 1.5 * brake_scale)

func _update_steering_and_heading(delta: float) -> void:
	var speed_ratio := clampf(absf(current_speed) / max_speed, 0.0, 1.0)
	# Réduit plus tôt le braquage à vitesse élevée pour éviter les transferts latéraux brusques.
	var allowed_angle := lerpf(max_steering_angle, high_speed_steering_angle, pow(speed_ratio, 0.55))
	_steering_angle = move_toward(_steering_angle, _steering_input * allowed_angle, steering_response * delta)
	# VehicleBody3D transmet cet angle aux deux roues avant réellement directrices.
	steering = _steering_angle

func _collect_door_nodes(root: Node) -> void:
	_door_nodes.clear()
	_driver_door_nodes.clear()
	_passenger_door_nodes.clear()
	_trunk_door_nodes.clear()
	_door_closed_rotations.clear()
	if root == null:
		return
	_find_door_nodes(root)
	var unclassified_side_doors: Array[Node3D] = []
	for door in _door_nodes:
		_door_closed_rotations.append(door.rotation)
		var door_name := door.name.to_lower().replace("-", "_").replace(" ", "_").replace(".", "_")
		if door_name.contains("trunk") or door_name.contains("boot") or door_name.contains("malle") or door_name.contains("tailgate"):
			_trunk_door_nodes.append(door)
			continue
		# Ne jamais chercher "fr" comme sous-chaîne : "front_left_door"
		# contient aussi "fr" et était donc classée à tort côté passager.
		var is_right := (
			door_name.contains("right") or door_name.contains("passenger")
			or door_name.contains("droit") or _has_door_side_code(door_name, "fr")
			or _has_door_side_code(door_name, "rr")
		)
		var is_left := (
			door_name.contains("left") or door_name.contains("driver")
			or door_name.contains("conducteur") or door_name.contains("gauche")
			or _has_door_side_code(door_name, "fl") or _has_door_side_code(door_name, "rl")
		)
		if is_right and not is_left:
			_passenger_door_nodes.append(door)
		elif is_left and not is_right:
			_driver_door_nodes.append(door)
		else:
			unclassified_side_doors.append(door)

	# Les GLB qui nomment simplement leurs pièces "Door_01" sont classés
	# d'après leur position réelle dans le repère du véhicule.
	for door in unclassified_side_doors:
		if to_local(door.global_position).x < 0.0:
			_driver_door_nodes.append(door)
		else:
			_passenger_door_nodes.append(door)

	if _door_nodes.is_empty():
		push_warning("Véhicule %s : ce GLB ne contient aucune géométrie de portière séparée. L'animation réelle de la porte nécessite un modèle avec portes indépendantes." % name)


func _has_door_side_code(node_name: String, code: String) -> bool:
	return (
		node_name == code
		or node_name.begins_with(code + "_")
		or node_name.ends_with("_" + code)
		or node_name.contains("_" + code + "_")
	)

func has_driver_door() -> bool:
	return not _driver_door_nodes.is_empty()

func has_passenger_door() -> bool:
	return not _passenger_door_nodes.is_empty()

func has_trunk_door() -> bool:
	return not _trunk_door_nodes.is_empty()


func get_entry_door_position(use_passenger: bool = false) -> Vector3:
	var targets := _passenger_door_nodes if use_passenger else _driver_door_nodes
	if targets.is_empty():
		var fallback_side := 1.0 if use_passenger else -1.0
		return global_position + global_transform.basis.x * fallback_side * 1.7 - global_transform.basis.z * 0.2
	var door := targets[0]
	var side_sign := signf(to_local(door.global_position).x)
	if is_zero_approx(side_sign):
		side_sign = 1.0 if use_passenger else -1.0
	var outward := global_transform.basis.x * side_sign
	var access_position := door.global_position + outward * 1.25 - global_transform.basis.z * 0.18
	access_position.y = global_position.y
	return access_position


func get_exit_position(use_passenger: bool = false) -> Vector3:
	var exit_position := get_entry_door_position(use_passenger)
	exit_position.y = global_position.y + 0.15
	# Si le véhicule est sur le toit ou fortement couché, chercher un sol praticable
	# autour de la carrosserie au lieu de faire apparaître le joueur sous le châssis.
	if global_transform.basis.y.dot(Vector3.UP) < 0.35:
		var space := get_world_3d().direct_space_state
		var offsets := [Vector3(-2.4, 0.0, 0.0), Vector3(2.4, 0.0, 0.0), Vector3(0.0, 0.0, -2.8), Vector3(0.0, 0.0, 2.8)]
		for offset in offsets:
			var candidate: Vector3 = global_position + global_transform.basis * offset
			var query := PhysicsRayQueryParameters3D.create(candidate + Vector3.UP * 2.5, candidate - Vector3.UP * 5.0)
			query.exclude = [get_rid()]
			var hit := space.intersect_ray(query)
			if not hit.is_empty() and hit.normal.y >= 0.55:
				return hit.position + Vector3.UP * 0.12
	return exit_position


func get_driver_seat_position() -> Vector3:
	var model := get_node_or_null(vehicle_model_path) as Node3D
	if model != null:
		var stack: Array[Node] = [model]
		var steering_anchor: Node3D
		while not stack.is_empty():
			var current: Node = stack.pop_back()
			var normalized := current.name.to_lower().replace("-", "_").replace(" ", "_")
			if current is Node3D:
				if normalized.contains("driver_seat") or normalized.contains("seat_driver") or normalized.contains("seat_front_left") or normalized.contains("front_left_seat"):
					var seat_anchor := current as Node3D
					var seat_local := to_local(seat_anchor.global_position)
					# Le point d'assise est sous le repère du siège : le bassin repose
					# sur le coussin et la tête ne dépasse plus à travers le toit.
					seat_local.y -= 0.52
					return to_global(seat_local)
				if steering_anchor == null and (normalized.contains("steering_wheel") or normalized.contains("steeringwheel") or normalized.contains("volant")):
					steering_anchor = current as Node3D
			for child in current.get_children():
				stack.append(child)

		if steering_anchor != null:
			# Le siège est plus bas et légèrement en arrière du volant (+Z).
			var wheel_local := to_local(steering_anchor.global_position)
			return to_global(wheel_local + Vector3(0.0, -0.48, 0.48))

	# Ne jamais déduire la hauteur du siège depuis la portière : cela place la tête au-dessus du toit.
	# À défaut d'un repère GLB nommé, viser la rangée avant gauche (conducteur).
	return to_global(Vector3(-0.42, -0.38, -0.62))

func open_entry_door(use_passenger: bool = false) -> void:
	if use_passenger:
		await open_passenger_door()
	else:
		await open_driver_door()


func close_entry_door(use_passenger: bool = false) -> void:
	if use_passenger:
		await close_passenger_door()
	else:
		await close_driver_door()


func get_interaction_prompt() -> String:
	return "E : ouvrir/fermer porte ou coffre"

func interact(player: Node3D) -> void:
	if player == null:
		return
	var local_player := to_local(player.global_position)
	if local_player.z > 1.55 and has_trunk_door():
		_trunk_open = not _trunk_open
		await _animate_door_group(_trunk_door_nodes, _trunk_open, true)
	elif local_player.x > 0.0 and has_passenger_door():
		_passenger_door_open = not _passenger_door_open
		await _animate_door_group(_passenger_door_nodes, _passenger_door_open, false)
	else:
		_driver_door_open = not _driver_door_open
		if _driver_door_open:
			await open_driver_door()
		else:
			await close_driver_door()

func _get_front_door_group(source: Array[Node3D]) -> Array[Node3D]:
	# Le côté conducteur/passager peut contenir les portes avant ET arrière.
	# À l'entrée, on ne doit animer que la porte la plus proche de l'avant (-Z).
	var selected: Array[Node3D] = []
	if source.is_empty():
		return selected
	var frontmost_z := INF
	for door in source:
		if not is_instance_valid(door):
			continue
		frontmost_z = minf(frontmost_z, to_local(door.global_position).z)
	for door in source:
		if not is_instance_valid(door):
			continue
		var local_z := to_local(door.global_position).z
		# Plusieurs sous-meshes d'une même porte peuvent partager le même pivot.
		if absf(local_z - frontmost_z) <= 0.45:
			selected.append(door)
	if selected.is_empty():
		selected.append(source[0])
	return selected


func open_driver_door() -> void:
	_driver_door_open = true
	await _animate_door_group(_get_front_door_group(_driver_door_nodes), true, false)

func close_driver_door() -> void:
	_driver_door_open = false
	await _animate_door_group(_get_front_door_group(_driver_door_nodes), false, false)

func open_passenger_door() -> void:
	_passenger_door_open = true
	await _animate_door_group(_get_front_door_group(_passenger_door_nodes), true, false)

func close_passenger_door() -> void:
	_passenger_door_open = false
	await _animate_door_group(_get_front_door_group(_passenger_door_nodes), false, false)

func open_trunk() -> void:
	_trunk_open = true
	await _animate_door_group(_trunk_door_nodes, true, true)

func close_trunk() -> void:
	_trunk_open = false
	await _animate_door_group(_trunk_door_nodes, false, true)

func _animate_door_group(targets: Array[Node3D], open: bool, is_trunk: bool) -> void:
	if targets.is_empty():
		return
	var tween := create_tween()
	tween.set_parallel(true)
	for door in targets:
		var index := _door_nodes.find(door)
		if index < 0:
			continue
		var closed := _door_closed_rotations[index]
		var side := -1.0 if to_local(door.global_position).x < 0.0 else 1.0
		var open_rotation := Vector3(closed.x, closed.y, closed.z)
		if is_trunk:
			open_rotation.x += deg_to_rad(58.0)
		else:
			open_rotation.y += deg_to_rad(64.0) * side
		tween.tween_property(door, "rotation", open_rotation if open else closed, 0.48).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished

func _get_subtree_vehicle_local_aabb(root: Node) -> AABB:
	var result := AABB()
	var found := false
	if root is MeshInstance3D:
		var mesh_node := root as MeshInstance3D
		if mesh_node.mesh != null:
			var local_bounds := mesh_node.mesh.get_aabb()
			for corner_index in range(8):
				var corner := Vector3(
					local_bounds.position.x + (local_bounds.size.x if (corner_index & 1) != 0 else 0.0),
					local_bounds.position.y + (local_bounds.size.y if (corner_index & 2) != 0 else 0.0),
					local_bounds.position.z + (local_bounds.size.z if (corner_index & 4) != 0 else 0.0)
				)
				var vehicle_corner := to_local(mesh_node.global_transform * corner)
				if not found:
					result = AABB(vehicle_corner, Vector3.ZERO)
					found = true
				else:
					result = result.expand(vehicle_corner)
	for child in root.get_children():
		var child_bounds := _get_subtree_vehicle_local_aabb(child)
		if child_bounds.size.length_squared() > 0.0001:
			if not found:
				result = child_bounds
				found = true
			else:
				result = result.merge(child_bounds)
	return result

func _find_door_nodes(root: Node) -> void:
	for child in root.get_children():
		if not child is Node3D:
			continue
		var node := child as Node3D
		var node_name := node.name.to_lower()
		var is_trunk := node_name.contains("trunk") or node_name.contains("boot") or node_name.contains("malle") or node_name.contains("tailgate")
		var is_door := node_name.contains("door") or node_name.contains("porte") or is_trunk
		if is_door and not node_name.contains("handle") and not node_name.contains("poignee") and not node_name.contains("glass") and not node_name.contains("window"):
			var hinge := _create_door_hinge(node, is_trunk)
			if hinge != null:
				_door_nodes.append(hinge)
				hinge.set_meta("door_kind", "trunk" if is_trunk else "side")
				continue
		_find_door_nodes(node)

func _create_door_hinge(door: Node3D, is_trunk: bool = false) -> Node3D:
	var parent := door.get_parent()
	if parent == null:
		return door
	var bounds := _get_subtree_vehicle_local_aabb(door)
	if bounds.size.length_squared() < 0.0001:
		return null
	if bounds.size.x > 1.85 or bounds.size.y > 2.10 or bounds.size.z > 2.00:
		push_warning("Véhicule : nœud de porte ignoré car son volume englobe trop de géométrie : %s" % door.get_path())
		return null
	var center := bounds.get_center()
	var hinge_local_position: Vector3
	if is_trunk:
		hinge_local_position = Vector3(center.x, center.y + bounds.size.y * 0.45, bounds.position.z + bounds.size.z)
	else:
		var side_x := bounds.position.x if center.x < 0.0 else bounds.position.x + bounds.size.x
		hinge_local_position = Vector3(side_x, center.y, bounds.position.z)
	var hinge_world_position := to_global(hinge_local_position)
	var original_global_transform := door.global_transform
	var hinge := Node3D.new()
	hinge.name = "%s_Hinge" % door.name
	parent.add_child(hinge)
	hinge.global_transform = Transform3D(global_transform.basis.orthonormalized(), hinge_world_position)
	parent.remove_child(door)
	hinge.add_child(door)
	door.global_transform = original_global_transform
	return hinge

func _collect_wheel_nodes(root: Node, inside_wheel: bool) -> void:
	for child in root.get_children():
		if not child is Node3D:
			continue
		var node := child as Node3D
		var wheel_name := node.name.to_lower()
		var is_candidate := false
		if not inside_wheel:
			is_candidate = wheel_name.contains("wheel") or wheel_name.contains("tire") or wheel_name.contains("tyre") or wheel_name.contains("roue") or wheel_name.contains("pneu")
			for excluded in ["steering", "volant", "arch", "flare", "well", "fender", "mudguard", "cover", "guard", "plate", "spare"]:
				if wheel_name.contains(excluded):
					is_candidate = false
					break
			# Certains GLB donnent des noms génériques aux meshes des pneus.
			# On les repère aussi par leur forme et leur position basse aux quatre coins.
			if not is_candidate and node is MeshInstance3D:
				var bounds := _get_subtree_world_aabb(node)
				var dimensions := bounds.size
				var largest := maxf(dimensions.x, maxf(dimensions.y, dimensions.z))
				var smallest := minf(dimensions.x, minf(dimensions.y, dimensions.z))
				var center := to_local(bounds.get_center())
				is_candidate = largest >= 0.34 and largest <= 1.12 and smallest >= 0.12 and smallest <= 0.48 and center.y < 0.85 and absf(center.x) > 0.48 and absf(center.z) > 0.72
		if is_candidate and _create_wheel_pivot(node):
			continue
		# Un parent nommé "wheels" peut contenir plusieurs roues et avoir
		# une boîte englobante de la taille du véhicule : on explore ses enfants.
		_collect_wheel_nodes(node, inside_wheel)


func _create_wheel_pivot(wheel_node: Node3D) -> bool:
	var original_parent := wheel_node.get_parent()
	if original_parent == null:
		return false
	var world_bounds := _get_subtree_world_aabb(wheel_node)
	if world_bounds.size.length_squared() < 0.0001:
		return false
	var dimensions := world_bounds.size
	var largest_dimension := maxf(dimensions.x, maxf(dimensions.y, dimensions.z))
	var smallest_dimension := minf(dimensions.x, minf(dimensions.y, dimensions.z))
	# Une roue individuelle mesure moins d'environ 1,4 m. Les blocs
	# contenant tout le véhicule et les petites plaques de secours sont exclus.
	if largest_dimension > maximum_wheel_dimension or smallest_dimension < minimum_wheel_dimension:
		return false
	var wheel_center := world_bounds.get_center()
	var original_global := wheel_node.global_transform
	var pivot := Node3D.new()
	pivot.name = "%s_RotationPivot" % wheel_node.name
	original_parent.add_child(pivot)
	pivot.global_transform = Transform3D(global_transform.basis.orthonormalized(), wheel_center)
	original_parent.remove_child(wheel_node)
	pivot.add_child(wheel_node)
	wheel_node.global_transform = original_global
	_wheel_nodes.append(pivot)
	_wheel_base_basis.append(pivot.transform.basis.orthonormalized())
	_wheel_local_positions.append(to_local(wheel_center))
	# Le diamètre réel du pneu dans le GLB sert à calibrer la roue physique.
	_wheel_visual_radii.append(maxf(dimensions.y, dimensions.z) * 0.5)
	return true


func _get_subtree_world_aabb(root: Node) -> AABB:
	var result := AABB()
	var found := false
	if root is MeshInstance3D:
		var mesh_node := root as MeshInstance3D
		if mesh_node.mesh != null:
			var local_bounds := mesh_node.mesh.get_aabb()
			for corner_index in range(8):
				var corner := Vector3(
					local_bounds.position.x + (local_bounds.size.x if (corner_index & 1) != 0 else 0.0),
					local_bounds.position.y + (local_bounds.size.y if (corner_index & 2) != 0 else 0.0),
					local_bounds.position.z + (local_bounds.size.z if (corner_index & 4) != 0 else 0.0)
				)
				var world_corner := mesh_node.global_transform * corner
				if not found:
					result = AABB(world_corner, Vector3.ZERO)
					found = true
				else:
					result = result.expand(world_corner)
	for child in root.get_children():
		var child_bounds := _get_subtree_world_aabb(child)
		if child_bounds.size.length_squared() > 0.0001:
			if not found:
				result = child_bounds
				found = true
			else:
				result = result.merge(child_bounds)
	return result

func _classify_wheels() -> void:
	_wheel_is_front.clear()
	_wheel_is_steering.clear()
	_wheel_is_driven.clear()
	_wheel_is_left.clear()
	if _wheel_nodes.is_empty():
		return
	var min_z := INF
	var max_z := -INF
	for local_position in _wheel_local_positions:
		min_z = minf(min_z, local_position.z)
		max_z = maxf(max_z, local_position.z)
	# Le véhicule regarde vers -Z : les roues les plus en avant ont le Z
	# le plus faible. La classification reste indépendante de l'ordre des meshes.
	var middle_z := (min_z + max_z) * 0.5
	for local_position in _wheel_local_positions:
		var is_front_axle := local_position.z < middle_z
		var is_steering := false
		match steering_axle:
			0:
				is_steering = is_front_axle
			1:
				is_steering = not is_front_axle
			_:
				is_steering = false
		var is_driven := false
		match drive_axle:
			0:
				is_driven = is_front_axle
			1:
				is_driven = not is_front_axle
			2:
				is_driven = true
			_:
				is_driven = false
		_wheel_is_front.append(is_front_axle)
		_wheel_is_steering.append(is_steering)
		_wheel_is_driven.append(is_driven)
		_wheel_is_left.append(local_position.x < 0.0)

	# Les configurations à quatre roues doivent avoir une roue à chaque coin.
	# Les véhicules à trois roues (certains chariots) restent acceptés.
	if _wheel_nodes.size() == 4:
		var front_left := 0
		var front_right := 0
		var rear_left := 0
		var rear_right := 0
		for i in range(_wheel_nodes.size()):
			if _wheel_is_front[i]:
				if _wheel_is_left[i]:
					front_left += 1
				else:
					front_right += 1
			else:
				if _wheel_is_left[i]:
					rear_left += 1
				else:
					rear_right += 1
		if front_left != 1 or front_right != 1 or rear_left != 1 or rear_right != 1:
			push_warning("Véhicule : les quatre roues ne forment pas exactement une roue à chaque coin.")
	elif _wheel_nodes.size() < 2:
		push_warning("Véhicule : %d roue(s) détectée(s) ; vérifiez la hiérarchie du modèle 3D." % _wheel_nodes.size())
	else:
		var front_count := 0
		var rear_count := 0
		for is_front_axle in _wheel_is_front:
			if is_front_axle:
				front_count += 1
			else:
				rear_count += 1
		if front_count == 0 or rear_count == 0:
			push_warning("Véhicule : impossible d'identifier les deux essieux à partir des pivots détectés.")

func _derive_wheel_geometry() -> void:
	# Les positions des roues du GLB priment sur les valeurs génériques du profil.
	# C'est particulièrement utile pour les modèles de tailles différentes et les camions multi-essieux.
	var front_z_sum := 0.0
	var rear_z_sum := 0.0
	var front_count := 0
	var rear_count := 0
	var front_min_x := INF
	var front_max_x := -INF
	var rear_min_x := INF
	var rear_max_x := -INF
	for wheel_index in range(_wheel_local_positions.size()):
		var wheel_position := _wheel_local_positions[wheel_index]
		if _wheel_is_front[wheel_index]:
			front_z_sum += wheel_position.z
			front_count += 1
			front_min_x = minf(front_min_x, wheel_position.x)
			front_max_x = maxf(front_max_x, wheel_position.x)
		else:
			rear_z_sum += wheel_position.z
			rear_count += 1
			rear_min_x = minf(rear_min_x, wheel_position.x)
			rear_max_x = maxf(rear_max_x, wheel_position.x)

	if front_count > 0 and rear_count > 0:
		var front_center_z := front_z_sum / float(front_count)
		var rear_center_z := rear_z_sum / float(rear_count)
		wheel_base = maxf(1.0, absf(front_center_z - rear_center_z))
	if front_count > 1:
		front_track = maxf(0.8, front_max_x - front_min_x)
	if rear_count > 1:
		rear_track = maxf(0.8, rear_max_x - rear_min_x)

	if not _wheel_visual_radii.is_empty():
		var radius_sum := 0.0
		for radius in _wheel_visual_radii:
			radius_sum += radius
		wheel_radius = clampf(radius_sum / float(_wheel_visual_radii.size()), 0.18, 0.85)

	print("Géométrie roues GLB | empattement %.2f m | voies %.2f / %.2f m | rayon moyen %.2f m | rayons individuels %s" % [wheel_base, front_track, rear_track, wheel_radius, str(_wheel_visual_radii)])


func _ackermann_angle(is_left: bool, axle_track: float) -> float:
	if absf(_steering_angle) < 0.001:
		return 0.0
	var radius := wheel_base / maxf(absf(tan(_steering_angle)), 0.001)
	var inner_radius := maxf(0.5, radius - axle_track * 0.5)
	var outer_radius := radius + axle_track * 0.5
	var is_inner := (_steering_angle > 0.0 and is_left) or (_steering_angle < 0.0 and not is_left)
	var angle := atan(wheel_base / (inner_radius if is_inner else outer_radius))
	return signf(_steering_angle) * angle

func _update_wheel_animation() -> void:
	var spin_axis := wheel_spin_axis.normalized()
	var steer_axis := wheel_steer_axis.normalized()
	if spin_axis.length_squared() < 0.9:
		spin_axis = Vector3.RIGHT
	if steer_axis.length_squared() < 0.9:
		steer_axis = Vector3.UP
	for i in range(_wheel_nodes.size()):
		var steering_angle := 0.0
		if _wheel_is_steering[i]:
			var axle_wheel_count := 0
			for j in range(_wheel_nodes.size()):
				if _wheel_is_front[j] == _wheel_is_front[i]:
					axle_wheel_count += 1
			var axle_track := front_track if _wheel_is_front[i] else rear_track
			# Une roue centrale seule (tricycle ou transpalette) n'a pas
			# besoin de correction Ackermann gauche/droite.
			if axle_wheel_count > 1:
				steering_angle = _ackermann_angle(_wheel_is_left[i], axle_track)
			else:
				steering_angle = _steering_angle
			steering_angle *= wheel_steer_visual_multiplier
		# Les pivots ont été alignés avec le châssis lors de leur création.
		# Le même angle que la roue physique dirige donc le pneu dans le bon sens.
		var steering_basis := Basis(steer_axis, steering_angle)
		var rolling_basis := Basis(spin_axis, _wheel_roll_angle)
		_wheel_nodes[i].transform.basis = (_wheel_base_basis[i] * steering_basis * rolling_basis).orthonormalized()


func _update_wheel_visual_suspension() -> void:
	# Les meshes GLB sont attachés au châssis et ne suivent pas la course
	# des VehicleWheel3D. Un rayon recale chaque pneu visuel sur le sol.
	if _wheel_nodes.is_empty() or _physics_wheels.is_empty():
		return
	var space := get_world_3d().direct_space_state
	var rest_length := float(_vehicle_profile.get("wheel_rest_length_m", 0.22))
	var travel := float(_vehicle_profile.get("suspension_travel_m", 0.20))
	for index in range(mini(_wheel_nodes.size(), _physics_wheels.size())):
		var physics_wheel := _physics_wheels[index]
		var visual_pivot := _wheel_nodes[index]
		if not is_instance_valid(physics_wheel) or not is_instance_valid(visual_pivot):
			continue
		var radius := wheel_radius
		if index < _wheel_visual_radii.size():
			radius = clampf(_wheel_visual_radii[index], 0.18, 0.85)
		var up := global_transform.basis.y.normalized()
		var anchor := global_transform * (_wheel_local_positions[index] + Vector3.UP * rest_length)
		var ray_end := anchor - up * (rest_length + travel + radius)
		var query := PhysicsRayQueryParameters3D.create(anchor + up * 0.08, ray_end, collision_mask, [get_rid()])
		query.collide_with_areas = false
		var hit := space.intersect_ray(query)
		var suspension_length := rest_length + travel
		if not hit.is_empty():
			var ground_position: Vector3 = hit["position"]
			suspension_length = clampf((anchor - ground_position).dot(up) - radius, maxf(rest_length - travel, 0.0), rest_length + travel)
		visual_pivot.global_position = anchor - up * suspension_length

func _setup_brake_lights(model_root: Node3D) -> void:
	_brake_lamp_materials.clear()
	_headlamp_materials.clear()
	_brake_lights.clear()
	_reverse_lights.clear()
	_headlights.clear()

	# Les feux rouges sont appliqués aux vrais matériaux arrière du GLB.
	for candidate in model_root.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := candidate as MeshInstance3D
		if mesh_node == null or mesh_node.mesh == null:
			continue
		for surface_index in range(mesh_node.mesh.get_surface_count()):
			var source_material := mesh_node.get_active_material(surface_index)
			if source_material == null or not (source_material is StandardMaterial3D):
				continue
			var material_key := (mesh_node.name + " " + source_material.resource_name).to_lower()
			var is_brake_lamp := (
				material_key.contains("lamp_rear") or material_key.contains("brake")
				or material_key.contains("tail") or material_key.contains("stop")
			)
			var is_headlamp := material_key.contains("headlight") or material_key.contains("head_lamp") or material_key.contains("lamp_front")
			if not is_brake_lamp and not is_headlamp:
				continue
			var lamp_material := (source_material as StandardMaterial3D).duplicate() as StandardMaterial3D
			lamp_material.emission_enabled = true
			lamp_material.emission = Color("#ff2418") if is_brake_lamp else Color(1.0, 0.94, 0.82)
			if lamp_material.emission_texture != null:
				lamp_material.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
			lamp_material.emission_energy_multiplier = 0.0
			mesh_node.set_surface_override_material(surface_index, lamp_material)
			if is_brake_lamp:
				_brake_lamp_materials.append(lamp_material)
			else:
				_headlamp_materials.append(lamp_material)

	var bounds := _get_subtree_vehicle_local_aabb(model_root)
	if bounds.size.length_squared() < 0.01:
		push_warning("Véhicule : impossible de calculer les positions des phares.")
		return

	var width := maxf(bounds.size.x, 1.4)
	var lamp_y := bounds.position.y + bounds.size.y * 0.56
	var front_z := bounds.position.z - 0.03
	var rear_z := bounds.position.z + bounds.size.z + 0.03
	var needs_headlamp_lenses := _headlamp_materials.is_empty()
	var needs_tail_lenses := _brake_lamp_materials.is_empty()

	for side in [-1.0, 1.0]:
		if needs_headlamp_lenses:
			_headlamp_materials.append(_add_lamp_lens(Vector3(side * width * 0.29, lamp_y, front_z), Color(1.0, 0.94, 0.82)))
		if needs_tail_lenses:
			_brake_lamp_materials.append(_add_lamp_lens(Vector3(side * width * 0.31, lamp_y, rear_z), Color(1.0, 0.045, 0.025)))
		# Feux rouges de position/freinage : au niveau du bloc optique arrière.
		var tail_light := OmniLight3D.new()
		tail_light.name = "RearRedLight_%s" % ("L" if side < 0.0 else "R")
		tail_light.light_color = Color(1.0, 0.045, 0.025)
		tail_light.light_energy = 0.0
		tail_light.omni_range = 3.8
		tail_light.omni_attenuation = 1.35
		tail_light.shadow_enabled = false
		tail_light.position = Vector3(side * width * 0.31, lamp_y, rear_z)
		add_child(tail_light)
		_brake_lights.append(tail_light)

		# Feux blancs de recul : placés au pare-chocs arrière, jamais sous le châssis.
		var reverse_light := OmniLight3D.new()
		reverse_light.name = "ReverseLight_%s" % ("L" if side < 0.0 else "R")
		reverse_light.light_color = Color(0.88, 0.95, 1.0)
		reverse_light.light_energy = 0.0
		reverse_light.omni_range = 5.2
		reverse_light.omni_attenuation = 1.25
		reverse_light.shadow_enabled = false
		reverse_light.position = Vector3(side * width * 0.17, lamp_y, rear_z + 0.025)
		add_child(reverse_light)
		_reverse_lights.append(reverse_light)

		# Phares avant orientés vers l'avant du véhicule (-Z).
		var headlight := SpotLight3D.new()
		headlight.name = "FrontHeadlight_%s" % ("L" if side < 0.0 else "R")
		headlight.light_color = Color(1.0, 0.94, 0.82)
		headlight.light_energy = 0.0
		headlight.spot_range = 34.0
		headlight.spot_angle = 38.0
		headlight.spot_attenuation = 1.1
		headlight.shadow_enabled = false
		headlight.position = Vector3(side * width * 0.29, lamp_y, front_z)
		headlight.rotation.x = -0.12
		add_child(headlight)
		_headlights.append(headlight)


func _add_lamp_lens(at: Vector3, color: Color) -> StandardMaterial3D:
	var lens := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.16, 0.08, 0.025)
	lens.mesh = mesh
	lens.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = color * 0.35
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 0.0
	lens.material_override = material
	add_child(lens)
	return material


func _update_brake_lights(brake_input: float, speed_before: float, delta: float) -> void:
	var speed_now := absf(current_speed)
	var deceleration := (speed_before - speed_now) / maxf(delta, 0.0001)
	var braking := player_driving and (
		brake_input > 0.04 or (speed_before > 1.2 and deceleration > 1.0 and speed_now > 0.8)
	)
	for light in _brake_lights:
		if is_instance_valid(light):
			light.light_energy = 2.6 if braking else (0.42 if player_driving else 0.0)
	for material in _brake_lamp_materials:
		material.emission_energy_multiplier = 2.8 if braking else (0.45 if player_driving else 0.0)

	for light in _headlights:
		if is_instance_valid(light):
			light.light_energy = 3.2 if player_driving else 0.0
	for material in _headlamp_materials:
		material.emission_energy_multiplier = 2.2 if player_driving else 0.0

	var reversing := player_driving and current_speed < -0.25
	for light in _reverse_lights:
		if is_instance_valid(light):
			light.light_energy = 1.9 if reversing else 0.0


func _update_tire_grip() -> void:
	var tire_grip: Dictionary = _vehicle_profile.get("tire_grip", {})
	var dry_grip := maxf(float(tire_grip.get("asphalt", 1.0)), 0.1)
	var wet_grip := maxf(float(tire_grip.get("wet", dry_grip)), 0.1)
	var wet_factor := lerpf(1.0, wet_grip / dry_grip, _rain_splash_intensity)
	var base_friction := float(_vehicle_profile.get("wheel_friction_slip", 3.8)) * 1.18
	for wheel in _physics_wheels:
		wheel.wheel_friction_slip = base_friction * wet_factor


# Le volant et sa colonne procéduraux ont été retirés : leur position fixe
# les plaçait devant le pare-brise sur les modèles GLB tournés.
func _setup_vehicle_cameras() -> void:
	var model := get_node_or_null(vehicle_model_path) as Node3D
	if model != null:
		var bounds := _get_subtree_vehicle_local_aabb(model)
		if bounds.size.length_squared() > 0.01:
			var center := bounds.get_center()
			var width := maxf(bounds.size.x, 1.6)
			var length := maxf(bounds.size.z, 3.2)
			var height := maxf(bounds.size.y, 1.2)
			_camera_chase_position = Vector3(center.x, center.y + height * 0.78, center.z + length * 0.05)
			_camera_cockpit_position = Vector3(-width * 0.18, bounds.position.y + height * 0.72, bounds.position.z + length * 0.42)
			_camera_default_distance = clampf(length * 0.92, 4.2, 6.0)


	_camera_pivot = Node3D.new()
	_camera_pivot.name = "VehicleCameraPivot"
	_camera_pivot.position = _camera_chase_position
	add_child(_camera_pivot)
	_camera_arm = SpringArm3D.new()
	_camera_arm.name = "ChaseSpringArm"
	_camera_arm.spring_length = _camera_default_distance
	_camera_arm.margin = 0.25
	_camera_arm.add_excluded_object(get_rid())
	_camera_pivot.add_child(_camera_arm)
	_chase_camera = Camera3D.new()
	_chase_camera.name = "ChaseCamera"
	_chase_camera.fov = 72.0
	_camera_arm.add_child(_chase_camera)
	_cockpit_camera = Camera3D.new()
	_cockpit_camera.name = "CockpitCamera"
	_cockpit_camera.position = _camera_cockpit_position
	_cockpit_camera.fov = 78.0
	add_child(_cockpit_camera)



func _update_vehicle_camera(delta: float) -> void:
	if _camera_mode == 2 or _camera_pivot == null:
		return
	var look := Input.get_vector("camera_look_left", "camera_look_right", "camera_look_up", "camera_look_down")
	if look.length_squared() > 0.0001:
		_camera_orbit_yaw = wrapf(_camera_orbit_yaw - look.x * _camera_look_sensitivity * delta, -PI, PI)
		_camera_orbit_pitch = clampf(_camera_orbit_pitch - look.y * _camera_look_sensitivity * delta, -0.62, 0.28)
		_camera_pivot.rotation = Vector3(_camera_orbit_pitch, _camera_orbit_yaw, 0.0)
		_cinematic_time = 0.0
	elif _camera_mode == 3:
		_cinematic_time += delta
		_camera_pivot.rotation.y = _camera_orbit_yaw + sin(_cinematic_time * 0.22) * 0.72


func _setup_vehicle_audio() -> void:
	_engine_audio = AudioStreamPlayer.new()
	_engine_audio.name = "EngineLoop"
	_engine_audio.stream = _build_vehicle_tone(1.0, 48.0, 96.0, true)
	_engine_audio.volume_db = -17.0
	add_child(_engine_audio)
	_starter_audio = AudioStreamPlayer.new()
	_starter_audio.name = "EngineStarter"
	_starter_audio.stream = _build_vehicle_tone(0.48, 72.0, 145.0, false)
	_starter_audio.volume_db = -9.0
	add_child(_starter_audio)
	_brake_audio = AudioStreamPlayer.new()
	_brake_audio.name = "BrakeSqueal"
	_brake_audio.stream = _build_vehicle_tone(0.8, 690.0, 1040.0, true)
	_brake_audio.volume_db = -25.0
	add_child(_brake_audio)


func _build_vehicle_tone(duration: float, base_frequency: float, harmonic: float, looping: bool) -> AudioStreamWAV:
	var sample_rate := 22050
	var sample_count := maxi(1, int(sample_rate * duration))
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	for i in range(sample_count):
		var time := float(i) / float(sample_rate)
		var envelope := 1.0
		if not looping:
			envelope = minf(1.0, time * 18.0) * pow(maxf(0.0, 1.0 - time / duration), 1.7)
		var wave := sin(TAU * base_frequency * time) * 0.48 + sin(TAU * harmonic * time) * 0.20
		if looping and base_frequency < 100.0:
			wave += sin(TAU * 24.0 * time) * 0.16
		else:
			wave += sin(TAU * (harmonic * 1.37) * time) * 0.10
		bytes.encode_s16(i * 2, int(clampf(wave * envelope, -1.0, 1.0) * 26000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = bytes
	if looping:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = sample_count
	return stream


func _update_vehicle_audio(throttle: float, _brake: float) -> void:
	if not player_driving:
		if _engine_audio.playing:
			_engine_audio.stop()
		if _brake_audio.playing:
			_brake_audio.stop()
		_engine_rpm_ratio = 0.0
		return
	if not _engine_audio.playing:
		_engine_audio.play()
	var speed_ratio := clampf(absf(current_speed) / max_speed, 0.0, 1.0)
	# Le régime réagit à la pédale même à l'arrêt, puis suit la vitesse du véhicule.
	var target_rpm_ratio := clampf(speed_ratio * 0.72 + throttle * 0.48, 0.0, 1.0)
	_engine_rpm_ratio = move_toward(_engine_rpm_ratio, target_rpm_ratio, 2.4 * get_physics_process_delta_time())
	_engine_audio.pitch_scale = lerpf(0.78, 2.05, _engine_rpm_ratio)
	_engine_audio.volume_db = -18.0 + throttle * 2.5
	var skid_intensity := float(_tire_skid_effects.get("intensity")) if is_instance_valid(_tire_skid_effects) else 0.0
	if skid_intensity > 0.05:
		_brake_audio.volume_db = lerpf(-30.0, -17.0, skid_intensity)
		_brake_audio.pitch_scale = lerpf(0.85, 1.15, skid_intensity)
		if not _brake_audio.playing:
			_brake_audio.play()
	elif _brake_audio.playing:
		_brake_audio.stop()


func _setup_driving_lesson() -> void:
	_tutorial_steps = [
		"1 / DÉMARRER\nAppuie sur W (clavier) ou RT (manette) progressivement pour démarrer le véhicule. La vitesse s'affiche en km/h.",
		"2 / ACCÉLÉRER\nMaintiens W ou RT. La vitesse augmente progressivement : relâche pour laisser le véhicule ralentir.",
		"3 / TOURNER\nUtilise A et D ou le stick gauche. À grande vitesse, braque moins fort pour garder le contrôle.",
		"4 / FREINER\nMaintiens S ou LT pour ralentir. À l'arrêt, maintenir S ou LT engage la marche arrière. Espace active le frein à main arrière.",
		"5 / CAMÉRAS\nAppuie sur C pour passer de la vue proche à la vue éloignée, au cockpit puis à la vue cinématique.",
		"6 / QUITTER LE VÉHICULE\nAppuie sur F ou Y (manette) pour sortir. Arrête-toi avant de quitter le véhicule."
	]
	var panel := PanelContainer.new()
	panel.name = "DrivingLesson"
	panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	panel.position = Vector2(-220, 22)
	panel.custom_minimum_size = Vector2(440, 0)
	panel.visible = false
	_hud_layer.add_child(panel)
	_tutorial_panel = panel
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = "ÉCOLE DE CONDUITE — VÉHICULE"
	heading.add_theme_font_size_override("font_size", 17)
	column.add_child(heading)
	_tutorial_label = Label.new()
	_tutorial_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tutorial_label.custom_minimum_size = Vector2(400, 76)
	column.add_child(_tutorial_label)
	var buttons := HBoxContainer.new()
	column.add_child(buttons)
	var next_button := Button.new()
	next_button.text = "SUIVANT"
	next_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_button.pressed.connect(_next_tutorial_step)
	buttons.add_child(next_button)
	var close_button := Button.new()
	close_button.text = "IGNORER"
	close_button.pressed.connect(_hide_driving_lesson)
	buttons.add_child(close_button)


func _next_tutorial_step() -> void:
	_tutorial_index += 1
	if _tutorial_index >= _tutorial_steps.size():
		_hide_driving_lesson()
		return
	_tutorial_label.text = _tutorial_steps[_tutorial_index]


func _hide_driving_lesson() -> void:
	if _tutorial_panel != null:
		_tutorial_panel.visible = false


func _show_driving_lesson() -> void:
	if _tutorial_panel == null:
		return
	_tutorial_index = 0
	_tutorial_label.text = _tutorial_steps[_tutorial_index]
	_tutorial_panel.visible = true

func _setup_vehicle_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "VehicleDashboard"
	_hud_layer.layer = 8
	_hud_layer.visible = false
	add_child(_hud_layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(22, 150)
	panel.custom_minimum_size = Vector2(190, 100)
	_hud_layer.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	panel.add_child(column)
	_hud_speed = Label.new()
	_hud_speed.add_theme_font_size_override("font_size", 24)
	_hud_speed.text = "0 km/h"
	column.add_child(_hud_speed)
	_hud_odo = Label.new()
	_hud_odo.text = "ODO 0.0 km"
	column.add_child(_hud_odo)
	_hud_camera = Label.new()
	_hud_camera.text = CAMERA_NAMES[0]
	column.add_child(_hud_camera)
	_update_vehicle_hud()

func _update_vehicle_hud() -> void:
	if _hud_speed == null:
		return
	_hud_speed.text = "%03d km/h" % int(round(absf(current_speed) * 3.6))
	_hud_odo.text = "ODO  %.1f km" % (odometer_meters / 1000.0)
	_hud_camera.text = CAMERA_NAMES[_camera_mode]

func _set_camera_mode(mode: int) -> void:
	_camera_mode = clampi(mode, 0, CAMERA_NAMES.size() - 1)
	if _chase_camera == null or _cockpit_camera == null:
		return
	if _camera_mode == 2:
		_chase_camera.current = false
		_cockpit_camera.make_current()
	else:
		_cockpit_camera.current = false
		_chase_camera.make_current()
		if _camera_mode == 0:
			_camera_pivot.position = _camera_chase_position
			_camera_orbit_pitch = -0.12
			_camera_orbit_yaw = 0.0
			_camera_pivot.rotation = Vector3(_camera_orbit_pitch, _camera_orbit_yaw, 0.0)
			_camera_arm.spring_length = _camera_default_distance
		elif _camera_mode == 1:
			_camera_pivot.position = _camera_chase_position + Vector3(0.0, 0.18, 0.0)
			_camera_orbit_pitch = -0.10
			_camera_orbit_yaw = 0.0
			_camera_pivot.rotation = Vector3(_camera_orbit_pitch, _camera_orbit_yaw, 0.0)
			_camera_arm.spring_length = _camera_default_distance * 1.65
		else:
			_camera_pivot.position = _camera_chase_position + Vector3(0.0, 0.35, 0.0)
			_camera_orbit_pitch = -0.22
			_camera_orbit_yaw = 0.0
			_camera_pivot.rotation = Vector3(_camera_orbit_pitch, _camera_orbit_yaw, 0.0)
			_camera_arm.spring_length = _camera_default_distance * 1.45
	_update_vehicle_hud()

func enter_vehicle() -> void:
	freeze = false
	player_driving = true
	_hud_layer.visible = true
	_starter_audio.play()
	_show_driving_lesson()
	current_speed = linear_velocity.dot(-global_transform.basis.z.normalized())
	_last_odometer_position = global_position
	engine_force = 0.0
	brake = 0.0
	steering = 0.0
	_steering_angle = 0.0
	_steering_input = 0.0
	_set_camera_mode(_camera_mode)

func exit_vehicle() -> void:
	player_driving = false
	_hud_layer.visible = false
	_hide_driving_lesson()
	_update_vehicle_audio(0.0, 0.0)
	current_speed = linear_velocity.dot(-global_transform.basis.z.normalized())
	engine_force = 0.0
	brake = service_brake * 1.8
	steering = 0.0
	_steering_angle = 0.0
	_steering_input = 0.0
	_smoothed_throttle = 0.0
	# Laisser la suspension travailler à l'arrêt ; le frein de maintien immobilise le véhicule.
	freeze = false
	can_sleep = true
	sleeping = false
