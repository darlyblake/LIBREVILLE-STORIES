class_name VehicleDamageVisuals
extends Node

@export var damage_manager: VehicleDamageManager
@export var vehicle_model_path: NodePath = ^"../../VehicleModel"
var _nodes_by_component: Dictionary = {}
var _original_visibility: Dictionary = {}

func _ready() -> void:
	if damage_manager == null:
		damage_manager = get_parent() as VehicleDamageManager
	var model := get_node_or_null(vehicle_model_path)
	if damage_manager == null or model == null:
		push_error("VehicleDamageVisuals: manager ou modèle introuvable.")
		return
	_scan_visual_nodes(model)
	damage_manager.component_state_changed.connect(_on_component_state_changed)
	damage_manager.damage_state_restored.connect(refresh)
	refresh()

func _scan_visual_nodes(node: Node) -> void:
	var normalized := String(node.name).to_lower().replace("-", "_").replace(" ", "_")
	var id := _component_id_for_name(normalized)
	if not id.is_empty() and damage_manager.get_component(id) != null:
		_register_renderables(node, id)
	for child in node.get_children():
		_scan_visual_nodes(child)

func _register_renderables(node: Node, id: StringName) -> void:
	if node is GeometryInstance3D or node is CanvasItem:
		if not _nodes_by_component.has(id):
			_nodes_by_component[id] = []
		if not _nodes_by_component[id].has(node):
			_nodes_by_component[id].append(node)
	for child in node.get_children():
		_register_renderables(child, id)

func _component_id_for_name(value: String) -> StringName:
	if value.contains("door") or value.contains("porte"):
		if value.contains("handle") or value.contains("hinge") or value.contains("poignee"):
			return &""
		var clean := value.replace("mesh", "").replace("geometry", "").strip_edges()
		return StringName("door_" + clean)
	if value.contains("window") or value.contains("glass") or value.contains("vitre") or value.contains("windshield") or value.contains("windscreen") or value.contains("parebrise"):
		var clean := value.replace("mesh", "").replace("geometry", "").strip_edges()
		return StringName("glass_" + clean)
	return &""

func _on_component_state_changed(id: StringName) -> void:
	_sync_component(id)

func refresh() -> void:
	for id in _nodes_by_component:
		_sync_component(StringName(id))

func _sync_component(id: StringName) -> void:
	var component := damage_manager.get_component(id)
	if component == null or not _nodes_by_component.has(id):
		return
	var disabled := component.detached or component.health <= 0.0
	for node in _nodes_by_component[id]:
		if not is_instance_valid(node):
			continue
		if node is CanvasItem:
			(node as CanvasItem).visible = not disabled
		elif node is GeometryInstance3D:
			(node as GeometryInstance3D).visible = not disabled
