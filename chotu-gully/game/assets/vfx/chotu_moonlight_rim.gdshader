shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 albedo_color : source_color = vec3(0.76, 0.52, 0.20);
uniform vec3 rim_color : source_color = vec3(0.48, 0.70, 0.98);
uniform float rim_power : hint_range(1.0, 8.0) = 3.0;
uniform float rim_intensity : hint_range(0.0, 1.5) = 0.52;
uniform float lightning_boost : hint_range(0.0, 2.0) = 0.0;

void fragment() {
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	vec3 rim = rim_color * fresnel * (rim_intensity + lightning_boost * 0.75);
	ALBEDO = albedo_color;
	ROUGHNESS = mix(0.48, 0.24, fresnel);
	SPECULAR = 0.68;
	EMISSION = rim;
}
