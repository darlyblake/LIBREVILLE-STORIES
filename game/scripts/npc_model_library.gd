extends Node
## Bibliothèque partagée de modèles civils GLB.
## Un modèle féminin n'est attribué qu'aux résidentes ; un modèle masculin n'est
## jamais attribué à une résidente. Les modèles neutres servent de repli.
## Les identités restent dans PopulationManager.

const MOTION_PROFILE = preload("res://game/scripts/humanoid_motion_profile.gd")
const MODEL_DIRS := [
	"res://assets/models/characters",
	"res://assets/models/characters/children",
	"res://assets/models/characters/elderly",
	"res://assets/characters/library",
	"res://assets/characters/base",
	"res://assets/characters/variants"
]
const FEMALE_HAIR_TINTS: Array[Color] = [
	Color("#241a18"), Color("#38231d"), Color("#171313"),
	Color("#43242b"), Color("#30201b")
]
const FEMALE_CLOTHING_TINTS: Array[Color] = [
	Color("#d7c4ad"), Color("#b8c8c0"), Color("#c6a9a0"),
	Color("#aebbd0"), Color("#d1c39b"), Color("#b7a8c8")
]

var model_paths: Array[String] = []
var _scene_cache: Dictionary = {}
var _rejected_paths: Array[String] = []

func _ready() -> void:
	if OS.get_environment("BAIE_DES_ROIS_TEST") == "1":
		return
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
			# UAL1/UAL2 sont des bibliothèques de mouvements/mannequins de référence,
			# pas des habitants. Ne jamais les proposer comme modèles de PNJ.
			var normalized_path := full_path.to_lower().replace("\\", "/")
			if normalized_path.contains("/ual1_standard.glb") or normalized_path.contains("/ual2_standard.glb"):
				file_name = directory.get_next()
				continue
			model_paths.append(full_path)
		file_name = directory.get_next()
	directory.list_dir_end()

func _normalize_gender(value: String) -> String:
	var raw := value.strip_edges().to_lower()
	if raw in ["femme", "female", "woman", "girl", "f", "féminin", "feminin"]:
		return "female"
	if raw in ["homme", "male", "man", "boy", "m", "masculin"]:
		return "male"
	return "neutral"

func _model_gender_from_path(model_path: String) -> String:
	var path := model_path.to_lower().replace("\\", "/")
	var file_name := path.get_file()
	if path.contains("/female/") or path.contains("/females/") or file_name.begins_with("female_") or file_name.begins_with("woman-") or file_name.begins_with("woman_"):
		return "female"
	if path.contains("/male/") or path.contains("/males/") or path.contains("/elderly/") or file_name.begins_with("male_") or file_name.begins_with("man-") or file_name.begins_with("man_") or file_name.begins_with("oldman_") or file_name.begins_with("old_man_"):
		return "male"
	return "neutral"

func _is_child_model_path(model_path: String) -> bool:
	var path := model_path.to_lower().replace("\\", "/")
	return path.contains("/children/") or path.get_file().contains("_child_")

