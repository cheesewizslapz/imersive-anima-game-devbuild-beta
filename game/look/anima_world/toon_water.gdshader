// Anima toon water (Claude, Oct 11, 2026): alien-coloured water in flat painted bands for oceans,
// lakes and rivers. Teal-cyan shallows to deep blue-violet (all configurable), crisp foam lines where it
// meets the shore (read from the depth texture), 2-tone wave highlight streaks that drift with the flow,
// gentle up-and-down vertex waves, banded toon light with hard sun sparkles, see-through in the shallows.
// Needs the shared shader globals anima_time and night_amount (falls back to TIME in the editor).
//
// Cost: one depth-texture read and ~5 small noise lookups per pixel; no screen-texture copy (no refraction),
// no reflection probe (the sky reflection is a painted colour toward grazing angles).
// Rivers: give the mesh UVs in metres (UV.x across, UV.y downstream) and tick flow_along_uv.
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, world_vertex_coords;

#include "anima_world_noise.gdshaderinc"
#include "anima_world_light.gdshaderinc"

global uniform float anima_time;
global uniform float night_amount;

uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

group_uniforms colour;
uniform vec3 shallow_color : source_color = vec3(0.30, 0.93, 0.86);
uniform vec3 mid_color : source_color = vec3(0.09, 0.66, 0.86);
uniform vec3 deep_color : source_color = vec3(0.13, 0.27, 0.78);
uniform float shallow_depth = 0.7;                           // metres of water where the shallow band ends
uniform float deep_depth = 3.5;                              // metres where the deep colour starts
uniform float band_wobble : hint_range(0.0, 1.0) = 0.35;     // painted, wavy band edges
uniform float shallow_alpha : hint_range(0.0, 1.0) = 0.7;    // see-through near the shore
uniform float clear_depth = 1.6;                             // metres of water until fully opaque
uniform vec3 reflect_color : source_color = vec3(0.72, 0.91, 1.0);       // far water picks up the sky
uniform vec3 reflect_night_color : source_color = vec3(0.26, 0.18, 0.46);
uniform float reflect_amount : hint_range(0.0, 1.0) = 0.32;

group_uniforms foam;
uniform vec3 foam_color : source_color = vec3(0.96, 1.0, 1.0);
uniform float foam_width = 0.8;            // metres from the shore covered by the solid foam line
uniform float foam_wave_reach = 4.0;       // metres from the shore where the rolling foam lines start
uniform float foam_wave_speed = 0.35;      // how fast the lines roll in
uniform float foam_line_width = 0.22;      // metres (0 = no rolling lines, e.g. rivers)
uniform float foam_break : hint_range(0.0, 1.0) = 0.4;   // gaps in the rolling lines (0 = solid)
uniform float foam_min_slope = 0.08;       // flattest shore bed assumed (keeps very flat shelves from foaming far out)
uniform float foam_max_depth = 1.5;        // no foam in water deeper than this (stops lines at sudden drops, e.g. a mesh edge)

group_uniforms waves;
uniform float wave_height = 0.12;          // metres the surface moves up and down
uniform float wave_length = 14.0;          // metres
uniform float wave_speed = 1.0;
uniform vec3 highlight_color : source_color = vec3(0.93, 1.0, 1.0);
uniform vec3 highlight_mid_color : source_color = vec3(0.50, 0.92, 0.98);
uniform float highlight_scale = 0.22;      // pattern frequency (bigger = smaller streaks)
uniform float highlight_amount : hint_range(0.0, 1.0) = 0.5;
uniform float highlight_dashes : hint_range(0.0, 1.0) = 0.6;   // share of each streak that is kept (breaks lines into dashes)
uniform float streak_stretch = 0.6;        // >1 streaks run along the flow, <1 across it
uniform float highlight_fade_distance = 140.0;   // streaks fade out by here (they would flicker further away)
uniform vec2 flow_direction = vec2(1.0, 0.25);
uniform float flow_speed = 0.25;           // m/s the streaks drift
uniform bool flow_along_uv = false;        // rivers: UV.x across, UV.y downstream, both in metres
uniform float ripple_strength : hint_range(0.0, 1.0) = 0.25;  // small normal wobble that breaks up the sparkles
uniform float glint_amount : hint_range(0.0, 4.0) = 1.2;     // hard sun sparkles
uniform float glint_size : hint_range(0.0, 1.0) = 0.25;

varying vec3 v_world;
varying vec3 v_wnormal;

void vertex() {
	// world_vertex_coords: VERTEX and NORMAL are already in world space here.
	float t = (anima_time > 0.0 ? anima_time : TIME) * wave_speed;
	float k = TAU / max(wave_length, 0.1);
	vec2 d1 = normalize(vec2(1.0, 0.35));
	vec2 d2 = normalize(vec2(-0.45, 1.0));
	float p1 = k * dot(d1, VERTEX.xz) - t * 1.1;
	float p2 = k * 1.73 * dot(d2, VERTEX.xz) - t * 1.6;
	float h = wave_height * (0.62 * sin(p1) + 0.38 * sin(p2));
	vec2 grad = wave_height * (0.62 * cos(p1) * k * d1 + 0.38 * cos(p2) * k * 1.73 * d2);
	VERTEX.y += h;
	NORMAL = normalize(vec3(-grad.x, 1.0, -grad.y));
	v_world = VERTEX;
	v_wnormal = NORMAL;
}

void fragment() {
	float t = anima_time > 0.0 ? anima_time : TIME;
	float night = clamp(night_amount, 0.0, 1.0);

	// How much water is under this pixel (vertical metres), from the depth of what is behind it.
	float raw = texture(depth_texture, SCREEN_UV).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(SCREEN_UV, raw) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, raw);
