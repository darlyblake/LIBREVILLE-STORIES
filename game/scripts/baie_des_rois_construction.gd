extends Node3D
## Équipe de chantier légère attachée à l'emprise réelle du complexe Nord V01.
## Les ouvriers utilisent les personnages civils et leurs profils de locomotion.

const NPC_SCENE: PackedScene = preload("res://game/scenes/npc_character.tscn")
const RESIDENT_POOL = preload("res://game/scripts/baie_des_rois_resident_pool.gd")
const WORKER_MODEL_PATH := "res://assets/models/characters/workers/construction-worker-rigged.glb"
const MATERIAL_ENHANCER: Script = preload("res://game/scripts/baie_des_rois_material_enhancer.gd")

@export var active_distance := 100.0
@export var load_generated_equipment := true

var site_bounds := AABB()
var site_name := "Complexe Baie des Rois Nord"
var _workers: Array[Dictionary] = []
var _dialog: AcceptDialog
var _excavator_cabin: Node3D
var _excavator_boom: Node3D
var _excavator_stick: Node3D
var _elapsed := 0.0


func configure(bounds_value: AABB, site_name_value: String = "Complexe Baie des Rois Nord") -> void:
	site_bounds = bounds_value
	site_name = site_name_value


func _ready() -> void:
	add_to_group("world_interactables")
	_build_interaction_area()
	_spawn_equipment()
	_spawn_workers()
	_build_dialog()


func _build_interaction_area() -> void:
	var center := site_bounds.get_center()
	var area := Area3D.new()
	area.name = "ConstructionInteractionArea"
	area.collision_layer = 1
	area.collision_mask = 0
	area.position = Vector3(center.x, site_bounds.position.y + 1.0, site_bounds.position.z - site_bounds.size.z * 0.5 - 2.5)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.2, 1.8, 1.0)
	collision.shape = shape
	area.add_child(collision)
	add_child(area)


func _spawn_equipment() -> void:
	if not load_generated_equipment:
		return
	var equipment_root := Node3D.new()
	equipment_root.name = "Equipements_Chantier"
	add_child(equipment_root)
	var layout := [
		{"path": "res://assets/models/baie_des_rois/construction/bulldozer.glb", "name": "Bulldozer", "animation": ["push", "work", "drive"], "span": 5.8, "x": -0.30, "z": -0.28},
		{"path": "res://assets/models/baie_des_rois/construction/dump-truck.glb", "name": "Camion_Benne", "animation": ["tip", "dump", "work"], "span": 7.2, "x": 0.30, "z": -0.28},
		{"path": "res://assets/models/baie_des_rois/construction/mixer-truck.glb", "name": "Camion_Toupie", "animation": ["mix", "pour", "work"], "span": 7.0, "x": -0.30, "z": 0.30},
		{"path": "res://assets/models/baie_des_rois/construction/cement-mixer.glb", "name": "Betonniere", "animation": ["mix", "work"], "span": 2.4, "x": 0.12, "z": 0.38},
		{"path": "res://assets/models/baie_des_rois/construction/portable-toilet.glb", "name": "Sanitaire_Chantier", "animation": [], "span": 1.35, "x": 0.42, "z": 0.34}
	]
	var center := site_bounds.get_center()
	var ground_y := site_bounds.position.y + 0.10
	var site_fit_span := clampf(minf(site_bounds.size.x, site_bounds.size.z) * 0.30, 1.2, 8.0)
	for item in layout:
		var path := str(item.path)
		if not ResourceLoader.exists(path):
			push_warning("Chantier : modèle manquant " + path)
			continue
		var packed := load(path) as PackedScene
		if packed == null:
			continue
		var model := packed.instantiate() as Node3D
		if model == null:
			continue
		model.name = str(item.name)
		MATERIAL_ENHANCER.apply(model)
		var bounds := _model_bounds(model)
		if bounds.size == Vector3.ZERO:
			model.queue_free()
			continue
		var source_span := maxf(bounds.size.x, bounds.size.z)
		var target_span := minf(float(item.get("span", 4.0)), site_fit_span)
		var scale_factor := clampf(target_span / maxf(source_span, 0.01), 0.05, 2.0)
		model.scale = Vector3.ONE * scale_factor
		var local_x := center.x + site_bounds.size.x * float(item.x)
		var local_z := center.z + site_bounds.size.z * float(item.z)
		model.position = Vector3(
			local_x - bounds.get_center().x * scale_factor,
			ground_y - bounds.position.y * scale_factor,
			local_z - bounds.get_center().z * scale_factor
		)
		equipment_root.add_child(model)
		_play_animation_matching(model, item.animation)
	print("Chantier | équipements 3D importés : ", equipment_root.get_child_count())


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


