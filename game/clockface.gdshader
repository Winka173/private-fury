shader_type spatial;
// The dial the Clockwork lays on the sea while it holds the hour.
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
uniform float turn=0.;      // how far the hand has gone round, 0..1
uniform float shown=0.;
uniform float clock=0.;
float line(float x,float w){float f=fwidth(x);return 1.-smoothstep(w,w+f*1.5,abs(x));}
void fragment(){
    vec2 p=UV*2.-1.;
    float r=length(p);
    // Twelve lies dead ahead of the bow (+x), and the hand runs clockwise.
    float a=fract(atan(p.y,p.x)/TAU+1.);
    float hour=abs(fract(a*12.+.5)-.5)/12.*TAU*r;
    float minute=abs(fract(a*60.+.5)-.5)/60.*TAU*r;
    float quarter=abs(fract(a*4.+.5)-.5)/4.*TAU*r;
    float band=line(r-.945,.010)+line(r-.80,.005)+line(r-.30,.005);
    float marks=line(hour,.014)*step(.80,r)*step(r,.93)+line(minute,.0045)*step(.88,r)*step(r,.93);
    marks+=line(quarter,.022)*step(.70,r)*step(r,.93);
    // Teeth run round the outside, backward.
    float tooth=smoothstep(.16,.24,abs(fract(a*36.-clock*.35)-.5))*step(.955,r)*step(r,.995);
    float gone=step(a,turn);
    float sweep=gone*(1.-smoothstep(0.,.55,turn-a));
    float across=abs(sin((a-turn)*TAU))*r*step(0.,cos((a-turn)*TAU));
    // A thin shaft with a long spearhead.
    float half_wide=r<.56?.011:.062*(1.-(r-.56)/.22);
    float hand=step(0.,cos((a-turn)*TAU))*(1.-smoothstep(half_wide,half_wide+.006,across))*smoothstep(.16,.17,r)*step(r,.78);
    float ink=clamp(band+marks+tooth*.8,0.,1.);
    float field=step(r,.945)*(.13+.15*gone+.28*sweep);
    vec3 gold=vec3(1.,.80,.36);
    vec3 col=mix(vec3(1.,.93,.74),gold,ink);
    col=mix(col,vec3(1.,.36,.20),clamp(hand,0.,1.));
    ALBEDO=col;
    ALPHA=clamp(max(field,max(ink*.85,hand*.95)),0.,.95)*shown*step(r,1.);
}
