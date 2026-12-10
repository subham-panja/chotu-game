shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

uniform vec3 steam_color : source_color = vec3(0.88, 0.93, 0.98);
uniform float softness = 2.0;
uniform float curl_speed = 0.85;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise2d(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0],
		INV_VIEW_MATRIX[1],
		INV_VIEW_MATRIX[2],
		MODEL_MATRIX[3]
	);
}

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float dist = length(centered) * 2.0;
	float n = noise2d(UV * 3.8 + vec2(sin(TIME * curl_speed) * 0.35, -TIME * curl_speed * 1.1));
	float radial = clamp(1.0 - pow(dist + (n - 0.5) * 0.28, softness), 0.0, 1.0);
	ALBEDO = steam_color * COLOR.rgb * (0.88 + 0.18 * n);
	ALPHA = radial * COLOR.a;
}
