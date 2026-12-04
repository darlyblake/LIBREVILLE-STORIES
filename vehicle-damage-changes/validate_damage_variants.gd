extends SceneTree

const BASE_MODEL := "res://assets/models/vehicles/realistic/boxy-off-roader/boxy-off-roader-doors.glb"
const DAMAGE_MANAGER_SCRIPT := preload("res://scripts/vehicle_damage_manager.gd")
const VISUAL_DAMAGE_SCRIPT := preload("res://scripts/vehicle_visual_damage.gd")
const REPAIR_SCRIPT := preload("res://scripts/vehicle_repair_system.gd")
const VARIANTS := {
	"FL": "res://assets/models/vehicles/realistic/boxy-off-roader/damage_variants/door-fl-dented.glb",
	"FR": "res://assets/models/vehicles/realistic/boxy-off-roader/damage_variants/door-fr-dented.glb",
	"RL": "res://assets/models/vehicles/realistic/boxy-off-roader/damage_variants/door-rl-dented.glb",
	"RR": "res://assets/models/vehicles/realistic/boxy-off-roader/damage_variants/door-rr-dented.glb"
}

func _initialize() -> void:
	call_deferred("_validate")

func _validate() -> void:
	var base_scene := _load_gltf(BASE_MODEL)
	if base_scene == null:
		quit(1)
		return
	var base_door_meshes := {}
	for code in VARIANTS:
		var base_door := _find_mesh_instance(base_scene, "Door_" + code)
		if base_door == null or base_door.mesh == null:
			push_error("Base GLB is missing Door_" + code)
			quit(1)
			return
		base_door_meshes[code] = base_door.mesh

	for code in VARIANTS:
		var variant_scene := _load_gltf(String(VARIANTS[code]))
		if variant_scene == null:
			quit(1)
			return
		var variant_mesh_instance := _find_first_mesh(variant_scene)
		if variant_mesh_instance == null or variant_mesh_instance.mesh == null:
			push_error("Damage GLB has no mesh: " + String(VARIANTS[code]))
			quit(1)
			return
		var base_mesh := base_door_meshes[code] as Mesh
		var damaged_mesh := variant_mesh_instance.mesh
		if damaged_mesh.get_surface_count() != base_mesh.get_surface_count():
			push_error("Surface/material count changed for Door_" + code)
			quit(1)
			return
		var original_positions := _position_keys(base_mesh)
		var changed_positions := _position_keys(damaged_mesh)
		var changed_count := 0
		for position_key in changed_positions:
			if not original_positions.has(position_key):
				changed_count += 1
		if changed_count < 12:
			push_error("Door_" + code + " variant has too few changed positions: " + str(changed_count))
			quit(1)
			return
		print("DAMAGE_VARIANT_OK", code, "changed_positions", changed_count, "surfaces", damaged_mesh.get_surface_count())
		variant_scene.free()

	root.add_child(base_scene)
	var manager := DAMAGE_MANAGER_SCRIPT.new() as VehicleDamageManager
	base_scene.add_child(manager)
	var visual := VISUAL_DAMAGE_SCRIPT.new() as VehicleVisualDamage
	visual.damage_manager = manager
	visual.vehicle_root = base_scene
	base_scene.add_child(visual)
	var front_left_door := _find_mesh_instance(base_scene, "Door_FL")
	if front_left_door == null:
		push_error("Could not find front-left door mesh for live visual test")
		quit(1)
		return
	var intact_mesh := front_left_door.mesh
	manager.get_component(&"door_fl").apply_damage(40.0)
	if front_left_door.mesh == intact_mesh:
		push_error("Door damage did not swap to the dented mesh")
		quit(1)
		return
	manager.get_component(&"door_fl").repair(40.0)
	if front_left_door.mesh != intact_mesh:
		push_error("Repair did not restore the original door mesh")
		quit(1)
		return
	var repair_system := REPAIR_SCRIPT.new() as VehicleRepairSystem
	repair_system.damage_manager = manager
	manager.set_component_detached(&"door_fl", true)
	repair_system.repair_components([&"door_fl"])
	if not front_left_door.visible or front_left_door.mesh != intact_mesh:
		push_error("Repair did not restore the detached door visual")
		quit(1)
		return
	print("LIVE_DOOR_VISUAL_PASS", "damage swaps mesh, repair restores and reattaches")
	visual.free()
	manager.free()
	base_scene.free()
	print("DAMAGE_VARIANT_VALIDATION_PASS")
	quit(0)

func _load_gltf(path: String) -> Node3D:
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	var error := document.append_from_file(path, state)
	if error != OK:
		push_error("Unable to parse %s: %s" % [path, error_string(error)])
		return null
	var scene := document.generate_scene(state) as Node3D
	if scene == null:
		push_error("Unable to generate scene from " + path)
	return scene

func _find_mesh_instance(node: Node, target_name: String) -> MeshInstance3D:
	if node is MeshInstance3D and node.name == target_name:
		return node as MeshInstance3D
	for child in node.get_children():
		var found := _find_mesh_instance(child, target_name)
		if found != null:
			return found
	return null

func _find_first_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for child in node.get_children():
		var found := _find_first_mesh(child)
		if found != null:
			return found
	return null

func _position_keys(mesh: Mesh) -> Dictionary:
	var result := {}
	for surface_index in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(surface_index)
		var vertices := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
		for vertex in vertices:
			result[_position_key(vertex)] = true
	return result

func _position_key(vertex: Vector3) -> String:
	return "%d:%d:%d" % [roundi(vertex.x * 10000.0), roundi(vertex.y * 10000.0), roundi(vertex.z * 10000.0)]
