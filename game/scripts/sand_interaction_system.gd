extends Node3D
## Interaction légère du sable de chantier : empreintes, traces de pneus et humidité.
## Les décalcomanies sont limitées et temporaires pour préserver les GPU modestes.

const CELL_SIZE := 2.0
const MAX_CELLS := 60000
const MAX_DECALS := 150
const DECAL_LIFETIME := 28.0

var _sand_cells: Dictionary = {}
var _wet_materials: Array[Dictionary] = []
var _decals: Array[Dictionary] = []
var _foot_texture: Texture2D
var _tire_texture: Texture2D
var _rain_intensity := 0.0
var _footstep_left := 0.0
var _wheel_step_left: Dictionary = {}
var _wheel_base_friction: Dictionary = {}
var _player_side := -1.0
var _weather_manager: Node
var _footstep_audio: AudioStreamPlayer3D
var _tire_audio: AudioStreamPlayer3D


func _ready() -> void:
	add_to_group("interactive_sand")
	_foot_texture = _make_mark_texture(false)
	_tire_texture = _make_mark_texture(true)
	_setup_sand_audio()
	_weather_manager = get_node_or_null("/root/WeatherManager")
	if _weather_manager != null:
		if _weather_manager.has_signal("weather_changed"):
			_weather_manager.weather_changed.connect(_on_weather_changed)
		if _weather_manager.has_method("get_weather_state"):
			_on_weather_changed(_weather_manager.call("get_weather_state"))
	else:
		push_warning("Sable : autoload WeatherManager introuvable ; humidité pilotable par set_rain_intensity().")


func add_mesh_surface(mesh_instance: MeshInstance3D, surface_index: int) -> void:
	if mesh_instance == null or mesh_instance.mesh == null:
		return
	if surface_index < 0 or surface_index >= mesh_instance.mesh.get_surface_count():
		return

	var source_material := mesh_instance.get_active_material(surface_index)
	if source_material is StandardMaterial3D:
		var wet_material := (source_material as StandardMaterial3D).duplicate() as StandardMaterial3D
		_wet_materials.append({
			"material": wet_material,
			"base_color": wet_material.albedo_color,
			"base_roughness": wet_material.roughness
		})
		mesh_instance.set_surface_override_material(surface_index, wet_material)

	var arrays: Array = mesh_instance.mesh.surface_get_arrays(surface_index)
	if arrays.is_empty():
		return
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if vertices.size() < 3:
		return
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var triangle_count := indices.size() / 3 if not indices.is_empty() else vertices.size() / 3
	for tri in range(triangle_count):
		var ia := indices[tri * 3] if not indices.is_empty() else tri * 3
		var ib := indices[tri * 3 + 1] if not indices.is_empty() else tri * 3 + 1
		var ic := indices[tri * 3 + 2] if not indices.is_empty() else tri * 3 + 2
		if ia >= vertices.size() or ib >= vertices.size() or ic >= vertices.size():
			continue
		var a := mesh_instance.global_transform * vertices[ia]
		var b := mesh_instance.global_transform * vertices[ib]
		var c := mesh_instance.global_transform * vertices[ic]
		var normal := (b - a).cross(c - a).normalized()
		if normal.y < 0.55:
			continue
		_register_triangle(a, b, c)


func _register_triangle(a: Vector3, b: Vector3, c: Vector3) -> void:
	if _sand_cells.size() >= MAX_CELLS:
		return
	var polygon := PackedVector2Array([Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(c.x, c.z)])
	var min_x := floori(minf(a.x, minf(b.x, c.x)) / CELL_SIZE)
	var max_x := floori(maxf(a.x, maxf(b.x, c.x)) / CELL_SIZE)
	var min_z := floori(minf(a.z, minf(b.z, c.z)) / CELL_SIZE)
	var max_z := floori(maxf(a.z, maxf(b.z, c.z)) / CELL_SIZE)
	if (max_x - min_x + 1) * (max_z - min_z + 1) > 1800:
		return
	for x in range(min_x, max_x + 1):
		for z in range(min_z, max_z + 1):
			if _sand_cells.size() >= MAX_CELLS:
				return
			var center := Vector2((float(x) + 0.5) * CELL_SIZE, (float(z) + 0.5) * CELL_SIZE)
			if Geometry2D.is_point_in_polygon(center, polygon):
				_sand_cells[Vector2i(x, z)] = true


