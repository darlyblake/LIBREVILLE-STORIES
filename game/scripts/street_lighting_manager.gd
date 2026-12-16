extends Node
## Allume les lampadaires présents dans le GLB de la carte lorsque la nuit tombe.
## Les sources sont créées uniquement sur les objets dont le nom identifie un luminaire.
## Le nombre de lumières actives est plafonné pour préserver les petites configurations.

const REPOSITORY_LAMP_POST_SCENE: PackedScene = preload("res://solar-street-light.glb")
const REPOSITORY_LAMP_PROGRESS: Array[float] = [0.08, 0.36, 0.64, 0.92]

const LAMP_NAME_HINTS: Array[String] = [
	"lampadaire", "lamp", "streetlight", "street_light", "streetlamp", "street_lamp",
	"lightpole", "light_pole", "lamp_post", "lamppost", "poteau_eclairage", "candela", "eclairage_public"
]
const WINDOW_NAME_HINTS: Array[String] = [
	"window", "windows", "fenetre", "fenetres", "vitre", "vitrage", "baie_vitree"
]
const SIGN_NAME_HINTS: Array[String] = [
	"enseigne", "signage", "neon", "led_sign", "lightbox", "panneau_lumineux"
]
const SHOP_NAME_HINTS: Array[String] = [
	"commerce", "commercial", "boutique", "shop", "storefront", "shopfront", "magasin"
]
const GLASS_NAME_HINTS: Array[String] = [
	"glass", "glasswork", "vitrine", "vitrines", "vitrine_marchande"
]

@export_range(4, 64, 1) var max_active_lights: int = 32
@export_range(30.0, 400.0, 10.0) var activation_radius: float = 220.0
@export_range(6.0, 28.0, 1.0) var light_range: float = 16.0
@export_range(0.2, 4.0, 0.1) var light_energy: float = 1.8
@export var night_start_hour: int = 18
@export var night_end_hour: int = 6

var _world_map: Node
var _player: Node3D
var _lights: Array[OmniLight3D] = []
var _halos: Array[Sprite3D] = []
var _halo_texture: GradientTexture2D
var _halo_material: StandardMaterial3D
var _emissive_surfaces: Array[Dictionary] = []
var _target_light_ids: Dictionary = {}
var _target_night_factor: float = 0.0
var _last_night_state: bool = false
var _scan_complete: bool = false
var _refresh_elapsed: float = 0.0
var _weather_cloud_cover: float = 0.0
var _weather_rain_intensity: float = 0.0


func _ready() -> void:
	var scene_root := get_parent()
	_world_map = scene_root.get_node_or_null("WorldMap")
	_player = scene_root.get_node_or_null("Player") as Node3D
	var weather_manager := get_node_or_null("/root/WeatherManager")
	if weather_manager != null and weather_manager.has_signal("weather_changed"):
		if not weather_manager.weather_changed.is_connected(_on_weather_changed):
			weather_manager.weather_changed.connect(_on_weather_changed)
		if weather_manager.has_method("get_weather_state"):
			_on_weather_changed(weather_manager.call("get_weather_state"))
	_apply_graphics_profile()
	call_deferred("_wait_and_scan_map")


func _process(delta: float) -> void:
	if not _scan_complete:
		return
	_update_light_fades(delta)
	_refresh_elapsed += delta
	if _refresh_elapsed < 1.0:
		return
	_refresh_elapsed = 0.0
	_update_lights()


func _apply_graphics_profile() -> void:
	# Respecte le profil choisi dans le menu avant de créer les lumières.
	var config := ConfigFile.new()
	if config.load("user://graphics_settings.cfg") != OK:
		return
	var quality := clampi(int(config.get_value("graphics", "quality", 2)), 0, 2)
	var profile_light_cap := 32
	var profile_radius := 220.0
	match quality:
		0: # Performance : peu de sources simultanées sur les GPU modestes.
			profile_light_cap = 8
			profile_radius = 140.0
		1: # Équilibrée.
			profile_light_cap = 16
			profile_radius = 180.0
		2: # Élevée.
			profile_light_cap = 32
			profile_radius = 220.0
	max_active_lights = mini(max_active_lights, profile_light_cap)
	activation_radius = minf(activation_radius, profile_radius)