func _play_animation_matching(root: Node, preferred_tokens: Array) -> void:
	var player := _find_animation_player(root)
	if player == null:
		return
	var clips := player.get_animation_list()
	for token_value in preferred_tokens:
		var token := str(token_value).to_lower()
		for clip in clips:
			if str(clip).to_lower().contains(token):
				player.play(clip)
				return
	if not clips.is_empty():
		player.play(clips[0])


func _spawn_workers() -> void:
	var center := site_bounds.get_center()
	var ground_y := site_bounds.position.y + 0.16
	var half_x := site_bounds.size.x * 0.5 + 2.4
	var half_z := site_bounds.size.z * 0.5 + 2.4
	var route: Array[Vector3] = [
		Vector3(center.x - half_x, ground_y, center.z - half_z),
		Vector3(center.x + half_x, ground_y, center.z - half_z),
		Vector3(center.x + half_x, ground_y, center.z + half_z),
		Vector3(center.x - half_x, ground_y, center.z + half_z)
	]
	var residents: Array[Dictionary] = RESIDENT_POOL.select_residents(
		self, 20, 60, ["maçon", "menuisier", "électricien bâtiment", "plombier", "architecte", "conducteur", "opérateur", "operateur"], 4
	)
	for index in range(4):
		var resident: Dictionary
		if index < residents.size():
			resident = residents[index]
		else:
			var gender := "homme" if index != 1 else "femme"
			resident = {
				"id": "baie_worker_%02d" % (index + 1),
				"age_years": [27, 34, 46, 32][index],
				"gender": gender,
				"appearance": {
					"seed": 7200 + index * 113,
					"skin_tone": ["brun_fonce", "ebene", "brun_moyen", "brun"][index],
					"hair_color": "noir",
					"hair_style": ["coupe_courte", "tresses", "rasé", "coupe_courte"][index],
					"face_shape": ["ovale", "carre", "rond", "ovale"][index],
					"body_type": ["athletique", "moyen", "fort", "moyen"][index],
					"height_cm": [176, 164, 171, 174][index],
					"outfit_palette": [7, 3, 9, 5][index],
					"gender_presentation": gender
				}
			}
		var worker := _create_worker_actor(resident)
		if worker == null:
			continue
		RESIDENT_POOL.mark_actor(worker)
		var worker_route: Array[Vector3] = route.duplicate()
		var worker_position := route[index]
		var is_driver := index == 3 and is_instance_valid(_excavator_cabin)
		if is_driver:
			worker_position = to_local(_excavator_cabin.to_global(Vector3(0.20, 0.40, 0.0)))
			worker_route = [worker_position, worker_position, worker_position, worker_position]
			worker.scale = Vector3.ONE * 0.62
			worker.global_rotation = _excavator_cabin.global_rotation
		worker.name = ["Macon_Chantier", "Peintre_Chantier", "Chef_Chantier", "Conducteur_Engin"][index]
		worker.position = worker_position
		add_child(worker)
		if not bool(worker.get_meta("rigged_worker_model", false)):
			_add_safety_gear(worker, index)
		_workers.append({
			"node": worker,
			"route": worker_route,
			"target": (index + 1) % worker_route.size(),
			"speed": 0.0 if is_driver else 0.85 + float(index) * 0.18,
			"pause": float(index) * 1.4,
			"task_phase": float(index) * 1.7,
			"is_driver": is_driver
		})

