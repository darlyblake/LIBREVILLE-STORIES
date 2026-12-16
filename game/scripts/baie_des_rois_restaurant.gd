extends Node3D
## Système d'exploitation d'un restaurant de la Baie des Rois.
## La géométrie est fournie par le GLB ; ce script gère le gérant, le menu,
## le stock, le paiement et l'effet de consommation sur le joueur.

const NPC_SCENE: PackedScene = preload("res://game/scenes/npc_character.tscn")
const RESIDENT_POOL = preload("res://game/scripts/baie_des_rois_resident_pool.gd")
const PORTAL_SCRIPT = preload("res://game/scripts/baie_des_rois_restaurant_portal.gd")
const SERVICE_SCRIPT = preload("res://game/scripts/baie_des_rois_restaurant_service.gd")
const MATERIAL_ENHANCER: Script = preload("res://game/scripts/baie_des_rois_material_enhancer.gd")

@export var active_distance := 95.0
@export var restaurant_name := "Le Comptoir de la Baie"
@export var manager_name := "Clarisse"
@export var manager_gender := "femme"
@export var attach_to_existing_building := false
@export var load_generated_interior := true
@export var build_existing_floor := true
@export var manager_local_position := Vector3(0, 0.20, -2.35)
@export var interaction_local_position := Vector3(0, 1.0, -3.6)

var _venue_id := ""
var _inventory: Array[Dictionary] = []
var _menu: PopupMenu
var _confirm: ConfirmationDialog
var _notice: AcceptDialog
var _pending_product := -1
var _active_player: Node
var _manager: Node3D
var _interior_instance: Node3D
var _manager_phase := 0.0
var _customer: Node3D
var _customer_phase := 0.0
var _customer_origin := Vector3.ZERO


func _ready() -> void:
	add_to_group("world_interactables")
	_venue_id = "baie_restaurant_" + restaurant_name.to_snake_case()
	_inventory = _build_inventory_for_restaurant()
	var economy := get_node_or_null("/root/BaieDesRoisEconomy")
	if economy != null:
		economy.call("register_venue", _venue_id, _inventory)
		_inventory = economy.call("get_venue_inventory", _venue_id)
	if attach_to_existing_building:
		if load_generated_interior:
			_spawn_interior_kit()
		_build_existing_building_interaction()
	else:
		_build_collision_and_service_point()
		var scene_interior := get_node_or_null("Interieur") as Node3D
		if scene_interior != null:
			_interior_instance = scene_interior
			_build_interior_collisions(scene_interior)
	_spawn_manager()
	_spawn_customer()
	_build_interface()



func _build_inventory_for_restaurant() -> Array[Dictionary]:
	var name := restaurant_name.to_lower()
	if name.contains("braise"):
		return [
			{"name": "Poulet braisé et plantain", "price": 4500, "stock": 12, "hunger": 34},
			{"name": "Poisson braisé", "price": 5500, "stock": 8, "hunger": 38},
			{"name": "Brochettes de bœuf", "price": 3000, "stock": 14, "hunger": 24},
			{"name": "Alloco et sauce piment", "price": 1800, "stock": 16, "hunger": 18},
			{"name": "Jus de bissap", "price": 1000, "stock": 16, "hunger": 8},
		]
	if name.contains("waze"):
		return [
			{"name": "Sandwich omelette", "price": 1800, "stock": 14, "hunger": 20},
			{"name": "Burger maison", "price": 3500, "stock": 10, "hunger": 32},
			{"name": "Poulet pané et frites", "price": 4000, "stock": 10, "hunger": 34},
			{"name": "Jus de gingembre", "price": 1000, "stock": 16, "hunger": 8},
			{"name": "Eau minérale", "price": 500, "stock": 20, "hunger": 3},
		]
	if name.contains("morelli"):
		return [
			{"name": "Poulet Nyembwe", "price": 5000, "stock": 10, "hunger": 38},
			{"name": "Saka-saka et manioc", "price": 3500, "stock": 12, "hunger": 30},
			{"name": "Poisson fumé", "price": 4200, "stock": 9, "hunger": 34},
			{"name": "Boule de manioc", "price": 1200, "stock": 18, "hunger": 15},
			{"name": "Jus de corossol", "price": 1200, "stock": 12, "hunger": 9},
		]
	if name.contains("pavillon"):
		return [
			{"name": "Capitaine grillé", "price": 6500, "stock": 8, "hunger": 40},
			{"name": "Crevettes sautées", "price": 6000, "stock": 8, "hunger": 30},
			{"name": "Riz parfumé", "price": 1500, "stock": 18, "hunger": 18},
			{"name": "Salade fraîche", "price": 2200, "stock": 12, "hunger": 14},
			{"name": "Eau minérale", "price": 500, "stock": 20, "hunger": 3},
		]
	return [
		{"name": "Poulet braisé", "price": 4500, "stock": 12, "hunger": 34},
		{"name": "Poisson sauce tomate", "price": 5000, "stock": 10, "hunger": 36},
		{"name": "Brochettes de capitaine", "price": 3500, "stock": 12, "hunger": 26},
		{"name": "Beignets maison", "price": 1200, "stock": 16, "hunger": 12},
		{"name": "Jus de fruit frais", "price": 1000, "stock": 16, "hunger": 8},
	]


