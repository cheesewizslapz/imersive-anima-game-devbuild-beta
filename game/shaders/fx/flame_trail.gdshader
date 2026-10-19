shader_type spatial;
// Living-flame sword trail (build lead, Oct 15, 2026; Tyler: "red and look like flames ... eternal flame, more alive").
// Used by assets/characters/fx/weapon_trail.gd when style = "flame". No textures: the flame body is two layers of
// value noise scrolled outward and along the swing, cut by a heat shape so the trail breaks into licking tongues.
// UV.x = age along the trail (0 = the blade now, 1 = the oldest end); UV.y = 0 at the outer flame tips, ~0.22 at the
// blade tip, 1 at the grip end. COLOR.a = the trail's strength and fade.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 core_col : source_color = vec3(1.0, 0.8, 0.42);   // white-gold heart
uniform vec3 hot_col : source_color = vec3(1.0, 0.42, 0.06);    // orange
uniform vec3 mid_col : source_color = vec3(0.92, 0.07, 0.02);   // red
uniform vec3 deep_col : source_color = vec3(0.32, 0.0, 0.03);   // dark ember red at the edges
uniform float intensity = 2.15;
uniform float tip_line = 0.22;
uniform float speed = 1.0;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float s = 0.0;
	float a = 0.55;
	for (int k = 0; k < 4; k++) {
		s += a * vnoise(p);
		p = p * 2.03 + vec2(1.7, 9.2);
		a *= 0.5;
	}
	return s;
}

void fragment() {
	float t = TIME * speed;
	float u = UV.x;
	float v = UV.y;
	// flames flow outward (toward v = 0) and stream back along the swing
	vec2 q = vec2(u * 5.0 - t * 0.8, v * 3.2 + t * 2.6);
	vec2 warp = vec2(fbm(q * 0.7 + vec2(0.0, t * 0.9)), fbm(q * 0.7 + vec2(5.2, t * 1.1)));
	float n = fbm(q + 1.6 * (warp - 0.5));
	float n2 = vnoise(vec2(u * 14.0 - t * 3.0, v * 9.0 + t * 6.0));
	// heat: hottest just inside the blade tip line, cooling toward the grip, and out into the tongues
	float inner = 1.0 - smoothstep(tip_line, 1.0, v);                 // 0 at the grip, 1 at the tip line
	float outer = smoothstep(0.0, tip_line, v);                       // 0 at the flame tips, 1 at the tip line
	float shape = (v < tip_line) ? outer * outer : pow(inner, 1.6);
	float age = pow(clamp(1.0 - u, 0.0, 1.0), 1.25);
	float heat = shape * (0.35 + 0.85 * age) + (n - 0.5) * 1.05 + (n2 - 0.5) * 0.25;
	heat *= 0.97 + 0.03 * sin(t * 8.0 + u * 7.0);                    // rolling heat instead of a strobe
	float body = smoothstep(0.18, 0.5, heat);
	if (body <= 0.001) {
		discard;
	}
	vec3 col = mix(deep_col, mid_col, smoothstep(0.18, 0.42, heat));
	col = mix(col, hot_col, smoothstep(0.42, 0.72, heat));
	col = mix(col, core_col, smoothstep(0.78, 1.08, heat));
	float a = body * COLOR.a;
	ALBEDO = col * intensity;
	ALPHA = a;
}
