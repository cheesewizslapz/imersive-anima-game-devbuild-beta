shader_type spatial;
render_mode cull_disabled, depth_draw_never;
varying vec3 water_world;
float water_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 h = fract(sin(vec4(dot(i, vec2(127.1, 311.7)), dot(i + vec2(1, 0), vec2(127.1, 311.7)), dot(i + vec2(0, 1), vec2(127.1, 311.7)), dot(i + vec2(1, 1), vec2(127.1, 311.7)))) * 43758.5453);
	return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y);
}
void vertex() {
	water_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 flow = vec2((water_world.x + water_world.z * 0.71) * 0.12, water_world.y * 0.035 + TIME * 1.25);
	float ribbons = water_noise(flow * vec2(3.0, 1.0));
	float foam = smoothstep(0.58, 0.9, ribbons + 0.12 * water_noise(flow * 2.1));
	ALBEDO = mix(vec3(0.18, 0.46, 0.48), vec3(0.75, 0.9, 0.87), foam);
	ROUGHNESS = mix(0.12, 0.4, foam);
	SPECULAR = 0.65;
	ALPHA = 0.17 + foam * 0.34;
	EMISSION = vec3(0.3, 0.5, 0.45) * foam * 0.04;
}
