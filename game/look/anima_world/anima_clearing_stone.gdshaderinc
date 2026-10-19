// Anima clearing stone (hub_polish, Oct 11, 2026): the pale cream cracked stone of the hub clearing, like the
// outside reference (outside_11B.png), painted over the terrain inside a wobbly circle:
//   cream flagstones with dark crack lines (two Voronoi layers: big slabs + hairline cracks), a darker tan rim
//   where the stone ends, a thin dark line, then mossy grass out to the edge of the painted clearing colour;
//   a worn earth band under the stepping-stone path (keeps the path readable) and the dirt trails kept.
// Off by default (clearing_strength = 0): the hub turns it on when the game starts (scripts/terrain_params.gd),
// so other terrains that use terrain3d_toon.gdshader (the Nile region) are unchanged.
// It paints over the final ground colour (after Terrain3D's colour map) and fades back into it between
// clearing_radius + 4 m and clearing_reach, so there is no seam. Where a biome map is bound, only its cream
// clearing colour is painted (a white or missing map counts as "clearing everywhere", the fade still applies).
// Needs anima_world_noise.gdshaderinc and anima_terrain_paint.gdshaderinc included first (it reads the biome
// map and the grass colours from there). Cost inside the clearing only: 2 x 18 small hashes + 4 value noises
// per pixel; outside the clearing one distance check.

group_uniforms clearing_stone;
uniform float clearing_strength : hint_range(0.0, 1.0) = 0.0;     // 0 = off (default), 1 = on
uniform vec2 clearing_centre = vec2(0.0, 26.0);                  // world x, z
uniform float clearing_radius = 23.0;                            // metres to the stone's edge (before wobble)
uniform float clearing_wobble = 2.4;                             // metres the edge wanders
uniform float clearing_reach = 33.0;                             // the moss fades back into the ground colour by here
uniform vec3 stone_color : source_color = vec3(0.93, 0.83, 0.60);
uniform vec3 stone_dark_color : source_color = vec3(0.86, 0.74, 0.52);
uniform vec3 stone_light_color : source_color = vec3(0.97, 0.89, 0.68);
uniform vec3 stone_rim_color : source_color = vec3(0.76, 0.58, 0.38);
uniform vec3 crack_color : source_color = vec3(0.46, 0.27, 0.16);
uniform vec3 edge_line_color : source_color = vec3(0.30, 0.25, 0.14);
uniform vec3 path_earth_color : source_color = vec3(0.70, 0.55, 0.38);
uniform vec3 trail_color : source_color = vec3(0.82, 0.67, 0.46);
uniform vec3 moss_base_color : source_color = vec3(0.22, 0.54, 0.27);
uniform float slab_size = 3.4;                                   // metres across a big slab
uniform float crack_width = 0.05;                                // metres (main cracks)
uniform float hairline_size = 1.35;
uniform float hairline_width = 0.028;
uniform float rim_width = 1.5;                                   // metres of darker tan at the stone's edge
// path (door -> centre -> gazebo) and trails (both sides), as segments x0, z0, x1, z1 in world metres
uniform vec4 path_a = vec4(0.0, 13.0, 0.0, 26.0);
uniform vec4 path_b = vec4(0.0, 26.0, -10.6, 26.0);
uniform float path_half_width = 1.45;
uniform vec4 trail_a = vec4(-18.0, 26.0, -48.7, 32.2);
uniform vec4 trail_b = vec4(18.0, 26.0, 48.6, 18.9);
uniform float trail_half_width = 2.2;
group_uniforms;

vec2 cs_hash22(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

// Voronoi with distance to the nearest cell border (in cell units) and the cell's random id.
// 3 x 3 search both times (jitter kept at 0.8 so borders stay right in practice).
vec2 cs_voronoi(vec2 p) {
	vec2 n = floor(p);
	vec2 f = fract(p);
	vec2 mg = vec2(0.0);
	vec2 mr = vec2(0.0);
	float md = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 r = g + 0.1 + cs_hash22(n + g) * 0.8 - f;
			float d = dot(r, r);
			if (d < md) {
				md = d;
				mr = r;
				mg = g;
			}
		}
	}
	md = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = mg + vec2(float(i), float(j));
			vec2 r = g + 0.1 + cs_hash22(n + g) * 0.8 - f;
			vec2 dr = r - mr;
			if (dot(dr, dr) > 0.00001) {
				md = min(md, dot(0.5 * (mr + r), normalize(dr)));
			}
		}
	}
	return vec2(md, aw_hash12(n + mg));
}

float cs_seg_dist(vec2 p, vec4 s) {
	vec2 a = s.xy;
	vec2 ab = s.zw - s.xy;
	float t = clamp(dot(p - a, ab) / max(dot(ab, ab), 0.0001), 0.0, 1.0);
	return length(p - a - ab * t);
}

// A crisp painted line `width` metres wide at distance `d` metres from its middle; thinner than a pixel fades
// instead of shimmering.
float cs_line(float d, float width) {
	float fw = max(fwidth(d), 0.00001);
	return (1.0 - aw_aastep(width, d, fw)) * clamp(width * 1.6 / fw, 0.0, 1.0);
}

