shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled,depth_draw_never,blend_premul_alpha;
// Ribbons of light: lightning, beams, tails. UV.x runs across, -1 to 1. UV2.x is how much of the width the white core takes.
varying vec4 paint;
varying float heart;
void vertex(){paint=COLOR;heart=UV2.x;}
void fragment(){
    float d=abs(UV.x);
    float halo=pow(max(0.,1.-d),2.2);
    float core=smoothstep(heart,heart*.45,d);
    vec3 tone=pow(paint.rgb,vec3(2.2));
    ALBEDO=(tone*halo*1.15+mix(tone,vec3(1.),.82)*core)*paint.a;
    ALPHA=clamp(halo*.45+core,0.,1.)*paint.a;
    if(heart<0.){
        ALBEDO=tone*(UV.x>.15?.62:1.)*paint.a;
        ALPHA=paint.a;
    }
}
