extends CharacterBody3D
## Déplacement troisième personne : marche, course, saut, escalade de rebords et véhicules.

@export var move_speed: float = 4.8
@export_enum("femme", "homme") var character_gender: String = "femme"
@export_range(1, 100, 1) var character_age: int = 28
@export var sprint_speed: float = 8.8
@export var acceleration: float = 18.0
@export var air_control: float = 5.0
@export var jump_velocity: float = 4.2
@export var turn_speed: float = 13.0
@export var mouse_sensitivity: float = 0.0025
@export var gamepad_look_sensitivity: float = 2.2
@export var gamepad_deadzone: float = 0.18
@export var climb_forward_distance: float = 0.85
@export var climb_height: float = 1.55
@export var aim_camera_distance: float = 2.45
@export var shoot_cooldown: float = 0.22
@export var shoot_range: float = 90.0
@export var muzzle_flash_duration: float = 0.055
@export var magazine_capacity: int = 12
@export var reload_duration: float = 1.15

@onready var camera_pivot: Node3D = $CameraPivot
@onready var player_camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var character_visual: Node3D = $Visual
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
@export_range(0.0, 0.3, 0.01) var coyote_time: float = 0.14
@export_range(0.0, 0.3, 0.01) var jump_buffer_time: float = 0.14
var _coyote_time_left: float = 0.0
var _jump_buffer_left: float = 0.0
var camera_pitch: float = -0.18
var _vehicle: VehicleController
var _vehicle_entry_uses_passenger_door := false
var _jump_was_pressed := false
var _interaction_busy := false
var _climbing := false
var _climb_target := Vector3.ZERO
var _running := false
var _aiming := false
var _shoot_cooldown_left := 0.0
var _shoot_animation_left := 0.0
var _default_camera_distance: float
var _default_camera_offset := Vector3.ZERO
var _muzzle_light: OmniLight3D
var _aim_reticle: Label
var _was_on_floor := false
var _land_animation_left := 0.0
var _ammo := 12
var _reload_time_left := 0.0
var _reloading := false
var _reload_animation_left := 0.0
var _jump_animation_left := 0.0
var _ammo_label: Label
var _hit_marker: Label
var _hit_marker_left := 0.0
var _interaction_prompt: Label
var _nearby_interactable: Node
var _foot_splash: CPUParticles3D
var _foot_splash_intensity: float = 0.0
var _foot_splash_cooldown: float = 0.0
var _foot_splash_side: float = -1.0
var _world_spawn_ready := false
var _identity_motion_profile: Dictionary = {}
var _grass_step_player: AudioStreamPlayer3D
var _grass_step_cooldown: float = 0.0
var _blocked_motion_time: float = 0.0
var _stuck_recovery_cooldown: float = 0.0
var _void_recovery_cooldown: float = 0.0

func _ready() -> void:
	add_to_group("player")
	# Le joueur doit continuer à recevoir les commandes même si un menu a laissé
	# le SceneTree en pause ou désactivé le traitement hérité.
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process_input(true)
	# Tolérance aux petites ruptures entre surfaces et aux joints de collision.
	up_direction = Vector3.UP
	floor_max_angle = deg_to_rad(50.0)
	floor_snap_length = 0.35
	floor_stop_on_slope = true
	floor_constant_speed = true
	safe_margin = 0.02
	max_slides = 8
	# WorldMap contrôle l'activation physique pendant la construction du terrain.
	# Ne pas réactiver ici : cela annulerait son set_physics_process(false).
	if not Input.joy_connection_changed.is_connected(_on_joy_connection_changed):
		Input.joy_connection_changed.connect(_on_joy_connection_changed)
	_log_connected_gamepads()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_was_on_floor = is_on_floor()
	_default_camera_distance = $CameraPivot/SpringArm3D.spring_length
	if character_visual.has_method("set_identity_profile"):
		character_visual.call("set_identity_profile", character_gender, character_age, get_instance_id())
	if character_visual.has_method("get_identity_motion_profile"):
		_identity_motion_profile = character_visual.call("get_identity_motion_profile") as Dictionary
	_default_camera_offset = camera_pivot.position
	# La caméra conserve son orientation indépendamment de la rotation du joueur.
	# Elle suit uniquement sa position : le stick gauche ne peut donc pas la faire pivoter.
	camera_pivot.top_level = true
	# Le modèle du joueur regarde vers +Z au repos ; le bras caméra doit rester derrière lui.
	camera_pivot.rotation.y = PI
	var player_spring_arm := $CameraPivot/SpringArm3D as SpringArm3D
	player_spring_arm.add_excluded_object(get_rid())
	_register_combat_inputs()
	_ammo = magazine_capacity
	_create_muzzle_flash()
	_setup_foot_rain_splash()
	_setup_grass_footsteps()
	await _wait_for_world_spawn()

func _wait_for_world_spawn() -> void:
	var world_map := get_parent().get_node_or_null("WorldMap")
	var waited := 0.0
	while waited < 30.0:
		if not is_inside_tree():
			return
		if world_map != null and world_map.has_method("is_terrain_ready") and world_map.call("is_terrain_ready") == true:
			if world_map.has_method("get_spawn_position"):
				var safe_spawn: Vector3 = world_map.call("get_spawn_position", global_position)
				if safe_spawn != Vector3.INF:
					global_position = safe_spawn
					velocity = Vector3.ZERO
					_world_spawn_ready = true
					print("LIBREVILLE STORIES | joueur placé sur la carte V01 : ", global_position)
					return
			else:
				_world_spawn_ready = true
				return
		await get_tree().create_timer(0.25).timeout
		waited += 0.25

	push_error("Joueur : carte V01 ou sol collisionné indisponible. Le joueur reste immobilisé pour éviter la chute dans le vide.")


