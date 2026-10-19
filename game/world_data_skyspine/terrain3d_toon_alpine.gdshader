// Skyspine alpine variant (Claude, Oct 11, 2026, region 3): identical to look/anima_world/terrain3d_toon.gdshader
// except for GLOW: the alpha channel of Terrain3D's colour map holds a glow amount (0 none .. 1 full), so glacier
// ice, crevasses, crystal veins, the frozen waterfall's ice and the travel pad's ring shine faintly by day and
// clearly at night (night_amount shader global). Everything else (paint, light bands, LOD logic) is unchanged; if
// the look kit's shader changes, re-copy it and re-apply the lines marked "GLOW".
//
// Anima toon terrain for the Terrain3D add-on (Claude, Oct 11, 2026). Built on Terrain3D 1.0's own
// "lightweight" / "minimum" example shaders (MIT licence, (c) Cory Petkovsek, Roope Palmroos and contributors):
// their height-map, region, geomorph (LOD blending) and hole logic is kept as-is, and the texturing is
// replaced by the same painted anime ground as toon_terrain.gdshader (anima_terrain_paint.gdshaderinc),
// lit in flat toon bands. Terrain3D's painted colour map (the Color tool) tints the result, so you can
// paint biomes by hand. Terrain3D's texture layers are not used.
//
// Use: select the Terrain3D node > Material > Shader Override Enabled = on, Shader Override = this file
// Keep this folder at res://look/anima_world/: Terrain3D compiles the override from its text, so the
// #include lines below must be full res:// paths.
// (or a ShaderMaterial preset made from it). The anima uniforms then show under Material > Shader Parameters.
// Cost: 3 height lookups per vertex (normals are worked out per vertex, like the lightweight shader),
// 1 colour-map lookup and the ~9 small noise lookups of the paint per pixel. No texture arrays.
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

group_uniforms terrain3d;
uniform float color_map_strength : hint_range(0.0, 1.0) = 1.0;   // how much Terrain3D's painted colours tint the ground
group_uniforms glow;                                              // GLOW
global uniform float night_amount;                                // GLOW
uniform float glow_day : hint_range(0.0, 4.0) = 0.35;             // GLOW: glow strength in daylight
uniform float glow_night : hint_range(0.0, 8.0) = 1.8;            // GLOW: glow strength at night
uniform vec3 glow_tint : source_color = vec3(0.80, 1.0, 1.0);     // GLOW: multiplies the ground colour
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

// Guarded reads: outside any region (layer -1) return flat ground / no flags instead of reading out of range
// (real GPUs forgive out-of-range reads; strict or software drivers may not).
float t3d_height(ivec3 c) {
	return c.z < 0 ? 0.0 : texelFetch(_height_maps, c, 0).r;
}

uint t3d_control(ivec3 c) {
	return c.z < 0 ? 0u : floatBitsToUint(texelFetch(_control_maps, c, 0).r);
}

void vertex() {
	v_vertex = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float v_vertex_xz_dist = length(v_vertex.xz - _camera_pos.xz);
	// Geomorph (smooth blend between detail levels), unchanged from Terrain3D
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

	// Holes, and no terrain outside regions when the background is off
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
		// Per-vertex normals (2-texel reach: softer cliff rims for the toon rock border)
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

	// skip_vertex_transform: we hand Godot view-space positions and normals
	VERTEX = (VIEW_MATRIX * vec4(v_vertex, 1.0)).xyz;
	vec3 w_tangent = normalize(cross(v_normal, vec3(0.0, 0.0, 1.0)));
	vec3 w_binormal = normalize(cross(v_normal, w_tangent));
	NORMAL = normalize((VIEW_MATRIX * vec4(v_normal, 0.0)).xyz);
	BINORMAL = normalize((VIEW_MATRIX * vec4(w_binormal, 0.0)).xyz);
	TANGENT = normalize((VIEW_MATRIX * vec4(w_tangent, 0.0)).xyz);
}

void fragment() {
	// Terrain3D appends its editor overlays (brush decal, grids, navigation) to the end of fragment() and
	// they expect these locals: uv (world XZ in vertex units) and uv2 (region space). Keep the names.
	vec2 uv = UV;
	vec2 uv2 = UV2;
	vec3 wn = normalize(v_normal);
	vec3 col = aw_terrain_paint(v_vertex, wn);
	// Terrain3D's painted colour map tints the painted ground (white = no change)
	vec3 region_uv = get_index_uv(uv2);   // (read-only built-ins can't go straight into a const parameter)
	vec3 base_ddx = dFdxCoarse(v_vertex);
	vec3 base_ddy = dFdyCoarse(v_vertex);
	float region_mip = log2(max(length(base_ddx.xz), length(base_ddy.xz)) * _vertex_density);
	vec4 color_map = region_uv.z > -1.0 ? textureLod(_color_maps, region_uv, region_mip) : COLOR_MAP;
	col *= mix(vec3(1.0), color_map.rgb, color_map_strength);
	ALBEDO = col;
	float sky_glow_amt = region_uv.z > -1.0 ? color_map.a : 0.0;                                 // GLOW
	EMISSION = col * glow_tint * sky_glow_amt * mix(glow_day, glow_night, clamp(night_amount, 0.0, 1.0));   // GLOW
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}

void light() {
	DIFFUSE_LIGHT += aw_toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
}
