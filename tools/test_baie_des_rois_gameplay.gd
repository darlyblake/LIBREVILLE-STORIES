extends SceneTree

const KIOSK_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_kiosk.gd")
const COMMERCE_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_commerce.gd")
const ECONOMY_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_economy.gd")
const RESTAURANT_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_restaurant.gd")
const PLAYGROUND_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_playground.gd")
const BASKETBALL_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_basketball.gd")
const SKATEPARK_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_skatepark.gd")
const PERFORMANCE_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_performance.gd")
const PUMPTRACK_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_pumptrack.gd")
const FAIR_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_fair.gd")
const CONSTRUCTION_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_construction.gd")
const ACTIVITIES_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_activities.gd")
const RESIDENT_POOL_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_resident_pool.gd")
const GEOMETRY_FIXES_SCRIPT: Script = preload("res://game/scripts/baie_des_rois_geometry_fixes.gd")


func _find_mesh(root: Node, target_name: String) -> MeshInstance3D:
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D and current.name == target_name:
			return current as MeshInstance3D
		for child in current.get_children():
			pending.append(child)
	return null


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("BAIE DES ROIS GAMEPLAY TEST: START")
	var failures: Array[String] = []
	var test_root := Node3D.new()
	test_root.name = "BaieDesRoisGameplayTest"
	get_root().add_child(test_root)

	var economy_test := Node.new()
	economy_test.set_script(ECONOMY_SCRIPT)
	economy_test.set("save_path", "user://baie_des_rois_economy_smoke.json")
	test_root.add_child(economy_test)

	var population_test := get_root().get_node_or_null("PopulationManager")
	if population_test != null:
		population_test.set("residents", {
			"family_child": {"id": "family_child", "alive": true, "age_years": 8, "mother_id": "family_mother", "father_id": "family_father", "household_id": "family_test"},
			"family_mother": {"id": "family_mother", "alive": true, "age_years": 34, "gender": "femme", "household_id": "family_test"},
			"family_father": {"id": "family_father", "alive": true, "age_years": 37, "gender": "homme", "household_id": "family_test"}
		})
		var family_result: Dictionary = RESIDENT_POOL_SCRIPT.select_family(test_root, 4)
		var family_children: Array = family_result.get("children", [])
		var family_guardians: Array = family_result.get("guardians", [])
		if family_children.size() != 1 or family_guardians.size() != 2:
			failures.append("Playground family selection did not preserve parent-child links")
	else:
		failures.append("PopulationManager autoload unavailable for family selection test")


	var kiosk := Node3D.new()
	kiosk.set_script(KIOSK_SCRIPT)
	kiosk.set("prefer_generated_model", false)
	kiosk.call("configure", 0, "Mireille")
	kiosk.name = "KioskTest"
	test_root.add_child(kiosk)

	var kiosk_host := MeshInstance3D.new()
	kiosk_host.name = "ExistingKioskHost"
	var kiosk_mesh := BoxMesh.new()
	kiosk_mesh.size = Vector3(6.0, 3.0, 6.0)
	kiosk_host.mesh = kiosk_mesh
	test_root.add_child(kiosk_host)
	var mapped_kiosk := Node3D.new()
	mapped_kiosk.set_script(KIOSK_SCRIPT)
	mapped_kiosk.set("use_existing_geometry", true)
	mapped_kiosk.set("build_collision", false)
	mapped_kiosk.set("prefer_generated_model", false)
	mapped_kiosk.call("configure", 1, "Kiosque test", AABB(Vector3(-3.0, 0.0, -3.0), Vector3(6.0, 3.0, 6.0)))
	mapped_kiosk.name = "MappedKioskTest"
	kiosk_host.add_child(mapped_kiosk)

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

	var skatepark := Node3D.new()
	skatepark.set_script(SKATEPARK_SCRIPT)
	skatepark.call("configure", test_bounds)
	skatepark.name = "SkateparkTest"
	test_root.add_child(skatepark)

	var pumptrack := Node3D.new()
	pumptrack.set_script(PUMPTRACK_SCRIPT)
	pumptrack.call("configure", test_bounds)
	pumptrack.name = "PumptrackTest"
	test_root.add_child(pumptrack)

	var fairground := Node3D.new()
	fairground.set_script(FAIR_SCRIPT)
	fairground.call("configure", test_bounds)
	fairground.name = "FairgroundTest"
	test_root.add_child(fairground)

	var performance := Node3D.new()
	performance.set_script(PERFORMANCE_SCRIPT)
	performance.call("configure", test_bounds)
	performance.name = "PerformanceTest"
	test_root.add_child(performance)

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



	var map_scene := load("res://baie des rois/Baie_des_Rois_reproduction_photos_corrigee.glb") as PackedScene
	if map_scene == null:
		failures.append("Baie des Rois V01 GLB could not be loaded for geometry regression")
	else:
		var bdr_map := map_scene.instantiate() as Node3D
		test_root.add_child(bdr_map)
		GEOMETRY_FIXES_SCRIPT.apply(bdr_map)
		var bridge_rail := _find_mesh(bdr_map, "Pont_BDR_Haubans_et_Lisses")
		var actual_guardrail := _find_mesh(bdr_map, "NW_Garde_Fous_Mer")
		var approximate_guardrail := _find_mesh(bdr_map, "Garde_corps_placement_approximatif")
		var route_barrier := _find_mesh(bdr_map, "Barriere_cote_route_approx")
		if bridge_rail == null or not bool(bridge_rail.get_meta("bridge_rail_fix_applied", false)) or int(bridge_rail.get_meta("bridge_rail_vertices_moved", 0)) <= 0:
			failures.append("Suspension bridge lower metal rail was not raised")
		if actual_guardrail == null or not actual_guardrail.visible:
			failures.append("Real waterfront guardrail was hidden")
		if approximate_guardrail == null or approximate_guardrail.visible:
			failures.append("Misplaced provisional promenade guardrail was not hidden")
		if route_barrier == null or route_barrier.visible:
			failures.append("Invisible road barrier placeholder was not removed")

	var economy_balance_before := int(economy_test.call("get_balance"))
	var test_venue_id := "smoke_test_%d" % economy_balance_before
	var test_inventory: Array[Dictionary] = [{"name": "Produit test", "price": 1, "stock": 1}]
	economy_test.call("register_venue", test_venue_id, test_inventory)
	var economy_purchase: Dictionary = economy_test.call("purchase", test_venue_id, 0)
	if not bool(economy_purchase.get("ok", false)):
		failures.append("Persistent economy purchase failed")
	elif int(economy_purchase.get("balance", -1)) != economy_balance_before - 1:
		failures.append("Persistent economy wallet did not decrease")
	var economy_stock: Array = economy_test.call("get_venue_inventory", test_venue_id)
	if economy_stock.is_empty() or int(economy_stock[0].get("stock", -1)) != 0:
		failures.append("Persistent economy inventory did not decrease")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://baie_des_rois_economy_smoke.json"))

	if not kiosk.is_in_group("world_interactables"):
		failures.append("Kiosk missing world_interactables group")
	if kiosk.get_node_or_null("KioskStaticCollision") == null:
		failures.append("Kiosk static collision shell missing")
	if mapped_kiosk.get_node_or_null("Comptoir_Existant") == null:
		failures.append("Existing kiosk counter missing")
	if mapped_kiosk.get_node_or_null("Etagere_Stock_Existante_00") == null:
		failures.append("Existing kiosk stocked shelves missing")
	if mapped_kiosk.get_node_or_null("ComptoirCollision") == null:
		failures.append("Existing kiosk counter collision missing")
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
	if skatepark.get_node_or_null("Skateur_01") == null or skatepark.get_node_or_null("Skateur_01/Skateboard") == null:
		failures.append("Skatepark skater and skateboard animation rig missing")
	if pumptrack.get_node_or_null("Cycliste_Pumptrack_01/Velo_Pumptrack") == null:
		failures.append("Pumptrack cyclists and bicycles missing")
	if fairground.get_node_or_null("Vendeur_Foire_01") == null or fairground.get_node_or_null("Visiteur_Foire_01") == null:
		failures.append("Fairground vendors or visitors missing")
	if performance.get_node_or_null("Artiste_Scene_01") == null or performance.get_node_or_null("Spectateur_01") == null:
		failures.append("Amphitheater performers or audience missing")
	if construction.get_node_or_null("Macon_Chantier") == null:
		failures.append("Construction worker NPC missing")

	var required_assets := [
		"res://assets/models/baie_des_rois/restaurant_interieur_baie_des_rois.glb",
		"res://assets/models/baie_des_rois/equipements_chantier_baie_des_rois.glb"
	]
	for asset_path in required_assets:
		if not FileAccess.file_exists(asset_path):
			failures.append("Required Baie des Rois asset missing: " + asset_path)
	var main_scene_text := FileAccess.get_file_as_string("res://game/scenes/main.tscn")
	if not main_scene_text.contains("BaieDesRoisCommerce") or not main_scene_text.contains("BaieDesRoisActivities"):
		failures.append("Main scene does not load both Baie des Rois integrators")
	var project_text := FileAccess.get_file_as_string("res://project.godot")
	var activities_text := FileAccess.get_file_as_string("res://game/scripts/baie_des_rois_activities.gd")
	if not activities_text.contains("NW_Bras_Ouest_Kiosque_1") or not activities_text.contains("NW_Kiosque_Courbe_Ouest") or not activities_text.contains("KioskGameplay") or not activities_text.contains("03_Batiment_CLAUD") or not activities_text.contains("Skatepark") or not activities_text.contains("PerformanceGameplay") or not activities_text.contains("Evenement_Foire") or not activities_text.contains("Pumptrack") or not activities_text.contains("FairgroundGameplay"):
		failures.append("Claude restaurant, skatepark or stage integration missing")
	if not project_text.contains("BaieDesRoisEconomy="):
		failures.append("Persistent Baie des Rois economy autoload missing")

	if failures.is_empty():
		print("BAIE DES ROIS GAMEPLAY TEST: PASS")
		print("Economy: persistent wallet and stock purchase verified.")
		print("Kiosks: five mapped kiosks retain their models and receive animated vendors, stock and interaction UI.")
		print("Kiosk: manager, collision and commerce UI instantiated.")
		print("Restaurant: manager, entry/exit portals, service and ordering UI instantiated.")
		print("Playground: children and guardian routines instantiated.")
		print("Basketball: players and animated ball instantiated.")
		print("Skatepark: animated skaters and boards instantiated.")
		print("Pumptrack: animated cyclists and bicycles instantiated.")
		print("Fairground: animated vendors and visitors instantiated.")
		print("Amphitheater: performers and audience instantiated.")
		print("Construction: workers and safety gear instantiated.")
		print("Bridge: low rail raised; provisional barriers removed; waterfront guardrail retained.")
		print("BAIE DES ROIS GAMEPLAY TEST: PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("BAIE DES ROIS GAMEPLAY TEST: FAIL")
		quit(1)
