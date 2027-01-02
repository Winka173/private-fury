shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,shadows_disabled;
// A splash: a column, and round it two sheets of water thrown up like a crown. Each sheet splits into fingers, the gaps run down between them,
// and what is left falls back. Nothing in it is fixed: count, height and lean of the fingers come from the seed.
// INSTANCE_CUSTOM: age, seed, how upright, weight. UV: round, up. UV2.x: 0 column, 1 outer crown, 2 inner crown.
#include "res://sea_tone.gdshaderinc"
uniform sampler2D noise_map:repeat_enable,filter_linear_mipmap;
uniform float dark;
varying vec4 flow;     // up, life, seed, part
varying vec2 finger;   // round, how many
varying vec3 pos;
float h11(float x){return fract(sin(x*127.1)*43758.5453);}
float comb(float a,float many,float id){return .5+.5*cos(a*many+1.5*sin(a*2.+id)+.8*sin(a*3.-id*2.));}
void vertex(){
    float part=UV2.x;
    float id=INSTANCE_CUSTOM.y*13.187+part*7.31;
    float a=h11(id),b=h11(id+1.7),c=h11(id+3.1);
    float up=clamp(INSTANCE_CUSTOM.z,0.,1.4);
    float born=part<.5?.03:(part<1.5?0.:.10);
    float last=part<.5?.92+.10*a:(part<1.5?.66+.10*b:.72);
    float f=clamp((INSTANCE_CUSTOM.x-born)/last,0.,1.);
    float g=pow(f,.68);
    float lift=4.*g*(1.-g);
    float ang=UV.x*6.283185;
    float z=UV.y;
    vec2 way=vec2(cos(ang),sin(ang));
    vec3 v;
    float many;
    if(part<.5){
        many=3.+floor(2.*a);
        float tooth=comb(ang,many,id);
        float high=(1.75+.7*b+1.1*up)*lift*(.90+.10*tooth);
        // Wide at the foot while it rises; the foot runs dry and the head swells when it turns over.
        float fat=mix(.44*(1.-.40*z),.21+.17*smoothstep(.35,.9,z),smoothstep(.15,.75,f));
        fat*=(.9+.25*a)*smoothstep(0.,.07,f)*sqrt(max(0.,1.-pow(z,2.6)));
        fat*=1.+.22*sin(ang*2.+z*7.+id-f*5.);
        v=vec3(way.x*fat,z*high,way.y*fat);
        vec2 lean=vec2(cos(id*3.),sin(id*3.))*(.10+.22*c);
        v.xz+=lean*z*z*high*.5;
    }else{
        bool outer=part<1.5;
        many=(outer?15.:11.)+floor(5.*a);
        float tooth=comb(ang,many,id);
        float side=.66+.34*sin(ang+id*2.)+.20*sin(ang*2.-id);
        float high=(outer?.62:.95)*(.8+.5*b)*(1.+.35*up)*lift*side;
        float reach=(outer?.34+1.02*g:.20+.62*g)*(.85+.3*c);
        float r=reach*(.62+.26*pow(z,1.6)*(1.+.3*f));
        v=vec3(way.x*r,z*high,way.y*r);
        v.xz+=way*.05*sin(ang*many*.5+z*3.);
    }
    v.x+=(1.-clamp(up,0.,1.))*.35*z*lift;
    v.y-=.03;
    if(f<=0. || f>=1.)v=vec3(0.,-3.,0.);
    VERTEX=v;
    pos=(MODEL_MATRIX*vec4(v,1.)).xyz;
    flow=vec4(z,f,id,part);
    finger=vec2(ang,many);
}
void fragment(){
    float z=flow.x,f=flow.y;
    float tooth=comb(finger.x,finger.y,flow.z);
    bool column=flow.w<.5;
    // Threads of water run up the sheet and slow down.
    float thread=texture(noise_map,vec2(finger.x*.42+flow.z,z*.22-f*.55)).a;
    float fine=texture(noise_map,vec2(finger.x*1.3-flow.z,z*.38-f*.8)).a;
    float bubble=texture(noise_map,vec2(finger.x*.50+flow.z*2.,z*.55-f*.7)).b;
    // The gaps: first at the lip between two fingers, later down to the foot, at last holes all over.
    // The crown ends in round lobes with a sharp notch between them (never a spike); later holes open everywhere and it falls apart.
    float holes=smoothstep(.38,1.,f)*(column?.95:.90);
    float have=.60+.62*(thread-.35)+.30*(fine-.5)+.18*bubble;
    float top=column?.58+.95*(thread-.22)+.30*(fine-.5):.34+.42*pow(tooth,.5)+.55*(thread-.45);
    float d=min(have-holes-(column?.38*z*z:.30*z),(top-z)*1.5);
    float e=fwidth(d)*.8+.02;
    float body=smoothstep(-e,e,d);
    if(body<.03)discard;
    float rim=1.-smoothstep(.0,.20,d);
    // Clear and green low down, where light comes through; white at every edge and wherever it is torn.
    // Water, not ice: white foam all the way up, a little sea colour at the foot, soft streaks; no facets.
    float white=clamp(rim*.9+smoothstep(.05,.45,z)*.70+.35*f+.10,0.,1.);
    vec3 col=mix(vec3(.58,.86,.93),vec3(1.,1.02,1.02),smoothstep(.10,.50,white));
    col=mix(col,col*vec3(.84,.94,.98),.75*smoothstep(.58,.28,thread*.6+fine*.45)*(1.-rim));
    ALBEDO=at_sea(col)*mix(vec3(1.),vec3(.34,.43,.57),clamp(dark*1.9,0.,1.));
    ALPHA=body*mix(.84,.98,smoothstep(.1,.5,white))*smoothstep(0.,.10,z+.03)*(1.-smoothstep(.86,1.,f));
}
