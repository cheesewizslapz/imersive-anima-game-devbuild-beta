// The toon material of merged tree parts (look/anima_toon/toon.gdshader with vertex colour on), plus a crown
// colour per tree (hub_polish, Oct 11, 2026; see flora_tint.gdshaderinc). Lighting is the shared toon light.
// ink_edge (far trees, which have no ink-line pass): a dark painted band where the surface turns away from the
// camera, so far canopies and trunks keep an inked silhouette for the price of a few instructions.
shader_type spatial;
render_mode cull_back;

#include "res://look/anima_toon/toon_light.gdshaderinc"
#include "res://assets/polish/flora_tint.gdshaderinc"

uniform vec4 albedo : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float ink_edge : hint_range(0.0, 1.0) = 0.0;                   // 0 = off (near trees have the real ink pass)
uniform vec3 ink_edge_color : source_color = vec3(0.07, 0.09, 0.08);
uniform float ink_edge_width : hint_range(0.0, 0.6) = 0.2;             // share of the silhouette band at a distance

varying flat vec4 v_pick;
varying float v_dist;

// 0..1: how much of the painted ink edge this pixel gets (n, v: view-space normal and view direction).
float ink_edge_amount(vec3 n, vec3 v, float dist) {
	float f = 1.0 - abs(dot(n, v));
	float w = ink_edge_width * mix(0.4, 1.0, smoothstep(40.0, 220.0, dist));   // thinner up close
	return smoothstep(1.0 - w - 0.03, 1.0 - w + 0.03, f) * ink_edge;
}

void vertex() {
	v_pick = ft_pick((MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz);
	v_dist = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
}

void fragment() {
	ALBEDO = ft_apply(albedo.rgb * COLOR.rgb, v_pick);
	if (ink_edge > 0.0) {
		ALBEDO = mix(ALBEDO, ink_edge_color, ink_edge_amount(NORMAL, VIEW, v_dist));
	}
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}

void light() {
	DIFFUSE_LIGHT += toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
	float keep = ink_edge > 0.0 ? 1.0 - ink_edge_amount(NORMAL, VIEW, v_dist) : 1.0;   // no bright rim on the ink
	SPECULAR_LIGHT += (toon_spec(NORMAL, VIEW, LIGHT, ATTENUATION, LIGHT_COLOR) + toon_rim(NORMAL, VIEW, LIGHT, ATTENUATION, LIGHT_COLOR)) * keep;
}
