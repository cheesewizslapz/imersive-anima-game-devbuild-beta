shader_type spatial;
render_mode cull_disabled;
uniform vec4 leaf_colour : source_color = vec4(.06,.24,.17,1.);
uniform vec4 edge_colour : source_color = vec4(.17,.36,.27,1.);
uniform float leaf_roughness=.52;
uniform float backlight_strength=.36;
uniform float position_phase_strength=0.;
uniform float phase_offset=0.;
uniform float vertex_tint_strength=0.;
// A3 fix round: batched rosette blades (MultiMesh) carry their per-rosette phase in INSTANCE_CUSTOM.r.
uniform bool instance_phase=false;
void vertex(){
 float t=UV.y;
 float ph=phase_offset+(instance_phase?INSTANCE_CUSTOM.r:0.);
 float spatial_phase=dot((MODEL_MATRIX*vec4(0.,0.,0.,1.)).xz,vec2(.17,.11))*position_phase_strength;
 VERTEX.x+=sin(TIME*.8+ph+spatial_phase+COLOR.r*13.*vertex_tint_strength+t*3.)*.035*t*t;
 VERTEX.y+=sin(TIME*1.2+ph+spatial_phase+t*2.)*.025*t;
}
void fragment(){
 float d=abs(UV.x-.5);
 float main_vein=exp(-d*95.);
 float veins=pow(max(0.,cos((UV.y*13.-d*6.)*6.28318)),22.)*smoothstep(.01,.08,d);
 float cells=sin(UV.x*371.+sin(UV.y*132.))*sin(UV.y*233.)*.004;
 vec3 c=mix(leaf_colour.rgb,edge_colour.rgb,smoothstep(.25,.5,d));
 c+=vec3(.05,.09,.055)*main_vein+vec3(.015,.035,.019)*veins+cells;
 c*=mix(vec3(1.),COLOR.rgb,vertex_tint_strength);
 ALBEDO=c;
 ROUGHNESS=leaf_roughness+veins*.06;
 SPECULAR=.38;
 BACKLIGHT=c*backlight_strength;
 NORMAL_MAP=normalize(vec3((veins-.5)*.018,(main_vein-.5)*.028,1.))*.5+.5;
 NORMAL_MAP_DEPTH=.35;
}
