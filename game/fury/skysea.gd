extends RefCounted
# The Sky Sea: what drifts over it, its two rulers and the end of the story. kings.gd runs the fight and owns the
# shapes on the water (k); here are the questions these two ask, and everything seen of them besides their bodies.
#   Star Scorpion  pincers, darts of light from the tail, a constellation drawn round the ship
#   Star Eater     its own claws, mouth and eyes, and the shades of the rulers whose pieces it has swallowed.
#                  The first time it has no hull left the eclipse is full: one more act, and the ten pieces come back to the ship.
const GOLD=Color("ffd25e")
const DARK=Color("0b0620")
# One star piece of every ruler, in the order of kings.gd: its colour, and the shape its shade takes.
const PIECES=["ff5a4a","3fd0b0","a070ff","8fdcff","ff9a3c","7be08a","4ac8ff","e860e0","ff9fc8","ffd24a"]
const SHAPE=["tier_corsair_5","titan0","titan1","titan2","titan3","tier_ghost_5","titan4","titan5","titan7","titan6"]
const SHADE_LONG=[6.2,7.4,6.,8.6,6.8,6.2,6.,8.6,6.6,6.]
const LAST_HULL=.26
const FALL=6.6
# The shadow that drifts over the clouds
const SHADE=5.
const CRAWL=2.6
const SHADE_LIFE=13.
const GRACE=.6

func girth(g,e):return g.kings.girth(e)
func toward(g,e,ahead):return e.p.direction_to(g.kings.ahead(g,ahead)).angle()

# ---- the hazard: patches of eclipse. They cross the course slowly; sail round them.

func overcast(g):
    var r=g.r
    if not r.has("shades"):r.shades=[]
    var course=g.player.v.angle() if g.player.v.length()>1. else g.player.dir
    var side=1. if g.rng.randf()<.5 else -1.
    for i in (1 if r.stop%10<6 else 2):
        var from=g.player.p+Vector2.from_angle(course+side*(.55+1.1*i))*(19.+3.*i)
        var goal=g.player.p+g.player.v.limit_length(6.)*(2.2 if i==0 else 3.4)
        r.shades.append({"p":from,"v":from.direction_to(goal)*CRAWL,"born":r.time,"until":r.time+SHADE_LIFE,"in":0.,"seed":g.rng.randf()*TAU})
        side=-side
    if not r.has("shade_told"):
        r.shade_told=true
        g.say("Bóng tối trôi tới  ·  Vòng qua nó")

func shadows(g,dt):
    var r=g.r
    if not r.has("shades"):return
    if r.boss or r.has("fall"):
        for s in r.shades:s.until=minf(s.until,r.time+.8)
    for s in r.shades.duplicate():
        s.p+=s.v*dt
        if r.time>s.until:
            r.shades.erase(s)
            continue
        if r.time<s.born+1. or r.time>s.until-.6 or s.p.distance_to(g.player.p)>SHADE*.9 or g.buff("aloft"):
            s.in=maxf(0.,s.in-dt*2.)
            continue
        s.in+=dt
        if s.in<GRACE:continue
        s.in=GRACE-.8
        g.damage(9.)
        g.effect(g.player.p,"heal","Bóng tối")

# ---- marks on the water, called by feel.gd

func marks(g,feel):
    var r=g.r
    for s in r.get("shades",[]):
        var show=smoothstep(0.,1.,r.time-s.born)*smoothstep(0.,.8,s.until-r.time)
        feel.put(s.p,Vector2.from_angle(s.seed),Vector2.ONE*SHADE*2.75,Color(9.,0.,s.seed,show),DARK)
        feel.put(s.p,Vector2.from_angle(s.seed+1.3),Vector2.ONE*SHADE*2.35,Color(9.,0.,s.seed+2.,show),DARK)
        feel.put(s.p,Vector2.RIGHT,Vector2.ONE*SHADE*1.92,Color(0.,0.,0.,show*.9),feel.RED)
        # Which way it goes
        var axis=s.v.normalized()
        for k in 2:feel.put(s.p+axis*(SHADE+.9+.9*k),axis,Vector2.ONE*(1.5-.3*k),Color(10.,0.,0.,show*(.7-.25*k)),feel.RED)

# ---- Bọ Cạp Thiên Yết

