// What runs over land: water off a ledge, melt down a slope. tools/carve.py run() writes the strips.
// COLOR on a strip: r across (0..1), g along (ten steps of the world), b foam at the foot, or how far the melt has cooled.
vec3 falls(sampler2D tex,vec3 at,float now,out float hole){
    float s=at.g*10.;
    float edge=min(at.r,1.-at.r)*2.;
    float a=texture(tex,vec2(at.r*.34+.07*s,s*.030-now*.17)).a;
    float b=texture(tex,vec2(at.r*.55+.31,s*.034-now*.20)).b;
    float c=texture(tex,vec2(at.r*.21+.6,s*.022-now*.13)).g;
    float line=a*.50+b*.26+c*.34;
    // Three tones with short edges, as if cut from sheets.
    vec3 col=mix(vec3(.20,.54,.76),vec3(.45,.80,.93),smoothstep(.40,.47,line));
    col=mix(col,vec3(.93,1.,1.),smoothstep(.59,.66,line+.22*(1.-smoothstep(.0,.42,edge))));
    col=mix(col,vec3(1.),smoothstep(.35,.60,at.b*1.1+(b-.5)*.5)*step(.02,at.b));
    hole=step(edge+.10*(1.-at.b),.20*b+.04);
    return col;
}
vec3 melt(sampler2D tex,vec2 at,float heat,float now,float sway){
    // Plates of crust ride on the glow. Where it has cooled they close, where it is hot they tear.
    float net=texture(tex,at+vec2(0.,sway)).r;
    float big=texture(tex,at*.43+vec2(.3,sway*.43)).r;
    float cloud=texture(tex,at*.55+vec2(now*.011,sway*.55+.2)).a;
    float pulse=.5+.5*sin(now*1.1+cloud*9.);
    float seam=max(smoothstep(.16,.62,net),.9*smoothstep(.10,.50,big));
    float hot=clamp(heat*.95-.42+cloud*.72,0.,1.);
    vec3 crust=mix(vec3(.105,.050,.055),vec3(.46,.085,.030),smoothstep(.30,.72,hot));
    vec3 glow=mix(vec3(.95,.25,.03),vec3(1.,.72,.20),smoothstep(.25,.8,hot+.15*pulse));
    vec3 col=mix(crust,glow,seam*(.35+.65*smoothstep(.10,.45,hot)));
    col=mix(col,mix(vec3(1.,.50,.07),vec3(1.,.90,.48),smoothstep(.80,.98,hot)),smoothstep(.66,.80,hot+.12*seam));
    return col;
}
// A round window round the player. Fine grain, no chequers, and nothing is left hanging in the middle of it.
bool veiled(vec3 wp,vec3 hole,vec2 frag){
    vec2 projected=wp.xz-hole.xy-vec2(0.,.9*wp.y);
    float dist=length(projected*vec2(.87,1.))/hole.z;
    float grainy=fract(52.9829189*fract(dot(floor(frag),vec2(.06711056,.00583715))));
    return grainy<(1.-smoothstep(1.50,2.55,dist))*smoothstep(.45,.80,wp.y);
}
// Light on the ground near a lamp, held so that planks beside it keep their grain.
float pooled(float warm){return warm/(1.+.55*warm);}
