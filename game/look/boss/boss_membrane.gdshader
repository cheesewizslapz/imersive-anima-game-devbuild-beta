// Boss wing membrane: translucent, torn-edged, colour-shifting sheet with glowing veins.
shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_opaque;

uniform vec4 tint_a : source_color = vec4(0.25, 0.05, 0.6, 1.0);
uniform vec4 tint_b : source_color = vec4(1.0, 0.2, 0.7, 1.0);
uniform float tear : hint_range(0.0, 1.0) = 0.22;
uniform float glow : hint_range(0.0, 8.0) = 1.8;
uniform float flare : hint_range(0.0, 4.0) = 0.0;
varying vec3 lpos;
void vertex() { lpos = VERTEX; }

float h(vec2 p) {
	return fract(sin(dot(floor(p), vec2(127.1, 311.7))) * 43758.5453);
}
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	vec2 q = lpos.xy * 0.9 + lpos.z * 0.5;
	float n = vn(q * 1.7) * 0.6 + vn(q * 4.1 + 7.0) * 0.4;
	if (n < tear * (0.6 + 0.6 * sin(lpos.x * 0.2))) { discard; }
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.2);
	float sweep = 0.5 + 0.5 * sin(lpos.x * 0.4 + lpos.y * 0.2 + TIME * 0.8);
	vec3 col = mix(tint_a.rgb, tint_b.rgb, clamp(sweep * 0.7 + fres * 0.6, 0.0, 1.0));
	float vein = smoothstep(0.7, 0.95, vn(q * 2.6 + TIME * 0.05));
	ALBEDO = col * 0.6;
	ALPHA = clamp(0.55 + fres * 0.4, 0.0, 0.95);
	EMISSION = col * (0.5 + glow * vein + flare) + tint_b.rgb * fres * 0.8;
	ROUGHNESS = 1.0;
}
