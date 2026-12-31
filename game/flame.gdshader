shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, blend_mix;

// Each instance is an upright unit cube. Integrate emissive gas between the
// entry face and the nearest opaque surface, including deck, sail and rigging.
uniform sampler2D turbulence : repeat_enable, filter_linear_mipmap;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform float clock;
uniform float night;
uniform int steps=14;
varying vec3 start;
varying vec3 direction;
varying vec4 fuel;
varying float size;
const vec3 EXTENT=vec3(1.04,1.61,1.04);

void vertex(){
    fuel=INSTANCE_CUSTOM;
    size=length(MODEL_MATRIX[0].xyz);
    vec2 drift=.144*fuel.yz;
    start=VERTEX*(2.*EXTENT);
    VERTEX=start+vec3(0.,1.49,0.);
    VERTEX.xz+=VERTEX.y*drift;
    // Orthographic rays. Undo the same wind shear as the bounding box.
    direction=-INV_VIEW_MATRIX[2].xyz;
    direction.xz-=direction.y*drift;
}

void fragment(){
    float z=textureLod(scene_depth,SCREEN_UV,0.).r;
    vec4 scene=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,z*2.-1.,1.);
    float opaque=(VERTEX.z-scene.z/scene.w)/max(size,.001);
    vec3 exit_face=mix(-EXTENT,EXTENT,step(vec3(0.),direction));
    vec3 dist=(exit_face-start)/(direction+vec3(.000001));
    if(abs(direction.x)<.0001)dist.x=100.;
    if(abs(direction.z)<.0001)dist.z=100.;
    float path=min(opaque,min(dist.x,min(dist.y,dist.z)));
    if(path<=0.)discard;
    float len=path/float(steps);
    float phase=fuel.x;
    float t=clock*(.68+.07*sin(phase))+.17*phase;
    float pulse=1.+.089*sin(t*7.+phase)+.061*cos(t*10.8);
    vec3 pos=start+vec3(0.,1.49,0.)+direction*(len*.5);
    vec2 lateral=vec2(cos(phase),sin(phase));
    vec2 drift=vec2(-lateral.y,lateral.x);
    vec3 light=vec3(0.);
    float transmittance=1.;
    for(int i=0;i<18;i++){
        if(i>=steps || transmittance<.018)break;
        float h=clamp(pos.y/3.1,0.,1.);
        // Three winding lobes share a hot core. Two nonparallel noise planes
        // scroll upwards at different speeds in local XYZ space.
        vec3 f=vec3(pos.x,pos.y-t*1.62,pos.z);
        vec2 uv=vec2(f.x*.21+f.z*.09,f.y*.133-f.z*.073)+phase*.17;
        vec3 coarse=textureLod(turbulence,uv,1.).rgb-.5;
        vec2 uv2=vec2(f.z*.31-f.x*.123,f.y*.24+f.x*.098-t*.1);
        vec3 fine=textureLod(turbulence,uv2+coarse.xy*.056+phase*.31,1.).rgb-.5;
        vec2 axis=pos.xz+(coarse.xy*.38+fine.xy*.14)*(.62+.92*h);
        float curl=10.*h-6.8*t+phase;
        axis+=.128*h*vec2(sin(curl),cos(curl*1.34));
        vec2 spread=lateral*(.32+.09*sin(curl));
        vec2 fork=drift*(.17+.16*h)*cos(curl+.8);
        float core=.48*pulse-.54*h-length(axis);
        float left=.29-.42*h-length(axis-spread-fork*.81);
        float right=.24-.36*h-length(axis+spread-fork*.55);
        float body=max(core,max(left,right))+.28*coarse.b+.17*fine.g+.07*fine.b;
        float density=smoothstep(-.062,.154,body)*smoothstep(-.12,.16,pos.y)*(1.-smoothstep(.77,.98,h));
        float heat=clamp(body*2.23+.33*(1.-h)+fine.r*.29,0.,1.);
        vec3 fire=mix(vec3(.53,.023,.003),vec3(1.34,.18,.008),smoothstep(.0,.29,heat));
        fire=mix(fire,vec3(1.48,.83,.088),smoothstep(.28,.63,heat));
        fire=mix(fire,vec3(1.68,1.48,.71),smoothstep(.65,.99,heat));
        float cover=1.-exp(-len*4.8*density*fuel.w);
        light+=transmittance*cover*fire;
        transmittance*=1.-cover;
        pos+=direction*len;
    }
    float opacity=1.-transmittance;
    ALBEDO=light/max(opacity,.001)*(1.+night*.08);
    ALPHA=opacity;
}
