extends Node3D
## Système d'exploitation d'un restaurant de la Baie des Rois.
## La géométrie est fournie par le GLB ; ce script gère le gérant, le menu,
## le stock, le paiement et l'effet de consommation sur le joueur.

const NPC_SCENE: PackedScene = preload("res://game/scenes/npc_character.tscn")
const RESIDENT_POOL = preload("res://game/scripts/baie_des_rois_resident_pool.gd")
const STARTING_CASH := 50000

@export var restaurant_name := "Le Comptoir de la Baie"
@export var manager_name := "Clarisse"
@export var manager_gender := "femme"
@export var attach_to_existing_building := false
@export var manager_local_position := Vector3(0, 0.20, -2.35)
@export var interaction_local_position := Vector3(0, 1.0, -3.6)

var _inventory: Array[Dictionary] = []
var _menu: PopupMenu
var _confirm: ConfirmationDialog
var _notice: AcceptDialog
var _pending_product := -1
var _active_player: Node
var _manager: Node3D
var _manager_phase := 0.0


func _ready() -> void:
	add_to_group("world_interactables")
	_inventory = [
		{"name": "Poulet braisé et accompagnement", "price": 4500, "stock": 12, "hunger": 32},
		{"name": "Poisson braisé", "price": 5500, "stock": 8, "hunger": 36},
		{"name": "Poulet Nyembwe", "price": 5000, "stock": 10, "hunger": 38},
		{"name": "Saka-saka", "price": 3500, "stock": 9, "hunger": 28},
		{"name": "Brochettes et bananes plantain", "price": 3000, "stock": 14, "hunger": 24},
		{"name": "Jus de bissap", "price": 1000, "stock": 16, "hunger": 8},
		{"name": "Eau minérale", "price": 500, "stock": 20, "hunger": 3},
	]
	if attach_to_existing_building:
		_build_existing_building_interaction()
	else:
		_build_collision_and_service_point()
	_spawn_manager()
	_build_interface()



func _process(delta: float) -> void:
	if not is_instance_valid(_manager):
		return
	_manager_phase += delta
	var head := _manager.get_node_or_null("Visage") as Node3D
	var right_arm := _manager.get_node_or_null("BrasD") as Node3D
	if head != null:
		head.rotation.y = sin(_manager_phase * 0.55) * 0.10
		head.rotation.x = sin(_manager_phase * 1.2) * 0.025
	if right_arm != null:
		right_arm.rotation.x = -0.12 + sin(_manager_phase * 1.8) * 0.09


func _build_existing_building_interaction() -> void:
	# Le bâtiment d'origine reste intact. Une Area3D non bloquante fournit
	# seulement le point de service, à l'entrée déjà visible dans le GLB.
	var area := Area3D.new()
	area.name = "RestaurantServiceArea"
	area.collision_layer = 1
	area.collision_mask = 0
	area.position = interaction_local_position
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.2, 1.8, 0.9)
	collision.shape = shape
	area.add_child(collision)
	add_child(area)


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
	_active_player = player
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


func _confirm_order() -> void:
	if not is_instance_valid(_active_player) or _pending_product < 0 or _pending_product >= _inventory.size():
		_show_notice("La commande n'a pas pu être validée.")
		return
	var item: Dictionary = _inventory[_pending_product]
	var cash := int(_active_player.get_meta("cash", STARTING_CASH))
	var price := int(item.price)
	if cash < price:
		_show_notice("Solde insuffisant : %d FCFA disponibles." % cash)
		return
	item.stock = int(item.stock) - 1
	_inventory[_pending_product] = item
	_active_player.set_meta("cash", cash - price)
	var hunger := float(_active_player.get_meta("hunger", 100.0))
	_active_player.set_meta("hunger", maxf(0.0, hunger - float(item.hunger)))
	_show_notice("Commande servie : %s.\nPaiement : %d FCFA.\nSolde : %d FCFA.\nLe personnage a consommé son repas." % [item.name, price, cash - price])


func _show_notice(message: String) -> void:
	_notice.dialog_text = message
	_notice.popup_centered()