func _wait_and_scan_map() -> void:
	for frame_index in range(900):
		if not is_inside_tree():
			return
		if _world_map != null and _world_map.get("_dem_loaded") == true:
			break
		await get_tree().process_frame
	if not is_inside_tree():
		return
	if _world_map == null or _world_map.get("_dem_loaded") != true:
		push_warning("StreetLighting : carte non chargée, détection des lampadaires impossible.")
		return
	var map_root: Node3D = _world_map.call("get_loaded_map") as Node3D
	if map_root == null:
		push_warning("StreetLighting : racine de carte introuvable.")
		return
	_create_halo_texture()
	_place_repository_lamp_posts(map_root)
	_discover_lamp_posts(map_root)
	_discover_emissive_surfaces(map_root)
	_scan_complete = true
	_update_lights()
	print("LIBREVILLE STORIES | éclairage public : %d lampadaires actifs max ; %d surfaces de fenêtres/enseignes préparées" % [max_active_lights, _emissive_surfaces.size()])
	if _lights.is_empty():
		push_warning("StreetLighting : aucun nom de lampadaire reconnu dans le GLB. Les noms des objets du modèle doivent être audités avant de placer des lumières.")


func _place_repository_lamp_posts(map_root: Node3D) -> void:
	# Le modèle solaire ajouté à la racine du dépôt remplace les poteaux factices.
	# Les positions suivent les deux axes GPS documentés des rangées de la promenade.
	if REPOSITORY_LAMP_POST_SCENE == null:
		push_error("StreetLighting : solar-street-light.glb impossible à charger.")
		return
	var world_map := get_parent().get_node_or_null("WorldMap")
	if world_map == null or not world_map.has_method("terrain_height_at_world"):
		push_warning("StreetLighting : relief indisponible pour poser les lampadaires solaires.")
		return
	var created := 0
	for row_index in range(2):
		for index in range(REPOSITORY_LAMP_PROGRESS.size()):
			var progress: float = REPOSITORY_LAMP_PROGRESS[index]
			var axis_position: Vector3 = BaieDesRoisSurvey.ROW_A_START.lerp(BaieDesRoisSurvey.ROW_A_END, progress)
			var outward: Vector3 = -BaieDesRoisSurvey.ROW_B_NORMAL if row_index == 0 else BaieDesRoisSurvey.ROW_B_NORMAL
			if row_index == 1:
				axis_position += BaieDesRoisSurvey.ROW_B_OFFSET
			var post := REPOSITORY_LAMP_POST_SCENE.instantiate() as Node3D
			if post == null:
				continue
			post.name = "Lampadaire_Solaire_Rangee%s_%02d" % ["A" if row_index == 0 else "B", index + 1]
			map_root.add_child(post)
			post.global_position = axis_position + outward * 5.7
			var bounds := _get_candidate_world_bounds(post)
			if bounds.size == Vector3.ZERO:
				post.queue_free()
				continue
			var ground_y := float(world_map.call("terrain_height_at_world", post.global_position.x, post.global_position.z))
			post.global_position.y += ground_y - bounds.position.y + 0.035
			var stack: Array[Node] = [post]
			while not stack.is_empty():
				var current: Node = stack.pop_back()
				for child in current.get_children():
					stack.append(child)
				if current is GeometryInstance3D:
					(current as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			created += 1
	print("LIBREVILLE STORIES | modèle solar-street-light.glb implanté sur la promenade : %d lampadaires" % created)


func _discover_lamp_posts(map_root: Node3D) -> void:
	var candidates: Array[Node3D] = []
	var pending: Array[Node] = [map_root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		for child in current.get_children():
			pending.append(child)
		if not current is Node3D or current == map_root:
			continue
		if _is_lamp_name(str(current.name)):
			candidates.append(current as Node3D)

	for candidate in candidates:
		var bounds := _get_candidate_world_bounds(candidate)
		if bounds.size == Vector3.ZERO:
			continue
		var lamp := OmniLight3D.new()
		lamp.name = "RuntimeStreetLight"
		lamp.light_color = Color(1.0, 0.78, 0.48)
		lamp.light_energy = light_energy
		lamp.omni_range = light_range
		lamp.omni_attenuation = 1.35
		lamp.shadow_enabled = false
		lamp.light_specular = 0.35
		add_child(lamp)
		var lamp_position := Vector3(bounds.get_center().x, bounds.position.y + bounds.size.y * 0.88, bounds.get_center().z)
		lamp.global_position = lamp_position
		lamp.visible = false
		_lights.append(lamp)
		var halo := Sprite3D.new()
		halo.name = "RuntimeStreetLightHalo"
		halo.texture = _halo_texture
		halo.pixel_size = 0.055
		halo.modulate = Color(1.0, 0.82, 0.58, 0.0)
		halo.material_override = _halo_material
		add_child(halo)
		halo.global_position = lamp_position
		halo.visible = false
		_halos.append(halo)


func _discover_emissive_surfaces(map_root: Node3D) -> void:
	# Les matériaux d'origine sont dupliqués : textures, normales et rugosité
	# restent intactes. Seule l'émission est ajoutée aux surfaces explicitement
	# nommées comme fenêtres ou enseignes dans le GLB.
	var pending: Array[Node] = [map_root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		for child in current.get_children():
			pending.append(child)
		if not current is MeshInstance3D:
			continue
		var mesh_instance := current as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var node_name := _normalize_name(str(mesh_instance.name))
		var node_is_window := _contains_any_hint(node_name, WINDOW_NAME_HINTS)
		var node_is_sign := _contains_any_hint(node_name, SIGN_NAME_HINTS)
		var inside_shop := _has_named_ancestor(mesh_instance, map_root, SHOP_NAME_HINTS)
		for surface_index in range(mesh_instance.mesh.get_surface_count()):
			# surface_get_name() existe sur ArrayMesh, pas sur les PrimitiveMesh
			# comme BoxMesh, CylinderMesh ou SphereMesh.
			var surface_name := ""
			if mesh_instance.mesh is ArrayMesh:
				surface_name = _normalize_name((mesh_instance.mesh as ArrayMesh).surface_get_name(surface_index))
			var base_material := mesh_instance.get_active_material(surface_index)
			if base_material == null:
				continue
			var material_name := _normalize_name(str(base_material.resource_name))
			var ancestor_is_window := _has_named_ancestor(mesh_instance, map_root, WINDOW_NAME_HINTS)
			var ancestor_is_sign := _has_named_ancestor(mesh_instance, map_root, SIGN_NAME_HINTS)
			var surface_is_sign := node_is_sign or ancestor_is_sign or _contains_any_hint(surface_name, SIGN_NAME_HINTS) or _contains_any_hint(material_name, SIGN_NAME_HINTS)
			var surface_is_window := node_is_window or ancestor_is_window or _contains_any_hint(surface_name, WINDOW_NAME_HINTS) or _contains_any_hint(material_name, WINDOW_NAME_HINTS)
			# Les vitrines sans nom "fenêtre" sont reconnues uniquement dans un groupe commercial explicite.
			if inside_shop and (_contains_any_hint(node_name, GLASS_NAME_HINTS) or _contains_any_hint(surface_name, GLASS_NAME_HINTS) or _contains_any_hint(material_name, GLASS_NAME_HINTS)):
				surface_is_window = true
			if not surface_is_window and not surface_is_sign:
				continue
			if not base_material is StandardMaterial3D:
				continue
			var lit_material := (base_material as StandardMaterial3D).duplicate() as StandardMaterial3D
			if lit_material == null:
				continue
			lit_material.emission_enabled = true
			lit_material.emission = Color(1.0, 0.70, 0.40) if surface_is_window else Color(1.0, 0.48, 0.16)
			lit_material.emission_energy_multiplier = 0.0
			mesh_instance.set_surface_override_material(surface_index, lit_material)
			# Occupation des logements : une partie des fenêtres reste éteinte,
			# les autres varient légèrement en intensité. Le motif est stable d'une
			# partie à l'autre et ne dépend pas du hasard à chaque image.
			var stable_key := "%s:%d" % [str(mesh_instance.get_path()), surface_index]
			var variation := float(posmod(stable_key.hash(), 1000)) / 1000.0
			var intensity := (0.0 if variation < 0.18 else lerpf(0.42, 0.95, variation))
			if surface_is_sign:
				intensity = lerpf(1.05, 1.35, variation)
			_emissive_surfaces.append({"material": lit_material, "intensity": intensity})


func _normalize_name(value: String) -> String:
	return value.to_lower().strip_edges().replace(" ", "_").replace("-", "_")

func _has_named_ancestor(node: Node, stop: Node, hints: Array[String]) -> bool:
	var ancestor := node.get_parent()
	while ancestor != null and ancestor != stop:
		if _contains_any_hint(_normalize_name(str(ancestor.name)), hints):
			return true
		ancestor = ancestor.get_parent()
	return false

func _contains_any_hint(value: String, hints: Array[String]) -> bool:
	for hint in hints:
		if value.contains(hint):
			return true
	return false


func _create_halo_texture() -> void:
	# Un seul matériau partagé par tous les halos : évite une allocation par lampadaire.
	_halo_material = StandardMaterial3D.new()
	_halo_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_halo_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_halo_material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_halo_material.albedo_color = Color(1.0, 0.84, 0.62, 0.42)
	_halo_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1.0, 0.86, 0.62, 0.42))
	gradient.add_point(0.34, Color(1.0, 0.72, 0.42, 0.18))
	gradient.set_color(1, Color(1.0, 0.62, 0.30, 0.0))
	_halo_texture = GradientTexture2D.new()
	_halo_texture.gradient = gradient
	_halo_texture.fill = GradientTexture2D.FILL_RADIAL
	_halo_texture.fill_from = Vector2(0.5, 0.5)
	_halo_texture.fill_to = Vector2(1.0, 0.5)
	_halo_texture.width = 64
	_halo_texture.height = 64

func _get_candidate_world_bounds(candidate: Node3D) -> AABB:
	var combined := AABB()
	var found := false
	var pending: Array[Node] = [candidate]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		for child in current.get_children():
			pending.append(child)
		if not current is MeshInstance3D:
			continue
		var mesh_instance := current as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var bounds: AABB = mesh_instance.get_aabb() * mesh_instance.global_transform
		if not found:
			combined = bounds
			found = true
		else:
			combined = combined.merge(bounds)
	return combined if found else AABB()


func _is_lamp_name(value: String) -> bool:
	var normalized := value.to_lower().replace(" ", "_").replace("-", "_")
	for hint in LAMP_NAME_HINTS:
		if normalized.contains(hint):
			return true
	return false


func _on_weather_changed(state: Dictionary) -> void:
	_weather_cloud_cover = clampf(float(state.get("cloud_cover", 0.0)), 0.0, 1.0)
	_weather_rain_intensity = clampf(float(state.get("rain_intensity", 0.0)), 0.0, 1.0)

func _update_lights() -> void:
	var clock := get_node_or_null("/root/WorldClock")
	if clock == null:
		return
	var hour := int(clock.get("hour"))
	var minute := int(clock.get("minute"))
	var time_of_day := float(hour) + float(minute) / 60.0
	# Extinction progressive au crepuscule et a l'aube.
	var evening_factor := clampf((time_of_day - float(night_start_hour - 1)) / 2.0, 0.0, 1.0)
	var morning_factor := 1.0 - clampf((time_of_day - float(night_end_hour - 1)) / 2.0, 0.0, 1.0)
	evening_factor = evening_factor * evening_factor * (3.0 - 2.0 * evening_factor)
	morning_factor = morning_factor * morning_factor * (3.0 - 2.0 * morning_factor)
	var twilight_factor := maxf(evening_factor, morning_factor)
	# Les averses et les nuages très denses peuvent déclencher un éclairage d’appoint en journée.
	var storm_darkness := maxf(_weather_cloud_cover * 0.24, _weather_rain_intensity * 0.38)
	var night_factor := maxf(twilight_factor, storm_darkness)
	var is_night := night_factor > 0.02
	var player_position := _player.global_position if is_instance_valid(_player) else Vector3.ZERO
	var nearby: Array[Dictionary] = []
	if is_night:
		for light in _lights:
			if not is_instance_valid(light):
				continue
			var distance := light.global_position.distance_to(player_position)
			if distance <= activation_radius:
				nearby.append({"light": light, "distance": distance})
		nearby.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return float(a.distance) < float(b.distance)
		)
	var active_count := mini(max_active_lights, nearby.size())
	_target_light_ids.clear()
	for index in range(active_count):
		var light: OmniLight3D = nearby[index].light
		_target_light_ids[light.get_instance_id()] = true
	_target_night_factor = night_factor if is_night else 0.0
	_last_night_state = is_night