# Both claws close from the sides: stay before the face, and be gone when they meet there.
func pincers(g,e,_dir):
    var k=g.kings
    var t=1.65*k.pace(g,e)
    var angle=toward(g,e,.4)
    for side in [-1.,1.]:k.fan(g,e.p,angle+side*.68,9.5+girth(g,e),.32,t,24)
    k.lane(g,e.p,angle,11.5+girth(g,e),1.2,t+1.45,26)
    k.hold_still(g,e,t+1.55)
    k.cast_at(g,e,g.r.time+t+1.39)
    k.later(e,g.r.time+t+1.65,func():k.open(g,e,2.2))
    return t+1.85

func sting(g,e):
    var body=g.views[e.id].deep if g.views.has(e.id) and g.views[e.id].has("deep") else {}
    if body.has("rig"):
        var tip=g.abyss.Rigged.spot(body,"Sting",Vector3(1.1,-.8,0.))
        return [Vector2(tip.x,tip.z),tip.y]
    return [e.p,4.*e.size]

# One light after another, each where the ship is about to be.
func darts(g,e,_dir):
    var k=g.kings
    var many=3+int(e.king.act>1)+int(e.king.act>2)
    var warn=1.25*k.pace(g,e)
    for i in many:
        k.later(e,g.r.time+.58*i,func():dart(g,e,k.ahead(g,.72),1.65,warn,GOLD))
    e.act={"breath":1.}
    e.act_until=g.r.time+.58*(many-1)+warn
    k.hold_still(g,e,.58*many+.6)
    return .58*many+warn

func dart(g,e,at,size,delay,tone):
    var from=sting(g,e)
    g.danger(at,size,delay,22)
    g.r.zones[-1].merge({"dart":true,"from":from[0],"high":from[1],"fly":.46,"tone":tone})

# Five stars round the ship and the lines between them: the middle and the points stay free.
func weave(g,e,_dir):
    var k=g.kings
    var t=1.7*k.pace(g,e)
    var base=g.rng.randf()*TAU
    pentagram(g,k.ahead(g,.45),base,t)
    k.hold_still(g,e,t)
    if e.king.act<3:
        k.later(e,g.r.time+t+.1,func():k.open(g,e,2.))
        return t+.6
    k.later(e,g.r.time+t+.25,func():
        e.cast47=g.r.time
        pentagram(g,k.ahead(g,.6),base+PI/5.,t*.92))
    k.later(e,g.r.time+t*1.92+.4,func():k.open(g,e,2.2))
    return t*1.92+.9

func pentagram(g,at,base,t):
    for i in 5:
        var a=at+Vector2.from_angle(base+i*TAU/5.)*7.4
        var b=at+Vector2.from_angle(base+(i+2)*TAU/5.)*7.4
        g.kings.lane(g,a,a.direction_to(b).angle(),a.distance_to(b),.62,t,22,{"link":true,"after":"bolt"})

func crown(g,e,dir):
    var k=g.kings
    k.ring(g,e.p,toward(g,e,1.)+g.rng.randf_range(.35,.6)*(1. if g.rng.randf()<.5 else -1.),.60,4.4,1.4*k.pace(g,e),24,GOLD)
    k.hold_still(g,e,1.6)
    k.later(e,g.r.time+2.7,func():darts(g,e,dir))
    return 2.7+.58*5+1.2

# ---- Kẻ Nuốt Sao

func rake(g,at,angle,t):
    var axis=Vector2.from_angle(angle)
    for i in [-1,0,1]:g.kings.lane(g,at-axis*10.+axis.orthogonal()*i*3.9,angle,20.,.9,t+.07*(i+1),24,{"claw":true})

func claws(g,e,dir):
    var k=g.kings
    var t=1.4*k.pace(g,e)
    rake(g,k.ahead(g,.45),dir.angle(),t)
    if e.king.act<2:
        k.later(e,g.r.time+t+.25,func():k.open(g,e,1.9))
        return t+.6
    k.later(e,g.r.time+t*.9,func():rake(g,k.ahead(g,.5),dir.angle()+PI*.5,t))
    k.cast_at(g,e,g.r.time+t*1.9-.1)
    k.later(e,g.r.time+t*1.9+.3,func():k.open(g,e,1.9))
    return t*1.9+.7

# The shade of a ruler charges down a lane and is right over the ship when it hurts.
func shade(g,who,at,angle,t,half=1.3):
    return g.kings.lane(g,at-Vector2.from_angle(angle)*11.,angle,22.,half,t,24,{"shade":who,"after":"shade"})

