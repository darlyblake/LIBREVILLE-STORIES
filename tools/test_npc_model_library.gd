extends SceneTree
## Vérifie que la bibliothèque réelle réserve le modèle féminin aux résidentes.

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

	if not female_path.contains("/female/"):
		push_error("NPC MODEL LIBRARY TEST | Une résidente n'a pas reçu la base féminine : " + female_path)
		quit(1)
		return
	if male_path.contains("/female/") or male_path.is_empty():
		push_error("NPC MODEL LIBRARY TEST | Modèle masculin/neutre absent ou base féminine attribuée à un homme : " + male_path)
		quit(1)
		return
	if female_path != female_repeat:
		push_error("NPC MODEL LIBRARY TEST | Attribution non déterministe.")
		quit(1)
		return

	if not girl_path.contains("/children/") or not girl_path.to_lower().contains("female_child"):
		push_error("NPC MODEL LIBRARY TEST | La fillette ne reçoit pas le modèle enfant féminin : " + girl_path)
		quit(1)
		return
	if not boy_path.contains("/children/") or not boy_path.to_lower().contains("male_child"):
		push_error("NPC MODEL LIBRARY TEST | Le garçon ne reçoit pas un modèle enfant masculin : " + boy_path)
		quit(1)
		return
	if not toddler_path.is_empty():
		push_error("NPC MODEL LIBRARY TEST | Un enfant de moins de 5 ans ne doit pas recevoir un rig enfant générique : " + toddler_path)
		quit(1)
		return

	# Vérifie aussi le chargement réel des deux GLB, pas seulement leur chemin.
	var girl_instance := library.call("instantiate_for_resident", child_girl) as Node3D
	if girl_instance == null:
		push_error("NPC MODEL LIBRARY TEST | Le GLB de la fillette ne peut pas être instancié : " + girl_path)
		quit(1)
		return
	if str(girl_instance.get_meta("npc_model_path", "")) != girl_path:
		girl_instance.free()
		push_error("NPC MODEL LIBRARY TEST | Le modèle instancié ne correspond pas au chemin de la fillette.")
		quit(1)
		return
	girl_instance.free()

	var boy_instance := library.call("instantiate_for_resident", child_boy) as Node3D
	if boy_instance == null:
		push_error("NPC MODEL LIBRARY TEST | Le GLB du garçon ne peut pas être instancié : " + boy_path)
		quit(1)
		return
	if str(boy_instance.get_meta("npc_model_path", "")) != boy_path:
		boy_instance.free()
		push_error("NPC MODEL LIBRARY TEST | Le modèle instancié ne correspond pas au chemin du garçon.")
		quit(1)
		return
	boy_instance.free()

	print("NPC MODEL LIBRARY TEST | OK — sélection et instanciation des GLB adultes/enfants, genre et âge vérifiés.")
	quit(0)
