shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
// The route: a living wake behind the reader, a string of dots ahead.
#include "res://atlas_air.gdshaderinc"
uniform float done=0.;
varying float d;
void vertex(){d=-(MODEL_MATRIX*vec4(VERTEX,1.)).z;}
void fragment(){
    float s=UV.x;
    float x=UV.y*2.-1.;
    float ax=abs(x);
    float past=1.-smoothstep(done-.25,done+.25,s);
    float n=texture(grain,vec2(s*.11-clock*.05,x*.10)).a;
    float m=texture(grain,vec2(s*.23+clock*.03,x*.16+.4)).b;
    float edge=smoothstep(.34,.0,abs(ax-.66+.18*(n-.5)))*smoothstep(.34,.62,n+.25*m);
    float body=(1.-smoothstep(.1,.72,ax))*smoothstep(.36,.75,n*.8+m*.35);
    float wake=clamp(edge*.95+body*.62,0.,1.);
    vec2 q=vec2((fract(s/.92-clock*.0)-.5)*.92,x*.62);
    float dot_=1.-smoothstep(.125,.17,length(q));
    float halo=(1.-smoothstep(.15,.30,length(q)))*.42;
    vec3 white=tone_at(d,2.);
    vec3 ahead=mix(vec3(.02,.09,.15),mix(white,vec3(1.,.93,.74),.55),dot_);
    ALBEDO=show(mix(ahead,mix(white,vec3(1.,.90,.62),.25),past));
    ALPHA=mix(max(dot_*.92,halo),wake*.85,past)*(1.-haze_at(d));
}