func hunt(g,e,dir):
    var k=g.kings
    var t=1.5*k.pace(g,e)
    var at=k.ahead(g,.65)
    for i in 2:shade(g,1,at,dir.angle()+[.62,-.62][i],t+.30*i,1.15)
    k.later(e,g.r.time+1.35,func():shade(g,5,k.ahead(g,.6),e.p.direction_to(g.player.p).angle()+.35,t))
    return t+1.9

func tide(g,e,dir):
    var k=g.kings
    k.tide_from(g,e.p,dir.angle(),1.85*k.pace(g,e))
    k.later(e,g.r.time+3.1,func():
        e.cast47=g.r.time
        k.trident(g,e,dir))
    return 5.6

func pyre(g,e,dir):
    var k=g.kings
    var now=g.r.time
    k.wings(g,e,dir)
    for s in g.r.sea.lanes:
        if s.born==now:s.shade=4
    k.later(e,now+3.9,func():k.spikes(g,e,e.p.direction_to(k.ahead(g,.5))))
    return 6.1

func deep(g,e,dir):
    var k=g.kings
    k.arms(g,e,dir)
    k.later(e,g.r.time+3.1,func():
        e.cast47=g.r.time
        k.stings(g,e,dir))
    return 7.

# The mouth in the chest opens and everything runs towards it, falling stars as well.
func swallow(g,e,_dir):
    var k=g.kings
    var span=3.4
    var f=k.field(g,e.p,13.5,"whirl",span,2.2 if e.king.act<3 else 2.5)
    f.owner=e.id
    g.danger(e.p,4.9+girth(g,e),span,38)
    g.r.zones[-1].big=true
    for i in 3:
        k.later(e,g.r.time+.35+.7*i,func():
            g.danger(k.ahead(g,.8),1.9,1.5,20)
            g.r.zones[-1].star=true)
    k.hold_still(g,e,span)
    e.act={"breath":1.}
    e.act_until=g.r.time+span-.25
    k.cast_at(g,e,g.r.time+span-.1)
    k.later(e,g.r.time+span,func():k.open(g,e,3.))
    return span+.3

# Its look burns a path that turns. Sail the way it turns, out of its reach.
func gaze(g,e,_dir):
    var k=g.kings
    var spin=1. if g.rng.randf()<.5 else -1.
    var many=6
    var t=1.45*k.pace(g,e)
    look(g,e,spin,t,many)
    var span=t+.30*many
    if e.king.act>3:
        k.later(e,g.r.time+span+.3,func():look(g,e,-spin,t,many))
        span=span*2.+.3
    k.hold_still(g,e,span)
    e.act={"breath":1.}
    e.act_until=g.r.time+span
    k.later(e,g.r.time+span+.2,func():k.open(g,e,2.3))
    return span+.5

func look(g,e,spin,t,many):
    var base=toward(g,e,.5)-spin*.95
    for i in many:g.kings.lane(g,e.p,base+spin*.24*i,20.,.95,t+.30*i,26,{"glare":true})

# Ten pieces come down one after another, each in the colour of its ruler.
func ten(g,e,_dir):
    var k=g.kings
    for i in 10:
        k.later(e,g.r.time+.46*i,func():
            g.danger(k.ahead(g,.66),1.75,1.35,24)
            g.r.zones[-1].merge({"dart":true,"from":e.p,"high":7.*e.size,"fly":.62,"tone":Color(PIECES[i])}))
    k.hold_still(g,e,4.6)
    e.act={"breath":1.}
    e.act_until=g.r.time+4.9
    return 6.2

# The whole court passes once more.
func parade(g,e,dir):
    var k=g.kings
    var t=1.4*k.pace(g,e)
    var who=[1,5,4,3,7]
    for i in who.size():
        k.later(e,g.r.time+.85*i,func():shade(g,who[i],k.ahead(g,.62),dir.angle()+[.5,-.75,1.25,-.25,.9][i],t,1.25))
    k.hold_still(g,e,3.)
    k.later(e,g.r.time+t+3.7,func():k.open(g,e,2.2))
    return t+4.

# ---- the acts of the Star Eater

func act(g,e,n):
    # Three pieces break out of the ring and fall back into the sea with a light of their own.
    for i in 3:
        g.signal_wave(e.p+Vector2.from_angle(i*TAU/3.)*2.,6.,PIECES[((n-2)*3+i)%10])
    g.say("Ba mảnh sao rơi khỏi vành" if e.zone==11 else "Trùm nổi giận")