func _log_connected_gamepads() -> void:
	for device in Input.get_connected_joypads():
		print("LIBREVILLE STORIES | manette : %s (ID %d)" % [Input.get_joy_name(device), device])

func _on_joy_connection_changed(device: int, connected: bool) -> void:
	print("LIBREVILLE STORIES | manette %s (ID %d)" % ["connectée" if connected else "déconnectée", device])
	if connected:
		_jump_was_pressed = false

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F9:
		_recover_from_void(true)
		get_viewport().set_input_as_handled()
		return
	# Une touche redonne le focus de capture à la caméra après une interaction UI.
	if event is InputEventKey and event.pressed and not event.echo and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		if event.keycode != KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and _vehicle == null:
		# La caméra reste pilotable même si le curseur a été libéré par un menu.
		camera_pivot.rotation.y -= event.relative.x * mouse_sensitivity
		camera_pitch = clampf(camera_pitch - event.relative.y * mouse_sensitivity, -0.85, 0.35)
		camera_pivot.rotation.x = camera_pitch
	if event.is_action_pressed("ui_cancel") and event is InputEventKey:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event.is_action_pressed("interact"):
		_try_interact()
	if event.is_action_pressed("enter_exit_vehicle"):
		if not _interaction_busy:
			_toggle_vehicle()

func _physics_process(delta: float) -> void:
	_void_recovery_cooldown = maxf(0.0, _void_recovery_cooldown - delta)
	if _world_spawn_ready and global_position.y < -8.0 and _void_recovery_cooldown <= 0.0:
		_recover_from_void(false)
	if not _world_spawn_ready:
		velocity = Vector3.ZERO
		return
	_update_gamepad_camera(delta)
	if _vehicle != null:
		_aiming = false
		global_position = _vehicle.get_driver_seat_position()
		global_rotation = Vector3(0.0, _vehicle.global_rotation.y, 0.0)
		character_visual.rotation.y = PI
		character_visual.rotation.z = lerpf(character_visual.rotation.z, -_vehicle._steering_input * 0.12, clampf(delta * 5.0, 0.0, 1.0))
		character_visual.call("play_vehicle_motion")
		_update_aim_camera(delta)
		velocity = Vector3.ZERO
		return
	_aiming = Input.is_action_pressed("aim")
	_update_aim_camera(delta)
	if _interaction_busy:
		return

	_update_interaction_target()
	_shoot_cooldown_left = maxf(0.0, _shoot_cooldown_left - delta)
	_shoot_animation_left = maxf(0.0, _shoot_animation_left - delta)
	_hit_marker_left = maxf(0.0, _hit_marker_left - delta)
	if is_instance_valid(_hit_marker):
		_hit_marker.visible = _hit_marker_left > 0.0
	_land_animation_left = maxf(0.0, _land_animation_left - delta)
	_reload_animation_left = maxf(0.0, _reload_animation_left - delta)
	_jump_animation_left = maxf(0.0, _jump_animation_left - delta)
	if _reloading:
		_reload_time_left = maxf(0.0, _reload_time_left - delta)
		_update_ammo_display()
		if _reload_time_left <= 0.0:
			_reloading = false
			_ammo = magazine_capacity
			_reload_animation_left = 0.3
			_update_ammo_display()
	if Input.is_action_just_pressed("reload"):
		_start_reload()
	var input_vector := _read_movement_input()
	var jump_pressed := Input.is_action_just_pressed("jump")

	# Coyote time : le joueur peut encore sauter un court instant lorsqu'un
	# joint entre deux matériaux fait perdre le contact au sol pendant une frame.
	if is_on_floor():
		_coyote_time_left = coyote_time
	else:
		_coyote_time_left = maxf(0.0, _coyote_time_left - delta)
	if jump_pressed:
		_jump_buffer_left = jump_buffer_time
	else:
		_jump_buffer_left = maxf(0.0, _jump_buffer_left - delta)

	if _climbing:
		_process_climb(delta)
		return

	# Le déplacement est relatif à l'orientation de la caméra, pas à celle du corps.
	# La caméra reste derrière le personnage pendant qu'il tourne vers sa destination.
	var camera_basis := camera_pivot.global_transform.basis
	var camera_forward := -camera_basis.z
	var camera_right := camera_basis.x
	camera_forward.y = 0.0
	camera_right.y = 0.0
	camera_forward = camera_forward.normalized()
	camera_right = camera_right.normalized()
	var move_direction := (camera_right * input_vector.x + camera_forward * -input_vector.y).normalized()
	_running = (Input.is_action_pressed("sprint") or Input.is_action_pressed("ui_select")) and bool(_identity_motion_profile.get("can_sprint", true))
	var speed_factor := float(_identity_motion_profile.get("run_speed" if _running else "walk_speed", 1.0))
	var target_speed := (sprint_speed if _running else move_speed) * speed_factor
	var control_rate := acceleration if is_on_floor() else air_control

	if jump_pressed and _try_start_climb():
		_jump_buffer_left = 0.0
		_process_climb(delta)
		return

	if bool(_identity_motion_profile.get("can_jump", true)) and _jump_buffer_left > 0.0 and (is_on_floor() or _coyote_time_left > 0.0):
		velocity.y = jump_velocity
		_jump_animation_left = 0.32
		_jump_buffer_left = 0.0
		_coyote_time_left = 0.0

	if not is_on_floor():
		velocity.y -= gravity * delta

	# Accélération vectorielle : conserve l'inertie lors des changements de
	# direction et freine plus franchement quand le joueur relâche les commandes.
	var horizontal_velocity := Vector3(velocity.x, 0.0, velocity.z)
	var target_velocity := move_direction * target_speed
	var profile_braking := float(_identity_motion_profile.get("stop_braking", 1.0))
	var braking_rate := clampf(acceleration * profile_braking, acceleration, acceleration * 2.8)
	var reversing_direction := horizontal_velocity.length_squared() > 0.04 and target_velocity.length_squared() > 0.04 and horizontal_velocity.dot(target_velocity) < 0.0
	var velocity_rate := control_rate
	if target_velocity.length_squared() <= 0.001:
		velocity_rate = braking_rate
	elif reversing_direction:
		velocity_rate = maxf(control_rate, braking_rate * 1.25)
	horizontal_velocity = horizontal_velocity.move_toward(target_velocity, velocity_rate * delta)
	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.z

	var turn_profile := float(_identity_motion_profile.get("turn_speed", 1.0))
	var turn_accel := float(_identity_motion_profile.get("turn_acceleration", turn_profile))
	var target_yaw := rotation.y
	var should_turn := false
	if move_direction.length_squared() > 0.001:
		target_yaw = atan2(move_direction.x, move_direction.z)
		should_turn = true
	if _aiming:
		var look_forward := -player_camera.global_transform.basis.z
		target_yaw = atan2(look_forward.x, look_forward.z)
		should_turn = true
	if should_turn:
		var yaw_difference := absf(wrapf(target_yaw - rotation.y, -PI, PI))
		var turn_rate := turn_speed * turn_profile * lerpf(0.72, 1.0, clampf(yaw_difference / PI, 0.0, 1.0))
		turn_rate *= lerpf(0.85, 1.0, clampf(turn_accel, 0.0, 1.0))
		rotation.y = lerp_angle(rotation.y, target_yaw, clampf(turn_rate * delta, 0.0, 1.0))

	var position_before_slide := global_position
	move_and_slide()
	_update_blocked_motion_recovery(delta, input_vector, move_direction, position_before_slide)
	# Déclenche aussi un saut mis en mémoire juste avant de retoucher le sol.
	if is_on_floor():
		_coyote_time_left = coyote_time
		if bool(_identity_motion_profile.get("can_jump", true)) and _jump_buffer_left > 0.0:
			velocity.y = jump_velocity
			_jump_animation_left = 0.32
			_jump_buffer_left = 0.0
			_coyote_time_left = 0.0
	_update_foot_rain_splash(delta)
	_update_grass_footsteps(delta)
	if not _was_on_floor and is_on_floor():
		_land_animation_left = 0.22
	_was_on_floor = is_on_floor()
	if _aiming and not _reloading and Input.is_action_pressed("shoot") and _shoot_cooldown_left <= 0.0 and is_on_floor():
		_fire_weapon()
	_update_character_animation()



