shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,blend_add,shadows_disabled;
// Light without a body. Custom: kind (0 halo, 1 shaft, 2 beam, 3 rain, 4 snow, 5 ember, 6 mote), phase, strength.
#include "res://atlas_air.gdshaderinc"
uniform vec4 cast=vec4(0.);
varying vec4 tintv;
varying float kindv;
void vertex(){
    float kind=INSTANCE_CUSTOM.x;
    float ph=INSTANCE_CUSTOM.y;
    float a=INSTANCE_CUSTOM.z;
    vec3 o=MODEL_MATRIX[3].xyz;
    float s=length(MODEL_MATRIX[0].xyz);
    float fade=1.-haze_at(-o.z);
    kindv=kind;
    if(kind<.5){
        VERTEX=(VIEW_MATRIX*vec4(o,1.)).xyz+vec3(VERTEX.xy*s,.4);
        a*=.82+.18*sin(clock*3.+ph*30.);
    }else if(kind<1.5){
        vec3 v=vec3(VERTEX.x*s+(VERTEX.y+.5)*s*-2.2,(VERTEX.y+.5)*s*6.,0.);
        VERTEX=(VIEW_MATRIX*vec4(o+v,1.)).xyz;
        a*=.55+.45*sin(clock*.6+ph*30.);
    }else if(kind<2.5){
        float t=clock*.55+ph*TAU;
        vec3 dir=vec3(cos(t),-.06,sin(t));
        vec3 up=vec3(0.,1.,0.);
        float far=VERTEX.y+.5;
        VERTEX=(VIEW_MATRIX*vec4(o+dir*far*s+up*VERTEX.x*(.25+far*2.4),1.)).xyz;
    }else{
        // Weather lives in a box that travels with the reader.
        vec3 b=MODEL_MATRIX[3].xyz;
        vec3 go=kind<3.5?vec3(-3.,-26.,2.):(kind<4.5?vec3(-1.1,-2.2,.7):(kind<5.5?vec3(1.2,1.9,-.3):vec3(.2,.35,0.)));
        vec3 q=fract(b+go*clock/vec3(30.,14.,44.)+vec3(0.,0.,focus/44.));
        vec3 w=vec3(q.x*30.-15.+.5*sin(clock+ph*40.)*step(3.5,kind),q.y*14.,q.z*44.-focus-28.);
        vec3 c=(VIEW_MATRIX*vec4(w,1.)).xyz;
        if(kind<3.5){
            vec3 dn=(VIEW_MATRIX*vec4(normalize(go),0.)).xyz;
            vec3 sd=normalize(cross(dn,vec3(0.,0.,1.)));
            VERTEX=c+dn*VERTEX.y*1.9+sd*VERTEX.x*.045;
        }else VERTEX=c+vec3(VERTEX.xy*(kind<4.5?.20:.17)*(.6+.8*ph),0.);
        a=(kind<3.5?cast.x*.34:(kind<4.5?cast.y*.85:(kind<5.5?cast.z:cast.w*.6)))*smoothstep(0.,.12,q.y)*smoothstep(1.,.85,q.y);
        if(kind>4.5)a*=.6+.4*sin(clock*5.+ph*50.);
        fade=1.;
    }
    MODELVIEW_MATRIX=mat4(1.);
    tintv=vec4(COLOR.rgb,a*fade);
}
void fragment(){
    vec2 q=UV-.5;
    float a;
    if(kindv<.5 || kindv>3.5){a=max(0.,1.-length(q)*2.);a*=a;if(kindv>3.5)a=min(1.,a*3.);}
    else if(kindv<1.5)a=smoothstep(.5,.1,abs(q.x))*smoothstep(1.,.55,1.-UV.y)*smoothstep(0.,.25,1.-UV.y)*.6;
    else if(kindv<2.5)a=smoothstep(.5,.0,abs(q.x))*(1.-(1.-UV.y))*.6;
    else a=smoothstep(.5,.1,abs(q.y))*.9;
    ALBEDO=tintv.rgb*tintv.a*a;
}