# It has no hull left and is not done. Once.
func spared(g,e):
    if not e.boss or int(e.get("zone",-1))!=11 or e.get("last",false):return false
    var r=g.r
    var k=e.king if e.has("king") else null
    if k==null:return false
    e.last=true
    e.hp=ceili(e.max*LAST_HULL)
    e.sunk=0.
    e.rush=0.
    e.erase("shock_at")
    e.erase("aim_at")
    k.todo.clear()
    for key in ["move","charge_at"]:k.erase(key)
    k.act=4
    k.step=0
    k.next=r.time+5.6
    e.phase_at=r.time
    e.open_until=0.
    g.grant("boss_guard"+str(e.id),4.6)
    r.zones.clear()
    for key in g.kings.water(g):r.sea[key].clear()
    r.erase("way_out")
    r.eclipse=r.time
    r.pieces={"born":r.time+2.3,"next":r.time+6.2,"at":0,"shots":[]}
    e.act={"breath":1.,"rage":1.}
    e.act_until=r.time+4.4
    e.still_until=r.time+4.6
    g.signal_wave(e.p,13.,"ffe9b0")
    g.battery.wave(g,e.p,4.)
    g.powder.emit(g,"horn",e.p,-3.,.45,.6)
    g.feel.shake=maxf(g.feel.shake,.9)
    g.say("Nhật thực toàn phần")
    g.kings.later(e,r.time+2.5,func():g.say("Mười mảnh sao về với ta"))
    return true

func ruler(g):
    for e in g.enemies:
        if e.boss and e.hp>0 and int(e.get("zone",-1))==11:return e
    return null

func tick(g,dt):
    shadows(g,dt)
    var r=g.r
    if not r.has("pieces") or r.has("fall"):return
    var p=r.pieces
    var e=ruler(g)
    if e==null:return
    # The pieces fight on the ship's side now.
    if r.time>=p.next:
        p.next=r.time+.8
        p.shots.append({"k":p.at%10,"born":r.time,"from":spot_of(g,p.at%10)})
        p.at+=1
        g.powder.at(g,"metal",g.player.p,-9.,1.7)
    for s in p.shots.duplicate():
        if r.time<s.born+.6:continue
        p.shots.erase(s)
        g.hit(e,e.max*.0105)
        g.effect(e.p+Vector2.from_angle(s.k*2.1)*1.4,"burst")
        g.signal_wave(e.p,3.,PIECES[s.k])

# Where piece k is as it circles the ship: on the water, and its height.
func spot_of(g,k):
    var a=g.r.time*1.15+k*TAU/10.
    var at=g.player.p+Vector2.from_angle(a)*2.9
    return Vector3(at.x,1.7+.35*sin(a*2.+g.r.time),at.y)

func crest_of(g,e):
    # The middle of the eclipse behind its head.
    if g.views.has(e.id) and g.views[e.id].has("deep") and g.views[e.id].deep.has("rig"):return g.abyss.Rigged.spot(g.views[e.id].deep,"Ring")
    return Vector3(e.p.x,7.*e.size,e.p.y)

# ---- pictures

var coats={}
func glow(tone):
    var key=tone.to_html()
    if not coats.has(key):
        coats[key]=ShaderMaterial.new()
        coats[key].shader=preload("res://sky_glow.gdshader")
        coats[key].set_shader_parameter("tone",Vector3(tone.r,tone.g,tone.b))
    return coats[key]

func gloom(g,who):
    var key="shade%d"%who
    if not coats.has(key):
        var tone=Color(PIECES[[0,1,2,3,4,5,6,7,8,9][who]])
        coats[key]=ShaderMaterial.new()
        coats[key].shader=preload("res://sky_shade.gdshader")
        coats[key].set_shader_parameter("tone",Vector3(tone.r,tone.g,tone.b))
        coats[key].set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
    coats[key].set_shader_parameter("clock",g.clock)
    return coats[key]

func piece(g,key,model,at:Vector3,size,tone,spin=0.):
    var node=g.kings.stand(g,key,model,Vector2(at.x,at.z),size,at.y,spin)
    node.material_override=glow(tone)
    return node

# A bar of light between two points.
func bar(g,key,a:Vector3,b:Vector3,thick,tone):
    g.artillery.pyre.beam(a,b,thick*1.5+.05,tone,.34,-1. if not key.begins_with("crack") else 0.)

