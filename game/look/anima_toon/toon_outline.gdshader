// Anima ink outline (Claude, Oct 11, 2026): draws the piece's back faces pushed outward as a dark line
// (the "inverted hull" method). Use it as the Next Pass of a toon material.
// The line keeps the same width on screen and fades out with distance, so far pieces don't turn to blobs.
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;

uniform vec4 outline_color : source_color = vec4(0.07, 0.06, 0.10, 1.0);
uniform float outline_px : hint_range(0.0, 8.0) = 3.0;   // line width in pixels at 1080p
uniform float fade_start = 25.0;                         // metres from the camera where the line starts thinning
uniform float fade_end = 70.0;                           // gone by here
// Hard-edged shapes (boxes) split their normals at corners, which leaves gaps in the line.
// 1 = smoothed normals stored in vertex colour (n * 0.5 + 0.5); nothing writes them yet (the piece factory
//     does not), so a mesh with no vertex colour (white) falls back to the mesh normal.
// 2 = push out from the object's centre (a vertex sitting exactly on the centre falls back to the mesh normal).
uniform int normal_source : hint_enum("Mesh normal", "Smoothed normal in vertex colour", "From object centre") = 0;

void vertex() {
	vec3 n = NORMAL;
	if (normal_source == 1) {
		// No vertex colour reads as white, which would push every vertex the same diagonal way.
		// A real unit normal never encodes as (nearly) white, so treat that as "no smoothed normal".
		vec3 c = COLOR.rgb * 2.0 - 1.0;
		if (min(COLOR.r, min(COLOR.g, COLOR.b)) < 0.95 && dot(c, c) > 0.0001) {
			n = normalize(c);
		}
	} else if (normal_source == 2) {
		if (dot(VERTEX, VERTEX) > 0.00000001) {
			n = normalize(VERTEX);
		}
	}
	vec4 view_pos = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec4 clip = PROJECTION_MATRIX * view_pos;
	vec3 n_view = normalize(MODELVIEW_NORMAL_MATRIX * n);
	vec2 n_clip = (PROJECTION_MATRIX * vec4(n_view, 0.0)).xy;
	float len = length(n_clip);
	if (len > 0.00001) {
		n_clip /= len;
	}
	float fade = 1.0 - smoothstep(fade_start, fade_end, length(view_pos.xyz));
	float px = outline_px * fade * (VIEWPORT_SIZE.y / 1080.0);
	clip.xy += n_clip * px * 2.0 / VIEWPORT_SIZE * clip.w;
	POSITION = clip;
}

void fragment() {
	ALBEDO = outline_color.rgb;
}
