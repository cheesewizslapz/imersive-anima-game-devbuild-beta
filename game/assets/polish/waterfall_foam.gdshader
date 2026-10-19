// Waterfall foam ring (hub_polish, Oct 11, 2026): where the falling ribbon hits the plunge pool. A flat disc
// on the water; foam bands roll outward from the impact line in flat anime white and pale cyan, breaking up
// with distance. Cut-out (alpha scissor): no transparency sorting, one draw call. Lit in toon bands, so it
// dims at night with everything else.
// Needs the shared shader globals anima_time and night_amount.
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

#include "res://look/anima_toon/toon_light.gdshaderinc"

global uniform float anima_time;
global uniform float night_amount;

uniform float fall_half_width = 3.6;          // metres: half the width of the falling water (along local X)
uniform float core_radius = 1.6;              // metres of solid white churn around the impact line
uniform float reach = 9.0;                    // metres: foam is gone by here
uniform float ring_spacing = 1.6;             // metres between foam bands
uniform float ring_speed = 0.9;               // metres per second outward
uniform vec3 foam_color : source_color = vec3(0.97, 1.0, 1.0);
uniform vec3 foam_shade_color : source_color = vec3(0.62, 0.9, 0.96);

varying vec3 v_local;

float wf_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float wf_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(wf_hash(i), wf_hash(i + vec2(1.0, 0.0)), f.x), mix(wf_hash(i + vec2(0.0, 1.0)), wf_hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_local = VERTEX;
}

void fragment() {
	float clock = anima_time > 0.0 ? anima_time : TIME;
	vec2 p = v_local.xz;
	// distance to the impact line (a segment along local X), wobbled
	vec2 q = vec2(max(abs(p.x) - fall_half_width, 0.0), p.y);
	float d = length(q) + (wf_noise(p * 0.9 + clock * 0.4) - 0.5) * 0.9;
	float core = 1.0 - step(core_radius, d);
	// rolling bands
	float band = fract(d / ring_spacing - clock * ring_speed / ring_spacing);
	float width = mix(0.55, 0.12, clamp(d / reach, 0.0, 1.0));
	float rings = step(band, width) * step(core_radius, d);
	// break the bands into clumps further out
	float breakup = wf_noise(vec2(atan(p.y, p.x + 0.001) * 4.0, d * 0.7 - clock * 0.5));
	rings *= step(mix(0.0, 0.75, clamp((d - core_radius) / (reach - core_radius), 0.0, 1.0)), breakup);
	float fade = 1.0 - step(reach, d);
	float a = max(core, rings) * fade;
	// a darker cyan rim inside the bands (flat two-tone)
	float shade = step(0.6, fract(band + 0.5)) * (1.0 - core);
	ALBEDO = mix(foam_color, foam_shade_color, shade * 0.6);
	ALPHA = a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
	NORMAL = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
}

void light() {
	DIFFUSE_LIGHT += toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
}