func _candidate_paths_for_resident(resident: Dictionary) -> Array[String]:
	var gender := _normalize_gender(str(resident.get("gender", resident.get("sex", ""))))
	var age_years := int(resident.get("age_years", resident.get("age", 28)))
	var use_child_models := age_years >= 5 and age_years < 13
	# Les nourrissons et très jeunes enfants n'utilisent pas un rig enfant
	# générique : le générateur procédural de secours reste utilisé.
	if age_years < 5:
		return []

	# Les modèles elderly du genre correspondant sont prioritaires dès 65 ans.
	# Les femmes âgées ne reçoivent jamais un modèle masculin et inversement.
	var elderly_ordered: Array[String] = []
	if age_years >= 65 and gender != "neutral":
		var elderly_paths: Array[String] = []
		for model_path in model_paths:
			var normalized_path := model_path.to_lower().replace("\\", "/")
			if normalized_path.contains("/elderly/") and _model_gender_from_path(model_path) == gender:
				elderly_paths.append(model_path)
		if not elderly_paths.is_empty():
			elderly_paths.sort()
			var elderly_start := posmod(hash(str(resident.get("id", resident.get("resident_id", "")))), elderly_paths.size())
			for offset in range(elderly_paths.size()):
				elderly_ordered.append(elderly_paths[(elderly_start + offset) % elderly_paths.size()])

	var specific: Array[String] = []
	var neutral: Array[String] = []
	var fallback_specific: Array[String] = []
	var fallback_neutral: Array[String] = []
	for model_path in model_paths:
		var normalized_model_path := model_path.to_lower().replace("\\", "/")
		if age_years >= 65 and normalized_model_path.contains("/elderly/") and _model_gender_from_path(model_path) == gender:
			continue # Déjà classé dans la liste prioritaire ci-dessus.
		var model_gender := _model_gender_from_path(model_path)
		var is_child_model := _is_child_model_path(model_path)
		if use_child_models and is_child_model:
			if model_gender == gender and gender != "neutral":
				specific.append(model_path)
			elif model_gender == "neutral":
				neutral.append(model_path)
		elif not use_child_models and not is_child_model:
			if model_gender == gender and gender != "neutral":
				fallback_specific.append(model_path)
			elif model_gender == "neutral":
				fallback_neutral.append(model_path)

	# Un enfant de 5 à 12 ans reçoit d'abord un modèle enfant du genre
	# correspondant. Si un modèle manque, on retombe sur le modèle adulte
	# correspondant plutôt que d'attribuer un mauvais genre.
	if use_child_models and specific.is_empty() and neutral.is_empty():
		specific = fallback_specific
		neutral = fallback_neutral
	elif not use_child_models:
		specific = fallback_specific
		neutral = fallback_neutral

	var resident_id := str(resident.get("id", resident.get("resident_id", "")))
	var ordered: Array[String] = []
	for elderly_path in elderly_ordered:
		ordered.append(elderly_path)
	if not specific.is_empty():
		var specific_start := posmod(hash(resident_id), specific.size())
		for offset in range(specific.size()):
			ordered.append(specific[(specific_start + offset) % specific.size()])
	if not neutral.is_empty():
		var neutral_start := posmod(hash(resident_id), neutral.size())
		for offset in range(neutral.size()):
			ordered.append(neutral[(neutral_start + offset) % neutral.size()])
	return ordered

func get_model_path_for_resident(resident: Dictionary) -> String:
	var candidates := _candidate_paths_for_resident(resident)
	return candidates[0] if not candidates.is_empty() else ""

func instantiate_for_resident(resident: Dictionary) -> Node3D:
	var candidates := _candidate_paths_for_resident(resident)
	if candidates.is_empty():
		return null
	var resident_id := str(resident.get("id", resident.get("resident_id", "")))
	if resident_id.is_empty():
		return null

	for model_path in candidates:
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
		instance.set_meta("npc_model_gender", _model_gender_from_path(model_path))
		instance.set_meta("npc_has_skeleton", _find_skeleton(instance) != null)
		var animation_player := _find_animation_player(instance)
		instance.set_meta("npc_has_animations", animation_player != null and not animation_player.get_animation_list().is_empty())
		var age_years := int(resident.get("age_years", resident.get("age", 28)))
		var gender := str(resident.get("gender", resident.get("sex", "homme")))
		instance.set_meta("motion_profile", MOTION_PROFILE.build(gender, age_years, resident_id.hash()))
		_apply_resident_variation(instance, resident)
		play_motion(instance, "idle")
		return instance
	return null

func _apply_resident_variation(actor: Node3D, resident: Dictionary) -> void:
	var resident_id := str(resident.get("id", resident.get("resident_id", "")))
	var rng := RandomNumberGenerator.new()
	rng.seed = abs(hash(resident_id))
	actor.scale *= Vector3(
		rng.randf_range(0.985, 1.015),
		rng.randf_range(0.975, 1.035),
		rng.randf_range(0.985, 1.015)
	)
	# Les teintes de cheveux et de vêtements ne sont appliquées qu'aux modèles
	# féminins, et uniquement lorsque les matériaux portent un nom identifiable.
	if _normalize_gender(str(resident.get("gender", resident.get("sex", "")))) == "female":
		_apply_material_variation_recursive(actor, rng)

