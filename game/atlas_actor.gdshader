shader_type spatial;
render_mode unshaded,cull_disabled;
// Everything that turns: ships, monsters, buoys, birds.
#include "res://atlas_air.gdshaderinc"
uniform int gait=0;      // 1 arm, 2 wings, 3 swimmer, 4 ship, 5 buoy, 6 gull
uniform float phase=0.;
uniform float vigor=1.;
uniform vec4 dye=vec4(1.,1.,1.,0.);
uniform vec4 crest=vec4(1.,.8,.3,1.);
uniform float ghost=0.;
uniform float lift=1.;
varying vec3 wp;
varying vec3 sun;
varying vec3 fill;
varying vec4 air;
varying vec4 mark;
void vertex(){
    vec3 v=VERTEX;
    float w=COLOR.a;
    mark=crest;
    if(gait==1){
        float s=min(w*3.2,1.)*vigor;
        v.x+=s*.75*sin(clock*1.3+phase+v.y*.55);
        v.z+=s*.55*cos(clock*1.05+phase*1.7+v.y*.45);
    }else if(gait==2){
        float s=abs(v.z);
        float b=sin(clock*3.4+phase-s*.22);
        v.y+=vigor*s*.42*b;
        v.x-=smoothstep(1.,4.,-v.x)*.1*b;
    }else if(gait==3){
        v.z+=vigor*smoothstep(.6,-4.,v.x)*.55*sin(clock*2.6+phase+v.x*.8);
        v.y+=vigor*.12*sin(clock*1.7+phase+v.x*.6);
    }else if(gait==4){
        if(w>.055 && w<.9)v.z+=.07*w*sin(clock*4.+v.x*4.+v.y*2.);
    }else if(gait==5){
        mark=INSTANCE_CUSTOM;
        float a=clock*1.3+MODEL_MATRIX[3].z*1.9;
        v.y+=.055*sin(a);v.x+=v.y*.035*sin(a*.8);
        if(w>.01 && w<.9)v.z+=w*.8*sin(clock*4.6+v.x*4.+MODEL_MATRIX[3].z);
    }else if(gait==6){
        v.y+=w*1.15*sin(clock*7.+MODEL_MATRIX[3].z*3.+INSTANCE_CUSTOM.x*6.);
    }
    VERTEX=v;
    wp=(MODEL_MATRIX*vec4(v,1.)).xyz;
    float d=-MODEL_MATRIX[3].z;
    sun=tone_at(d,4.);fill=tone_at(d,5.);
    air=vec4(tone_at(d,3.),haze_at(d));
}
void fragment(){
    vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
    if(n.z<0.)n=-n;
    vec3 eye=normalize(mat3(INV_VIEW_MATRIX)*VIEW);
    n=mat3(INV_VIEW_MATRIX)*n;
    vec3 base=COLOR.rgb;
    float w=COLOR.a;
    bool flag=base.r>.14 && base.b>.14 && base.g<.04*(base.r+base.b) && w<.99+1.;
    if(flag)base=mark.rgb*(gait==5?1.:base.r*.95+.05);
    // Snow lies on the islets of the ice sea
    if(gait==5 && !flag && base.g>base.b*1.25 && base.g>base.r*1.02 && wp.z<-138. && wp.z>-230.)base=wp.z>-184.?vec3(.90,.96,1.):vec3(.30,.20,.19);
    if(gait==4 && dye.a>.5 && w>.055 && w<.45)base=mix(base,dye.rgb,.8);
    if(gait!=4 && gait!=5)base*=dye.rgb;
    float lam=max(0.,dot(n,normalize(vec3(-.74,1.,.34))));
    if(gait==4 && w>.055 && w<.9)lam=max(lam,.62);
    vec3 col=base*(fill*(.70+.30*n.y)+sun*lam*.80);
    float rim=pow(1.-clamp(dot(n,eye),0.,1.),2.5);
    col+=rim*fill*.32;
    col=mix(col,col*vec3(.62,.80,.90)+vec3(.02,.05,.07),1.-smoothstep(.02,.30,wp.y));
    if(flag)col=mix(col,base,.35+mark.a*.35);
    if(ghost>0.){
        float g=dot(base,vec3(.4,.4,.2));
        col=mix(vec3(.03,.20,.18),vec3(.62,1.,.80),g*(.5+.6*lam)+rim*.5)+vec3(.02,.10,.07)*sin(clock*2.+wp.y*3.);
    }
    col+=vec3(.20,.25,.36)*bolt*max(0.,n.y)*(1.-smoothstep(20.,34.,abs(-wp.z-118.)));
    ALBEDO=show(mix(col,air.rgb,air.a));
}
