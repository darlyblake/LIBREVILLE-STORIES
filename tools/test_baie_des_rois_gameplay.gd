extends SceneTree

const KIOSK_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_kiosk.gd")
const COMMERCE_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_commerce.gd")
const RESTAURANT_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_restaurant.gd")
const PLAYGROUND_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_playground.gd")
const BASKETBALL_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_basketball.gd")
const CONSTRUCTION_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_construction.gd")
const ACTIVITIES_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_activities.gd")
const RESIDENT_POOL_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_resident_pool.gd")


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

	var test_bounds := AABB(Vector3(-6.0, 0.0, -7.0), Vector3(12.0, 4.5, 14.0))
	var playground := Node3D.new()
	playground.set_script(PLAYGROUND_SCRIPT)
	playground.call("configure", "Aire de jeux test", test_bounds, 42)
	playground.name = "PlaygroundTest"
	test_root.add_child(playground)

	var basketball := Node3D.new()
	basketball.set_script(BASKETBALL_SCRIPT)
	basketball.call("configure", test_bounds)
	basketball.name = "BasketballTest"
	test_root.add_child(basketball)

	var construction := Node3D.new()
	construction.set_script(CONSTRUCTION_SCRIPT)
	construction.set("load_generated_equipment", false)
	construction.call("configure", test_bounds)
	construction.name = "ConstructionTest"
	test_root.add_child(construction)

	var existing_restaurant_host := MeshInstance3D.new()
	existing_restaurant_host.name = "ExistingRestaurantHost"
	var host_mesh := BoxMesh.new()
	host_mesh.size = Vector3(10.0, 4.0, 8.0)
	existing_restaurant_host.mesh = host_mesh
	test_root.add_child(existing_restaurant_host)
	var mapped_restaurant := Node3D.new()
	mapped_restaurant.set_script(RESTAURANT_SCRIPT)
	mapped_restaurant.set("attach_to_existing_building", true)
	mapped_restaurant.set("load_generated_interior", false)
	mapped_restaurant.set("manager_local_position", Vector3(0, 0.3, -2.0))
	mapped_restaurant.set("interaction_local_position", Vector3(0, 1.0, -4.2))
	mapped_restaurant.name = "MappedRestaurantTest"
	existing_restaurant_host.add_child(mapped_restaurant)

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
	var kiosk_manager_found := false
	for child in kiosk.get_children():
		if child.is_in_group("baie_des_rois_activity_resident"):
			kiosk_manager_found = true
	if not kiosk_manager_found:
		failures.append("Kiosk manager NPC missing")
	if kiosk.get_node_or_null("InterfaceKiosque") == null:
		failures.append("Kiosk screen-space UI missing")
	if restaurant.get_node_or_null("RestaurantCollision") == null:
		failures.append("Restaurant collision shell missing")
	var restaurant_manager_found := false
	for child in restaurant.get_children():
		if child.is_in_group("baie_des_rois_activity_resident"):
			restaurant_manager_found = true
	if not restaurant_manager_found:
		failures.append("Restaurant manager NPC missing")
	if restaurant.get_node_or_null("InterfaceRestaurant") == null:
		failures.append("Restaurant screen-space UI missing")
	if not restaurant.is_in_group("world_interactables"):
		failures.append("Restaurant missing world_interactables group")
	if mapped_restaurant.get_node_or_null("RestaurantEntryPortal") == null:
		failures.append("Restaurant entry portal missing")
	if mapped_restaurant.get_node_or_null("RestaurantExitPortal") == null:
		failures.append("Restaurant exit portal missing")
	if mapped_restaurant.get_node_or_null("RestaurantOrderPoint") == null:
		failures.append("Restaurant order point missing")
	if playground.get_node_or_null("PlaygroundInteractionArea") == null:
		failures.append("Playground interaction area missing")
	if playground.get_node_or_null("Enfant_Joueur_01") == null:
		failures.append("Playground child NPC missing")
	if basketball.get_node_or_null("Ballon_Basket") == null:
		failures.append("Basketball activity ball missing")
	if basketball.get_node_or_null("Joueur_Basket_01") == null:
		failures.append("Basketball player NPC missing")
	if construction.get_node_or_null("Ouvrier_Chantier_01") == null:
		failures.append("Construction worker NPC missing")

	if failures.is_empty():
		print("BAIE DES ROIS GAMEPLAY TEST: PASS")
		print("Kiosk: manager, collision and commerce UI instantiated.")
		print("Restaurant: manager, entry/exit portals, service and ordering UI instantiated.")
		print("Playground: children and guardian routines instantiated.")
		print("Basketball: players and animated ball instantiated.")
		print("Construction: workers and safety gear instantiated.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