## Lit les actions configurables en priorité, puis assure un secours clavier physique
## pour éviter qu'une configuration InputMap incomplète bloque entièrement le personnage.

## Débloque le personnage si une jonction de collisions se chevauche et absorbe
## tout son déplacement. Les petits déplacements de secours sont testés par le
## moteur physique avant application : ils ne traversent pas les murs.
func _update_blocked_motion_recovery(delta: float, input_vector: Vector2, move_direction: Vector3, previous_position: Vector3) -> void:
	_stuck_recovery_cooldown = maxf(0.0, _stuck_recovery_cooldown - delta)
	var moved := Vector2(global_position.x - previous_position.x, global_position.z - previous_position.z).length()
	var commanded := input_vector.length() > 0.28 and is_on_floor() and Vector2(velocity.x, velocity.z).length() > 1.0
	if not commanded or moved > 0.025:
		_blocked_motion_time = 0.0
		return
	_blocked_motion_time += delta
	if _blocked_motion_time < 0.95 or _stuck_recovery_cooldown > 0.0:
		return
	var side := Vector3(-move_direction.z, 0.0, move_direction.x).normalized()
	var candidates: Array[Vector3] = [
		move_direction * 0.34 + Vector3.UP * 0.20,
		move_direction * 0.34 + Vector3.UP * 0.38,
		side * 0.34,
		-side * 0.34,
		-move_direction * 0.28,
		move_direction * 0.22,
		Vector3.UP * 0.24
	]
	for offset in candidates:
		if offset.length_squared() <= 0.0001:
			continue
		if not test_move(global_transform, offset, null, safe_margin, true):
			global_position += offset
			velocity.x = 0.0
			velocity.z = 0.0
			_blocked_motion_time = 0.0
			_stuck_recovery_cooldown = 1.0
			print("LIBREVILLE STORIES | déplacement débloqué après chevauchement de collision : ", offset)
			return
	_blocked_motion_time = 0.55
	_stuck_recovery_cooldown = 0.35


