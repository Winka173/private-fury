shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;
// A soap bubble: nearly nothing in the middle, bright and many-coloured at the rim, one window of light.
uniform float clock=0.;
varying vec3 at;
void vertex(){
    at=VERTEX;
    VERTEX*=1.+.045*sin(clock*5.3+VERTEX.y*4.)+.03*sin(clock*7.9+VERTEX.x*5.);
}
void fragment(){
    float rim=1.-clamp(dot(NORMAL,VIEW),0.,1.);
    float band=rim*5.5+at.y*1.6+clock*.7;
    vec3 film=.5+.5*cos(vec3(0.,2.1,4.2)+band);
    vec3 tone=mix(vec3(.62,.93,1.),film,.38*smoothstep(.25,.9,rim));
    float shine=smoothstep(.91,.965,dot(NORMAL,normalize(vec3(-.42,.62,.66))))+.7*smoothstep(.975,.99,dot(NORMAL,normalize(vec3(.45,-.5,.74))));
    ALBEDO=mix(tone,vec3(1.),clamp(shine,0.,1.))*COLOR.rgb;
    ALPHA=clamp(.11+.80*pow(rim,2.1)+shine*.9,0.,.95)*COLOR.a;
}
