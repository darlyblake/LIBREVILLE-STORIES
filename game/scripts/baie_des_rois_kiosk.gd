extends Node3D
## Kiosque commercial interactif de la Baie des Rois.
## Le point d'interaction est porté par le comptoir collisionné ; le joueur
## peut consulter le stock, acheter et débiter son portefeuille local.

const NPC_SCENE: PackedScene = preload("res://game/scenes/npc_character.tscn")
const RESIDENT_POOL = preload("res://game/scripts/baie_des_rois_resident_pool.gd")

@export var active_distance := 95.0
@export var prefer_generated_model := true
@export var use_existing_geometry := false
@export var build_collision := true
@export var manager_local_position := Vector3(0, 0.22, 0.25)
@export var interaction_local_position := Vector3(0, 1.0, -2.0)

var kiosk_index := 0
var _venue_id := ""
var manager_name := "Mireille"
var _inventory: Array[Dictionary] = []
var _menu: PopupMenu
var _confirm: ConfirmationDialog
var _notice: AcceptDialog
var _pending_product := -1
var _active_player: Node
var _is_open := true
var _host_bounds := AABB()
var _vendor: Node3D
var _vendor_phase := 0.0
var _vendor_origin := Vector3.ZERO


func configure(index: int, proprietor: String, bounds_value: AABB = AABB()) -> void:
	kiosk_index = index
	_host_bounds = bounds_value
	_venue_id = "baie_kiosk_%02d" % (index + 1)
	manager_name = proprietor
	_inventory = [
		{"name": "Eau minérale 1,5 L", "price": 500, "stock": 18},
		{"name": "Jus de fruits local", "price": 1000, "stock": 12},
		{"name": "Coca-Cola  brique", "price": 700, "stock": 15},
		{"name": "Brochette de poulet", "price": 1500, "stock": 10},
		{"name": "Sandwich omelette", "price": 1200, "stock": 8},
	]


func _ready() -> void:
	add_to_group("world_interactables")
	var economy := get_node_or_null("/root/BaieDesRoisEconomy")
	if economy != null:
		economy.call("register_venue", _venue_id, _inventory)
		_inventory = economy.call("get_venue_inventory", _venue_id)
	if use_existing_geometry:
		_build_existing_interaction_area()
		_build_existing_interior_props()
	else:
		_build_visuals()
	_spawn_vendor()
	_build_interface()


func _process(delta: float) -> void:
	if not is_instance_valid(_vendor):
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var nearby := player != null and player.global_position.distance_to(global_position) <= active_distance
	_vendor.visible = nearby
	if not nearby:
		return
	_vendor_phase += delta
	_vendor.rotation.y = sin(_vendor_phase * 0.42 + float(kiosk_index)) * 0.12
	_vendor.position.y = _vendor_origin.y + sin(_vendor_phase * 1.6 + float(kiosk_index)) * 0.012


func _build_visuals() -> void:
	var model_path := "res://assets/models/baie_des_rois/kiosque_baie_des_rois_type_b.glb"
	if kiosk_index % 2 == 0:
		model_path = "res://assets/models/baie_des_rois/kiosque_baie_des_rois.glb"
	var packed: PackedScene = load(model_path) as PackedScene if prefer_generated_model and ResourceLoader.exists(model_path) else null
	if packed != null:
		var model := packed.instantiate() as Node3D
		if model != null:
			model.name = "Modele3D_Kiosque"
			add_child(model)
		else:
			_build_procedural_visuals()
	else:
		_build_procedural_visuals()
	if build_collision:
		_build_collision()


func _build_existing_interaction_area() -> void:
	var area := Area3D.new()
	area.name = "KioskServiceArea"
	area.collision_layer = 1
	area.collision_mask = 0
	area.position = interaction_local_position
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.8, 1.8, 0.9)
	collision.shape = shape
	area.add_child(collision)
	add_child(area)