func _read_movement_input() -> Vector2:
	# 1) Actions InputMap (clavier configurable et manette standard).
	var direction := Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	# 2) Secours manette : lecture directe du stick gauche sur TOUS les périphériques.
	# Cela évite qu'une manette identifiée 1, 2... reste ignorée par une action
	# InputMap enregistrée par erreur uniquement sur le périphérique 0.
	var strongest_pad := Vector2.ZERO
	for device in Input.get_connected_joypads():
		var pad_axis := Vector2(
			Input.get_joy_axis(device, JOY_AXIS_LEFT_X),
			Input.get_joy_axis(device, JOY_AXIS_LEFT_Y)
		)
		if pad_axis.length() > strongest_pad.length():
			strongest_pad = pad_axis
	if strongest_pad.length() < gamepad_deadzone:
		strongest_pad = Vector2.ZERO
	else:
		var strength := (strongest_pad.length() - gamepad_deadzone) / (1.0 - gamepad_deadzone)
		strongest_pad = strongest_pad.normalized() * clampf(strength, 0.0, 1.0)
	if strongest_pad.length() > direction.length():
		direction = strongest_pad

	# 3) Secours clavier direct : ZQSD/AZERTY, WASD/QWERTY et flèches.
	# On teste les codes physiques ET logiques pour couvrir les dispositions PC.
	if is_zero_approx(direction.x):
		var left_pressed := (
			Input.is_physical_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_Q)
			or Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_A)
			or Input.is_physical_key_pressed(KEY_LEFT)
		)
		var right_pressed := (
			Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_D)
			or Input.is_physical_key_pressed(KEY_RIGHT)
		)
		direction.x = float(right_pressed) - float(left_pressed)

	if is_zero_approx(direction.y):
		var forward_pressed := (
			Input.is_physical_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_Z)
			or Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_W)
			or Input.is_physical_key_pressed(KEY_UP)
		)
		var backward_pressed := (
			Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_S)
			or Input.is_physical_key_pressed(KEY_DOWN)
		)
		direction.y = float(backward_pressed) - float(forward_pressed)

	return direction.limit_length(1.0)


func _setup_foot_rain_splash() -> void:
	var weather := get_node_or_null("/root/WeatherManager")
	if weather != null:
		if weather.has_signal("weather_changed"):
			weather.weather_changed.connect(_on_foot_weather_changed)
		if weather.has_method("get_weather_state"):
			_on_foot_weather_changed(weather.call("get_weather_state"))

	_foot_splash = CPUParticles3D.new()
	_foot_splash.name = "PlayerFootRainSplash"
	_foot_splash.position = Vector3(0.0, 0.08, 0.0)
	_foot_splash.amount = 18
	_foot_splash.lifetime = 0.32
	_foot_splash.one_shot = true
	_foot_splash.emitting = false
	_foot_splash.local_coords = true
	# CPUParticles3D utilise ses propriétés propres, pas ParticleProcessMaterial.
	_foot_splash.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_foot_splash.emission_sphere_radius = 0.12
	_foot_splash.direction = Vector3(0.0, 0.7, 0.0)
	_foot_splash.spread = 78.0
	_foot_splash.initial_velocity_min = 0.7
	_foot_splash.initial_velocity_max = 2.2
	_foot_splash.gravity = Vector3(0.0, -5.5, 0.0)
	_foot_splash.scale_amount_min = 0.025
	_foot_splash.scale_amount_max = 0.065
	var droplet := SphereMesh.new()
	droplet.radius = 0.018
	droplet.height = 0.036
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.62, 0.77, 0.88, 0.62)
	droplet.material = material
	_foot_splash.mesh = droplet
	add_child(_foot_splash)


func _on_foot_weather_changed(state: Dictionary) -> void:
	_foot_splash_intensity = clampf(float(state.get("rain_intensity", 0.0)), 0.0, 1.0)


func _update_foot_rain_splash(delta: float) -> void:
	if _foot_splash_cooldown > 0.0:
		_foot_splash_cooldown = maxf(0.0, _foot_splash_cooldown - delta)
	if _foot_splash == null or _foot_splash_intensity < 0.18:
		return
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	if not is_on_floor() or horizontal_speed < 1.1 or _foot_splash_cooldown > 0.0:
		return
	# Une gerbe alternée, déclenchée à cadence de pas et non chaque frame.
	_foot_splash_side *= -1.0
	_foot_splash.position = Vector3(_foot_splash_side * 0.22, 0.07, 0.02)
	_foot_splash.amount = 8 if _foot_splash_intensity < 0.45 else 18
	_foot_splash.restart()
	_foot_splash.emitting = true
	_foot_splash_cooldown = 0.48 if horizontal_speed < 5.5 else 0.31


func _update_interaction_target() -> void:
	if not is_instance_valid(_interaction_prompt):
		return
	_nearby_interactable = null
	var viewport_size := get_viewport().get_visible_rect().size
	var screen_center := viewport_size * 0.5
	var ray_origin := player_camera.project_ray_origin(screen_center)
	var ray_direction := player_camera.project_ray_normal(screen_center)
	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_origin + ray_direction * 3.4)
	query.exclude = [get_rid()]
	query.collide_with_areas = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var candidate := hit.get("collider") as Node
		while candidate != null:
			if candidate.is_in_group("world_interactables") and candidate.has_method("interact"):
				_nearby_interactable = candidate
				break
			candidate = candidate.get_parent()
	if is_instance_valid(_nearby_interactable):
		var prompt_text := "E : interagir"
		if _nearby_interactable.has_method("get_interaction_prompt"):
			prompt_text = str(_nearby_interactable.call("get_interaction_prompt"))
		_interaction_prompt.text = prompt_text
		_interaction_prompt.visible = true
	else:
		_interaction_prompt.visible = false

func _try_interact() -> void:
	if _interaction_busy or _vehicle != null or not is_instance_valid(_nearby_interactable):
		return
	if _nearby_interactable.has_method("interact"):
		_nearby_interactable.call("interact", self)

