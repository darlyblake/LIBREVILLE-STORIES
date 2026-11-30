extends SceneTree
## Inspection des GLB véhicules : dimensions, centres de roues et conventions de nommage.

const MODEL_DIRECTORIES := [
	"res://assets/models/vehicles/realistic/cars",
	"res://assets/models/vehicles/realistic/trucks",
	"res://assets/models/vehicles/realistic/pickups",
]
const REQUIRED_CAR_WHEELS := ["Wheel_FL", "Wheel_FR", "Wheel_RL", "Wheel_RR"]

func _initialize() -> void:
	call_deferred("_inspect_vehicle_models")

func _inspect_vehicle_models() -> void:
	var failed := false
	var total_models := 0
	for model_directory in MODEL_DIRECTORIES:
		var absolute_directory := ProjectSettings.globalize_path(model_directory)
		if not DirAccess.dir_exists_absolute(absolute_directory):
			if model_directory.ends_with("/pickups"):
				continue
			push_error("Répertoire de modèles absent : %s" % model_directory)
			failed = true
			continue
		var files := DirAccess.get_files_at(model_directory)
		var glb_files: Array[String] = []
		for file_name in files:
			if file_name.to_lower().ends_with(".glb"):
				glb_files.append(file_name)
		glb_files.sort()
		if glb_files.is_empty():
			push_error("Aucun modèle GLB détaillé trouvé dans %s" % model_directory)
			failed = true
			continue

		for file_name in glb_files:
			total_models += 1
			var path := model_directory.path_join(file_name)
			var packed := load(path) as PackedScene
			if packed == null:
				push_error("Impossible de charger le modèle véhicule : %s" % path)
				failed = true
				continue

			var instance := packed.instantiate() as Node3D
			if instance == null:
				push_error("La racine du modèle n'est pas Node3D : %s" % path)
				failed = true
				continue
			get_root().add_child(instance)
			await process_frame

			var wheel_nodes: Dictionary = {}
			var bounds := {
				"min": Vector3(INF, INF, INF),
				"max": Vector3(-INF, -INF, -INF),
			}
			_collect_model_data(instance, instance, wheel_nodes, bounds)

			var dimensions: Vector3 = bounds["max"] - bounds["min"]
			print("\nVEHICLE MODEL: %s" % file_name)
			print("DIMENSIONS (m): %s" % str(dimensions))
			print("MODEL BOUNDS CENTER: %s" % str((bounds["min"] + bounds["max"]) * 0.5))
			print("WHEEL NODE COUNT: %d" % wheel_nodes.size())
			if model_directory.ends_with("/cars"):
				for wheel_name in REQUIRED_CAR_WHEELS:
					if not wheel_nodes.has(wheel_name):
						push_error("%s : roue manquante (%s)" % [file_name, wheel_name])
						failed = true
			if wheel_nodes.size() < 4:
				push_error("%s : moins de quatre roues visuelles détectées." % file_name)
				failed = true
			for wheel_name in wheel_nodes:
				var wheel := wheel_nodes[wheel_name] as Node3D
				print("%s LOCAL POSITION: %s" % [wheel_name, str(instance.to_local(wheel.global_position))])

			instance.queue_free()
			await process_frame

	if failed:
		quit(1)
	else:
		print("\nInspection terminée : %d modèles détaillés." % total_models)
		quit(0)

func _collect_model_data(node: Node, model_root: Node3D, wheel_nodes: Dictionary, bounds: Dictionary) -> void:
	if node is Node3D:
		var node_3d := node as Node3D
		var lower_name := String(node_3d.name).to_lower()
		if lower_name.contains("wheel") and not lower_name.contains("spare"):
			wheel_nodes[String(node_3d.name)] = node_3d
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh != null:
			var local_bounds := mesh_node.get_aabb()
			for corner_index in range(8):
				var corner := Vector3(
					local_bounds.position.x + (local_bounds.size.x if (corner_index & 1) != 0 else 0.0),
					local_bounds.position.y + (local_bounds.size.y if (corner_index & 2) != 0 else 0.0),
					local_bounds.position.z + (local_bounds.size.z if (corner_index & 4) != 0 else 0.0)
				)
				var model_point := model_root.to_local(mesh_node.global_transform * corner)
				var minimum: Vector3 = bounds["min"]
				var maximum: Vector3 = bounds["max"]
				minimum.x = minf(minimum.x, model_point.x)
				minimum.y = minf(minimum.y, model_point.y)
				minimum.z = minf(minimum.z, model_point.z)
				maximum.x = maxf(maximum.x, model_point.x)
				maximum.y = maxf(maximum.y, model_point.y)
				maximum.z = maxf(maximum.z, model_point.z)
				bounds["min"] = minimum
				bounds["max"] = maximum
	for child in node.get_children():
		_collect_model_data(child, model_root, wheel_nodes, bounds)
