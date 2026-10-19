// The relief disc's side (holo, Oct 12, 2026, round 2): a slab edge showing the cut ground. Each vertex sits on the
// disc's rim (VERTEX.xz); UV.y = 1 marks the top edge, which rises to the ground's height there (same height_tex,
// focus and relief as holo_map), UV.y = 0 the slab's bottom `depth` below the disc plane. UV.x = 2 marks the
// bottom cap. Strata bands, a bright top edge, fine scanlines; fades out as the disc curls into the globe.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always, shadows_disabled, blend_mix;

global uniform float night_amount;

uniform sampler2D height_tex : filter_linear, repeat_disable;
uniform vec2 focus_uv = vec2(0.5);
uniform float uv_per_m = 0.3846;
uniform float relief = 0.36;
uniform float depth = 0.09;
uniform float morph : hint_range(0.0, 1.0) = 0.0;
uniform vec4 earth_colour : source_color = vec4(0.06, 0.42, 0.48, 1.0);
uniform vec4 edge_colour : source_color = vec4(0.6, 1.0, 0.98, 1.0);
uniform float fade = 1.0;

varying float v_top;
varying float v_y;
varying float v_cap;

void vertex() {
	vec2 l = VERTEX.xz;
	float h = textureLod(height_tex, clamp(focus_uv + l * uv_per_m, 0.0, 1.0), 0.0).r;
	v_top = UV.y;
	v_cap = step(1.5, UV.x);
	float y = mix(-depth, h * relief, UV.y);
	VERTEX = vec3(l.x, y, l.y);
	v_y = y;
}

void fragment() {
	float night = clamp(night_amount, 0.0, 1.0);
	float vis = (1.0 - smoothstep(0.05, 0.3, morph)) * fade;
	// strata every 3 cm, darker toward the bottom; a bright line at the ground's top edge
	float strata = 0.82 + 0.18 * sin(v_y * 210.0);
	float deep = smoothstep(-depth, 0.06, v_y);
	vec3 c = earth_colour.rgb * strata * (0.55 + 0.6 * deep);
	float top = smoothstep(0.9, 1.0, v_top) * (1.0 - v_cap);
	c = mix(c, edge_colour.rgb * 1.8, top);
	float scan = 0.92 + 0.08 * sin(FRAGCOORD.y * 3.1 + TIME * 2.0);
	ALBEDO = c * scan * mix(0.85, 1.1, night) * (1.0 - v_cap * 0.6);
	ALPHA = clamp((mix(0.62, 0.9, top) * (1.0 - v_cap * 0.55)) * vis, 0.0, 1.0);
}
