shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec3 water_deep : source_color = vec3(0.05, 0.11, 0.18);
uniform vec3 foam_color : source_color = vec3(0.68, 0.80, 0.90);
uniform vec2 flow_dir = vec2(0.0, 2.8);
uniform float foam_threshold : hint_range(0.0, 1.0) = 0.58;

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

void fragment() {
	vec2 uv1 = UV * vec2(4.0, 2.0) - TIME * flow_dir;
	vec2 uv2 = UV * vec2(8.0, 4.0) - TIME * flow_dir * 1.45;
	float n = (noise(uv1) * 0.6 + noise(uv2) * 0.4);
	float foam = smoothstep(foam_threshold, foam_threshold + 0.18, n);
	ALBEDO = mix(water_deep, foam_color, foam);
	ROUGHNESS = mix(0.12, 0.65, foam);
	ALPHA = mix(0.88, 0.98, foam);
}
