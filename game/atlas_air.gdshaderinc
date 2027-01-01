// Air, light and time shared by everything on the living chart.
uniform sampler2D tone:filter_linear,repeat_disable;
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float clock=0.;
uniform float focus=0.;
uniform float bolt=0.;
const float SPAN=414.;
vec3 tone_at(float d,float row){return textureLod(tone,vec2(d/SPAN,(row*4.+2.)/32.),0.).rgb;}
// Distance softens into the weather of the sea that lies ahead.
float haze_at(float d){return .80*smoothstep(24.,58.,d-focus);}
float cloud_shade(vec2 p){return smoothstep(.56,.74,textureLod(grain,p*.017+vec2(clock*.0042,clock*.0016),0.).g);}
vec3 show(vec3 c){return c;}
