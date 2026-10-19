// Anima terrain paint (Claude, Oct 11, 2026): the painted-ground colouring shared by toon_terrain.gdshader
// (any terrain mesh) and terrain3d_toon.gdshader (the Terrain3D add-on), so both look the same.
// Colour from height and steepness: wet and dry sand at the shore, grass, a "high" colour further up,
// rock on steep slopes (triplanar), snow on high gentle ground; optional biome colour map; painted blotches
// in 2-3 flat tones (crisp, never smooth gradients) plus two optional moss colours.
// Needs anima_world_noise.gdshaderinc included first. Call aw_terrain_paint() from fragment() only.

group_uniforms heights;
uniform float water_level = 0.0;
uniform float sand_height = 1.4;                       // metres above the water that stay sand
uniform float wet_sand_height = 0.3;                   // darker wet strip right at the water line
uniform float rock_slope : hint_range(0.0, 1.0) = 0.3;  // steepness where ground turns to rock (0 flat .. 1 vertical)
uniform float high_height = 28.0;                      // above this, grass turns to the high colour
uniform float snow_height = 60.0;
uniform float snow_max_slope : hint_range(0.0, 1.0) = 0.45;
uniform float edge_wobble = 1.0;                       // metres the zone borders wander (painted look)

group_uniforms colours;
uniform vec3 sand_color : source_color = vec3(0.96, 0.87, 0.62);
uniform vec3 wet_sand_color : source_color = vec3(0.80, 0.70, 0.50);
uniform vec3 underwater_color : source_color = vec3(0.42, 0.76, 0.70);
uniform vec3 grass_color : source_color = vec3(0.38, 0.72, 0.27);
uniform vec3 grass_dark_color : source_color = vec3(0.25, 0.57, 0.25);
uniform vec3 grass_light_color : source_color = vec3(0.57, 0.82, 0.31);
uniform vec3 high_color : source_color = vec3(0.62, 0.66, 0.43);
uniform vec3 rock_color : source_color = vec3(0.56, 0.55, 0.62);
uniform vec3 rock_dark_color : source_color = vec3(0.40, 0.39, 0.50);
uniform vec3 rock_light_color : source_color = vec3(0.71, 0.70, 0.75);
uniform vec3 snow_color : source_color = vec3(0.96, 0.97, 1.0);
uniform float cliff_rim : hint_range(0.0, 0.15) = 0.05; // dark grass line where the ground tips over into rock

group_uniforms patches;
uniform float patch_scale = 0.06;                      // 1/metres: painted tone blotches (smaller = bigger)
uniform float patch_dark : hint_range(0.0, 1.0) = 0.40; // noise below this = dark tone
uniform float patch_light : hint_range(0.0, 1.0) = 0.62; // noise above this = light tone
uniform vec3 moss_a_color : source_color = vec3(0.20, 0.78, 0.70);
uniform float moss_a_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec3 moss_b_color : source_color = vec3(0.86, 0.30, 0.70);
uniform float moss_b_amount : hint_range(0.0, 1.0) = 0.0;
uniform float moss_scale = 0.11;

group_uniforms rock;
uniform float rock_plate_scale = 0.2;                  // triplanar painted plates on cliffs (1/metres)
uniform float strata_spacing = 2.4;                    // metres between painted ledge lines (0 = off)
uniform sampler2D rock_texture : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform float rock_texture_scale = 0.15;               // optional texture, mapped triplanar

group_uniforms biome_map;
uniform int biome_map_mode : hint_enum("Off", "World XZ", "Equirect (round planet)") = 0;
uniform sampler2D biome_map : source_color, filter_linear, repeat_enable, hint_default_white;
uniform vec2 biome_map_origin = vec2(-512.0, -512.0);  // World XZ: world position of the map's corner
uniform vec2 biome_map_size = vec2(1024.0, 1024.0);    // World XZ: metres the map covers
uniform float biome_map_strength : hint_range(0.0, 1.0) = 1.0;

group_uniforms round_world;
uniform bool spherical_world = false;                  // a round planet: "up" points away from planet_center
uniform vec3 planet_center = vec3(0.0);
uniform float planet_radius = 1000.0;
group_uniforms;

