extends RefCounted
# Weight and warning. Draws intent on the water before it hurts, and turns a
# collision into splinters, spray, sound, shake and heel. Holds no saved state.
const RED=Color("ff4a2e")
const COLD=Color("7fe6ff")
const GOLD=Color("ffd25e")
const MINT=Color("8dffc9")
const AMOUNT=150
const CODE="""
shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
uniform float clock=0.;
uniform float paper=0.;   // 1 on the Living Chart: light colours turn to ink there
varying vec4 data;
varying vec4 tone;
void vertex(){data=INSTANCE_CUSTOM;tone=COLOR;}
float speck(vec2 c){return fract(sin(dot(c,vec2(127.1,311.7)))*43758.5453);}
float grain(vec2 q){
    vec2 c=floor(q);
    vec2 f=fract(q);
    f=f*f*(3.-2.*f);
    return mix(mix(speck(c),speck(c+vec2(1.,0.)),f.x),mix(speck(c+vec2(0.,1.)),speck(c+vec2(1.,1.)),f.x),f.y);
}
float band(float x,float at,float w){return 1.-smoothstep(w*.5,w,abs(x-at));}
void fragment(){
    vec2 p=UV*2.-1.;
    float kind=data.x;
    float t=data.y;
    float a=0.;
    float hot=0.;
    float wet=0.;
    if(kind<.5){
        // Shell or tentacle: the inner disc reaches the rim at the moment of impact.
        float r=length(p);
        float dash=step(.36,fract(atan(p.y,p.x)*2.228+clock*.35));
        a=band(r,.94,.075)*(.55+.45*dash)+(1.-smoothstep(t*.9-.03,t*.9+.01,r))*(.20+.24*t);
        a+=band(r,t*.9,.05)*.55;
    }else if(kind<1.5){
        // Broadside: a fan that fills outward from the gun deck.
        float r=length(p);
        float edge=abs(atan(p.y,p.x));
        float fan=1.-smoothstep(data.z-.035,data.z,edge);
        a=fan*(1.-smoothstep(.55,1.,r))*smoothstep(.05,.14,r)*(.15+.32*(1.-smoothstep(t*1.1-.08,t*1.1,r)));
        a+=band(edge,data.z-.02,.022/max(r,.12)*.35)*(1.-smoothstep(.45,.95,r))*step(.1,r)*.7*step(edge,data.z+.06);
    }else if(kind<2.5){
        // Charge: arrows run down the lane the bow will take.
        float side=abs(p.y);
        float run=fract(UV.x*data.z-clock*2.6+side*.42);
        a=(1.-smoothstep(.86,.98,side))*(.13+.28*step(UV.x,t))*(1.-smoothstep(.82,1.,UV.x));
        a+=band(side,.9,.08)*.6*(1.-smoothstep(.8,1.,UV.x))+step(.62,run)*(1.-smoothstep(.7,.8,side))*.32*(1.-smoothstep(.75,1.,UV.x));
    }else if(kind<3.5){
        // A ring that turns: something open to be struck, or a thing worth having.
        float r=length(p);
        float turn=fract(atan(p.y,p.x)*.6366+clock*.55);
        a=band(r,.90-.05*sin(clock*6.),.06)*step(.28,turn)+band(r,.70,.03)*.45;
    }else if(kind>4.5&&kind<5.5){
        // A ring that runs outward with two openings. data.z half angle, tone.a thickness.
        float r=length(p);
        float turn=abs(atan(p.y,p.x));
        float hole=min(turn,3.14159-turn);
        float shut=smoothstep(data.z-.03,data.z+.03,hole);
        float edge=.955;
        a=(smoothstep(edge-tone.a*2.6,edge-tone.a*.3,r)*(1.-smoothstep(edge,edge+.03,r)))*shut*(.35+.5*t);
        a+=band(r,edge-tone.a*.4,tone.a*.5)*shut*.8;
        a+=(1.-smoothstep(.0,.05,abs(hole-data.z)*r))*smoothstep(.1,.3,r)*(1.-smoothstep(.8,.95,r))*.35*(1.-t);
    }else if(kind>5.5&&kind<6.5){
        // Foam foot of a wave. x runs with the wave, y along its crest.
        float ragged=.10*sin(p.y*9.+clock*2.1)+.07*sin(p.y*23.-clock*3.3)+.03*sin(p.y*51.+clock*5.);
        a=smoothstep(-1.,.35+ragged,p.x)*(1.-smoothstep(.38+ragged,.86+ragged,p.x))*.75;
        a*=1.-smoothstep(.9,1.,abs(p.y));
    }else if(kind>6.5&&kind<7.5){
        // Whirlpool.
        float r=length(p);
        float arm=fract(atan(p.y,p.x)*.4775+log(max(r,.02))*1.35+clock*.55);
        a=smoothstep(.55,.95,arm)*(1.-smoothstep(.95,1.,arm))*(1.-smoothstep(.6,1.,r))*.62;
        a+=(1.-smoothstep(.0,.34,r))*.42;
    }else if(kind>7.5&&kind<8.5){
        // Burning water.
        float r=length(p);
        // Flames that drift up the screen and tear at the rim.
        float n=grain(vec2(p.x*3.2+data.z*7.,p.y*2.4+clock*2.1))*.62+grain(vec2(p.x*7.+clock*.7,p.y*5.5+clock*4.2+data.z*3.))*.38;
        float body=1.-smoothstep(.42,.88,r+(n-.5)*.95);
        a=body*(.45+.5*smoothstep(.35,.6,n));
        hot=body*smoothstep(.46,.74,n)*(1.-smoothstep(.2,.8,r));
    }else if(kind>8.5&&kind<9.5){
        // Ink, fog and shadow: no edge, only depth.
        float r=length(p);
        float an=atan(p.y,p.x);
        float rag=.80+.09*sin(an*4.+clock*.7+data.z)+.06*sin(an*7.-clock*1.1);
        a=(1.-smoothstep(rag*.55,rag,r))*.80;
        a+=band(r,rag*.86,.10)*.34*(.5+.5*sin(an*2.+data.z+clock*.8));
    }else if(kind>9.5&&kind<10.5){
        // A chevron that points the way.
        float side=abs(p.y);
        float x=p.x+side*.85;
        a=(1.-smoothstep(.32,.38,abs(x-.1)))*(1.-smoothstep(.78,.84,side));
        a+=(1.-smoothstep(.10,.15,abs(x+.72)))*(1.-smoothstep(.62,.68,side))*.6;
    }else if(kind>12.5&&kind<13.5){
        // A pen line: runs along x as far as t, a little uneven, thin at both ends. data.z seed.
        float bend=p.y+.34*sin(UV.x*7.+data.z*9.)+.16*sin(UV.x*19.+data.z*5.);
        float press=.30+.10*sin(UV.x*13.+data.z*3.);
        a=(1.-smoothstep(press,press+.16,abs(bend)))*smoothstep(0.,.03,UV.x)*smoothstep(0.,.03,t-UV.x)*.95;
    }else if(kind>13.5&&kind<14.5){
        // Rubbed out: bare paper, with the streaks of the rubber. t how far along.
        float rag=grain(vec2(UV.x*data.z*2.2,p.y*7.));
        a=(1.-smoothstep(.80,.97,abs(p.y)+.20*(rag-.5)))*smoothstep(0.,.02,t-UV.x)*(.62+.30*grain(vec2(UV.x*data.z*.8,p.y*16.)));
        a*=smoothstep(0.,.03,UV.x);
    }else if(kind>14.5&&kind<15.5){
        // A strip marked off with a dashed line, as on a plan: what lies in it will go.
        float side=abs(p.y);
        float dash=step(.38,fract(UV.x*data.z-clock*.5));
        a=band(side,.93,.07)*dash*.9+step(side,.93)*.16*(1.-step(.5,fract((UV.x*data.z*2.1+p.y*1.1))))+step(side,.93)*step(UV.x,t)*.26;
        a*=smoothstep(0.,.02,UV.x)*(1.-smoothstep(.98,1.,UV.x));
    }else if(kind>15.5&&kind<16.5){
        // A circle drawn with dividers: t of it is there. data.z half the width of the band that is swept.
        float r=length(p);
        float turn=fract(atan(p.y,p.x)/6.28318+1.);
        float in_=step(abs(r-(1.-data.z)),data.z);
        a=band(r,1.-data.z,.018)*step(turn,t)*.95;
        a+=in_*.20+band(abs(r-(1.-data.z)),data.z*.96,.012)*.6*step(.4,fract(turn*48.));
    }else if(kind>16.5&&kind<17.5){
        // A blot: round arms of ink, still wet.
        float r=length(p);
        float an=atan(p.y,p.x);
        float rag=.70+.10*sin(an*5.+data.z*7.)+.08*sin(an*9.-data.z*3.)+.05*sin(an*17.+data.z);
        a=(1.-smoothstep(rag-.03,rag+.02,r/max(t,.05)))*.90;
        hot=0.;
        for(int i=0;i<5;i++){float w=float(i)*1.3+data.z*4.;a=max(a,(1.-smoothstep(.05,.075,length(p-vec2(cos(w),sin(w))*(.84+.06*sin(w*3.)))))*.9*step(.8,t));}
        wet=.16*smoothstep(.30,.0,length(p-vec2(-.22,-.26)));
    }else{
        a=0.;
    }
    vec3 hue=tone.rgb+wet*vec3(.7,.9,1.4);
    if(paper>.5 && (kind<12.5)){
        // White and pale marks would be lost on paper.
        float low=min(hue.r,min(hue.g,hue.b));
        hue=low>.68?vec3(.115,.170,.400):pow(hue,vec3(2.6))*vec3(.92,.58,.60);
    }
    ALBEDO=mix(hue,vec3(1.,.88,.42),hot);
    ALPHA=clamp(a,0.,.92)*data.w;
}
"""
var omen=preload("res://fury/omen.gd").new()   # everything that warns
var field
var node
var material
var used=0
var shake=0.
var beat=0.

