// The projector's light cone from the holotable top up to the hologram disc (holo, Oct 12, 2026): faint, additive,
// brightest at the table, with slow rising bands. UV.y runs 0 at the top to 1 at the bottom (CylinderMesh).
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_add;

uniform vec4 colour : source_color = vec4(0.25, 0.94, 0.85, 1.0);
uniform float energy = 0.35;
uniform float fade = 1.0;

void fragment() {
	float up = 1.0 - UV.y;
	float bands = 0.7 + 0.3 * sin(UV.y * 40.0 + TIME * 2.0);
	float edge = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 1.5);
	ALBEDO = colour.rgb * energy * bands;
	ALPHA = clamp((0.25 + 0.75 * (1.0 - up)) * (0.35 + edge) * fade, 0.0, 1.0);
}