func _apply_material_variation_recursive(node: Node, rng: RandomNumberGenerator) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			for surface_index in range(mesh_instance.mesh.get_surface_count()):
				var source := mesh_instance.get_active_material(surface_index) as StandardMaterial3D
				if source == null:
					continue
				var material_name := source.resource_name.to_lower()
				var tint := Color.WHITE
				if material_name.contains("hair") or material_name.contains("cheveu"):
					tint = FEMALE_HAIR_TINTS[rng.randi_range(0, FEMALE_HAIR_TINTS.size() - 1)]
				elif material_name.contains("cloth") or material_name.contains("dress") or material_name.contains("shirt") or material_name.contains("top") or material_name.contains("skirt") or material_name.contains("pants") or material_name.contains("fabric"):
					tint = FEMALE_CLOTHING_TINTS[rng.randi_range(0, FEMALE_CLOTHING_TINTS.size() - 1)]
				elif material_name.contains("skin") or material_name.contains("face") or material_name.contains("body"):
					var brightness := rng.randf_range(0.96, 1.04)
					tint = Color(brightness, brightness, brightness)
				if tint != Color.WHITE:
					var varied := source.duplicate() as StandardMaterial3D
					varied.albedo_color = source.albedo_color * tint
					mesh_instance.set_surface_override_material(surface_index, varied)
	for child in node.get_children():
		_apply_material_variation_recursive(child, rng)

## Expressions faciales basées sur les blend shapes réellement présents dans le GLB.
## Retourne false si le modèle ne possède aucun morph target compatible.
func set_facial_expression(actor: Node3D, expression: String, intensity: float = 1.0) -> bool:
	if not is_instance_valid(actor):
		return false
	var aliases := {
		"neutral": [],
		"smile": ["smile", "mouthsmile", "happy"],
		"sad": ["sad", "frown", "mouthfrown"],
		"angry": ["angry", "browdown", "anger"],
		"surprised": ["surprise", "mouthopen", "jawopen"],
		"blink": ["blink", "ey blink", "eyelidclose", "closeeyes"]
	}
	var key := expression.strip_edges().to_lower()
	if not aliases.has(key):
		return false
	var found_any := [false]
	var clamped_intensity := clampf(intensity, 0.0, 1.0)
	_apply_expression_recursive(actor, aliases[key], clamped_intensity, found_any)
	actor.set_meta("npc_facial_expression", key)
	return bool(found_any[0])

func _apply_expression_recursive(node: Node, targets: Array, intensity: float, found_any: Array) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			for index in range(mesh_instance.get_blend_shape_count()):
				var shape_name := str(mesh_instance.mesh.get_blend_shape_name(index)).to_lower().replace("_", "").replace(" ", "")
				mesh_instance.set_blend_shape_value(index, 0.0)
				for target in targets:
					var normalized_target := str(target).to_lower().replace("_", "").replace(" ", "")
					if not normalized_target.is_empty() and shape_name.contains(normalized_target):
						mesh_instance.set_blend_shape_value(index, intensity)
						found_any[0] = true
						break
	for child in node.get_children():
		_apply_expression_recursive(child, targets, intensity, found_any)

## Affiche/masque les vêtements modélisés en objets séparés.
## category accepte "all", "top", "bottom", "outerwear" ou "accessory".
## Les meshes fusionnés au corps ne peuvent pas être retirés par cette méthode.
func set_clothing_visible(actor: Node3D, visible: bool, category: String = "all") -> int:
	if not is_instance_valid(actor):
		return 0
	var changed := [0]
	_set_clothing_recursive(actor, visible, category.to_lower(), changed)
	return int(changed[0])

