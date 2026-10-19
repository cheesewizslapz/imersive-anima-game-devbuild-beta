shader_type spatial;
// Living-flame wall (build lead, Oct 15, 2026): the strip's fire for bursts, ground cuts, rings and chains.
// Same family as flame_trail.gdshader. UV.x runs along the strip in metres / height (so tongues keep their size),
// UV.y = 0 at the base, 1 at the top. `fade` dims it out; `seed` keeps two walls from flickering in step.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 core_col : source_color = vec3(1.0, 0.8, 0.42);
uniform vec3 hot_col : source_color = vec3(1.0, 0.42, 0.06);
uniform vec3 mid_col : source_color = vec3(0.92, 0.07, 0.02);
uniform vec3 deep_col : source_color = vec3(0.32, 0.0, 0.03);
uniform float intensity = 2.0;
uniform float fade = 1.0;
uniform float seed = 0.0;
uniform float rise = 2.6;
uniform float flame_height = 1.0;

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	float s = 0.0; float a = 0.55;
	for (int k = 0; k < 4; k++) { s += a * vnoise(p); p = p * 2.03 + vec2(1.7, 9.2); a *= 0.5; }
	return s;
}

void vertex() {
	// The base stays planted; intermediate rows let the rising body curl.
	float lift = pow(UV.y, 1.7);
	float phase = (VERTEX.x * 2.7 + VERTEX.z * 2.1) / max(flame_height, 0.05) + seed * 11.0;
	float curl = sin(phase - TIME * 3.8) + 0.4 * sin(phase * 2.3 + TIME * 5.1);
	VERTEX += NORMAL * curl * lift * flame_height * 0.16;
}

void fragment() {
	float t = TIME + seed * 17.0;
	vec2 q = vec2(UV.x * 3.0 + seed * 5.0, UV.y * 2.2 - t * rise);
	vec2 warp = vec2(fbm(q * 0.8 + vec2(0.0, -t * 0.7)), fbm(q * 0.8 + vec2(4.1, -t * 0.9)));
	float n = fbm(q + 1.4 * (warp - 0.5));
	float v = UV.y;
	float tongues = vnoise(vec2(UV.x * 2.1 + warp.x + sin(v * 4.0 - t) * 0.3, t * 0.85));
	float heat = pow(1.0 - v, 1.2) * (0.8 + tongues * 0.55) + (n - 0.48) * 1.45;
	heat *= smoothstep(0.0, 0.14, v);
	heat *= 0.97 + 0.03 * sin(t * 6.0 + UV.x * 3.0);
	float body = smoothstep(0.2, 0.5, heat);
	if (body <= 0.001) { discard; }
	vec3 col = mix(deep_col, mid_col, smoothstep(0.2, 0.42, heat));
	col = mix(col, hot_col, smoothstep(0.42, 0.75, heat));
	col = mix(col, core_col, smoothstep(0.85, 1.15, heat));
	ALBEDO = col * intensity;
	float base_softness = smoothstep(0.0, 0.16, v);
	float tip_softness = 1.0 - smoothstep(0.86, 1.0, v);
	ALPHA = body * fade * COLOR.a * base_softness * tip_softness;
}
