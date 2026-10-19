shader_type spatial;
render_mode cull_disabled;
void vertex(){VERTEX.x+=sin(TIME*.8+UV.y*2.)*.009*UV.y*UV.y;}
void fragment(){
 vec3 base=mix(vec3(.055,.012,.095),vec3(.28,.075,.33),smoothstep(.15,1.,UV.y));
 float ribs=pow(.5+.5*cos(UV.x*31.4159),12.);
 ALBEDO=base+vec3(.035,.018,.04)*ribs;
 ROUGHNESS=.61;
 SPECULAR=.32;
 BACKLIGHT=base*.34;
}
