shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;

uniform sampler2D rock_texture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_texture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 island_normal;
varying vec3 island_position;

float field(vec3 p) {
	vec3 cell = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec3 h = vec3(127.1, 311.7, 74.7);
	float a = fract(sin(dot(cell, h)) * 43758.5453);
	float b = fract(sin(dot(cell + vec3(1, 0, 0), h)) * 43758.5453);
	float c = fract(sin(dot(cell + vec3(0, 1, 0), h)) * 43758.5453);
	float d = fract(sin(dot(cell + vec3(1, 1, 0), h)) * 43758.5453);
	float e = fract(sin(dot(cell + vec3(0, 0, 1), h)) * 43758.5453);
	float g = fract(sin(dot(cell + vec3(1, 0, 1), h)) * 43758.5453);
	float j = fract(sin(dot(cell + vec3(0, 1, 1), h)) * 43758.5453);
	float k = fract(sin(dot(cell + vec3(1, 1, 1), h)) * 43758.5453);
	return mix(mix(mix(a,b,f.x),mix(c,d,f.x),f.y),mix(mix(e,g,f.x),mix(j,k,f.x),f.y),f.z);
}

void vertex() {
	island_normal = NORMAL;
	island_position = VERTEX;
}

void fragment() {
	vec3 normal = normalize(island_normal);
	vec3 axes = pow(abs(normal), vec3(4.0));
	axes /= max(axes.x + axes.y + axes.z, 0.001);
	// Blend projections through curved rock faces instead of switching axes.
	vec3 rock = texture(rock_texture, island_position.yz / 95.0).rgb * axes.x
		+ texture(rock_texture, island_position.xz / 95.0).rgb * axes.y
		+ texture(rock_texture, island_position.xy / 95.0).rgb * axes.z;
	vec3 moss = texture(moss_texture, island_position.yz / 65.0).rgb * axes.x
		+ texture(moss_texture, island_position.xz / 65.0).rgb * axes.y
		+ texture(moss_texture, island_position.xy / 65.0).rgb * axes.z;
	float slope = smoothstep(-0.28, 0.62, normal.y);
	float variation = field(island_position / 170.0) * 0.72 + field(island_position / 53.0) * 0.28;
	float coverage = clamp(0.12 + slope * 0.75 + (variation - 0.5) * 0.65, 0.0, 0.96);
	ALBEDO = mix(rock * vec3(0.88, 0.94, 0.94), moss * vec3(0.83, 0.96, 0.82), coverage);
	ROUGHNESS = 1.0;
}