func is_position_on_sand(world_position: Vector3) -> bool:
	return _sand_cells.has(Vector2i(floori(world_position.x / CELL_SIZE), floori(world_position.z / CELL_SIZE)))


func set_rain_intensity(value: float) -> void:
	_rain_intensity = clampf(value, 0.0, 1.0)
	_apply_wetness()


func _process(delta: float) -> void:
	_update_player_tracks(delta)
	_update_vehicle_tracks(delta)
	_update_decals(delta)


func _on_weather_changed(state: Dictionary) -> void:
	set_rain_intensity(float(state.get("rain_intensity", 0.0)))


func _apply_wetness() -> void:
	for entry in _wet_materials:
		var material: StandardMaterial3D = entry.material
		if not is_instance_valid(material):
			continue
		var base_color: Color = entry.base_color
		var wet_color := base_color * Color(0.62, 0.59, 0.53, 1.0)
		material.albedo_color = base_color.lerp(wet_color, _rain_intensity * 0.88)
		material.roughness = lerpf(float(entry.base_roughness), 0.62, _rain_intensity * 0.75)


func _update_player_tracks(delta: float) -> void:
	_footstep_left = maxf(0.0, _footstep_left - delta)
	if _footstep_left > 0.0:
		return
	var player := get_tree().get_first_node_in_group("player") as CharacterBody3D
	if player == null or not player.is_on_floor():
		return
	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	if speed < 0.75:
		return
	var hit := _floor_hit(player.global_position + Vector3.UP * 0.25, player.get_rid())
	if hit.is_empty() or not is_position_on_sand(hit.position):
		return
	var forward := -player.global_transform.basis.z
	var right := player.global_transform.basis.x
	var lateral := right * _player_side * 0.10
	_player_side *= -1.0
	_add_decal(hit.position + lateral, atan2(forward.x, forward.z), false, _rain_intensity)
	_footstep_left = clampf(0.52 - speed * 0.025, 0.30, 0.48)

func _update_vehicle_tracks(delta: float) -> void:
	# Véhicule conduit : contact réel des VehicleWheel3D.
	var player_vehicle := get_tree().get_first_node_in_group("player_vehicle") as VehicleBody3D
	if player_vehicle != null and player_vehicle.get("player_driving") == true:
		var speed := player_vehicle.linear_velocity.length()
		for candidate in player_vehicle.find_children("*", "VehicleWheel3D", true, false):
			var wheel := candidate as VehicleWheel3D
			if wheel == null:
				continue
			var wheel_hit := _floor_hit(wheel.global_position + Vector3.UP * 0.08, player_vehicle.get_rid(), wheel.wheel_radius + 0.45)
			var wheel_on_sand := wheel.is_in_contact() and not wheel_hit.is_empty() and is_position_on_sand(wheel_hit.position)
			_apply_sand_wheel_grip(wheel, wheel_on_sand)
			if wheel_on_sand and speed >= 1.0:
				_try_add_tire_track(wheel, player_vehicle, player_vehicle.get_rid(), speed, delta, wheel.wheel_radius + 0.45)
	else:
		_restore_sand_wheel_grip()

	# Trafic ambiant : les pivots des roues visuelles donnent les points de passage.
	for traffic in get_tree().get_nodes_in_group("traffic_vehicle"):
		if not is_instance_valid(traffic) or not traffic is Node3D:
			continue
		var traffic_root := traffic as Node3D
		var traffic_speed := float(traffic_root.get_meta("traffic_speed", 0.0))
		if traffic_speed < 1.0:
			continue
		for candidate in traffic_root.find_children("*", "Node3D", true, false):
			var wheel_node := candidate as Node3D
			var wheel_name := wheel_node.name.to_lower()
			if not (wheel_name.contains("wheel") or wheel_name.contains("tire") or wheel_name.contains("tyre")):
				continue
			if not is_position_on_sand(wheel_node.global_position):
				continue
			var key := wheel_node.get_instance_id()
			var cooldown := float(_wheel_step_left.get(key, 0.0)) - delta
			if cooldown > 0.0:
				_wheel_step_left[key] = cooldown
				continue
			var hit := _floor_hit(wheel_node.global_position + Vector3.UP * 0.35, RID(), 1.8)
			if hit.is_empty() or not is_position_on_sand(hit.position):
				continue
			var forward := -traffic_root.global_transform.basis.z
			_add_decal(hit.position + Vector3.UP * 0.018, atan2(forward.x, forward.z), true, _rain_intensity)
			_wheel_step_left[key] = clampf(0.42 - traffic_speed * 0.008, 0.16, 0.36)