func _process(delta: float) -> void:
	if not is_instance_valid(_manager):
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var nearby := player != null and player.global_position.distance_to(global_position) <= active_distance
	_manager.visible = nearby
	if is_instance_valid(_customer):
		_customer.visible = nearby
	if is_instance_valid(_interior_instance):
		_interior_instance.visible = nearby
	if not nearby:
		return
	_manager_phase += delta
	var head := _manager.get_node_or_null("Visage") as Node3D
	var right_arm := _manager.get_node_or_null("BrasD") as Node3D
	if head != null:
		head.rotation.y = sin(_manager_phase * 0.55) * 0.10
		head.rotation.x = sin(_manager_phase * 1.2) * 0.025
	if right_arm != null:
		right_arm.rotation.x = -0.12 + sin(_manager_phase * 1.8) * 0.09
	if is_instance_valid(_customer):
		_customer_phase += delta
		var customer_head := _customer.get_node_or_null("Visage") as Node3D
		var customer_arm := _customer.get_node_or_null("BrasD") as Node3D
		if customer_head != null:
			customer_head.rotation.y = sin(_customer_phase * 0.38) * 0.16
		if customer_arm != null:
			customer_arm.rotation.x = -0.18 + sin(_customer_phase * 1.35) * 0.11
		_customer.position.y = _customer_origin.y + sin(_customer_phase * 1.6) * 0.012



func _spawn_customer() -> void:
	var candidates: Array[Dictionary] = RESIDENT_POOL.select_residents(self, 18, 62, [], 1)
	var resident: Dictionary
	if not candidates.is_empty():
		resident = candidates[0]
	else:
		var gender := "homme" if restaurant_name.length() % 2 == 0 else "femme"
		resident = {
			"id": "baie_client_" + restaurant_name.to_snake_case(),
			"age_years": 24 + posmod(restaurant_name.hash(), 24),
			"gender": gender,
			"appearance": {
				"seed": 9900 + abs(restaurant_name.hash() % 1000),
				"skin_tone": "brun_moyen",
				"hair_color": "noir",
				"hair_style": "afro" if gender == "homme" else "tresses",
				"face_shape": "ovale",
				"body_type": "moyen",
				"height_cm": 166,
				"outfit_palette": posmod(restaurant_name.hash(), 12),
				"gender_presentation": gender
			}
		}
	_customer = NPC_SCENE.instantiate() as Node3D
	if _customer == null:
		return
	_customer.call("configure", resident)
	RESIDENT_POOL.mark_actor(_customer)
	_customer.name = "Client_Restaurant"
	var host := get_parent() as Node3D
	var bounds := _host_bounds(host) if host != null else AABB(Vector3(-4, 0, -3), Vector3(8, 3, 6))
	var customer_x := bounds.get_center().x + bounds.size.x * 0.12
	if restaurant_name.to_lower().contains("claude"):
		customer_x -= bounds.size.x * 0.22
	_customer.position = Vector3(
		customer_x,
		bounds.position.y + 0.14,
		bounds.get_center().z + bounds.size.z * 0.12
	)
	_customer_origin = _customer.position
	add_child(_customer)


