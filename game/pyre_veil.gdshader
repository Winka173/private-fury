shader_type spatial;
render_mode unshaded,cull_back,skip_vertex_transform,shadows_disabled,depth_draw_never,blend_mix;
// Smoke, gas, mist and ink: the same faceted puffs, seen through a little. Each facet keeps one tone.
#include "res://pyre.gdshaderinc"

void vertex(){
    vec3 at,speed;
    float t,u;
    bool on=live(MODEL_MATRIX,INSTANCE_CUSTOM,at,speed,t,u);
    float seed=INSTANCE_CUSTOM.y;
    float size=mix(MODEL_MATRIX[1].x,MODEL_MATRIX[1].y,1.-pow(1.-clamp(u,0.,1.),2.));
    size*=smoothstep(-.05,.16,u)*(1.-.75*smoothstep(.62,1.,u));
    float air=MODEL_MATRIX[2].z;
    at.xz+=wind*air*t*(.5+.5*min(t,1.));
    vec3 axis=normalize(vec3(sin(seed*91.),2.,sin(seed*33.+1.)));
    mat3 r=turn(axis,seed*40.+t*.55);
    vec3 v=r*VERTEX*size;
    face=r*NORMAL;
    if(INSTANCE_CUSTOM.z>6.5){v.y*=.16;at.y=max(at.y,.05);}
    if(!on||size<.002)at=v=vec3(0.);
    paint=COLOR.rgb;
    state=vec4(u,INSTANCE_CUSTOM.z,INSTANCE_CUSTOM.w*(1.-smoothstep(.55,1.,u)),seed);
    tall=VERTEX.y;
    VERTEX=(VIEW_MATRIX*vec4(at+v,1.)).xyz;
}

void fragment(){
    float sun=dot(normalize(face),normalize(vec3(-.5,.9,.35)));
    float tone=sun>.55?1.08:(sun>.05?.95:.80);
    // What lies on the water is foam or film: almost one tone, no boulder.
    if(state.y>6.5&&state.y<7.5)tone=sun>.55?1.04:(sun>.05?.99:.93);
    vec3 col=lin(paint*tone)*mix(1.,mix(.50,.86,step(.72,max(paint.r,max(paint.g,paint.b)))),night);
    // Fresh smoke is still lit from inside.
    if(state.y>7.5)col=mix(col,lin(vec3(1.,.48,.12)),(1.-smoothstep(.0,.30,state.x))*(.8-.4*step(.05,sun)));
    ALBEDO=col;
    ALPHA=clamp(state.z,0.,1.);
}