func setup(g):
    var shader=Shader.new()
    shader.code=CODE
    material=ShaderMaterial.new()
    material.shader=shader
    material.render_priority=1
    var plane=PlaneMesh.new()
    plane.size=Vector2.ONE
    field=MultiMesh.new()
    field.transform_format=MultiMesh.TRANSFORM_3D
    field.use_colors=true
    field.use_custom_data=true
    field.mesh=plane
    field.instance_count=AMOUNT
    node=MultiMeshInstance3D.new()
    node.multimesh=field
    node.material_override=material
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    node.custom_aabb=AABB(Vector3(-65,-10,-65),Vector3(130,40,130))
    g.add_child(node)
    g.artillery.groups.append(node)

func put(p,axis,size,data,tone):
    if omen.take(self,p,axis,size,data,tone) or used>=AMOUNT:return
    var basis=Basis(Vector3(axis.x,0.,axis.y)*size.x,Vector3.UP,Vector3(-axis.y,0.,axis.x)*size.y)
    field.set_instance_transform(used,Transform3D(basis,Vector3(p.x,.10+.0004*used,p.y)))
    field.set_instance_custom_data(used,data)
    field.set_instance_color(used,tone)
    used+=1

func draw(g):
    if field==null:setup(g)
    g.surface.surf.draw(g)
    omen.begin(g,material.get_shader_parameter("paper"))
    used=0
    var r=g.r
    if g.mode in ["play","pause"] and r.has("fury"):
        material.set_shader_parameter("clock",g.clock)
        if r.has("surge"):
            # Flying Fish salvo: a broad ring of foam, then a thinner one behind it.
            for k in 2:
                var t=(r.time-r.surge[1]-.16*k)/.85
                if t<=0. or t>=1.:continue
                var reach=1.4+8.*(1.-pow(1.-t,2.2))
                put(r.surge[0],Vector2.RIGHT,Vector2.ONE*reach*2.1,Color(5.,1.,-1.,(1.-t*t)*(.85 if k==0 else .6)),Color(Color(r.surge[2] if r.surge.size()>2 else "e9fffb"),clampf((.62 if k==0 else .34)/reach,.03,.2)))
            if r.time>r.surge[1]+1.1:r.erase("surge")
        for f in r.get("blaze",[]):
            put(f[0],Vector2.RIGHT,Vector2.ONE*5.2,Color(9.,0.,f[3],.9*smoothstep(0.,.3,r.time-f[1])*smoothstep(0.,.9,f[2]-r.time)),Color("20130f"))
        # Every blast pushes a ring across the water. What falls in leaves its own foam: plunge.gd.
        for fx in g.effects:
            if fx.t<0. or fx.t>.7 or fx.has("look") or fx.kind not in ["blast","burst","wreck"]:continue
            if fx.p.distance_squared_to(g.player.p)>900.:continue
            var t=fx.t/.62
            if t>=1.:continue
            var reach=(4.8 if fx.kind=="wreck" else (3.5 if fx.kind=="blast" else 2.6))*(.25+.75*(1.-pow(1.-t,2.4)))
            put(fx.p,Vector2.RIGHT,Vector2.ONE*reach*2.1,Color(5.,1.,-1.,(1.-t)*.55),Color(Color("f2ffff"),clampf(.16/reach,.03,.22)))
        for z in r.zones:
            if z.radius<=0. or z.p.distance_squared_to(g.player.p)>700.:continue
            if not z.has("born"):z.born=r.time
            var t=clampf(inverse_lerp(z.born,z.end,r.time),0.,1.)
            put(z.p,Vector2.RIGHT,Vector2.ONE*z.radius*2.1,Color(0.,t,float(z.has("big")),minf(1.,(r.time-z.born)*6.)),COLD if z.ice else RED)
            if z.has("track"):put(z.p,Vector2.RIGHT,Vector2.ONE*z.radius*1.5,Color(9.,0.,z.born,.75*minf(1.,(r.time-z.born)*2.)),Color("06222e"))
        g.craft.marks(g,self)
        g.deeds.marks(g,self)
        g.foes.marks(g,self)
        g.arms.marks(g,self)
        g.siege.marks(g,self)
        g.kings.sky.marks(g,self)
        g.kings.jar.marks(g,self)
        g.kings.map.marks(g,self)
        g.sides.marks(g,self)
        sea(g)
        for e in g.enemies:
            if e.hp<=0 or e.has("fort") or e.p.distance_squared_to(g.player.p)>625.:continue
            if e.get("aim_at",0.)>r.time:
                var t=1.-(e.aim_at-r.time)/e.aim_for
                put(e.p,Vector2.from_angle(e.aim_dir),Vector2.ONE*24.,Color(1.,t,e.aim_wide,minf(1.,t*6.)),RED)
            if e.get("shock_at",INF)<INF:
                var t=clampf(1.-(e.shock_at-r.time)/e.get("shock_for",.8),0.,1.)
                var axis=Vector2.from_angle(e.strike_dir)
                var long=9.*e.get("rush_for",1.25)+2. if e.boss else 11.2
                put(e.p+axis*long*.5,axis,Vector2(long,e.size*(4.7 if e.boss and e.model.begins_with("beast") else 3.)),Color(2.,t,long*.45,minf(1.,t*5.)),RED)
            if e.get("open_until",0.)>r.time:
                put(e.p,Vector2.from_angle(e.dir),Vector2.ONE*e.size*(7.6+.5*sin(g.clock*7.)),Color(3.,0.,0.,1.),GOLD)
    if not used:field.set_instance_custom_data(0,Color(0.,0.,0.,0.))
    field.visible_instance_count=maxi(1,used)   # one, if only an unseen one: the shader is built before the first fight
    omen.finish()

