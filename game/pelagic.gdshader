shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
#include "res://sea_tone.gdshaderinc"
uniform float clock;
uniform float darkness;
uniform int species;
uniform sampler2D sea:filter_linear_mipmap,repeat_enable;
varying vec3 xyz;
void vertex(){
    float phase=clock*4.3+MODEL_MATRIX[3].x*.97;
    if(species>=3){
        float glide=smoothstep(-.48,.47,sin(clock*1.24+MODEL_MATRIX[3].z*.21));
        float flap=sin(phase*1.94-abs(VERTEX.z)*.87);
        VERTEX.y+=(.09+flap*.58*glide)*abs(VERTEX.z);
        VERTEX.z*=1.-.13*glide*abs(flap);
        if(species==4)VERTEX.y=0.;
    }else if(species>=0){
        float tail=smoothstep(.02,1.32,-VERTEX.x);
        phase=clock*3.38+MODEL_MATRIX[3].z*.36;
        if(species==2)VERTEX.z+=tail*.236*sin(phase*2.2+VERTEX.x*2.48);
        else VERTEX.y+=tail*.23*sin(phase+VERTEX.x*2.);
    }
    xyz=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
    vec3 col=COLOR.rgb*(.63+.5*abs(dot(n,vec3(-.48,.65,.59))));
    vec3 a=texture(sea,xyz.xz*.115+vec2(clock*.021,clock*.009)).rgb;
    float submerged=1.-smoothstep(.065,.21,xyz.y+a.x*.075);
    col=mix(col,col*vec3(.46,.87,.88)+vec3(.018,.19,.2)+.14*a.b,submerged);
    ALBEDO=col*mix(vec3(1.),vec3(.22,.35,.61),darkness);
    // Nothing blue swims in lava: there they are cinder with a glowing back. Elsewhere they lean to the water.
    if(species<3)ALBEDO=mix(ALBEDO,mix(vec3(.10,.045,.04),sea_foam,smoothstep(.10,.55,dot(ALBEDO,vec3(.33)))*(sea_stain>.95?1.:.75)),sea_stain*(sea_stain>.95?.92:.45));
    ALPHA=mix(1.,species<0?.56:.57,submerged);
    if(species>=0 && species<3)ALPHA*=smoothstep(-.12,.015,MODEL_MATRIX[3].y);
    if(species==4){ALBEDO=vec3(.015,.063,.094);ALPHA=.34;}
    if(species==2)ALBEDO+=vec3(.13,.17,.069)*pow(max(0.,sin(clock*1.75+xyz.x*1.7+xyz.z*2.1)),7.);
}

