extends Node3D
## Petite activité de basket sur le terrain déjà modélisé dans le GLB V01.

const NPC_SCENE: PackedScene = preload("res://game/scenes/npc_character.tscn")
const RESIDENT_POOL = preload("res://game/scripts/baie_des_rois_resident_pool.gd")

@export var active_distance := 180.0

var court_bounds := AABB()
var _players: Array[Dictionary] = []
var _ball: MeshInstance3D
var _dialog: AcceptDialog
var _elapsed := 0.0
var _court_center := Vector3.ZERO
var _floor_y := 0.0


func configure(bounds_value: AABB) -> void:
	court_bounds = bounds_value


func _ready() -> void:
	add_to_group("world_interactables")
	_spawn_players()
	_spawn_ball()
	_build_interaction()


func _spawn_players() -> void:
	var center := court_bounds.get_center()
	_court_center = center
	_floor_y = court_bounds.position.y + 0.18
	var floor_y := _floor_y
	var half_x := maxf(3.0, court_bounds.size.x * 0.22)
	var half_z := maxf(3.0, court_bounds.size.z * 0.18)
	var routes: Array[Array] = [
		[
			Vector3(center.x - half_x, floor_y, center.z - half_z),
			Vector3(center.x + half_x, floor_y, center.z - half_z),
			Vector3(center.x + half_x, floor_y, center.z + half_z),
			Vector3(center.x - half_x, floor_y, center.z + half_z)
		],
		[
			Vector3(center.x + half_x, floor_y, center.z + half_z),
			Vector3(center.x - half_x, floor_y, center.z + half_z),
			Vector3(center.x - half_x, floor_y, center.z - half_z),
			Vector3(center.x + half_x, floor_y, center.z - half_z)
		]
	]
	var residents: Array[Dictionary] = RESIDENT_POOL.select_residents(self, 16, 30, [], 2)
	for index in range(2):
		var resident: Dictionary
		if index < residents.size():
			resident = residents[index]
		else:
			var gender := "homme" if index == 0 else "femme"
			resident = {
				"id": "baie_basket_player_%02d" % index,
				"age_years": 18 + index * 5,
				"gender": gender,
				"appearance": {
					"seed": 6300 + index * 91,
					"skin_tone": "brun_fonce" if index == 0 else "ebene",
					"hair_color": "noir",
					"hair_style": "coupe_courte" if index == 0 else "tresses",
					"face_shape": "ovale",
					"body_type": "athletique",
					"height_cm": 180 if index == 0 else 169,
					"outfit_palette": 0 if index == 0 else 8,
					"gender_presentation": gender
				}
			}
		var player := NPC_SCENE.instantiate() as Node3D
		if player == null:
			continue
		player.call("configure", resident)
		RESIDENT_POOL.mark_actor(player)
		player.name = "Joueur_Basket_%02d" % (index + 1)
		player.position = routes[index][0]
		add_child(player)
		_players.append({
			"node": player,
			"route": routes[index],
			"target": 1,
			"speed": 1.9 + float(index) * 0.35,
			"pause": float(index) * 0.8
		})

func _spawn_ball() -> void:
	var center := court_bounds.get_center()
	_ball = MeshInstance3D.new()
	_ball.name = "Ballon_Basket"
	var sphere := SphereMesh.new()
	sphere.radius = 0.12
	sphere.height = 0.24
	sphere.radial_segments = 16
	sphere.rings = 8
	_ball.mesh = sphere
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#d87525")
	material.roughness = 0.7
	_ball.material_override = material
	_ball.position = Vector3(center.x, court_bounds.position.y + 0.3, center.z)
	add_child(_ball)


func _build_interaction() -> void:
	var center := court_bounds.get_center()
	var area := Area3D.new()
	area.name = "BasketballInteractionArea"
	area.collision_layer = 1
	area.collision_mask = 0
	area.position = Vector3(center.x, court_bounds.position.y + 1.0, center.z - court_bounds.size.z * 0.5 - 0.7)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 1.8, 1.0)
	collision.shape = shape
	area.add_child(collision)
	add_child(area)
	_dialog = AcceptDialog.new()
	_dialog.title = "Terrain de basket"
	_dialog.dialog_text = "Le terrain est occupé par des joueurs. Tu peux rejoindre la partie."
	add_child(_dialog)


func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var nearby := player != null and player.global_position.distance_to(global_position) <= active_distance
	for actor in _players:
		var player_node := actor.get("node") as Node3D
		if is_instance_valid(player_node):
			player_node.visible = nearby
	if is_instance_valid(_ball):
		_ball.visible = nearby
	if not nearby:
		return
	_elapsed += delta
	for actor in _players:
		var node := actor.get("node") as Node3D
		if not is_instance_valid(node):
			continue
		var pause := float(actor.get("pause", 0.0))
		if pause > 0.0:
			actor["pause"] = maxf(0.0, pause - delta)
			continue
		var route: Array = actor.get("route", [])
		if route.is_empty():
			continue
		var target_index := int(actor.get("target", 0))
		var target: Vector3 = route[target_index]
		var direction := target - node.position
		direction.y = 0.0
		if direction.length() < 0.28:
			actor["target"] = (target_index + 1) % route.size()
			actor["pause"] = 0.25
		else:
			node.position += direction.normalized() * float(actor.get("speed", 2.0)) * delta
			node.rotation.y = atan2(direction.x, direction.z)
	var shot_cycle := fposmod(_elapsed, 4.8)
	var shooter_index := int(floor(_elapsed / 4.8)) % 2
	var hoop_offset := maxf(4.5, court_bounds.size.x * 0.30)
	var hoop := Vector3(
		_court_center.x + (hoop_offset if shooter_index == 1 else -hoop_offset),
		_floor_y + 3.0,
		_court_center.z
	)
	var shooter_start := hoop + Vector3(-3.4 if shooter_index == 1 else 3.4, -1.55, 1.0)
	if shot_cycle < 1.1:
		if is_instance_valid(_ball):
			_ball.position = shooter_start + Vector3(0.0, absf(sin(_elapsed * 3.0)) * 0.24, 0.0)
	elif shot_cycle < 2.25:
		var flight := clampf((shot_cycle - 1.1) / 1.15, 0.0, 1.0)
		if is_instance_valid(_ball):
			_ball.position = shooter_start.lerp(hoop, flight) + Vector3.UP * sin(flight * PI) * 2.25
	else:
		if is_instance_valid(_ball):
			_ball.position = hoop + Vector3(0.0, -1.55 + absf(sin((shot_cycle - 2.25) * 3.4)) * 0.22, 0.0)
	for index in range(_players.size()):
		var player_node := _players[index].get("node") as Node3D
		if not is_instance_valid(player_node):
			continue
		var arm_left := player_node.get_node_or_null("BrasG") as Node3D
		var arm_right := player_node.get_node_or_null("BrasD") as Node3D
		var shooting := index == shooter_index and shot_cycle > 0.72 and shot_cycle < 2.35
		if arm_left != null:
			arm_left.rotation.x = -0.95 if shooting else sin(_elapsed * 2.1 + float(index)) * 0.10
		if arm_right != null:
			arm_right.rotation.x = -1.05 if shooting else -sin(_elapsed * 2.1 + float(index)) * 0.10


func get_interaction_prompt() -> String:
	return "E : rejoindre le terrain de basket"


func interact(_player: Node) -> void:
	if is_instance_valid(_dialog):
		_dialog.popup_centered()
