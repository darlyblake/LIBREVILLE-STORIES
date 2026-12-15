extends Node3D
## Activité cycliste sur le pumptrack déjà présent dans le GLB V01.

const NPC_SCENE: PackedScene = preload("res://game/scenes/npc_character.tscn")
const RESIDENT_POOL = preload("res://game/scripts/baie_des_rois_resident_pool.gd")

@export var active_distance := 170.0
var track_bounds := AABB()
var _riders: Array[Dictionary] = []
var _phase := 0.0

func configure(bounds_value: AABB) -> void:
	track_bounds = bounds_value

func _ready() -> void:
	name = "PumptrackGameplay"
	add_to_group("world_interactables")
	_spawn_riders()

func _spawn_riders() -> void:
	var center := track_bounds.get_center()
	var floor_y := track_bounds.position.y + 0.34
	var radius_x := maxf(2.5, track_bounds.size.x * 0.30)
	var radius_z := maxf(2.5, track_bounds.size.z * 0.30)
	var residents: Array[Dictionary] = RESIDENT_POOL.select_residents(self, 13, 32, [], 2)
	for index in range(2):
		var resident: Dictionary
		if index < residents.size():
			resident = residents[index]
		else:
			var gender := "homme" if index == 0 else "femme"
			resident = {
				"id": "baie_pumptrack_rider_%02d" % (index + 1),
				"age_years": 16 + index * 5,
				"gender": gender,
				"appearance": {
					"seed": 8700 + index * 67,
					"skin_tone": "brun_fonce" if index == 0 else "ebene",
					"hair_color": "noir",
					"hair_style": "coupe_courte" if index == 0 else "tresses",
					"face_shape": "ovale",
					"body_type": "athletique",
					"height_cm": 170 + index * 4,
					"outfit_palette": 4 + index * 3,
					"gender_presentation": gender
				}
			}
		var rider := NPC_SCENE.instantiate() as Node3D
		if rider == null:
			continue
		rider.call("configure", resident)
		RESIDENT_POOL.mark_actor(rider)
		rider.name = "Cycliste_Pumptrack_%02d" % (index + 1)
		var phase := float(index) * PI
		rider.position = Vector3(center.x + cos(phase) * radius_x, floor_y, center.z + sin(phase) * radius_z)
		add_child(rider)
		var bike := _make_bicycle(index)
		bike.name = "Velo_Pumptrack"
		rider.add_child(bike)
		_riders.append({
			"node": rider,
			"bike": bike,
			"center": center,
			"radius_x": radius_x,
			"radius_z": radius_z,
			"speed": 0.72 + float(index) * 0.12,
			"phase": phase
		})

func _make_bicycle(index: int) -> Node3D:
	var bike := Node3D.new()
	bike.position = Vector3(0.0, -0.18, 0.0)
	var frame_material := StandardMaterial3D.new()
	frame_material.albedo_color = Color("#d94b25") if index == 0 else Color("#2575a8")
	frame_material.metallic = 0.34
	frame_material.roughness = 0.52
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color("#202124")
	rubber.roughness = 0.9
	var wheel_nodes: Array[Node3D] = []
	for x in [-0.52, 0.52]:
		var wheel := MeshInstance3D.new()
		var wheel_mesh := TorusMesh.new()
		wheel_mesh.inner_radius = 0.27
		wheel_mesh.outer_radius = 0.34
		wheel.mesh = wheel_mesh
		wheel.rotation.y = PI * 0.5
		wheel.position = Vector3(x, 0.36, 0.0)
		wheel.material_override = rubber
		bike.add_child(wheel)
		wheel_nodes.append(wheel)
	_add_bar(bike, Vector3(-0.52, 0.36, 0.0), Vector3(-0.12, 0.78, 0.0), frame_material)
	_add_bar(bike, Vector3(-0.12, 0.78, 0.0), Vector3(0.52, 0.36, 0.0), frame_material)
	_add_bar(bike, Vector3(-0.52, 0.36, 0.0), Vector3(0.18, 0.36, 0.0), frame_material)
	_add_bar(bike, Vector3(0.18, 0.36, 0.0), Vector3(-0.12, 0.78, 0.0), frame_material)
	_add_bar(bike, Vector3(0.52, 0.36, 0.0), Vector3(0.42, 0.82, 0.0), frame_material)
	_add_bar(bike, Vector3(0.42, 0.82, 0.0), Vector3(0.62, 0.82, 0.0), frame_material)
	var saddle := MeshInstance3D.new()
	var saddle_mesh := BoxMesh.new()
	saddle_mesh.size = Vector3(0.28, 0.07, 0.18)
	saddle.mesh = saddle_mesh
	saddle.position = Vector3(-0.12, 0.82, 0.0)
	saddle.material_override = rubber
	bike.add_child(saddle)
	bike.set_meta("wheels", wheel_nodes)
	return bike

func _add_bar(parent: Node3D, start: Vector3, finish: Vector3, material: Material) -> void:
	var bar := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	var direction := finish - start
	mesh.size = Vector3(0.065, direction.length(), 0.065)
	bar.mesh = mesh
	bar.position = (start + finish) * 0.5
	bar.quaternion = Quaternion(Vector3.UP, direction.normalized())
	bar.material_override = material
	parent.add_child(bar)

func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var nearby := player != null and player.global_position.distance_to(global_position) <= active_distance
	for item in _riders:
		var rider := item.get("node") as Node3D
		if is_instance_valid(rider):
			rider.visible = nearby
	if not nearby:
		return
	_phase += delta
	for item in _riders:
		var rider := item.get("node") as Node3D
		var bike := item.get("bike") as Node3D
		if not is_instance_valid(rider) or not is_instance_valid(bike):
			continue
		var t := _phase * float(item.speed) + float(item.phase)
		var center: Vector3 = item.center
		var x := cos(t) * float(item.radius_x)
		var z := sin(t) * float(item.radius_z)
		var direction := Vector3(-sin(t) * float(item.radius_x), 0.0, cos(t) * float(item.radius_z)).normalized()
		rider.position = Vector3(center.x + x, track_bounds.position.y + 0.34 + absf(sin(t * 2.2)) * 0.14, center.z + z)
		rider.rotation.y = atan2(direction.x, direction.z)
		rider.rotation.z = sin(t * 1.8) * 0.10
		var wheels: Array = bike.get_meta("wheels", [])
		for wheel in wheels:
			if wheel is Node3D:
				wheel.rotation.x += delta * float(item.speed) * 5.0

func get_interaction_prompt() -> String:
	return "E : observer les cyclistes"

func interact(_player: Node) -> void:
	var notice := AcceptDialog.new()
	notice.title = "Pumptrack de la Baie des Rois"
	notice.dialog_text = "Les cyclistes enchaînent les virages et les bosses du pumptrack."
	add_child(notice)
	notice.popup_centered()
