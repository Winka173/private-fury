shader_type spatial;
// Honey on the water: a thick amber sheet with a round, creeping rim, a shine, and slow bubbles. The Queen Bee's skill.
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
uniform float open=0.;
uniform float clock=0.;
uniform float night=0.;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.,1.)),f.x),f.y);}
// Distance from the walls of a honeycomb: 0 on a wall, about .5 in the middle of a cell.
float comb(vec2 q){
    vec2 s=vec2(1.,1.7320508);
    vec2 a=mod(q,s)-s*.5,b=mod(q-s*.5,s)-s*.5;
    vec2 h=dot(a,a)<dot(b,b)?a:b;
    h=abs(h);
    return .5-max(dot(h,s*.5),h.x);
}
void fragment(){
    vec2 p=UV*2.-1.;
    float r=length(p);
    float an=atan(p.y,p.x);
    float rim=(.86+.035*sin(an*5.+1.3)+.030*sin(an*9.-clock*.35)+.022*sin(an*17.+2.))*open;
    float body=1.-smoothstep(rim-.012,rim+.012,r);
    float thick=smoothstep(rim,rim-.13,r);
    float flow=noise(p*3.4+vec2(clock*.07,-clock*.05))*.65+noise(p*8.+vec2(-clock*.10,clock*.06))*.35;
    // Thin at the rim and dark there, thick and golden inside, with the comb showing through.
    vec3 col=mix(vec3(.50,.20,.01),vec3(.96,.56,.06),thick);
    col=mix(col,vec3(.84,.40,.03),smoothstep(.35,.60,flow)*.75);
    float cell=comb(p*7.5+vec2(flow*.10));
    col=mix(col,vec3(1.,.74,.20),(1.-smoothstep(.03,.10,cell))*.55*thick);
    col=mix(col,vec3(.72,.31,.02),smoothstep(.30,.50,cell)*.30*thick);
    // A wet shine on the side of the light: one bright line inside the rim, a few streaks on the back.
    float lit=.5+.5*sin(an+2.2);
    col=mix(col,vec3(1.,.95,.66),smoothstep(.55,1.,lit)*(1.-smoothstep(.010,.022,abs(r-rim+.065)))*.95);
    float streak=noise(vec2(p.x*2.2+p.y*2.2,(p.y-p.x)*9.)+vec2(clock*.05,0.));
    col=mix(col,vec3(1.,.90,.50),smoothstep(.84,.88,streak)*.55*thick);
    for(int i=0;i<7;i++){
        float a=float(i)*2.399+1.;
        vec2 c=vec2(cos(a),sin(a))*(.18+.075*float(i))*open;
        float t=fract(clock*.22+float(i)*.37);
        float q=length(p-c)-.055*t;
        col=mix(col,vec3(1.,.95,.66),(1.-smoothstep(.0,.012,abs(q)))*(1.-t)*.9);
    }
    ALBEDO=col*mix(1.,.62,night);
    ALPHA=body*mix(.72,.93,thick);
}
