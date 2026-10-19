// Anima planet atmosphere halo (Claude, Oct 11, 2026). Drawn on a slightly bigger sphere with front faces culled,
// so it only shows outside the planet's disc (the planet hides the rest). The glow is worked out from how close
// the view ray passes to the planet centre, so it fades smoothly to nothing at the shell's edge (no hard ring).
// Blue on the day side, a pink sunset edge at the terminator, faint on the night side. Additive, unshaded.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_front, shadows_disabled;

uniform vec3 day_color : source_color = vec3(0.45, 0.80, 1.0);
uniform vec3 sunset_color : source_color = vec3(1.0, 0.56, 0.78);
uniform vec3 night_color : source_color = vec3(0.30, 0.22, 0.62);
uniform float strength : hint_range(0.0, 6.0) = 1.4;
uniform float falloff : hint_range(0.5, 8.0) = 2.2;
uniform float shell_ratio = 1.06;              // shell radius / planet radius (globe.gd sets the mesh to match)
uniform float planet_radius = 1.0;             // object-space planet radius
uniform vec3 sun_direction = vec3(0.55, 0.35, 0.75);
uniform float night_strength : hint_range(0.0, 1.0) = 0.25;

varying vec3 v_world;

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 cam = CAMERA_POSITION_WORLD;
	vec3 ctr = NODE_POSITION_WORLD;
	float scale = length(MODEL_MATRIX[0].xyz);
	float R = planet_radius * scale;
	vec3 dir = normalize(v_world - cam);
	float t = dot(ctr - cam, dir);
	vec3 closest = cam + dir * t - ctr;
	float b = length(closest) / R;                 // 1 at the limb, shell_ratio at the shell edge
	float h = clamp((b - 1.0) / (shell_ratio - 1.0), 0.0, 1.0);
	float glow = pow(1.0 - h, falloff);
	vec3 up = normalize(closest);
	float sd = dot(up, normalize(sun_direction));
	vec3 c = mix(sunset_color, day_color, smoothstep(-0.02, 0.35, sd));
	c = mix(night_color, c, smoothstep(-0.30, 0.02, sd));
	float amt = mix(night_strength, 1.0, smoothstep(-0.35, 0.05, sd));
	ALBEDO = c * glow * strength * amt;
}
