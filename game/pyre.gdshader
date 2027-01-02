shader_type spatial;
render_mode unshaded,cull_back,skip_vertex_transform,shadows_disabled;
// Fire, chips, ice and spines: solid faceted bodies in three flat tones, no alpha and no noise.
// kinds 0 fire, 1 painted body, 3 spine from a fixed foot, 4 burning spine, 5 spark, 6 ember rock, 7 rides a whirlwind, 8 coin, 9 plank
#include "res://pyre.gdshaderinc"
varying vec3 place;

void vertex(){
    vec3 at,speed;
    float t,u;
    bool on=live(MODEL_MATRIX,INSTANCE_CUSTOM,at,speed,t,u);
    float kind=INSTANCE_CUSTOM.z;
    float seed=INSTANCE_CUSTOM.y;
    float s0=MODEL_MATRIX[1].x,s1=MODEL_MATRIX[1].y,stretch=MODEL_MATRIX[2].z;
    float size=mix(s0,s1,1.-pow(1.-clamp(u,0.,1.),3.));
    vec3 v=VERTEX;
    vec3 n=NORMAL;
    if(kind<.5)size*=smoothstep(-.04,.10,u)*(1.-u*u*u);
    else if(kind<2.5||kind>5.5)size*=1.-smoothstep(.72,1.,u);
    else if(kind>4.5)size*=1.-u*u;
    bool spine=kind>2.5&&kind<4.5;
    if(kind>6.5&&kind<7.5){
        // Carried round a whirlwind: [0] is the foot of the funnel, the climb, the turn.
        float h=at.y*0.+MODEL_MATRIX[0].y*t;
        float wide=MODEL_MATRIX[0].x*(.55+.03*h*h+.10*h);
        float a=seed*6.28+MODEL_MATRIX[0].z*t;
        at=MODEL_MATRIX[3].xyz+vec3(cos(a)*wide+.23*h,h,sin(a)*wide-.28*h);
        speed=vec3(-sin(a),.25,cos(a));
        size*=smoothstep(0.,.1,u);
    }
    if(stretch>0.){
        vec3 along=normalize((spine?MODEL_MATRIX[0].xyz:speed)+vec3(0.,.0001,0.));
        vec3 side=normalize(cross(along,abs(along.y)>.9?vec3(1.,0.,0.):vec3(0.,1.,0.)));
        vec3 up=cross(side,along);
        float a=seed*6.28;
        mat2 r=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
        v.yz=r*v.yz;
        n.yz=r*n.yz;
        float grow=1.;
        if(spine){
            grow=kind<3.5?(1.-pow(1.-min(u/.14,1.),3.))*(1.-smoothstep(.80,1.,u)):1.-pow(1.-min(u/.22,1.),2.);
            if(kind>3.5)size*=1.-smoothstep(.2,1.,u);
            v.x+=.5;
        }
        vec3 w=vec3(v.x*stretch*grow,v.yz*size);
        v=along*w.x+up*w.y+side*w.z;
        n=normalize(along*n.x*size/max(stretch,.01)+up*n.y+side*n.z);
        if(spine)at=MODEL_MATRIX[3].xyz;
    }else{
        vec3 axis=normalize(vec3(sin(seed*91.),cos(seed*57.),sin(seed*33.+1.)));
        mat3 r=turn(axis,seed*40.+t*(kind<.5?1.6:5.+4.*fract(seed*7.)));
        if(kind>8.5)v=clamp(v*1.9,vec3(-1.),vec3(1.))*vec3(1.,.07,.17);
        else if(kind>7.5)v*=vec3(1.,.17,1.);
        v=r*v*size;
        n=r*n;
    }
    if(!on||size<.002)at=v=vec3(0.);
    face=n;
    paint=COLOR.rgb;
    state=vec4(u,kind,INSTANCE_CUSTOM.w,seed);
    tall=VERTEX.y;
    place=at+v;
    VERTEX=(VIEW_MATRIX*vec4(place,1.)).xyz;
}

void fragment(){
    vec3 n=normalize(face);
    if(state.y>7.5){
        // Squeezed bodies have new faces.
        n=normalize(cross(dFdx(place),dFdy(place)));
        if(dot(n,INV_VIEW_MATRIX[2].xyz)<0.)n=-n;
    }
    float sun=dot(n,normalize(vec3(-.5,.9,.35)));
    float tone=sun>.45?1.16:(sun>-.1?.86:.60);
    vec3 col;
    if(state.y<.5){
        // How hot this side still is, cut into flat steps. The top of a roll cools last.
        float heat=state.z-1.05*state.x+.24*sun+.09*sin(n.x*9.+state.w*40.);
        vec3 a=vec3(1.,.97,.74),b=vec3(1.,.80,.20),c=vec3(1.,.50,.08),d=vec3(.87,.27,.10),e=vec3(.50,.17,.13),f=vec3(.20,.16,.18);
        col=heat>.84?a:(heat>.62?b:(heat>.40?c:(heat>.18?d:(heat>.0?e:f))));
        if(paint.r<.999)col=mix(vec3(dot(col,vec3(.35,.5,.15))),vec3(1.),step(.84,heat)*.8)*mix(paint*1.5,vec3(1.),step(.84,heat));
        col=lin(col)*1.12;
    }else if(state.y<3.5){
        col=lin(paint*tone);
        col=mix(col,vec3(1.),step(.86,sun)*.25*state.z);
        col*=mix(1.,mix(.42,1.,clamp(state.z,0.,1.)),night);
    }else if(state.y<4.5){
        col=lin(mix(vec3(1.,.97,.80),paint,smoothstep(.05,.55,state.x)+.25*(1.-tone)))*1.2;
    }else if(state.y<5.5){
        col=lin(mix(vec3(1.,.96,.78),paint,smoothstep(0.,.7,state.x)))*1.25;
    }else if(state.y>7.5){
        col=lin(paint*tone)*mix(1.,mix(.45,1.,state.z),night);
        if(state.y<8.5)col=mix(col,vec3(1.,.97,.75),step(.80,sun)*.6);
    }else if(state.y>6.5){
        col=lin(paint*tone)*mix(1.,.5,night);
    }else{
        // A dark stone with fire in its cracks.
        float crack=step(.35,fract(n.x*3.1+n.z*2.3+state.w*9.));
        col=crack>.5?lin(paint*tone*.9):lin(vec3(1.,.55,.10))*(1.15-.5*state.x);
    }
    ALBEDO=col;
}
