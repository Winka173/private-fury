shader_type spatial;
render_mode unshaded,cull_disabled;
// Limbs, cloth and light of one jointed figure. Bones and dyes sit in alpha, see tools/crew.py.
uniform vec3 coat=vec3(.20,.36,.55);
uniform vec3 sash=vec3(.80,.24,.18);
uniform vec3 hat=vec3(.25,.18,.18);
uniform vec3 skin=vec3(.86,.60,.42);
uniform int act=0;          // names in crew.gd
uniform int from=0;
uniform float turn=1.;      // 0..1 from the old act to the new one
uniform float clock;
uniform float phase;
uniform float night;
uniform float bolt;
uniform float ghost=0.;
varying float dye;
varying vec3 at;
// legs, arms (0 hangs, positive swings forward and up), lean, crouch, hop, look
void posture(int a,float t,out vec2 leg,out vec2 arm,out vec4 rest){
    float s=sin(t*2.1+phase);
    leg=vec2(0.);arm=vec2(.10+.05*s,.12-.05*s);rest=vec4(.02*s,0.,0.,.55*sin(t*.7+phase*3.));
    if(a==1 || a==10){            // walk, carry
        float w=sin(t*9.+phase);
        leg=vec2(w,-w)*.72;arm=a==10?vec2(1.15):vec2(-w,w)*.62;rest=vec4(.10,0.,.022*abs(cos(t*9.+phase)),0.);
    }else if(a==2){               // work the gun
        float w=sin(t*6.5+phase);
        leg=vec2(.42,-.40);arm=vec2(1.10+.45*w,1.32+.45*w);rest=vec4(.36+.20*w,.035,0.,0.);
    }else if(a==3){               // brace
        leg=vec2(.62,-.55);arm=vec2(1.9,1.7);rest=vec4(.62,.075,0.,-.4);
    }else if(a==4){               // cheer
        float w=sin(t*9.+phase);
        leg=vec2(.12*w,-.12*w);arm=vec2(2.75+.30*w,2.75-.30*w);rest=vec4(-.10,0.,.085*abs(w),.4*w);
    }else if(a==5){               // climb
        float w=sin(t*5.+phase);
        leg=vec2(.55+.45*w,.55-.45*w);arm=vec2(2.4-.45*w,2.4+.45*w);rest=vec4(.08,0.,0.,0.);
    }else if(a==6){               // row or haul
        float w=sin(t*3.4+phase);
        leg=vec2(.75,.75);arm=vec2(1.30-.40*w);rest=vec4(.42*w+.05,.06,0.,0.);
    }else if(a==7){               // helm
        float w=sin(t*.9+phase);
        leg=vec2(.14,-.14);arm=vec2(1.22+.24*w,1.22-.24*w);rest=vec4(.06,0.,0.,.35*w);
    }else if(a==8){               // draw the bow
        leg=vec2(.34,-.34);arm=vec2(1.52,1.30+.16*sin(t*2.6+phase));rest=vec4(-.04,.01,0.,0.);
    }else if(a==9){               // hammer
        float w=pow(.5+.5*sin(t*5.4+phase),2.);
        leg=vec2(.26,-.26);arm=vec2(.75,.55+1.75*w);rest=vec4(.26-.20*w,.01,0.,0.);
    }else if(a==11){              // spyglass
        leg=vec2(.10,-.10);arm=vec2(.30,1.62);rest=vec4(-.03,0.,0.,.30*sin(t*.6+phase));
    }
}
vec2 spin(vec2 p,vec2 c,float a){p-=c;return c+vec2(p.x*cos(a)-p.y*sin(a),p.x*sin(a)+p.y*cos(a));}
void vertex(){
    float id=floor(COLOR.a*63.75+.5);
    float bone=floor(id*.125+.01);
    dye=id-bone*8.;
    vec2 l0,a0,l1,a1;vec4 r0,r1;
    posture(from,clock,l0,a0,r0);
    posture(act,clock,l1,a1,r1);
    float k=smoothstep(0.,1.,turn);
    vec2 leg=mix(l0,l1,k),arm=mix(a0,a1,k);
    vec4 rest=mix(r0,r1,k);
    vec3 p=VERTEX;
    if(bone==1.)p.xy=spin(p.xy,vec2(0.,.25),leg.x);
    else if(bone==2.)p.xy=spin(p.xy,vec2(0.,.25),leg.y);
    else{
        if(bone==3.)p.xy=spin(p.xy,vec2(0.,.425),arm.x);
        else if(bone==4. || bone==6.)p.xy=spin(p.xy,vec2(0.,.425),arm.y);
        else if(bone==5.)p.xz=spin(p.xz,vec2(0.),rest.w);
        p.xy=spin(p.xy,vec2(0.,.24),-rest.x);
        p.y-=rest.y;
    }
    p.y+=rest.z;
    VERTEX=p;
    at=(MODEL_MATRIX*vec4(p,1.)).xyz;
}
void fragment(){
    vec3 n=normalize(cross(dFdx(at),dFdy(at)));
    vec3 eye=normalize(INV_VIEW_MATRIX[2].xyz);
    if(dot(n,eye)<0.)n=-n;
    vec3 col=COLOR.rgb;
    if(dye>.5)col*=dye<1.5?coat:(dye<2.5?sash:(dye<3.5?hat:skin));
    float lam=max(0.,dot(n,normalize(vec3(-.74,1.,.34))));
    float rim=pow(1.-max(0.,dot(n,eye)),2.5);
    col*=mix(vec3(.62,.63,.74),vec3(.84,.84,.88),n.y*.5+.5)+vec3(.50,.44,.33)*lam;
    vec3 dusk=col*vec3(.40,.46,.66)+vec3(.016,.030,.062)+col*vec3(.42,.24,.08);
    col=mix(col,dusk,night)+col*rim*.30;
    if(ghost>0.)col=mix(vec3(.03,.22,.20),vec3(.55,1.,.82),dot(col,vec3(.45,.40,.15))+rim*.5);
    ALBEDO=col+vec3(.34,.49,.71)*bolt*.4;
}
