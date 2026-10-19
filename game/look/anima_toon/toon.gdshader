// Anima toon material: flat colour lit in bands, for anime-look pieces (Claude, Oct 11, 2026).
// Opt-in per piece: the game has no single style. Put toon_outline in Next Pass for an ink line.
shader_type spatial;
render_mode cull_back;

#include "toon_light.gdshaderinc"

uniform vec4 albedo : source_color = vec4(0.8, 0.8, 0.8, 1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform bool use_vertex_color = false;                           // multiply by vertex paint from Blender
uniform vec4 emission : source_color = vec4(0.0, 0.0, 0.0, 1.0); // glow colour (black = no glow)
uniform float emission_energy : hint_range(0.0, 16.0) = 1.0;    // above 1 blooms with the anime environment
uniform sampler2D emission_texture : source_color, hint_default_white;

void fragment() {
	vec3 base = albedo.rgb * texture(albedo_texture, UV).rgb;
	if (use_vertex_color) {
		base *= COLOR.rgb;
	}
	ALBEDO = base;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
	EMISSION = emission.rgb * texture(emission_texture, UV).rgb * emission_energy;
}

void light() {
	DIFFUSE_LIGHT += toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
	SPECULAR_LIGHT += toon_spec(NORMAL, VIEW, LIGHT, ATTENUATION, LIGHT_COLOR) + toon_rim(NORMAL, VIEW, LIGHT, ATTENUATION, LIGHT_COLOR);
}
