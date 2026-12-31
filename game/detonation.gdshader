shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled;

uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform int steps = 16;
uniform float flashes = 1.;
uniform float night;
varying vec4 blast;
varying vec3 plane;
varying vec3 ray;
varying float scale;
varying float centre_y;

void vertex(){
    blast=INSTANCE_CUSTOM;
    scale=length(MODEL_MATRIX[0].xyz);
    centre_y=MODEL_MATRIX[3].y;
    plane=(INV_VIEW_MATRIX[0].xyz*VERTEX.x+INV_VIEW_MATRIX[1].xyz*VERTEX.y)*2.1;
    ray=-INV_VIEW_MATRIX[2].xyz;
    VERTEX=plane;
}

void fragment(){
    // Orthographic ray through a sphere. Truncate at the deck, masts, or sea.
    float chord2=1.-dot(plane,plane);
    if(chord2<=0.)discard;
    float half_path=sqrt(chord2);
    float z=textureLod(scene_depth,SCREEN_UV,0.).r;
    vec4 opaque=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,z*2.-1.,1.);
    float exit_d=min(half_path,(VERTEX.z-opaque.z/opaque.w)/scale);
    if(exit_d<=-half_path)discard;
    float ds=2.*half_path/float(steps);
    float theta=blast.x;
    float t=blast.y;
    mat2 rotation=mat2(vec2(cos(theta),sin(theta)),vec2(-sin(theta),cos(theta)));
    float develop=smoothstep(.0,.29,t);
    float lift=t*(1.39-.42*t);
    float fade=1.-smoothstep(.35,1.,t);
    float flash=(1.-smoothstep(.006,.078,t))*flashes;
    float chill=smoothstep(.12,.62,t);
    float thickness=(6.7-3.65*develop)*fade;
    float exposure=smoothstep(0.,.016,t);
    vec2 phase=vec2(.237,.159)*theta;
    vec2 view=vec2(dot(plane,INV_VIEW_MATRIX[0].xyz),dot(plane,INV_VIEW_MATRIX[1].xyz));
    vec3 radiant=vec3(0.);
    float through=1.;
    for(int i=0;i<22;i++){
        float entry=-half_path+float(i)*ds;
        if(i>=steps || entry>=exit_d || through<.012)break;
        float len=min(ds,exit_d-entry);
        vec3 p=plane+ray*(entry+.5*len);
        float h=centre_y+p.y*scale;
        if(h<0.)continue;
        vec3 q=p;
        q.xz=rotation*p.xz;
        // Stretch a common field with the blast, then turn the outer rolls
        // upward. Time is continuous, without noise reseeding or frame jitter.
        float r=length(q.xz);
        vec3 v=q;
        v.y-=lift*(1.17-.91*r);
        v.xz*=1.+.24*q.y*develop;
        float depth=entry+.5*len;
        vec2 uv=rotation*(view-vec2(0.,lift*(.52-.28*r)));
        uv+=vec2(.11*depth,-.09*depth);
        vec2 uv2=vec2(v.z-.51*v.x,v.y+.42*v.x);
        vec3 n=textureLod(field,uv*.415+phase,.8).rgb-.51;
        vec3 m=textureLod(field,uv2*.40+n.xy*.11-phase-vec2(0.,t*.19),1.1).rgb-.5;
        vec3 f=textureLod(field,uv*1.03+n.xy*.17+m.bg*.046+phase.yx-vec2(0.,t*.39),.61).rgb-.5;
        vec3 b=q+(.22*n+.125*m)*(.55+.68*develop);
        b.y*=1.09-.18*develop;
        // Lobes emerge from the same expanding core. Shared temperature and
        // opacity keep the bright front registered to the cooling soot.
        float d=length(b);
        float core=.57-.14*develop-d;
        float a=.346-length(b-vec3(.33,.17,-.21)*(.56+.6*develop));
        float c=.39-length(b-vec3(-.29,.18,.17)*(.7+.45*develop));
        float e=.314-length(b-vec3(.12,-.22,.37)*(.57+.57*develop));
        float w=.265-length(b-vec3(-.27,-.09,-.38)*(.63+.5*develop));
        float lobe=max(max(a,c),max(e,w));
        float gas=max(core,lobe)+n.b*.25+m.g*.165+f.b*.17;
        float edge=1.-smoothstep(.81,1.,length(p));
        float density=smoothstep(-.067,.097,gas)*edge*smoothstep(.0,.18,h);
        float cover=1.-exp(-len*thickness*density);
        float turbulence=.66*n.r+.29*m.b+.53*f.r;
        float heat=1.12+.77*gas-1.19*d+.44*max(lobe,0.)+turbulence-1.23*chill;
        float light=clamp(.49+.55*p.y-.24*p.x+.41*n.b+.32*m.r+.14*f.g,0.,1.);
        vec3 soot=mix(vec3(.068,.056,.051),vec3(.48,.452,.425),light*light);
        soot*=1.-.35*night;
        soot+=vec3(.27,.072,.009)*smoothstep(-.19,.22,heat);
        vec3 flame=mix(vec3(.51,.054,.005),vec3(1.32,.355,.014),smoothstep(.0,.39,heat));
        flame=mix(flame,vec3(1.54,.86,.16),smoothstep(.29,.635,heat));
        flame=mix(flame,vec3(1.68,1.42,.83),smoothstep(.56,.87,heat));
        if(blast.z==1.)flame.gb*=vec2(.69,.54);
        if(blast.z==2.)flame=flame.bgr*vec3(.68,1.29,1.);
        if(blast.z==3.)flame=flame.rbg*vec3(.78,.7,1.22);
        float burning=smoothstep(-.02,.18,heat);
        vec3 color=mix(soot,flame*(.67+.33*flashes),burning);
        color+=vec3(1.21,1.04,.79)*flash*(1.-smoothstep(.12,.73,d));
        radiant+=through*cover*color;
        through*=1.-cover;
    }
    ALBEDO=radiant/max(.0001,1.-through);
    ALPHA=(1.-through)*exposure;
}
