extends RefCounted
# Sites belong to the voyage. Rendering only reads their state.
var nodes={}
const FLIGHT=1.17
const WARNING=1.21

func chart(g):
    var r=g.r
    var key=[r.n,r.layout,r.scale,r.turn,g.LIMIT]
    if key==r.get("coast_key",[]):return
    r.coast_key=key
    r.sites=[]
    if r.intro:return
    var ids=[]
    var outer=[]
    for i in g.islands.size():
        if g.islands[i][3] not in ["palm","arch"]:continue
        if i>=g.outer_start:outer.append(i)
        else:ids.append(i)
    ids.sort_custom(func(a,b):return center(g,a).length_squared()<center(g,b).length_squared())
    var inner=ids.size()
    ids.append_array(outer)
    for j in ids.size():
        var index=ids[j]
        var p=center(g,index)
        var kind=["yard","shrine","lava"][(j+r.n)%3]
        if j>=inner:
            var slot=j-inner
            if slot>=7:continue
            kind=["wall","shrine","yard","lava","wall","yard","shrine"][(slot+r.n)%7]
        elif (j==0 and r.n>=1) or (j==4 and r.zone>=2):kind="wall"
        elif j==4:continue
        var life=175+105*r.zone+12*(r.n%10)
        r.sites.append({"id":-100-index,"index":index,"p":p,"kind":kind,"dir":(-p).angle(),
            "size":g.r.scale,"hp":life,"max":life,"used":false,"next":r.time+4.,
            "warning":-1.,"fired":-10.,"broken":-10.,"hit_at":-10.,"aim":p,
            "v":Vector2.ZERO,"ice":0.,"large":g.islands[index][3]=="arch"})

func center(g,i):
    return Vector2(g.islands[i][0],g.islands[i][1])

func available(g,site):
    return site.kind=="wall" and site.hp>0 and g.r.block<3

func target(g,origin,reach):
    var selected=null
    for site in g.r.sites:
        if not available(g,site):continue
        var dist=site.p.distance_to(origin)
        if dist<reach:
            reach=dist
            selected=site
    return selected

func update(g,dt):
    var r=g.r
    if r.block>=3:return
    for site in r.sites:
        var distance=site.p.distance_to(g.player.p)
        if site.kind=="wall":
            if site.hp<=0:continue
            if site.warning<0.:
                var goal=site.p.direction_to(g.player.p+g.player.v*.53)
                site.dir=rotate_toward(site.dir,goal.angle(),dt*1.7)
                if distance<13.5 and r.time>=site.next and not r.boss and not g.buff("freeze"):
                    site.aim=g.constrain(g.player.p+g.player.v*.53,.35)
                    site.warning=r.time+WARNING
                    site.dir=site.p.direction_to(site.aim).angle()
            elif r.time>=site.warning:
                site.fired=r.time
                site.warning=-1.
                site.next=r.time+6.8
                var axis=Vector2.from_angle(site.dir)
                site.muzzle=site.p+axis*2.*site.size
                g.effect(site.muzzle,"gun")
                g.effects[-1].axis=axis
                g.effects[-1].h=site.size*3.26
                g.danger(site.aim,2.12,FLIGHT,24.+r.zone*3.)
                if g.sfx and distance<20.:g.sfx[12].play()
        elif site.kind=="lava":
            if distance<13. and r.time>=site.next:
                var foe=g.near(site.p,10.)
                if foe:
                    site.next=r.time+8.
                    site.fired=r.time
                    site.aim=foe.p+foe.v*.76
                    g.effect(site.p,"burst")
                    g.effects[-1].h=2.55*site.size
            if site.fired>=0. and r.time>=site.fired+FLIGHT:
                g.area(site.aim,3.7,72.*g.strength(),0)
                site.fired=-10.
        elif not site.used and distance<g.islands[site.index][2]+2.85:
            if site.kind=="yard":
                if g.player.hp>=g.player.max or r.pact==1:continue
                g.heal(ceili(g.player.max*.26))
                g.say("Xưởng tàu  •  Đã vá thân tàu")
            else:
                g.grant("shield",maxf(8.,r.timer.get("shield",0.)-r.time))
                g.say("Đền thủy tinh  •  Khiên 8 giây")
            site.used=true
            g.signal_wave(site.p,6.,"6effd8")
            if g.sfx.size()>11:g.sfx[10 if site.kind=="yard" else 11].play()

