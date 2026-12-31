shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform sampler2D cloud:source_color,filter_linear;
uniform float flash;
uniform vec3 tint;
void vertex(){POSITION=vec4(VERTEX.xy,-.99999,1.);}
void fragment(){
    vec2 uv=vec2(SCREEN_UV.x,SCREEN_UV.y);
    uv.y=clamp(uv.y*1.59,0.,1.);
    vec3 sky=texture(cloud,uv).rgb;
    ALBEDO=mix(sky*tint+vec3(.21,.28,.36)*flash,vec3(.40,.44,.49)*mix(vec3(1.),tint*1.25,.75),smoothstep(.89,1.,uv.y)*.95);
}
