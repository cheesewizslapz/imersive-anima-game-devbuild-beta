shader_type spatial;
render_mode cull_disabled;
varying vec3 surface_position;
void vertex(){surface_position=VERTEX;}
void fragment(){
 float grain=sin(surface_position.x*121.+sin(surface_position.z*61.)*3.)*.5+.5;
 float fleck=sin(surface_position.x*179.)*sin(surface_position.z*193.)*.5+.5;
 float edge=smoothstep(0.,.18,UV.x)*smoothstep(0.,.18,1.-UV.x);
 ALBEDO=mix(vec3(.055,.065,.045),mix(vec3(.10,.17,.14),vec3(.23,.33,.25),grain*.55+fleck*.32),edge);
 ROUGHNESS=.64+fleck*.20;
 METALLIC=.18;SPECULAR=.24;
}
