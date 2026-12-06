extends SceneTree
## Audit de géométrie des motos, vélos, vélos cargo et bateaux.
## Ne modifie aucun modèle : mesure les bounds et relève les composants nommés.

const Catalog = preload("res://game/scripts/transport_asset_catalog.gd")
const EXPECTED_COUNTS := {
	"motorcycles": 12,
	"bicycles": 12,
	"cargo_bikes": 10,
	"boats": 9
}

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	var catalog = Catalog.new()
	var failures: Array[String] = []
	var inspected := 0
	var report_lines: Array[String] = [
		"# Audit géométrique des modèles de transport",
		"",
		"Mesures calculées depuis les meshes importés dans Godot 4.3. Dimensions en mètres si les GLB respectent l'échelle glTF.",
		""
	]
	for category in EXPECTED_COUNTS:
		var assets: Array[Dictionary] = catalog.get_assets_by_category(category)
		if assets.size() != int(EXPECTED_COUNTS[category]):
			failures.append("%s : %d modèles au lieu de %d" % [category, assets.size(), EXPECTED_COUNTS[category]])
		report_lines.append("## %s (%d)" % [category, assets.size()])
		report_lines.append("")
		report_lines.append("| Modèle | Dimensions X × Y × Z | Meshes | Nœuds | Roues nommées | Portes / commandes |")
		report_lines.append("|---|---:|---:|---:|---:|---:|")
		for entry in assets:
			var asset_id := str(entry.get("id", ""))
			var visual := catalog.create_visual(asset_id)
			if visual == null:
				failures.append("%s : instanciation impossible" % asset_id)
				continue
			get_root().add_child(visual)
			await process_frame
			var bounds := {
				"min": Vector3(INF, INF, INF),
				"max": Vector3(-INF, -INF, -INF)
			}
			var mesh_count := 0
			_collect_bounds(visual, visual, bounds, mesh_count)
			var dimensions: Vector3 = bounds["max"] - bounds["min"]
			if mesh_count == 0 or not is_finite(dimensions.x) or not is_finite(dimensions.y) or not is_finite(dimensions.z):
				failures.append("%s : géométrie vide ou bounds invalides" % asset_id)
			if dimensions.x < 0.05 or dimensions.y < 0.05 or dimensions.z < 0.05:
				failures.append("%s : dimension quasi nulle (%s)" % [asset_id, str(dimensions)])
			var nodes := visual.find_children("*", "Node3D", true, false)
			var named_wheels: Array[String] = []
			var named_controls: Array[String] = []
			for candidate in nodes:
				var lower := str(candidate.name).to_lower()
				if lower.contains("wheel") or lower.contains("tire") or lower.contains("tyre"):
					named_wheels.append(str(candidate.name))
				if lower.contains("door") or lower.contains("steer") or lower.contains("handle") or lower.contains("rudder") or lower.contains("propeller") or lower.contains("pedal") or lower.contains("crank"):
					named_controls.append(str(candidate.name))
			var dimension_text := "%.2f × %.2f × %.2f" % [dimensions.x, dimensions.y, dimensions.z]
			report_lines.append("| %s | %s | %d | %d | %s | %s |" % [
				asset_id,
				dimension_text,
				mesh_count,
				nodes.size(),
				", ".join(named_wheels),
				", ".join(named_controls)
			])
			print("TRANSPORT_AUDIT %s category=%s dimensions=%s meshes=%d nodes=%d wheels=%d controls=%d" % [
				asset_id, category, dimension_text, mesh_count, nodes.size(), named_wheels.size(), named_controls.size()
			])
			visual.queue_free()
			await process_frame
			inspected += 1
		report_lines.append("")
	var output := FileAccess.open("user://transport_model_audit.md", FileAccess.WRITE)
	if output != null:
		output.store_string("\n".join(report_lines) + "\n")
	if not failures.is_empty():
		for failure in failures:
			push_error(failure)
		quit(1)
		return
	print("Transport geometry audit OK : %d/%d modèles inspectés." % [inspected, 43])
	quit(0)

func _collect_bounds(node: Node, model_root: Node3D, bounds: Dictionary, mesh_count: int) -> void:
	var count := mesh_count
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh != null:
			count += 1
			var aabb := mesh_node.get_aabb()
			for index in range(8):
				var corner := Vector3(
					aabb.position.x + (aabb.size.x if (index & 1) != 0 else 0.0),
					aabb.position.y + (aabb.size.y if (index & 2) != 0 else 0.0),
					aabb.position.z + (aabb.size.z if (index & 4) != 0 else 0.0)
				)
				var point := model_root.to_local(mesh_node.global_transform * corner)
				var minimum: Vector3 = bounds["min"]
				var maximum: Vector3 = bounds["max"]
				minimum.x = minf(minimum.x, point.x)
				minimum.y = minf(minimum.y, point.y)
				minimum.z = minf(minimum.z, point.z)
				maximum.x = maxf(maximum.x, point.x)
				maximum.y = maxf(maximum.y, point.y)
				maximum.z = maxf(maximum.z, point.z)
				bounds["min"] = minimum
				bounds["max"] = maximum
	for child in node.get_children():
		count = _collect_bounds_count(child, model_root, bounds, count)
	mesh_count = count

func _collect_bounds_count(node: Node, model_root: Node3D, bounds: Dictionary, count: int) -> int:
	var result := count
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh != null:
			result += 1
			var aabb := mesh_node.get_aabb()
			for index in range(8):
				var corner := Vector3(
					aabb.position.x + (aabb.size.x if (index & 1) != 0 else 0.0),
					aabb.position.y + (aabb.size.y if (index & 2) != 0 else 0.0),
					aabb.position.z + (aabb.size.z if (index & 4) != 0 else 0.0)
				)
				var point := model_root.to_local(mesh_node.global_transform * corner)
				var minimum: Vector3 = bounds["min"]
				var maximum: Vector3 = bounds["max"]
				minimum = Vector3(minf(minimum.x, point.x), minf(minimum.y, point.y), minf(minimum.z, point.z))
				maximum = Vector3(maxf(maximum.x, point.x), maxf(maximum.y, point.y), maxf(maximum.z, point.z))
				bounds["min"] = minimum
				bounds["max"] = maximum
	for child in node.get_children():
		result = _collect_bounds_count(child, model_root, bounds, result)
	return result
