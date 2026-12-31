shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never;
#include "res://sea_tone.gdshaderinc"
uniform sampler2D cloud:filter_linear_mipmap;
uniform vec2 air;
uniform float dark;
uniform float detail;
varying vec4 tint;
varying vec3 cell;
void vertex(){
    float id=UV2.y*67.3+INSTANCE_CUSTOM.y*17.21;
    vec4 s=fract(sin(vec4(7.31,13.97,3.91,8.73)*id)*2398.36);
    float t=max(.0,INSTANCE_CUSTOM.x-.13*s.w);
    float angle=6.283185*s.z;
    float slope=smoothstep(.0,1.2,INSTANCE_CUSTOM.z);
    vec3 axis=vec3(cos(angle),0.,sin(angle));
    vec3 right=INV_VIEW_MATRIX[0].xyz;
    vec3 up=INV_VIEW_MATRIX[1].xyz;
    float w=length(MODEL_MATRIX[1].xyz);
    vec3 velocity=axis*(.39+s.x*1.91)+vec3(1.47*(1.-slope),4.2+4.01*s.y+2.2*slope,0.);
    vec3 p=velocity*t-vec3(.0,8.2*t*t,.0);
    float alpha=smoothstep(.0,.09,t);
    vec3 q;
    cell=vec3(floor(s.xy*2.),UV2.x);
    if(UV2.x<.5){
        float f=clamp(t/1.39,0.,1.);
        float crest=clamp(t/(.77+.22*s.w),0.,1.);
        float h=4.*crest*(1.-crest);
        float y=(.13+.88*s.x);
        float lean=.18+1.08*(1.-slope);
        p=axis*((.11+.33*s.w+.56*crest)*(.31+h*.78));
        p+=vec3(.42*crest+lean*h*y,h*y*(1.52+1.42*slope),0.);
        if(UV2.y>.8)p=axis*(.31+.94*f)+vec3(f,.21+sin(f*2.9)*(.41+1.09*s.x),0.);
        vec3 jet=normalize(up+normalize(MODEL_MATRIX[0].xyz)*(.14+.47*(1.-slope)) +right*(s.z-.5)*.65);
        q=(right*VERTEX.x*(.38+.31*f)+jet*VERTEX.y)*(.55+s.y*.76+f*.67);
        if(UV2.y>.8)q=(right*VERTEX.x+up*VERTEX.y)*(.42+.73*f);
        alpha*=(UV2.y>.8?.17:.4)*smoothstep(.0,.13,t)*(1.-smoothstep(.48,1.15,t))*INSTANCE_CUSTOM.w;
    }else{
        vec3 tangent=normalize((MODEL_MATRIX*vec4(velocity-vec3(0.,16.4*t,0.),0.)).xyz);
        float bead=.012+.045*s.w;
        q=tangent*VERTEX.x*bead*(1.36+abs(velocity.y-16.4*t)*.53)+bead*(right*VERTEX.y+up*VERTEX.z);
        alpha*=smoothstep(.0,.21,p.y);
    }
    if(UV2.y>detail)alpha=0.;
    vec3 world=(MODEL_MATRIX*vec4(p,1.)).xyz+w*q;
    world.xz+=air*t*t*(UV2.x<.5?.92:.27);
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(world,1.);
    tint=vec4(vec3(.85,.97,1.)*(1.-dark*.81),alpha);
}
void fragment(){
    float a=tint.a;
    vec3 foam=vec3(1.);
    if(cell.z<.5){
        vec3 bubbles=texture(cloud,(cell.xy+UV)*.5).rgb;
        a*=smoothstep(.26,.91,bubbles.r)*(1.-smoothstep(.24,.495,length(UV-.5)));
        foam=mix(vec3(.36,.59,.72),vec3(1.22,1.17,1.16),smoothstep(.14,.76,bubbles.g));
    }
    ALBEDO=at_sea(tint.rgb*foam);
    ALPHA=a;
}
