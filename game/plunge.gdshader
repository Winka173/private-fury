shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
#include "res://sea_tone.gdshaderinc"
uniform sampler2D noise_map: repeat_enable,filter_linear_mipmap;
uniform float dark;
varying vec3 pos;
varying vec4 flow;
varying float thick;

void vertex(){
    float part=UV2.x;
    // Water jumps at once and falls slowly.
    float t=INSTANCE_CUSTOM.x+.075*smoothstep(0.,.05,INSTANCE_CUSTOM.x);
    float id=INSTANCE_CUSTOM.y*13.187;
    float angle=UV.x*6.283185;
    float z=VERTEX.y;
    float tilt=smoothstep(.04,1.32,INSTANCE_CUSTOM.z);
    float seed=id+part*2.398;
    float phase=seed+z*3.-t*6.;
    float ragged=sin(angle*3.+phase)+.55*cos(angle*5.-phase*1.4)+.38*cos(angle*8.+z*7.+seed);
    vec2 dir=VERTEX.xz;
    vec2 shift=vec2(cos(seed),sin(seed));
    bool crown=part>4.5;
    bool mainjet=part<.5;
    bool rebound=part>5.5;
    float u=max(0.,t-(crown?(rebound?.625:.0):(mainjet?.023:.055+.04*sin(seed))));
    float end=crown?(rebound?.61:.53):(mainjet?.94:.73+.15*cos(seed));
    float f=clamp(u/end,0.,1.);
    float strength=smoothstep(.0,.058,u)*(1.-smoothstep(.65,1.,f));
    float crest=4.*f*(1.-f);
    float lift=crest*(1.42+.32*cos(seed)+1.37*tilt);
    float r=0.;
    vec2 center=vec2(0.);
    float height=0.;
    if(crown){
        float radius=(rebound?.46:.16)+f*(rebound?.72:1.02);
        r=radius*(.69+.5*z+.16*ragged);
        height=z*crest*(rebound?.24:.47)*(.76+.24*ragged+.21*sin(angle*9.+seed));
        center.x=f*.48*(1.-tilt)+(rebound?.43:0.);
    }else{
        float spread=.32+.45*f;
        float neck=1.-.38*sin(z*3.14159)+.29*(1.-z);
        r=spread*neck*(1.+.26*ragged)*sqrt(max(.0,1.-pow(z,5.)));
        if(!mainjet)r*=.48;
        center.x=(.18+1.08*(1.-tilt))*z*crest+.39*f;
        center+=shift*z*(mainjet?.14:.39+f*.65)*crest;
        height=lift*z*.94*(mainjet?1.:.57+.26*cos(seed))*(1.+.09*ragged*(1.-z));
    }
    VERTEX=vec3(center.x+dir.x*r,height-.026,center.y+dir.y*r);
    if(strength<.001)VERTEX=vec3(0.);
    pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    flow=vec4(z,seed+u*1.32,strength,crown?1.:0.);
    thick=INSTANCE_CUSTOM.w;
}
void fragment(){
    vec3 n=normalize(cross(dFdx(pos),dFdy(pos)));
    float rim=1.-abs(dot(n,INV_VIEW_MATRIX[2].xyz));
    vec2 uv=pos.xz*.88+vec2(pos.y*.29,pos.y*.63-flow.y);
    vec3 grain=texture(noise_map,uv*.65).rgb;
    vec3 fine=texture(noise_map,uv*1.96+vec2(flow.y*.69,0.)).rgb;
    float froth=grain.r*.64+.45*grain.g+.22*grain.b;
    float z=flow.x;
    float light=clamp(.51+dot(n,vec3(-.39,.58,.19))*.35+.28*z,0.,1.);
    float bubbles=smoothstep(.40,1.05,froth+.19*z+.08*rim+.1*flow.w);
    vec3 col=mix(vec3(.20,.52,.62),vec3(.66,.92,.97),light);
    col=mix(col,vec3(.94,1.,1.05),bubbles*(.7+.28*light));
    ALBEDO=at_sea(col*(1.-dark*.79));
    float grit=froth*.64+.39*fine.g+.32*fine.b;
    float coverage=smoothstep(.33,1.08,grit+.32-.37*z-.25*flow.w);
    float skirt=1.-smoothstep(.51,.98,z);
    // Thin at its edges and torn at the top: water, not glass.
    float torn=smoothstep(.0,.34,grit*.62+.34-.72*z-.45*rim*rim);
    ALPHA=flow.z*torn*mix(1.,.45,smoothstep(.45,.92,rim))*mix(.90,.42,flow.w)*coverage*(.4+.6*skirt)*(.66+.34*thick)*smoothstep(.0,.095,pos.y);
}
