// Hollowmaw canyon terrain for the Terrain3D add-on (Claude, Oct 11, 2026).
// The anima toon terrain (res://look/anima_world/terrain3d_toon.gdshader: same Terrain3D plumbing, built on
// Terrain3D 1.0's MIT-licensed example shaders by Cory Petkovsek, Roope Palmroos and contributors) plus what a
// layered canyon needs:
//   - rock layers painted by HEIGHT from a palette strip (1 texel per metre), so every cliff shows crisp bands
//     whatever its steepness (a 1 m colour map smears on near-vertical faces);
//   - strong ink ledge lines where one layer meets the next (thin lighter lines between sub-layers), faded out
//     where a pixel covers several metres of height so far cliffs don't shimmer;
//   - crystal veins (wandering lines from 3D noise) in the vein layers, glinting as the camera moves;
//   - at night the layers light up one after another, from the river up to the rim (the Hollowmaw's legend).
// Gentle ground keeps the painted colour map (benches, rim steppe, beaches); the dark paint line where gentle
// ground tips into cliff (cliff_rim) marks every ledge's edge.
// Use: Terrain3D > Material > Shader Override = this file (the importer sets it). Keep the look kit at
// res://look/anima_world/ (included by full path). Needs the shader globals anima_time and night_amount.
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, skip_vertex_transform;

// Defined Constants
#define SKIP_PASS 0
#define VERTEX_PASS 1
#define FRAGMENT_PASS 2
#define COLOR_MAP vec4(1.0, 1.0, 1.0, 0.5)
#define DECODE_HOLE(control) bool(control >>2u & 0x1u)

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	#define fma(a, b, c) ((a) * (b) + (c))
	#define dFdxCoarse(a) dFdx(a)
	#define dFdyCoarse(a) dFdy(a)
#endif

// Private uniforms (set by Terrain3D)
uniform vec3 _camera_pos = vec3(0.f);
uniform float _mesh_size = 48.f;
uniform uint _background_mode = 1u; // NONE = 0, FLAT = 1, NOISE = 2
uniform uint _mouse_layer = 0x80000000u; // Layer 32
uniform float _vertex_spacing = 1.0;
uniform float _vertex_density = 1.0; // = 1/_vertex_spacing
uniform float _region_size = 1024.0;
uniform float _region_texel_size = 0.0009765625; // = 1/1024
uniform int _region_map_size = 32;
uniform int _region_map[1024];
uniform vec2 _region_locations[1024];
uniform highp sampler2DArray _height_maps : repeat_disable;
uniform highp sampler2DArray _control_maps : repeat_disable;
uniform highp sampler2DArray _color_maps : source_color, filter_linear_mipmap_anisotropic, repeat_disable;

#include "res://look/anima_world/anima_world_noise.gdshaderinc"
#include "res://look/anima_world/anima_world_light.gdshaderinc"
#include "res://look/anima_world/anima_terrain_paint.gdshaderinc"

global uniform float anima_time;
global uniform float night_amount;

group_uniforms terrain3d;
uniform float color_map_strength : hint_range(0.0, 1.0) = 1.0;   // how much Terrain3D's painted colours tint the ground

group_uniforms canyon_layers;
uniform sampler2D strata_palette : source_color, filter_nearest, repeat_disable;  // row 0: colour + band id (A), row 1: vein strength (R)
uniform float strata_base = -17.0;             // world y of the palette's first texel (1380 m above sea - 1397)
uniform float strata_texels = 1024.0;          // texels in the strip (1 per metre)
uniform float strata_dip_z = -0.03;            // the layers rise this many metres per metre toward -Z (north)
uniform float strata_rock_slope : hint_range(0.0, 1.0) = 0.30;   // steepness where the layer colours take over
uniform float strata_strength : hint_range(0.0, 1.0) = 1.0;
uniform float ledge_line_strength : hint_range(0.0, 1.0) = 0.6;   // ink line where one layer meets the next
uniform float ledge_line_width = 0.45;         // metres of height
uniform float subline_strength : hint_range(0.0, 1.0) = 0.16;     // thin lines between sub-layers
uniform float ledge_fade_m_per_px = 3.0;       // lines fade when a pixel covers this many metres of height
uniform float plate_scale = 0.085;             // painted rock plates (1/metres)

