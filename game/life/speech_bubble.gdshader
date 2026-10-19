shader_type spatial;
// Anime speech-bubble backing (Claude, Oct 11, 2026): a rounded box with an ink border and a little tail,
// always facing the camera, drawn on one quad by SpeechBubble. No lighting and no textures, so it stays a
// flat cream shape with a crisp dark line, like hand-lettered comic bubbles.
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;

uniform vec2 quad_size = vec2(1.2, 0.6);      // whole quad in metres (body + tail + margin)
uniform vec2 box_size = vec2(1.0, 0.4);       // bubble body in metres
uniform float tail_height = 0.14;             // metres below the body
uniform float corner = 0.12;                  // corner radius, metres
uniform float border = 0.022;                 // ink line width, metres
uniform vec4 fill_color : source_color = vec4(1.0, 0.98, 0.93, 1.0);
uniform vec4 border_color : source_color = vec4(0.09, 0.07, 0.13, 1.0);
uniform float alpha : hint_range(0.0, 1.0) = 1.0;

void vertex() {
	// face the camera but keep the node's scale, so the pop-in scale tween still works
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
		vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
		vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
		vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
		vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

float sd_round_box(vec2 p, vec2 half_size, float r) {
	vec2 q = abs(p) - half_size + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

// signed distance to a triangle (exact)
float sd_triangle(vec2 p, vec2 p0, vec2 p1, vec2 p2) {
	vec2 e0 = p1 - p0, e1 = p2 - p1, e2 = p0 - p2;
	vec2 v0 = p - p0, v1 = p - p1, v2 = p - p2;
	vec2 pq0 = v0 - e0 * clamp(dot(v0, e0) / dot(e0, e0), 0.0, 1.0);
	vec2 pq1 = v1 - e1 * clamp(dot(v1, e1) / dot(e1, e1), 0.0, 1.0);
	vec2 pq2 = v2 - e2 * clamp(dot(v2, e2) / dot(e2, e2), 0.0, 1.0);
	float s = sign(e0.x * e2.y - e0.y * e2.x);
	vec2 d = min(min(vec2(dot(pq0, pq0), s * (v0.x * e0.y - v0.y * e0.x)),
		vec2(dot(pq1, pq1), s * (v1.x * e1.y - v1.y * e1.x))),
		vec2(dot(pq2, pq2), s * (v2.x * e2.y - v2.y * e2.x)));
	return -sqrt(d.x) * sign(d.y);
}

void fragment() {
	// point in metres, origin at the body centre, y up (the quad is shifted down by half the tail)
	vec2 p = (UV - 0.5) * quad_size;
	p.y = -p.y - tail_height * 0.5;
	float r = min(corner, min(box_size.x, box_size.y) * 0.5);
	float body = sd_round_box(p, box_size * 0.5, r);
	float bottom = -box_size.y * 0.5;
	float w = min(0.09, box_size.x * 0.18);
	float tail = sd_triangle(p,
		vec2(-w, bottom + border * 3.0),
		vec2(w * 0.7, bottom + border * 3.0),
		vec2(-w * 1.1, bottom - tail_height));
	float d = min(body, tail);
	float aa = max(fwidth(d), 0.0005);
	float shape = 1.0 - smoothstep(-aa, aa, d);
	float inner = 1.0 - smoothstep(-aa, aa, d + border);
	ALBEDO = mix(border_color.rgb, fill_color.rgb, inner);
	ALPHA = shape * alpha;
}
