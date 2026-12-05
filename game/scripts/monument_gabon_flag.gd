extends Node3D
## Drapeau gabonais anime independamment du maillage du monument.
## Attacher comme enfant du monument et regler flag_local_offset dans l'inspecteur.
## Ne pas activer avant validation de la position exacte du mat sur les photos.

@export var flag_local_offset := Vector3(1.25, 1.35, 0.0)
@export var flag_width := 1.55
@export var flag_height := 0.95
@export var pole_height := 2.15
@export_range(0.0, 2.0, 0.05) var wind_strength := 0.42
@export_range(0.1, 4.0, 0.1) var wind_speed := 1.0

func _ready() -> void:
	add_to_group("wind_affected")
	position = flag_local_offset
	_build_pole()
	_build_flag()

func _build_pole() -> void:
	var pole := MeshInstance3D.new()
	pole.name = "Mat_drapeau"
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.025
	mesh.bottom_radius = 0.038
	mesh.height = pole_height
	mesh.radial_segments = 12
	pole.mesh = mesh
	pole.position = Vector3(0.0, pole_height * 0.5, 0.0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.22, 0.24, 0.25)
	material.metallic = 0.72
	material.roughness = 0.38
	pole.material_override = material
	add_child(pole)

func _build_flag() -> void:
	var flag := MeshInstance3D.new()
	flag.name = "Drapeau_Gabon_anime"
	var plane := PlaneMesh.new()
	plane.size = Vector2(flag_width, flag_height)
	plane.subdivide_width = 24
	plane.subdivide_depth = 12
	flag.mesh = plane
	flag.rotation.x = PI * 0.5
	flag.position = Vector3(flag_width * 0.5, pole_height - flag_height * 0.5 - 0.06, 0.015)
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform float wind_strength = 0.42;
uniform float wind_speed = 1.0;
void vertex() {
	float anchor = UV.x;
	float wave = sin(TIME * wind_speed * 1.7 - UV.x * 5.2 + UV.y * 1.1);
	float ripple = sin(TIME * wind_speed * 2.8 - UV.x * 11.0) * 0.22;
	VERTEX.y += anchor * anchor * (wave + ripple) * wind_strength;
	VERTEX.z += anchor * sin(TIME * wind_speed * 1.2 - UV.x * 3.4) * wind_strength * 0.08;
}
void fragment() {
	vec3 green = vec3(0.0, 0.62, 0.376);
	vec3 yellow = vec3(0.988, 0.82, 0.086);
	vec3 blue = vec3(0.227, 0.459, 0.776);
	if (UV.y < 0.3333) ALBEDO = green;
	else if (UV.y < 0.6667) ALBEDO = yellow;
	else ALBEDO = blue;
	ROUGHNESS = 0.82;
	METALLIC = 0.0;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("wind_strength", wind_strength)
	material.set_shader_parameter("wind_speed", wind_speed)
	flag.material_override = material
	add_child(flag)


func set_wind(_direction: Vector3, speed_mps: float, gust_mps: float) -> void:
	var flag := get_node_or_null("Drapeau_Gabon_anime") as MeshInstance3D
	if flag == null:
		return
	var material := flag.material_override as ShaderMaterial
	if material == null:
		return
	var effective_speed := clampf(speed_mps + gust_mps * 0.7, 0.0, 20.0)
	material.set_shader_parameter("wind_strength", clampf(effective_speed / 14.0, 0.08, 1.25))
	material.set_shader_parameter("wind_speed", clampf(0.45 + speed_mps * 0.18, 0.45, 4.0))
