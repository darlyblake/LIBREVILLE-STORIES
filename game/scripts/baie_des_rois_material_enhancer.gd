extends RefCounted
## Amélioration PBR non destructive de la carte V01.
## Les textures diffuse existantes sont conservées ; les cartes de relief et
## de rugosité ne sont ajoutées que lorsqu'elles manquent.

const PBR := "res://assets/textures/pbr/"

static func apply(root: Node3D) -> Dictionary:
	var report := {"surfaces": 0, "roads": 0, "concrete": 0, "metal": 0, "wood": 0, "sand": 0, "glass": 0}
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
		for surface_index in range(mesh_instance.mesh.get_surface_count()):
			var source := mesh_instance.get_active_material(surface_index) as StandardMaterial3D
			if source == null:
				continue
			var enhanced := source.duplicate(true) as StandardMaterial3D
			if enhanced == null:
				continue
			var clues := (mesh_instance.name + " " + str(source.resource_name)).to_lower()
			if source.albedo_texture != null:
				clues += " " + source.albedo_texture.resource_path.to_lower()
			var category := _enhance_material(enhanced, clues)
			if category.is_empty():
				continue
			mesh_instance.set_surface_override_material(surface_index, enhanced)
			report["surfaces"] = int(report["surfaces"]) + 1
			report[category] = int(report.get(category, 0)) + 1
	return report


static func _enhance_material(material: StandardMaterial3D, clues: String) -> String:
	if _has_any(clues, ["glass", "vitre", "vitrage", "fenetre", "window"]):
		material.roughness = minf(material.roughness, 0.20)
		material.metallic = minf(material.metallic, 0.18)
		material.metallic_specular = maxf(material.metallic_specular, 0.82)
		return "glass"

	if _has_any(clues, ["asphalt", "road", "route", "chaussee", "parking", "voirie"]):
		_add_maps(material, "asphalt_03", 0.94, 0.28)
		return "roads"

	if _has_any(clues, ["sand_chantier", "chantier", "sable", "site_sand", "construction_ground"]):
		_add_maps(material, "coast_sand_01", 0.97, 0.34)
		return "sand"

	if _has_any(clues, ["metal", "steel", "acier", "iron", "grue", "crane", "garde_fou", "guardrail"]):
		_add_maps(material, "metal_plate_02", 0.48, 0.22)
		if material.metallic < 0.25:
			material.metallic = 0.52
		return "metal"

	if _has_any(clues, ["wood", "bois", "timber", "oak", "chene"]):
		_add_maps(material, "rough_wood", 0.82, 0.30)
		return "wood"

	if _has_any(clues, ["concrete", "beton", "béton", "plaster", "stucco", "facade", "wall", "mur", "dalle"]):
		var texture_set := "white_plaster_02" if _has_any(clues, ["plaster", "stucco", "facade", "mur"]) else "concrete_wall_009"
		_add_maps(material, texture_set, 0.90, 0.24)
		return "concrete"

	return ""


static func _add_maps(material: StandardMaterial3D, asset_id: String, roughness_value: float, normal_strength: float) -> void:
	var folder := PBR.path_join(asset_id)
	if material.albedo_texture == null:
		material.albedo_texture = _load_map(folder, asset_id, "diff")
	if material.normal_texture == null:
		var normal := _load_map(folder, asset_id, "nor_gl")
		if normal != null:
			material.normal_enabled = true
			material.normal_texture = normal
			material.normal_scale = normal_strength
	elif material.normal_texture != null:
		material.normal_enabled = true
	if material.roughness_texture == null:
		material.roughness_texture = _load_map(folder, asset_id, "rough")
	material.roughness = roughness_value
	if material.ao_texture == null:
		var ao := _load_map(folder, asset_id, "ao")
		if ao != null:
			material.ao_enabled = true
			material.ao_texture = ao
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


static func _load_map(folder: String, asset_id: String, suffix: String) -> Texture2D:
	for extension in [".jpg", ".png", ".webp", ".exr"]:
		var path := folder.path_join("%s_%s%s" % [asset_id, suffix, extension])
		if ResourceLoader.exists(path):
			return load(path) as Texture2D
	return null


static func _has_any(value: String, tokens: Array) -> bool:
	for token in tokens:
		if value.contains(str(token)):
			return true
	return false
