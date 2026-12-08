extends SceneTree
## Test rapide du système de sable sans importer tous les modèles 3D du monde.

const SAND_SYSTEM_SCRIPT: Script = preload("res://game/scripts/sand_interaction_system.gd")


func _initialize() -> void:
	call_deferred("_run_test")


func _run_test() -> void:
	var system := SAND_SYSTEM_SCRIPT.new() as Node3D
	if system == null:
		push_error("SAND TEST: impossible d'instancier SandInteractionSystem.")
		quit(1)
		return

	root.add_child(system)
	await process_frame

	var footsteps := system.get_node_or_null("SandFootstepAudio") as AudioStreamPlayer3D
	var tires := system.get_node_or_null("SandTireAudio") as AudioStreamPlayer3D
	if footsteps == null or tires == null:
		push_error("SAND TEST: lecteurs audio de sable absents.")
		quit(1)
		return
	if not footsteps.stream is AudioStreamWAV or not tires.stream is AudioStreamWAV:
		push_error("SAND TEST: flux audio procéduraux invalides.")
		quit(1)
		return
	if (footsteps.stream as AudioStreamWAV).data.is_empty() or (tires.stream as AudioStreamWAV).data.is_empty():
		push_error("SAND TEST: flux audio vides.")
		quit(1)
		return

	system.call("set_rain_intensity", 0.75)
	if not is_equal_approx(float(system.get("_rain_intensity")), 0.75):
		push_error("SAND TEST: intensité de pluie non appliquée.")
		quit(1)
		return

	print("SAND TEST: initialisation, audio procédural et humidité OK.")
	system.queue_free()
	quit(0)
