shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
uniform sampler2D behind:hint_screen_texture,filter_linear,repeat_disable;
uniform sampler2D plume:filter_linear,repeat_enable;
uniform float clock;
varying float strength;
void vertex(){
    float scale=length(MODEL_MATRIX[0].xyz);
    vec3 p=MODEL_MATRIX[3].xyz;
    vec3 right=INV_VIEW_MATRIX[0].xyz;
    vec3 up=INV_VIEW_MATRIX[1].xyz;
    p+=(right*VERTEX.x+up*(VERTEX.y+.37))*scale;
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
    strength=INSTANCE_CUSTOM.x;
}
void fragment(){
    vec2 jitter=texture(plume,UV*.63+vec2(clock*.12,clock*.61)).rg-.5;
    float mask=1.-smoothstep(.14,.47,length(UV-.5+.084*jitter));
    vec2 offset=jitter*strength*mask*.0047;
    ALBEDO=texture(behind,SCREEN_UV+offset).rgb;
    ALPHA=.72*mask;
}
