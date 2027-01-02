shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled;
// Dark rock that is hot inside. COLOR.r: glowing mouth, COLOR.g: height up the cone. lava=1 is a flying lump with cracks.
uniform float clock;
uniform float lava=0.;
varying vec3 up;
varying vec3 own;
void vertex(){up=normalize(mat3(MODEL_MATRIX)*NORMAL);own=NORMAL;}
void fragment(){
    float sun=dot(normalize(up),normalize(vec3(-.5,.9,.35)));
    vec3 col=pow(vec3(.42,.33,.35)*(sun>.5?1.25:(sun>.0?.92:.62)),vec3(2.2));
    float beat=.85+.15*sin(clock*3.1);
    vec3 hot=pow(vec3(1.,.62,.14),vec3(2.2));
    if(lava>.5){
        // Three broad cracks and a heart that shows where two faces meet.
        float crack=step(.55,fract(own.x*2.1+own.y*3.3+own.z*1.7));
        col=mix(col,hot*(1.1+.3*beat),crack*step(-.55,sun));
    }else{
        col=mix(col,pow(vec3(1.,.42,.10),vec3(2.2)),step(.86,COLOR.g)*.8*beat);
        col=mix(col,mix(hot,pow(vec3(1.,.9,.55),vec3(2.2)),.5+.5*sin(clock*2.3))*1.15,step(.5,COLOR.r));
    }
    ALBEDO=col;
}
