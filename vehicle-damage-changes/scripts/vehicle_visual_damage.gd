class_name VehicleVisualDamage
extends Node

const DOOR_VARIANTS := {
	&"door_fl": {
		"node": "Door_FL",
		"scene": "res://assets/models/vehicles/realistic/boxy-off-roader/damage_variants/door-fl-dented.glb"
	},
	&"door_fr": {
		"node": "Door_FR",
		"scene": "res://assets/models/vehicles/realistic/boxy-off-roader/damage_variants/door-fr-dented.glb"
	},
	&"door_rl": {
		"node": "Door_RL",
		"scene": "res://assets/models/vehicles/realistic/boxy-off-roader/damage_variants/door-rl-dented.glb"
	},
	&"door_rr": {
		"node": "Door_RR",
		"scene": "res://assets/models/vehicles/realistic/boxy-off-roader/damage_variants/door-rr-dented.glb"
	}
}

@export var damage_manager: VehicleDamageManager
@export var vehicle_root: Node3D
@export_range(0.0, 100.0, 1.0) var dent_threshold_health: float = 72.0

var _door_meshes: Dictionary = {}
var _original_meshes: Dictionary = {}
var _damaged_meshes: Dictionary = {}

func _ready() -> void:
	if damage_manager == null:
		damage_manager = get_parent() as VehicleDamageManager
	if vehicle_root == null and damage_manager != null:
		vehicle_root = damage_manager.get_parent() as Node3D
	if vehicle_root == null:
		vehicle_root = get_parent() as Node3D
	if damage_manager == null or vehicle_root == null:
		push_error("VehicleVisualDamage requires a VehicleDamageManager and vehicle root.")
		return
	if damage_manager.components.is_empty():
		damage_manager.initialize_components()

	for component_id in DOOR_VARIANTS:
		var config: Dictionary = DOOR_VARIANTS[component_id]
		var door := _find_mesh_instance(vehicle_root, String(config["node"]))
		if door == null:
			push_warning("VehicleVisualDamage could not find %s." % config["node"])
			continue
		var gltf_document := GLTFDocument.new()
		var gltf_state := GLTFState.new()
		var parse_error := gltf_document.append_from_file(String(config["scene"]), gltf_state)
		if parse_error != OK:
			push_error("VehicleVisualDamage could not parse %s: %s" % [config["scene"], error_string(parse_error)])
			continue
		var variant_root := gltf_document.generate_scene(gltf_state) as Node
		if variant_root == null:
			push_error("VehicleVisualDamage could not create scene for %s." % config["scene"])
			continue
		var variant_mesh := _find_first_mesh(variant_root)
		if variant_mesh == null:
			variant_root.free()
			push_error("Damage variant has no MeshInstance3D: %s" % config["scene"])
			continue

		_door_meshes[component_id] = door
		_original_meshes[component_id] = door.mesh
		_damaged_meshes[component_id] = variant_mesh.mesh
		variant_root.free()

		var component := damage_manager.get_component(component_id)
		if component != null:
			if not component.health_changed.is_connected(_on_component_health_changed):
				component.health_changed.connect(_on_component_health_changed)
			_sync_component(component_id)

	damage_manager.component_state_changed.connect(_on_component_state_changed)
	damage_manager.damage_state_restored.connect(refresh_visuals)

func refresh_visuals() -> void:
	if damage_manager == null:
		return
	for component_id in DOOR_VARIANTS:
		_sync_component(component_id)

func _on_component_health_changed(component_id: StringName, _previous_health: float, _current_health: float) -> void:
	_sync_component(component_id)

func _on_component_state_changed(component_id: StringName) -> void:
	_sync_component(component_id)

func _sync_component(component_id: StringName) -> void:
	if not _door_meshes.has(component_id) or damage_manager == null:
		return
	var component := damage_manager.get_component(component_id)
	var door := _door_meshes[component_id] as MeshInstance3D
	if component == null or door == null:
		return
	var is_dented := component.health <= dent_threshold_health
	door.mesh = _damaged_meshes[component_id] if is_dented else _original_meshes[component_id]
	door.visible = not component.detached

func _find_mesh_instance(root: Node, target_name: String) -> MeshInstance3D:
	if root is MeshInstance3D and root.name == target_name:
		return root as MeshInstance3D
	for child in root.get_children():
		var match := _find_mesh_instance(child, target_name)
		if match != null:
			return match
	return null

func _find_first_mesh(root: Node) -> MeshInstance3D:
	if root is MeshInstance3D:
		return root as MeshInstance3D
	for child in root.get_children():
		var match := _find_first_mesh(child)
		if match != null:
			return match
	return null
