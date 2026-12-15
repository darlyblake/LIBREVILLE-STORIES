extends SceneTree
## Smoke test headless du modèle féminin utilisé par le personnage principal.

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var visual_script := load("res://game/scripts/player_visual.gd") as Script
	if visual_script == null:
		push_error("PLAYER FEMALE TEST | player_visual.gd impossible à charger.")
		quit(1)
		return

	var visual := Node3D.new()
	visual.set_script(visual_script)
	root.add_child(visual)
	await process_frame

	var model := visual.get_node_or_null("FemaleProtagonist") as Node3D
	var animation_player := visual.get("animation_player") as AnimationPlayer
	if model == null or animation_player == null:
		push_error("PLAYER FEMALE TEST | Modèle féminin ou AnimationPlayer absent.")
		visual.queue_free()
		quit(1)
		return

	var clips := animation_player.get_animation_list()
	if not clips.has(&"walk") or not clips.has(&"run"):
		push_error("PLAYER FEMALE TEST | Clips walk/run absents : %s" % [clips])
		visual.queue_free()
		quit(1)
		return

	var skeleton := _find_skeleton(model)
	if skeleton == null:
		push_error("PLAYER FEMALE TEST | Skeleton3D absent.")
		visual.queue_free()
		quit(1)
		return

	var has_right_hand := false
	for bone_index in range(skeleton.get_bone_count()):
		var bone_name := String(skeleton.get_bone_name(bone_index)).to_lower()
		if bone_name == "righthand" or (bone_name.contains("right") and bone_name.contains("hand")):
			has_right_hand = true
			break
	if not has_right_hand:
		push_error("PLAYER FEMALE TEST | Os de main droite absent.")
		visual.queue_free()
		quit(1)
		return

	var player_script := FileAccess.get_file_as_string("res://game/scripts/player.gd")
	if not player_script.contains('var character_gender: String = "femme"'):
		push_error("PLAYER FEMALE TEST | Le genre par défaut du joueur n'est pas féminin.")
		visual.queue_free()
		quit(1)
		return

	print("PLAYER FEMALE TEST | OK — modèle féminin chargé, squelette %d os, clips walk/run, main droite." % skeleton.get_bone_count())
	visual.queue_free()
	quit(0)

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null