func _spawn_interior_kit() -> void:
	var interior_path := "res://assets/models/baie_des_rois/restaurant_interieur_baie_des_rois.glb"
	if not ResourceLoader.exists(interior_path):
		push_warning("Restaurant %s : kit intérieur Blender absent." % restaurant_name)
		return
	var packed := load(interior_path) as PackedScene
	if packed == null:
		push_warning("Restaurant %s : kit intérieur impossible à charger." % restaurant_name)
		return
	var host := get_parent() as Node3D
	if host == null:
		push_warning("Restaurant %s : bâtiment hôte invalide." % restaurant_name)
		return
	var host_bounds := _host_bounds(host)
	var interior := packed.instantiate() as Node3D
	if interior == null:
		return
	interior.name = "Interieur_Restaurant"
	MATERIAL_ENHANCER.apply(interior)
	_interior_instance = interior
	add_child(interior)
	var interior_bounds := _combined_aabb(interior)
	if interior_bounds.size == Vector3.ZERO:
		interior.queue_free()
		push_warning("Restaurant %s : géométrie intérieure vide." % restaurant_name)
		return
	var is_claude := restaurant_name.to_lower().contains("claude")
	var target_width := host_bounds.size.x * (0.40 if is_claude else 0.76)
	var target_depth := host_bounds.size.z * (0.74 if is_claude else 0.70)
	var scale_x := clampf(target_width / maxf(interior_bounds.size.x, 0.01), 0.45, 1.85)
	var scale_z := clampf(target_depth / maxf(interior_bounds.size.z, 0.01), 0.75, 1.85)
	interior.scale = Vector3(scale_x, 1.0, scale_z)
	var target_center := host_bounds.get_center()
	if is_claude:
		target_center.x -= host_bounds.size.x * 0.22
	target_center.y = host_bounds.position.y + 0.18
	interior.position = target_center - Vector3(
		interior_bounds.get_center().x * scale_x,
		interior_bounds.position.y,
		interior_bounds.get_center().z * scale_z
	)
	_build_interior_collisions(interior)
	print("Restaurant ", restaurant_name, " | kit intérieur intégré, échelle X/Z : ", scale_x, "/", scale_z)


func _combined_aabb(root: Node3D) -> AABB:
	var combined := AABB()
	var has_bounds := false
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		for child in current.get_children():
			stack.append(child)
		if not current is MeshInstance3D:
			continue
		var mesh_instance := current as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var relative := root.global_transform.affine_inverse() * mesh_instance.global_transform
		var bounds: AABB = mesh_instance.get_aabb() * relative
		if not has_bounds:
			combined = bounds
			has_bounds = true
		else:
			combined = combined.merge(bounds)
	return combined



func _host_bounds(host: Node3D) -> AABB:
	if host is MeshInstance3D:
		return (host as MeshInstance3D).get_aabb()
	var combined := AABB()
	var has_bounds := false
	var stack: Array[Node] = [host]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		for child in current.get_children():
			stack.append(child)
		if not current is MeshInstance3D:
			continue
		var mesh_instance := current as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var relative := host.global_transform.affine_inverse() * mesh_instance.global_transform
		var bounds: AABB = mesh_instance.get_aabb() * relative
		if not has_bounds:
			combined = bounds
			has_bounds = true
		else:
			combined = combined.merge(bounds)
	return combined


func _build_interior_collisions(interior: Node3D) -> void:
	var body := StaticBody3D.new()
	body.name = "Interieur_Collisions"
	body.collision_layer = 1
	body.collision_mask = 1
	add_child(body)
	var stack: Array[Node] = [interior]
	var accepted_prefixes := [
		"Interieur_Comptoir_Cuisine", "Interieur_Equipements", "Interieur_Table_"
	]
	var added := 0
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		for child in current.get_children():
			stack.append(child)
		if not current is MeshInstance3D:
			continue
		var mesh_instance := current as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var should_collide := false
		for prefix in accepted_prefixes:
			if mesh_instance.name.begins_with(prefix):
				should_collide = true
				break
		if not should_collide:
			continue
		var bounds := mesh_instance.get_aabb()
		var relative := global_transform.affine_inverse() * mesh_instance.global_transform
		var mesh_scale := relative.basis.get_scale()
		var shape := BoxShape3D.new()
		shape.size = bounds.size * mesh_scale
		var collision := CollisionShape3D.new()
		collision.name = "Collision_" + mesh_instance.name
		collision.shape = shape
		collision.transform = Transform3D(relative.basis.orthonormalized(), relative * bounds.get_center())
		body.add_child(collision)
		added += 1
	if added == 0:
		body.queue_free()
	else:
		print("Restaurant ", restaurant_name, " | proxies de collision intérieure : ", added)


