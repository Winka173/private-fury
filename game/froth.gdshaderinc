// The one foam of the game. It is born whole, then the bubbles in it open, it turns to lace and at last to loose flecks.
// how: how much foam lies here, 1 whole, 0 none. cells: round bubbles (channel b of atlas_noise). net: the seams between them (channel r).
float lace(float how,float cells,float net,float soft){
    float hold=clamp(.10+.78*cells-.20*net,0.,1.);
    return smoothstep(hold-soft,hold+soft,how*1.12)*smoothstep(.02,.10,how);
}
// Day white, evening gold, and by night no more than the moon gives.
vec3 froth_tone(float thick,float dark){
    return mix(vec3(.62,.86,.91),vec3(.97,1.,1.),thick)*mix(vec3(1.),vec3(.36,.45,.58),dark);
}
