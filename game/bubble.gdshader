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
    // The sky in it: a soft crescent that follows the rim, and a faint answer below.
    vec3 sky=normalize(vec3(-.50,.60,.62));
    float window=smoothstep(.72,1.,dot(NORMAL,sky))*smoothstep(.10,.42,rim)*(1.-smoothstep(.50,.80,rim));
    float answer=smoothstep(.86,1.,dot(NORMAL,normalize(vec3(.56,-.60,.57))))*.45;
    vec3 rainbow=mix(tone,film*1.15+.12,smoothstep(.45,.80,rim));
    ALBEDO=mix(rainbow,vec3(1.,.99,.96),clamp(window+answer,0.,1.)*.85)*COLOR.rgb;
    ALPHA=clamp(.07+.72*pow(rim,2.4)+window*.52+answer*.5,0.,.90)*COLOR.a;
}
