shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled;
// A whirlwind in flat bands: ribbons of spray that wind up the funnel in three tones, open between them so the sea shows through.
#include "res://sea_tone.gdshaderinc"
uniform sampler2D turbulence:repeat_enable,filter_linear_mipmap;
uniform float age;
uniform float power;
uniform float night;
uniform float salt;
uniform float bolt;
uniform float gust;
uniform bool hostile;
varying vec3 polar;
varying float sun;
varying float back;
const float TURN=6.2831853;

void vertex(){
    float h=UV.y;
    float layer=UV2.x;
    float a=UV.x*TURN;
    float t=age+salt;
    float funnel=.42+1.02*pow(h,1.45)+1.75*pow(h,4.)+.62*exp(-h*21.);
    float r=funnel*mix(.72,1.,power)*(1.+.05*sin(a*3.-t*5.+h*9.));
    r*=layer>.5?.66:1.;
    vec2 drift=vec2(2.28+gust*.46,-2.94)*h;
    drift+=vec2(sin(h*6.3-t*2.6),cos(h*8.9-t*1.9))*(.42*h+.06);
    vec2 side=vec2(cos(a),sin(a));
    VERTEX=vec3(drift.x+r*side.x,h*10.4*(.31+.69*power),drift.y+r*side.y);
    polar=vec3(UV.x,h,layer);
    sun=dot(side,vec2(-.80,.60));
    back=side.y;
}

void fragment(){
    float t=age+salt;
    float h=polar.y,layer=polar.z;
    // Two families of ribbon, one wide and one thin, both climbing with the turn.
    float s=polar.x*3.-h*(4.6+1.5*h)-t*1.55+layer*.37;
    float wide=fract(s);
    float id=floor(s);
    float torn=.07*sin(polar.x*TURN*2.+t*3.+id*2.)+.05*sin(polar.x*TURN*5.-t*4.);
    float body=step(wide,.50+torn-.16*h);
    float thin=fract(polar.x*2.-h*7.4-t*1.9+.2*layer);
    float thread=step(thin,.10)*step(.12,h);
    float lip=step(.50+torn-.16*h-.10,wide)*body;
    vec3 shade=hostile?vec3(.21,.09,.36):vec3(.045,.20,.29);
    vec3 middle=hostile?vec3(.45,.24,.66):vec3(.15,.43,.54);
    vec3 bright=hostile?vec3(.80,.48,.86):vec3(.46,.76,.84);
    vec3 foam=hostile?vec3(1.,.80,.96):at_sea(vec3(.90,.99,1.));
    vec3 col=sun>.35?bright:(sun>-.25?middle:shade);
    if(layer>.5)col=mix(shade,middle,step(.2,sun));
    col=mix(col,foam,max(lip,thread));
    float skirt=step(h,.045+.02*sin(polar.x*TURN*7.+t*9.));
    col=mix(col,foam,skirt);
    float seen=max(max(body,thread),skirt);
    float alpha=seen*(back<0.?.62:.90)*(1.-smoothstep(.70,1.,h+.10*sin(polar.x*TURN*4.-t*2.)));
    col*=1.-night*.42;
    col+=bolt*vec3(.40,.62,.8)*(.15+.85*h)*max(lip,thread);
    ALBEDO=col;
    ALPHA=alpha*power;
}
