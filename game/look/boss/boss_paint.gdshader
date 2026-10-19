// Boss "paint" skin: colours come from vertex paint made in Blender (RGB = colour, A = 1 - crack mask).
// Toon-banded light, glowing cracks that flow and pulse, a soft rift-coloured rim. (world-build, Oct 13 2026)
shader_type spatial;
render_mode cull_back;
#include "res://look/anima_toon/toon_light.gdshaderinc"

uniform vec4 crack_a : source_color = vec4(1.0, 0.3, 0.05, 1.0);
uniform vec4 crack_b : source_color = vec4(1.0, 0.75, 0.2, 1.0);
uniform float crack_energy : hint_range(0.0, 16.0) = 4.0;
uniform vec4 rim_color : source_color = vec4(1.0, 0.25, 0.05, 1.0);
uniform float rim_energy : hint_range(0.0, 4.0) = 0.25;
uniform float flare : hint_range(0.0, 4.0) = 0.0;
uniform float albedo_gamma : hint_range(0.5, 3.0) = 1.0;   // 1.6 for paint picked as screen colours
varying vec3 lpos;
void vertex() { lpos = VERTEX; }

void fragment() {
	float crack = clamp(1.0 - COLOR.a, 0.0, 1.0);
	ALBEDO = pow(max(COLOR.rgb, vec3(0.0)), vec3(albedo_gamma));
	ROUGHNESS = 1.0; METALLIC = 0.0; SPECULAR = 0.0;
	float flow = 0.5 + 0.5 * sin(lpos.y * 1.1 - TIME * 2.0 + sin(lpos.x * 0.8 + TIME * 0.7) * 1.5);
	float pulse = 0.75 + 0.25 * sin(TIME * 2.4 + lpos.z * 0.35);
	vec3 cc = mix(crack_a.rgb, crack_b.rgb, flow * 0.6);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = cc * crack * crack_energy * pulse * (1.0 + flare * 0.6) + rim_color.rgb * fres * (rim_energy + flare * 0.2);
}

void light() {
	DIFFUSE_LIGHT += toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
	SPECULAR_LIGHT += toon_spec(NORMAL, VIEW, LIGHT, ATTENUATION, LIGHT_COLOR) + toon_rim(NORMAL, VIEW, LIGHT, ATTENUATION, LIGHT_COLOR);
}
