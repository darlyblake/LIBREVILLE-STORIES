extends Area3D
## Point de service non bloquant relié au système de commande du restaurant.

func _ready() -> void:
	name = "RestaurantOrderPoint"
	add_to_group("world_interactables")
	collision_layer = 1
	collision_mask = 0
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.8, 1.8, 1.0)
	collision.shape = shape
	add_child(collision)


func get_interaction_prompt() -> String:
	var restaurant := get_parent()
	if restaurant != null and restaurant.has_method("get_interaction_prompt"):
		return str(restaurant.call("get_interaction_prompt"))
	return "E : commander"


func interact(player: Node) -> void:
	var restaurant := get_parent()
	if restaurant != null and restaurant.has_method("open_order_menu"):
		restaurant.call("open_order_menu", player)