func _try_start_climb() -> bool:
	var space := get_world_3d().direct_space_state
	var forward := -global_transform.basis.z
	var chest := global_position + Vector3.UP * 1.0
	var wall_query := PhysicsRayQueryParameters3D.create(chest, chest + forward * climb_forward_distance)
	wall_query.exclude = [get_rid()]
	var wall_hit := space.intersect_ray(wall_query)
	if wall_hit.is_empty():
		return false
	var wall_normal: Vector3 = wall_hit.normal
	if wall_normal.dot(forward) > -0.45:
		return false

	var top_start := global_position + Vector3.UP * (climb_height + 0.35) + forward * (climb_forward_distance + 0.12)
	var top_end := top_start - Vector3.UP * (climb_height + 0.75)
	var top_query := PhysicsRayQueryParameters3D.create(top_start, top_end)
	top_query.exclude = [get_rid()]
	var top_hit := space.intersect_ray(top_query)
	if top_hit.is_empty():
		return false
	var top_normal: Vector3 = top_hit.normal
	if top_normal.y < 0.65:
		return false
	var height_delta := float(top_hit.position.y) - global_position.y
	if height_delta < 0.35 or height_delta > climb_height:
		return false

	_climb_target = Vector3(top_hit.position.x, top_hit.position.y + 0.08, top_hit.position.z) + forward * 0.35
	if not _has_climb_clearance(_climb_target):
		return false
	_climbing = true
	collision_shape.set_deferred("disabled", true)
	velocity = Vector3.ZERO
	character_visual.call("play_motion", "climb")
	return true

func _has_climb_clearance(target: Vector3) -> bool:
	# Vérifie trois colonnes au-dessus de la plateforme pour éviter de grimper
	# sous un plafond ou dans un obstacle situé juste derrière le rebord.
	var space := get_world_3d().direct_space_state
	var side := global_transform.basis.x * 0.24
	for lateral_offset in [Vector3.ZERO, side, -side]:
		var ray_start: Vector3 = target + lateral_offset + Vector3.UP * 0.12
		var ray_end: Vector3 = target + lateral_offset + Vector3.UP * 1.85
		var clearance_query := PhysicsRayQueryParameters3D.create(ray_start, ray_end)
		clearance_query.exclude = [get_rid()]
		if not space.intersect_ray(clearance_query).is_empty():
			return false
	return true

func _process_climb(delta: float) -> void:
	var offset := _climb_target - global_position
	if offset.length() < 0.16:
		global_position = _climb_target
		velocity = Vector3.ZERO
		_climbing = false
		collision_shape.set_deferred("disabled", false)
		return
	velocity = offset.normalized() * minf(4.0, offset.length() * 7.0)
	move_and_slide()

func _update_character_animation() -> void:
	var state := "idle"
	if _reload_animation_left > 0.0 or _reloading:
		state = "reload"
	elif _shoot_animation_left > 0.0:
		state = "shoot"
	elif _aiming:
		state = "aim_walk" if Vector2(velocity.x, velocity.z).length() > 0.25 else "aim"
	elif _land_animation_left > 0.0:
		state = "land"
	elif _climbing:
		state = "climb"
	elif not is_on_floor():
		if velocity.y < -0.25:
			state = "fall"
		else:
			state = "jump" if _jump_animation_left > 0.0 else "jump_loop"
	elif Vector2(velocity.x, velocity.z).length() > 0.25:
		state = "run" if _running else "walk"
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var expected_speed := (sprint_speed if _running else move_speed) * float(_identity_motion_profile.get("run_speed" if _running else "walk_speed", 1.0))
	var animation_speed := clampf(horizontal_speed / maxf(expected_speed, 0.1), 0.45, 1.55)
	character_visual.call("play_motion", state, false, animation_speed)

func _register_combat_inputs() -> void:
	# Les actions clavier, souris et manette sont déclarées par l'autoload InputConfig.
	pass

func _update_aim_camera(delta: float) -> void:
	var spring_arm := $CameraPivot/SpringArm3D as SpringArm3D
	var target_distance := aim_camera_distance if _aiming else _default_camera_distance
	var target_offset := _default_camera_offset + (Vector3(0.42, 0.0, 0.0) if _aiming else Vector3.ZERO)
	spring_arm.spring_length = lerpf(spring_arm.spring_length, target_distance, minf(10.0 * delta, 1.0))
	# CameraPivot est indépendant de la rotation du joueur ; seule sa position suit le corps.
	var target_camera_position := global_position + target_offset
	camera_pivot.global_position = camera_pivot.global_position.lerp(target_camera_position, minf(10.0 * delta, 1.0))
	if is_instance_valid(_aim_reticle):
		_aim_reticle.visible = _aiming

func _create_muzzle_flash() -> void:
	_muzzle_light = OmniLight3D.new()
	_muzzle_light.name = "MuzzleFlashLight"
	_muzzle_light.light_color = Color(1.0, 0.72, 0.34)
	_muzzle_light.light_energy = 0.0
	_muzzle_light.omni_range = 4.0
	add_child(_muzzle_light)
	var overlay := CanvasLayer.new()
	overlay.name = "CombatOverlay"
	add_child(overlay)
	_aim_reticle = Label.new()
	_aim_reticle.name = "AimReticle"
	_aim_reticle.text = "+"
	_aim_reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aim_reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_aim_reticle.add_theme_font_size_override("font_size", 28)
	_aim_reticle.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78))
	_aim_reticle.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.05, 0.9))
	_aim_reticle.add_theme_constant_override("outline_size", 3)
	_aim_reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_aim_reticle.offset_left = -18.0
	_aim_reticle.offset_top = -18.0
	_aim_reticle.offset_right = 18.0
	_aim_reticle.offset_bottom = 18.0
	_aim_reticle.visible = false
	overlay.add_child(_aim_reticle)
	_hit_marker = Label.new()
	_hit_marker.name = "HitMarker"
	_hit_marker.text = "×"
	_hit_marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hit_marker.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hit_marker.add_theme_font_size_override("font_size", 30)
	_hit_marker.add_theme_color_override("font_color", Color(1.0, 0.48, 0.16))
	_hit_marker.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.05, 0.95))
	_hit_marker.add_theme_constant_override("outline_size", 3)
	_hit_marker.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_hit_marker.offset_left = -18.0
	_hit_marker.offset_top = -18.0
	_hit_marker.offset_right = 18.0
	_hit_marker.offset_bottom = 18.0
	_hit_marker.visible = false
	overlay.add_child(_hit_marker)
	_interaction_prompt = Label.new()
	_interaction_prompt.name = "InteractionPrompt"
	_interaction_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_interaction_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_interaction_prompt.add_theme_font_size_override("font_size", 18)
	_interaction_prompt.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	_interaction_prompt.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.02, 0.95))
	_interaction_prompt.add_theme_constant_override("outline_size", 4)
	_interaction_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_interaction_prompt.offset_left = -230.0
	_interaction_prompt.offset_top = -92.0
	_interaction_prompt.offset_right = 230.0
	_interaction_prompt.offset_bottom = -56.0
	_interaction_prompt.visible = false
	overlay.add_child(_interaction_prompt)
	_ammo_label = Label.new()
	_ammo_label.name = "AmmoCounter"
	_ammo_label.text = "12 / 12  |  R : recharger"
	_ammo_label.add_theme_font_size_override("font_size", 17)
	_ammo_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	_ammo_label.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.02, 0.95))
	_ammo_label.add_theme_constant_override("outline_size", 4)
	_ammo_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_ammo_label.offset_left = -250.0
	_ammo_label.offset_top = -52.0
	_ammo_label.offset_right = -18.0
	_ammo_label.offset_bottom = -18.0
	overlay.add_child(_ammo_label)
	_update_ammo_display()

