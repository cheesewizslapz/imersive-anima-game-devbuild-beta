shader_type spatial;
void fragment() {
	float board = floor(UV.x * 8.0);
	float seam = smoothstep(0.015, 0.045, min(fract(UV.x * 8.0), 1.0 - fract(UV.x * 8.0)));
	float grain = sin(UV.y * 170.0 + sin(UV.x * 60.0) * 2.0) * 0.035;
	float shade = 0.88 + 0.12 * sin(board * 13.7);
	ALBEDO = mix(vec3(0.07, 0.045, 0.025), vec3(0.32, 0.19, 0.09) * shade + grain, seam);
	ROUGHNESS = 0.96;
	SPECULAR = 0.16;
}
