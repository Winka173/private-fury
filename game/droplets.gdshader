shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled;
// The drops of a splash: round beads on their own arcs, drawn out by their speed, gone where they meet the sea again.
#include "res://sea_tone.gdshaderinc"
uniform vec2 air;
uniform float dark;
uniform float detail;
varying float fade;
void vertex(){
    float id=UV2.y*67.3+INSTANCE_CUSTOM.y*17.21;
    vec4 s=fract(sin(vec4(7.31,13.97,3.91,8.73)*(id+1.))*2398.36);
    float w=length(MODEL_MATRIX[1].xyz);
    float t=INSTANCE_CUSTOM.x-.16*s.w*s.w;
    float turn=6.283185*s.z;
    float up=clamp(INSTANCE_CUSTOM.z,0.,1.2);
    // A few fly high and straight, most fan out low.
    float tall=s.y*s.y;
    vec3 speed=vec3(cos(turn),0.,sin(turn))*(1.9-1.2*tall)*(.45+s.x)+vec3(.9*(1.-min(up,1.)),3.1+5.6*tall+1.3*up,0.);
    vec3 p=vec3(cos(turn),0.,sin(turn))*.25+speed*t-vec3(0.,8.4*t*t,0.);
    float size=(.026+.052*s.w*s.w*s.w)*(1.-.35*clamp(t,0.,1.));
    vec3 now=speed-vec3(0.,16.8*t,0.);
    vec3 eye=INV_VIEW_MATRIX[2].xyz;
    vec3 run=normalize(now-eye*dot(now,eye)+vec3(.001));
    vec3 v=(run*VERTEX.x*(1.+.10*length(now))+cross(eye,run)*VERTEX.y)*size*2.;
    bool gone=t<=0. || p.y<-.02 || UV2.y>detail*(.35+.65*INSTANCE_CUSTOM.w);
    vec3 world=(MODEL_MATRIX*vec4(p,1.)).xyz+v*w;
    world.xz+=air*t*t*.3;
    POSITION=gone?vec4(0.,0.,-9.,1.):PROJECTION_MATRIX*VIEW_MATRIX*vec4(world,1.);
    fade=s.x;
}
void fragment(){
    vec2 q=UV*2.-1.;
    if(dot(q,q)>1.)discard;
    float light=smoothstep(-.7,.1,q.x-.4*q.y);
    ALBEDO=at_sea(mix(vec3(.50,.80,.88),vec3(1.,1.02,1.02),light*.8+.2*fade))*mix(vec3(1.),vec3(.34,.43,.57),clamp(dark*1.9,0.,1.));
}
