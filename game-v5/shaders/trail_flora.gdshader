shader_type spatial;
render_mode cull_disabled;
uniform float wind_strength=.035;
uniform float dry_leaf=0.;
varying vec3 blade_colour;
void vertex(){
 float tip=UV.y*UV.y;
 float phase=INSTANCE_CUSTOM.r*6.28318;
 VERTEX.x+=sin(TIME*.85+phase+UV.y*2.)*wind_strength*tip;
 VERTEX.y+=sin(TIME*1.1+phase)*wind_strength*.35*tip;
 blade_colour=COLOR.rgb;
}
void fragment(){
 float side=abs(UV.x-.5)*2.;
 float rib=exp(-side*36.);
 float veins=pow(max(0.,cos((UV.y*9.-side*2.)*6.28318)),18.);
 ALBEDO=blade_colour*(.86+side*.16)+vec3(.025,.04,.018)*rib+veins*.012;
 ROUGHNESS=mix(.68,.94,dry_leaf);
 SPECULAR=.3;
 BACKLIGHT=blade_colour*.38*(1.-dry_leaf);
 NORMAL_MAP=normalize(vec3((veins-.5)*.018,(rib-.5)*.035,1.))*.5+.5;
 NORMAL_MAP_DEPTH=.3;
}
