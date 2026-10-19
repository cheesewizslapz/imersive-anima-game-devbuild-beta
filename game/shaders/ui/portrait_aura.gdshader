shader_type canvas_item;
// Portrait aura (build lead, Oct 14, 2026; Tyler: "slow flame aura on the card, have it float, twist and distort in and
// out of reality"). For a portrait with a see-through background: flames lick off the figure's outline (a soft
// widening of its alpha), the picture floats and twists slowly, heat waves ripple it, and about every 7 s it drifts
// "out of reality" for a moment (the colours split and it fades a little). motion = 0 is the calm version
// (Reduce Motion): no float, twist, ripple or drift, only slow flames.

uniform float motion : hint_range(0.0, 1.0) = 1.0;
uniform vec4 flame_a : source_color = vec4(1.0, 0.42, 0.06, 1.0);   // deep orange
uniform vec4 flame_b : source_color = vec4(1.0, 0.86, 0.38, 1.0);   // hot gold
uniform float aura_width = 0.05;      // how far the flames reach, in texture widths
uniform float aura_strength = 2.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int k = 0; k < 4; k++) { v += a * vnoise(p); p *= 2.03; a *= 0.5; }
	return v;
}

void fragment() {
	float t = TIME;
	vec2 uv = UV;
	// float: a slow bob; twist: a small swirl around the middle that fades toward the edges
	uv.y += sin(t * 0.6) * 0.008 * motion;
	vec2 c = uv - vec2(0.5, 0.55);
	float ang = sin(t * 0.35) * 0.035 * motion * (1.0 - clamp(length(c) * 1.6, 0.0, 1.0));
	uv = vec2(0.5, 0.55) + mat2(vec2(cos(ang), sin(ang)), vec2(-sin(ang), cos(ang))) * c;
	// distort: soft heat waves
	uv.x += (fbm(vec2(uv.y * 6.0, t * 0.4)) - 0.5) * 0.012 * motion;
	// out of reality: for about 1.5 s in every 7 s the colours split and the picture fades a little
	float cyc = fract(t / 7.0);
	float phase = smoothstep(0.75, 0.88, cyc) * (1.0 - smoothstep(0.9, 1.0, cyc)) * motion;
	float split = phase * 0.014;
	vec4 mid = texture(TEXTURE, uv);
	vec4 rs = texture(TEXTURE, uv + vec2(split, 0.0));
	vec4 bs = texture(TEXTURE, uv - vec2(split, 0.0));
	vec4 base = vec4(rs.r, mid.g, bs.b, max(mid.a, max(rs.a, bs.a)));
	// aura: how much figure is near this pixel, minus the figure itself = a band just outside the outline
	float near = 0.0;
	for (int k = 0; k < 12; k++) {
		float a = float(k) / 12.0 * 6.2831853;
		near += texture(TEXTURE, uv + vec2(cos(a), sin(a) * 0.72) * aura_width).a;
		near += texture(TEXTURE, uv + vec2(cos(a + 0.26), sin(a + 0.26) * 0.72) * aura_width * 0.5).a;
	}
	near /= 24.0;
	float outside = clamp(near * 1.6 - base.a, 0.0, 1.0);
	// flames rise: noise scrolled upward, flickering
	float n = fbm(vec2(uv.x * 9.0, uv.y * 5.0 + t * 0.5));
	float flame = smoothstep(0.28, 0.75, n) * outside * aura_strength;
	float flick = 0.82 + 0.18 * sin(t * 3.1 + n * 6.0);
	vec3 fcol = mix(flame_a.rgb, flame_b.rgb, n) * flame * flick;
	vec3 col = base.rgb * base.a + fcol;            // pre-multiplied
	float alpha = clamp(base.a + flame * 0.9, 0.0, 1.0);
	alpha *= 1.0 - phase * 0.3;
	COLOR = vec4(col / max(alpha, 0.001), alpha);
}
