// Photo mode background blur (charscreen, Oct 12, 2026): sits between the backdrop and the stage, so only what is
// behind the character goes soft (a depth-of-field look).
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float amount = 2.5;

void fragment() {
	COLOR = vec4(textureLod(screen_tex, SCREEN_UV, amount).rgb, 1.0);
}
