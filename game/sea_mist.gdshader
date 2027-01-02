shader_type spatial;
render_mode depth_test_disabled,unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
// Banks of mist that stand round the ship as far as its guns still see, and drift. Where the lamp burns they part.
// INSTANCE_CUSTOM: phase, angle, row (0 near, 1 far), size.
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float clock;
uniform float night;
uniform float thick=0.;
uniform vec3 centre;
uniform vec3 lamp;          // place and 1 while it stands
uniform vec3 tone=vec3(.74,.83,.82);
varying vec4 how;
varying float mine;
void vertex(){
    how=INSTANCE_CUSTOM;
    float turn=how.y+clock*.022*(how.z>.5?1.:-.8);
    float far=mix(9.6,13.6,how.z)+.7*sin(clock*.21+how.x*9.);
    // When it lifts, the banks roll outward first and thin after.
    float open=1.-thick;
    far+=open*9.;
    vec2 at=centre.xy+vec2(cos(turn),sin(turn)*1.18)*far;
    vec2 off=at-lamp.xy;
    at+=normalize(off+vec2(.001))*3.4*lamp.z*exp(-dot(off,off)*.03);
    vec3 p=vec3(at.x,.7+.5*how.x,at.y);
    vec2 q=VERTEX.xy*how.w*vec2(1.55,1.)*(1.+.25*open);
    mine=smoothstep(0.,.8,thick);
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p+INV_VIEW_MATRIX[0].xyz*q.x+INV_VIEW_MATRIX[1].xyz*q.y,1.);
}
void fragment(){
    vec2 q=UV*2.-1.;
    float n=texture(grain,q*vec2(.17,.10)+how.x*vec2(3.1,1.7)+vec2(clock*.009,0.)).a;
    float m=texture(grain,q*vec2(.42,.26)-how.x*vec2(1.3,2.9)-vec2(clock*.015,clock*.005)).a;
    float d=length(q*vec2(1.,1.12))+(n-.5)*.85+(m-.5)*.42;
    // Three flat sheets laid over each other, each with a soft torn edge.
    float a=.34*(1.-smoothstep(.62,.86,d))+.30*(1.-smoothstep(.40,.60,d))+.18*(1.-smoothstep(.16,.38,d));
    float up=clamp(.5-q.y*.5+(m-.5)*.5,0.,1.);
    vec3 col=mix(tone*.80,mix(tone,vec3(1.),.35),smoothstep(.35,.75,up));
    col*=mix(vec3(1.),vec3(.34,.42,.52),night);
    ALBEDO=col;
    ALPHA=a*.72*mine*(1.-smoothstep(.72,1.,length(q)));
}
