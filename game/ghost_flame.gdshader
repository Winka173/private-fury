shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,shadows_disabled;
// A flame with nobody to hold it. It faces the reader, burns in four flat tones and sheds sparks.
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float clock;
uniform float seed=0.;
varying vec2 q;
void vertex(){
    vec3 up=normalize(INV_VIEW_MATRIX[1].xyz+vec3(0.,.9,0.));
    vec3 side=INV_VIEW_MATRIX[0].xyz;
    q=UV*2.-1.;
    q.y=-q.y;
    vec3 o=MODEL_MATRIX[3].xyz;
    float s=length(MODEL_MATRIX[0].xyz);
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(o+(side*VERTEX.x+up*VERTEX.y)*s,1.);
}
// How far inside the flame a point lies, above 0 inside.
float tongue(vec2 p,float wide,float tall,float t){
    float h=(p.y+.50)/tall;
    float bend=.085*sin(h*3.6-t*4.1)*h+.030*sin(h*9.-t*7.3)*h;
    float w=wide*pow(max(0.,1.-h),.75)*pow(max(0.,h),.38)*1.75;
    return w-abs(p.x-bend);
}
void fragment(){
    float t=clock+seed*7.;
    float n=texture(grain,vec2(q.x*.45+seed,q.y*.28-t*.42)).a-.5;
    vec2 p=q*vec2(1.,1.02)+vec2(n*.16*(q.y+.6),0.);
    float outer=tongue(p,.25,1.34+.08*sin(t*5.),t);
    float left=tongue(p+vec2(.15,.02),.135,.66+.10*sin(t*6.3),t+1.3);
    float right=tongue(p-vec2(.15,-.02),.13,.52+.10*sin(t*5.1+2.),t+2.6);
    float body=max(outer,max(left,right));
    float middle=tongue(p+vec2(0.,.015),.165,.90+.06*sin(t*7.),t+.1);
    float heart=tongue(p+vec2(0.,.03),.095,.56,t+.2);
    float e=fwidth(q.x)*1.2;
    vec3 col=vec3(.05,.52,.42);
    col=mix(col,vec3(.16,.86,.60),smoothstep(-e,e,body-.055));
    col=mix(col,vec3(.62,1.,.78),smoothstep(-e,e,middle));
    col=mix(col,vec3(.97,1.,.92),smoothstep(-e,e,heart));
    float alpha=smoothstep(-e,e,body)*.96;
    // A breath of light round it.
    float halo=exp(-dot(q*vec2(1.25,1.)+vec2(0.,.1),q*vec2(1.25,1.)+vec2(0.,.1))*4.2)*(.42+.05*sin(t*9.));
    // Sparks that leave the tip.
    for(int i=0;i<4;i++){
        float own=fract(sin(float(i)*37.+seed*11.)*437.);
        float u=fract(t*(.34+.14*own)+own);
        vec2 s=vec2((own-.5)*.7+.16*sin(u*8.+own*20.),-.1+u*1.0);
        float dot_=1.-smoothstep(.030*(1.-u),.030*(1.-u)+e*1.5,abs(q.x-s.x)+abs(q.y-s.y));
        col=mix(col,vec3(.72,1.,.84),dot_*(1.-alpha));
        alpha=max(alpha,dot_*step(.02,1.-u));
    }
    col=mix(vec3(.20,.95,.66),col,clamp(alpha*1.2,0.,1.));
    ALBEDO=col;
    ALPHA=max(alpha,halo*(1.-smoothstep(.75,1.,length(q))));
}
