// Anima toon terrain (Claude, Oct 11, 2026): painted anime ground for one big terrain mesh.
// Colour comes from height and steepness: wet and dry sand at the shore, grass, a "high" colour further up,
// rock on steep slopes (triplanar, so cliffs never stretch), snow on high gentle ground. Grass can follow an
// optional biome colour map (world XZ or equirect for a round planet). Painted noise blotches give 2-3 flat
// tone variations (crisp edges, never smooth gradients), plus two optional moss colours for alien ground.
// Lit in flat toon bands (no fwidth inside light()).
//
// The colouring itself lives in anima_terrain_paint.gdshaderinc (shared with terrain3d_toon.gdshader).
// Cost: about 9 small value-noise lookups per pixel (3 of them for the rock plates); no textures
// unless you set the optional rock_texture / biome_map. No ink outline: ground should not carry one.
shader_type spatial;
render_mode cull_back;

#include "anima_world_noise.gdshaderinc"
#include "anima_world_light.gdshaderinc"
#include "anima_terrain_paint.gdshaderinc"

varying vec3 v_world;
varying vec3 v_wnormal;

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wnormal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	ALBEDO = aw_terrain_paint(v_world, normalize(v_wnormal));
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}

void light() {
	DIFFUSE_LIGHT += aw_toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
}