func _try_add_tire_track(wheel: VehicleWheel3D, vehicle: VehicleBody3D, exclude_rid: RID, speed: float, delta: float, ray_depth: float) -> void:
	var key := wheel.get_instance_id()
	var cooldown := float(_wheel_step_left.get(key, 0.0)) - delta
	if cooldown > 0.0:
		_wheel_step_left[key] = cooldown
		return
	var hit := _floor_hit(wheel.global_position + Vector3.UP * 0.08, exclude_rid, ray_depth)
	if hit.is_empty() or not is_position_on_sand(hit.position):
		return
	var forward := -vehicle.global_transform.basis.z
	_add_decal(hit.position + Vector3.UP * 0.018, atan2(forward.x, forward.z), true, _rain_intensity)
	_wheel_step_left[key] = clampf(0.42 - speed * 0.008, 0.16, 0.36)

func _apply_sand_wheel_grip(wheel: VehicleWheel3D, on_sand: bool) -> void:
	var key := wheel.get_instance_id()
	if not _wheel_base_friction.has(key):
		_wheel_base_friction[key] = {"wheel": wheel, "friction": wheel.wheel_friction_slip}
	var base_friction := float(_wheel_base_friction[key].friction)
	if on_sand:
		# Le sable réduit l'adhérence ; la pluie rend la surface encore plus fuyante.
		var grip_factor := lerpf(0.72, 0.48, _rain_intensity)
		wheel.wheel_friction_slip = base_friction * grip_factor
	else:
		wheel.wheel_friction_slip = base_friction


func _restore_sand_wheel_grip() -> void:
	for entry in _wheel_base_friction.values():
		var wheel := entry.wheel as VehicleWheel3D
		if is_instance_valid(wheel):
			wheel.wheel_friction_slip = float(entry.friction)


func _floor_hit(origin: Vector3, exclude_rid: RID, depth: float = 1.8) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(origin, origin - Vector3.UP * depth)
	query.collision_mask = 1
	if exclude_rid.is_valid():
		query.exclude = [exclude_rid]
	query.collide_with_areas = false
	return get_world_3d().direct_space_state.intersect_ray(query)