# Everything the kings lay on the water.
func sea(g):
    var r=g.r
    if r.has("way_out"):
        var w=r.way_out
        if r.time>w.until:r.erase("way_out")
        else:
            var axis=Vector2.from_angle(w.dir)
            put(w.p+axis*w.span*.62,axis,Vector2(w.span*.95,2.6),Color(2.,1.,2.2,.62),MINT)
    if not r.has("sea"):return
    for f in r.sea.fields:
        if f.p.distance_squared_to(g.player.p)>700.:continue
        var fade=smoothstep(0.,.5,r.time-f.born)*smoothstep(0.,.6,f.until-r.time)
        match f.kind:
            "fire":put(f.p,Vector2.RIGHT,Vector2.ONE*f.radius*2.5,Color(9.,0.,f.seed,fade*.9),Color("20130f"))
            "ink":
                if r.zone==11:put(f.p,Vector2.from_angle(f.seed),Vector2.ONE*f.radius*2.3,Color(17.,smoothstep(0.,.35,r.time-f.born)*.9+.1,f.seed,smoothstep(0.,1.2,f.until-r.time)),Color("1c2a62"))
                else:put(f.p,Vector2.from_angle(f.seed),Vector2.ONE*f.radius*2.5,Color(9.,0.,f.seed,fade*.35),Color("2b1740"))
            "storm":put(f.p,Vector2.from_angle(g.clock*.2),Vector2.ONE*f.radius*2.5,Color(9.,0.,f.seed,fade*.8),Color("5468b8"))
    for s in r.sea.lanes:
        if omen.lane(g,self,s):continue
        if r.time>s.end:continue
        var t=clampf(inverse_lerp(s.born,s.end,r.time),0.,1.)
        var axis=Vector2.from_angle(s.dir)
        var tone=COLD if s.get("ice",false) else (Color("b58cff") if s.has("ghost") else RED)
        if s.has("wide"):put(s.p,axis,Vector2.ONE*s.span*2.,Color(1.,t,s.wide,minf(1.,t*6.)),tone)
        else:put(s.p+axis*s.span*.5,axis,Vector2(s.span,s.half*2.1),Color(2.,t,s.span*.42,minf(1.,t*5.)),tone)
    for s in r.sea.walls:
        var axis=Vector2.from_angle(s.dir)
        # The side on which kings.gd measures the gap.
        var side=-axis.orthogonal()
        var at=s.p+axis*maxf(0.,r.time-s.go)*s.speed
        var ready=clampf(inverse_lerp(s.born,s.go,r.time),0.,1.)
        var gone=smoothstep(0.,.5,s.until-r.time)
        for pair in [[-s.half,s.gap-s.open],[s.gap+s.open,s.half]]:
            var wide=pair[1]-pair[0]
            if wide<.3:continue
            put(at+side*(pair[0]+pair[1])*.5,axis,Vector2(3.4,wide),Color(6.,0.,0.,gone*(.4+.6*ready)),Color("f2ffff"))
            # The water it will cross, until it comes.
            if ready<1.:put(at+side*(pair[0]+pair[1])*.5+axis*8.,axis,Vector2(16.,wide),Color(2.,ready,5.,.62*minf(1.,ready*5.)),RED)
        put(at+side*s.gap+axis*7.,-axis,Vector2(14.,s.open*1.7),Color(2.,1.,5.,.8*gone),MINT)
    for s in r.sea.rings:
        if omen.ring(g,self,s):continue
        var wait=r.time<s.go
        var reach=.8+maxf(0.,r.time-s.go)*s.speed
        var gone=smoothstep(0.,.6,s.until-r.time)
        if wait:reach=4.6
        var t=clampf(inverse_lerp(s.born,s.go,r.time),0.,1.)
        var tone=Color(s.tone,clampf(.62/reach,.02,.3))
        put(s.p,Vector2.from_angle(s.dir),Vector2.ONE*reach*2.1,Color(5.,t if wait else 1.,s.open,gone*(.55 if wait else 1.)),tone)
        if wait:
            for k in [0.,PI]:
                var axis=Vector2.from_angle(s.dir+k)
                put(s.p+axis*6.6,axis,Vector2(7.,3.2),Color(2.,1.,2.6,.55*minf(1.,t*4.)),MINT)