#endif
	vec4 vpos = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	vpos.xyz /= vpos.w;
	vec3 floor_world = (INV_VIEW_MATRIX * vec4(vpos.xyz, 1.0)).xyz;
	float depth = max(v_world.y - floor_world.y, 0.0);
	float fwd_raw = fwidth(depth);
	float view_dist = length(VERTEX);

	// Flow space in metres: x across the flow, y along it.
	vec2 fc;
	vec2 fdir;
	if (flow_along_uv) {
		fc = UV;
		fdir = vec2(0.0, 1.0);
	} else {
		fdir = normalize(flow_direction + vec2(0.0001));
		fc = vec2(dot(v_world.xz, vec2(-fdir.y, fdir.x)), dot(v_world.xz, fdir));
	}
	vec2 flow = vec2(0.0, t * flow_speed);

	// Painted depth bands: shallow, mid, deep.
	float wob = (aw_vnoise2(fc * 0.16 + vec2(t * 0.02, 0.0)) - 0.5) * band_wobble;
	float dband = depth * (1.0 + wob);
	float fwb = min(fwidth(dband), 0.25);   // capped: at sudden drops (a mesh edge) fwidth explodes and would smear the bands
	vec3 col = shallow_color;
	col = mix(col, mid_color, aw_aastep(shallow_depth, dband, fwb));
	col = mix(col, deep_color, aw_aastep(deep_depth, dband, fwb));

	// 2-tone highlight streaks: thin lines where two drifting noise layers cross.
	vec2 q = vec2(fc.x, fc.y / max(streak_stretch, 0.05)) * highlight_scale;
	float n1 = aw_vnoise2(q - flow * highlight_scale / max(streak_stretch, 0.05));
	float n2 = aw_vnoise2(q * 1.37 + vec2(5.2, 1.3) + vec2(t * 0.05, -t * flow_speed * highlight_scale * 0.6));
	float ridge = 1.0 - abs(n1 - n2) * 2.0;
	float fwr = fwidth(ridge);
	// break the lines into dashes, and fade them out where they get thinner than a pixel (no shimmer)
	float dash = aw_aastep(1.0 - highlight_dashes, aw_vnoise2(q * 0.55 + vec2(11.0, 4.0) - flow * highlight_scale * 0.3), 0.04);
	float near = (1.0 - smoothstep(highlight_fade_distance * 0.5, highlight_fade_distance, view_dist))
			* (1.0 - smoothstep(0.12, 0.35, fwr));
	float h_mid = aw_aastep(1.0 - 0.2 * highlight_amount, ridge, fwr) * near * mix(1.0, dash, 0.5);
	float h_hi = aw_aastep(1.0 - 0.07 * highlight_amount, ridge, fwr) * near * dash;
	col = mix(col, highlight_mid_color, h_mid);
	col = mix(col, highlight_color, h_hi);

	// Foam. Distances to the shore are in metres: the water depth divided by how steeply the bed drops
	// (measured from screen derivatives), so foam lines keep their width on flat beaches and steep banks alike.
	float m_per_px = max(length(fwidth(v_world.xz)), 0.0001);
	float bed_slope = clamp(fwd_raw / m_per_px, foam_min_slope, 2.0);
	float shore_dist = depth / bed_slope;
	float fws = fwidth(shore_dist);
	float fnoise = aw_vnoise2(fc * 1.2 + vec2(t * 0.15, 0.0));
	float shore = 1.0 - aw_aastep(foam_width * (0.6 + 0.8 * fnoise), shore_dist, fws);
	float lines = 0.0;
	for (int i = 0; i < 2; i++) {
		float ph = fract(t * foam_wave_speed * 0.25 + float(i) * 0.5);   // 0 = far out, 1 = at the shore
		float line_pos = mix(foam_wave_reach, foam_width, ph);
		float grow = smoothstep(0.0, 0.25, ph) * (1.0 - smoothstep(0.7, 1.0, ph));
		float half_w = foam_line_width * 0.5 * grow;
		float band = 1.0 - aw_aastep(half_w, abs(shore_dist - line_pos), fws);
		float gaps = step(foam_break, aw_vnoise2(fc * 0.7 + vec2(float(i) * 13.0, t * 0.05)));
		lines = max(lines, band * gaps * step(0.0001, foam_line_width));
	}
	float foam = max(shore, lines) * (1.0 - aw_aastep(foam_max_depth, depth, min(fwd_raw, 0.2)));
	col = mix(col, foam_color, foam);

	// Sky reflection toward grazing angles (a painted colour, emitted so it also reads at night).
	vec3 n_view = normalize(NORMAL);
	float fres = pow(1.0 - clamp(dot(n_view, VIEW), 0.0, 1.0), 4.0) * reflect_amount * (1.0 - foam);
	vec3 refl = mix(reflect_color, reflect_night_color, night);

	ALBEDO = col * (1.0 - fres);
	EMISSION = refl * fres * mix(0.55, 1.0, night);
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
	ALPHA = max(max(mix(shallow_alpha, 1.0, smoothstep(0.0, clear_depth, depth)), max(foam, h_hi)), fres);

	// Small ripple normal (breaks the sun sparkle into dots).
	vec3 wn = normalize(v_wnormal + vec3(n1 - 0.5, 0.0, n2 - 0.5) * ripple_strength * near);
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
}

void light() {
	DIFFUSE_LIGHT += aw_toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
	if (glint_amount > 0.0) {
		float s = dot(reflect(-LIGHT, NORMAL), VIEW);
		float edge = 1.0 - glint_size * 0.04;
		SPECULAR_LIGHT += smoothstep(edge - 0.002, edge, s) * ATTENUATION * glint_amount * LIGHT_COLOR / PI;
	}
}