func _add_decal(position: Vector3, yaw: float, tire: bool, wetness: float) -> void:
	if _decals.size() >= MAX_DECALS:
		var oldest: Dictionary = _decals.pop_front()
		if is_instance_valid(oldest.node):
			oldest.node.queue_free()
	var decal := Decal.new()
	decal.name = "Sand_Tire_Mark" if tire else "Sand_Footprint"
	decal.texture_albedo = _tire_texture if tire else _foot_texture
	decal.size = Vector3(0.34, 0.16, 0.82) if tire else Vector3(0.29, 0.12, 0.43)
	decal.modulate = Color(0.34, 0.27, 0.18, 0.56 + wetness * 0.22) if tire else Color(0.40, 0.32, 0.22, 0.62 + wetness * 0.20)
	decal.upper_fade = 0.15
	decal.lower_fade = 0.1
	decal.albedo_mix = 0.85
	add_child(decal)
	decal.global_position = position + Vector3.UP * 0.045
	# Une Decal projette suivant son axe local -Z : la rotation X de 90°
	# couche sa texture sur le sol horizontal au lieu de la laisser verticale.
	decal.global_rotation = Vector3(PI * 0.5, yaw, 0.0)
	_decals.append({"node": decal, "age": 0.0, "lifetime": DECAL_LIFETIME * (1.0 + wetness * 0.45)})
	_play_sand_foley(tire, position)


func _update_decals(delta: float) -> void:
	for i in range(_decals.size() - 1, -1, -1):
		var entry: Dictionary = _decals[i]
		entry.age = float(entry.age) + delta
		if float(entry.age) >= float(entry.lifetime):
			if is_instance_valid(entry.node):
				entry.node.queue_free()
			_decals.remove_at(i)
		else:
			_decals[i] = entry


func _setup_sand_audio() -> void:
	_footstep_audio = AudioStreamPlayer3D.new()
	_footstep_audio.name = "SandFootstepAudio"
	_footstep_audio.volume_db = -7.0
	_footstep_audio.max_distance = 18.0
	_footstep_audio.unit_size = 5.0
	_footstep_audio.stream = _make_foley_stream(false)
	add_child(_footstep_audio)

	_tire_audio = AudioStreamPlayer3D.new()
	_tire_audio.name = "SandTireAudio"
	_tire_audio.volume_db = -12.0
	_tire_audio.max_distance = 30.0
	_tire_audio.unit_size = 7.0
	_tire_audio.stream = _make_foley_stream(true)
	add_child(_tire_audio)


func _play_sand_foley(tire: bool, world_position: Vector3) -> void:
	var player := _tire_audio if tire else _footstep_audio
	if player == null or player.playing:
		return
	player.global_position = world_position
	player.play()


func _make_foley_stream(tire: bool) -> AudioStreamWAV:
	# Petit bruitage procédural local : aucun fichier audio externe à télécharger.
	# L'enveloppe courte évite les clics et limite le coût mémoire/CPU.
	const SAMPLE_RATE := 22050
	var duration := 0.18 if tire else 0.105
	var sample_count := int(SAMPLE_RATE * duration)
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var previous_noise := 0.0
	for i in range(sample_count):
		var t := float(i) / float(sample_count)
		var noise := rng.randf_range(-1.0, 1.0)
		previous_noise = lerpf(previous_noise, noise, 0.42 if tire else 0.24)
		var envelope := pow(1.0 - t, 2.2)
		var transient := exp(-t * (38.0 if tire else 55.0))
		var sample := previous_noise * envelope * (0.30 if tire else 0.48)
		sample += noise * transient * (0.20 if tire else 0.36)
		if tire:
			sample *= 0.72 + 0.28 * sin(t * PI * 5.0)
		bytes.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
	stream.data = bytes
	return stream


func _make_mark_texture(tire: bool) -> Texture2D:
	var image := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in range(64):
		for x in range(64):
			var nx := (float(x) - 31.5) / 31.5
			var ny := (float(y) - 31.5) / 31.5
			var alpha := 0.0
			if tire:
				var edge := maxf(absf(nx) / 0.62, absf(ny) / 0.96)
				alpha = clampf((1.0 - edge) * 5.0, 0.0, 1.0)
			else:
				var heel := Vector2(nx / 0.56, (ny + 0.42) / 0.42).length()
				var toe := Vector2(nx / 0.66, (ny - 0.34) / 0.52).length()
				alpha = maxf(clampf((1.0 - heel) * 5.0, 0.0, 1.0), clampf((1.0 - toe) * 4.0, 0.0, 1.0))
			image.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
	return ImageTexture.create_from_image(image)
