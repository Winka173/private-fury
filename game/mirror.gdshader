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

// The ship turned upside down in the water: one of 64 painted views, seen soft and cut into calm bands, never into specks.
float seen(vec2 uv,float index){
    if(uv.x<.01||uv.y<.01||uv.x>.99||uv.y>.99)return 0.;
    return texture(atlas,(uv+vec2(mod(index,8.),floor(index/8.)))/8.).a;
}
void fragment(){
    vec2 n=texture(swell,water_uv*vec2(.22,.60)+clock*vec2(.010,.030)).rg-.5;
    // Bands of the swell push it from side to side, more so the further it lies from the hull.
    float below=clamp((water_uv.y-.36)*1.9,0.,1.);
    float sway=sin(water_uv.y*44.-clock*2.0+n.y*5.)*.55+sin(water_uv.y*21.+clock*1.3)*.45;
    vec2 uv=water_uv+vec2(sway*(.004+.017*below)+n.x*.016*below,0.);
    float index=mod(floor(angle*10.185916+.5),64.);
    float soft=.006+.016*below;
    float body=seen(uv,index)*.28+(seen(uv+vec2(soft,0.),index)+seen(uv-vec2(soft,0.),index)+seen(uv+vec2(0.,soft*1.4),index)+seen(uv-vec2(0.,soft*1.4),index))*.18;
    vec2 offset=water_uv-vec2(.549,.378);
    vec2 local=mat2(vec2(cos(angle),-sin(angle)),vec2(sin(angle),cos(angle)))*offset;
    float shade=1.-smoothstep(.60,1.12,length(local*vec2(3.01,7.16)));
    float gleam=smoothstep(.55,1.,sway)*below;
    float sky=smoothstep(.10,.85,body)*(.40-.16*gleam)*(1.-smoothstep(.55,.95,water_uv.y));
    ALBEDO=mix(vec3(.030,.120,.185),vec3(.008,.055,.090),shade);
    float opacity=reflection*max(.50*shade,sky);
    if(broken>.001){
        vec2 q=(water_uv-vec2(.545,.38))*10.+n*.5;
        float shadow=max(footprint(q,span0,1.05)*depths.x,footprint(q,span1,1.23)*depths.y);
        shadow=max(shadow,footprint(q,span2,.92)*depths.z);
        float parts=shadow*.64*broken;
        ALBEDO=mix(ALBEDO,vec3(.009,.051,.085),parts/max(.0001,parts+opacity));
        opacity=max(opacity,parts)+.46*min(opacity,parts);
    }
    ALPHA=opacity;
}