func _update_light_fades(delta: float) -> void:
	var fade_weight := clampf(delta * 2.8, 0.0, 1.0)
	for surface in _emissive_surfaces:
		var material := surface.get("material") as StandardMaterial3D
		if is_instance_valid(material):
			var emissive_target := _target_night_factor * 0.72 * float(surface.get("intensity", 1.0))
			material.emission_energy_multiplier = lerpf(material.emission_energy_multiplier, emissive_target, fade_weight)
	for index in range(_lights.size()):
		var light := _lights[index]
		if not is_instance_valid(light):
			continue
		var target_energy := light_energy * _target_night_factor if _target_light_ids.has(light.get_instance_id()) else 0.0
		light.visible = target_energy > 0.01 or light.light_energy > 0.02
		light.light_energy = lerpf(light.light_energy, target_energy, fade_weight)
		if index < _halos.size():
			var halo := _halos[index]
			if is_instance_valid(halo):
				var halo_alpha := clampf(light.light_energy / maxf(light_energy, 0.01), 0.0, 1.0) * 0.34
				var halo_color := halo.modulate
				halo_color.a = lerpf(halo_color.a, halo_alpha, fade_weight)
				halo.modulate = halo_color
				halo.visible = halo_alpha > 0.01 or halo_color.a > 0.01
