extends Node3D
## Animation de l'amphithéâtre et des espaces de représentation déjà modélisés.

const NPC_SCENE: PackedScene = preload("res://game/scenes/npc_character.tscn")
const RESIDENT_POOL = preload("res://game/scripts/baie_des_rois_resident_pool.gd")

@export var active_distance := 170.0
var venue_bounds := AABB()
var _performers: Array[Node3D] = []
var _spectators: Array[Node3D] = []
var _phase := 0.0

func configure(bounds_value: AABB) -> void:
	venue_bounds = bounds_value

func _ready() -> void:
	name = "PerformanceGameplay"
	add_to_group("world_interactables")
	_spawn_cast()

func _spawn_cast() -> void:
	var center := venue_bounds.get_center()
	var floor_y := venue_bounds.position.y + 0.18
	var performer_data := RESIDENT_POOL.select_residents(self, 20, 45, ["musicien", "artiste", "danseur"], 2)
	for index in range(2):
		var resident: Dictionary
		if index < performer_data.size():
			resident = performer_data[index]
		else:
			var gender := "homme" if index == 0 else "femme"
			resident = {
				"id": "baie_scene_artiste_%02d" % index,
				"age_years": 27 + index * 5,
				"gender": gender,
				"appearance": {"seed": 8300 + index * 71, "skin_tone": "brun_fonce" if index == 0 else "ebene", "hair_color": "noir", "hair_style": "coupe_courte" if index == 0 else "tresses", "face_shape": "ovale", "body_type": "athletique", "height_cm": 174 if index == 0 else 166, "outfit_palette": 1 + index * 4, "gender_presentation": gender}
			}
		var actor := _create_actor(resident, "Artiste_Scene_%02d" % (index + 1))
		if actor != null:
			actor.position = Vector3(center.x + (float(index) - 0.5) * minf(2.8, venue_bounds.size.x * 0.18), floor_y, center.z - venue_bounds.size.z * 0.18)
			_performers.append(actor)
	var audience_data := RESIDENT_POOL.select_residents(self, 16, 70, [], 4)
	for index in range(4):
		var resident: Dictionary
		if index < audience_data.size():
			resident = audience_data[index]
		else:
			var gender := "femme" if index % 2 == 0 else "homme"
			resident = {"id": "baie_scene_public_%02d" % index, "age_years": 22 + index * 8, "gender": gender, "appearance": {"seed": 8500 + index * 43, "skin_tone": ["brun", "ebene", "brun_fonce", "brun_moyen"][index], "hair_color": "noir", "hair_style": ["afro", "tresses", "coupe_courte", "locks"][index], "face_shape": "ovale", "body_type": "moyen", "height_cm": 160 + index * 4, "outfit_palette": index * 2, "gender_presentation": gender}}
		var spectator := _create_actor(resident, "Spectateur_%02d" % (index + 1))
		if spectator != null:
			spectator.position = Vector3(center.x + (float(index) - 1.5) * minf(2.2, venue_bounds.size.x * 0.15), floor_y, center.z + venue_bounds.size.z * 0.18 + float(index % 2) * 0.5)
			_spectators.append(spectator)

func _create_actor(resident: Dictionary, actor_name: String) -> Node3D:
	var actor := NPC_SCENE.instantiate() as Node3D
	if actor == null:
		return null
	actor.call("configure", resident)
	RESIDENT_POOL.mark_actor(actor)
	actor.name = actor_name
	add_child(actor)
	return actor

func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var nearby := player != null and player.global_position.distance_to(global_position) <= active_distance
	for actor in _performers:
		if is_instance_valid(actor):
			actor.visible = nearby
	for actor in _spectators:
		if is_instance_valid(actor):
			actor.visible = nearby
	if not nearby:
		return
	_phase += delta
	for index in range(_performers.size()):
		var actor := _performers[index]
		if not is_instance_valid(actor):
			continue
		var arm_left := actor.get_node_or_null("BrasG") as Node3D
		var arm_right := actor.get_node_or_null("BrasD") as Node3D
		var head := actor.get_node_or_null("Visage") as Node3D
		var wave := sin(_phase * (2.0 + float(index) * 0.25) + float(index))
		if arm_left != null:
			arm_left.rotation.x = -0.55 + wave * 0.48
		if arm_right != null:
			arm_right.rotation.x = 0.35 - wave * 0.52
		if head != null:
			head.rotation.y = sin(_phase * 0.55 + float(index)) * 0.2
	for index in range(_spectators.size()):
		var actor := _spectators[index]
		if not is_instance_valid(actor):
			continue
			var head := actor.get_node_or_null("Visage") as Node3D
			if head != null:
				head.rotation.y = sin(_phase * 0.4 + float(index)) * 0.18
			var arm := actor.get_node_or_null("BrasD") as Node3D
			if arm != null:
				arm.rotation.x = -0.25 if int(_phase * 0.7 + float(index)) % 5 == 0 else 0.04

func get_interaction_prompt() -> String:
	return "E : assister à la représentation"

func interact(_player: Node) -> void:
	var notice := AcceptDialog.new()
	notice.title = "Scène de la Baie des Rois"
	notice.dialog_text = "Une représentation est en cours sur la scène de l'amphithéâtre."
	add_child(notice)
	notice.popup_centered()
