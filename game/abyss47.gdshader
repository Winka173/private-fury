shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 spine[25];
uniform bool limb=false;
uniform bool regal=false;
uniform float clock;
uniform float blink;
uniform float breath;
uniform float roll;
uniform float charge;
uniform float night;
uniform float flash;
uniform float frost;
uniform float bolt;
uniform float fadeout;
uniform vec3 broken=vec3(0.);   // 1 when gone: tentacle, eye, beak
uniform sampler2D ripple:filter_linear_mipmap,repeat_enable;
varying vec3 world;
varying vec3 skin;
varying float tag;
void vertex(){
    vec3 p=VERTEX;
    skin=p;
    tag=COLOR.a*255.;
    if(limb){
        float s=clamp(p.y*24.,0.,23.999);
        int i=int(s);
        float t=fract(s);
        vec3 a=spine[i], b=spine[i+1];
        vec3 f=normalize(mix(b-spine[max(0,i-1)],spine[min(24,i+2)]-a,t));
        vec3 n=normalize(cross(vec3(0.,0.,1.),f));
        vec3 v=cross(f,n);
        float twist=roll+sin(4.2*p.y-clock*1.63)*.58;
        vec2 d=mat2(vec2(cos(twist),sin(twist)),vec2(-sin(twist),cos(twist)))*p.xz;
        p=mix(a,b,t)+(n*d.x+v*d.y)*(1.+.066*sin(p.y*11.-clock*4.1));
    }else{
        if(tag>94. && tag<118.)p.y=mix(p.y,1.91+.32*(abs(p.z)-.99),blink*.98);
        // The lost eye stays shut. The lost beak is a cracked stump.
        if(broken.y>0. && p.z>0. && tag>94. && tag<118.)p.y=mix(p.y,1.91+.32*(abs(p.z)-.99),broken.y*.98);
        if(tag>205. && tag<215.)p=mix(p,vec3(1.15,.85,p.z*.8),broken.z*smoothstep(1.2,2.1,p.x)*.85);
        if(tag>44. && tag<55.)p.xz+=max(0.,1.4-p.y)*vec2(.114*sin(clock*3.+p.z*3.),.14*sin(clock*2.1+p.z));
        float weight=smoothstep(.66,3.95,p.y);
        p.y+=breath*weight;
        p.x-=weight*(.11*sin(clock*1.6)+.16*charge);
        p.z+=weight*.075*sin(clock*1.87);
        p.xz*=1.+.035*cos(clock*2.67+p.y*.5);
    }
    VERTEX=p;
    world=(MODEL_MATRIX*vec4(p,1.)).xyz;
}
void fragment(){
    vec3 n=normalize(cross(dFdx(world),dFdy(world)));
    vec3 eye=normalize(INV_VIEW_MATRIX[3].xyz-world);
    if(dot(n,eye)<0.)n=-n;
    vec3 light=normalize(vec3(-.45,.85,.46));
    float lambert=clamp(dot(n,light)*.64+.46,.0,1.);
    float rim=pow(1.-max(0.,dot(n,eye)),2.);
    vec2 uv=limb?vec2(skin.z,skin.y*6.):skin.xy+skin.z*.52;
    vec3 micro=texture(ripple,uv*.93).rgb;
    float skin_noise=smoothstep(.51,.75,micro.x*.52+micro.z*.48);
    vec3 dye=COLOR.rgb;
    if(regal)dye=mix(dye.gbr*vec3(.65,1.25,1.21),vec3(1.,.72,.25),smoothstep(.53,.86,dye.r));
    vec3 base=dye*(.43+lambert*.72+skin_noise*.15);
    base*=mix(vec3(1.),vec3(.73,.79,1.),night);
    base+=vec3(.24,.09,.14)*max(0.,-n.y)*.5;
    float gleam=pow(max(0.,dot(n,normalize(light+eye))),29.);
    base+=vec3(.63,.9,1.)*(gleam*(.17+micro.g*.35)+rim*.22);
    if(tag>94. && tag<118.){
        float iris=1.-smoothstep(.025,.36,abs(skin.y-1.94)-.18*(abs(skin.z)-.97));
        base=COLOR.rgb*vec3(1.1,.55+iris*.52,.66)*(.91+charge*.44)+gleam*.31;
    }
    if(tag>155. && tag<165.)base=mix(vec3(.21,1.,.95),vec3(1.,.72,.23),float(regal))*(.86+.19*sin(clock*4.4+skin.y*7.)+.51*charge);
    if(tag>190.)base=mix(base,COLOR.rgb,.48);
    if(!limb && tag>205. && tag<215.)base+=vec3(.9,.8,.6)*gleam*.5;
    if(!limb && tag>215.)base=COLOR.rgb*(.42+lambert*.72);
    float wound=limb?broken.x*smoothstep(.90,1.,skin.y):max(broken.y*step(0.,skin.z)*exp(-3.2*length(skin-vec3(1.25,1.93,.92))),broken.z*exp(-3.*length(skin-vec3(1.4,.85,0.))));
    base=mix(base,mix(vec3(.12,.02,.07),vec3(1.,.25,.22),smoothstep(.08,0.,abs(micro.y-.5))),clamp(wound*1.5,0.,.85));
    base+=vec3(.7,.87,1.)*bolt*.55;
    base+=vec3(1.,.41,.18)*flash*.56;
    base=mix(base,vec3(.52,.88,1.),frost);
    base=mix(base,vec3(.02,.21,.26),.44*(1.-smoothstep(.0,.52,world.y))+.42*fadeout);
    ALBEDO=base;
}