func _build_existing_interior_props() -> void:
	if _host_bounds.size == Vector3.ZERO:
		return
	var center := _host_bounds.get_center()
	var floor_y := _host_bounds.position.y + 0.12
	var counter_width := minf(4.0, _host_bounds.size.x * 0.62)
	var counter_depth := 0.54
	var counter_z := _host_bounds.position.z + minf(1.35, _host_bounds.size.z * 0.28)
	var wood := _material(Color("#51301c"), 0.82)
	var stone := _material(Color("#b8b0a1"), 0.88)
	var counter_height := 0.72
	var passage_width := minf(0.92, counter_width * 0.24)
	var short_segment_width := minf(0.62, counter_width * 0.18)
	var long_segment_width := maxf(0.8, counter_width - passage_width - short_segment_width)
	var left_x := center.x - counter_width * 0.5 + long_segment_width * 0.5
	var right_x := center.x + counter_width * 0.5 - short_segment_width * 0.5
	var counter_y := floor_y + counter_height * 0.5
	var counter_top_y := floor_y + counter_height + 0.06

	# Deux parties de comptoir laissent un passage latéral de 90 cm au vendeur.
	var body := StaticBody3D.new()
	body.name = "ComptoirCollision"
	body.collision_layer = 1
	body.collision_mask = 1
	_add_box("Comptoir_Existant_Gauche", Vector3(long_segment_width, counter_height, counter_depth), Vector3(left_x, counter_y, counter_z), wood)
	_add_box("Comptoir_Existant_Droite", Vector3(short_segment_width, counter_height, counter_depth), Vector3(right_x, counter_y, counter_z), wood)
	_add_box("Plateau_Comptoir_Gauche", Vector3(long_segment_width + 0.10, 0.08, counter_depth + 0.10), Vector3(left_x, counter_top_y, counter_z), stone)
	_add_box("Plateau_Comptoir_Droite", Vector3(short_segment_width + 0.10, 0.08, counter_depth + 0.10), Vector3(right_x, counter_top_y, counter_z), stone)
	_add_collision_box(body, "Collision_Comptoir_Gauche", Vector3(long_segment_width, counter_height, counter_depth), Vector3(left_x, counter_y, counter_z))
	_add_collision_box(body, "Collision_Comptoir_Droite", Vector3(short_segment_width, counter_height, counter_depth), Vector3(right_x, counter_y, counter_z))
	add_child(body)

	# Rayonnages visibles depuis l'ouverture, avec bouteilles et canettes.
	var shelf_z := _host_bounds.position.z + minf(4.2, _host_bounds.size.z * 0.72)
	var shelf_width := minf(3.8, _host_bounds.size.x * 0.58)
	var bottle_mesh := CylinderMesh.new()
	bottle_mesh.top_radius = 0.045
	bottle_mesh.bottom_radius = 0.065
	bottle_mesh.height = 0.30
	bottle_mesh.radial_segments = 8
	var stock_colors: Array[Color] = [
		Color("#1b5f9e"), Color("#b62d22"), Color("#d5a62b"),
		Color("#42704a"), Color("#e8e8e0"), Color("#6b3d91")
	]
	for shelf_index in range(2):
		var shelf_y := floor_y + 1.30 + float(shelf_index) * 0.52
		_add_box("Etagere_Boissons_%02d" % shelf_index, Vector3(shelf_width, 0.07, 0.34), Vector3(center.x, shelf_y, shelf_z), wood)
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.use_colors = true
		multimesh.mesh = bottle_mesh
		multimesh.instance_count = 10
		for product_index in range(10):
			var x := center.x - shelf_width * 0.43 + float(product_index) * (shelf_width * 0.095)
			var bottle_position := Vector3(x, shelf_y + 0.19, shelf_z - 0.015)
			multimesh.set_instance_transform(product_index, Transform3D(Basis.IDENTITY, bottle_position))
			multimesh.set_instance_color(product_index, stock_colors[(product_index + shelf_index + kiosk_index) % stock_colors.size()])
		var display := MultiMeshInstance3D.new()
		display.name = "Boissons_Exposees_%02d" % shelf_index
		display.multimesh = multimesh
		var product_material := StandardMaterial3D.new()
		product_material.vertex_color_use_as_albedo = true
		product_material.roughness = 0.48
		display.material_override = product_material
		add_child(display)
		var label := Label3D.new()
		label.name = "Etiquette_Boissons_%02d" % shelf_index
		label.text = "EAU  •  JUS  •  SODAS"
		label.font_size = 22
		label.pixel_size = 0.006
		label.position = Vector3(center.x, shelf_y + 0.38, shelf_z - 0.25)
		add_child(label)



