// Anima place marker (Claude, Oct 11, 2026): a glowing dot with a soft halo and a thin ring, pulsing gently,
// for the globe and the map table. One shader for every marker: colour, size of the ring, pulse phase and
// "billboard or lying flat" come from per-instance uniforms (set_instance_shader_parameter), so all markers share
// one material. Additive and unshaded; above 1.0 brightness, so the environment's glow catches the core.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;

global uniform float anima_time;

instance uniform vec4 color : source_color = vec4(0.25, 0.94, 0.85, 1.0);
instance uniform float energy = 3.0;
instance uniform float ring = 0.0;          // 0 = dot only, 1 = dot + ring (travel destinations, the hub)
instance uniform float billboard = 1.0;     // 1 = faces the camera, 0 = lies in the mesh plane (flat ring on a map)
instance uniform float phase = 0.0;
instance uniform float hide_far_side = 0.0; // globe markers: 0..1, fade when the spot turns away from the camera
uniform float pulse_speed = 0.8;

varying float v_facing;

void vertex() {
	vec3 centre_w = NODE_POSITION_WORLD;
	// globe markers: facing = how much the marker's outward direction (its local +Z) looks at the camera
	vec3 out_w = normalize((MODEL_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz);
	v_facing = dot(out_w, normalize(CAMERA_POSITION_WORLD - centre_w));
	if (billboard > 0.5) {
		float s = length(MODEL_MATRIX[0].xyz);
		vec3 right = INV_VIEW_MATRIX[0].xyz;
		vec3 upv = INV_VIEW_MATRIX[1].xyz;
		vec3 w = centre_w + (right * VERTEX.x + upv * VERTEX.y) * s;
		POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
	}
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float pulse = 0.5 + 0.5 * sin(anima_time * pulse_speed * TAU + phase);
	float core = 1.0 - smoothstep(0.16, 0.24, r);
	float halo = pow(max(1.0 - r, 0.0), 2.4) * 0.55;
	float rr = mix(0.62, 0.86, pulse);
	float ring_line = (1.0 - smoothstep(0.035, 0.07, abs(r - rr))) * ring * (1.0 - pulse * 0.6);
	float a = core * energy + halo * energy * 0.35 + ring_line * energy * 0.8;
	float vis = mix(1.0, smoothstep(-0.02, 0.22, v_facing), hide_far_side);
	ALBEDO = color.rgb * a * vis * color.a;
}
