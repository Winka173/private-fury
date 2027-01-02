shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://sea_tone.gdshaderinc"
// Every beast rises from its own water.
const vec3 DEEP[8]={vec3(.012,.049,.08),vec3(.008,.060,.062),vec3(.012,.030,.075),vec3(.030,.120,.190),vec3(.050,.012,.010),vec3(.014,.055,.055),vec3(.008,.060,.150),vec3(.040,.014,.095)};
const vec3 CREST[8]={vec3(.04,.29,.32),vec3(.05,.33,.27),vec3(.06,.18,.32),vec3(.22,.52,.66),vec3(.36,.075,.022),vec3(.11,.31,.27),vec3(.06,.36,.58),vec3(.24,.10,.44)};
uniform sampler2D swell:filter_linear_mipmap,repeat_enable;
uniform float age;
uniform float flash;
uniform float power;
uniform int region;
varying vec3 pos;
varying float crest;
void vertex(){
    vec2 v=VERTEX.xz;
    float radius=length(v);
    float w=sin(v.x*1.94+v.y*1.2-age*4.)*.048+sin(v.y*2.7+v.x*.61+age*3.)*.06+sin(v.x*.86+v.y*1.8+age*2.)*.075;
    float a=atan(v.y,v.x+.001);
    float surge_time=age-(region==1?.24:(region==2?.12:0.));
    float r=radius-max(surge_time-.24,0.)*4.4+.21*sin(5.*a+age*2.)+.16*cos(2.8*v.x+v.y);
    float front=exp(-r*r*.86)*smoothstep(.15,.51,surge_time)*power;
    float back=exp(-pow(abs(r+1.55),2.)*3.2)*.32*power;
    if(region==2 || region==6){
        float beat=max(.0,age-2.17);
        vec2 q=vec2(abs(v.x)-3.33,v.y-2.27);
        float offset=length(q)-beat*3.1+.16*cos(v.x*7.)+.18*sin(v.y*5.);
        float slap=exp(-4.2*offset*offset)*smoothstep(2.12,2.39,age)*(1.-smoothstep(2.44,3.45,age));
        w+=slap*.55;
        front+=slap;
    }
    float hull=abs(length(v*vec2(.56,1.21))-2.24);
    float displaced=exp(-hull*hull*2.)*smoothstep(.36,.95,age);
    w+=displaced*(.27+.13*cos(9.*a+age*5.));
    float drawdown=(region==2 || region==7)?.39*exp(-radius*radius*.042)*(1.-smoothstep(.44,.98,age)):0.;
    VERTEX.y=w+(front+back)*(.39+.065*cos(6.*a)+.042*sin(11.*a))*(1.-smoothstep(1.16,2.57,age))-drawdown;
    pos=VERTEX;
    crest=front+back+displaced*.78;
}
void fragment(){
    vec2 u=pos.xz*.11;
    vec3 n=texture(swell,u+vec2(-age*.075,age*.06)).rgb;
    vec3 m=texture(swell,u.yx*1.76+vec2(age*.08,age*.11)).rgb;
    vec2 ripple=n.xy+m.xy-1.;
    vec3 normal=normalize(cross(dFdx(pos),dFdy(pos)));
    vec3 col=mix(DEEP[clamp(region,0,7)],CREST[clamp(region,0,7)],clamp(pos.y*1.5+.37+ripple.x*.31,0.,1.));
    float froth=texture(swell,u*4.23+ripple*.075-vec2(.13,.075)*age).b;
    float foam=smoothstep(.58,1.13,crest*(.37+.47*froth)+pos.y*.36+n.b*.32+m.b*.31);
    if(region==5)col=mix(col,vec3(.07,.25,.24),.43);
    // Dawn light on the sky's own water.
    if(region==9)col=mix(vec3(.05,.12,.36),vec3(1.,.80,.78),clamp(pos.y*1.1+.14+ripple.x*.25,0.,1.));
    // Candle light through the glass.
    if(region==10)col=mix(vec3(.02,.30,.30),vec3(.86,1.,.86),clamp(pos.y*1.1+.10+ripple.x*.25,0.,1.));
    // Ink, and the paper that rises with it.
    if(region==11)col=mix(vec3(.10,.15,.36),vec3(.95,.84,.60),clamp(pos.y*1.1+.34+ripple.x*.25,0.,1.));
    if(region==4)col+=vec3(1.,.30,.05)*(exp(-length(pos.xz)*.30)*(.50+froth)+.55*smoothstep(.09,.0,abs(n.g-.5)));
    float glint=smoothstep(.37,.69,abs(ripple.x*.6+ripple.y*.5+normal.z*.65));
    col+=glint*at_sea(vec3(.44,.66,.8))*(.45+flash);
    col=mix(col,at_sea(vec3(.7,.91,.97)),foam*(.41+.45*froth));
    col=mix(col,vec3(.33,.42,.47),smoothstep(11.,77.,length(pos))*(region==4?.45:1.));
    ALBEDO=col*(1.+flash*.7);
}
