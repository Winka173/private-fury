shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never;
#include "res://sea_tone.gdshaderinc"
varying vec2 sea;
varying vec2 state;
uniform float clock;

void vertex(){
    sea=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
    state=INSTANCE_CUSTOM.xy;
}
void fragment(){
    vec2 p=UV*2.-1.;
    float wave=sin(sea.x*11.+clock*2.)*.065+cos(sea.y*19.-clock*2.6)*.046;
    float d=length(vec2(p.x,p.y+wave));
    float body=1.-smoothstep(.38,.95,d);
    float rim=smoothstep(.39,.55,d)*(1.-smoothstep(.55,.78,d));
    float ripple=rim*smoothstep(.12,.66,sin(sea.y*17.+sea.x*12.+clock*4.))*max(.0,-p.y);
    ALBEDO=mix(vec3(.018,.066,.084),vec3(.72,.91,.94)*(1.-state.y*.58),ripple*1.6);
    ALBEDO=at_sea(ALBEDO);
    ALPHA=(body*.54+ripple*.26)*state.x;
}