// wp = world position, col = the painted ground colour so far. Returns the new albedo.
vec3 aw_clearing_stone(vec3 wp, vec3 col) {
	if (clearing_strength <= 0.0) {
		return col;
	}
	vec2 xz = wp.xz;
	float d = length(xz - clearing_centre);
	if (d > clearing_reach) {
		return col;
	}
	// only over the painted clearing colour (cream, high blue in the biome map): grass and trails stay
	vec2 buv = (xz - biome_map_origin) / biome_map_size;
	vec3 bm = textureLod(biome_map, buv, 0.0).rgb;
	float cream = smoothstep(0.17, 0.26, bm.b);

	float wob = (aw_fbm2(xz * 0.07 + vec2(5.3, 1.7)) - 0.5) * 2.0 * clearing_wobble
			+ (aw_vnoise2(xz * 0.55) - 0.5) * 0.5;
	float e = d + wob - clearing_radius;                          // < 0 on the stone
	float fw_e = max(fwidth(e), 0.0001);
	float on_stone = 1.0 - aw_aastep(0.0, e, fw_e);

	// painted tone blotches (same noise as the grass, so patches feel like one painter)
	float n_tone = aw_ground_tone_noise(xz, patch_scale * 1.4);
	float fw_t = fwidth(n_tone);
	float t_dark = 1.0 - aw_aastep(0.38, n_tone, fw_t);
	float t_light = aw_aastep(0.66, n_tone, fw_t);

	// --- stone
	vec2 warp = vec2(aw_vnoise2(xz * 0.31), aw_vnoise2(xz * 0.31 + vec2(13.7, 4.1))) - 0.5;
	vec2 v1 = cs_voronoi((xz + warp * 1.1) / slab_size);
	vec2 v2 = cs_voronoi((xz + warp * 0.6 + vec2(37.0, 11.0)) / hairline_size);
	vec3 stone = mix(mix(stone_color, stone_dark_color, t_dark), stone_light_color, t_light);
	stone *= 1.0 - 0.05 * step(0.62, v1.y) + 0.03 * step(0.88, v1.y);   // slab to slab tone change
	float d1 = v1.x * slab_size;
	float d2 = v2.x * hairline_size;
	stone = mix(stone, stone * 0.91, 1.0 - smoothstep(0.0, 0.16, d1));   // slab edges dip a little
	float hair_mask = aw_aastep(0.52, aw_vnoise2(xz * 0.45 + vec2(3.0, 9.0)), 0.04);
	float crack = max(cs_line(d1, crack_width), cs_line(d2, hairline_width) * hair_mask);
	// rim: darker tan toward the edge, in two painted steps
	float rim1 = aw_aastep(-rim_width, e, fw_e);
	float rim2 = aw_aastep(-rim_width * 0.42, e, fw_e);
	stone = mix(stone, mix(stone, stone_rim_color, 0.55), rim1);
	stone = mix(stone, stone_rim_color, rim2);
	crack *= 1.0 - rim2;
	stone = mix(stone, crack_color, crack);

	// --- moss outside the stone (matches the jungle's own grass tones)
	vec3 g = moss_base_color;
	vec3 base = max(grass_color, vec3(0.01));
	vec3 moss = mix(mix(g, g * grass_dark_color / base, t_dark), g * grass_light_color / base, t_light);
	float edge_line = 1.0 - aw_aastep(0.32 + (aw_vnoise2(xz * 1.7) - 0.5) * 0.2, e, fw_e);   // thin dark line
	moss = mix(moss, edge_line_color, edge_line);

	vec3 cleared = mix(moss, stone, on_stone);

	// --- trails (dirt) and the worn earth band under the stepping-stone path
	float pw = (aw_vnoise2(xz * 0.9) - 0.5) * 0.5;
	float trail_d = min(cs_seg_dist(xz, trail_a), cs_seg_dist(xz, trail_b)) + pw;
	float trail = (1.0 - aw_aastep(trail_half_width, trail_d, fwidth(trail_d))) * aw_aastep(-rim_width, e, fw_e);
	vec3 trail_col = trail_color * mix(1.0, 0.88, t_dark);
	cleared = mix(cleared, trail_col, trail);
	float path_d = min(cs_seg_dist(xz, path_a), cs_seg_dist(xz, path_b)) + pw;
	float path = 1.0 - aw_aastep(path_half_width, path_d, fwidth(path_d));
	vec3 path_col = mix(path_earth_color, path_earth_color * 0.86, t_dark);
	path_col = mix(path_col, crack_color, cs_line(d1, crack_width) * 0.6);
	cleared = mix(cleared, path_col, path);

	float keep = 1.0 - smoothstep(clearing_radius + 4.0, clearing_reach, d + wob * 0.5);   // soft hand-over to the ground colour
	return mix(col, cleared, cream * clearing_strength * keep);
}
