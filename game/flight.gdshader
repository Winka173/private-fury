shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled;
uniform float clock;
uniform vec2 air;
varying vec4 tint;
varying float fade;
varying float seed;
void vertex(){
    float age=max(.0,clock-INSTANCE_CUSTOM.x);
    float life=INSTANCE_CUSTOM.y;
    float f=age/life;
    float hash=INSTANCE_CUSTOM.z;
    float hot=INSTANCE_CUSTOM.w;
    vec3 x=MODEL_MATRIX[0].xyz;
    vec3 y=normalize(cross(INV_VIEW_MATRIX[2].xyz,x)+.0001*INV_VIEW_MATRIX[1].xyz);
    vec3 center=MODEL_MATRIX[3].xyz;
    float width=.033+.126*f;
    center+=vec3(air.x,.42+hash*.47,air.y)*age*f*.79;
    float alpha=(1.-smoothstep(.06,1.,f))*(.61+.39*hash);
    vec3 world=center+x*VERTEX.x*1.13+y*width*VERTEX.y;
    if(f>=1.)world=center;
    float heat=(1.-smoothstep(.0,.39,f))*hot;
    tint=vec4(mix(vec3(.82,.79,.71),vec3(1.,.39,.062),heat),alpha*(.32+heat*.59));
    fade=heat;
    seed=hash;
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(world,1.);
}
void fragment(){
    float edge=abs(UV.y-.5);
    float dust=1.-smoothstep(.0,.47,edge);
    float spark=step(.69,seed)*(1.-smoothstep(.03,.16,length(UV-vec2(.42,seed*.54+.3))));
    ALBEDO=tint.rgb+spark*vec3(.36,.2,.1);
    ALPHA=tint.a*(dust+fade*spark);
}