func _build_existing_building_interaction() -> void:
	var host := get_parent() as Node3D
	if host == null:
		push_warning("Restaurant %s : bâtiment hôte indisponible pour les portails." % restaurant_name)
		return
	var bounds := _host_bounds(host)
	var center := bounds.get_center()
	var ground_y := bounds.position.y + 0.16
	# Sol intérieur léger : permet au joueur de rester dans le volume du
	# restaurant même si le GLB extérieur ne fournit pas de dalle traversable.
	if build_existing_floor:
		var floor_body := StaticBody3D.new()
		floor_body.name = "RestaurantInteriorFloor"
		floor_body.collision_layer = 1
		floor_body.collision_mask = 1
		var floor_collision := CollisionShape3D.new()
		var floor_shape := BoxShape3D.new()
		floor_shape.size = Vector3(bounds.size.x * 0.86, 0.18, bounds.size.z * 0.86)
		floor_collision.shape = floor_shape
		floor_collision.position = Vector3(center.x, ground_y, center.z)
		floor_body.add_child(floor_collision)
		add_child(floor_body)
		if restaurant_name.to_lower().contains("claude"):
			_build_claude_floor_and_partition(bounds, center, ground_y)

	var service_x := center.x
	if restaurant_name.to_lower().contains("claude"):
		service_x -= bounds.size.x * 0.22
	var inside_position := Vector3(service_x, ground_y + 0.15, bounds.position.z + minf(5.0, bounds.size.z * 0.42))
	var outside_position := Vector3(service_x, ground_y + 0.15, bounds.position.z - 2.0)
	var entry := Area3D.new()
	entry.name = "RestaurantEntryPortal"
	entry.set_script(PORTAL_SCRIPT)
	entry.call("configure", "E : entrer dans " + restaurant_name, inside_position)
	entry.position = interaction_local_position
	add_child(entry)

	var exit := Area3D.new()
	exit.name = "RestaurantExitPortal"
	exit.set_script(PORTAL_SCRIPT)
	exit.call("configure", "E : sortir du restaurant", outside_position)
	exit.position = Vector3(center.x, ground_y + 1.0, bounds.position.z + minf(3.4, bounds.size.z * 0.28))
	add_child(exit)

	var service := Area3D.new()
	service.set_script(SERVICE_SCRIPT)
	service.position = Vector3(center.x, ground_y + 1.0, bounds.position.z + minf(2.2, bounds.size.z * 0.18))
	add_child(service)

