shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec3 water_deep : source_color = vec3(0.09, 0.23, 0.35);
uniform vec3 water_mid : source_color = vec3(0.20, 0.44, 0.58);
uniform vec3 foam_color : source_color = vec3(0.88, 0.95, 1.0);
uniform vec2 flow_dir = vec2(0.0, 3.3);
uniform float foam_threshold : hint_range(0.0, 1.0) = 0.46;
uniform float wave_amp : hint_range(0.0, 0.15) = 0.045;

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = fract(sin(dot(i, vec2(12.9898, 78.233))) * 43758.5453);
	float b = fract(sin(dot(i + vec2(1.0, 0.0), vec2(12.9898, 78.233))) * 43758.5453);
	float c = fract(sin(dot(i + vec2(0.0, 1.0), vec2(12.9898, 78.233))) * 43758.5453);
	float d = fract(sin(dot(i + vec2(1.0, 1.0), vec2(12.9898, 78.233))) * 43758.5453);
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void vertex() {
	float w = sin(VERTEX.x * 5.2 + TIME * 6.5) * cos(VERTEX.z * 4.2 - TIME * 8.2);
	VERTEX.y += w * wave_amp;
}

void fragment() {
	vec2 uv1 = UV * vec2(4.6, 2.6) - TIME * flow_dir;
	vec2 uv2 = UV * vec2(9.2, 5.2) - TIME * flow_dir * 1.52 + vec2(sin(TIME * 2.2) * 0.28, 0.0);
	float n1 = noise(uv1);
	float n2 = noise(uv2);
	float n = n1 * 0.56 + n2 * 0.44;
	float foam = smoothstep(foam_threshold, foam_threshold + 0.16, n);
	float crest = smoothstep(0.68, 0.88, n);
	float edge_foam = smoothstep(0.0, 0.12, UV.x) * (1.0 - smoothstep(0.88, 1.0, UV.x));
	float rim_foam = (1.0 - edge_foam) * 0.55;
	float total_foam = clamp(foam + rim_foam * (0.65 + 0.35 * n2), 0.0, 1.0);

	// Fresnel moonlight shimmer so rushing floodwater reads clearly even in dark gullies
	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.4);
	vec3 moon_sheen = vec3(0.42, 0.64, 0.84) * fresnel * 0.45;

	vec3 base = mix(water_deep, water_mid, n1);
	ALBEDO = mix(base, foam_color, total_foam);
	ROUGHNESS = mix(0.06, 0.48, total_foam);
	SPECULAR = mix(0.98, 0.42, total_foam);
	EMISSION = base * 0.22 + moon_sheen + foam_color * (crest * 0.48 + rim_foam * 0.24);
	ALPHA = mix(0.92, 0.99, total_foam);
}
