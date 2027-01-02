shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled;
// A hole in the body of the Star Eater. The plate is flat; the look goes on behind it, row of teeth after row of teeth,
// down to what is left of the stars it ate. eclipse 1: the great disc behind its head, where light winds itself into the dark.
uniform float clock;
uniform float open=0.;     // 0 at rest, 1 wide open
uniform float eclipse=0.;
varying vec2 at;
varying vec2 slope;
vec3 lin(vec3 c){return pow(c,vec3(2.2));}
float speck(vec2 c){return fract(sin(dot(c,vec2(127.1,311.7)))*43758.5453);}
void vertex(){
    at=VERTEX.xz;
    vec3 eye=PROJECTION_MATRIX[3][3]>.5?-INV_VIEW_MATRIX[2].xyz:normalize((MODEL_MATRIX*vec4(VERTEX,1.)).xyz-INV_VIEW_MATRIX[3].xyz);
    vec3 d=inverse(mat3(MODEL_MATRIX))*eye;
    slope=d.xz/max(.25*length(d),abs(d.y));
}
void fragment(){
    vec2 p=at;
    if(length(p)>1.)discard;
    vec3 col=vec3(0.);
    bool hit=false;
    if(eclipse<.5){
        for(int k=0;k<4;k++){
            float n=float(k);
            vec2 q=p+slope*n*.27;
            float r=length(q);
            float turn=(atan(q.y,q.x)/6.2831853+.5)*(13.-n)+n*.5+.04*sin(clock*2.+n);
            float f=fract(turn);
            float rim=1.-.125*n;
            float long=(mix(.40,.25,open)-.04*n)*(.78+.22*step(.5,fract(floor(turn)*.5)));
            float into=long*(1.-abs(f*2.-1.));
            if(r>rim-into){
                // Lit from above, and from the glow below.
                float side=f<.5?1.:.66;
                float deep=pow(.56,n);
                vec3 tooth=mix(vec3(.96,.92,.84),vec3(.72,.58,.86),n*.28)*side*(.25+.75*deep);
                float wall=step(.5,fract(floor(turn*.5)*.5));
                vec3 flesh=mix(vec3(.20,.10,.36),vec3(.30,.15,.50),wall)*(.25+.75*deep);
                float root=smoothstep(rim-.03,rim-.01,r);
                col=lin(mix(tooth,flesh,root));
                // The gum's shadow under each tooth
                hit=true;
                break;
            }
            // Shade cast down the throat by the row above
        }
        if(!hit){
            vec2 q=p+slope*1.35;
            float r=length(q);
            float a=atan(q.y,q.x);
            float w=a*3.+4.2*log(r+.06)+clock*(3.2+3.*open);
            float arm=smoothstep(.25,1.,sin(w))*smoothstep(.02,.16,r)*(1.-smoothstep(.25,.62,r));
            float heart=exp(-r*r*mix(95.,46.,open));
            col=lin(vec3(.055,.025,.12));
            col+=lin(vec3(1.,.56,.16))*arm*(.55+.5*open);
            col+=lin(vec3(1.,.82,.46))*heart*1.3+vec3(1.)*pow(heart,4.)*.8;
            col+=lin(vec3(.50,.24,.80))*exp(-r*4.)*.35;
        }
    }else{
        float r0=length(p);
        // A bowl of night: the further in, the deeper.
        vec2 q=p+slope*(1.-r0*r0)*.55;
        float r=length(q);
        float a=atan(q.y,q.x);
        col=lin(mix(vec3(.030,.012,.075),vec3(.14,.075,.27),smoothstep(.25,1.,r)));
        float w=a*2.+3.4*log(r+.05)+clock*.55;
        float arm=smoothstep(.15,1.,sin(w))*smoothstep(.20,.70,r);
        float thread=smoothstep(.72,1.,sin(a*9.+13.*log(r+.05)+clock*1.3))*smoothstep(.30,.9,r);
        col+=lin(vec3(.56,.32,.92))*arm*.34*(.4+r);
        col+=lin(vec3(1.,.76,.34))*thread*arm*(.35+.65*smoothstep(.6,1.,r));
        col+=lin(vec3(1.,.72,.30))*pow(smoothstep(.72,1.,r0),3.)*.75;
        for(int k=0;k<2;k++){
            // What has not reached the bottom yet
            float d=.35+.4*float(k);
            float s=a+clock*.10*(2.-float(k));
            vec2 c=vec2(s*(5.+3.*float(k)),log(r+.05)*6.+clock*(.35+.2*float(k)));
            vec2 cell=floor(c);
            float dice=speck(mod(cell,vec2(32.,97.))+float(k)*7.);
            vec2 off=fract(c)-vec2(.3+.4*dice,.5);
            col+=vec3(1.,.93,.78)*(1.-smoothstep(.03,.10,length(off*vec2(1.,.8))))*step(.72,dice)*smoothstep(.16,.5,r)*.9;
        }
        col*=mix(.25,1.,smoothstep(.05,.42,r));
    }
    ALBEDO=col;
}
