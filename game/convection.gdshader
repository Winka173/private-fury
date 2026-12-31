shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,blend_mix;
uniform sampler2D turbulence:repeat_enable,filter_linear_mipmap;
uniform float clock;
uniform float night;
varying vec4 params;
void vertex(){
    vec4 info=INSTANCE_CUSTOM;
    float t=clock-info.x;
    float phase=info.x+MODEL_MATRIX[3].x*.53+MODEL_MATRIX[3].z*1.24;
    vec3 right=INV_VIEW_MATRIX[0].xyz;
    vec3 up=INV_VIEW_MATRIX[1].xyz;
    vec3 wind=vec3(info.y,0.,info.z);
    float x=VERTEX.x;
    float y=VERTEX.y;
    float age=clamp(t/(4.25+.6*sin(phase)),0.,1.);
    float width=.63+2.08*sqrt(age);
    float rise=4.85*age+sin(phase)*.39*age;
    vec3 swirl=right*sin(phase*4.2+age*7.)*.51*age;
    VERTEX=(right*x+up*y)*width+swirl+vec3(0.,rise,0.)+wind*t*(.32+.59*age);
    if(age>=1.||t<0.)VERTEX=vec3(0.);
    params=vec4(phase,t,age,info.w);
}
void fragment(){
    vec2 uv=vec2(UV.x,1.-UV.y);
    float seed=params.x;
    float t=params.y;
    float age=params.z;
    vec2 q=uv-.5;
    float r=seed*1.17+age*(1.61+sin(seed));
    vec2 swirled=mat2(vec2(cos(r),sin(r)),vec2(-sin(r),cos(r)))*q;
    vec2 a=swirled*.47+vec2(seed*.37,.14*t);
    vec3 low=texture(turbulence,a).rgb;
    vec3 fine=texture(turbulence,a*2.64+low.r*.17-vec2(.07*t,.13*t)).rgb;
    float d=length(q)+.29*(.5-low.r)+.12*(.49-fine.g);
    float density=(1.-smoothstep(.14,.48,d))*(.55+.52*fine.b);
    float lighting=smoothstep(.02,.93,.26+q.y*.6-q.x*.38+low.g*.62+.21*fine.r);
    vec3 charcoal=mix(vec3(.045,.038,.05),vec3(.34,.32,.31),lighting);
    vec3 mist=mix(vec3(.28,.29,.32),vec3(.72,.73,.73),lighting);
    vec3 col=mix(charcoal,mist,smoothstep(.21,.97,age));
    col*=1.-night*.43;
    col+=vec3(.68,.18,.025)*pow(1.-age,9.)*fine.r;
    ALBEDO=col;
    ALPHA=density*.59*params.w*smoothstep(.0,.085,age)*(1.-smoothstep(.29,1.,age))*(1.-smoothstep(.39,.5,length(q)));
}