func _create_worker_actor(resident: Dictionary) -> Node3D:
	if ResourceLoader.exists(WORKER_MODEL_PATH):
		var packed := load(WORKER_MODEL_PATH) as PackedScene
		if packed != null:
			var model := packed.instantiate() as Node3D
			if model != null:
				var actor := Node3D.new()
				actor.name = "Ouvrier_Rigge"
				actor.add_child(model)
				MATERIAL_ENHANCER.apply(model)
				var bounds := _model_bounds(model)
				if bounds.size.y > 0.01:
					var factor := clampf(1.72 / bounds.size.y, 0.05, 4.0)
					model.scale = Vector3.ONE * factor
					model.position.y = -bounds.position.y * factor
				actor.set_meta("rigged_worker_model", true)
				var animation_player := _find_animation_player(model)
				if animation_player != null:
					actor.set_meta("worker_animation_player", animation_player)
					_play_animation_matching(model, ["idle", "standing", "work"])
				return actor
	var fallback := NPC_SCENE.instantiate() as Node3D
	if fallback != null:
		fallback.call("configure", resident)
		fallback.set_meta("rigged_worker_model", false)
	return fallback


func _play_worker_animation(worker: Node3D, moving: bool) -> void:
	if not bool(worker.get_meta("rigged_worker_model", false)):
		return
	var player := worker.get_meta("worker_animation_player", null) as AnimationPlayer
	if player == null:
		return
	var tokens := ["walk", "walking", "move"] if moving else ["work", "idle", "standing"]
	for token in tokens:
		for clip in player.get_animation_list():
			if str(clip).to_lower().contains(token):
				if player.current_animation != clip:
					player.play(clip)
				return


func _add_safety_gear(worker: Node3D, index: int) -> void:
	var helmet := MeshInstance3D.new()
	helmet.name = "Casque_Chantier"
	var helmet_mesh := SphereMesh.new()
	helmet_mesh.radius = 0.23
	helmet_mesh.height = 0.16
	helmet.mesh = helmet_mesh
	helmet.scale = Vector3(1.0, 0.42, 1.0)
	var helmet_material := StandardMaterial3D.new()
	helmet_material.albedo_color = Color("#f0b323") if index % 2 == 0 else Color("#e9e6dc")
	helmet_material.roughness = 0.48
	helmet.material_override = helmet_material
	helmet.position = Vector3(0, 1.97, 0)
	worker.add_child(helmet)

	var vest := MeshInstance3D.new()
	vest.name = "Gilet_Haute_Visibilite"
	var vest_mesh := BoxMesh.new()
	vest_mesh.size = Vector3(0.52, 0.50, 0.32)
	vest.mesh = vest_mesh
	var vest_material := StandardMaterial3D.new()
	vest_material.albedo_color = Color("#e77b19") if index % 2 == 0 else Color("#d5bd26")
	vest_material.roughness = 0.82
	vest.material_override = vest_material
	vest.position = Vector3(0, 1.04, -0.02)
	worker.add_child(vest)


	var right_arm := worker.get_node_or_null("BrasD") as Node3D
	if right_arm != null:
		var tool_material := StandardMaterial3D.new()
		tool_material.albedo_color = Color("#7a4a24")
		tool_material.roughness = 0.78
		var metal_material := StandardMaterial3D.new()
		metal_material.albedo_color = Color("#aeb4b8")
		metal_material.metallic = 0.62
		metal_material.roughness = 0.38
		if index == 0:
			var handle := MeshInstance3D.new()
			handle.name = "Truelle_Manche"
			var handle_mesh := BoxMesh.new()
			handle_mesh.size = Vector3(0.045, 0.30, 0.045)
			handle.mesh = handle_mesh
			handle.material_override = tool_material
			handle.position = Vector3(0.0, -0.31, 0.04)
			right_arm.add_child(handle)
			var blade := MeshInstance3D.new()
			blade.name = "Truelle_Lame"
			var blade_mesh := BoxMesh.new()
			blade_mesh.size = Vector3(0.18, 0.075, 0.11)
			blade.mesh = blade_mesh
			blade.material_override = metal_material
			blade.position = Vector3(0.0, -0.47, 0.04)
			right_arm.add_child(blade)
		elif index == 1:
			var handle := MeshInstance3D.new()
			handle.name = "Rouleau_Poignee"
			var handle_mesh := BoxMesh.new()
			handle_mesh.size = Vector3(0.045, 0.34, 0.045)
			handle.mesh = handle_mesh
			handle.material_override = tool_material
			handle.position = Vector3(0.0, -0.31, 0.04)
			right_arm.add_child(handle)
			var roller := MeshInstance3D.new()
			roller.name = "Rouleau_Peinture"
			var roller_mesh := CylinderMesh.new()
			roller_mesh.top_radius = 0.10
			roller_mesh.bottom_radius = 0.10
			roller_mesh.height = 0.22
			roller.mesh = roller_mesh
			var roller_material := StandardMaterial3D.new()
			roller_material.albedo_color = Color("#e9e5dc")
			roller.material_override = roller_material
			roller.rotation.z = PI * 0.5
			roller.position = Vector3(0.0, -0.48, 0.04)
			right_arm.add_child(roller)
		elif index == 2:
			var clipboard := MeshInstance3D.new()
			clipboard.name = "Plan_Chantier"
			var clipboard_mesh := BoxMesh.new()
			clipboard_mesh.size = Vector3(0.25, 0.34, 0.035)
			clipboard.mesh = clipboard_mesh
			clipboard.material_override = metal_material
			clipboard.position = Vector3(0.0, -0.35, 0.08)
			right_arm.add_child(clipboard)


