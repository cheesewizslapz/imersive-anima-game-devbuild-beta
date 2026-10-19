// Toon waterfall sheet (Claude, Oct 11, 2026): falling streaks in two flat tones that race downward, a solid
// white foam skirt where the water hits the pool, soft see-through side edges, banded toon light, and a soft
// glow at night (the Glimmerfall carries the creek's faint luminous water).
// Mesh UVs in metres: UV.x across the fall (0 .. fall_width), UV.y down the fall from the lip (0 .. fall_height).
// Needs the shared shader globals anima_time and night_amount (falls back to TIME in the editor).
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

#include "res://look/anima_world/anima_world_noise.gdshaderinc"
#include "res://look/anima_world/anima_world_light.gdshaderinc"

global uniform float anima_time;
global uniform float night_amount;

uniform vec3 water_color : source_color = vec3(0.50, 0.96, 0.95);
uniform vec3 deep_color : source_color = vec3(0.22, 0.78, 0.86);
uniform vec3 streak_color : source_color = vec3(0.95, 1.0, 1.0);
uniform vec3 foam_color : source_color = vec3(1.0, 1.0, 1.0);
uniform float fall_width = 14.0;          // metres across
uniform float fall_height = 57.0;         // metres from the lip to the pool
uniform float fall_speed = 7.0;           // metres per second the streaks fall
uniform float streak_density = 0.85;      // streaks per metre across
uniform float streak_amount : hint_range(0.0, 1.0) = 0.45;
uniform float lip_band = 1.4;             // metres of bright water curling over the lip
uniform float foam_height = 5.0;          // metres of white foam at the bottom
uniform float edge_fade = 1.6;            // metres of see-through edge on each side
uniform float glow_night = 0.7;

void fragment() {
	float t = anima_time > 0.0 ? anima_time : TIME;
	float down = UV.y;
	float across = UV.x;
	// streaks: noise stretched along the fall, scrolling down; the speed grows a little toward the bottom
	float fall_t = down - t * fall_speed;
	float n1 = aw_vnoise2(vec2(across * streak_density, fall_t * 0.06));
	float n2 = aw_vnoise2(vec2(across * streak_density * 2.3 + 7.0, fall_t * 0.13 + 3.0));
	float n = n1 * 0.65 + n2 * 0.35;
	float fw = fwidth(n);
	float streak = aw_aastep(1.0 - streak_amount * 0.5, n, fw);
	float dark = 1.0 - aw_aastep(0.30, n, fw);
	vec3 col = mix(water_color, streak_color, streak);
	col = mix(col, deep_color, dark * 0.8);
	// bright curl over the lip and the foam skirt at the bottom (ragged edges)
	float rag = (aw_vnoise2(vec2(across * 1.3, t * 0.8)) - 0.5) * 1.6;
	col = mix(col, streak_color, 1.0 - smoothstep(lip_band * 0.6, lip_band, down + rag * 0.3));
	float above_pool = fall_height - down;
	float foam = 1.0 - smoothstep(foam_height * 0.55, foam_height, above_pool + rag);
	col = mix(col, foam_color, foam);
	float edge = smoothstep(0.0, edge_fade, across) * smoothstep(0.0, edge_fade, fall_width - across);
	ALBEDO = col;
	ALPHA = clamp(mix(0.55, 0.92, max(streak, foam)) * edge + foam * 0.2, 0.0, 1.0);
	EMISSION = col * clamp(night_amount, 0.0, 1.0) * glow_night;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
}

void light() {
	DIFFUSE_LIGHT += aw_toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
}
