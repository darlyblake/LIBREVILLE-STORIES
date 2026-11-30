extends CharacterBody3D
## Déplacement troisième personne : marche, course, saut, escalade de rebords et véhicules.

@export var move_speed: float = 4.8
@export var sprint_speed: float = 8.8
@export var acceleration: float = 12.0
@export var deceleration: float = 14.0
@export var air_control: float = 5.0
@export var jump_velocity: float = 5.4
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
var camera_pitch: float = -0.18
var _camera_yaw: float = 0.0
var _camera_orbit_offset: float = 0.0
@export var camera_follow_speed: float = 5.5
var _vehicle: VehicleController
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

func _ready() -> void:
	# Le joueur doit continuer à recevoir les commandes même si un menu a laissé
	# le SceneTree en pause ou désactivé le traitement hérité.
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process_input(true)
	# WorldMap contrôle l'activation physique pendant la construction du terrain.
	# Ne pas réactiver ici : cela annulerait son set_physics_process(false).
	if not Input.joy_connection_changed.is_connected(_on_joy_connection_changed):
		Input.joy_connection_changed.connect(_on_joy_connection_changed)
	_log_connected_gamepads()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_was_on_floor = is_on_floor()
	_default_camera_distance = $CameraPivot/SpringArm3D.spring_length
	_default_camera_offset = camera_pivot.position
	# La caméra garde son propre yaw : elle ne tourne plus automatiquement avec le corps.
	# Le modèle regarde vers +Z ; le pivot initial à PI place la caméra derrière lui.
	_camera_orbit_offset = 0.0
	_camera_yaw = global_rotation.y + PI
	_sync_camera_yaw()
	var player_spring_arm := $CameraPivot/SpringArm3D as SpringArm3D
	player_spring_arm.add_excluded_object(get_rid())
	_register_combat_inputs()
	_ammo = magazine_capacity
	_create_muzzle_flash()
	_setup_foot_rain_splash()

func _log_connected_gamepads() -> void:
	for device in Input.get_connected_joypads():
		print("LIBREVILLE STORIES | manette : %s (ID %d)" % [Input.get_joy_name(device), device])

func _on_joy_connection_changed(device: int, connected: bool) -> void:
	print("LIBREVILLE STORIES | manette %s (ID %d)" % ["connectée" if connected else "déconnectée", device])
	if connected:
		_jump_was_pressed = false

