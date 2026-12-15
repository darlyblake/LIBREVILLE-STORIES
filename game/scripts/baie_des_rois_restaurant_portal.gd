extends Area3D
## Portail d'entrée/sortie non bloquant pour les restaurants existants.

var _prompt := "E : entrer"
var _target_local_position := Vector3.ZERO


func configure(prompt_value: String, target_local_position: Vector3) -> void:
	_prompt = prompt_value
	_target_local_position = target_local_position


func _ready() -> void:
	name = "RestaurantDoorPortal"
	add_to_group("world_interactables")
	collision_layer = 1
	collision_mask = 0
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.8, 1.9, 0.9)
	collision.shape = shape
	add_child(collision)


func get_interaction_prompt() -> String:
	return _prompt


func interact(player: Node) -> void:
	var restaurant := get_parent() as Node3D
	if restaurant == null or not is_instance_valid(player):
		return
	player.global_position = restaurant.to_global(_target_local_position)
	if player is CharacterBody3D:
		(player as CharacterBody3D).velocity = Vector3.ZERO
