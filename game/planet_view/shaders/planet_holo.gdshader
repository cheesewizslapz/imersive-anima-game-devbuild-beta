// Anima hologram planet (Claude, Oct 11, 2026): the holotable texture (dark ocean, glowing cyan coastlines, grid,
// violet rift) drawn as see-through light. Additive: dark parts add nothing (transparent), bright parts glow.
// Scanlines roll down the globe, a faint fine interlace sits on screen, the edge glows (fresnel), the back half
// shows dimly through the front, and the whole thing flickers a little. Uses the anima_time shader global.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

global uniform float anima_time;

uniform sampler2D holo_map : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(0.30, 1.0, 0.90);
uniform float energy : hint_range(0.0, 8.0) = 1.6;
uniform float back_strength : hint_range(0.0, 1.0) = 0.22;  // how much of the far side shows through
uniform vec3 edge_color : source_color = vec3(0.25, 0.94, 0.85);
uniform float edge_energy : hint_range(0.0, 8.0) = 1.8;
uniform float edge_power : hint_range(0.5, 8.0) = 2.4;
uniform float scan_density = 26.0;            // scanlines per globe height
uniform float scan_speed = 0.35;
uniform float scan_amount : hint_range(0.0, 1.0) = 0.35;
uniform float sweep_speed = 0.18;              // one brighter band sweeping top to bottom
uniform float sweep_amount : hint_range(0.0, 2.0) = 0.8;
uniform float interlace_amount : hint_range(0.0, 1.0) = 0.18;
uniform float flicker_amount : hint_range(0.0, 0.5) = 0.06;

varying vec3 v_dir;

void vertex() {
	v_dir = normalize(VERTEX);
}

vec2 dir_to_uv(vec3 d) {
	return vec2(atan(d.x, d.z) / TAU + 0.5, 0.5 - asin(clamp(d.y, -1.0, 1.0)) / PI);
}

void fragment() {
	vec3 d = normalize(v_dir);
	vec2 uv = dir_to_uv(d);
	vec2 uv2 = vec2(fract(uv.x + 0.5), uv.y);
	vec2 dx1 = dFdx(uv), dy1 = dFdy(uv), dx2 = dFdx(uv2), dy2 = dFdy(uv2);
	vec2 ddx = abs(dx1.x) <= abs(dx2.x) ? dx1 : dx2;
	vec2 ddy = abs(dy1.x) <= abs(dy2.x) ? dy1 : dy2;
	vec3 tex = textureGrad(holo_map, uv, ddx, ddy).rgb;
	// keep the texture's own colours (cyan coasts, violet rift) and lift them toward the hologram tint
	vec3 c = mix(tex, tex * tint * 1.6, 0.35);
	float y = d.y * 0.5 + 0.5;
	float scan = 0.5 + 0.5 * sin((y * scan_density + anima_time * scan_speed) * TAU);
	float sweep_pos = 1.0 - fract(anima_time * sweep_speed);
	float sweep = exp(-pow((y - sweep_pos) * 14.0, 2.0)) * sweep_amount;
	float inter = mod(floor(FRAGCOORD.y * 0.5), 2.0);
	float flick = 1.0 - flicker_amount * (0.5 + 0.5 * sin(anima_time * 23.0 + sin(anima_time * 7.1) * 3.0));
	float k = energy * flick * (1.0 - scan_amount + scan_amount * scan) * (1.0 - interlace_amount * inter);
	float fres = pow(max(1.0 - abs(dot(NORMAL, VIEW)), 0.0), edge_power);   // max(): no NaN where the surface faces the camera
	vec3 outc = c * k + tint * sweep * 0.35 * (0.3 + length(tex)) + edge_color * fres * edge_energy;
	if (!FRONT_FACING) {
		outc *= back_strength;
	}
	ALBEDO = outc;
}
