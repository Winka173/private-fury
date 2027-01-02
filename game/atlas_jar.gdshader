shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
// The wall of the bottle on the chart: thin, clear in the middle and brighter where you look along it, with long soft lights
// and the shelf bent a little behind it. Built by tools/atlas_world.py pane.
#include "res://atlas_air.gdshaderinc"
#ifdef BEND
uniform sampler2D behind:hint_screen_texture,filter_linear,repeat_disable;
#endif
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    float up=COLOR.r;
    float along=COLOR.g;
    if(COLOR.b>.5){
        // A light that runs over the top of the bottle, from wall to wall
        float line=pow(max(0.,1.-abs(up*2.-1.)),2.2);
        float ends=smoothstep(.02,.20,along)*smoothstep(.98,.80,along);
        float some=.35+.65*smoothstep(.35,.75,.5+.5*sin(along*9.+clock*.25+wp.z));
        ALBEDO=vec3(.93,1.,.97);
        ALPHA=line*ends*some*.20;
    }else{
        vec3 n=normalize(cross(dFdx(wp),dFdy(wp)));
        vec3 eye=normalize(INV_VIEW_MATRIX[2].xyz);
        if(PROJECTION_MATRIX[3][3]<.5)eye=normalize(CAMERA_POSITION_WORLD-wp);
        float rim=pow(1.-abs(dot(n,eye)),2.4);
        float fade=smoothstep(1.,.55,up);
        // Long lights that taper and break off, one broad and one fine, and the glow that gathers in the foot
        float ripple=.018*sin(along*31.)+.012*sin(along*73.);
        float seg=along*7.+.2;
        float stroke=smoothstep(.02,.30,fract(seg))*smoothstep(.86,.50,fract(seg));
        float broad=smoothstep(.060*stroke+.001,.0,abs(up-.50-ripple))*stroke;
        float fine=smoothstep(.016,.004,abs(up-.62-ripple))*smoothstep(.1,.4,fract(seg+.35))*smoothstep(.95,.6,fract(seg+.35));
        float foot=smoothstep(.13,.0,up);
        float lip=smoothstep(.030,.010,abs(up-.055));
        vec3 col=mix(vec3(.38,.74,.70),vec3(.78,1.,.95),rim);
        float a=.07+.20*rim+.26*foot;
        #ifdef BEND
        vec2 push=vec2(n.x,-n.z)*.020*fade*(1.-foot);
        vec3 seen=textureLod(behind,clamp(SCREEN_UV+push,vec2(.002),vec2(.998)),0.).rgb;
        col=mix(seen,col,a/.9);
        a=.9*smoothstep(0.,.25,fade);
        #endif
        col+=vec3(1.,.97,.88)*(broad*.55+fine*.5+lip*.35);
        ALBEDO=col;
        ALPHA=clamp(a*fade+broad*.55+fine*.45+lip*.5,0.,1.);
    }
}
