shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled;
#include "res://sea_tone.gdshaderinc"
uniform sampler2D turbulence:repeat_enable,filter_linear_mipmap;
uniform float breeze;
uniform float flashes;
uniform float detail;
varying vec4 pigment;
varying float mode;
varying vec3 noise_uv;
varying float family;

void vertex(){
    bool bow=INSTANCE_CUSTOM.z>.65;
    float id=UV2.y*47.+UV2.x*13.873+1.7+(bow?0.:INSTANCE_CUSTOM.x*.47);
    vec4 seed=fract(sin(vec4(24.28,97.41,55.28,74.87)*id)*2379.3);
    if(UV2.y<.001)seed.b=0.;
    float kind=round(INSTANCE_CUSTOM.z*10.);
    float clock=INSTANCE_CUSTOM.y;
    float axis=INSTANCE_CUSTOM.x*6.283185;
    float bank=round(INSTANCE_CUSTOM.w*10.);
    vec3 hot=vec3(1.,.31,.035);
    if(bank==1.)hot=vec3(1.,.14,.012);
    if(bank==2.)hot=vec3(.065,.66,1.);
    if(bank==3.)hot=vec3(.67,.25,1.);
    bool sustained=kind>4.5;
    bool spray=kind==4.;
    float code=UV2.x;
    float h=fract(seed.r*7.+seed.g*5.+axis);
    float age=sustained?fract(clock+seed.g):clamp((clock-seed.b*.093)/(.67+.33*seed.r),0.,1.);
    // A quick pressure front, ballistic fragments and a much slower rising plume.
    if(!sustained && !spray){
        if(code>3.5)age=min(1.,age*2.18);
        else if(code>1.5)age=min(1.,age*(kind==2.?1.94:1.47));
    }
    float life=(1.-smoothstep(.54,1.,age))*smoothstep(.0,.032,age);
    float angle=6.283185*seed.r+clock*.24;
    float a=axis+3.14159*(2.*seed.g-1.);
    vec3 dir=vec3(cos(a),0.,sin(a));
    vec3 air=vec3(cos(breeze),0.,sin(breeze));
    vec3 point=vec3(0.);
    vec3 color=hot;
    vec3 offset=VERTEX;
    float opacity=life;
    float radius=1.;
    float rotation=angle*.57;
    if(code<1.5){
        // Buoyant, wind-carried smoke and incandescent rolls.
        bool smoke=code<.5;
        float f=smoke?age:min(1.,age*(kind==2.?1.22:1.39));
        float up=(.37+seed.b*1.27);
        float reach=smoke?1.42:1.;
        if(sustained)reach=.24;
        point=dir*(.26+1.02*seed.a)*reach*(1.-pow(1.-f,3.));
        point.y=up*f*(smoke?2.61:1.94);
        if(spray)point.y=up*(4.4*f-3.81*f*f);
        point+=air*f*f*(smoke?2.17:.36);
        if(kind==2.){
            point.xz+=air.xz*(.73+seed.a)*f;
            point.y+=.58*f;
            point.xz+=vec2(cos(axis),sin(axis))*sign(seed.g-.5)*.32*f;
        }
        if(smoke){
            radius=(.49+.67*seed.g)*(1.+1.07*f);
            rotation+=f*1.65;
            color=mix(vec3(.056,.047,.041),vec3(.37,.356,.34),seed.b);
            if(spray)color=vec3(.78,.93,1.);
            if(!spray)color+=hot*1.55*pow(1.-age,4.);
            opacity*=smoothstep(.048,.31,age)*.74;
        }else{
            opacity*=1.-smoothstep(.35,.97,f);
            radius=(.49+seed.g*.94)*(.46+sin(f*3.14159)*.77);
            color=mix(vec3(1.,.99,.72),hot,smoothstep(.07,.63,f+seed.b*.27));
            if(spray)color=vec3(.77,.98,1.);
            rotation-=f*.85;
        }
        vec2 q=VERTEX.xy*radius;
        if(spray){
            rotation=cos(a)*(.22+f*.63);
            float jet=sin(3.14159*f);
            q*=smoke?vec2(.96,.76):vec2(.38,1.2+.9*jet);
            color=at_sea(mix(vec3(.04,.42,.54),vec3(.87,.97,1.),.36+seed.b*.58));
            opacity*=smoke?.48:.76;
        }
        vec2 p=mat2(vec2(cos(rotation),sin(rotation)),vec2(-sin(rotation),cos(rotation)))*q;
        offset=INV_VIEW_MATRIX[0].xyz*p.x+INV_VIEW_MATRIX[1].xyz*p.y;
    }else if(code<3.5){
        // 3D staves and hot fragments arc out of the impact face, tumble and fall.
        bool wood=code<2.5;
        float f=age;
        float velocity=(wood?3.78:6.45)*(.28+.84*seed.a);
        float rise=2.58+seed.b*8.58;
        if(sustained){velocity*=.27;rise*=.62;}
        point=dir*velocity*f*(1.-.31*f)+vec3(0.,rise*f-10.92*f*f,0.);
        vec3 tangent=normalize(dir*velocity*(1.-.62*f)+vec3(0.,rise-21.84*f,0.));
        vec3 side=vec3(-dir.z,0.,dir.x);
        vec3 up=cross(tangent,side);
        if(spray){
            point=dir*(.21+.39*velocity)*f+vec3(0.,(rise+2.)*f-12.84*f*f,0.);
            tangent=normalize(dir*velocity*.39+vec3(0.,rise+2.-25.68*f,0.));
        }
        if(wood && !spray){
            float phi=seed.b*22.+f*(6.+18.*seed.a);
            vec3 l=cos(phi)*tangent+sin(phi)*up;
            vec3 w=cross(l,side);
            offset=(l*VERTEX.x*.67+side*VERTEX.y*.086+w*VERTEX.z*.105)*(.38+.7*h);
            color=mix(vec3(.23,.083,.035),vec3(.96,.65,.25),seed.b)*(.64+abs(w.y)*.48);
            color+=hot*pow(1.-f,5.);
        }else{
            offset=(tangent*VERTEX.x*(.16+.71*seed.b)*(1.-f)+side*VERTEX.y*.041+up*VERTEX.z*.039);
            color=hot+vec3(.51,.41,.2)*(1.-f);
            if(kind==2.)color=mix(color,vec3(1.,.19,.017),smoothstep(.15,.83,f));
            if(spray)color=at_sea(vec3(.81,.96,1.));
        }
        if(wood && sustained)opacity=0.;
        if(!spray && code>2.5)point+=air*f*f*1.64;
        if(!spray)opacity*=smoothstep(.015,.16,(MODEL_MATRIX*vec4(point,1.)).y);
    }else{
        // Hot core, only for the first few frames.
        float intensity=pow(1.-age,8.);
        offset=(INV_VIEW_MATRIX[0].xyz*VERTEX.x+INV_VIEW_MATRIX[1].xyz*VERTEX.y)*(4.3*intensity+1.12);
        color=hot*1.85+vec3(.21,.18,.038);
        opacity=intensity*flashes;
        if(sustained||spray)opacity=0.;
    }
    if(bow){
        float edge=kind==7.?1.:-1.;
        vec3 along=vec3(cos(axis),0.,sin(axis));
        vec3 lateral=vec3(-along.z,0.,along.x)*edge;
        float t=fract(clock+seed.r);
        point=lateral*t*(.5+seed.b*1.21)-along*t*(1.58+seed.a*2.6);
        point.y=t*((2.3+seed.g*3.76)*(1.-t)-.77);
        offset=VERTEX*.074;
        offset.y*=1.84;
        color=at_sea(vec3(.8,.96,1.));
        opacity=code==3.?1.-smoothstep(.42,.81,t):0.;
    }
    if(kind==6. && code>.5)opacity=0.;
    if(kind==2.){
        // The volumetric pass handles ignition, combustion and smoke.
        if(code<.5 || code>3.5)opacity=0.;
        else if(code<1.5){
            // Faint buoyant embers separate from the fast ballistic sparks.
            float ember=clamp((clock-.089-seed.b*.19)/(.41+.14*seed.g),0.,1.);
            opacity=smoothstep(.0,.19,ember)*(1.-smoothstep(.39,1.,ember));
            point=dir*(.48+seed.r*.86)*(1.-exp(-4.*ember));
            point+=air*(.13+.83*ember)*ember;
            point.y=.32+ember*(1.41+1.02*seed.a)-.46*ember*ember;
            offset=(INV_VIEW_MATRIX[0].xyz*VERTEX.x+INV_VIEW_MATRIX[1].xyz*VERTEX.y)*(.039+.052*seed.r);
            color=mix(vec3(1.85,1.14,.27),vec3(1.1,.19,.012),ember);
            code=4.;
        }
        else if(code<2.5)offset*=.74;
        else offset*=vec3(.83,.74,.83);
    }
    if(clock<seed.b*.093 && !sustained)opacity=0.;
    if(UV2.y>detail)opacity=0.;
    VERTEX=point+offset;
    if(opacity<=.002)VERTEX=vec3(0.);
    pigment=vec4(color,opacity);
    noise_uv=vec3(seed.rb+vec2(.04,-.24)*age,age);
    mode=code;
    family=kind;
}
void fragment(){
    vec3 col=pigment.rgb;
    float alpha=pigment.a;
    if(mode<1.5){
        vec2 q=UV-.5;
        vec3 n=texture(turbulence,noise_uv.xy+UV*.45).rgb;
        float d=length(q)+.22*(.49-n.x)+.11*(.51-n.g);
        alpha*=1.-smoothstep(.16,.474,d);
        if(family==4.){
            alpha*=smoothstep(.12,.79,n.x*.76+n.g*.34);
            col+=vec3(.36)*n.b;
        }else if(mode<.5){
            col*=.51+.77*n.b+.37*(1.-UV.y);
        }else if(family!=4.){
            float burn=clamp(.96-d*1.42+.63*(n.r-.44)-noise_uv.z*.72,0.,1.);
            col=mix(col*vec3(.68,.38,.36),col+vec3(.26,.16,.045),smoothstep(.02,.41,burn));
            col=mix(col,vec3(1.45,1.07,.58),smoothstep(.36,.88,burn));
            alpha*=smoothstep(.0,.16,burn);
        }
    }else if(mode>3.5){
        alpha*=pow(max(0.,1.-length(UV*2.-1.)),2.36);
    }
    ALBEDO=col;
    ALPHA=alpha;
}

