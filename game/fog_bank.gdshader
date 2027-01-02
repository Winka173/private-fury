shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
// Banks of fog a ship sails out of. Soft cards, lit from above, that roll aside. INSTANCE_CUSTOM: phase, side (-1..1), depth 0..1.
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float clock;
uniform float night;
uniform float amber;
uniform float thick=1.;     // 1 shut in, 0 clear
varying vec3 how;
varying float mine;
void vertex(){
    how=INSTANCE_CUSTOM.xyz;
    // The near banks part first.
    mine=clamp(thick*1.9-.9*(1.-how.z),0.,1.);
    vec3 p=MODEL_MATRIX[3].xyz;
    p.x+=(how.y*2.-1.)*pow(1.-mine,1.4)*13.+.5*sin(clock*.3+how.x*9.);
    p.y+=(1.-mine)*1.2;
    vec2 q=VERTEX.xy*vec2(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz))*(1.+.35*(1.-mine));
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p+INV_VIEW_MATRIX[0].xyz*q.x+INV_VIEW_MATRIX[1].xyz*q.y,1.);
}
void fragment(){
    vec2 q=UV*2.-1.;
    float n=texture(grain,q*vec2(.20,.13)+how.x*vec2(3.1,1.7)+vec2(clock*.008,0.)).a;
    float m=texture(grain,q*vec2(.45,.30)-how.x*vec2(1.3,2.9)-vec2(clock*.014,clock*.006)).a;
    float body=1.-smoothstep(.15,1.,length(q)+(n-.5)*.8+(m-.5)*.35);
    float up=clamp(-q.y*.5+.5,0.,1.);
    vec3 col=mix(vec3(.62,.74,.80),vec3(.93,.96,.97),smoothstep(.15,.85,up*.7+n*.5));
    col=mix(col,vec3(1.,.82,.66),amber*.5*up);
    col=mix(col,vec3(.15,.21,.32)+vec3(.10)*up,night);
    ALBEDO=col;
    ALPHA=body*smoothstep(0.,.55,mine)*.86;
}