group_uniforms crystal_veins;
uniform vec3 vein_color_a : source_color = vec3(0.36, 0.98, 1.0);
uniform vec3 vein_color_b : source_color = vec3(0.80, 0.46, 1.0);
uniform float vein_scale = 0.022;              // 1/metres: bigger = tighter vein network
uniform float vein_width : hint_range(0.0, 0.2) = 0.008;
uniform float vein_glow_day = 0.35;
uniform float vein_glow_night = 2.6;
uniform float sparkle_amount = 1.6;            // glints that come and go as the camera moves

group_uniforms night_layers;
uniform float night_wave_period = 16.0;        // seconds for the glow to climb from the river to the rim
uniform float night_wave_strength = 0.85;
uniform float band_count = 18.0;
group_uniforms;

varying vec3 v_vertex;
varying vec3 v_normal;

// From Terrain3D: world XZ (in vertices) -> texel inside a region + region layer (-1 = no region).
ivec3 get_index_coord(const vec2 uv, const int search) {
	vec2 r_uv = round(uv);
	vec2 o_uv = mod(r_uv, _region_size);
	ivec2 pos;
	int bounds, layer_index = -1;
	for (int i = -1; i < clamp(search, SKIP_PASS, FRAGMENT_PASS); i++) {
		if ((layer_index == -1 && _background_mode == 0u) || i < 0) {
			r_uv -= i == -1 ? vec2(0.0) : vec2(float(o_uv.x <= o_uv.y), float(o_uv.y <= o_uv.x));
			pos = ivec2(floor((r_uv) * _region_texel_size)) + (_region_map_size / 2);
			bounds = int(uint(pos.x | pos.y) < uint(_region_map_size));
			layer_index = (_region_map[clamp(pos.y * _region_map_size + pos.x, 0, 1023)] * bounds - 1);
		}
	}
	return ivec3(ivec2(mod(r_uv, _region_size)), layer_index);
}

// From Terrain3D: region-space UV -> (uv inside the region, layer).
vec3 get_index_uv(const vec2 uv2) {
	ivec2 pos = ivec2(floor(uv2)) + (_region_map_size / 2);
	int bounds = int(uint(pos.x | pos.y) < uint(_region_map_size));
	int layer_index = _region_map[clamp(pos.y * _region_map_size + pos.x, 0, 1023)] * bounds - 1;
	return vec3(uv2 - _region_locations[max(layer_index, 0)], float(layer_index));
}

float t3d_height(ivec3 c) {
	return c.z < 0 ? 0.0 : texelFetch(_height_maps, c, 0).r;
}

uint t3d_control(ivec3 c) {
	return c.z < 0 ? 0u : floatBitsToUint(texelFetch(_control_maps, c, 0).r);
}