func _build_dialog() -> void:
	_dialog = AcceptDialog.new()
	_dialog.title = site_name
	_dialog.dialog_text = "Les équipes poursuivent les travaux. Respecte les barrières et les zones interdites."
	add_child(_dialog)


func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var nearby := player != null and player.global_position.distance_to(global_position) <= active_distance
	for actor in _workers:
		var worker_node := actor.get("node") as Node3D
		if is_instance_valid(worker_node):
			worker_node.visible = nearby
	var equipment := get_node_or_null("Equipements_Chantier") as Node3D
	if equipment != null:
		equipment.visible = nearby
	if not nearby:
		return
	_elapsed += delta
	if is_instance_valid(_excavator_boom):
		_excavator_boom.rotation.z = sin(_elapsed * 0.24) * 0.10
	if is_instance_valid(_excavator_stick):
		_excavator_stick.rotation.z = sin(_elapsed * 0.31 + 1.1) * 0.16
	for actor in _workers:
		var worker := actor.get("node") as Node3D
		if not is_instance_valid(worker):
			continue
		var pause := float(actor.get("pause", 0.0))
		if pause > 0.0:
			actor["pause"] = maxf(0.0, pause - delta)
			_play_worker_animation(worker, false)
			var arm := worker.get_node_or_null("BrasD") as Node3D
			if arm != null:
				arm.rotation.x = -0.25 + sin(_elapsed * 5.0 + float(actor.get("task_phase", 0.0))) * 0.32
			continue
		var route: Array = actor.get("route", [])
		if route.is_empty():
			continue
		var target_index := int(actor.get("target", 0))
		var target: Vector3 = route[target_index]
		var direction := target - worker.position
		direction.y = 0.0
		if direction.length() < 0.30:
			actor["target"] = (target_index + 1) % route.size()
			actor["pause"] = 1.2 + float(target_index % 2) * 0.8
		else:
			worker.position += direction.normalized() * float(actor.get("speed", 1.0)) * delta
			worker.rotation.y = atan2(direction.x, direction.z)
			_play_worker_animation(worker, true)


func get_interaction_prompt() -> String:
	return "E : consulter le chantier"


func interact(_player: Node) -> void:
	if is_instance_valid(_dialog):
		_dialog.popup_centered()
