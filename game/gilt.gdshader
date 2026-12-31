shader_type spatial;
render_mode unshaded,cull_disabled;
// Cast gold. Faceted light, a warm bounce from below and a slow glint.
uniform float night=0.;
varying vec3 at;
varying float shade;
void vertex(){at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;shade=dot(COLOR.rgb,vec3(.3,.5,.2));}
void fragment(){
    vec3 n=normalize(cross(dFdx(at),dFdy(at)));
    if(n.y<0.)n=-n;
    float sun=max(dot(n,normalize(vec3(-.655,1.,.386))),0.);
    float glint=pow(max(0.,sin(at.x*2.1-at.y*1.3+TIME*1.1)),26.);
    vec3 col=mix(vec3(.42,.20,.05),vec3(1.,.74,.24),sun)*(.72+.45*shade);
    col+=vec3(1.,.9,.6)*(pow(sun,9.)*.42+glint*.35*sun);
    ALBEDO=mix(col,col*vec3(.42,.45,.62)+vec3(.10,.06,.02),night);
}
