shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled;
// Broken planking thrown up where two hulls meet. INSTANCE_CUSTOM: birth, seed, force, heading.
uniform float clock;
uniform float night;
varying vec3 at;
varying float seed;
void vertex(){
    float t=clock-INSTANCE_CUSTOM.x;
    vec4 s=fract(sin(vec4(1.81,4.13,6.62,8.37)*(INSTANCE_CUSTOM.y*61.+float(INSTANCE_ID)*3.7))*2398.6);
    seed=s.x;
    float life=1.15+.75*s.w;
    // Half fly along the contact line, half straight up and over.
    float a=INSTANCE_CUSTOM.w+(s.x<.5?1.57:-1.57)+(s.y-.5)*2.2;
    float v=(1.5+3.8*s.z)*(.55+.55*INSTANCE_CUSTOM.z);
    vec3 p=vec3(cos(a)*v*t,.55+(3.1+3.6*s.w)*(.6+.4*INSTANCE_CUSTOM.z)*t-6.4*t*t,sin(a)*v*t);
    float wet=step(p.y,.04);
    p.y=max(p.y,.045+.02*sin(clock*3.+s.x*9.));
    float spin=(6.+13.*s.y)*min(t,.9);
    vec3 q=VERTEX*vec3(.13+.34*s.y,.030+.02*s.x,.035+.05*s.z)*(.85+.4*INSTANCE_CUSTOM.z);
    mat2 r=mat2(vec2(cos(spin),sin(spin)),vec2(-sin(spin),cos(spin)));
    if(wet<.5)q.xy=r*q.xy;
    float yaw=s.w*6.28+spin*.4;
    q.xz=mat2(vec2(cos(yaw),sin(yaw)),vec2(-sin(yaw),cos(yaw)))*q.xz;
    float keep=step(0.,t)*(1.-smoothstep(life,life+.55,t));
    VERTEX=(p+q)*step(.001,keep)*1.;
    VERTEX=mix(p,p+q,keep);
    if(keep<=0.)VERTEX=vec3(0.);
    at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 n=normalize(cross(dFdx(at),dFdy(at)));
    if(n.y<0.)n=-n;
    vec3 col=mix(vec3(.46,.27,.13),vec3(.90,.68,.40),seed)*(.62+.55*max(0.,dot(n,normalize(vec3(-.74,1.,.34)))));
    ALBEDO=mix(col,col*vec3(.38,.45,.66),night);
}
