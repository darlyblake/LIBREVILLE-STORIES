extends SceneTree
## Diagnostic CI : inspecte les clips et les os des modèles humanoïdes du projet.

const CHARACTER_PATHS := [
	"res://assets/models/characters/UAL1_Standard.glb",
	"res://assets/models/characters/UAL2_Standard.glb",
	"res://assets/models/characters/female/woman-base-character-rigged.glb",
	"res://assets/models/characters/elderly/oldman_ernest.glb",
]

func _initialize() -> void:
	call_deferred("_inspect_libraries")

func _inspect_libraries() -> void:
	var skeleton_bones: Dictionary = {}
	var failed := false
	for path in CHARACTER_PATHS:
		print("\n=== LIBREVILLE STORIES | Personnage / animations : %s ===" % path)
		if not ResourceLoader.exists(path):
			push_error("Fichier GLB absent : %s" % path)
			failed = true
			continue
		var packed := load(path) as PackedScene
		if packed == null:
			push_error("Impossible de charger le GLB : %s" % path)
			failed = true
			continue
		var instance := packed.instantiate()
		var animation_player := _find_first_of_type(instance, "AnimationPlayer") as AnimationPlayer
		var skeleton := _find_first_of_type(instance, "Skeleton3D") as Skeleton3D
		if animation_player == null:
			if path.contains("/female/"):
				push_warning("AnimationPlayer absent : les mouvements du ZIP ne sont pas encore retargetés dans le GLB féminin.")
			else:
				push_error("AnimationPlayer absent dans %s" % path)
				failed = true
		else:
			var clips := animation_player.get_animation_list()
			print("CLIPS (%d) : %s" % [clips.size(), ", ".join(PackedStringArray(clips))])
			if clips.is_empty() and not path.contains("/female/"):
				failed = true
		if skeleton == null:
			push_error("Skeleton3D absent dans %s" % path)
			failed = true
		else:
			var bones: Array[String] = []
			for bone_index in range(skeleton.get_bone_count()):
				bones.append(String(skeleton.get_bone_name(bone_index)))
			skeleton_bones[path] = bones
			print("SQUELETTE : %d os" % bones.size())
			print("OS : %s" % ", ".join(bones))
		instance.free()
	if skeleton_bones.has(CHARACTER_PATHS[0]) and skeleton_bones.has(CHARACTER_PATHS[1]):
		var base_bones: Array = skeleton_bones[CHARACTER_PATHS[0]]
		var extra_bones: Array = skeleton_bones[CHARACTER_PATHS[1]]
		print("\nCOMPARAISON UAL1 / UAL2 : %s" % ("IDENTIQUE" if base_bones == extra_bones else "DIFFÉRENTE"))
	if skeleton_bones.has(CHARACTER_PATHS[0]) and skeleton_bones.has(CHARACTER_PATHS[2]):
		var ual_bones: Array = skeleton_bones[CHARACTER_PATHS[0]]
		var female_bones: Array = skeleton_bones[CHARACTER_PATHS[2]]
		var common_count := 0
		var missing_from_female: Array[String] = []
		for bone in ual_bones:
			if female_bones.has(bone):
				common_count += 1
			else:
				missing_from_female.append(String(bone))
		print("COMPARAISON UAL1 / FEMME : %d os commun(s) sur %d ; absents du modèle féminin : %s" % [common_count, ual_bones.size(), ", ".join(missing_from_female)])
	if skeleton_bones.has(CHARACTER_PATHS[0]) and skeleton_bones.has(CHARACTER_PATHS[3]):
		var ual_bones: Array = skeleton_bones[CHARACTER_PATHS[0]]
		var ernest_bones: Array = skeleton_bones[CHARACTER_PATHS[3]]
		var common_count := 0
		var missing_from_ernest: Array[String] = []
		for bone in ual_bones:
			if ernest_bones.has(bone):
				common_count += 1
			else:
				missing_from_ernest.append(String(bone))
		print("COMPARAISON UAL1 / ERNEST : %d os commun(s) sur %d ; absents d'Ernest : %s" % [common_count, ual_bones.size(), ", ".join(missing_from_ernest)])
	if failed:
		quit(1)
	else:
		print("\nDiagnostic des bibliothèques terminé.")
		quit(0)

func _find_first_of_type(root: Node, type_name: String) -> Node:
	if root.is_class(type_name):
		return root
	for child in root.get_children():
		var found := _find_first_of_type(child, type_name)
		if found != null:
			return found
	return null
