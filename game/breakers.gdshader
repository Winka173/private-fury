shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never;
uniform sampler2D noise_map:repeat_enable,filter_linear_mipmap;
uniform float clock;
uniform float night;
uniform vec2 flow;
varying float age;
varying float strength;
varying float kind;
varying vec2 world;
void vertex(){
    kind=INSTANCE_CUSTOM.y;
    strength=INSTANCE_CUSTOM.z;
    float seconds=max(0.,clock-INSTANCE_CUSTOM.x);
    float life=kind>6.5?1.83:(kind>5.5?.94:(kind==4.?3.2:(kind==3.?1.56:(kind==2.?1.04:(.78+2.16*strength)))));
    age=min(seconds/life,1.);
    float drift=1.-exp(-seconds*.72);
    if(kind==0.)VERTEX.x+=drift*(.25+.88*strength);
    if(kind==2.)VERTEX.x+=drift*.39;
    if(kind>5.5){
        VERTEX.xz*=.53+age*.81;
        VERTEX.x+=age*.135;
    }
    if(kind==5.){
        VERTEX.x+=min(seconds,1.)*1.2;
        VERTEX.z*=.65+age*2.;
        age=min(seconds/1.08,1.);
    }
    if(kind==4.)VERTEX.x+=age*1.16;
    if(kind==1.||kind==3.)VERTEX.xz*=.68+age*.65;
    if(age>=1.)VERTEX=vec3(0.);
    if(kind<3. || kind>5.5){
        vec3 drift_local=transpose(mat3(MODEL_MATRIX))*vec3(flow.x,0.,flow.y);
        VERTEX.xz+=drift_local.xz*.13*drift*drift;
    }
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
    vec2 p=UV*2.-1.;
    vec3 n=texture(noise_map,world*.31+clock*vec2(.022,-.036)).rgb;
    vec3 m=texture(noise_map,world.yx*.87+clock*vec2(.064,.016)).rgb;
    float edge=length(p);
    float noise=n.r*.67+m.g*.61+n.b*.29;
    float cover=1.-smoothstep(.42,1.,edge);
    float foam=smoothstep(.49,.99,noise-.26*age);
    float opacity=0.;
    if(kind==8.){
        vec2 seed=UV*4.2;
        vec2 q=fract(seed)-.5;
        float j=fract(41.22*sin(dot(floor(seed),vec2(19.5,2.7))));
        float f=clamp(age*1.7-j*.48,0.,1.);
        float radius=.095+.22*f;
        float dist=length(q+vec2(j-.5,.5-j)*.24);
        float bubble=1.-smoothstep(.0,.073,abs(dist-radius));
        opacity=cover*bubble*smoothstep(.01,.08,f)*(1.-smoothstep(.43,1.,f));
    }else if(kind>5.5){
        float d=edge+.29*(n.g-.5)+.16*(m.g-.5);
        float lips=1.-smoothstep(.03,.31,abs(d-.32-age*.39));
        float churn=smoothstep(.34,.87,noise+.18*(1.-age));
        opacity=cover*churn*(.42+.51*lips);
        if(kind<6.5)opacity+=.6*(1.-smoothstep(.08,.32,d))*(1.-age);
    }else if(kind==0.||kind==2.){
        float band=abs(p.x+.38*(n.b-.5)+.19*(m.g-.52));
        float ridge=1.-smoothstep(.0,.29+age*.28,band);
        opacity=cover*(.18+.82*foam)*(.23+ridge)*.51;
    }else if(kind==5.){
        float wave=abs(p.x+.5*p.y*p.y-.18+noise*.18);
        opacity=cover*(.31+foam)*(1.-smoothstep(.04,.42,wave));
    }else if(kind==4.){
        float line=abs(p.y+.18*(n.g-.5)+.14*sin(p.x*3.4+age));
        float streak=texture(noise_map,vec2(p.x*.31-age,p.y*2.8)).r;
        opacity=cover*smoothstep(.38,.85,streak)*(.045+.41*(1.-smoothstep(.02,.22,line)));
    }else{
        float crest=1.-smoothstep(.02,.16,abs(edge-.26-age*.54+(n.r-.5)*.19));
        opacity=cover*foam*(kind==3.?.56:.31)+crest*(kind==3.?.26:.0);
    }
    vec3 daylight=mix(vec3(.25,.74,.81),vec3(.94,1.,1.),.25+.67*foam);
    ALBEDO=mix(daylight,vec3(.08,.76,.91)+vec3(.39)*foam,night*.87);
    if(kind==6.)ALBEDO=mix(vec3(.018,.125,.17),ALBEDO,smoothstep(.06,.37,edge+.27*age));
    if(kind==8.)ALBEDO=vec3(.64,.88,.95)*(1.-.45*night);
    ALPHA=opacity*strength*(1.-smoothstep(.23,1.,age))*smoothstep(.0,.054,age);
}
