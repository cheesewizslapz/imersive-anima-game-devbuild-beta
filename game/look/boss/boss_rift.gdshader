// Boss "rift scale": toon-banded body that shifts through impossible colours by viewing angle and by position,
// with slow rift veins pulsing underneath. Multiverse / dimension-split look (world-build, Oct 13 2026).
shader_type spatial;
render_mode cull_back;
#include "res://look/anima_toon/toon_light.gdshaderinc"

uniform vec4 base_a : source_color = vec4(0.09, 0.03, 0.18, 1.0);
uniform vec4 base_b : source_color = vec4(0.02, 0.01, 0.07, 1.0);
uniform float irid_strength : hint_range(0.0, 2.0) = 0.9;   // how much the angle colour shift shows
uniform float irid_speed : hint_range(0.0, 2.0) = 0.12;
uniform float irid_scale : hint_range(0.1, 8.0) = 1.6;
uniform vec4 vein_color : source_color = vec4(1.0, 0.1, 0.8, 1.0);
uniform float vein_energy : hint_range(0.0, 16.0) = 3.0;
uniform float vein_density : hint_range(0.5, 12.0) = 3.5;
uniform float pulse_speed : hint_range(0.0, 8.0) = 1.4;
uniform float flare : hint_range(0.0, 4.0) = 0.0;           // boss script raises this on roar / stomp

varying vec3 lpos;

vec3 pal(float t) {
	return 0.5 + 0.5 * cos(6.28318 * (t + vec3(0.0, 0.33, 0.67)));
}

void vertex() {
	lpos = VERTEX;
}

void fragment() {
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	float wob = sin(lpos.x * irid_scale + TIME * 0.7) * 0.15 + sin(lpos.y * irid_scale * 0.8 - TIME * 0.5) * 0.15 + sin(lpos.z * irid_scale * 1.3) * 0.1;
	vec3 rainbow = pal(fres * 1.1 + wob + TIME * irid_speed);
	float band = 0.5 + 0.5 * sin(lpos.y * 1.3 + lpos.x * 0.7 + wob * 4.0);
	vec3 base = mix(base_a.rgb, base_b.rgb, band);
	ALBEDO = mix(base, rainbow * 0.85, clamp(fres * irid_strength, 0.0, 1.0));
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
	float v1 = sin(lpos.x * vein_density + lpos.y * 1.7 + TIME * pulse_speed * 0.6);
	float v2 = sin(lpos.z * vein_density * 0.9 - lpos.y * 2.3 - TIME * pulse_speed * 0.4);
	float vein = smoothstep(0.93, 1.0, v1 * v2 * 0.5 + 0.5 + sin(lpos.x * 0.5) * 0.04);
	float pulse = 0.65 + 0.35 * sin(TIME * pulse_speed + lpos.y * 0.4);
	EMISSION = vein_color.rgb * vein * vein_energy * pulse + rainbow * fres * (0.35 + min(flare, 1.2)) + vein_color.rgb * min(flare, 1.2) * 0.25;
}

void light() {
	DIFFUSE_LIGHT += toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
	SPECULAR_LIGHT += toon_spec(NORMAL, VIEW, LIGHT, ATTENUATION, LIGHT_COLOR) + toon_rim(NORMAL, VIEW, LIGHT, ATTENUATION, LIGHT_COLOR);
}
