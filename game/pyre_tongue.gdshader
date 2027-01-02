shader_type spatial;
render_mode unshaded,cull_back,shadows_disabled;
// A fire that stays: seven leaning tongues that climb, break off and start again. UV2.x is which one.
#include "res://pyre.gdshaderinc"
void vertex(){
    vec4 fuel=INSTANCE_CUSTOM;
    float id=UV2.x;
    float seed=fract(sin(id*12.9+fuel.x*3.7)*437.5);
    float u=fract(clock*(.80+.45*seed)+seed*7.+id*.143);
    float a=id*2.4+fuel.x+seed*.8;
    float out_=id<.5?0.:.30+.22*seed;
    float grow=smoothstep(0.,.28,u)*(1.-pow(u,2.6));
    vec3 v=VERTEX;
    // The tip leans and whips, the foot stays put.
    float h=v.y;
    v.xz*=grow*(.40+.14*seed)*(1.-.15*h);
    v.y=h*grow*(id<.5?2.1:1.25+.7*seed);
    // The lens looks down: the flame leans up the screen so its point is seen.
    v.z-=.62*v.y*(.4+.6*h);
    v.x+=.20*h*h*sin(clock*7.+id*2.+fuel.x);
    vec3 at=vec3(cos(a),0.,sin(a))*out_*(1.-.45*u)+vec3(0.,u*(.25+.35*seed),0.);
    at.xz+=fuel.yz*.13*(at.y+v.y)*(at.y+v.y);
    VERTEX=at+v;
    face=normalize(NORMAL*vec3(1.,.4,1.));
    state=vec4(u,h,clamp(fuel.w,0.,1.),id);
}
void fragment(){
    float side=dot(normalize(face),normalize(vec3(-.5,.3,.8)));
    float heat=1.05-.78*state.y-.45*state.x+.22*side;
    vec3 col=heat>.78?vec3(1.,.95,.66):(heat>.48?vec3(1.,.78,.17):(heat>.18?vec3(1.,.47,.07):vec3(.83,.18,.06)));
    ALBEDO=lin(col)*1.12;
}
