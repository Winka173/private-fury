shader_type spatial;
render_mode unshaded,blend_mix,skip_vertex_transform,cull_disabled,depth_draw_never,shadows_disabled;
// One head of a low storm, cut in flat layers like the clouds of the Sky Sea but dark: pale on top, heavy below, torn at the foot.
// INSTANCE_CUSTOM: half width, seed, light from inside (0 to 1), strength.
uniform float clock;
uniform float night=0.;
varying vec2 at;
varying vec4 what;
void vertex(){
    what=INSTANCE_CUSTOM;
    at=VERTEX.xy*2.;
    vec3 mid=MODEL_MATRIX[3].xyz+INV_VIEW_MATRIX[0].xyz*at.x*what.x+INV_VIEW_MATRIX[1].xyz*at.y*what.x*.78;
    VERTEX=(VIEW_MATRIX*vec4(mid,1.)).xyz;
}
// How far outside a heap of round heads, below 0 inside.
float heap(vec2 p,float seed,float grow){
    float d=length((p-vec2(0.,-.40))*vec2(1.,2.3))-.78*grow;
    for(int i=0;i<7;i++){
        float k=float(i);
        float a=fract(sin(k*12.9+seed*7.7)*437.5);
        float b=fract(a*17.3+.37);
        vec2 c=vec2(-.64+k*.213+.05*sin(clock*.8+k+seed),-.02+(.34-.60*pow(abs(k-3.)/3.,2.))*(.5+.6*a)+.03*sin(clock*1.3+k*2.));
        d=min(d,length((p-c)*vec2(1.,1.06))-(.20+.15*b)*grow);
    }
    return d;
}
void fragment(){
    float seed=what.y*9.;
    vec2 p=at;
    float d=heap(p,seed,1.);
    float aa=max(fwidth(p.x),.004)*1.2;
    float foot=p.y+.66+.07*sin(p.x*9.+seed*3.+clock*.6)+.04*sin(p.x*21.-clock*.9+seed);
    float body=(1.-smoothstep(-aa,aa,d))*smoothstep(0.,.36,foot);
    if(body<.01)discard;
    // Each layer is the same heap, further down and a little smaller.
    float one=1.-smoothstep(-aa,aa,heap(p+vec2(-.05,.20),seed+.31,.96));
    float two=1.-smoothstep(-aa,aa,heap(p+vec2(.06,.44),seed+.77,.98));
    float three=1.-smoothstep(-aa,aa,heap(p+vec2(-.03,.68),seed+1.9,1.));
    vec3 col=vec3(.205,.160,.395);
    col=mix(col,vec3(.105,.078,.235),one);
    col=mix(col,vec3(.050,.036,.130),two);
    col=mix(col,vec3(.030,.022,.084),three);
    col*=mix(1.,.55,night);
    // Lightning behind the layers: the deeper ones glow, the top stays a rim.
    float heart=exp(-dot(p+vec2(.1,.20),p+vec2(.1,.20))*3.2);
    col+=vec3(.50,.40,1.)*what.z*heart*(.55+.9*two);
    col+=vec3(.30,.24,.62)*what.z*(1.-one)*.6;
    ALBEDO=col;
    ALPHA=body*what.w;
}
