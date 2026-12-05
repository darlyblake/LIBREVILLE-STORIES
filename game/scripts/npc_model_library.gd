extends Node
## Bibliothèque partagée de modèles civils GLB.
## Les modèles sont des gabarits visuels réutilisables : l'identité reste dans PopulationManager.
## Les modèles statiques sont acceptés ; les animations sont facultatives.

const MOTION_PROFILE = preload("res://game/scripts/humanoid_motion_profile.gd")

const MODEL_DIRS := [
	"res://assets/models/characters",
	"res://assets/characters/library",
	"res://assets/characters/base",
	"res://assets/characters/variants"
]

var model_paths: Array[String] = []
var _scene_cache: Dictionary = {}
var _rejected_paths: Array[String] = []

func _ready() -> void:
	reload_library()

func reload_library() -> void:
	model_paths.clear()
	_scene_cache.clear()
	_rejected_paths.clear()
	for directory_path in MODEL_DIRS:
		_scan_directory_recursive(directory_path)
	model_paths.sort()
	print(
		"NPC MODEL LIBRARY | %d modèle(s) GLB détecté(s) | %d rejeté(s) | dossiers : %s"
		% [model_paths.size(), _rejected_paths.size(), ", ".join(PackedStringArray(MODEL_DIRS))]
	)
	if model_paths.is_empty():
		push_warning("NPC MODEL LIBRARY | Aucun GLB. Copier les personnages dans assets/characters/library/ ou assets/characters/base/.")

func _scan_directory_recursive(directory_path: String) -> void:
	var directory := DirAccess.open(directory_path)
	if directory == null:
		return
	directory.list_dir_begin()
	var file_name := directory.get_next()
	while not file_name.is_empty():
		if file_name.begins_with("."):
			file_name = directory.get_next()
			continue
		var full_path := directory_path.path_join(file_name)
		if directory.current_is_dir():
			_scan_directory_recursive(full_path)
		elif file_name.get_extension().to_lower() == "glb" and not model_paths.has(full_path):
			model_paths.append(full_path)
		file_name = directory.get_next()
	directory.list_dir_end()

func get_model_path_for_resident(resident: Dictionary) -> String:
	if model_paths.is_empty():
		return ""
	var resident_id := str(resident.get("id", resident.get("resident_id", "")))
	if resident_id.is_empty():
		return ""
	var stable_index := posmod(hash(resident_id), model_paths.size())
	return model_paths[stable_index]

func instantiate_for_resident(resident: Dictionary) -> Node3D:
	if model_paths.is_empty():
		return null
	var resident_id := str(resident.get("id", resident.get("resident_id", "")))
	if resident_id.is_empty():
		return null
	# Le choix reste déterministe pour qu'un habitant conserve son apparence.
	# Si un GLB est invalide, essayer les autres modèles du catalogue.
	var first_index := posmod(hash(resident_id), model_paths.size())
	for offset in range(model_paths.size()):
		var model_path := model_paths[(first_index + offset) % model_paths.size()]
		var packed := _get_validated_scene(model_path)
		if packed == null:
			continue
		var instance := packed.instantiate() as Node3D
		if instance == null:
			continue
		instance.name = "ResidentModel_%s" % resident_id
		instance.set_meta("resident_id", resident_id)
		instance.set_meta("npc_model_path", model_path)
		instance.set_meta("npc_current_motion", "")
		instance.set_meta("npc_has_skeleton", _find_skeleton(instance) != null)
		instance.set_meta("npc_has_animations", _find_animation_player(instance) != null)
		# Le profil doit exister avant le premier idle, pas seulement au premier pas.
		var age_years := int(resident.get("age_years", resident.get("age", 28)))
		var gender := str(resident.get("gender", resident.get("sex", "homme")))
		instance.set_meta("motion_profile", MOTION_PROFILE.build(gender, age_years, resident_id.hash()))
		play_motion(instance, "idle")
		return instance
	return null

func play_motion(actor: Node3D, state: String, motion_speed: float = 1.0) -> void:
	if not is_instance_valid(actor):
		return
	var animation_player := _find_animation_player(actor)
	if animation_player == null:
		return
	var profile: Dictionary = actor.get_meta("motion_profile", {})
	var cadence := float(profile.get("walk_animation_rate", profile.get("cadence", 1.0)))
	if state == "run":
		cadence = float(profile.get("run_animation_rate", cadence * 1.08))
	var base_rate := cadence if state == "walk" or state == "run" else 1.0
	animation_player.speed_scale = clampf(base_rate * motion_speed, 0.45, 1.8)
	var current_motion := str(actor.get_meta("npc_current_motion", ""))
	if current_motion == state:
		return
	var animation_name := _resolve_motion(animation_player, state)
	if animation_name.is_empty():
		return
	actor.set_meta("npc_current_motion", state)
	animation_player.playback_default_blend_time = 0.22
	animation_player.play(animation_name, 0.20)

func _resolve_motion(player: AnimationPlayer, state: String) -> StringName:
	var aliases: Array[String] = []
	if state == "walk":
		aliases = ["walk_loop", "walk_fwd_loop", "walking", "walk", "walk_forward"]
	elif state == "run":
		aliases = ["run_loop", "run_fwd_loop", "running", "run", "sprint_loop", "sprint", "jog_fwd_loop", "jog"]
	else:
		aliases = ["idle_loop", "idle", "idle_breathing", "stand", "breathing"]
	var names := player.get_animation_list()
	for candidate in aliases:
		for animation_name in names:
			if String(animation_name).to_lower() == candidate:
				return animation_name
	for candidate in aliases:
		for animation_name in names:
			if String(animation_name).to_lower().contains(candidate):
				return animation_name
	return &""

func _get_validated_scene(model_path: String) -> PackedScene:
	if _scene_cache.has(model_path):
		return _scene_cache[model_path] as PackedScene
	if _rejected_paths.has(model_path) or not ResourceLoader.exists(model_path):
		return null
	var packed := load(model_path) as PackedScene
	if packed == null:
		_rejected_paths.append(model_path)
		push_warning("NPC MODEL LIBRARY | GLB impossible à charger : " + model_path)
		return null
	var instance := packed.instantiate()
	if instance == null or not (instance is Node3D):
		_rejected_paths.append(model_path)
		if instance != null:
			instance.free()
		push_warning("NPC MODEL LIBRARY | Racine Node3D absente : " + model_path)
		return null
	var has_visual := _has_visual_content(instance)
	var skeleton := _find_skeleton(instance)
	var animation_player := _find_animation_player(instance)
	var has_animations := animation_player != null and not animation_player.get_animation_list().is_empty()
	instance.free()
	# Ne plus rejeter un personnage simplement parce qu'il n'a pas de rig ou d'animation.
	# Les modèles statiques restent visibles et se déplacent avec le contrôleur de PNJ.
	if not has_visual:
		_rejected_paths.append(model_path)
		push_warning("NPC MODEL LIBRARY | Modèle sans mesh visible ignoré : " + model_path)
		return null
	_scene_cache[model_path] = packed
	print(
		"NPC MODEL LIBRARY | Modèle accepté : %s | squelette=%s | animations=%s"
		% [model_path, "oui" if skeleton != null else "non", "oui" if has_animations else "non"]
	)
	return packed

func _has_visual_content(node: Node) -> bool:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		return true
	if node is Sprite3D and (node as Sprite3D).texture != null:
		return true
	for child in node.get_children():
		if _has_visual_content(child):
			return true
	return false

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func get_library_stats() -> Dictionary:
	return {
		"detected": model_paths.size(),
		"rejected": _rejected_paths.size(),
		"loaded": _scene_cache.size()
	}
