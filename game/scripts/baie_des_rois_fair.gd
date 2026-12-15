extends Node3D
## Anime les stands et visiteurs de l'espace événementiel déjà présent dans le GLB.

const NPC_SCENE: PackedScene = preload("res://game/scenes/npc_character.tscn")
const RESIDENT_POOL = preload("res://game/scripts/baie_des_rois_resident_pool.gd")

@export var active_distance := 160.0
var fair_bounds := AABB()
var _vendors: Array[Node3D] = []
var _visitors: Array[Dictionary] = []
var _phase := 0.0

func configure(bounds_value: AABB) -> void:
	fair_bounds = bounds_value

func _ready() -> void:
	name = "FairgroundGameplay"
	add_to_group("world_interactables")
	_spawn_vendors()
	_spawn_visitors()

func _vendor_resident(index: int, residents: Array[Dictionary]) -> Dictionary:
	if index < residents.size():
		return residents[index]
	var gender := "femme" if index % 2 == 0 else "homme"
	return {
		"id": "baie_foire_vendor_%02d" % (index + 1),
		"age_years": 28 + index * 7,
		"gender": gender,
		"appearance": {
			"seed": 9300 + index * 59,
			"skin_tone": ["brun_fonce", "ebene", "brun_moyen"][index],
			"hair_color": "noir",
			"hair_style": ["tresses", "coupe_courte", "afro"][index],
			"face_shape": "ovale",
			"body_type": "moyen",
			"height_cm": 160 + index * 5,
			"outfit_palette": [2, 5, 8][index],
			"gender_presentation": gender
		}
	}

func _spawn_vendors() -> void:
	var center := fair_bounds.get_center()
	var floor_y := fair_bounds.position.y + 0.16
	var residents: Array[Dictionary] = RESIDENT_POOL.select_residents(self, 24, 60, ["commerçant", "vendeur", "restaurateur", "artisan"], 3)
	var long_axis_x := fair_bounds.size.x >= fair_bounds.size.z
	var half_length := maxf(1.5, (fair_bounds.size.x if long_axis_x else fair_bounds.size.z) * 0.28)
	for index in range(3):
		var vendor := NPC_SCENE.instantiate() as Node3D
		if vendor == null:
			continue
		vendor.call("configure", _vendor_resident(index, residents))
		RESIDENT_POOL.mark_actor(vendor)
		vendor.name = "Vendeur_Foire_%02d" % (index + 1)
		var along := (float(index) - 1.0) * half_length
		vendor.position = Vector3(center.x + (along if long_axis_x else 0.0), floor_y, center.z + (along if not long_axis_x else 0.0))
		add_child(vendor)
		_vendors.append(vendor)

func _spawn_visitors() -> void:
	var center := fair_bounds.get_center()
	var floor_y := fair_bounds.position.y + 0.16
	var residents: Array[Dictionary] = RESIDENT_POOL.select_residents(self, 16, 55, [], 2)
	var long_axis_x := fair_bounds.size.x >= fair_bounds.size.z
	var half_length := maxf(1.2, (fair_bounds.size.x if long_axis_x else fair_bounds.size.z) * 0.24)
	for index in range(2):
		var gender := "femme" if index == 0 else "homme"
		var resident: Dictionary
		if index < residents.size():
			resident = residents[index]
		else:
			resident = {
				"id": "baie_foire_visiteur_%02d" % (index + 1),
				"age_years": 22 + index * 13,
				"gender": gender,
				"appearance": {"seed": 9500 + index * 73, "skin_tone": "brun_moyen" if index == 0 else "ebene", "hair_color": "noir", "hair_style": "locks" if index == 0 else "coupe_courte", "face_shape": "ovale", "body_type": "moyen", "height_cm": 166 + index * 7, "outfit_palette": 3 + index * 3, "gender_presentation": gender}
			}
		var visitor := NPC_SCENE.instantiate() as Node3D
		if visitor == null:
			continue
		visitor.call("configure", resident)
		RESIDENT_POOL.mark_actor(visitor)
		visitor.name = "Visiteur_Foire_%02d" % (index + 1)
		var start := Vector3(center.x, floor_y, center.z + (float(index) - 0.5) * minf(2.0, fair_bounds.size.z * 0.12))
		visitor.position = start
		add_child(visitor)
		var route: Array[Vector3] = []
		for stall_index in range(3):
			var along := (float(stall_index) - 1.0) * half_length
			route.append(Vector3(center.x + (along if long_axis_x else 0.0), floor_y, center.z + (along if not long_axis_x else 0.0) + (0.8 if index == 0 else -0.8)))
		_visitors.append({"node": visitor, "route": route, "target": (index + 1) % route.size(), "speed": 0.62 + float(index) * 0.12, "pause": float(index) * 0.6})

func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var nearby := player != null and player.global_position.distance_to(global_position) <= active_distance
	for vendor in _vendors:
		if is_instance_valid(vendor):
			vendor.visible = nearby
	for item in _visitors:
		var visitor := item.get("node") as Node3D
		if is_instance_valid(visitor):
			visitor.visible = nearby
	if not nearby:
		return
	_phase += delta
	for index in range(_vendors.size()):
		var vendor := _vendors[index]
		if not is_instance_valid(vendor):
			continue
		vendor.rotation.y = sin(_phase * 0.38 + float(index)) * 0.12
		var arm := vendor.get_node_or_null("BrasD") as Node3D
		if arm != null:
			arm.rotation.x = -0.20 + sin(_phase * 1.7 + float(index)) * 0.25
	for item in _visitors:
		var visitor := item.get("node") as Node3D
		if not is_instance_valid(visitor):
			continue
		var pause := float(item.get("pause", 0.0))
		if pause > 0.0:
			item["pause"] = maxf(0.0, pause - delta)
			continue
		var route: Array = item.get("route", [])
		if route.is_empty():
			continue
		var target_index := int(item.get("target", 0))
		var target: Vector3 = route[target_index]
		var direction := target - visitor.position
		direction.y = 0.0
		if direction.length() < 0.22:
			item["target"] = (target_index + 1) % route.size()
			item["pause"] = 1.0 + float(target_index % 2) * 0.8
		else:
			visitor.position += direction.normalized() * float(item.get("speed", 0.7)) * delta
			visitor.rotation.y = atan2(direction.x, direction.z)

func get_interaction_prompt() -> String:
	return "E : visiter les stands événementiels"

func interact(_player: Node) -> void:
	var notice := AcceptDialog.new()
	notice.title = "Espace événementiel"
	notice.dialog_text = "Les commerçants tiennent les stands et les visiteurs circulent entre les échoppes."
	add_child(notice)
	notice.popup_centered()
