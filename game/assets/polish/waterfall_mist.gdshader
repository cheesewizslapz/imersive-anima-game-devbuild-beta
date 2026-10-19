// Waterfall mist (hub_polish, Oct 11, 2026): soft puffs that rise from where the waterfall lands, drawn as
// camera-facing cards in one mesh (one draw call). Anime look: each puff is a flat shape in two opacity steps
// with a crisp edge (no smoky gradients), pale cyan-white, dimmed at night.
// Per puff (all 4 corners of its quad): VERTEX = its centre, UV = the corner, UV2.x = its size in metres,
// COLOR = phase, rise cycles per second, sideways drift, shape seed.
// Needs the shared shader globals anima_time and night_amount.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, skip_vertex_transform, shadows_disabled;

global uniform float anima_time;
global uniform float night_amount;

uniform vec3 mist_color : source_color = vec3(0.93, 0.99, 1.0);
uniform vec3 mist_shade_color : source_color = vec3(0.70, 0.90, 0.97);
uniform vec3 mist_night_color : source_color = vec3(0.30, 0.36, 0.55);
uniform float rise = 6.0;                    // metres a puff rises over its life
uniform float opacity : hint_range(0.0, 1.0) = 0.6;
uniform float fade_distance = 260.0;         // puffs thin out beyond this (they read as a haze far away)

varying float v_life;
varying float v_seed;
varying float v_dist;

void vertex() {
	float clock = anima_time > 0.0 ? anima_time : TIME;
	vec3 centre = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float life = fract(clock * COLOR.g * 0.25 + COLOR.r);
	v_life = life;
	v_seed = COLOR.a;
	float drift = COLOR.b * 2.0 - 1.0;
	centre.y += life * rise;
	centre.x += drift * life * 1.6;
	centre.z += drift * life * 0.8;
	float s = UV2.x * (0.55 + 0.7 * life);
	vec2 corner = UV - 0.5;
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	vec3 world = centre + (right * corner.x + up * corner.y) * s;
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
	v_dist = length(world - INV_VIEW_MATRIX[3].xyz);
}

float mist_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float mist_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mist_hash(i), mist_hash(i + vec2(1.0, 0.0)), f.x), mix(mist_hash(i + vec2(0.0, 1.0)), mist_hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	float ang = atan(c.y, c.x);
	// a cloud-like blob: a circle with three to five soft bumps around its edge
	float bumps = 0.78 + 0.16 * sin(ang * 3.0 + v_seed * 20.0) + 0.08 * sin(ang * 5.0 + v_seed * 7.0);
	float r = length(c) / bumps;
	float outer = 1.0 - smoothstep(0.92, 0.97, r);
	float inner = 1.0 - smoothstep(0.55, 0.6, r + (mist_noise(c * 3.0 + v_seed * 9.0) - 0.5) * 0.25);
	float life_fade = smoothstep(0.0, 0.18, v_life) * (1.0 - smoothstep(0.62, 1.0, v_life));
	float far = 1.0 - smoothstep(fade_distance * 0.6, fade_distance, v_dist);
	vec3 col = mix(mist_shade_color, mist_color, inner);
	col = mix(col, mist_night_color, clamp(night_amount, 0.0, 1.0) * 0.85);
	ALBEDO = col;
	ALPHA = (outer * 0.6 + inner * 0.4) * opacity * life_fade * mix(0.45, 1.0, far);
}
