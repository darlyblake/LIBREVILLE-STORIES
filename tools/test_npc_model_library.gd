extends SceneTree
## Vérifie la sélection des modèles par âge/genre et inspecte le GLB senior
## directement, sans exiger un cache d'import .godot dans le runner CI.

const ERNEST_GLB := "res://assets/models/characters/elderly/oldman_ernest.glb"

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var library := root.get_node_or_null("NPCModelLibrary")
	if library == null:
		push_error("NPC MODEL LIBRARY TEST | Autoload NPCModelLibrary absent.")
		quit(1)
		return

	library.call("reload_library")
	var female_resident := {"id": "test-female-001", "gender": "femme"}
	var male_resident := {"id": "test-male-001", "gender": "homme"}
	var female_path := str(library.call("get_model_path_for_resident", female_resident))
	var male_path := str(library.call("get_model_path_for_resident", male_resident))
	var female_repeat := str(library.call("get_model_path_for_resident", female_resident))
	var child_girl := {"id": "test-child-girl-001", "gender": "femme", "age_years": 8}
	var child_boy := {"id": "test-child-boy-001", "gender": "homme", "age_years": 9}
	var child_too_young := {"id": "test-toddler-001", "gender": "homme", "age_years": 2}
	var girl_path := str(library.call("get_model_path_for_resident", child_girl))
	var boy_path := str(library.call("get_model_path_for_resident", child_boy))
	var toddler_path := str(library.call("get_model_path_for_resident", child_too_young))
	var senior_man := {"id": "test-senior-man-001", "gender": "homme", "age_years": 72}
	var senior_woman := {"id": "test-senior-woman-001", "gender": "femme", "age_years": 72}
	var senior_man_path := str(library.call("get_model_path_for_resident", senior_man))
	var senior_woman_path := str(library.call("get_model_path_for_resident", senior_woman))

	if not female_path.contains("/female/"):
		_fail("Une résidente n'a pas reçu la base féminine : " + female_path)
		return
	if male_path.contains("/female/") or male_path.is_empty():
		_fail("Modèle masculin/neutre absent ou base féminine attribuée à un homme : " + male_path)
		return
	if female_path != female_repeat:
		_fail("Attribution non déterministe.")
		return
	if not girl_path.contains("/children/") or not girl_path.to_lower().contains("female_child"):
		_fail("La fillette ne reçoit pas le modèle enfant féminin : " + girl_path)
		return
	if not boy_path.contains("/children/") or not boy_path.to_lower().contains("male_child"):
		_fail("Le garçon ne reçoit pas le modèle enfant masculin : " + boy_path)
		return
	if not toddler_path.is_empty():
		_fail("Un enfant de moins de 5 ans ne doit pas recevoir un rig enfant générique : " + toddler_path)
		return
	if not senior_man_path.contains("/elderly/") or not senior_man_path.to_lower().contains("oldman_ernest"):
		_fail("Un homme de 65 ans et plus doit recevoir OldMan Ernest : " + senior_man_path)
		return
	if senior_woman_path.contains("/elderly/"):
		_fail("OldMan Ernest ne doit jamais être attribué à une femme : " + senior_woman_path)
		return

	var gltf := _read_glb_json(ERNEST_GLB)
	if gltf.is_empty():
		_fail("Le fichier GLB d'Ernest est absent ou son chunk JSON est invalide.")
		return
	var skins: Array = gltf.get("skins", [])
	if skins.is_empty():
		_fail("OldMan Ernest ne contient aucun skin/squelette glTF.")
		return
	var joints: Array = skins[0].get("joints", [])
	if joints.size() < 15:
		_fail("Le squelette d'Ernest semble incomplet (%d os)." % joints.size())
		return

	var animations: Array = gltf.get("animations", [])
	var animation_names: Array[String] = []
	var has_rest_pose := false
	var has_shuffle := false
	for animation in animations:
		var animation_name := str(animation.get("name", ""))
		animation_names.append(animation_name)
		var normalized_name := animation_name.to_lower().replace("_", " ")
		if normalized_name.contains("rest pose"):
			has_rest_pose = true
		if normalized_name.contains("shuffle"):
			has_shuffle = true
	if not has_rest_pose or not has_shuffle:
		_fail("OldMan Ernest doit conserver ses clips Rest Pose et Shuffle : %s" % [animation_names])
		return
	print("NPC MODEL LIBRARY TEST | OK — sélection senior, squelette Ernest (%d os) et clips Rest Pose/Shuffle vérifiés." % joints.size())
	if animations.is_empty():
		print("NPC MODEL LIBRARY TEST | INFO — aucun clip GLB intégré ; retargeter les animations UAL sur ce squelette.")
	else:
		print("NPC MODEL LIBRARY TEST | Clips GLB Ernest : %s" % [animation_names])
	quit(0)

func _read_glb_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var bytes := file.get_buffer(file.get_length())
	file.close()
	if bytes.size() < 20 or bytes.slice(0, 4).get_string_from_ascii() != "glTF":
		return {}
	var declared_length := bytes.decode_u32(8)
	var json_length := bytes.decode_u32(12)
	if declared_length != bytes.size() or json_length <= 0 or 20 + json_length > bytes.size():
		return {}
	var parsed: Variant = JSON.parse_string(bytes.slice(20, 20 + json_length).get_string_from_utf8())
	return parsed as Dictionary if parsed is Dictionary else {}

func _fail(message: String) -> void:
	push_error("NPC MODEL LIBRARY TEST | " + message)
	quit(1)
