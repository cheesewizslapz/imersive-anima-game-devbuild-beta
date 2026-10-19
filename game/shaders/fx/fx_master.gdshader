shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 tint : source_color = vec4(1.0, 0.45, 0.08, 1.0);
uniform float intensity = 0.9;
uniform float progress = 1.0;
uniform float seed = 0.0;
uniform float softness = 0.5;
uniform float flame_time = 0.0;
uniform float crisp : hint_range(0.0, 1.0) = 0.0;

varying vec4 vcol;

void vertex() {
	vcol = COLOR;
	float tip = COLOR.r;
	VERTEX += NORMAL * sin(flame_time * 14.0 + COLOR.b * 40.0 + VERTEX.y * 6.0 + seed) * 0.03 * tip;
}

void fragment() {
	float along = vcol.r;
	float across = abs(UV.y - 0.5) * 2.0;
	float body = (1.0 - pow(across, mix(1.5, 3.0, softness))) * (1.0 - pow(along, 3.0) * 0.9);
	float n = sin(UV.x * 25.0 + flame_time * 18.0 + vcol.b * 50.0 + seed) * 0.5 + 0.5;
	float a = clamp(body * (0.75 + 0.25 * n), 0.0, 1.0) * vcol.a * progress;
	a = mix(a, step(0.12, a) * vcol.a * progress, crisp);
	float core = 1.0 - clamp(along * 0.9 + across * 0.8, 0.0, 1.0);
	vec3 mid = tint.rgb;
	vec3 dark = tint.rgb * vec3(0.55, 0.15, 0.05);
	vec3 col = mix(mid, dark, smoothstep(0.35, 1.0, along + across * 0.5));
	col = mix(col, vec3(1.0, 0.97, 0.85), smoothstep(0.55, 1.0, core));
	ALBEDO = col * intensity;
	ALPHA = a;
}