func _build_claude_floor_and_partition(bounds: AABB, center: Vector3, ground_y: float) -> void:
	var floor_mesh := MeshInstance3D.new()
	floor_mesh.name = "Sol_Carrelage_Claude"
	var plane := PlaneMesh.new()
	plane.size = Vector2(bounds.size.x * 0.84, bounds.size.z * 0.84)
	floor_mesh.mesh = plane
	var tile_material := StandardMaterial3D.new()
	tile_material.resource_name = "Claude_Travertine_Tiles_PBR"
	var tile_diffuse_path := "res://baie des rois/Assets_Textures_et_Arbres/Travertine/TilesTravertine001_COL_1K.jpg"
	var tile_normal_path := "res://baie des rois/Assets_Textures_et_Arbres/Travertine/TilesTravertine001_NRM_1K.jpg"
	var tile_roughness_path := "res://baie des rois/textures/Trav_ROUGH.jpg"
	if ResourceLoader.exists(tile_diffuse_path):
		tile_material.albedo_texture = load(tile_diffuse_path) as Texture2D
		tile_material.albedo_color = Color(0.92, 0.90, 0.85, 1.0)
	if ResourceLoader.exists(tile_normal_path):
		tile_material.normal_enabled = true
		tile_material.normal_texture = load(tile_normal_path) as Texture2D
		tile_material.normal_scale = 0.28
	if ResourceLoader.exists(tile_roughness_path):
		tile_material.roughness_texture = load(tile_roughness_path) as Texture2D
	tile_material.roughness = 0.68
	tile_material.metallic = 0.02
	tile_material.uv1_scale = Vector3(maxf(4.0, bounds.size.x / 1.25), maxf(4.0, bounds.size.z / 1.25), 1.0)
	tile_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	floor_mesh.material_override = tile_material
	floor_mesh.position = Vector3(center.x, ground_y + 0.10, center.z)
	add_child(floor_mesh)

	# Cloison transversale : deux pans et une ouverture centrale de passage.
	var wall_material := StandardMaterial3D.new()
	wall_material.resource_name = "Claude_Partition_Stucco"
	wall_material.albedo_color = Color(0.82, 0.79, 0.72, 1.0)
	wall_material.roughness = 0.88
	var wall_normal_path := "res://assets/textures/pbr/white_plaster_02/white_plaster_02_nor_gl.jpg"
	if ResourceLoader.exists(wall_normal_path):
		wall_material.normal_enabled = true
		wall_material.normal_texture = load(wall_normal_path) as Texture2D
		wall_material.normal_scale = 0.18
	var door_gap := 1.8
	var segment_length := maxf(1.0, (bounds.size.z * 0.82 - door_gap) * 0.5)
	for side in [-1.0, 1.0]:
		var wall := MeshInstance3D.new()
		wall.name = "Cloison_Claude_%s" % ("A" if side < 0.0 else "B")
		var wall_box := BoxMesh.new()
		wall_box.size = Vector3(0.18, 3.0, segment_length)
		wall.mesh = wall_box
		wall.material_override = wall_material
		wall.position = Vector3(center.x, ground_y + 1.60, center.z + side * (door_gap * 0.5 + segment_length * 0.5))
		add_child(wall)
		var wall_body := StaticBody3D.new()
		wall_body.name = wall.name + "_Collision"
		var wall_collision := CollisionShape3D.new()
		var wall_shape := BoxShape3D.new()
		wall_shape.size = wall_box.size
		wall_collision.shape = wall_shape
		wall_collision.position = wall.position
		wall_body.add_child(wall_collision)
		add_child(wall_body)

	var independent_space := Node3D.new()
	independent_space.name = "Espace_Independant_Claude"
	independent_space.position = Vector3(center.x + bounds.size.x * 0.22, ground_y + 0.12, center.z)
	independent_space.set_meta("reserved_for_separate_ground_floor_activity", true)
	add_child(independent_space)
	print("Restaurant Claude | sol carrelé PBR, cloison et second espace indépendant créés.")


func _build_collision_and_service_point() -> void:
	var body := StaticBody3D.new()
	body.name = "RestaurantCollision"
	body.collision_layer = 1
	body.collision_mask = 1
	add_child(body)
	_add_box_collision(body, "Sol_Interieur", Vector3(8.4, 0.20, 6.8), Vector3(0, 0.12, 0))
	_add_box_collision(body, "Mur_Fond", Vector3(8.0, 2.8, 0.22), Vector3(0, 1.55, 3.28))
	_add_box_collision(body, "Comptoir_Interaction", Vector3(7.7, 0.95, 0.22), Vector3(0, 0.88, -3.20))


func _add_box_collision(parent: StaticBody3D, shape_name: String, size: Vector3, position: Vector3) -> void:
	var collision := CollisionShape3D.new()
	collision.name = shape_name
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	collision.position = position
	parent.add_child(collision)