func _fire_weapon() -> void:
	_shoot_cooldown_left = shoot_cooldown
	if _reloading:
		return
	if _ammo <= 0:
		_start_reload()
		return
	_ammo -= 1
	_update_ammo_display()
	_shoot_animation_left = 0.32
	if character_visual.has_method("play_motion"):
		character_visual.call("play_motion", "shoot", true)
	if character_visual.has_method("trigger_weapon_recoil"):
		character_visual.call("trigger_weapon_recoil")
	var viewport_size := get_viewport().get_visible_rect().size
	var screen_center := viewport_size * 0.5
	var ray_origin := player_camera.project_ray_origin(screen_center)
	var ray_direction := player_camera.project_ray_normal(screen_center)
	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_origin + ray_direction * shoot_range)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var impact_position := ray_origin + ray_direction * shoot_range
	if not hit.is_empty():
		impact_position = hit.position
		var target := hit.collider as Node
		if target != null and target.is_in_group("damageables") and target.has_method("damage"):
			target.call("damage", hit.position, ray_direction * 18.0)
			_hit_marker_left = 0.14
			_hit_marker.visible = true
	_muzzle_light.global_position = player_camera.global_position + (-player_camera.global_transform.basis.z * 0.42) + (player_camera.global_transform.basis.x * 0.28) - (player_camera.global_transform.basis.y * 0.18)
	_muzzle_light.light_energy = 2.8
	var flash_tween := create_tween()
	flash_tween.tween_property(_muzzle_light, "light_energy", 0.0, muzzle_flash_duration)
	print("LIBREVILLE STORIES | Tir effectué à ", impact_position)

