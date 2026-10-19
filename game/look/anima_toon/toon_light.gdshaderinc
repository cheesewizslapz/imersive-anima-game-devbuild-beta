// Anima toon light: the shared band logic for every toon shader (Claude, Oct 11, 2026).
// Light falls in flat bands (cel shading) instead of a smooth fade.
// Change the look here once and every toon material follows.
// Fixed Oct 11 after review: lamps (omni and spot lights) no longer light every surface in range (H1),
// and band edges use a fixed width instead of fwidth(), which is unreliable inside the light loop (M5).

uniform int toon_bands : hint_range(2, 6) = 2;                       // 2 = classic lit/shadow anime split
uniform float toon_band_offset : hint_range(-0.5, 0.5) = 0.0;        // moves where the shadow edge falls
uniform float toon_edge_width : hint_range(0.001, 0.25) = 0.02;      // softness of band, rim and highlight edges (fixed, not per pixel)
uniform float toon_shadow_floor : hint_range(0.0, 1.0) = 0.42;       // how dark the shadow band is
uniform vec3 toon_shadow_tint : source_color = vec3(0.66, 0.70, 0.95); // shadow colour (cool, anime-style)
uniform float toon_rim_amount : hint_range(0.0, 2.0) = 0.35;         // bright edge on the lit side
uniform float toon_rim_width : hint_range(0.0, 1.0) = 0.28;
uniform float toon_spec_amount : hint_range(0.0, 2.0) = 0.0;         // one hard highlight blob (0 = off)
uniform float toon_spec_size : hint_range(0.0, 1.0) = 0.15;

// Banded 0..1 light level for one light. Shadows darken before banding, so cast shadows become clean bands.
// Attenuation is capped at 1 (here and in rim/spec) so a lamp close to a piece cannot wrap the lit band
// round to its back. The sun's attenuation is only its shadow (0..1), so the day look is unchanged.
float toon_level(vec3 normal, vec3 light_dir, float attenuation) {
	float ndl = dot(normal, light_dir) * 0.5 + 0.5;                    // half-lambert: 0 facing away, 1 facing the light
	float lit = clamp(ndl * min(attenuation, 1.0) + toon_band_offset, 0.0, 1.0);
	float steps = float(toon_bands - 1);
	float b = min(lit * float(toon_bands), float(toon_bands) - 0.0001);
	float i = floor(b);
	float w = max(toon_edge_width, 0.0001);                            // in band units: 0.02 = 2% of one band
	return clamp((i + smoothstep(1.0 - w, 1.0, fract(b))) / steps, 0.0, 1.0);
}

// is_directional: pass LIGHT_IS_DIRECTIONAL. The sun keeps the full shadow floor (its shadow side is the
// sky's fill). A lamp's floor fades with its attenuation, so its pool fades smoothly to nothing at the
// range edge and outside a spot cone, and only on faces turned toward it: the far side stays dark.
vec3 toon_diffuse(vec3 normal, vec3 light_dir, float attenuation, vec3 light_color, bool is_directional) {
	float level = toon_level(normal, light_dir, attenuation);
	float floor_amount = toon_shadow_floor;
	if (!is_directional) {
		float w = max(toon_edge_width, 0.0001);
		float facing = smoothstep(-w, w, dot(normal, light_dir));
		floor_amount *= clamp(attenuation, 0.0, 1.0) * facing;
	}
	vec3 shade = mix(toon_shadow_tint * floor_amount, vec3(1.0), level);
	return shade * light_color / PI;
}

vec3 toon_rim(vec3 normal, vec3 view, vec3 light_dir, float attenuation, vec3 light_color) {
	float facing = 1.0 - clamp(dot(normal, view), 0.0, 1.0);
	float r = facing * clamp(dot(normal, light_dir) * 0.5 + 0.5, 0.0, 1.0) * min(attenuation, 1.0);
	float w = max(toon_edge_width, 0.0001);
	float edge = 1.0 - toon_rim_width;
	return smoothstep(edge - w, edge + w, r) * toon_rim_amount * light_color / PI;
}

vec3 toon_spec(vec3 normal, vec3 view, vec3 light_dir, float attenuation, vec3 light_color) {
	if (toon_spec_amount <= 0.0) {
		return vec3(0.0);
	}
	float s = dot(normal, normalize(view + light_dir)) * min(attenuation, 1.0);
	float edge = 1.0 - toon_spec_size * 0.25;
	float w = max(toon_edge_width * 0.25, 0.0001);                     // the highlight is small, so a tighter edge
	return smoothstep(edge - w, edge + w, s) * toon_spec_amount * light_color / PI;
}