# Two hulls meet. Force runs from 0 for a rub to about 1.6 for a full charge.
# The blow is felt at once; splinters, spray and noise wait for show_crashes, two a step,
# so a pile-up never lands on one frame.
var due=[]
func crash(g,ship,other,point,n,force,scrape=false):
    if point.distance_squared_to(g.player.p)>500.:return
    lean(g,ship,-n,force)
    lean(g,other,n,force)
    if ship.id==g.player.id or other.id==g.player.id:
        due.push_front([ship,other,point,n,force,scrape])
        shake=maxf(shake,(.10 if scrape else .22+.42*minf(1.4,force)))
        if g.ui.has_method("buzz"):g.ui.buzz(12 if scrape else int(22+30*minf(1.4,force)))
    elif due.size()<5:due.append([ship,other,point,n,force,scrape])

func show_crashes(g):
    for i in mini(2,due.size()):
        var c=due.pop_front()
        splinter(g,c[1],c[2],c[3],c[4],c[5])

func splinter(g,other,point,n,force,scrape):
    if scrape:
        g.effect(point,"hit")
        g.effects[-1].merge({"contact":true,"surface":g.battery.IRON,"axis":n.orthogonal(),"h":.62*other.size})
    else:
        g.effect(point,"splash")
        g.effects[-1].caliber=.8+.5*force
        g.battery.wave(g,point,.35*force)
        g.sea_detail.splinter(g,point,n,force)
    for side in [-1.,1.]:
        g.surface.stamp(point+n.orthogonal()*side*.7,n.orthogonal()*side,2.+1.6*force,1.1+force,2.,clampf(.4+.4*force,0.,.95))
    g.powder.at(g,"wood_big",point,-6. if scrape else 0.,.85+.2*randf())
    if scrape:g.powder.at(g,"scrape",point)
    else:
        g.powder.at(g,"ram",point,-4.+3.*force,1.1-.15*force)
        g.powder.emit(g,"snap",point,-10.,.8,.12)
        g.powder.at(g,"splash_big",point,-2.)
        if force>.8:g.powder.emit(g,"bass",point,-8.,.7,.2)

