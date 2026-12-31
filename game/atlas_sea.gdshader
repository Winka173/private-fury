shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://atlas_air.gdshaderinc"
uniform sampler2D chart:filter_linear,repeat_disable;
uniform vec3 whirl;
uniform vec4 chasm;
uniform vec4 vessel;
uniform float way=0.;
varying vec3 wp;
varying vec3 deep;
varying vec3 shoal;
varying vec3 foam;
varying vec3 air;
varying vec4 hot;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float d=-p.z;
    vec2 q=vec2(p.x,d)-whirl.xy;
    float r=length(q)/whirl.z;
    if(r<1.35){float k=1.-smoothstep(.0,1.28,r);p.y-=3.6*k*k;}
    else if(r>1.5)p.y+=.05*sin(p.x*.9+clock*1.1)*sin(d*.7-clock*.8);
    wp=p;
    deep=tone_at(d,0.);shoal=tone_at(d,1.);foam=tone_at(d,2.);air=tone_at(d,3.);hot=vec4(tone_at(d,6.),haze_at(d));
    VERTEX=(inverse(MODEL_MATRIX)*vec4(p,1.)).xyz;
}
void fragment(){
    float d=-wp.z;
    vec2 p=vec2(wp.x,d);
    vec4 m=texture(chart,vec2(wp.x/48.+.5,d/SPAN));
    float shore=m.r*9.5-1.5;
    float t=clock;
    vec4 n=texture(grain,p*.085+vec2(t*.011,-t*.016));
    vec4 k=texture(grain,p*.047+vec2(-t*.008,t*.006)+n.ga*.045);
    float wob=n.g-.5;
    float near=exp(-max(shore,0.)*.62);
    // Bed and body of the water
    float reef=smoothstep(.52,.70,m.a+.10*(k.a-.5))*smoothstep(4.4,1.2,shore);
    float depth=clamp(near*1.12+.20*(m.a-.45)*smoothstep(6.,1.5,shore)+.16*(k.g-.5),0.,1.);
    vec3 col=mix(deep,shoal,depth);
    col=mix(col,col*vec3(.55,.74,.80),reef*.55);
    col*=.90+.24*k.g;
    // Netted light, stronger over the shallows
    float net=n.r*.6+k.r*.7;
    col+=foam*net*(.05+.20*near);
    // Long swell crests drift down the chart
    float crest=sin(d*1.15+wp.x*.22+5.*k.g+t*.7);
    col+=foam*.10*smoothstep(.86,1.,crest)*smoothstep(.45,.62,n.a);
    // Current streaks
    float flow=texture(grain,vec2(wp.x*.13+k.g*.10,d*.018-t*.012)).a;
    col+=foam*.10*smoothstep(.62,.80,flow)*smoothstep(1.2,3.,shore);
    // Surf: one breathing edge and two sets rolling in
    float edge=shore+wob*.30;
    float surf=1.-smoothstep(.10,.24+.06*sin(t*1.3+wp.x),edge);
    float roll=fract(edge*.62+t*.13);
    float sets=smoothstep(.80,.93,roll)*(1.-smoothstep(.95,1.,roll))*(1.-smoothstep(.4,2.5,edge))*smoothstep(.12,.34,n.b+.35*k.g);
    float white=clamp(surf+sets*.75,0.,1.);
    if(whirl.z>0.){
        vec2 q=p-whirl.xy;
        float r=length(q)/whirl.z;
        if(r<1.45){
            float a=atan(q.y,q.x);
            float s=a+2.6*log(.10+r)+t*.95;
            vec2 u=vec2(s*.4775,r*1.6-t*.05);
            float arm=.5+.5*sin(s*4.+3.*texture(grain,vec2(s*.15915,r*.7-t*.10)).g);
            float fleck=textureLod(grain,vec2(s*.31831*2.,r*1.1-t*.16),0.).a;
            float body=1.-smoothstep(.95,1.42,r);
            vec3 pit=mix(vec3(.012,.03,.09),shoal*.95,smoothstep(.02,.95,r));
            pit+=shoal*.30*arm*smoothstep(.12,.6,r);
            float curl=smoothstep(.62,.95,arm*.72+fleck*.46)*smoothstep(.08,.4,r);
            float rim=smoothstep(.09,.0,abs(r-.98+.05*sin(a*3.+t)))*smoothstep(.38,.6,fleck);
            col=mix(col,pit,body);
            white=max(white*(1.-body),max(curl*.85,rim)*body);
        }
    }
    if(chasm.z>0. && d>300.){
        vec2 q=(p-chasm.xy)/chasm.zw;
        float a=atan(q.y,q.x);
        float r=length(q)/(1.+.07*sin(3.*a+1.)+.045*sin(5.*a+.4));
        if(r<1.02)discard;
        float pull=1.-smoothstep(1.02,1.9,r);
        float run=textureLod(grain,vec2(a*.9549,r*.55+t*.13),0.).a;
        white=max(white,pull*smoothstep(.50,.70,run+pull*.16));
    }
    // The player's ship: a bow wave under way, rings at rest
    vec2 v=p-vessel.xy;
    if(dot(v,v)<60.){
        float along=dot(v,vessel.zw);
        float side=abs(dot(v,vec2(-vessel.w,vessel.z)));
        float back=1.5-along;
        float arm=abs(side-.12-back*.24);
        float trail=smoothstep(.0,.5,back)*(1.-smoothstep(3.,6.5,back));
        float w=(1.-smoothstep(.05,.22+.05*back,arm))*trail+(1.-smoothstep(.1,.5+.05*back,side))*trail*smoothstep(1.6,2.6,back)*.7;
        white=max(white,way*w*smoothstep(.22,.5,n.b+.5*k.g));
        float hull=length(vec2(along*.62,side*1.5));
        float ring=fract(hull*.55-t*.35);
        white=max(white,(1.-way)*.42*smoothstep(.86,.97,ring)*(1.-smoothstep(1.1,2.3,hull)));
        vec2 cast=v-vec2(.60,.26);
        float sh=length(vec2(dot(cast,vessel.zw)*.58,dot(cast,vec2(-vessel.w,vessel.z))*1.35));
        m.g*=.45+.55*smoothstep(.55,1.15,sh);
    }
    col=mix(col,foam,white*.92);
    // Shade of the land, the sails and the clouds
    col*=mix(vec3(.50,.56,.70),vec3(1.),m.g);
    col*=1.-.20*cloud_shade(p);
    // Glints
    float spark=smoothstep(.80,.96,n.b)*smoothstep(.55,.75,k.a);
    col+=foam*spark*.55*m.g;
    col+=hot.rgb*m.b*(.60+.25*net)*(.9+.1*sin(t*2.3+d));
    col+=vec3(.30,.38,.52)*bolt*(1.-smoothstep(20.,34.,abs(d-118.)));
    ALBEDO=show(mix(col,air,hot.a));
}
