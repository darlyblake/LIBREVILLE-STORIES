extends SceneTree
## Vérifie le GLB féminin et la configuration du protagoniste sans importer le projet complet.
## Le test lit directement le chunk JSON du GLB : aucune ressource .godot/imported n'est requise.

const FEMALE_MODEL := "res://assets/models/characters/female/woman-base-character-rigged.glb"

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var file := FileAccess.open(FEMALE_MODEL, FileAccess.READ)
	if file == null:
		push_error("PLAYER FEMALE TEST | GLB féminin absent : " + FEMALE_MODEL)
		quit(1)
		return

	var bytes := file.get_buffer(file.get_length())
	file.close()
	if bytes.size() < 20 or bytes.slice(0, 4).get_string_from_ascii() != "glTF":
		push_error("PLAYER FEMALE TEST | En-tête GLB invalide.")
		quit(1)
		return

	var declared_length := bytes.decode_u32(8)
	var json_length := bytes.decode_u32(12)
	if declared_length != bytes.size() or json_length <= 0 or 20 + json_length > bytes.size():
		push_error("PLAYER FEMALE TEST | Taille GLB ou chunk JSON invalide.")
		quit(1)
		return

	var gltf := JSON.parse_string(bytes.slice(20, 20 + json_length).get_string_from_utf8()) as Dictionary
	if gltf.is_empty():
		push_error("PLAYER FEMALE TEST | JSON glTF illisible.")
		quit(1)
		return

	var animations: Array = gltf.get("animations", [])
	var animation_names: Array[String] = []
	for animation in animations:
		animation_names.append(str(animation.get("name", "")).to_lower())
	if not animation_names.has("walk") or not animation_names.has("run"):
		push_error("PLAYER FEMALE TEST | Clips walk/run absents : %s" % [animation_names])
		quit(1)
		return

	var skins: Array = gltf.get("skins", [])
	if skins.is_empty() or (skins[0].get("joints", []) as Array).size() < 20:
		push_error("PLAYER FEMALE TEST | Squelette humanoïde absent ou incomplet.")
		quit(1)
		return

	var node_names: Array[String] = []
	for node in gltf.get("nodes", []):
		node_names.append(str(node.get("name", "")).to_lower())
	if not node_names.has("righthand"):
		push_error("PLAYER FEMALE TEST | Os RightHand absent.")
		quit(1)
		return

	var visual_script := FileAccess.get_file_as_string("res://game/scripts/player_visual.gd")
	var player_script := FileAccess.get_file_as_string("res://game/scripts/player.gd")
	if not visual_script.contains(FEMALE_MODEL):
		push_error("PLAYER FEMALE TEST | player_visual.gd ne référence pas la base féminine.")
		quit(1)
		return
	if not player_script.contains('var character_gender: String = "femme"'):
		push_error("PLAYER FEMALE TEST | Le genre par défaut du joueur n'est pas féminin.")
		quit(1)
		return

	print("PLAYER FEMALE TEST | OK — GLB féminin valide, %d os, clips walk/run, protagoniste réglé sur femme." % (skins[0].get("joints", []) as Array).size())
	quit(0)
