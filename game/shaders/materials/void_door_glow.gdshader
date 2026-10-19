// Soft glow along a void-glass door's edge (voidroom round 2, Oct 12, 2026): replaces the hard white line.
// The mesh carries UV.x = 0 (outside the opening edge) .. 1 (inside); `edge_u` is where the opening edge sits on that scale.
// Brightness peaks at the edge and fades to nothing on both sides (a little faster outside); it can never exceed `glow_cap`
// (kept under 1, so it never blooms into a white line). Additive, unshaded, no depth write: it adds light and hides nothing.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

uniform vec3 glow_color : source_color = vec3(0.5, 0.7, 1.0);
uniform float glow_cap : hint_range(0.0, 1.0) = 0.5;
uniform float edge_u : hint_range(0.0, 1.0) = 0.2;

void fragment() {
	float d = UV.x - edge_u;
	float inside = pow(clamp(1.0 - d / max(1.0 - edge_u, 1e-3), 0.0, 1.0), 2.4);
	float outside = pow(clamp(1.0 + d / max(edge_u, 1e-3), 0.0, 1.0), 3.0);
	float k = d >= 0.0 ? inside : outside;
	ALBEDO = glow_color * (glow_cap * k);
}