func draw(g):
    var r=g.r
    if g.mode in ["home","result"] or not r.has("fury"):return
    var n=0
    for s in r.get("sea",{"lanes":[]}).lanes:
        n+=1
        var axis=Vector2.from_angle(s.dir)
        var t=r.time-s.end
        if s.has("shade") and t>-.52 and t<.45:
            var who=s.shade
            var u=.5+t*1.08
            var node=g.kings.stand(g,"court%d_%d"%[n,who],SHAPE[who],s.p+axis*s.span*u,1.,-.1+(1.3 if who==4 else 0.),s.dir)
            var long=node.mesh.get_aabb().size.x
            node.scale=Vector3.ONE*SHADE_LONG[who]/long*smoothstep(-.52,-.34,t)*(1.-smoothstep(.30,.45,t))
            node.rotation.z=.10*sin(g.clock*9.)
            node.material_override=gloom(g,who)
            if int(g.clock*18.)!=int(s.get("foam",0.)*18.):
                s.foam=g.clock
                g.surface.stamp(s.p+axis*s.span*u,axis,2.6,1.8,2.,.9)
        elif s.has("link"):
            # Thin while it is drawn, star by star; as it strikes the whole figure burns.
            var drawn=clampf(inverse_lerp(s.born,s.born+.7,r.time),0.,1.)
            var hot=maxf(0.,1.-absf(t)/.28) if t>-.28 else 0.
            var a=g.to3(s.p,.55)
            bar(g,"link%d"%n,a,a.lerp(g.to3(s.p+axis*s.span,.55),maxf(.02,drawn)),(.10+.55*hot)*(1.-smoothstep(.2,.44,t)),Color("ffe9a8"))
            var node=piece(g,"knot%d"%n,"sky_mother",a,(.34+.3*hot)*(1.-smoothstep(.2,.44,t))+.001,Color("fff0c0"),0.)
            node.rotation=Vector3(0.,g.clock*.8,PI*.5)
        elif s.has("glare") and t>-.10 and t<.28:
            var e=ruler(g)
            var from=g.to3(s.p,5.*(e.size if e else 1.4))
            if e and g.views.has(e.id) and g.views[e.id].has("deep") and g.views[e.id].deep.has("rig"):from=g.abyss.Rigged.spot(g.views[e.id].deep,"Maw",Vector3(.3,0.,0.))
            # A hot wire inside a soft glow. Where it touches, the sea boils.
            var wide=maxf(0.,1.-absf(t-.06)/.24)*(.9+.1*sin(g.clock*60.))
            var hit=g.to3(s.p+axis*s.span,.1)
            var pyre=g.artillery.pyre
            pyre.beam(from,hit,1.9*wide+.05,Color(1.,.66,.26,.75),.05,2.5*wide+.05)
            pyre.beam(from,hit,.62*wide+.03,Color("ffe6a8"),.52,.9*wide+.03)
            pyre.light(from,4.2*wide+.2,.06,Color("ffd070"),1.,pyre.STAR)
            if g.clock>=s.get("boil",0.) or s.get("boil",0.)-g.clock>1.:
                s.boil=g.clock+.035
                for k in 3:
                    var at=g.to3(s.p+axis*s.span*lerpf(.22,1.,(k+randf())/3.),.1)
                    pyre.shows.steam(at,1)
                    pyre.light(at,2.4,.3,Color("ffb24a"),.7,pyre.POOL)
                    pyre.dart(at,pyre.way(1.5,pyre.r(3.,5.)),.06,.4,.5,pyre.SPARK,pyre.WARM,1.,-9.)
        elif s.has("claw") and t>-.12 and t<.30:
            # Three cuts that run across the water
            var u=smoothstep(-.12,.10,t)
            bar(g,"cut%d"%n,g.to3(s.p+axis*s.span*.1,.3),g.to3(s.p+axis*s.span*(.1+.85*u),.3),.62*(1.-smoothstep(.10,.30,t))+.02,Color("b48cff"))
    n=0
    for z in r.zones:
        if not z.has("dart"):continue
        n+=1
        var u=1.-(z.end-r.time)/z.fly
        if u<=0. or u>1.:continue
        var from=Vector3(z.from.x,z.high,z.from.y)
        var to=g.to3(z.p,.2)
        var at=from.lerp(to,u)+Vector3.UP*2.4*sin(PI*u)
        var node=piece(g,"dart%d"%n,"sky_dart",at,1.15,z.tone)
        var way=(to-from+Vector3.UP*2.4*PI*cos(PI*u)).normalized()
        node.basis=Basis(Quaternion(Vector3.RIGHT,way)).scaled_local(Vector3.ONE*1.25)
        g.artillery.pyre.shows.star(g,at,-way,.62,z.tone,n)
    for e in g.enemies:
        if e.boss and int(e.get("zone",-1))==11:taken(g,e)
    circling(g)

