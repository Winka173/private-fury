shader_type spatial;
render_mode unshaded,cull_disabled,skip_vertex_transform,shadows_disabled,depth_draw_never,blend_premul_alpha;
// Light without a body: a round one that faces the glass (0), a streak along its flight (1), a pool on the water (2), a star (3).
#include "res://pyre.gdshaderinc"

void vertex(){
    vec3 at,speed;
    float t,u;
    bool on=live(MODEL_MATRIX,INSTANCE_CUSTOM,at,speed,t,u);
    float kind=INSTANCE_CUSTOM.z;
    float size=mix(MODEL_MATRIX[1].x,MODEL_MATRIX[1].y,1.-pow(1.-clamp(u,0.,1.),3.));
    vec3 right=INV_VIEW_MATRIX[0].xyz,up=INV_VIEW_MATRIX[1].xyz,to=INV_VIEW_MATRIX[2].xyz;
    vec3 v;
    if(kind>.5&&kind<1.5){
        vec3 along=normalize(speed+vec3(0.,.0001,0.));
        vec3 side=normalize(cross(along,to));
        float len=MODEL_MATRIX[2].z*(.35+.65*min(1.,length(speed)*.12));
        v=along*(VERTEX.x-.42)*len+side*VERTEX.y*size;
    }else if(kind>1.5&&kind<2.5)v=vec3(VERTEX.x,0.,VERTEX.y)*size;
    else{
        float a=kind>2.5?INSTANCE_CUSTOM.y*6.28+t*.6:0.;
        vec2 q=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*VERTEX.xy;
        v=(right*q.x+up*q.y)*size;
    }
    if(!on)at=v=vec3(0.);
    paint=COLOR.rgb;
    face=vec3(UV*2.-1.,0.);
    state=vec4(u,kind,INSTANCE_CUSTOM.w,INSTANCE_CUSTOM.y);
    VERTEX=(VIEW_MATRIX*vec4(at+v,1.)).xyz;
}

void fragment(){
    vec2 q=face.xy;
    float r=length(q);
    float glow,core;
    if(state.y<.5||(state.y>1.5&&state.y<2.5)){
        glow=pow(max(0.,1.-r),2.);
        core=smoothstep(.34,.12,r);
        if(state.y>1.)core*=.15;
    }else if(state.y<1.5){
        // Bright head, tail that thins out to nothing.
        float head=q.x*.5+.5;
        float wide=mix(.06,.9,pow(head,1.6));
        float cut=abs(q.y)/wide;
        glow=max(0.,1.-cut)*pow(head,1.3)*smoothstep(1.,.90,head);
        core=smoothstep(.55,.15,cut)*pow(head,2.2)*smoothstep(1.,.90,head);
    }else{
        float arm=max(0.,1.-abs(q.x)*8.*(.2+abs(q.y)))*max(0.,1.-abs(q.y))+max(0.,1.-abs(q.y)*8.*(.2+abs(q.x)))*max(0.,1.-abs(q.x));
        glow=clamp(arm,0.,1.)*.9+.35*pow(max(0.,1.-r),3.);
        core=smoothstep(.16,.06,r)+.8*clamp(arm-.55,0.,1.);
    }
    float fade=state.z*(1.-smoothstep(.25,1.,state.x));
    vec3 col=lin(paint)*glow+vec3(1.,.98,.9)*clamp(core,0.,1.);
    ALBEDO=col*fade;
    ALPHA=clamp(glow*.55+core,0.,1.)*fade;
}
