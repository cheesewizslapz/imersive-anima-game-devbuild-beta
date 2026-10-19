// Merged glow parts for plants drawn as MultiMesh (assembly, Oct 11, 2026).
// Many small glowing bits of one plant (pods, gills, fruit) are merged into one surface so a whole species
// costs one draw call for its glows. Each vertex carries its glow colour in COLOR.rgb (linear) and its
// strength in COLOR.a (energy / 8). Lit in toon bands like toon.gdshader, plus the glow.
shader_type spatial;
render_mode cull_back;

#include "res://look/anima_toon/toon_light.gdshaderinc"

uniform float albedo_mix : hint_range(0.0, 1.0) = 0.65;   // how much of the glow colour shows as surface colour
uniform float energy_scale : hint_range(0.0, 4.0) = 1.0;   // global glow strength for merged plant glows

void fragment() {
	ALBEDO = COLOR.rgb * albedo_mix;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
	EMISSION = COLOR.rgb * COLOR.a * 8.0 * energy_scale;
}

void light() {
	DIFFUSE_LIGHT += toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
	SPECULAR_LIGHT += toon_rim(NORMAL, VIEW, LIGHT, ATTENUATION, LIGHT_COLOR);
}
