extends SceneTree
## Test léger : vérifie le chargement du script et la séparation des modèles féminins.

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var library_script := load("res://game/scripts/npc_model_library.gd") as Script
	if library_script == null:
		push_error("NPC MODEL LIBRARY TEST | Script impossible à charger.")
		quit(1)
		return

	var library := Node.new()
	library.set_script(library_script)
	library.set("model_paths", [
		"res://assets/models/characters/UAL1_Standard.glb",
		"res://assets/models/characters/UAL2_Standard.glb",
		"res://assets/models/characters/female/woman-base-character-rigged.glb"
	])

	var female_resident := {"id": "test-female-001", "gender": "femme"}
	var male_resident := {"id": "test-male-001", "gender": "homme"}
	var female_path := str(library.call("get_model_path_for_resident", female_resident))
	var male_path := str(library.call("get_model_path_for_resident", male_resident))
	var female_repeat := str(library.call("get_model_path_for_resident", female_resident))

	if not female_path.contains("/female/"):
		push_error("NPC MODEL LIBRARY TEST | Une résidente n'a pas reçu la base féminine : " + female_path)
		library.free()
		quit(1)
		return
	if male_path.contains("/female/"):
		push_error("NPC MODEL LIBRARY TEST | Un résident masculin a reçu le modèle féminin : " + male_path)
		library.free()
		quit(1)
		return
	if female_path != female_repeat:
		push_error("NPC MODEL LIBRARY TEST | L'attribution n'est pas déterministe.")
		library.free()
		quit(1)
		return

	print("NPC MODEL LIBRARY TEST | OK — attribution féminine, exclusion masculine et stabilité confirmées.")
	print("NPC MODEL LIBRARY TEST | Femme : %s | Homme : %s" % [female_path, male_path])
	library.free()
	quit(0)