void vertex() {
	v_vertex = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float v_vertex_xz_dist = length(v_vertex.xz - _camera_pos.xz);
	float scale = MODEL_MATRIX[0][0];
	float vertex_lerp = smoothstep(0.55, 0.95, (v_vertex_xz_dist / scale - _mesh_size - 4.0) / (_mesh_size - 2.0));
	vec2 v_fract = fract(VERTEX.xz * 0.5) * 2.0;
	vec2 shift = (scale < _vertex_spacing + 1e-6) ?
		mix(v_fract, vec2(v_fract.x, -v_fract.y),
			round(fract(round(mod(v_vertex.z * _vertex_density, 4.0)) *
			round(mod(v_vertex.x * _vertex_density, 4.0)) * 0.25))
			) :
		v_fract * round((fract(v_vertex.xz * 0.25 / scale) - 0.5) * 4.0);
	vec2 start_pos = v_vertex.xz * _vertex_density;
	vec2 end_pos = (v_vertex.xz - shift * scale) * _vertex_density;
	v_vertex.xz -= shift * scale * vertex_lerp;

	UV = v_vertex.xz * _vertex_density;
	UV2 = fma(UV, vec2(_region_texel_size), vec2(0.5 * _region_texel_size));

	ivec3 v_region = get_index_coord(start_pos, VERTEX_PASS);
	uint control = t3d_control(v_region);
	bool hole = DECODE_HOLE(control);
	v_normal = vec3(0.0, 1.0, 0.0);
	if (!(CAMERA_VISIBLE_LAYERS == _mouse_layer) && (hole || (_background_mode == 0u && v_region.z == -1))) {
		v_vertex.x = 0. / 0.;
	} else {
		ivec3 uv_a = get_index_coord(start_pos, VERTEX_PASS);
		ivec3 uv_b = get_index_coord(end_pos, VERTEX_PASS);
		float h = mix(t3d_height(uv_a), t3d_height(uv_b), vertex_lerp);
		v_vertex.y = h;
		float hx0 = mix(t3d_height(get_index_coord(start_pos - vec2(1, 0), VERTEX_PASS)),
				t3d_height(get_index_coord(end_pos - vec2(1, 0), VERTEX_PASS)), vertex_lerp);
		float hx1 = mix(t3d_height(get_index_coord(start_pos + vec2(1, 0), VERTEX_PASS)),
				t3d_height(get_index_coord(end_pos + vec2(1, 0), VERTEX_PASS)), vertex_lerp);
		float hz0 = mix(t3d_height(get_index_coord(start_pos - vec2(0, 1), VERTEX_PASS)),
				t3d_height(get_index_coord(end_pos - vec2(0, 1), VERTEX_PASS)), vertex_lerp);
		float hz1 = mix(t3d_height(get_index_coord(start_pos + vec2(0, 1), VERTEX_PASS)),
				t3d_height(get_index_coord(end_pos + vec2(0, 1), VERTEX_PASS)), vertex_lerp);
		v_normal = normalize(vec3(hx0 - hx1, 2.0 * _vertex_spacing, hz0 - hz1));
	}

	VERTEX = (VIEW_MATRIX * vec4(v_vertex, 1.0)).xyz;
	vec3 w_tangent = normalize(cross(v_normal, vec3(0.0, 0.0, 1.0)));
	vec3 w_binormal = normalize(cross(v_normal, w_tangent));
	NORMAL = normalize((VIEW_MATRIX * vec4(v_normal, 0.0)).xyz);
	BINORMAL = normalize((VIEW_MATRIX * vec4(w_binormal, 0.0)).xyz);
	TANGENT = normalize((VIEW_MATRIX * vec4(w_tangent, 0.0)).xyz);
}

vec4 layer_at(float sh) {
	return texture(strata_palette, vec2((sh - strata_base) / strata_texels, 0.25));
}

