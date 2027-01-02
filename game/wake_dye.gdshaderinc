// The bought colours of a wake. 1 crimson, 2 jade, 3 gold dust, 4 star dust, 5 ghost mist, 6 ink.
const vec3 WAKE_LOW[7]={vec3(1.),vec3(.60,.03,.07),vec3(.02,.55,.34),vec3(.80,.44,.03),vec3(.27,.13,.74),vec3(.55,.74,.76),vec3(.06,.09,.28)};
const vec3 WAKE_TOP[7]={vec3(1.),vec3(1.,.50,.42),vec3(.66,1.,.80),vec3(1.,.91,.50),vec3(.84,.72,1.),vec3(.95,1.,.98),vec3(.30,.42,.86)};
vec3 wake_dye(int k,float thick,float dark){
    return mix(WAKE_LOW[k],WAKE_TOP[k],clamp(thick,0.,1.))*mix(1.,.80,dark);
}
// Four-pointed glints that come and go, each in its own square of the sea.
float wake_glint(int k,vec2 world,float time){
    if(k!=3 && k!=4)return 0.;
    vec2 seed=world*(k==3?1.9:1.5);
    vec2 id=floor(seed);
    float a=fract(sin(dot(id,vec2(12.99,78.23)))*43758.5);
    float b=fract(a*91.7);
    vec2 p=abs(fract(seed)-vec2(.3+.4*a,.3+.4*b));
    float beat=pow(max(0.,sin(time*(2.6+2.*b)+a*40.)),3.);
    float shape=clamp(1.8-(p.x+p.y+40.*p.x*p.y)*(k==3?7.:5.6),0.,1.);
    return shape*beat*step(.25,b);
}
