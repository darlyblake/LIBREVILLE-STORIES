shader_type spatial;
render_mode blend_mix, depth_prepass_alpha, cull_back, diffuse_burley, specular_schlick_ggx;

// Vitrage stylisé et léger, adapté au renderer Compatibility.
// La réflexion est simulée par un liseré de Fresnel : ce shader ne prétend
// pas produire une véritable réflexion de l'environnement.
uniform vec4 glass_tint : source_color = vec4(0.48, 0.68, 0.78, 0.34);
uniform float glass_roughness : hint_range(0.04, 1.0) = 0.16;
uniform float edge_opacity : hint_range(0.0, 0.5) = 0.22;

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fresnel = pow(1.0 - facing, 3.0);
	vec3 cool_reflection = mix(glass_tint.rgb, vec3(0.88, 0.94, 0.98), 0.55);
	ALBEDO = mix(glass_tint.rgb * 0.78, cool_reflection, fresnel * 0.75);
	ROUGHNESS = glass_roughness;
	METALLIC = 0.10;
	SPECULAR = 0.82;
	ALPHA = clamp(glass_tint.a + fresnel * edge_opacity, 0.05, 0.82);
}
