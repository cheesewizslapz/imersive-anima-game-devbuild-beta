// Demon obsidian skin: black glassy toon body with orange-to-teal heat-shimmer along edges and lava seams.
shader_type spatial;
render_mode cull_back;
#include "res://look/anima_toon/toon_light.gdshaderinc"

uniform vec4 base_a : source_color = vec4(0.07, 0.03, 0.05, 1.0);
uniform vec4 heat_a : source_color = vec4(1.0, 0.35, 0.02, 1.0);
uniform vec4 heat_b : source_color = vec4(0.1, 1.0, 0.9, 1.0);
uniform float rim_energy : hint_range(0.0, 8.0) = 1.4;
uniform float seam_energy : hint_range(0.0, 16.0) = 4.0;
uniform float flare : hint_range(0.0, 4.0) = 0.0;
varying vec3 lpos;
void vertex() { lpos = VERTEX; }

void fragment() {
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	float shimmer = 0.5 + 0.5 * sin(lpos.y * 2.0 - TIME * 1.6 + sin(lpos.x * 1.3 + TIME * 0.5) * 2.0);
	vec3 heat = mix(heat_a.rgb, heat_b.rgb, shimmer);
	ALBEDO = base_a.rgb;
	ROUGHNESS = 1.0; METALLIC = 0.0; SPECULAR = 0.0;
	float seam = smoothstep(0.96, 1.0, sin(lpos.x * 3.1 + lpos.y * 1.9) * sin(lpos.z * 2.7 - lpos.y * 2.2 + TIME * 0.5) * 0.5 + 0.5);
	EMISSION = heat * (fres * (rim_energy + flare * 0.5) + seam * seam_energy);
}
void light() {
	DIFFUSE_LIGHT += toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
	SPECULAR_LIGHT += toon_spec(NORMAL, VIEW, LIGHT, ATTENUATION, LIGHT_COLOR) + toon_rim(NORMAL, VIEW, LIGHT, ATTENUATION, LIGHT_COLOR);
}
