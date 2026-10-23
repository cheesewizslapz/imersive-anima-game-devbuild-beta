shader_type spatial;
render_mode cull_disabled,depth_prepass_alpha;
uniform sampler2D leaf_texture : source_color,filter_linear_mipmap,repeat_enable;
uniform vec4 tint : source_color = vec4(.72,.94,.81,1.);
uniform float wind_strength=.07;
void vertex(){
 float tip=clamp(abs(VERTEX.y)*.15,0.,1.);
 VERTEX.x+=sin(TIME*1.25+VERTEX.y*.64+VERTEX.z)*tip*wind_strength;
 VERTEX.z+=cos(TIME*.9+VERTEX.x*.6)*tip*wind_strength*.5;
}
void fragment(){
 vec4 tex=texture(leaf_texture,UV);
 ALBEDO=tex.rgb*tint.rgb;
 ALPHA=tex.a;
 ALPHA_SCISSOR_THRESHOLD=.4;
 ROUGHNESS=.68;
 BACKLIGHT=ALBEDO*.24;
}