# It comes, and the ten pieces in the hold fly to it.
func taken(g,e):
    var t=g.r.time-g.r.get("boss_at",-99.)
    if t<.5 or t>3.4 or e.get("last",false):return
    var to=crest_of(g,e)
    for k in 10:
        var u=clampf((t-.6-.12*k)/1.3,0.,1.)
        if u<=0. or u>=1.:continue
        var a=g.to3(g.player.p,1.2)
        var at=a.lerp(to,u*u)+Vector3(0.,4.5*sin(PI*u),0.)+Vector3(cos(k*2.4),0.,sin(k*2.4))*2.2*sin(PI*u)
        piece(g,"lost%d"%k,"sky_shard",at,.95,Color(PIECES[k]),g.clock*6.+k)

func circling(g):
    var r=g.r
    if not r.has("pieces") or r.has("fall"):return
    var p=r.pieces
    var e=ruler(g)
    for k in 10:
        var u=smoothstep(0.,1.,(r.time-p.born-.11*k)/1.1)
        if u<=0.:continue
        var at=spot_of(g,k)
        if u<1. and e:at=crest_of(g,e).lerp(at,u)+Vector3.UP*3.*sin(PI*u)
        var away=p.shots.any(func(s):return s.k==k)
        if not away:piece(g,"own%d"%k,"sky_shard",at,.62,Color(PIECES[k]),g.clock*2.+k)
    for s in p.shots:
        if e==null:break
        var u=clampf((r.time-s.born)/.6,0.,1.)
        var to=g.to3(e.p,2.6*e.size)
        var at=s.from.lerp(to,u)+Vector3.UP*3.2*sin(PI*u)
        var node=piece(g,"own%d"%s.k,"sky_dart",at,1.,Color(PIECES[s.k]))
        node.basis=Basis(Quaternion(Vector3.RIGHT,(to-s.from+Vector3.UP*3.2*PI*cos(PI*u)).normalized()))

# The end: cracks of light, the pieces wind up over it, and the Mother Star goes home.
func draw_fall(g,f,t):
    if g.mode in ["result","victory"]:return
    var mid=g.to3(f.p,0.)
    var top=mid+Vector3.UP*6.4
    for k in 10:
        var u=smoothstep(0.,1.,(t-.5-.06*k)/2.3)
        if u>=1.:continue
        var a=t*(1.3+2.2*u)+k*TAU/10.
        var wide=lerpf(6.5,.2,u*u)
        var home=g.to3(g.player.p,1.6)
        var at=home.lerp(mid,smoothstep(0.,.35,u))+Vector3(cos(a)*wide*smoothstep(0.,.2,u),6.*u,sin(a)*wide*smoothstep(0.,.2,u))
        piece(g,"own%d"%k,"sky_shard",at,.75+.3*u,Color(PIECES[k]),g.clock*5.+k)
    if t>2.7:
        var born=smoothstep(2.7,3.5,t)
        var up=smoothstep(4.1,FALL,t)
        var size=(.25+1.05*born+.35*exp(-pow((t-3.3)*3.,2.)))*(1.-.55*up)
        g.artillery.pyre.shows.mother(g,top+Vector3.UP*(9.*up*up),size,born*(1.-.8*up),t*.35,mid)
        # When it has gone home, the sky lets a few go.
        if t>4.6 and g.clock>=f.get("shower",0.):
            f.shower=g.clock+.24
            var at=mid+Vector3(randf_range(-7.,7.),11.,randf_range(-9.,5.))
            var pyre=g.artillery.pyre
            pyre.light(at,.34,1.3,Color("fff0c0"),1.,pyre.STREAK,0.,Vector3(-2.6,-7.2,1.),2.6)
    # Light breaks out of the body
    for k in 7:
        var open=smoothstep(.2+.22*k,.9+.22*k,t)*(1.-smoothstep(3.1,3.7,t))
        if open<=0.:continue
        var a=k*2.4+.6
        bar(g,"crack%d"%k,mid+Vector3.UP*(1.4+.5*(k%4)),mid+Vector3(cos(a)*7.,3.5+1.1*(k%5),sin(a)*7.)*open,.34*open*(.8+.2*sin(t*23.+k)),Color(PIECES[k]).lerp(Color.WHITE,.45))