func _set_clothing_recursive(node: Node, visible: bool, category: String, changed: Array) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		var searchable := mesh_instance.name.to_lower()
		if mesh_instance.mesh != null:
			searchable += " " + mesh_instance.mesh.resource_name.to_lower()
		for surface_index in range(mesh_instance.mesh.get_surface_count()):
			var material := mesh_instance.get_active_material(surface_index)
			if material != null:
				searchable += " " + material.resource_name.to_lower()
		var clothing_type := _classify_clothing(searchable)
		if clothing_type != "" and (category == "all" or category == clothing_type):
			mesh_instance.visible = visible
			changed[0] += 1
	for child in node.get_children():
		_set_clothing_recursive(child, visible, category, changed)

func _classify_clothing(value: String) -> String:
	var name := value.to_lower()
	if _contains_any(name, ["shirt", "top", "blouse", "dress", "robe", "chemise", "tee", "tshirt", "polo"]):
		return "top"
	if _contains_any(name, ["pants", "trouser", "jeans", "skirt", "short", "jupe", "pantalon"]):
		return "bottom"
	if _contains_any(name, ["jacket", "coat", "vest", "hoodie", "cardigan", "veste", "manteau", "gilet"]):
		return "outerwear"
	if _contains_any(name, ["shoe", "boot", "hat", "cap", "bag", "glasses", "accessory", "chaussure", "chapeau", "lunette"]):
		return "accessory"
	return ""

func _contains_any(value: String, words: Array) -> bool:
	for word in words:
		if value.contains(str(word)):
			return true
	return false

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
	var is_elderly_model := str(actor.get_meta("npc_model_path", "")).to_lower().contains("/elderly/")
	var animation_name := _resolve_motion(animation_player, state, is_elderly_model)
	if animation_name.is_empty():
		return
	actor.set_meta("npc_current_motion", state)
	animation_player.playback_default_blend_time = 0.22
	animation_player.play(animation_name, 0.20)

func _resolve_motion(player: AnimationPlayer, state: String, prefer_elderly_shuffle: bool = false) -> StringName:
	var keywords: Array[String] = []
	if state == "walk":
		# Shuffle est réservé aux modèles seniors : les adultes gardent leur marche normale.
		if prefer_elderly_shuffle:
			keywords = ["shuffle", "shuffling", "walk_loop", "walk_fwd_loop", "walking", "walk", "walk_forward"]
		else:
			keywords = ["walk_loop", "walk_fwd_loop", "walking", "walk", "walk_forward"]
	elif state == "run":
		keywords = ["run_loop", "run_fwd_loop", "running", "run", "sprint", "jog"]
	else:
		# La pose de repos d'Ernest est livrée sous le nom "Rest Pose".
		keywords = ["rest pose", "rest_pose", "restpose", "rest", "idle_loop", "idle", "breathing", "stand"]
	var names := player.get_animation_list()
	for keyword in keywords:
		for animation_name in names:
			if String(animation_name).to_lower() == keyword:
				return animation_name
	for keyword in keywords:
		for animation_name in names:
			if String(animation_name).to_lower().contains(keyword):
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
	var has_skeleton := _find_skeleton(instance) != null
	var animation_player := _find_animation_player(instance)
	var has_animations := animation_player != null and not animation_player.get_animation_list().is_empty()
	instance.free()
	if not has_visual:
		_rejected_paths.append(model_path)
		push_warning("NPC MODEL LIBRARY | Modèle sans mesh visible ignoré : " + model_path)
		return null
	if model_path.to_lower().replace("\\", "/").contains("/elderly/") and not has_skeleton:
		_rejected_paths.append(model_path)
		push_warning("NPC MODEL LIBRARY | Modèle senior sans Skeleton3D ignoré : " + model_path)
		return null
	_scene_cache[model_path] = packed
	print(
		"NPC MODEL LIBRARY | Modèle accepté : %s | squelette=%s | animations=%s"
		% [model_path, "oui" if has_skeleton else "non", "oui" if has_animations else "non"]
	)
	if _model_gender_from_path(model_path) == "female" and not has_animations:
		push_warning("NPC MODEL LIBRARY | La base féminine n'a pas de clips intégrés. Extraire puis retargeter les mouvements de l'archive avant de considérer la marche comme terminée.")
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