func _toggle_vehicle() -> void:
	if _interaction_busy:
		return
	_interaction_busy = true

	# Sortie : conserver le côté réellement utilisé à l'entrée.
	if _vehicle != null:
		var exiting_vehicle := _vehicle
		if not is_instance_valid(exiting_vehicle):
			_vehicle = null
			_vehicle_entry_uses_passenger_door = false
			_interaction_busy = false
			return
		if absf(exiting_vehicle.current_speed) > 1.2:
			print("LIBREVILLE STORIES | Arrête le véhicule avant de descendre.")
			_interaction_busy = false
			return

		var exit_uses_passenger_door := _vehicle_entry_uses_passenger_door
		await exiting_vehicle.open_entry_door(exit_uses_passenger_door)
		if not is_instance_valid(exiting_vehicle):
			_vehicle = null
			_vehicle_entry_uses_passenger_door = false
			collision_shape.set_deferred("disabled", false)
			visible = true
			_interaction_busy = false
			return

		var exit_position := exiting_vehicle.get_exit_position(exit_uses_passenger_door)
		var exit_duration := float(character_visual.call("play_vehicle_transition", "exit"))
		_vehicle = null
		var exit_tween := create_tween()
		exit_tween.tween_property(self, "global_position", exit_position, maxf(exit_duration, 0.55)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await exit_tween.finished
		exiting_vehicle.exit_vehicle()
		global_position = exit_position
		global_rotation = Vector3(0.0, exiting_vehicle.global_rotation.y + PI, 0.0)
		character_visual.call("stop_vehicle_motion")
		character_visual.rotation = Vector3.ZERO
		collision_shape.set_deferred("disabled", false)
		visible = true
		player_camera.make_current()
		await get_tree().physics_frame
		await get_tree().create_timer(0.35).timeout
		if is_instance_valid(exiting_vehicle):
			await exiting_vehicle.close_entry_door(exit_uses_passenger_door)
		_vehicle_entry_uses_passenger_door = false
		_interaction_busy = false
		return

	# Entrée : choisir la portière dont l'approche est réellement dégagée.
	var nearest: VehicleController
	var nearest_distance := 5.5
	for candidate in get_tree().get_nodes_in_group("drivable_vehicle"):
		if candidate is VehicleController:
			var distance := global_position.distance_to(candidate.global_position)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest = candidate

	if nearest == null or not is_instance_valid(nearest):
		_interaction_busy = false
		return
	if absf(nearest.current_speed) > 1.2:
		print("LIBREVILLE STORIES | Arrête le véhicule avant d'y entrer.")
		_interaction_busy = false
		return

	# Calculer les deux itinéraires avant de figer le véhicule ou de désactiver
	# le capsule du joueur. Les rayons vérifient les murs et les autres obstacles.
	var driver_route := _build_vehicle_entry_route(nearest, false)
	var passenger_route := _build_vehicle_entry_route(nearest, true)
	var use_passenger := false
	var chosen_route: Array[Vector3] = []
	if not driver_route.is_empty() and not passenger_route.is_empty():
		var driver_cost := _vehicle_route_length(driver_route)
		var passenger_cost := _vehicle_route_length(passenger_route)
		# Préférer le siège conducteur en cas de trajet presque équivalent.
		use_passenger = passenger_cost + 0.35 < driver_cost
		chosen_route = passenger_route if use_passenger else driver_route
	elif not driver_route.is_empty():
		chosen_route = driver_route
	elif not passenger_route.is_empty():
		use_passenger = true
		chosen_route = passenger_route
	else:
		print("LIBREVILLE STORIES | Aucune portière n'a un passage libre.")
		_interaction_busy = false
		return

	_vehicle_entry_uses_passenger_door = use_passenger
	# Garder la simulation des roues/suspensions active pendant l'entrée.
	# Geler un VehicleBody3D coupe le contact des rayons avec le sol ; au dégel,
	# le châssis peut tomber brutalement ou traverser une collision.
	nearest.freeze = false
	nearest.can_sleep = false
	nearest.sleeping = false
	nearest.engine_force = 0.0
	nearest.brake = nearest.service_brake * 1.8
	nearest.linear_velocity = Vector3.ZERO
	nearest.angular_velocity = Vector3.ZERO
	collision_shape.set_deferred("disabled", true)

	var reached_door := await _walk_to_vehicle_door(nearest, chosen_route)
	if not reached_door or not is_instance_valid(nearest):
		collision_shape.set_deferred("disabled", false)
		if is_instance_valid(nearest):
			nearest.freeze = false
		_vehicle_entry_uses_passenger_door = false
		_interaction_busy = false
		return

	await nearest.open_entry_door(use_passenger)
	if not is_instance_valid(nearest):
		collision_shape.set_deferred("disabled", false)
		visible = true
		_vehicle_entry_uses_passenger_door = false
		_interaction_busy = false
		return

	# L'accès peut être côté passager, mais la destination reste le siège conducteur.
	var enter_duration := float(character_visual.call("play_vehicle_transition", "enter"))
	await get_tree().physics_frame
	var seat_position := nearest.get_driver_seat_position()
	var enter_tween := create_tween()
	enter_tween.tween_property(self, "global_position", seat_position, maxf(enter_duration, 0.65)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await enter_tween.finished

	if not is_instance_valid(nearest):
		collision_shape.set_deferred("disabled", false)
		visible = true
		character_visual.call("stop_vehicle_motion")
		_vehicle_entry_uses_passenger_door = false
		_interaction_busy = false
		return

	_vehicle = nearest
	nearest.enter_vehicle()
	visible = true
	character_visual.rotation.y = PI
	character_visual.call("play_vehicle_motion")
	await get_tree().create_timer(0.3).timeout
	if is_instance_valid(nearest):
		await nearest.close_entry_door(use_passenger)
	print("LIBREVILLE STORIES | Installation au volant terminée par %s." % ("la portière passager" if use_passenger else "la portière conducteur"))
	_interaction_busy = false


func _build_vehicle_entry_route(vehicle: VehicleController, use_passenger: bool) -> Array[Vector3]:
	var route: Array[Vector3] = []
	if not is_instance_valid(vehicle):
		return route

	var local_start := vehicle.to_local(global_position)
	var target_world := vehicle.get_entry_door_position(use_passenger)
	var target_local := vehicle.to_local(target_world)
	var side_sign := 1.0 if use_passenger else -1.0
	if target_local.x != 0.0:
		side_sign = signf(target_local.x)

	var half_width := 1.05
	var half_length := 2.25
	var body_collision := vehicle.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if body_collision != null and body_collision.shape is BoxShape3D:
		var box := body_collision.shape as BoxShape3D
		half_width = maxf(half_width, box.size.x * 0.5)
		half_length = maxf(half_length, box.size.z * 0.5)

	# Si le joueur est de l'autre côté, contourner l'avant ou l'arrière.
	# Deux points extérieurs évitent toute diagonale qui couperait l'habitacle.
	if local_start.x * side_sign < -0.15:
		var front_z := -half_length - 1.15
		var rear_z := half_length + 1.15
		var around_z := front_z if absf(local_start.z - front_z) < absf(local_start.z - rear_z) else rear_z
		route.append(vehicle.to_global(Vector3(local_start.x, local_start.y, around_z)))
		route.append(vehicle.to_global(Vector3(side_sign * (half_width + 1.15), local_start.y, around_z)))
	elif absf(local_start.x) < half_width + 0.25 and absf(local_start.z) < half_length + 0.4:
		# Départ devant/derrière le capot : rejoindre d'abord l'extérieur du flanc choisi.
		var front_z := -half_length - 1.15
		var rear_z := half_length + 1.15
		var around_z := front_z if absf(local_start.z - front_z) < absf(local_start.z - rear_z) else rear_z
		route.append(vehicle.to_global(Vector3(local_start.x, local_start.y, around_z)))
		route.append(vehicle.to_global(Vector3(side_sign * (half_width + 1.15), local_start.y, around_z)))

	route.append(target_world)
	if not _is_vehicle_entry_route_clear(vehicle, route):
		return []
	return route


func _is_vehicle_entry_route_clear(vehicle: VehicleController, route: Array[Vector3]) -> bool:
	if route.is_empty():
		return false
	var space := get_world_3d().direct_space_state
	var points: Array[Vector3] = [global_position]
	points.append_array(route)
	for segment_index in range(points.size() - 1):
		var from_point := points[segment_index]
		var to_point := points[segment_index + 1]
		for height in [0.35, 0.95, 1.5]:
			var query := PhysicsRayQueryParameters3D.create(
				from_point + Vector3.UP * height,
				to_point + Vector3.UP * height
			)
			query.exclude = [get_rid(), vehicle.get_rid()]
			query.collide_with_areas = false
			if not space.intersect_ray(query).is_empty():
				return false
	return true


func _vehicle_route_length(route: Array[Vector3]) -> float:
	var total := 0.0
	var previous := global_position
	for point in route:
		total += previous.distance_to(point)
		previous = point
	return total


func _walk_to_vehicle_door(vehicle: VehicleController, route: Array[Vector3]) -> bool:
	if not is_instance_valid(vehicle) or route.is_empty():
		return false
	character_visual.call("play_motion", "walk")
	for point in route:
		if not is_instance_valid(vehicle):
			character_visual.call("play_motion", "idle")
			return false
		var target := point
		target.y = global_position.y
		var duration := clampf(global_position.distance_to(target) / 2.4, 0.22, 1.25)
		var walk_tween := create_tween()
		walk_tween.tween_property(self, "global_position", target, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await walk_tween.finished
	if is_instance_valid(vehicle):
		look_at(vehicle.global_position + Vector3.UP * 1.0, Vector3.UP)
	character_visual.call("play_motion", "idle")
	return is_instance_valid(vehicle)
func _update_gamepad_camera(delta: float) -> void:
	if _vehicle != null:
		return
	var look := Input.get_vector("camera_look_left", "camera_look_right", "camera_look_up", "camera_look_down")
	if look.length_squared() < 0.0001:
		return
	camera_pivot.rotation.y -= look.x * gamepad_look_sensitivity * delta
	camera_pitch = clampf(camera_pitch - look.y * gamepad_look_sensitivity * delta, -0.85, 0.35)
	camera_pivot.rotation.x = camera_pitch

func _start_reload() -> void:
	if _reloading or _ammo >= magazine_capacity:
		return
	_reloading = true
	_reload_time_left = reload_duration
	print("LIBREVILLE STORIES | Rechargement en cours...")

func _update_ammo_display() -> void:
	if not is_instance_valid(_ammo_label):
		return
	if _reloading:
		_ammo_label.text = "RECHARGEMENT  %.1f s" % _reload_time_left
	elif _ammo <= 0:
		_ammo_label.text = "CHARGEUR VIDE  |  R : recharger"
	else:
		_ammo_label.text = "%02d / %02d  |  R : recharger" % [_ammo, magazine_capacity]


func _setup_grass_footsteps() -> void:
	# Petit son de froissement synthétisé à l'exécution : aucun fichier audio externe requis.
	var sample_rate := 22050
	var duration := 0.16
	var sample_count := int(sample_rate * duration)
	var samples := PackedByteArray()
	samples.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var filtered_noise := 0.0
	for i in range(sample_count):
		var t := float(i) / float(sample_rate)
		var envelope := pow(maxf(0.0, sin(PI * t / duration)), 1.35)
		var noise := rng.randf_range(-1.0, 1.0)
		filtered_noise = lerpf(filtered_noise, noise, 0.24)
		var soft_thump := sin(TAU * 92.0 * t) * exp(-t * 34.0) * 0.12
		var sample := (filtered_noise * 0.72 + noise * 0.28 + soft_thump) * envelope * 0.42
		samples.encode_s16(i * 2, int(round(clampf(sample, -1.0, 1.0) * 32767.0)))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = samples
	_grass_step_player = AudioStreamPlayer3D.new()
	_grass_step_player.name = "GrassFootstepAudio"
	_grass_step_player.stream = stream
	_grass_step_player.volume_db = -11.0
	_grass_step_player.max_distance = 16.0
	_grass_step_player.unit_size = 5.0
	add_child(_grass_step_player)


func _update_grass_footsteps(delta: float) -> void:
	_grass_step_cooldown = maxf(0.0, _grass_step_cooldown - delta)
	if _grass_step_player == null or _grass_step_cooldown > 0.0 or not is_on_floor():
		return
	var speed := Vector2(velocity.x, velocity.z).length()
	if speed < 0.9:
		return
	var grass := get_tree().get_first_node_in_group("interactive_grass")
	if grass == null or not grass.has_method("is_position_on_grass"):
		return
	if not bool(grass.call("is_position_on_grass", global_position - Vector3.UP * 0.72)):
		return
	_grass_step_player.pitch_scale = randf_range(0.92, 1.08)
	_grass_step_player.play()
	_grass_step_cooldown = clampf(0.52 - speed * 0.035, 0.28, 0.48)


func _recover_from_void(manual: bool) -> void:
	if _void_recovery_cooldown > 0.0:
		return
	var world_map := get_parent().get_node_or_null("WorldMap")
	if world_map == null or not world_map.has_method("recover_from_void"):
		return
	var safe_position: Vector3 = world_map.call("recover_from_void", global_position)
	if safe_position == Vector3.INF:
		return
	global_position = safe_position
	velocity = Vector3.ZERO
	_blocked_motion_time = 0.0
	_stuck_recovery_cooldown = 0.0
	_void_recovery_cooldown = 2.0
	print("LIBREVILLE STORIES | joueur replacé sur un sol sûr", " (récupération manuelle)" if manual else " (chute détectée)", " : ", safe_position)
