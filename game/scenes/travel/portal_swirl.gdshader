shader_type canvas_item;
// Portal swirl (travel helper, Oct 11, 2026): twists whatever is on screen into a teal and violet vortex,
// sucks it toward the centre and ends in a white flash. progress 0 = untouched screen, 1 = full vortex.
// The portal plays it forward on the way out of a scene and backward on the way into the next one.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform float aspect = 1.7777778;
uniform float spin_dir = 1.0;
uniform vec4 teal : source_color = vec4(0.247, 0.941, 0.847, 1.0);
uniform vec4 violet : source_color = vec4(0.706, 0.361, 1.0, 1.0);
uniform vec4 ink : source_color = vec4(0.02, 0.03, 0.08, 1.0);

void fragment() {
	vec2 c = vec2(0.5);
	vec2 d = SCREEN_UV - c;
	d.x *= aspect;
	float r = length(d);
	float a = atan(d.y, d.x);
	float p = clamp(progress, 0.0, 1.0);
	float falloff = 1.0 - smoothstep(0.0, 1.15, r);
	// twist and pull the picture toward the centre
	float a2 = a + spin_dir * p * p * 11.0 * falloff;
	float pull = 1.0 - 0.62 * p * falloff;
	vec2 src = c + vec2(cos(a2), sin(a2)) * (r * pull) / vec2(aspect, 1.0);
	vec3 col = textureLod(screen_tex, src, p * 4.0).rgb;
	// teal/violet energy arms spiralling inward
	float arms = sin(a * 3.0 + spin_dir * (log(r + 0.03) * 7.0 - TIME * 9.0));
	float arm = smoothstep(0.55, 1.0, arms) * smoothstep(0.02, 0.22, r) * (1.0 - smoothstep(0.65, 1.25, r));
	vec3 tint = mix(teal.rgb, violet.rgb, 0.5 + 0.5 * sin(a * 2.0 - TIME * 2.5 + r * 8.0));
	col = mix(col, col * 0.5 + tint * 0.55, p * 0.7);
	col += tint * arm * p * 1.3;
	// a hard-edged anime speed ring that closes in, with an ink line inside it
	float ring_r = mix(1.25, 0.04, p);
	float ring_on = step(0.02, p) * (1.0 - smoothstep(0.85, 1.0, p));
	col = mix(col, teal.rgb * 1.5, smoothstep(0.03, 0.0, abs(r - ring_r)) * ring_on);
	col = mix(col, ink.rgb, smoothstep(0.012, 0.0, abs(r - ring_r + 0.04)) * ring_on * 0.8);
	// tunnel: the edges sink into ink as it closes
	col = mix(col, ink.rgb, smoothstep(0.3, 1.05, r) * p * 0.8);
	// bright core, then the flash
	float core = exp(-r * r * 28.0) * p * p;
	col += mix(violet.rgb, vec3(1.0), 0.45) * core * 1.6;
	col = mix(col, vec3(1.0, 0.985, 1.0), clamp(flash, 0.0, 1.0));
	COLOR = vec4(col, 1.0);
}
