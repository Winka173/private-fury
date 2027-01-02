shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_always,cull_disabled,shadows_disabled;
// A ring of water thrown up by a blast, with the dust it drives before it. The mesh is a unit ring: x angle 0..1, y across 0..1.
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
#include "res://sea_tone.gdshaderinc"
uniform float clock;
uniform float night;
uniform float reach=10.;
uniform float open=.5;      // half width of the two gaps
uniform float dir=0.;
uniform float fade=1.;
uniform float shore=-11.3;  // it rises where the water begins
varying vec2 at;
varying float high;
varying float gap;
varying vec3 wp;
void vertex(){
    at=VERTEX.xy;
    float a=VERTEX.x*6.2831853;
    float off=abs(mod(a-dir+3.14159265,6.2831853)-3.14159265);
    off=min(off,3.14159265-off);
    gap=(off-open)*reach;
    float n=textureLod(grain,vec2(a*reach*.035,clock*.14),0.).a;
    float m=textureLod(grain,vec2(a*reach*.11,clock*.31+.4),0.).b;
    high=(.55+1.15*n+.55*m)*smoothstep(0.,1.5,gap)*fade;
    // Back slope, lip, face, foot.
    float y[5]=float[5](0.,.55,1.,.72,0.);
    float r[5]=float[5](-1.25,-.55,.12,.34,.62);
    int k=int(VERTEX.y*4.+.5);
    float d=reach+r[k]*(.7+.5*high);
    VERTEX=vec3(cos(a)*d,y[k]*high+.03,sin(a)*d);
    wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    if(gap<.02 || fade<.02 || wp.z<shore)discard;
    float s=at.x*reach*6.28;
    // Water drawn up in long streaks, foam that thickens to the lip and breaks into spray above it
    float n=texture(grain,vec2(s*.045,at.y*.22-clock*.35)).a;
    float b=texture(grain,vec2(s*.16,at.y*.10+clock*.55)).a;
    float f=texture(grain,vec2(s*.38+.3,at.y*.45-clock*.8)).a;
    float streak=b*.6+f*.4;
    vec3 col=mix(vec3(.06,.33,.44),vec3(.28,.68,.72),smoothstep(.25,.75,n*.6+.45*at.y));
    float lip=1.-smoothstep(.04,.34,abs(at.y-.52));
    float foam=smoothstep(.34,.80,streak*.75+lip*.42);
    col=mix(col,mix(vec3(.66,.87,.90),vec3(.97,1.,1.),smoothstep(.4,.7,f+.2*lip)),foam);
    col=at_sea(col);
    col=mix(col,vec3(.98,.76,.50),(1.-smoothstep(.0,.40,at.y))*.38*(.5+.5*n));
    col=mix(col,col*vec3(.30,.38,.58),night*.8);
    ALBEDO=col;
    float edge=smoothstep(.0,.16+.14*f,at.y)*smoothstep(1.,.80-.16*b,at.y);
    ALPHA=clamp(edge*smoothstep(.02,1.,gap)*(.80+.20*foam),0.,1.)*smoothstep(.0,.15,fade);
}
