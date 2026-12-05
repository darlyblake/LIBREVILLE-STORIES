shader_type sky;
render_mode use_debanding;

uniform vec3 zenith_color : source_color = vec3(0.12, 0.34, 0.56);
uniform vec3 horizon_color : source_color = vec3(0.68, 0.78, 0.84);
uniform vec3 cloud_color : source_color = vec3(0.88, 0.91, 0.93);
uniform float cloud_cover : hint_range(0.0, 1.0) = 0.35;
uniform float cloud_opacity : hint_range(0.0, 1.0) = 0.88;
uniform float cloud_speed = 0.008;
uniform vec2 cloud_wind_direction = vec2(-0.707, 0.707);
uniform float night_factor : hint_range(0.0, 1.0) = 0.0;
uniform vec3 moon_direction = vec3(0.0, 0.4, -0.9);
uniform float moon_phase : hint_range(0.0, 1.0) = 0.5;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float cloud_noise(vec2 p) {
	float value = 0.0;
	float amplitude = 0.5;
	for (int i = 0; i < 4; i++) {
		value += noise2(p) * amplitude;
		p = p * 2.03 + vec2(13.7, 7.1);
		amplitude *= 0.5;
	}
	return value;
}

void sky() {
	vec3 direction = normalize(EYEDIR);
	float sky_height = smoothstep(-0.12, 0.72, direction.y);
	vec3 base_sky = mix(horizon_color, zenith_color, sky_height);
	float cloud_band = smoothstep(-0.015, 0.10, direction.y) * (1.0 - smoothstep(0.52, 0.82, direction.y));
	vec2 cloud_uv = direction.xz / max(direction.y + 0.30, 0.18);
	cloud_uv *= 2.2;
	cloud_uv += normalize(cloud_wind_direction) * TIME * cloud_speed;
	float density = cloud_noise(cloud_uv);
	float threshold = 0.78 - cloud_cover * 0.42;
	float clouds = smoothstep(threshold, threshold + 0.16, density) * cloud_cover * cloud_band;
	vec3 cloud_tint = mix(cloud_color, vec3(0.42, 0.48, 0.54), cloud_cover * 0.62);
	vec3 sky_color = mix(base_sky, cloud_tint, clouds * cloud_opacity);
	// Étoiles discrètes, masquées par la lumière du jour et la couverture nuageuse.
	vec2 star_grid = vec2(atan(direction.z, direction.x), asin(clamp(direction.y, -1.0, 1.0))) * vec2(400.0, 200.0);
	vec2 star_cell = floor(star_grid);
	float star_seed = hash21(star_cell);
	vec2 star_offset = vec2(hash21(star_cell + vec2(17.1, 3.7)), hash21(star_cell + vec2(5.2, 29.4)));
	float star_distance = length(fract(star_grid) - star_offset);
	float star_shape = 1.0 - smoothstep(0.012, 0.045, star_distance);
	float star_presence = step(0.9985, star_seed) * star_shape;
	float star_twinkle = 0.78 + 0.22 * sin(TIME * (1.2 + star_seed * 2.4) + star_seed * 6.2831);
	float star_visibility = night_factor * (1.0 - cloud_cover * 0.92) * (1.0 - clouds * 0.85);
	sky_color += vec3(0.66, 0.76, 1.0) * star_presence * star_twinkle * star_visibility * 0.85;
	// Disque lunaire doux, avec luminosité modulée par la phase.
	vec3 moon_dir = normalize(moon_direction);
	float moon_dot = dot(direction, moon_dir);
	vec3 moon_right = normalize(cross(moon_dir, vec3(0.0, 1.0, 0.0)));
	vec3 moon_up = normalize(cross(moon_right, moon_dir));
	float moon_local_x = dot(direction, moon_right);
	float moon_phase_angle = moon_phase * 6.2831853;
	float moon_phase_side = sign(sin(moon_phase_angle));
	float moon_terminator = cos(moon_phase_angle);
	float moon_lit_side = smoothstep(moon_terminator - 0.002, moon_terminator + 0.002, moon_local_x * moon_phase_side);
	float moon_disc = smoothstep(0.99996, 0.99999, moon_dot);
	float moon_illumination = 0.5 - 0.5 * cos(moon_phase_angle);
	float moon_phase_light = 0.08 + 0.92 * moon_illumination;
	float moon_visibility = night_factor * (1.0 - cloud_cover * 0.88) * (1.0 - clouds * 0.92);
	float moon_halo = exp(-max(0.0, 1.0 - moon_dot) * 850.0) * 0.10;
	sky_color += vec3(0.78, 0.84, 1.0) * (moon_disc * moon_lit_side * 1.8 + moon_halo) * moon_phase_light * moon_visibility;
	COLOR = sky_color;
}
