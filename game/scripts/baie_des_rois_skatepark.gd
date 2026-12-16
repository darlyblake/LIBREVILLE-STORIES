extends Node3D
## Animation légère du skatepark déjà présent dans le GLB V01.
## Les skateurs suivent des trajectoires contenues dans les limites réelles du mesh.

const NPC_SCENE: PackedScene = preload("res://game/scenes/npc_character.tscn")
const RESIDENT_POOL = preload("res://game/scripts/baie_des_rois_resident_pool.gd")
const SKATER_MODEL_PATH := "res://assets/models/baie_des_rois/skatepark/skateboarding.glb"
const MATERIAL_ENHANCER: Script = preload("res://game/scripts/baie_des_rois_material_enhancer.gd")

@export var active_distance := 90.0
var park_bounds := AABB()
var _skaters: Array[Dictionary] = []
var _phase := 0.0

func configure(bounds_value: AABB) -> void:
	park_bounds = bounds_value

func _ready() -> void:
	name = "SkateparkGameplay"
	add_to_group("world_interactables")
	_spawn_skate_modules()
	_spawn_skaters()

func _spawn_skaters() -> void:
	var center := park_bounds.get_center()
	var floor_y := park_bounds.position.y + 0.30
	var half_x := maxf(3.0, park_bounds.size.x * 0.27)
	var half_z := maxf(3.0, park_bounds.size.z * 0.27)
	var residents := RESIDENT_POOL.select_residents(self, 14, 28, [], 2)
	for index in range(2):
		var resident: Dictionary
		if index < residents.size():
			resident = residents[index]
		else:
			var gender := "homme" if index != 1 else "femme"
			resident = {
				"id": "baie_skater_%02d" % index,
				"age_years": 16 + index * 3,
				"gender": gender,
				"appearance": {
					"seed": 7700 + index * 47,
					"skin_tone": ["brun_fonce", "ebene", "brun_moyen"][index],
					"hair_color": "noir",
					"hair_style": ["locks", "tresses", "coupe_courte"][index],
					"face_shape": "ovale",
					"body_type": "athletique",
					"height_cm": 165 + index * 4,
					"outfit_palette": [1, 6, 8][index],
					"gender_presentation": gender
				}
			}
		var actor := _create_skater_actor(resident)
		if actor == null:
			continue
		if actor.has_method("configure"):
			actor.call("configure", resident)
		RESIDENT_POOL.mark_actor(actor)
		actor.name = "Skateur_%02d" % (index + 1)
		actor.position = center + Vector3(-half_x + float(index) * half_x, floor_y, -half_z + float(index % 2) * half_z)
		add_child(actor)
		if not _contains_board_mesh(actor):
			var board := _make_board()
			board.name = "Skateboard"
			actor.add_child(board)
		_skaters.append({
			"node": actor,
			"center": center,
			"radius_x": half_x * (0.72 if index == 1 else 1.0),
			"radius_z": half_z * (0.72 if index == 2 else 1.0),
			"speed": 0.8 + float(index) * 0.22,
			"phase": float(index) * 2.1,
			"jump_phase": float(index) * 2.4
		})

func _create_skater_actor(resident: Dictionary) -> Node3D:
	if ResourceLoader.exists(SKATER_MODEL_PATH):
		var packed := load(SKATER_MODEL_PATH) as PackedScene
		if packed != null:
			var model := packed.instantiate() as Node3D
			if model != null:
				var actor := Node3D.new()
				actor.name = "Skateur_Rigge"
				actor.add_child(model)
				MATERIAL_ENHANCER.apply(model)
				var bounds := _model_bounds(model)
				if bounds.size.y > 0.01:
					var factor := clampf(1.68 / bounds.size.y, 0.05, 4.0)
					model.scale = Vector3.ONE * factor
					model.position.y = -bounds.position.y * factor
				var animation_player := _find_animation_player(model)
				if animation_player != null:
					actor.set_meta("skater_animation_player", animation_player)
					_play_skate_animation(actor)
				return actor
	var fallback := NPC_SCENE.instantiate() as Node3D
	if fallback != null:
		fallback.call("configure", resident)
	return fallback


func _model_bounds(root: Node3D) -> AABB:
	var combined := AABB()
	var has_bounds := false
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		for child in current.get_children():
			pending.append(child)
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


func _find_animation_player(root: Node) -> AnimationPlayer:
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is AnimationPlayer:
			return current as AnimationPlayer
		for child in current.get_children():
			pending.append(child)
	return null


func _play_skate_animation(actor: Node3D) -> void:
	var player := actor.get_meta("skater_animation_player", null) as AnimationPlayer
	if player == null:
		return
	for token in ["skate", "ride", "push", "board", "loop"]:
		for clip in player.get_animation_list():
			if str(clip).to_lower().contains(token):
				player.play(clip)
				return
	if not player.get_animation_list().is_empty():
		player.play(player.get_animation_list()[0])


func _contains_board_mesh(root: Node) -> bool:
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if str(current.name).to_lower().contains("board") or str(current.name).to_lower().contains("skateboard"):
			return true
		for child in current.get_children():
			pending.append(child)
	return false


