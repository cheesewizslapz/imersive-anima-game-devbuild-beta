// Photo mode colour filter (charscreen, Oct 12, 2026): colour, saturation, contrast, sepia and brightness on what is
// under it on screen.
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform vec3 tint = vec3(1.0);
uniform float saturation = 1.0;
uniform float contrast = 1.0;
uniform float sepia = 0.0;
uniform float brightness = 1.0;

void fragment() {
	vec3 c = textureLod(screen_tex, SCREEN_UV, 0.0).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, saturation);
	c = mix(c, vec3(l * 1.07, l * 0.74, l * 0.43), sepia);
	c = (c - 0.5) * contrast + 0.5;
	COLOR = vec4(c * tint * brightness, 1.0);
}
