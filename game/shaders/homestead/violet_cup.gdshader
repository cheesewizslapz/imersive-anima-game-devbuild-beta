shader_type spatial;
render_mode cull_disabled;
uniform float phase=0.;
void vertex(){
 float t=UV.y;
 VERTEX.x+=sin(TIME*.65+phase+t*2.)*.028*t*t;
}
void fragment(){
 float rim=smoothstep(.70,1.,UV.y);
 float ribs=pow(.5+.5*cos(UV.x*6.283185*18.),14.);
 float pores=sin(UV.x*215.+sin(UV.y*135.))*sin(UV.y*197.)*.009;
 vec3 purple=mix(vec3(.13,.035,.20),vec3(.39,.16,.44),UV.y);
 ALBEDO=purple+vec3(.07,.06,.08)*ribs+pores;
 ROUGHNESS=.54-rim*.13;
 SPECULAR=.38;
 BACKLIGHT=purple*.33;
 EMISSION=vec3(.08,.10,.16)*ribs*rim*.025;
}
