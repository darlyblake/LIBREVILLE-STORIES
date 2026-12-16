extends RefCounted
## Passe PBR non destructive pour les bâtiments, la voirie et les équipements.
## Les albedos déjà présents sont conservés ; les cartes de détail ne complètent
## un matériau que lorsqu'elles sont absentes.

const PBR := "res://assets/textures/pbr/"

static func apply(root: Node3D) -> Dictionary:
	var report := {"surfaces": 0, "roads": 0, "concrete": 0, "facades": 0, "metal": 0, "wood": 0, "sand": 0, "glass": 0, "tiles": 0}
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
		material.metallic = minf(material.metallic, 0.12)
		material.metallic_specular = maxf(material.metallic_specular, 0.82)
		return "glass"

	if _has_any(clues, ["asphalt", "road", "route", "chaussee", "parking", "voirie"]):
		var road_set := "road_damaged_2" if _has_any(clues, ["damaged", "damage", "pothole", "degrade", "fissure"]) else "asphalt_03"
		_add_maps(material, road_set, 0.92, 0.22, false)
		return "roads"

	if _has_any(clues, ["sand_chantier", "chantier", "sable", "site_sand", "construction_ground"]):
		var sand_set := "sand_02" if _has_any(clues, ["chantier", "construction", "site_sand"]) else "coast_sand_01"
		_add_maps(material, sand_set, 0.96, 0.30, false)
		return "sand"

	if _has_any(clues, ["tile", "tiles", "carrelage", "travertine", "paving", "pavement"]):
		_add_maps(material, "concrete_floor_01", 0.68, 0.18, false)
		return "tiles"

	if _has_any(clues, ["rust", "rouille", "rusty"]):
		_add_maps(material, "rusty_metal_02", 0.72, 0.24, true)
		return "metal"
	if _has_any(clues, ["corrugated", "tole", "tôle", "sheet_metal"]):
		_add_maps(material, "corrugated_iron_03", 0.58, 0.24, true)
		return "metal"
	if _has_any(clues, ["metal", "steel", "acier", "iron", "grue", "crane", "garde_fou", "guardrail"]):
		_add_maps(material, "metal_plate_02", 0.48, 0.20, true)
		return "metal"

	if _has_any(clues, ["wood", "bois", "timber", "oak", "chene"]):
		_add_maps(material, "rough_wood", 0.82, 0.24, false)
		return "wood"

	if _has_any(clues, ["plaster", "stucco", "facade", "façade", "wall", "mur", "enduit"]):
		_add_maps(material, "white_plaster_02", 0.88, 0.18, false)
		return "facades"
	if _has_any(clues, ["concrete", "beton", "béton", "dalle", "floor"]):
		var concrete_set := "concrete_pavement_03" if _has_any(clues, ["pavement", "dalle", "floor"]) else "concrete_wall_009"
		_add_maps(material, concrete_set, 0.90, 0.22, false)
		return "concrete"
	return ""


static func _add_maps(material: StandardMaterial3D, asset_id: String, roughness_value: float, normal_strength: float, is_metal: bool) -> void:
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
	if is_metal:
		var metal_map := _load_map(folder, asset_id, "metal")
		if metal_map != null:
			material.metallic_texture = metal_map
		material.metallic = maxf(material.metallic, 0.62)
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