# Local roll and pitch from the push, damped like a hull in water.
func lean(g,ship,push,force):
    if ship.model.begins_with("beast"):return
    var local=push.rotated(-ship.dir)
    ship.jolt=[g.r.time,clampf(local.y*force*.30,-.34,.34),clampf(-local.x*force*.10,-.11,.11)]

func pose(g):
    for ship in g.enemies+[g.player]:
        if not ship.has("jolt") or not g.views.has(ship.id):continue
        var t=g.r.time-ship.jolt[0]
        if t<0. or t>2.4:
            ship.erase("jolt")
            continue
        var swing=sin(minf(t*9.,PI*.5))*cos(maxf(0.,t-.17)*4.4)*exp(-t*1.7)
        var node3=g.views[ship.id].node
        node3.rotation.x+=ship.jolt[1]*swing
        node3.rotation.z+=ship.jolt[2]*swing

func camera(g,dt):
    if shake<=.004:return
    shake*=exp(-dt*7.5)
    beat+=dt
    # The old desktop switch is off in this game; "less motion" in Settings is the one that counts.
    if g.ui.calm() or g.mode!="play":return
    g.cam.position+=g.cam.basis.x*sin(beat*61.)*shake*.55+g.cam.basis.y*sin(beat*47.+1.)*shake*.45
