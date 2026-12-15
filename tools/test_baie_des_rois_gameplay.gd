extends SceneTree

const KIOSK_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_kiosk.gd")
const RESTAURANT_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_restaurant.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var failures: Array[String] = []
	var test_root := Node3D.new()
	test_root.name = "BaieDesRoisGameplayTest"
	get_root().add_child(test_root)

	var kiosk := Node3D.new()
	kiosk.set_script(KIOSK_SCRIPT)
	kiosk.set("prefer_generated_model", false)
	kiosk.call("configure", 0, "Mireille")
	kiosk.name = "KioskTest"
	test_root.add_child(kiosk)

	var restaurant := Node3D.new()
	restaurant.set_script(RESTAURANT_SCRIPT)
	restaurant.name = "RestaurantTest"
	test_root.add_child(restaurant)

	await process_frame
	await process_frame

	if not kiosk.is_in_group("world_interactables"):
		failures.append("Kiosk missing world_interactables group")
	if kiosk.get_node_or_null("KioskStaticCollision") == null:
		failures.append("Kiosk static collision shell missing")
	if kiosk.get_node_or_null("Gerant_01_Mireille") == null:
		failures.append("Kiosk manager NPC missing")
	if kiosk.get_node_or_null("InterfaceKiosque") == null:
		failures.append("Kiosk screen-space UI missing")
	if restaurant.get_node_or_null("RestaurantCollision") == null:
		failures.append("Restaurant collision shell missing")
	if restaurant.get_node_or_null("Gerant_clarisse") == null:
		failures.append("Restaurant manager NPC missing")
	if restaurant.get_node_or_null("InterfaceRestaurant") == null:
		failures.append("Restaurant screen-space UI missing")
	if not restaurant.is_in_group("world_interactables"):
		failures.append("Restaurant missing world_interactables group")

	if failures.is_empty():
		print("BAIE DES ROIS GAMEPLAY TEST: PASS")
		print("Kiosk: manager, collision and commerce UI instantiated.")
		print("Restaurant: manager, collision and ordering UI instantiated.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
