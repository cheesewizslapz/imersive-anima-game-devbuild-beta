shader_type spatial;
// Running water for creeks and rivers (world-build, Oct 14 2026). Drawn on the v10 ribbons: smooth strips draped on
// the ground. Vertex colour: r = stream size 0..1, a = fade (0 at the banks, 1 in the middle). UV.x = metres along the
// stream, so the ripples flow downstream. The banks fade out, so the water has no hard outline on the ground.
render_mode blend_mix, depth_draw_opaque, cull_disabled, specular_schlick_ggx;

uniform vec4 shallow : source_color = vec4(0.36, 0.72, 0.82, 0.55);
uniform vec4 deep : source_color = vec4(0.10, 0.34, 0.62, 0.86);
uniform vec4 foam : source_color = vec4(0.92, 0.97, 1.0, 1.0);
uniform float flow_speed = 1.6;          // metres per second for a creek; rivers run a bit slower
uniform float ripple_scale = 0.35;
uniform float foam_amount = 0.35;

varying float v_fade;
varying float v_size;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	v_fade = COLOR.a;
	v_size = COLOR.r;
}

void fragment() {
	float speed = flow_speed * mix(1.0, 0.6, v_size);
	vec2 uv = vec2(UV.x * ripple_scale - TIME * speed * ripple_scale, UV.y * 2.0);
	float n1 = noise(uv * 3.0);
	float n2 = noise(uv * 7.0 + vec2(TIME * 0.3, 0.0));
	float rip = n1 * 0.6 + n2 * 0.4;
	vec4 c = mix(shallow, deep, clamp(v_size * 0.7 + v_fade * 0.4, 0.0, 1.0));
	// toon bands: two steps of ripple light, and broken foam streaks near the banks
	float band = step(0.62, rip) * 0.18 + step(0.8, rip) * 0.12;
	float edge_foam = step(0.72, n2) * (1.0 - smoothstep(0.15, 0.55, v_fade)) * foam_amount;
	vec3 col = c.rgb + band + foam.rgb * edge_foam;
	ALBEDO = col;
	ROUGHNESS = 0.08;
	SPECULAR = 0.6;
	ALPHA = c.a * smoothstep(0.0, 0.35, v_fade) + edge_foam * 0.5;
	NORMAL_MAP = normalize(vec3(n1 - 0.5, n2 - 0.5, 1.6)) * 0.5 + 0.5;
}
