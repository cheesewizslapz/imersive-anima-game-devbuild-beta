shader_type spatial;
render_mode cull_disabled, depth_draw_never;
varying vec3 anima_world;
float living_noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 h = fract(sin(vec4(dot(i, vec2(127.1,311.7)), dot(i+vec2(1,0), vec2(127.1,311.7)), dot(i+vec2(0,1), vec2(127.1,311.7)), dot(i+vec2(1,1), vec2(127.1,311.7)))) * 43758.5453);
	return mix(mix(h.x,h.y,f.x),mix(h.z,h.w,f.x),f.y);
}
void vertex() {
	anima_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 flow = vec2((anima_world.x + anima_world.z * 0.71) * 0.10, anima_world.y * 0.023 + TIME * 0.8);
	float strand = living_noise(flow * vec2(2.7, 1.0));
	float filament = smoothstep(0.52, 0.9, strand + living_noise(flow * 2.1) * 0.16);
	float hue = living_noise(flow * 0.18 + vec2(0.0, TIME * 0.035));
	vec3 energy = mix(vec3(0.12, 0.85, 0.64), vec3(0.46, 0.23, 0.82), smoothstep(0.43, 0.78, hue));
	ALBEDO = energy * 0.55;
	ROUGHNESS = 0.55;
	SPECULAR = 0.12;
	ALPHA = 0.12 + filament * 0.56;
	EMISSION = energy * (0.35 + filament * 2.3) * (0.9 + 0.1 * sin(TIME * 0.65 + anima_world.y * 0.007));
}