void fragment() {
	// Terrain3D appends its editor overlays to fragment() and expects the locals uv and uv2: keep the names.
	vec2 uv = UV;
	vec2 uv2 = UV2;
	vec3 wn = normalize(v_normal);
	vec3 col = aw_terrain_paint(v_vertex, wn);
	vec3 region_uv = get_index_uv(uv2);
	vec3 base_ddx = dFdxCoarse(v_vertex);
	vec3 base_ddy = dFdyCoarse(v_vertex);
	float region_mip = log2(max(length(base_ddx.xz), length(base_ddy.xz)) * _vertex_density);
	vec4 color_map = region_uv.z > -1.0 ? textureLod(_color_maps, region_uv, region_mip) : COLOR_MAP;
	col *= mix(vec3(1.0), color_map.rgb, color_map_strength);

	// ---- rock layers by height (the dip taken out, so a layer keeps one colour across the canyon) ----
	float sh = v_vertex.y - strata_dip_z * v_vertex.z;
	vec4 lay = layer_at(sh);
	float fw_sh = max(fwidth(sh), 1e-4);
	float dw = max(ledge_line_width, fw_sh * 0.8);
	vec4 lay_up = layer_at(sh + dw);
	vec4 lay_dn = layer_at(sh - dw);
	float far_fade = 1.0 - smoothstep(ledge_fade_m_per_px * 0.5, ledge_fade_m_per_px, fw_sh);
	float major = step(0.5 / 255.0, abs(lay_up.a - lay_dn.a));
	float minor = step(0.02, length(lay_up.rgb - lay_dn.rgb)) * (1.0 - major);
	vec3 rc = lay.rgb;
	vec3 tw = pow(abs(wn), vec3(4.0));
	tw /= (tw.x + tw.y + tw.z);
	float plates = aw_vnoise2(v_vertex.zy * plate_scale) * tw.x
			+ aw_vnoise2(v_vertex.xz * plate_scale + 3.1) * tw.y
			+ aw_vnoise2(v_vertex.xy * plate_scale + 7.7) * tw.z;
	float fwp = fwidth(plates);
	rc *= mix(0.9, 1.0, aw_aastep(0.38, plates, fwp));
	rc *= mix(1.0, 1.06, aw_aastep(0.70, plates, fwp));
	rc *= 1.0 - major * ledge_line_strength * far_fade;
	rc *= 1.0 - minor * subline_strength * far_fade;
	float slope = 1.0 - clamp(wn.y, 0.0, 1.0);
	float rock = aw_aastep(strata_rock_slope, slope, fwidth(slope)) * strata_strength;
	col = mix(col, rc, rock);

	// ---- crystal veins: wandering lines where a 3D noise crosses its middle value, only in the vein layers ----
	float vein_layer = texture(strata_palette, vec2((sh - strata_base) / strata_texels, 0.75)).r;
	vec3 vp = v_vertex * vec3(1.0, 3.2, 1.0);          // flattened: the veins run along the layers as wavy seams
	float vn = aw_vnoise3(vp * vein_scale) * 0.65 + aw_vnoise3(vp * vein_scale * 2.3 + 11.0) * 0.35;
	float vd = abs(vn - 0.5);
	float fwv = fwidth(vd);
	float vein_zone = aw_aastep(0.5, aw_vnoise3(v_vertex * vein_scale * 0.35 + 3.0), 0.05);   // veins come in patches
	float vein = (1.0 - aw_aastep(vein_width, vd, fwv)) * step(0.02, vein_layer) * rock * vein_zone
			* (1.0 - smoothstep(0.012, 0.04, fwv));
	vec3 vcol = mix(vein_color_a, vein_color_b, step(0.5, aw_vnoise3(v_vertex * vein_scale * 0.4 + 5.0)));
	col = mix(col, vcol, vein);

	float night = clamp(night_amount, 0.0, 1.0);
	float t = anima_time > 0.0 ? anima_time : TIME;
	vec3 view_w = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	float sparkle = aw_aastep(0.84, aw_vnoise3(v_vertex * 1.6 + view_w * 3.5), 0.02) * vein;
	vec3 emit = vcol * vein * mix(vein_glow_day, vein_glow_night, night) + vec3(1.0) * sparkle * sparkle_amount;

	// ---- night: the layers light up one after another, river to rim ----
	float band = floor(lay.a * 255.0 / 15.0 + 0.5);
	float wave = fract(t / night_wave_period - band / band_count);
	float pulse = smoothstep(0.0, 0.04, wave) * (1.0 - smoothstep(0.10, 0.28, wave));
	emit += lay.rgb * pulse * night * night_wave_strength * rock;

	ALBEDO = col;
	EMISSION = emit;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}

void light() {
	DIFFUSE_LIGHT += aw_toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
}
