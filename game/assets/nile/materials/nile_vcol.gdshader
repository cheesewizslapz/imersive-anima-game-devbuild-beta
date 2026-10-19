// Sefarrun merged pieces (nile assembly, Oct 11, 2026): one surface per piece for houses, walls, lamps, plants,
// creatures and townsfolk. The builder moves every flat colour into the vertices (COLOR.rgb, linear) and folds the
// glowing parts in too: a vertex with alpha below 1 glows with strength (1 - alpha) * 8 (the piece's emission
// energy). So a whole house is one draw call plus its ink line, and glows cost nothing extra. Lit in toon bands like
// toon.gdshader; glows grow a little stronger at night (night_amount, set by the day/night controller).
shader_type spatial;
render_mode cull_back;

#include "res://look/anima_toon/toon_light.gdshaderinc"

global uniform float night_amount;
uniform float glow_day : hint_range(0.0, 4.0) = 1.0;
uniform float glow_night : hint_range(0.0, 4.0) = 1.5;
uniform float glow_albedo : hint_range(0.0, 1.0) = 0.65;   // how much of a glow's colour shows as surface colour

void fragment() {
	float g = clamp(1.0 - COLOR.a, 0.0, 1.0);
	float is_glow = step(0.002, g);
	ALBEDO = COLOR.rgb * mix(1.0, glow_albedo, is_glow);
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
	EMISSION = COLOR.rgb * g * 8.0 * mix(glow_day, glow_night, night_amount);
}

void light() {
	DIFFUSE_LIGHT += toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
	SPECULAR_LIGHT += toon_spec(NORMAL, VIEW, LIGHT, ATTENUATION, LIGHT_COLOR) + toon_rim(NORMAL, VIEW, LIGHT, ATTENUATION, LIGHT_COLOR);
}
