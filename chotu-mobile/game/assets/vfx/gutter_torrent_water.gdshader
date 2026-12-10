shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec3 water_deep : source_color = vec3(0.04, 0.10, 0.17);
uniform vec3 water_mid : source_color = vec3(0.11, 0.24, 0.34);
uniform vec3 foam_color : source_color = vec3(0.76, 0.86, 0.96);
uniform vec2 flow_dir = vec2(0.0, 3.1);
uniform float foam_threshold : hint_range(0.0, 1.0) = 0.54;
uniform float wave_amp : hint_range(0.0, 0.15) = 0.035;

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
	float w = sin(VERTEX.x * 5.0 + TIME * 6.5) * cos(VERTEX.z * 4.0 - TIME * 8.0);
	VERTEX.y += w * wave_amp;
}

void fragment() {
	vec2 uv1 = UV * vec2(4.2, 2.2) - TIME * flow_dir;
	vec2 uv2 = UV * vec2(8.5, 4.4) - TIME * flow_dir * 1.48 + vec2(sin(TIME * 2.1) * 0.25, 0.0);
	float n1 = noise(uv1);
	float n2 = noise(uv2);
	float n = n1 * 0.58 + n2 * 0.42;
	float foam = smoothstep(foam_threshold, foam_threshold + 0.16, n);
	float crest = smoothstep(0.74, 0.90, n);

	vec3 base = mix(water_deep, water_mid, n1);
	ALBEDO = mix(base, foam_color, foam);
	ROUGHNESS = mix(0.08, 0.62, foam);
	SPECULAR = mix(0.95, 0.35, foam);
	EMISSION = foam_color * crest * 0.22;
	ALPHA = mix(0.90, 0.99, foam);
}
