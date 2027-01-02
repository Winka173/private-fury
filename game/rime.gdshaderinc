// What frost makes of a hull or a hide: glazed planks, snow on all that faces up, white veins, a cold edge.
// frost: 0 none, .45 frozen hard, more in the last seconds of the Ice Dragon.
float rime_dot(vec3 c){return fract(sin(dot(c,vec3(12.9898,78.233,37.719)))*43758.5453);}
float rime_noise(vec3 p){
    vec3 c=floor(p);
    vec3 f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(mix(rime_dot(c),rime_dot(c+vec3(1.,0.,0.)),f.x),mix(rime_dot(c+vec3(0.,1.,0.)),rime_dot(c+vec3(1.,1.,0.)),f.x),f.y),
        mix(mix(rime_dot(c+vec3(0.,0.,1.)),rime_dot(c+vec3(1.,0.,1.)),f.x),mix(rime_dot(c+vec3(0.,1.,1.)),rime_dot(c+1.),f.x),f.y),f.z);
}
vec3 rime(vec3 col,vec3 n,vec3 eye,vec3 at,float high,float frost,float time){
    if(frost<=.002)return col;
    float hard=smoothstep(0.,.45,frost);
    float a=rime_noise(at*2.1);
    float b=rime_noise(at*6.7+3.1);
    float rough=a*.62+b*.38;
    // It creeps: first the low planks and the edges, then everything.
    float taken=smoothstep(-.12,.12,hard*1.25-rough-.10*clamp(high*.4,0.,1.));
    float lum=dot(col,vec3(.30,.55,.15));
    float facing=clamp(dot(n,eye),0.,1.);
    float rim=pow(1.-facing,2.);
    vec3 glaze=mix(vec3(.13,.43,.60),vec3(.58,.88,.98),clamp(lum*1.1,0.,1.));
    glaze*=.78+.30*clamp(dot(n,normalize(vec3(-.74,1.,.34))),0.,1.);
    glaze=mix(glaze,col*vec3(.66,.98,1.18),.26);
    glaze+=vec3(.50,.80,.86)*(1.-smoothstep(.010,.034,abs(rime_noise(at*2.2+9.)-.5)))*.34;
    glaze=mix(glaze,vec3(.80,.98,1.),rim*.45);
    float snow=smoothstep(.56,.92,.50*n.y+.62*rough);
    glaze=mix(glaze,mix(vec3(.72,.86,.98),vec3(1.),clamp(.25+.8*n.y,0.,1.)),snow*.80);
    // The sea froze where it washed the side.
    glaze=mix(glaze,vec3(.90,.99,1.),(1.-smoothstep(.06,.34+.30*b,high))*.80);
    float id=rime_dot(floor(at*17.));
    glaze+=vec3(.75,.95,1.)*step(.975,id)*pow(.5+.5*sin(time*2.3+id*7000.),8.);
    glaze*=vec3(.90,1.,1.07);
    return mix(col,glaze,taken*mix(.90,1.,hard));
}