func _input(event: InputEvent) -> void:
	# Une touche redonne le focus de capture à la caméra après une interaction UI.
	if event is InputEventKey and event.pressed and not event.echo and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		if event.keycode != KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and _vehicle == null:
		# La caméra reste pilotable même si le curseur a été libéré par un menu.
		var mouse_yaw_delta := event.relative.x * mouse_sensitivity
		_camera_yaw += mouse_yaw_delta
		_camera_orbit_offset += mouse_yaw_delta
		camera_pitch = clampf(camera_pitch - event.relative.y * mouse_sensitivity, -0.85, 0.35)
		_sync_camera_yaw()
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
	var camera_input_active := _update_gamepad_camera(delta)
	if _vehicle != null:
		_aiming = false
		_update_aim_camera(delta)
		global_position = _vehicle.global_position + Vector3.UP * 1.05
		velocity = Vector3.ZERO
		return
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
	_aiming = Input.is_action_pressed("aim")
	_update_aim_camera(delta)
	var input_vector := _read_movement_input()
	var jump_pressed := Input.is_action_just_pressed("jump")

	if _climbing:
		_process_climb(delta)
		return

	# Le déplacement est relatif à l'orientation de la caméra, pas à celle du corps.
	# La caméra reste derrière le personnage pendant qu'il tourne vers sa destination.
	var camera_basis := Basis(Vector3.UP, _camera_yaw)
	var camera_forward := -camera_basis.z
	var camera_right := camera_basis.x
	camera_forward.y = 0.0
	camera_right.y = 0.0
	camera_forward = camera_forward.normalized()
	camera_right = camera_right.normalized()
	var raw_move_direction := camera_right * input_vector.x + camera_forward * -input_vector.y
	var input_strength := clampf(raw_move_direction.length(), 0.0, 1.0)
	var move_direction := raw_move_direction.normalized() if input_strength > 0.0001 else Vector3.ZERO
	_running = Input.is_action_pressed("sprint") or Input.is_action_pressed("ui_select") or Input.is_physical_key_pressed(KEY_SHIFT)
	var target_speed := sprint_speed if _running else move_speed
	var control_rate := acceleration if is_on_floor() else air_control
	var horizontal_velocity := Vector3(velocity.x, 0.0, velocity.z)

	if jump_pressed:
		if _try_start_climb():
			_process_climb(delta)
			return
		if is_on_floor():
			velocity.y = jump_velocity
			_jump_animation_left = 0.32

	if not is_on_floor():
		velocity.y -= gravity * delta
	if input_strength > 0.04:
		# L'intensité du stick est conservée : inclinaison légère = marche lente,
		# inclinaison complète = vitesse maximale. La diagonale reste plafonnée.
		var desired_velocity := move_direction * target_speed * input_strength
		horizontal_velocity = horizontal_velocity.move_toward(desired_velocity, control_rate * delta)
		var target_yaw := atan2(move_direction.x, move_direction.z)
		if _aiming:
			var aim_camera_forward := -player_camera.global_transform.basis.z
			target_yaw = atan2(aim_camera_forward.x, aim_camera_forward.z)
		var turn_weight := 1.0 - exp(-turn_speed * delta)
		rotation.y = lerp_angle(rotation.y, target_yaw, turn_weight)
	elif _aiming:
		horizontal_velocity = horizontal_velocity.move_toward(Vector3.ZERO, deceleration * delta)
		var idle_camera_forward := -player_camera.global_transform.basis.z
		var target_yaw := atan2(idle_camera_forward.x, idle_camera_forward.z)
		var turn_weight := 1.0 - exp(-turn_speed * delta)
		rotation.y = lerp_angle(rotation.y, target_yaw, turn_weight)
	else:
		# Freinage distinct de l'accélération pour éviter l'arrêt trop sec.
		horizontal_velocity = horizontal_velocity.move_toward(Vector3.ZERO, deceleration * delta)

	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.z

	# Ne pas faire tourner la caméra pendant que le stick gauche est maintenu :
	# sinon la direction de déplacement change à chaque image et crée une trajectoire
	# courbe/une sensation de caméra qui entraîne le personnage.
	# Une fois le mouvement relâché, la caméra se recentre doucement derrière le corps.
	if input_vector.length_squared() < 0.0025 and not _aiming and not camera_input_active:
		var desired_camera_yaw := global_rotation.y + PI + _camera_orbit_offset
		var camera_follow_weight := 1.0 - exp(-camera_follow_speed * delta)
		_camera_yaw = lerp_angle(_camera_yaw, desired_camera_yaw, camera_follow_weight)

	# Le pivot est enfant du personnage : il faut compenser la rotation du corps
	# à chaque tick, sinon le stick gauche entraîne aussi la caméra dans sa rotation.
	_sync_camera_yaw()
	move_and_slide()
	_update_foot_rain_splash(delta)
	if not _was_on_floor and is_on_floor():
		_land_animation_left = 0.22
	_was_on_floor = is_on_floor()
	if _aiming and not _reloading and Input.is_action_pressed("shoot") and _shoot_cooldown_left <= 0.0 and is_on_floor():
		_fire_weapon()
	_update_character_animation()



## Lit les actions configurables en priorité, puis assure un secours clavier physique
## pour éviter qu'une configuration InputMap incomplète bloque entièrement le personnage.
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
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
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
	else:
		if horizontal_speed > 0.55:
			state = "run" if _running and horizontal_speed > move_speed * 0.8 else "walk"
	var reference_speed := sprint_speed if state == "run" else move_speed
	var animation_rate := horizontal_speed / maxf(reference_speed, 0.1)
	character_visual.call("play_motion", state, false, animation_rate)

func _register_combat_inputs() -> void:
	# Les actions clavier, souris et manette sont déclarées par l'autoload InputConfig.
	pass

