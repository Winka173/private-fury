shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled;

// Optical depth, sunlight and hot filaments integrated through four noise volumes.
uniform sampler2D cloud:filter_linear_mipmap,repeat_disable;
uniform vec2 wind;
uniform float flashes;
uniform float detail;
uniform float night;
varying vec2 tile;
varying vec4 shade;
varying float layer;
varying float cooling;
varying float hit;

void vertex(){
    float angle=INSTANCE_CUSTOM.x;
    float t=INSTANCE_CUSTOM.y;
    bool muzzle=INSTANCE_CUSTOM.z==1.;
    hit=muzzle?0.:1.;
    layer=UV2.x;
    float j=UV2.y;
    float id=fract(INSTANCE_CUSTOM.w)*83.+j*49.3+layer*23.9;
    vec4 s=fract(sin(vec4(1.81,4.13,6.62,8.37)*id)*2398.6);
    tile=vec2(floor(s.x*2.),floor(s.z*2.));
    vec3 right=INV_VIEW_MATRIX[0].xyz;
    vec3 up=INV_VIEW_MATRIX[1].xyz;
    vec3 axis=vec3(cos(angle),0.,sin(angle));
    vec3 across=vec3(-axis.z,0.,axis.x);
    vec3 center=vec3(0.);
    vec3 shape=vec3(0.);
    vec3 color=vec3(1.,.42,.065);
    float opacity=1.;
    float width=0.;
    float spin=(s.w-.5)*1.42;
    float delay=j*(muzzle?.013:.067);
    float age=max(0.,t-delay);
    cooling=0.;
    if(layer<.5){
        // Turbulent smoke rolls out behind the flash and coasts down into the wind.
        float life=age/((muzzle?1.51:1.85)*(.74+.26*s.z));
        float push=1.-exp(-age*(muzzle?8.:5.));
        float travel=muzzle?.31+1.18*fract(j*2.45+.15):.1+.47*s.y;
        center=axis*(.065+travel*push);
        center+=across*(s.x-.5)*push*(.82+life);
        center.y=push*(.07+s.w*.27)+life*(.36+s.y*.5);
        center.xz+=wind*age*(.26+life*1.14);
        center+=across*(.16*sin(6.*age+id)*push);
        center.y+=.12*push*cos(age*5.+id);
        spin+=push*(s.z-.5)*1.83+life*(s.x-.5);
        width=(.19+.62*push+.91*life)*(.94+.53*s.y)*(muzzle?1.24:1.);
        float fade=smoothstep(.005,.092,age)*(1.-smoothstep(.17,1.,life));
        opacity=(muzzle?.60:.57)*fade;
        cooling=1.-smoothstep(.008,muzzle?.18:.52,t);
    }else if(layer<1.5){
        // Separate pockets of burning gas. Their hot centers disperse at different rates.
        float life=age/((muzzle?.215:.74)*(.76+.24*s.y));
        float push=1.-exp(-age*(muzzle?34.:14.));
        float radius=(.44+.56*push)*(.7+.34*s.x);
        float scatter=j*push;
        center=axis*(muzzle?.16+push*(.12+1.42*j):.066+scatter*.47);
        center+=across*(s.y-.5)*scatter*(muzzle?.56:1.28);
        center.y=push*(.04+scatter*(s.w-.5)*(muzzle?.58:1.18));
        if(!muzzle)center.y+=.18*life;
        spin+=life*(s.w-.5)*1.5;
        width=radius*(muzzle?1.12*(1.-.45*j):1.48);
        cooling=life;
        opacity=(1.-smoothstep(.27,1.,life))*(.25+.75*flashes)*(muzzle?1.:.96);
    }else if(layer<3.5){
        // A few isolated powder grains leave the gas cloud on ballistic paths.
        float life=t/(.14+.14*s.w);
        vec3 v=axis*(3.6+4.*s.x)+across*(s.z-.5)*5.+vec3(0.,(s.y-.3)*3.6,0.);
        center=v*((1.-exp(-3.*t))/3.);
        center.y-=4.9*t*t;
        vec3 line=normalize(v-vec3(0.,9.8*t,0.));
        vec3 side=normalize(cross(line,INV_VIEW_MATRIX[2].xyz)+.001*right);
        shape=line*VERTEX.x*(.065+.14*s.w)+.022*(side*VERTEX.y+cross(side,line)*VERTEX.z);
        color=vec3(1.44,1.17-.72*life,.51-.36*life);
        opacity=flashes*(1.-smoothstep(.3,1.,life));
    }else{
        float life=t/(muzzle?.155:.46);
        center=axis*(muzzle?.75:.075);
        // The muzzle throws a spear of light along the shot, a hit throws a round one.
        shape=muzzle?axis*VERTEX.x*3.5+(across*VERTEX.y+vec3(0.,VERTEX.y*.6,0.))*1.9:(right*VERTEX.x+up*VERTEX.y)*2.64;
        opacity=flashes*(1.-smoothstep(.16,1.,life));
        cooling=life;
    }
    if(t<delay || j>detail)opacity=0.;
    if(layer<1.5){
        vec2 q=mat2(vec2(cos(spin),sin(spin)),vec2(-sin(spin),cos(spin)))*VERTEX.xy;
        shape=width*(right*q.x+up*q.y);
    }
    shade=vec4(color,opacity);
    VERTEX=opacity>.002?center+shape:vec3(0.);
}

void fragment(){
    vec3 color=shade.rgb;
    float a=shade.a;
    if(layer<1.5){
        vec3 field=texture(cloud,(tile+UV)*.5).rgb;
        float edge=1.-smoothstep(.37,.495,length(UV-.5));
        if(layer<.5){
            vec3 smoke=mix(vec3(.35,.37,.4),vec3(.96,.94,.86),field.g);
            smoke*=1.-.34*night;
            smoke*=1.-hit*.58;
            color=smoke+vec3(.97,.41,.06)*field.b*cooling*flashes;
            a*=edge*field.r;
        }else{
            float fire=clamp(.76*field.r+.44*field.b-.48*cooling,0.,1.);
            color=mix(vec3(.7,.087,.009),vec3(1.25,.44,.026),smoothstep(.08,.48,fire));
            color=mix(color,vec3(1.52,1.27,.76),smoothstep(.52,1.,fire));
            a*=edge*smoothstep(.025,.92,field.r+.16*field.b-cooling*.24);
        }
    }else if(layer>3.5){
        float r=length(UV-.5);
        color=mix(vec3(1.,.31,.04),vec3(1.4,1.28,.92),1.-smoothstep(.0,.18,r+cooling*.09));
        a*=exp(-r*r*18.)*(1.-smoothstep(.32,.5,r));
    }
    ALBEDO=color;
    ALPHA=a;
}
