class_name BuildingMaterialLibrary
extends RefCounted
## Fabrique de matériaux architecturaux partagés pour Godot 4.3.
## Les textures sont chargées depuis assets/textures/pbr/ (Poly Haven CC0).

const PBR_ROOT := "res://assets/textures/pbr/"
const GLASS_SHADER_PATH := "res://game/shaders/architectural_glass.gdshader"

static func make_pbr(
	asset_id: String,
	tint: Color = Color.WHITE,
	uv_scale: Vector2 = Vector2(2.0, 2.0),
	roughness_fallback: float = 0.82,
	metallic_fallback: float = 0.0
) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = clampf(roughness_fallback, 0.0, 1.0)
	material.metallic = clampf(metallic_fallback, 0.0, 1.0)
	material.uv1_scale = Vector3(maxf(uv_scale.x, 0.001), maxf(uv_scale.y, 0.001), 1.0)

	var folder := PBR_ROOT.path_join(asset_id)
	var diffuse := _load_map(folder, asset_id, "diff")
	var normal := _load_map(folder, asset_id, "nor_gl")
	var roughness := _load_map(folder, asset_id, "rough")
	var ao := _load_map(folder, asset_id, "ao")
	var metallic := _load_map(folder, asset_id, "metal")

	if diffuse != null:
		material.albedo_texture = diffuse
	if normal != null:
		material.normal_enabled = true
		material.normal_texture = normal
		material.normal_scale = 0.75
	if roughness != null:
		material.roughness_texture = roughness
	if ao != null:
		material.ao_enabled = true
		material.ao_texture = ao
	if metallic != null:
		material.metallic = 1.0
		material.metallic_texture = metallic
	return material


static func make_plaster(tint: Color = Color(0.88, 0.85, 0.77), uv_scale: Vector2 = Vector2(2.0, 2.0)) -> StandardMaterial3D:
	return make_pbr("white_plaster_02", tint, uv_scale, 0.88, 0.0)


static func make_concrete(tint: Color = Color(0.72, 0.71, 0.67), uv_scale: Vector2 = Vector2(2.0, 2.0)) -> StandardMaterial3D:
	return make_pbr("concrete_wall_009", tint, uv_scale, 0.9, 0.0)


static func make_weathered_concrete(tint: Color = Color(0.65, 0.63, 0.58), uv_scale: Vector2 = Vector2(2.0, 2.0)) -> StandardMaterial3D:
	return make_pbr("dirty_concrete", tint, uv_scale, 0.94, 0.0)


static func make_metal(tint: Color = Color(0.72, 0.74, 0.76), uv_scale: Vector2 = Vector2(2.0, 2.0)) -> StandardMaterial3D:
	return make_pbr("metal_plate_02", tint, uv_scale, 0.42, 0.78)


static func make_roof_sheet(tint: Color = Color(0.72, 0.73, 0.72), uv_scale: Vector2 = Vector2(2.0, 2.0)) -> StandardMaterial3D:
	return make_pbr("corrugated_iron_03", tint, uv_scale, 0.72, 0.48)


static func make_brick(tint: Color = Color.WHITE, uv_scale: Vector2 = Vector2(2.0, 2.0)) -> StandardMaterial3D:
	return make_pbr("red_bricks_04", tint, uv_scale, 0.9, 0.0)


static func make_wood(tint: Color = Color.WHITE, uv_scale: Vector2 = Vector2(2.0, 2.0)) -> StandardMaterial3D:
	return make_pbr("rough_wood", tint, uv_scale, 0.82, 0.0)


static func make_glass(
	tint: Color = Color(0.48, 0.68, 0.78, 0.34),
	roughness: float = 0.16,
	edge_opacity: float = 0.22
) -> ShaderMaterial:
	var shader := load(GLASS_SHADER_PATH) as Shader
	var material := ShaderMaterial.new()
	if shader == null:
		push_warning("Shader de vitrage architectural introuvable ; utilisation du verre standard.")
		var fallback := StandardMaterial3D.new()
		fallback.albedo_color = tint
		fallback.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		fallback.roughness = roughness
		fallback.metallic = 0.12
		return _wrap_fallback_glass(fallback)
	material.shader = shader
	material.set_shader_parameter("glass_tint", tint)
	material.set_shader_parameter("glass_roughness", clampf(roughness, 0.04, 1.0))
	material.set_shader_parameter("edge_opacity", clampf(edge_opacity, 0.0, 0.5))
	return material


static func _wrap_fallback_glass(fallback: StandardMaterial3D) -> ShaderMaterial:
	# Garde un type de retour stable pour les appels de la bibliothèque.
	var shader := Shader.new()
	shader.code = "shader_type spatial; render_mode blend_mix, depth_prepass_alpha; uniform vec4 tint : source_color = vec4(0.48, 0.68, 0.78, 0.34); void fragment() { ALBEDO = tint.rgb; ALPHA = tint.a; ROUGHNESS = 0.2; }"
	var wrapper := ShaderMaterial.new()
	wrapper.shader = shader
	wrapper.set_shader_parameter("tint", fallback.albedo_color)
	return wrapper


static func _load_map(folder: String, asset_id: String, suffix: String) -> Texture2D:
	for extension in [".jpg", ".png", ".webp", ".exr"]:
		var path := folder.path_join("%s_%s%s" % [asset_id, suffix, extension])
		if ResourceLoader.exists(path):
			return load(path) as Texture2D
	return null
