extends Node3D
## Activités légères sur les deux aires de jeux déjà présentes dans le GLB V01.
## Les points de déplacement sont calculés depuis les limites réelles du mesh hôte.

const NPC_SCENE: PackedScene = preload("res://game/scenes/npc_character.tscn")
const RESIDENT_POOL = preload("res://game/scripts/baie_des_rois_resident_pool.gd")

@export var active_distance := 180.0

var area_name := "Aire de jeux"
var play_bounds := AABB()
var _family: Dictionary = {}
var _children: Array[Dictionary] = []
var _guardians: Array[Node3D] = []
var _notice: AcceptDialog
var _phase := 0.0


func configure(name_value: String, bounds_value: AABB, seed_value: int = 0) -> void:
	area_name = name_value
	play_bounds = bounds_value


func _ready() -> void:
	add_to_group("world_interactables")
	_build_interaction_area()
	_spawn_children()
	_spawn_guardians()
	_build_dialog()


func _build_interaction_area() -> void:
	var center := play_bounds.get_center()
	var area := Area3D.new()
	area.name = "PlaygroundInteractionArea"
	area.collision_layer = 1
	area.collision_mask = 0
	area.position = Vector3(center.x, play_bounds.position.y + 1.0, play_bounds.position.z - play_bounds.size.z * 0.5 - 0.65)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 1.8, 1.0)
	collision.shape = shape
	area.add_child(collision)
	add_child(area)


func _spawn_children() -> void:
	var center := play_bounds.get_center()
	var ground_y := play_bounds.position.y + 0.14
	var half_x := maxf(1.2, play_bounds.size.x * 0.28)
	var half_z := maxf(1.2, play_bounds.size.z * 0.28)
	var corners: Array[Vector3] = [
		Vector3(center.x - half_x, ground_y, center.z - half_z),
		Vector3(center.x + half_x, ground_y, center.z - half_z),
		Vector3(center.x + half_x, ground_y, center.z + half_z),
		Vector3(center.x - half_x, ground_y, center.z + half_z)
	]
	_family = RESIDENT_POOL.select_family(self, 4)
	var residents: Array[Dictionary] = []
	var children_value: Variant = _family.get("children", [])
	if children_value is Array:
		for child_value in children_value:
			if child_value is Dictionary:
				residents.append(child_value)
	if residents.is_empty():
		residents = RESIDENT_POOL.select_residents(self, 5, 12, [], 4)
	var child_count := residents.size() if not residents.is_empty() else 4
	for index in range(child_count):
		var resident: Dictionary
		if index < residents.size():
			resident = residents[index]
		else:
			var gender := "femme" if index % 2 == 0 else "homme"
			resident = {
				"id": "%s_enfant_%02d" % [area_name.to_snake_case(), index + 1],
				"age_years": [7, 9, 11, 12][index],
				"gender": gender,
				"appearance": {
					"seed": 2400 + index * 41 + area_name.hash(),
					"skin_tone": ["brun_fonce", "ebene", "brun_moyen", "brun"][index],
					"hair_color": "noir",
					"hair_style": ["afro", "tresses", "coupe_courte", "nattes"][index],
					"face_shape": ["rond", "ovale", "carre", "ovale"][index],
					"body_type": "mince",
					"height_cm": [124, 132, 145, 150][index],
					"outfit_palette": (index + abs(area_name.hash())) % 12,
					"gender_presentation": gender
				}
			}
		var actor := NPC_SCENE.instantiate() as Node3D
		if actor == null:
			continue
		actor.call("configure", resident)
		RESIDENT_POOL.mark_actor(actor)
		actor.name = "Enfant_Joueur_%02d" % (index + 1)
		actor.position = corners[index]
		add_child(actor)
		_children.append({
			"node": actor,
			"route": corners.duplicate(),
			"target": (index + 1) % corners.size(),
			"speed": 1.15 + float(index % 2) * 0.25,
			"pause": float(index) * 0.7
		})


func _spawn_guardians() -> void:
	var center := play_bounds.get_center()
	var ground_y := play_bounds.position.y + 0.14
	var residents: Array[Dictionary] = []
	var guardians_value: Variant = _family.get("guardians", [])
	if guardians_value is Array:
		for guardian_value in guardians_value:
			if guardian_value is Dictionary:
				residents.append(guardian_value)
	if residents.is_empty():
		residents = RESIDENT_POOL.select_residents(self, 25, 65, [], 2)
	var guardian_count := residents.size() if not residents.is_empty() else 2
	for index in range(guardian_count):
		var resident: Dictionary
		if index < residents.size():
			resident = residents[index]
		else:
			var gender := "femme" if index == 0 else "homme"
			resident = {
				"id": "%s_parent_%02d" % [area_name.to_snake_case(), index + 1],
				"age_years": 34 + index * 7,
				"gender": gender,
				"appearance": {
					"seed": 8100 + index * 57 + area_name.hash(),
					"skin_tone": "brun_fonce" if index == 0 else "brun_moyen",
					"hair_color": "noir",
					"hair_style": "tresses" if index == 0 else "coupe_courte",
					"face_shape": "ovale",
					"body_type": "moyen",
					"height_cm": 165 if index == 0 else 176,
					"outfit_palette": 2 + index * 4,
					"gender_presentation": gender
				}
			}
		var guardian := NPC_SCENE.instantiate() as Node3D
		if guardian == null:
			continue
		guardian.call("configure", resident)
		RESIDENT_POOL.mark_actor(guardian)
		guardian.name = "Parent_Surveillant_%02d" % (index + 1)
		guardian.position = Vector3(center.x + (-1.0 if index == 0 else 1.0) * play_bounds.size.x * 0.39, ground_y, center.z + play_bounds.size.z * 0.39)
		add_child(guardian)
		_guardians.append(guardian)

func _build_dialog() -> void:
	_notice = AcceptDialog.new()
	_notice.title = area_name
	_notice.dialog_text = "Les enfants jouent sur les équipements de la promenade. Les parents restent à proximité."
	add_child(_notice)


func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var nearby := player != null and player.global_position.distance_to(global_position) <= active_distance
	for actor in _children:
		var child_node := actor.get("node") as Node3D
		if is_instance_valid(child_node):
			child_node.visible = nearby
	for guardian in _guardians:
		if is_instance_valid(guardian):
			guardian.visible = nearby
	if not nearby:
		return
	_phase += delta
	for guardian_index in range(_guardians.size()):
		var guardian := _guardians[guardian_index]
		if not is_instance_valid(guardian):
			continue
		guardian.rotation.y = (0.38 if guardian_index == 0 else -0.38) + sin(_phase * 0.65 + float(guardian_index)) * 0.12
		var talking_arm := guardian.get_node_or_null("BrasD") as Node3D
		if talking_arm != null:
			talking_arm.rotation.x = sin(_phase * 1.8 + float(guardian_index)) * 0.16
	for actor in _children:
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
		if direction.length() < 0.22:
			actor["target"] = (target_index + 1) % route.size()
			actor["pause"] = 0.35 + float(target_index % 3) * 0.25
		else:
			var step := direction.normalized() * float(actor.get("speed", 1.2)) * delta
			node.position += step
			node.rotation.y = atan2(direction.x, direction.z)
	for index in range(_guardians.size()):
		var head := _guardians[index].get_node_or_null("Visage") as Node3D
		if head != null:
			head.rotation.y = sin(_phase * 0.35 + float(index)) * 0.22


func get_interaction_prompt() -> String:
	return "E : observer " + area_name.to_lower()


func interact(_player: Node) -> void:
	if is_instance_valid(_notice):
		_notice.popup_centered()