// wp = world position, wn = world normal (normalised). Returns the flat albedo colour.
vec3 aw_terrain_paint(vec3 wp, vec3 wn) {
	vec3 up = spherical_world ? normalize(wp - planet_center) : vec3(0.0, 1.0, 0.0);
	float height = spherical_world ? length(wp - planet_center) - planet_radius : wp.y;
	float slope = 1.0 - clamp(dot(wn, up), 0.0, 1.0);

	// Noise for the painted blotches (flat worlds use cheaper 2D noise on XZ).
	float n_tone;
	float n_ma;
	float n_mb;
	float n_edge;
	if (spherical_world) {
		n_tone = aw_fbm3(wp * patch_scale + 41.0);
		n_ma = aw_fbm3(wp * moss_scale + 7.0);
		n_mb = aw_fbm3(wp * moss_scale * 1.3 + 91.0);
		n_edge = aw_vnoise3(wp * 0.35);
	} else {
		n_tone = aw_ground_tone_noise(wp.xz, patch_scale);
		n_ma = aw_fbm2(wp.xz * moss_scale + vec2(7.0, 3.0));
		n_mb = aw_fbm2(wp.xz * moss_scale * 1.3 + vec2(91.0, 17.0));
		n_edge = aw_vnoise2(wp.xz * 0.35);
	}
	float fw_tone = fwidth(n_tone);
	float fw_ma = fwidth(n_ma);
	float fw_mb = fwidth(n_mb);
	float wob = (n_edge - 0.5) * 2.0 * edge_wobble;   // metres, wanders the zone borders
	float fw_h = fwidth(height + wob);
	float fw_s = fwidth(slope);

	// Grass tones (optionally from the biome map; dark and light keep their relation to the base).
	vec3 g = grass_color;
	vec3 g_dark = grass_dark_color;
	vec3 g_light = grass_light_color;
	if (biome_map_mode != 0) {
		vec2 buv;
		if (biome_map_mode == 1) {
			buv = (wp.xz - biome_map_origin) / biome_map_size;
		} else {
			vec3 d = normalize(wp - planet_center);
			buv = vec2(atan(d.x, d.z) / TAU + 0.5, 0.5 - asin(clamp(d.y, -1.0, 1.0)) / PI);
		}
		vec3 bm = textureLod(biome_map, buv, 0.0).rgb;   // no mipmaps: no seam where the map wraps
		vec3 base = max(grass_color, vec3(0.01));
		g = mix(g, bm, biome_map_strength);
		g_dark = mix(g_dark, bm * grass_dark_color / base, biome_map_strength);
		g_light = mix(g_light, bm * grass_light_color / base, biome_map_strength);
	}
	float t_dark = 1.0 - aw_aastep(patch_dark, n_tone, fw_tone);
	float t_light = aw_aastep(patch_light, n_tone, fw_tone);
	vec3 col = mix(mix(g, g_dark, t_dark), g_light, t_light);

	// Alien moss blotches.
	float moss_a = aw_aastep(mix(0.80, 0.42, moss_a_amount), n_ma, fw_ma) * step(0.001, moss_a_amount);
	float moss_b = aw_aastep(mix(0.82, 0.45, moss_b_amount), n_mb, fw_mb) * step(0.001, moss_b_amount);
	col = mix(col, moss_a_color * mix(1.0, 0.82, t_dark), moss_a);
	col = mix(col, moss_b_color * mix(1.0, 0.85, t_dark), moss_b * (1.0 - moss_a));

	// High ground.
	float tone_ratio = mix(1.0, 0.86, t_dark) * mix(1.0, 1.1, t_light);
	col = mix(col, high_color * tone_ratio, aw_aastep(high_height, height + wob * 3.0, fw_h * 3.0));

	// Sand: dry, then a wet strip at the water line, then tinted under the water.
	float above_water = height - water_level;
	vec3 sand = sand_color * mix(1.0, 0.95, t_dark);
	sand = mix(sand, wet_sand_color, 1.0 - aw_aastep(wet_sand_height, above_water + wob * 0.15, fw_h));
	sand = mix(sand, underwater_color, 1.0 - aw_aastep(-0.35, above_water + wob * 0.1, fw_h));
	sand = mix(sand, underwater_color * 0.8, 1.0 - aw_aastep(-1.4, above_water + wob * 0.3, fw_h));
	col = mix(col, sand, 1.0 - aw_aastep(sand_height, above_water + wob * 0.5, fw_h));

	// Rock on steep ground: triplanar painted plates and ledge lines.
	float rock_edge = rock_slope + wob * 0.04;
	float rock = aw_aastep(rock_edge, slope, fw_s);
	col = mix(col, col * 0.72, aw_aastep(rock_edge - cliff_rim, slope, fw_s) * (1.0 - rock));
	vec3 tw = pow(abs(wn), vec3(4.0));
	tw /= (tw.x + tw.y + tw.z);
	float plates = aw_vnoise2(wp.zy * rock_plate_scale) * tw.x
			+ aw_vnoise2(wp.xz * rock_plate_scale + 3.1) * tw.y
			+ aw_vnoise2(wp.xy * rock_plate_scale + 7.7) * tw.z;
	float fw_p = fwidth(plates);
	vec3 rc = mix(rock_dark_color, rock_color, aw_aastep(0.40, plates, fw_p));
	rc = mix(rc, rock_light_color, aw_aastep(0.66, plates, fw_p));
	if (strata_spacing > 0.0) {
		float ledge = fract((height + (n_edge - 0.5) * 0.9) / strata_spacing);
		rc = mix(rc, rock_dark_color * 0.85, 1.0 - aw_aastep(0.1, ledge, fwidth(ledge) + 0.001));
	}
	vec3 tex = texture(rock_texture, wp.zy * rock_texture_scale).rgb * tw.x
			+ texture(rock_texture, wp.xz * rock_texture_scale).rgb * tw.y
			+ texture(rock_texture, wp.xy * rock_texture_scale).rgb * tw.z;
	col = mix(col, rc * tex, rock);

	// Snow on high, gentle ground.
	float snow = aw_aastep(snow_height, height + wob * 2.0, fw_h * 2.0) * (1.0 - aw_aastep(snow_max_slope, slope, fw_s));
	col = mix(col, snow_color * mix(1.0, 0.92, t_dark), snow);

	return col;
}