func damage(g,site,power,point,axis):
    if not available(g,site):return
    site.hp=maxi(0,site.hp-ceili(power))
    site.hit_at=g.r.time
    g.effect(point,"hit",str(ceili(power)))
    var fx=g.effects[-1]
    fx.h=2.33*site.size
    fx.contact=true
    fx.surface=3
    fx.axis=axis
    if site.hp>0:return
    site.broken=g.r.time
    site.warning=-1.
    var bonus=32+g.r.zone*6
    g.r.gold+=bonus
    g.gain_charge(18.)
    g.effect(site.p,"wreck")
    g.effects[-1].h=1.86*site.size
    g.effects[-1].t=-.18
    g.say("Phá hải pháo  •  +%d vàng"%bonus)
    if g.sfx.size()>7:g.sfx[7].play()
    g.drop(g.constrain(site.p+site.p.direction_to(g.player.p)*(g.islands[site.index][2]+1.28),.5),7)

func splash(g,point,radius,power):
    for site in g.r.sites:
        if available(g,site) and site.p.distance_to(point)<radius+1.45*site.size:
            damage(g,site,power,site.p,g.player.p.direction_to(site.p))

func build(g,index,item):
    var site=null
    for s in g.r.sites:
        if s.index==index:site=s
    if not site:
        # Each sea has its own six islands.
        var kind=item[3]+("ab"[(index/2)%2] if item[3]=="palm" else "")
        return g.prop("isle%d_%s"%[g.r.zone,kind],Vector2(item[0],item[1]),g.r.scale)
    var base=g.prop("coast34_base"+str(int(site.large)),site.p,site.size)
    var model=g.models.make("coast34_"+site.kind,1.,true)
    base.add_child(model)
    nodes[index]={"model":model}
    if site.kind=="wall":
        for part in ["gun","ruins"]:
            var piece=g.models.make("coast34_"+part)
            base.add_child(piece)
            nodes[index][part]=piece
        nodes[index].ruins.visible=false
    return base

func animate(g):
    for s in g.r.sites:
        if not nodes.has(s.index):continue
        var v=nodes[s.index]
        var mat=v.model.material_override
        mat.set_shader_parameter("night",g.tides.night)
        mat.set_shader_parameter("amber",g.tides.amber)
        if s.kind!="wall":
            mat.set_shader_parameter("flash",.23+.095*sin(g.clock*2.) if not s.used and s.kind=="shrine" else 0.)
            continue
        var dt=g.r.time-s.broken
        var fall=smoothstep(.11,1.64,dt) if s.hp<=0 else 0.
        v.ruins.visible=s.hp<=0
        v.model.visible=fall<1.
        v.gun.visible=fall<.86
        v.model.position.y=-fall*2.67
        v.model.rotation.z=fall*.58
        var kick=1.-smoothstep(0.,.46,g.r.time-s.fired)
        v.gun.position=g.to3(Vector2.from_angle(s.dir)*(-.39*kick),-fall*3.64)
        v.gun.rotation=Vector3(fall*1.74,-s.dir,fall*.87+.074*kick)
        var flash=1.-smoothstep(.0,.32,g.r.time-s.hit_at)
        mat.set_shader_parameter("flash",flash if g.d.flashes else 0.)

func particles(g,fx):
    if g.r.block>=3:return
    for s in g.r.sites:
        if s.p.distance_squared_to(g.player.p)>1050.:continue
        if s.kind=="lava":
            fx.fire.feed(700+s.id,g.to3(s.p,2.41*s.size),.93*s.size,.8)
        elif s.kind=="wall":
            if s.warning>=0. and s.hp>0:
                var mouth=s.p+Vector2.from_angle(s.dir)*2.*s.size
                var glow=1.-clampf((s.warning-g.r.time)/WARNING,0.,1.)
                fx.fire.feed(800+s.id,g.to3(mouth,3.26*s.size),(.19+.44*glow)*s.size,.6)
            if s.hp<=0 and g.r.time<s.broken+6.:
                fx.fire.feed(s.id,g.to3(s.p,.76*s.size),1.13,1.-smoothstep(3.,6.,g.r.time-s.broken))
            elif s.hp>0 and s.hp<s.max*.53:
                fx.fire.feed(s.id,g.to3(s.p,2.22*s.size),.86,.77)
        var t=(g.r.time-s.fired)/FLIGHT
        if t<0. or t>=1.:continue
        var start=s.get("muzzle",s.p)
        var y=(3.26 if s.kind=="wall" else 2.55)*s.size
        var pos=g.to3(start.lerp(s.aim,t),y*(1.-t)+4.2*sin(t*PI))
        var velocity=g.to3(s.aim-start,4.2*PI*cos(t*PI)-y)
        fx.ball_at(pos,velocity.normalized(),velocity.length(),Color("ff6725"),1.7)

