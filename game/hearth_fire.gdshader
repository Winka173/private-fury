shader_type spatial;
render_mode unshaded,blend_premul_alpha,depth_draw_never,cull_disabled,shadows_disabled;
// A small open fire: torches, baskets, lamps that burn. One upright card each, all of a place in one draw.
// INSTANCE_CUSTOM: phase, tone (0 wood, .5 witch green, 1 cold blue), height against width, unused.
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float clock;
uniform float night;
uniform float wind;
uniform float breeze=.4;
varying vec3 how;
void vertex(){
    how=INSTANCE_CUSTOM.xyz;
    float s=length(MODEL_MATRIX[0].xyz);
    vec3 up=normalize(vec3(0.,1.,0.)+INV_VIEW_MATRIX[1].xyz*.9);
    vec3 p=MODEL_MATRIX[3].xyz+INV_VIEW_MATRIX[0].xyz*VERTEX.x*s*2.6+up*(VERTEX.y+.34)*s*2.6;
    float h=max(0.,VERTEX.y+.2);
    p.xz+=vec2(cos(wind),sin(wind))*h*h*s*(.22+.30*breeze)*(1.+.4*sin(clock*3.1+how.x*20.));
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p+INV_VIEW_MATRIX[2].xyz*.05,1.);
}
void fragment(){
    vec2 p=vec2(UV.x*2.-1.,1.-UV.y)*vec2(1.3,1.3)-vec2(0.,.20);
    float t=clock*1.25+how.x*13.;
    float n=texture(grain,vec2(p.x*.16+how.x,p.y*.20-t*.34)).a-.5;
    float m=texture(grain,vec2(p.x*.30-how.x,p.y*.26-t*.52)).g-.5;
    float y=clamp(p.y/.98,0.,1.);
    float x=p.x+(.34*n+.10*sin(t*5.+p.y*6.))*y;
    float fork=.15*sin(t*2.3+how.x*9.)*y;
    float w=.40*pow(max(0.,1.-y),.62)*smoothstep(-.10,.16,p.y);
    float body=1.-abs(x-fork)/max(w,.001);
    // A second tongue beside the first.
    float w2=.24*pow(max(0.,1.-y*1.65),.7)*smoothstep(-.08,.12,p.y);
    body=max(body,1.-abs(x+.20-fork*.5+.05*sin(t*3.7))/max(w2,.001));
    body+=(m*1.5+n*.9)*(.25+y)-.35*y;
    float a=smoothstep(.0,.13,body)*step(-.10,p.y);
    float heat=body*.80+.34*(1.-y);
    vec3 c=mix(vec3(.80,.10,.015),vec3(1.,.36,.03),smoothstep(.10,.22,heat));
    c=mix(c,vec3(1.,.70,.10),smoothstep(.46,.58,heat));
    c=mix(c,vec3(1.,.95,.62),smoothstep(.78,.92,heat));
    vec3 green=mix(vec3(.04,.34,.20),mix(vec3(.22,.86,.46),vec3(.86,1.,.88),smoothstep(.60,.90,heat)),smoothstep(.10,.5,heat));
    vec3 blue=mix(vec3(.06,.22,.62),mix(vec3(.28,.76,1.),vec3(.92,1.,1.),smoothstep(.60,.90,heat)),smoothstep(.10,.5,heat));
    c=mix(c,green,smoothstep(.2,.45,how.y));
    c=mix(c,blue,smoothstep(.7,.9,how.y));
    // Embers that ride the draught.
    for(int i=0;i<3;i++){
        float k=float(i)*.37+how.x;
        float u=fract(t*.42+k);
        vec2 e=vec2((fract(k*7.3)-.5)*.5+.12*sin(u*9.+k*6.),.25+u*.95);
        float d=1.-smoothstep(.016,.034,length(p-e));
        d*=1.-u;
        c=mix(c,vec3(1.,.72,.26),d*(1.-a));
        a=max(a,d);
    }
    // The air round it takes the light after dark.
    float halo=pow(max(0.,1.-length(vec2(p.x,(p.y-.22)*.95))/1.02),2.2)*(.10+.34*night)*(.9+.1*sin(t*9.));
    vec3 tint=mix(mix(vec3(1.,.50,.14),vec3(.25,1.,.55),smoothstep(.2,.45,how.y)),vec3(.3,.75,1.),smoothstep(.7,.9,how.y));
    ALBEDO=c*a+tint*halo*(1.-a);
    ALPHA=a;
}
