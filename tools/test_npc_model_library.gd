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

	if not female_path.contains("/female/"):
		push_error("NPC MODEL LIBRARY TEST | Une résidente n'a pas reçu la base féminine : " + female_path)
		quit(1)
		return
	if male_path.contains("/female/") or male_path.is_empty():
		push_error("NPC MODEL LIBRARY TEST | Le modèle masculin/neutre attendu est absent ou le modèle féminin a été attribué à un homme : " + male_path)
		quit(1)
		return
	if female_path != female_repeat:
		push_error("NPC MODEL LIBRARY TEST | L'attribution n'est pas déterministe.")
		quit(1)
		return

	print("NPC MODEL LIBRARY TEST | OK — attribution féminine, exclusion masculine et stabilité confirmées.")
	print("NPC MODEL LIBRARY TEST | Femme : %s | Homme : %s" % [female_path, male_path])
	quit(0)