func _update_aim_camera(delta: float) -> void:
	var spring_arm := $CameraPivot/SpringArm3D as SpringArm3D
	var target_distance := aim_camera_distance if _aiming else _default_camera_distance
	var target_offset := _default_camera_offset + (Vector3(0.42, 0.0, 0.0) if _aiming else Vector3.ZERO)
	spring_arm.spring_length = lerpf(spring_arm.spring_length, target_distance, minf(10.0 * delta, 1.0))
	camera_pivot.position = camera_pivot.position.lerp(target_offset, minf(10.0 * delta, 1.0))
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
	_interaction_busy = true
	if _vehicle != null:
		if absf(_vehicle.current_speed) > 1.2:
			print("LIBREVILLE STORIES | Arrête le véhicule avant de descendre.")
			_interaction_busy = false
			return
		var exiting_vehicle := _vehicle
		var driver_exit_blocked := _is_vehicle_side_blocked(exiting_vehicle, false)
		var passenger_exit_blocked := _is_vehicle_side_blocked(exiting_vehicle, true)
		var use_passenger_exit := (not exiting_vehicle.has_driver_door() or driver_exit_blocked) and exiting_vehicle.has_passenger_door() and not passenger_exit_blocked
		if use_passenger_exit:
			await exiting_vehicle.open_passenger_door()
		else:
			await exiting_vehicle.open_driver_door()
		var exit_side := exiting_vehicle.global_transform.basis.x * (1.65 if use_passenger_exit else -1.65)
		var exit_position := exiting_vehicle.global_position + exit_side + Vector3.UP * 0.15
		exiting_vehicle.exit_vehicle()
		_vehicle = null
		global_position = exit_position
		collision_shape.set_deferred("disabled", false)
		visible = true
		player_camera.make_current()
		await get_tree().create_timer(0.35).timeout
		if use_passenger_exit:
			await exiting_vehicle.close_passenger_door()
		else:
			await exiting_vehicle.close_driver_door()
		_interaction_busy = false
		return

	var nearest: VehicleController
	var nearest_distance := 6.5
	for candidate in get_tree().get_nodes_in_group("drivable_vehicle"):
		if candidate is VehicleController and not candidate.player_driving:
			var distance := global_position.distance_to(candidate.global_position)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest = candidate
	if nearest != null:
		var driver_entry_blocked := _is_vehicle_side_blocked(nearest, false)
		var passenger_entry_blocked := _is_vehicle_side_blocked(nearest, true)
		var use_passenger_entry := (not nearest.has_driver_door() or driver_entry_blocked) and nearest.has_passenger_door() and not passenger_entry_blocked
		await _walk_to_vehicle_door(nearest, use_passenger_entry)
		if use_passenger_entry:
			await nearest.open_passenger_door()
		else:
			await nearest.open_driver_door()
		collision_shape.set_deferred("disabled", true)
		var seat_position := nearest.global_position - nearest.global_transform.basis.x * 0.35 + Vector3.UP * 0.25
		var enter_tween := create_tween()
		enter_tween.tween_property(self, "global_position", seat_position, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await enter_tween.finished
		_vehicle = nearest
		nearest.enter_vehicle()
		visible = false
		await get_tree().create_timer(0.3).timeout
		if use_passenger_entry:
			await nearest.close_passenger_door()
		else:
			await nearest.close_driver_door()
		print("LIBREVILLE STORIES | Installation au volant terminée.")
	_interaction_busy = false

func _is_vehicle_side_blocked(vehicle: VehicleController, passenger_side: bool) -> bool:
	var side := vehicle.global_transform.basis.x if passenger_side else -vehicle.global_transform.basis.x
	var door_origin := vehicle.global_position + Vector3.UP * 0.95
	var door_exit := door_origin + side * 2.05
	var query := PhysicsRayQueryParameters3D.create(door_origin, door_exit)
	query.exclude = [get_rid(), vehicle.get_rid()]
	query.collide_with_areas = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty()

func _walk_to_vehicle_door(vehicle: VehicleController, passenger_side: bool) -> void:
	var side := vehicle.global_transform.basis.x if passenger_side else -vehicle.global_transform.basis.x
	var front_offset := -vehicle.global_transform.basis.z * 0.35
	var target := vehicle.global_position + side * 1.72 + front_offset
	target.y = global_position.y
	character_visual.call("play_motion", "walk")
	var walk_tween := create_tween()
	walk_tween.tween_property(self, "global_position", target, 0.48).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await walk_tween.finished
	look_at(vehicle.global_position + Vector3.UP * 1.0, Vector3.UP)
	character_visual.call("play_motion", "idle")

func _sync_camera_yaw() -> void:
	# Le pivot suit la position du joueur, mais conserve un yaw monde indépendant.
	camera_pivot.rotation.y = _camera_yaw - global_rotation.y

func _update_gamepad_camera(delta: float) -> bool:
	if _vehicle != null:
		return false

	var look := Input.get_vector("camera_look_left", "camera_look_right", "camera_look_up", "camera_look_down")
	# Secours direct pour les manettes dont les axes ne remontent pas correctement
	# dans l'InputMap (plusieurs périphériques peuvent être connectés).
	var strongest_pad := Vector2.ZERO
	for device in Input.get_connected_joypads():
		var pad_axis := Vector2(
			Input.get_joy_axis(device, JOY_AXIS_RIGHT_X),
			Input.get_joy_axis(device, JOY_AXIS_RIGHT_Y)
		)
		if pad_axis.length() > strongest_pad.length():
			strongest_pad = pad_axis
	if strongest_pad.length() < gamepad_deadzone:
		strongest_pad = Vector2.ZERO
	else:
		var strength := (strongest_pad.length() - gamepad_deadzone) / (1.0 - gamepad_deadzone)
		strongest_pad = strongest_pad.normalized() * clampf(strength, 0.0, 1.0)
	if strongest_pad.length() > look.length():
		look = strongest_pad

	if look.length_squared() < 0.0001:
		return false

	var yaw_delta := look.x * gamepad_look_sensitivity * delta
	_camera_yaw += yaw_delta
	_camera_orbit_offset += yaw_delta
	camera_pitch = clampf(camera_pitch - look.y * gamepad_look_sensitivity * delta, -0.85, 0.35)
	_sync_camera_yaw()
	camera_pivot.rotation.x = camera_pitch
	return true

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