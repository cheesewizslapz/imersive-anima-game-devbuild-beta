// The crisp dark outline of a tiny place model (holo round 3b): an inverted hull. The shape is drawn again, grown
// outward along its smoothed normal (CUSTOM0), with only its back faces showing, so a dark line rings the model.
// The line is a fixed fraction of the screen height wide wherever the camera is, so it reads at any zoom.
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_opaque, shadows_disabled;

uniform vec4 line_colour : source_color = vec4(0.02, 0.02, 0.05, 1.0);
uniform float line_frac = 0.0045;
uniform float inv_k = 1.0;   // 1 / the model's scale on the disc

void vertex() {
	float depth = max(-(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z, 0.05);
	float world_w = line_frac * 2.0 * depth / PROJECTION_MATRIX[1][1];
	VERTEX += normalize(CUSTOM0.xyz) * world_w * inv_k;
}

void fragment() {
	ALBEDO = line_colour.rgb;
}
