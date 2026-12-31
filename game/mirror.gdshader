shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D atlas:filter_linear;
uniform sampler2D swell:filter_linear_mipmap,repeat_enable;
uniform float clock;
uniform float angle;
uniform float reflection=1.;

uniform float broken=0.;
uniform vec4 span0;
uniform vec4 span1;
uniform vec4 span2;
uniform vec3 depths;
varying vec2 water_uv;

void vertex(){
    // Expand coverage for separating pieces without stretching the atlas.
    float scale=1.+.54*broken;
    VERTEX.xz*=scale;
    water_uv=(UV-.5)*scale+.5;
}

float footprint(vec2 p,vec4 span,float width){
    vec2 dir=span.zw-span.xy;
    float along=clamp(dot(p-span.xy,dir)/max(dot(dir,dir),.0001),0.,1.);
    float d=length(p-span.xy-dir*along)/width;
    return 1.-smoothstep(.38,1.28,d);
}

void fragment(){
    vec2 n=texture(swell,water_uv*vec2(.82,1.33)+clock*vec2(.024,.078)).rg-.5;
    float chop=sin(UV.y*86.+clock*3.+n.y*15.);
    vec2 uv=water_uv+n*vec2(.025,.057)+vec2(chop*.005,.0);
    float index=mod(floor(angle*10.185916+.5),64.);
    vec4 val=texture(atlas,(clamp(uv,.01,.99)+vec2(mod(index,8.),floor(index/8.)))/8.);
    // One muted tone per patch. The water keeps its own colour through it.
    ALBEDO=mix(vec3(dot(val.rgb,vec3(.3,.5,.2))),val.rgb,.62)*vec3(.42,.53,.62)+vec3(.0,.040,.070);
    vec2 offset=water_uv-vec2(.549,.378);
    vec2 local=mat2(vec2(cos(angle),-sin(angle)),vec2(sin(angle),cos(angle)))*offset;
    float shade=1.-smoothstep(.64,1.08,length((local+.012*n)*vec2(3.01,7.16)));
    float sky=val.a*(.47+.17*n.y+.065*chop)*(1.-smoothstep(.66,.97,uv.y));
    ALBEDO=mix(ALBEDO,vec3(.01,.062,.096),shade*.86);
    float opacity=reflection*max(.56*shade,sky);
    if(broken>.001){
        vec2 q=(water_uv-vec2(.545,.38))*10.+n*.23+vec2(chop*.038,0.);
        float shadow=max(footprint(q,span0,1.05)*depths.x,footprint(q,span1,1.23)*depths.y);
        shadow=max(shadow,footprint(q,span2,.92)*depths.z);
        float parts=shadow*.64*broken;
        ALBEDO=mix(ALBEDO,vec3(.009,.051,.085),parts/max(.0001,parts+opacity));
        opacity=max(opacity,parts)+.46*min(opacity,parts);
    }
    ALPHA=opacity;
}
