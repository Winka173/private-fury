shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled;
uniform sampler2D turbulence:repeat_enable,filter_linear_mipmap;
uniform float breeze;
uniform float detail;
uniform float flashes;

varying vec4 tint;
varying vec3 noise_at;
varying float layer;

// Local X points along the expelled material. Ages are in seconds, even at 30 Hz.
// Free debris leaves the hit site. The hot core uses powder.gdshader.
void vertex(){
    float angle=INSTANCE_CUSTOM.x;
    float age=INSTANCE_CUSTOM.y;
    float kind=INSTANCE_CUSTOM.z;
    bool through=kind==2.;
    bool rock=kind==3.;
    bool water=kind==8.;
    bool cloth=kind==5.;
    bool vent=kind==12.;
    bool metal=kind==6.;
    bool glass=kind==7.;
    bool spray=kind==4. || water;
    bool attached=INSTANCE_CUSTOM.w>=4.;
    float bank=mod(floor(INSTANCE_CUSTOM.w),4.);
    float id=fract(INSTANCE_CUSTOM.w)*43.+UV2.y*97.+UV2.x*17.45;
    vec4 s=fract(sin(vec4(2.61,19.12,6.39,12.07)*id)*3773.3);
    vec3 white=vec3(1.4,1.25,.85);
    vec3 amber=vec3(1.,.47,.082);
    if(bank==1.)amber=vec3(1.,.22,.02);
    if(bank==2.)amber=vec3(.25,.84,1.);
    if(bank==3.)amber=vec3(.82,.49,1.);
    vec3 wind=vec3(cos(breeze),0.,sin(breeze));
    vec3 axis=vec3(cos(angle),0.,sin(angle));
    vec3 right=INV_VIEW_MATRIX[0].xyz;
    vec3 up=INV_VIEW_MATRIX[1].xyz;
    vec3 eye=INV_VIEW_MATRIX[2].xyz;
    vec3 center=vec3(0.);
    vec3 shape=vec3(0.);
    vec3 col=white;
    float alpha=1.;
    layer=UV2.x;
    float delay=UV2.y<.001?0.:s.w*.034;
    // Keep the immediate attack, then stretch the debris, smoke and spark decay.
    float t=max(0.,age-delay);
    t=min(t,.052)+max(t-.052,0.)*.66;
    float arc=(water?.47:(through?.78:1.56));
    float a=angle+(s.x*2.-1.)*arc;
    vec3 dir=vec3(cos(a),0.,sin(a));
    noise_at=vec3(s.yz,age);
    if(layer<.5){
        // Powder stays pale. Dark dust forms a short-lived background for the splinters.
        float f=clamp(t/(1.45*(.66+.34*s.z)),0.,1.);
        float thrust=1.-exp(-t*10.);
        if(vent)f=clamp((age-.36)/2.45,0.,1.);
        float spread=(vent?.34:1.32);
        center=dir*(.14+(.32+s.y)*thrust)*spread;
        center.y=(.08+.51*s.w)*thrust+f*f*(.49+s.z);
        center+=wind*f*f*1.86;
        float roll=s.z*6.28+f*(s.w-.5)*4.;
        float radius=(.46+.57*s.x)*(.26+thrust+.79*f);
        vec2 q=mat2(vec2(cos(roll),sin(roll)),vec2(-sin(roll),cos(roll)))*VERTEX.xy;
        shape=(right*q.x+up*q.y)*radius;
        noise_at.xy+=vec2(.046,-.14)*f;
        alpha=(1.-smoothstep(.24,1.,f))*smoothstep(.0,.042,t);
        col=mix(vec3(.068,.064,.074),vec3(.38,.33,.29),s.y);
        if(rock)col=vec3(.22+s.y*.37);
        if(spray)col=vec3(.46,.76,.84);
        col+=amber*.75*(1.-smoothstep(.02,.19,t))*flashes;
        alpha*=.56;
        if(vent){
            col=vec3(.19,.165,.153)+.09*s.w;
            alpha*=.51*smoothstep(.0,.16,f);
        }
        if(cloth)alpha*=.23;
    }else if(layer<1.5){
        // Tapered jets accelerate out of the fracture. No rising tongues of fire.
        float f=min(1.,t/(.215*(.62+.38*s.z)));
        float push=1.-pow(1.-f,3.);
        vec3 jet=normalize(dir+vec3(0.,1.78*s.y-.35,0.));
        float len=(.33+.67*s.w)*1.96*(.39+.61*push);
        float width=.38*(.32+.68*s.z)*(1.-f*.64);
        vec3 across=normalize(cross(eye,jet)+right*.001);
        center=jet*len*(.45+f*.59);
        shape=jet*len*VERTEX.x+across*width*VERTEX.y;
        col=mix(white,amber,smoothstep(.04,.64,f));
        alpha=(1.-smoothstep(.23,1.,f))*(.25+.75*flashes);
        noise_at.z=f;
    }else if(layer<3.5){
        bool wood=layer<2.5;
        // Solid fragments tumble through a ballistic arc. Sparks lose speed much faster.
        float speed=(wood?(water?4.2:(cloth?2.4:6.4)):14.)*(.38+.62*s.z);
        float lift=wood?1.36+5.37*s.y:14.*(s.y-.26);
        if(water)lift=1.8+4.4*s.w;
        float drag=wood?(cloth?2.8:.83):3.8;
        float residual=exp(-drag*t);
        vec3 v=dir*speed+vec3(0.,lift,0.);
        center=v*(1.-residual)/drag;
        center.y-=(cloth?2.1:6.9)*t*t;
        if(cloth)center+=wind*t*t;
        if(kind==10.)center.y+=1.04*t;
        vec3 line=normalize(v*residual-vec3(0.,13.8*t,0.));
        vec3 side=vec3(-dir.z,0.,dir.x);
        if(wood){
            float spin=s.w*17.+t*(6.+15.*s.y);
            vec3 l=cos(spin)*line+sin(spin)*cross(line,side);
            vec3 w=cross(l,side);
            float scale=(.38+.68*s.w)*(through?1.35:1.);
            shape=(l*VERTEX.x*(rock?.21:.56)+side*VERTEX.y*.104+w*VERTEX.z*.153)*scale;
            col=mix(vec3(.17,.059,.022),vec3(.94,.67,.34),s.x);
            if(rock)col=vec3(.32+.43*s.x);
            if(metal){col=vec3(.21,.22,.26);shape*=.51;}
            if(glass){col=vec3(.59,.89,.98);shape*=vec3(.61,.33,.45);}
            if(cloth){col=mix(vec3(.84,.69,.46),vec3(.4,.13,.08),s.y);shape*=vec3(.69,.43,1.34);}
            if(kind==9.)shape*=vec3(.74,1.32,.72);
            if(kind==10.)shape*=vec3(1.42,.91,1.21);
            if(spray){col=vec3(.82,.96,1.);shape*=.31;}
            col*=.52+.59*abs(w.y)+.2*sign(VERTEX.z);
            col+=amber*(1.-smoothstep(.0,.16,t))*flashes;
            alpha=1.-smoothstep(.61,1.08,t);
        }else{
            float f=min(1.,t/(.46*(.47+.53*s.x)));
            float width=.041*(1.-f*.57);
            shape=line*VERTEX.x*.71*(.38+.62*s.w)*residual
                +(side*VERTEX.y+cross(line,side)*VERTEX.z)*width;
            col=mix(white,amber,smoothstep(.02,.72,f));
            alpha=(1.-smoothstep(.48,1.,f))*(.43+.57*flashes);
        }
        if((MODEL_MATRIX*vec4(center,1.)).y<.015)alpha=0.;
    }else{
        // One short pulse at the impact itself, with a ragged, fast-cooling rim.
        float f=min(1.,age/.176);
        center=axis*.18+vec3(0.,.11,0.);
        float diameter=2.46*(.74+.26*sin(f*3.14159));
        shape=(right*VERTEX.x+up*VERTEX.y)*diameter;
        col=amber;
        alpha=flashes*(1.-smoothstep(.21,1.,f));
        noise_at.z=f;
    }
    if((vent && layer>.5) || (attached && layer>3.5))alpha=0.;
    if(spray)col=vec3(.74,.92,.96);
    if(cloth && layer<1.5)alpha*=.24;
    if(kind==9. && layer<1.5)alpha*=.36;
    if(water && (layer>2.5 || (layer>.5 && layer<1.5)))alpha=0.;
    if((glass || cloth) && layer>2.5)alpha*=.34;
    if(metal && layer>2.5 && layer<3.5){alpha*=1.5;col+=vec3(.34,.14,.05);}
    if(age<delay || UV2.y>detail)alpha=0.;
    VERTEX=alpha>.002?center+shape:vec3(0.);
    tint=vec4(col,alpha);
}

void fragment(){
    float a=tint.a;
    vec3 color=tint.rgb;
    if(layer<1.5 || layer>3.5){
        vec3 n=texture(turbulence,noise_at.xy+UV*.42).rgb;
        float grit=(n.x-.5)*.29+(n.y-.5)*.16;
        float d=length(UV-.5)-grit;
        if(layer<.5){
            a*=1.-smoothstep(.12,.48,d);
            color*=.48+.73*n.b+.34*(1.-UV.y);
        }else if(layer<1.5){
            float taper=abs(UV.y-.5)*2.+UV.x*.87-grit;
            a*=(1.-smoothstep(.36,1.,taper))*smoothstep(.0,.16,UV.x);
            color+=vec3(.23,.16,.08)*(1.-UV.x);
        }else{
            float core=1.-smoothstep(.035,.24,d+noise_at.z*.11);
            color=mix(color,vec3(1.63,1.43,1.09),core);
            a*=max(core,1.-smoothstep(.0,.48,length(UV-.5)));
        }
    }
    ALBEDO=color;
    ALPHA=a;
}

