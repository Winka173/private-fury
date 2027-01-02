// The bought wakes. 1 coral, 2 jade, 3 gold dust, 4 star dust, 5 ghost mist, 6 ink. Each is foam first, and carries its own matter.
const vec3 WAKE_LOW[7]={vec3(1.),vec3(.99,.76,.80),vec3(.56,.90,.78),vec3(.97,.82,.52),vec3(.70,.64,.96),vec3(.58,.76,.78),vec3(.07,.10,.30)};
const vec3 WAKE_TOP[7]={vec3(1.),vec3(1.,.97,.97),vec3(.95,1.,.98),vec3(1.,.99,.90),vec3(.97,.95,1.),vec3(.92,1.,.98),vec3(.20,.30,.66)};
vec3 wake_dye(int k,float thick,float dark){
    return mix(WAKE_LOW[k],WAKE_TOP[k],clamp(thick,0.,1.))*mix(vec3(1.),vec3(.52,.58,.72),dark);
}
float wake_hash(vec2 c){return fract(sin(dot(c,vec2(12.99,78.23)))*43758.5);}
// Things that float in the foam. seen: 1 where one lies. u: age of the water, 0 to 1.
vec3 wake_matter(int k,vec2 world,float time,float seconds,float u,out float seen){
    seen=0.;
    if(k==5 || k==6)return vec3(1.);
    vec3 out_=vec3(1.);
    for(int layer=0;layer<2;layer++){
        float many=(k==3?1.25:(k==4?.95:1.02))*(layer==0?1.:1.45);
        vec2 q=world*many+float(layer)*vec2(3.7,8.1);
        vec2 id=floor(q);
        float a=wake_hash(id+float(k)*7.);
        float b=fract(a*91.7);
        float c=fract(a*417.3);
        if(c<.38+.50*u)continue;
        vec2 p=fract(q)-vec2(.34+.32*a,.34+.32*b);
        float turn=a*40.+sin(time*(.5+b)+a*9.)*.7;
        p=mat2(vec2(cos(turn),sin(turn)),vec2(-sin(turn),cos(turn)))*p;
        float edge=fwidth(q.x)*1.2+.004;
        float shape=0.;
        vec3 tone=vec3(1.);
        if(k==1){
            if(c>.86){
                // A scallop shell with its ribs.
                float r=length(p-vec2(-.11,0.));
                float w=atan(p.y,p.x+.11);
                shape=(1.-smoothstep(.245,.245+edge,r+.014*cos(w*14.)))*step(abs(w),1.05);
                tone=mix(vec3(1.,.90,.80),vec3(.93,.52,.46),smoothstep(-.2,.7,cos(w*14.))*.6+.25*step(r,.07));
            }else{
                // A petal: a drop with a notch, light at the heart.
                float w=.115*(1.-.5*p.x*4.);
                shape=1.-smoothstep(0.,edge,abs(p.y)-w*sqrt(max(0.,1.-pow(p.x/.20,2.))));
                shape*=step(abs(p.x),.20)*step(.03,abs(p.y)+max(0.,.155-p.x)*1.);
                tone=mix(vec3(1.,.90,.92),vec3(.97,.47,.60),smoothstep(-.16,.17,p.x))*(p.y>0.?1.:.92);
            }
        }else if(k==2){
            if(c>.72){
                // A leaf of green stone, cut in two faces.
                float w=.12*(1.-pow(abs(p.x)/.23,1.6));
                shape=(1.-smoothstep(0.,edge,abs(p.y)-w))*step(abs(p.x),.23);
                tone=p.y>0.?vec3(.34,.86,.60):vec3(.08,.58,.42);
                tone=mix(tone,vec3(.80,1.,.90),1.-smoothstep(.0,.02+edge*.5,abs(p.y)));
            }else{
                float r=length(p);
                shape=1.-smoothstep(.085,.085+edge,r);
                tone=mix(vec3(.10,.62,.44),vec3(.82,1.,.90),smoothstep(.07,.0,length(p-vec2(-.03,-.03))));
            }
        }else{
            // Gold: short sparks that flare up and die. Stars: four long points that turn slowly.
            float beat=pow(max(0.,sin(time*(k==3?3.2+2.*b:1.6+1.4*b)+a*40.)),.8);
            vec2 w=abs(p);
            float reach=(k==3?.26:.36)*(.45+.55*beat);
            shape=(1.-smoothstep(reach-edge*2.,reach+edge*2.,w.x+w.y+(k==3?14.:22.)*w.x*w.y/reach*.35))*smoothstep(.02,.25,beat);
            tone=k==3?mix(vec3(.96,.50,.04),vec3(1.,.95,.55),smoothstep(.13,.02,length(p))):mix(vec3(.38,.22,.90),vec3(1.),smoothstep(.16,.03,length(p)));
        }
        if(shape>seen){seen=shape;out_=tone;}
    }
    return out_;
}