func _spawn_skate_modules() -> void:
	# Les modules importés ne sont ajoutés que si le groupe V01 ne contient
	# pas déjà de rampes/rails nommés : pas de doublon sur la géométrie existante.
	var has_existing_modules := false
	var pending: Array[Node] = [get_parent()]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		var clue := str(current.name).to_lower()
		if clue.contains("ramp") or clue.contains("rail") or clue.contains("funbox") or clue.contains("spine"):
			has_existing_modules = true
			break
		for child in current.get_children():
			pending.append(child)
	if has_existing_modules:
		return
	var modules := [
		{"path": "res://assets/models/baie_des_rois/skatepark/skate-quarter-pipe.glb", "name": "QuarterPipe", "x": -0.42, "z": 0.0},
		{"path": "res://assets/models/baie_des_rois/skatepark/skate-funbox.glb", "name": "Funbox", "x": 0.30, "z": 0.0},
		{"path": "res://assets/models/baie_des_rois/skatepark/skate-spine-ramp.glb", "name": "SpineRamp", "x": 0.0, "z": 0.38},
		{"path": "res://assets/models/baie_des_rois/skatepark/flat-grind-rail.glb", "name": "GrindRail", "x": 0.0, "z": -0.38}
	]
	var center := park_bounds.get_center()
	var target_span := clampf(minf(park_bounds.size.x, park_bounds.size.z) * 0.20, 1.5, 4.5)
	for item in modules:
		var path := str(item.path)
		if not ResourceLoader.exists(path):
			continue
		var packed := load(path) as PackedScene
		if packed == null:
			continue
		var model := packed.instantiate() as Node3D
		if model == null:
			continue
		MATERIAL_ENHANCER.apply(model)
		var bounds := _model_bounds(model)
		if bounds.size == Vector3.ZERO:
			model.queue_free()
			continue
		var scale_factor := clampf(target_span / maxf(bounds.size.x, bounds.size.z), 0.05, 2.0)
		model.scale = Vector3.ONE * scale_factor
		model.position = Vector3(
			center.x + park_bounds.size.x * float(item.x) - bounds.get_center().x * scale_factor,
			park_bounds.position.y + 0.02 - bounds.position.y * scale_factor,
			center.z + park_bounds.size.z * float(item.z) - bounds.get_center().z * scale_factor
		)
		model.name = str(item.name)
		add_child(model)


func _make_board() -> Node3D:
	var board := Node3D.new()
	board.position = Vector3(0.0, 0.075, 0.0)
	var deck := MeshInstance3D.new()
	var deck_mesh := BoxMesh.new()
	deck_mesh.size = Vector3(0.76, 0.075, 0.23)
	deck.mesh = deck_mesh
	var deck_mat := StandardMaterial3D.new()
	deck_mat.albedo_color = Color("#d69b45")
	deck_mat.roughness = 0.72
	deck.material_override = deck_mat
	board.add_child(deck)
	for x in [-0.25, 0.25]:
		for z in [-0.12, 0.12]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := SphereMesh.new()
			wheel_mesh.radius = 0.045
			wheel_mesh.height = 0.09
			wheel.mesh = wheel_mesh
			wheel.position = Vector3(x, -0.06, z)
			var wheel_mat := StandardMaterial3D.new()
			wheel_mat.albedo_color = Color("#242424")
			wheel_mat.roughness = 0.9
			wheel.material_override = wheel_mat
			board.add_child(wheel)
	return board

func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var nearby := player != null and player.global_position.distance_to(global_position) <= active_distance
	for item in _skaters:
		var actor := item.get("node") as Node3D
		if is_instance_valid(actor):
			actor.visible = nearby
	if not nearby:
		return
	_phase += delta
	for item in _skaters:
		var actor := item.get("node") as Node3D
		if not is_instance_valid(actor):
			continue
		var t := _phase * float(item.speed) + float(item.phase)
		var center: Vector3 = item.center
		var x := cos(t) * float(item.radius_x)
		var z := sin(t * 0.72) * float(item.radius_z)
		var jump := pow(maxf(0.0, sin(t * 2.1 + float(item.jump_phase))), 8.0) * 0.34
		actor.position = Vector3(center.x + x, park_bounds.position.y + 0.30 + jump, center.z + z)
		var direction := Vector3(-sin(t), 0.0, cos(t * 0.72) * 0.72).normalized()
		actor.rotation.y = atan2(direction.x, direction.z)
		var board := actor.get_node_or_null("Skateboard") as Node3D
		if board != null:
			board.rotation.z = sin(t * 2.1) * 0.035
			board.rotation.x = -jump * 0.08

func get_interaction_prompt() -> String:
	return "E : observer les skateurs"

func interact(_player: Node) -> void:
	var notice := AcceptDialog.new()
	notice.title = "Skatepark de la Baie des Rois"
	notice.dialog_text = "Les jeunes utilisent les modules, les rampes et les rails du skatepark."
	add_child(notice)
	notice.popup_centered()