func _spawn_manager() -> void:
	_manager = NPC_SCENE.instantiate() as Node3D
	if _manager == null:
		push_warning("Restaurant %s : scène de gérant indisponible." % restaurant_name)
		return
	var candidates: Array[Dictionary] = RESIDENT_POOL.select_residents(
		self, 25, 65, ["restaurateur", "cuisinier", "serveur", "commerçant"], 1
	)
	var resident: Dictionary
	if not candidates.is_empty():
		resident = candidates[0]
		manager_name = "%s %s" % [str(resident.get("first_name", "Gérant")), str(resident.get("last_name", ""))]
		manager_gender = str(resident.get("gender", manager_gender))
	else:
		resident = {
			"id": "restaurant_%s" % restaurant_name.to_snake_case(),
			"age_years": 38,
			"gender": manager_gender,
			"appearance": {
				"seed": abs((restaurant_name + manager_name).hash()),
				"skin_tone": "brun_fonce",
				"hair_color": "noir",
				"hair_style": "tresses" if manager_gender == "femme" else "coupe_courte",
				"face_shape": "ovale",
				"body_type": "moyen",
				"height_cm": 166 if manager_gender == "femme" else 174,
				"outfit_palette": posmod(abs(restaurant_name.hash()), 12),
				"gender_presentation": manager_gender
			}
		}
	_manager.call("configure", resident)
	RESIDENT_POOL.mark_actor(_manager)
	_manager.name = "Gerant_" + manager_name.to_snake_case()
	_manager.position = manager_local_position
	add_child(_manager)

func _build_interface() -> void:
	var layer := CanvasLayer.new()
	layer.name = "InterfaceRestaurant"
	layer.layer = 21
	add_child(layer)
	_menu = PopupMenu.new()
	_menu.name = "CarteRestaurant"
	_menu.id_pressed.connect(_on_product_selected)
	layer.add_child(_menu)
	_confirm = ConfirmationDialog.new()
	_confirm.title = "Confirmer la commande"
	_confirm.confirmed.connect(_confirm_order)
	layer.add_child(_confirm)
	_notice = AcceptDialog.new()
	_notice.title = restaurant_name
	layer.add_child(_notice)


func get_interaction_prompt() -> String:
	return "E : commander chez %s" % manager_name


func interact(player: Node) -> void:
	open_order_menu(player)


func open_order_menu(player: Node) -> void:
	_active_player = player
	if is_instance_valid(_active_player):
		_active_player.set("_interaction_busy", true)
	_menu.clear()
	for index in range(_inventory.size()):
		var item: Dictionary = _inventory[index]
		_menu.add_item("%s — %d FCFA (stock %d)" % [item.name, item.price, item.stock], index)
	_menu.popup_centered()


func _on_product_selected(product_id: int) -> void:
	if product_id < 0 or product_id >= _inventory.size():
		return
	_pending_product = product_id
	var item: Dictionary = _inventory[product_id]
	if int(item.stock) <= 0:
		_show_notice("Ce plat n'est plus disponible aujourd'hui.")
		return
	_confirm.dialog_text = "%s\nPrix : %d FCFA\nGérant : %s\nConfirmer ?" % [item.name, item.price, manager_name]
	_confirm.popup_centered()


func _on_menu_closed() -> void:
	if _confirm.visible or _notice.visible:
		return
	_release_player_input()


func _on_dialog_visibility_changed() -> void:
	if not _confirm.visible and not _notice.visible and not _menu.visible:
		_release_player_input()


func _release_player_input() -> void:
	if is_instance_valid(_active_player):
		_active_player.set("_interaction_busy", false)
	_active_player = null


func _confirm_order() -> void:
	if not is_instance_valid(_active_player) or _pending_product < 0 or _pending_product >= _inventory.size():
		_show_notice("La commande n'a pas pu être validée.")
		return
	var item: Dictionary = _inventory[_pending_product]
	var economy := get_node_or_null("/root/BaieDesRoisEconomy")
	if economy == null:
		_show_notice("Le système économique n'est pas disponible.")
		return
	var result: Dictionary = economy.call("purchase", _venue_id, _pending_product)
	if not bool(result.get("ok", false)):
		_show_notice(str(result.get("error", "Commande impossible.")))
		return
	_inventory = economy.call("get_venue_inventory", _venue_id)
	var hunger := float(_active_player.get_meta("hunger", 100.0))
	_active_player.set_meta("hunger", maxf(0.0, hunger - float(item.get("hunger", 10))))
	_show_notice("Commande servie : %s.\nPaiement : %d FCFA.\nSolde : %d FCFA.\nLe personnage a consommé son repas." % [
		str(result.get("product", item.get("name", "Repas"))),
		int(result.get("price", item.get("price", 0))),
		int(result.get("balance", 0))
	])

func _show_notice(message: String) -> void:
	_notice.dialog_text = message
	_notice.popup_centered()
