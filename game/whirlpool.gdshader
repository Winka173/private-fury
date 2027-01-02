shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
// A hole in the sea. The plane is flat; each ray of sight is followed down into the funnel, so the near lip hides the far eye as it should.
#include "res://sea_tone.gdshaderinc"
#include "res://froth.gdshaderinc"
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float clock;
uniform float night=0.;
uniform float amber=0.;
uniform float gloom=0.;
uniform float power=1.;
uniform float radius=6.;
uniform float deep_=2.6;
uniform float paper=0.;
uniform bool fine=true;
uniform vec3 deep;
uniform vec3 shoal;
uniform vec3 foam;
varying vec2 at;
float bowl(float d){
    // Steep at the eye, flat at the rim, and a low swell where the sea is pulled up round it.
    float hole=1./(1.+pow(d*3.1,1.7));
    return -deep_*power*max(0.,hole-.128)*1.15+.10*power*exp(-pow((d-.86)*7.,2.));
}
void vertex(){
    VERTEX.xz*=radius;
    at=VERTEX.xz;
}
void fragment(){
    // The camera of the fight looks along one way, the one of the title along many.
    vec3 way=PROJECTION_MATRIX[3][3]>.5?-INV_VIEW_MATRIX[2].xyz:normalize((INV_VIEW_MATRIX*vec4(VERTEX,0.)).xyz);
    way/=max(.05,-way.y);
    vec2 p=at;
    float d=length(p)/radius;
    if(d>1.)discard;
    int steps=fine?16:9;
    float stride=deep_/float(steps);
    float y=0.;
    float was=0.;
    for(int i=0;i<steps;i++){
        float h=bowl(length(p)/radius);
        if(y<=h){
            // Halfway back: near enough to draw no terraces.
            float over=clamp((h-y)/max(stride,.0001),0.,1.);
            p-=way.xz*stride*over;
            break;
        }
        y-=stride;
        p+=way.xz*stride;
    }
    d=length(p)/radius;
    float a=atan(p.y,p.x);
    float e=.03;
    float slope=(bowl(d+e)-bowl(max(0.,d-e)))/(2.*e*radius);
    vec3 normal=normalize(vec3(-p.x/max(length(p),.001)*slope,1.,-p.y/max(length(p),.001)*slope));
    float light=clamp(.42+.62*dot(normal,normalize(vec3(.62,.72,-.30))),0.,1.25);
    // All of it turns as one spiral: the same angle is reached sooner the nearer it lies to the eye.
    float turn=1.9*log(d+.035)+clock*1.35;
    vec2 q=mat2(vec2(cos(turn),sin(turn)),vec2(-sin(turn),cos(turn)))*p;
    float spin=a+turn;
    vec4 n=texture(grain,q*.075);
    vec4 k=texture(grain,q*.21+n.ga*.06);
    float cells=texture(grain,q*.36).b;
    // Water: dark down in the throat, green where the wall is thin and lit.
    vec3 col=mix(deep*.55,mix(deep,shoal,.42),clamp(light*1.1-.25+.35*(k.a-.5),0.,1.));
    float band=sin(spin*5.+2.4*(n.a-.5)*3.);
    col*=1.+.16*band*smoothstep(.95,.5,d);
    col=mix(col,deep*.05,1.-smoothstep(.02,.27+.03*band,d));
    // Three foam arms, thick at the rim and thin as thread at the eye, with fine lines between them.
    float arm=fract(spin*.47746+.35*(n.a-.5));
    float wide=mix(.07,.34,smoothstep(.10,.95,d));
    float line=smoothstep(0.,.02+.10*wide,arm)*(1.-smoothstep(wide*.25,wide,arm));
    float thread=fract(spin*1.4324+.55*(k.a-.5)+.4);
    float hair=(1.-smoothstep(.0,.10,thread))*smoothstep(.02,.05,thread+.03)*.55;
    float how=max(line*mix(.95,1.1,d),hair*smoothstep(.12,.3,d));
    how*=smoothstep(.07,.22,d);
    // At the rim the spiral lets go of the sea in torn sheets.
    how=max(how,(1.-smoothstep(.0,.13,abs(d-.84+.09*(k.a-.5)+.05*sin(spin*3.))))*(.28+.55*n.a));
    how*=.55+.7*k.g;
    how*=1.-smoothstep(.80,.97,d);
    float white=lace(how,cells,k.r,fine?.07:.10);
    vec3 top=mix(shoal,vec3(.97,1.,1.)*foam,clamp(.55+.5*light,0.,1.));
    col=mix(col,top,white*.94);
    col=mix(col,col*vec3(.46,.48,.63)+vec3(.030,.024,.050),gloom);
    col=mix(col,col*vec3(1.02,.76,.68)+vec3(.16,.06,.035),amber*.9);
    col=mix(col,col*vec3(.25,.33,.49)+vec3(.010,.026,.066),night);
    float body=1.-smoothstep(.62,.95,d+.10*(k.a-.5));
    float alpha=max(body,white);
    if(paper>.5){
        // On the chart it is drawn: a spiral of the pen round a blot.
        float pen=max(smoothstep(.45,.55,line+hair),1.-smoothstep(.10,.14+.03*band,d));
        pen*=1.-smoothstep(.80,.83,d+.16*(k.a-.5));
        col=mix(vec3(.335,.540,.600),vec3(.115,.170,.400),pen);
        alpha=max(pen*.9,body*.30);
    }
    ALBEDO=col;
    ALPHA=alpha*smoothstep(0.,.35,power);
}