func _build_procedural_visuals() -> void:
	var plaster := _material(Color(0.79, 0.75, 0.66), 0.88)
	var wood := _material(Color(0.30, 0.16, 0.08), 0.82)
	var roof := _material(Color(0.045, 0.16, 0.10), 0.56, 0.18)
	var metal := _material(Color(0.20, 0.22, 0.21), 0.48, 0.52)
	var glass := _material(Color(0.10, 0.23, 0.27), 0.22, 0.12)
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(4.8, 0.16, 3.6)
	_add_mesh("Dalle_Kiosque", floor_mesh, Vector3(0, 0.08, 0), plaster)
	for x in [-2.25, 2.25]:
		for z in [-1.55, 1.55]:
			_add_box("Poteau_Kiosque", Vector3(0.14, 2.75, 0.14), Vector3(x, 1.45, z), metal)
	_add_box("Mur_Fond", Vector3(4.55, 2.45, 0.14), Vector3(0, 1.35, 1.68), plaster)
	_add_box("Mur_Lateral_G", Vector3(0.14, 2.35, 3.1), Vector3(-2.28, 1.32, 0), plaster)
	_add_box("Mur_Lateral_D", Vector3(0.14, 2.35, 3.1), Vector3(2.28, 1.32, 0), plaster)
	_add_box("Toiture_Metal", Vector3(5.2, 0.18, 4.0), Vector3(0, 2.92, 0), roof)
	_add_box("Bandeau_Facade", Vector3(4.7, 0.25, 0.12), Vector3(0, 2.55, -1.78), wood)
	_add_box("Comptoir_Service", Vector3(4.15, 0.92, 0.58), Vector3(0, 0.78, -1.30), wood)
	_add_box("Plan_Comptoir", Vector3(4.25, 0.10, 0.68), Vector3(0, 1.28, -1.30), plaster)
	# Étagères et produits visibles depuis le passage client.
	for shelf_y in [1.35, 1.85]:
		_add_box("Etagere_Stock", Vector3(3.65, 0.07, 0.34), Vector3(0, shelf_y, 1.42), wood)
	for i in range(12):
		var x := -1.62 + float(i) * 0.295
		var product_color: Color = [Color(0.12, 0.38, 0.72), Color(0.80, 0.16, 0.08), Color(0.92, 0.72, 0.12)][i % 3]
		_add_box("Produit_Stock_%02d" % i, Vector3(0.16, 0.32, 0.16), Vector3(x, 1.56, 1.18), _material(product_color, 0.55))
	var sign := Label3D.new()
	sign.name = "Enseigne_Gerante"
	sign.text = "KIOSQUE %02d  •  %s" % [kiosk_index + 1, manager_name]
	sign.font_size = 32
	sign.pixel_size = 0.006
	sign.position = Vector3(0, 2.58, -1.86)
	add_child(sign)


func _build_collision() -> void:
	# Collision simple et groupée : dalle, murs périphériques, toiture et
	# comptoir. La façade reste ouverte pour laisser entrer le joueur.
	var collision_root := StaticBody3D.new()
	collision_root.name = "KioskStaticCollision"
	collision_root.collision_layer = 1
	collision_root.collision_mask = 1
	add_child(collision_root)
	_add_collision_box(collision_root, "Collision_Sol", Vector3(4.8, 0.20, 3.6), Vector3(0, 0.12, 0))
	_add_collision_box(collision_root, "Collision_Mur_Fond", Vector3(4.55, 2.45, 0.14), Vector3(0, 1.35, 1.68))
	_add_collision_box(collision_root, "Collision_Mur_Gauche", Vector3(0.14, 2.35, 3.1), Vector3(-2.28, 1.32, 0))
	_add_collision_box(collision_root, "Collision_Mur_Droit", Vector3(0.14, 2.35, 3.1), Vector3(2.28, 1.32, 0))
	_add_collision_box(collision_root, "Collision_Toiture", Vector3(5.2, 0.18, 4.0), Vector3(0, 2.92, 0))
	_add_collision_box(collision_root, "InteractionComptoir", Vector3(4.15, 0.92, 0.58), Vector3(0, 0.78, -1.30))

