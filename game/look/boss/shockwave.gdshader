// Expanding ground ring for the dragon stomp (a flat disc; progress 0..1 is driven by the boss script).
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec4 ring_a : source_color = vec4(1.0, 0.1, 0.8, 1.0);
uniform vec4 ring_b : source_color = vec4(0.1, 0.9, 1.0, 1.0);
varying vec2 uvp;
void vertex() { uvp = UV * 2.0 - 1.0; }
void fragment() {
	float r = length(uvp);
	float edge = progress;
	float w = 0.12 + 0.1 * progress;
	float ring = smoothstep(edge - w, edge, r) * (1.0 - smoothstep(edge, edge + 0.02, r));
	float a = ring * (1.0 - progress);
	vec3 c = mix(ring_a.rgb, ring_b.rgb, r);
	ALBEDO = c * 3.0;
	ALPHA = clamp(a, 0.0, 1.0);
}
