shader_type spatial;
render_mode unshaded,cull_disabled;
// Gulls that sit on roofs and rocks, lift off when guns speak near them, circle once and come home. See isle_life.gd.
uniform float clock;
uniform float age=99.;
uniform float night;
uniform vec2 away=vec2(1.,0.);
varying float wing;
vec3 path(float t,vec4 dice,vec3 seat){
    // 0 sits, 1 is out on the round.
    float out_=smoothstep(0.,2.6,t)*(1.-smoothstep(9.,12.6,t));
    float a=atan(away.y,away.x)+(dice.x-.5)*1.6+t*(.42+.16*dice.y)*(dice.z>.5?1.:-1.);
    float r=3.2+3.4*dice.y;
    return seat+vec3(cos(a)*r,2.4+2.2*dice.z+.3*sin(t*2.+dice.x*9.),sin(a)*r)*out_;
}
void vertex(){
    vec4 dice=INSTANCE_CUSTOM;
    float t=max(0.,age-dice.x*.55);
    if(age>90.)t=0.;
    float fly=smoothstep(0.,.3,t)*(1.-smoothstep(12.2,12.6,t));
    vec3 seat=MODEL_MATRIX[3].xyz;
    vec3 p=path(t,dice,seat),q=path(t+.08,dice,seat);
    vec2 f=q.xz-p.xz;
    float yaw=fly>.02&&length(f)>.0005?atan(f.y,f.x):dice.y*6.28;
    vec3 v=VERTEX;
    float w=UV.x;
    // Folded along the back while they sit.
    float beat=sin(clock*(13.+4.*dice.z)+dice.x*20.)*.8+.15;
    vec3 folded=vec3(v.x-.13*w,.10-.05*w,sign(v.z)*(.035+.03*(1.-w)));
    vec3 spread=vec3(v.x,.05+w*.26*beat,v.z*(1.-.12*abs(beat)));
    if(UV.y>.5)v=mix(folded,spread,fly);
    else v.y+=(1.-fly)*step(.1,v.x)*.05*step(.6,fract(clock*.31+dice.x));
    v*=1.15;
    v.xz=vec2(v.x*cos(yaw)-v.z*sin(yaw),v.x*sin(yaw)+v.z*cos(yaw));
    // A beak, grey backs while the wings are shut, black tips in flight.
    wing=UV.y>.5?mix(.80,w,fly):w*2.;
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p+v,1.);
}
void fragment(){
    vec3 col=wing>1.2?vec3(1.,.66,.20):mix(vec3(.98,.98,1.),vec3(.34,.37,.44),smoothstep(.62,1.,wing));
    ALBEDO=mix(col,col*vec3(.36,.44,.62),night);
}