func _spawn_vendor() -> void:
	_vendor = NPC_SCENE.instantiate() as Node3D
	if _vendor == null:
		push_warning("Kiosque %02d : scène de gérant indisponible." % (kiosk_index + 1))
		return
	var candidates: Array[Dictionary] = RESIDENT_POOL.select_residents(
		self, 25, 62, ["commerçant", "vendeur marché", "restaurateur", "cuisinier", "serveur"], 1
	)
	var resident: Dictionary
	if not candidates.is_empty():
		resident = candidates[0]
		manager_name = "%s %s" % [str(resident.get("first_name", "Gérant")), str(resident.get("last_name", ""))]
	else:
		var gender := "femme" if kiosk_index % 2 == 0 else "homme"
		resident = {
			"id": "baie_vendor_%02d" % kiosk_index,
			"age_years": 32 + (kiosk_index % 5) * 5,
			"gender": gender,
			"appearance": {
				"seed": 9100 + kiosk_index * 37,
				"skin_tone": ["brun_fonce", "brun", "ebene", "brun_moyen"][kiosk_index % 4],
				"hair_color": "noir",
				"hair_style": ["coupe_courte", "afro", "tresses", "locks"][kiosk_index % 4],
				"face_shape": ["ovale", "rond", "carre"][kiosk_index % 3],
				"body_type": ["moyen", "athletique", "fort"][kiosk_index % 3],
				"height_cm": 158 + (kiosk_index % 5) * 5,
				"outfit_palette": kiosk_index % 12,
				"gender_presentation": gender
			}
		}
	_vendor.call("configure", resident)
	RESIDENT_POOL.mark_actor(_vendor)
	_vendor.name = "Gerant_%02d_%s" % [kiosk_index + 1, manager_name.to_snake_case()]
	_vendor.position = manager_local_position
	_vendor_origin = _vendor.position
	add_child(_vendor)

func _build_interface() -> void:
	var ui_layer := CanvasLayer.new()
	ui_layer.name = "InterfaceKiosque"
	ui_layer.layer = 20
	add_child(ui_layer)
	_menu = PopupMenu.new()
	_menu.name = "MenuProduits"
	_menu.id_pressed.connect(_on_product_selected)
	ui_layer.add_child(_menu)
	_confirm = ConfirmationDialog.new()
	_confirm.title = "Confirmer l'achat"
	_confirm.confirmed.connect(_confirm_purchase)
	_confirm.visibility_changed.connect(_on_dialog_visibility_changed)
	ui_layer.add_child(_confirm)
	_notice = AcceptDialog.new()
	_notice.title = "Kiosque de la Baie des Rois"
	ui_layer.add_child(_notice)


func get_interaction_prompt() -> String:
	return "E : acheter auprès de %s" % manager_name if _is_open else "Kiosque fermé"


func interact(player: Node) -> void:
	if not _is_open:
		return
	_active_player = player
	if is_instance_valid(_active_player):
		_active_player.set("_interaction_busy", true)
	_menu.clear()
	for i in range(_inventory.size()):
		var product: Dictionary = _inventory[i]
		var line := "%s — %d FCFA (stock %d)" % [product.name, product.price, product.stock]
		_menu.add_item(line, i)
	_menu.popup_centered()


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


func _on_product_selected(product_id: int) -> void:
	if product_id < 0 or product_id >= _inventory.size():
		return
	var product: Dictionary = _inventory[product_id]
	_pending_product = product_id
	if int(product.stock) <= 0:
		_show_notice("Rupture de stock pour : %s." % product.name)
		return
	_confirm.dialog_text = "Acheter %s pour %d FCFA ?\nGérante : %s" % [product.name, product.price, manager_name]
	_confirm.popup_centered()


func _confirm_purchase() -> void:
	if _pending_product < 0 or _pending_product >= _inventory.size():
		_release_player_input()
		return
	var economy := get_node_or_null("/root/BaieDesRoisEconomy")
	if economy == null:
		_show_notice("Le système économique n'est pas disponible.")
		return
	var result: Dictionary = economy.call("purchase", _venue_id, _pending_product)
	if not bool(result.get("ok", false)):
		_show_notice(str(result.get("error", "Achat impossible.")))
		return
	_inventory = economy.call("get_venue_inventory", _venue_id)
	_show_notice("Achat effectué : %s.\n-%d FCFA\nSolde : %d FCFA" % [
		str(result.get("product", "Produit")),
		int(result.get("price", 0)),
		int(result.get("balance", 0))
	])

func _show_notice(message: String) -> void:
	_notice.dialog_text = message
	_notice.popup_centered()


func _add_collision_box(parent: StaticBody3D, shape_name: String, size: Vector3, position: Vector3) -> void:
	var collision := CollisionShape3D.new()
	collision.name = shape_name
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	collision.position = position
	parent.add_child(collision)


func _add_box(object_name: String, size: Vector3, position: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _add_mesh(object_name, mesh, position, material)


func _add_mesh(object_name: String, mesh: Mesh, position: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = object_name
	instance.mesh = mesh
	instance.position = position
	instance.material_override = material
	add_child(instance)
	return instance


func _material(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material
