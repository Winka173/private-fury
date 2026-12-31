shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform sampler2D scene:hint_screen_texture,repeat_disable,filter_nearest;
uniform float strength=.21;
void fragment(){
    vec2 u=SCREEN_UV;
    vec2 d=SCREEN_PIXEL_SIZE;
    vec3 c=texture(scene,u).rgb;
    vec3 l=texture(scene,u-vec2(d.x,0.)).rgb;
    vec3 r=texture(scene,u+vec2(d.x,0.)).rgb;
    vec3 t=texture(scene,u-vec2(0.,d.y)).rgb;
    vec3 b=texture(scene,u+vec2(0.,d.y)).rgb;
    vec3 lo=min(min(t,b),min(l,r));
    vec3 hi=max(max(t,b),max(l,r));
    float contrast=dot(hi-lo,vec3(.25,.6,.15));
    float mask=smoothstep(.017,.105,contrast)*(1.-smoothstep(.32,.65,contrast));
    vec3 detail=clamp(c-.25*(l+r+t+b),vec3(-.12),vec3(.12));
    COLOR=vec4(c+detail*strength*mask,1.);
}
