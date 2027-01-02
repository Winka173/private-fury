extends RefCounted
# The Sea in a Bottle (stages 101 to 110): the glass all round, the bottle that is tipped and tapped, and its two rulers.
# kings.gd runs the fight and owns the shapes on the water (k); here are the questions these two ask and everything
# seen of them besides their bodies.
#   Model Ship   straight rows of shot, a net of thread, a turn on its stand, a squadron of copies
#   Collector    two hands from above: tweezers, a palm, a burning glass, pins, things dropped in, the bottle shaken.
#                The first time he has no strength left he puts the cork back in: one more act, and every hit cracks the glass.
const WARM=Color("ffd98a")
const FOAM=Color("e9fff6")
const THREAD=Color("ff6a5a")
const GLASS="res://bottle_glass.gdshader"
const LAST_HULL=.26
const FALL=6.6
# --- the sea that is tipped: how long it warns, how fast the crest comes, how long it drags
const WARN=2.3
const RUN=12.5
const DRAG=2.3
const PULL=3.3
const BOW=1.05          # the bow within this of the coming wave rides it
const BLOW=15.

func toward(g,e,ahead):return e.p.direction_to(g.kings.ahead(g,ahead)).angle()
func here(g):return int(g.r.get("zone",0))==10 and g.r.has("fury") and g.mode!="home"

# ---- the hazard. The water draws back, then a crest crosses the whole sea and everything afloat goes with it.
# Turn the bow to it and the ship rides over. Two causes, one answer: the bottle is tipped, or somebody taps on the glass.

func tip(g):
    var side=1. if g.rng.randf()<.5 else -1.
    surge(g,(0. if side>0. else PI)+g.rng.randf_range(-.55,.55),WARN,g.rng.randf()<.38)

func surge(g,angle,warn,tap):
    var r=g.r
    var axis=Vector2.from_angle(angle)
    r.tilt={"dir":angle,"born":r.time,"hit":r.time+warn,"until":r.time+warn+DRAG,"tap":tap,"from":(g.player.p+g.player.v*minf(1.2,warn*.5)).dot(axis),"seen":{}}
    for n in (2 if tap else 1):g.powder.emit(g,"wood" if tap else "groan",g.player.p,-2.,.42 if tap else .6,.17*n)
    if not r.has("tilt_told"):
        r.tilt_told=true
        g.say("Chai bị nghiêng  ·  Quay mũi vào sóng")

# Where the crest is, measured along its own way.
func crest(t,now):return t.from+(now-t.hit)*RUN
func facing(g,t):return absf(angle_difference(g.player.dir,t.dir+PI))<BOW

func swing(t,now):
    # How far the bottle leans, -1 to 1: out slowly, over at the blow, back with a shudder.
    if t.tap:return .20*sin((now-t.born)*26.)*exp(-(now-t.born)*3.)+.34*sin((now-t.hit)*17.)*exp(-absf(now-t.hit)*4.)*float(now>t.hit)
    return smoothstep(t.born,t.hit-.2,now)*(1.-smoothstep(t.hit+.5,t.until+.7,now))

func slosh(g,dt):
    var r=g.r
    if not r.has("tilt"):return
    var t=r.tilt
    if r.has("fall") or r.time>t.until+.8:
        r.erase("tilt")
        return
    var axis=Vector2.from_angle(t.dir)
    var lead=r.time-t.hit
    # Before the crest the water runs away towards it; after, everything is carried along.
    var flow=-.9*smoothstep(t.born+.4,t.hit-.5,r.time)*(1.-smoothstep(-.35,0.,lead))+PULL*smoothstep(-.15,.25,lead)*(1.-smoothstep(DRAG*.45,DRAG,lead))
    var at=crest(t,r.time)
    var free=g.buff("aloft")
    if not t.seen.has(0) and at>=g.player.p.dot(axis):
        t.seen[0]=facing(g,t)
        if t.seen[0]:
            g.effect(g.player.p,"heal","Cưỡi sóng!")
            g.feel.lean(g,g.player,axis,.9)
            g.powder.at(g,"splash_big",g.player.p,-3.)
        elif not free:
            g.damage(BLOW,g.player.p-axis,axis)
            g.effect(g.player.p,"splash")
            g.player.v+=axis*5.
            g.feel.lean(g,g.player,axis,1.5)
            g.feel.shake=maxf(g.feel.shake,.5)
            g.powder.at(g,"splash_big",g.player.p,2.)
    var mine=.30 if t.seen.get(0,facing(g,t)) else 1.
    if not free:g.player.p=g.navigate(g.player,g.player.p+axis*flow*mine*dt)
    for e in g.enemies:
        if e.hp<=0 or e.boss or e.has("fort"):continue
        e.p=g.navigate(e,e.p+axis*flow*dt)
        if not t.seen.has(e.id) and at>=e.p.dot(axis):
            t.seen[e.id]=true
            g.feel.lean(g,e,axis,1.3)
            if e.p.distance_squared_to(g.player.p)<300.:g.effect(e.p,"splash")
    for box in r.loot:box.p+=axis*flow*.9*dt
    for c in r.get("calls",[]):
        if c.get("act","")=="drift":c.p+=axis*flow*.7*dt
    for m in r.get("mines_laid",[]):m.p+=axis*flow*.8*dt
    if r.time>=t.get("foam",0.) and lead>-1.3:
        t.foam=r.time+.075
        var middle=axis*at+axis.orthogonal()*g.player.p.dot(axis.orthogonal())
        for i in range(-4,5):g.surface.stamp(middle+axis.orthogonal()*(i*2.9+randf_range(-1.3,1.3))+axis*randf_range(-.9,.5),axis.rotated(randf_range(-.5,.5)),randf_range(1.8,3.2),randf_range(2.2,3.4),2.,randf_range(.5,.95))

# The lens leans with the bottle. Called last, after everything else has moved it.
func roll(g,dt):
    var goal=0.
    if here(g) and g.r.has("tilt") and g.mode in ["play","pause"]:
        var t=g.r.tilt
        goal=swing(t,g.r.time)*(-signf(cos(t.dir)))*(.045 if g.ui.calm() else .125)
    lean=goal if g.mode in ["play","pause"] else 0.
    if g.mode in ["play","pause"]:g.cam.rotation.z=lean
    elif g.cam.rotation.z!=0. and g.mode in ["home","result"]:g.cam.rotation.z=0.
    glass(g,dt)
var lean=0.

# ---- marks on the water, called by feel.gd

func marks(g,feel):
    var r=g.r
    if r.has("tilt"):
        var t=r.tilt
        var axis=Vector2.from_angle(t.dir)
        var ready=clampf(inverse_lerp(t.born,t.hit,r.time),0.,1.)
        var gone=smoothstep(t.until,t.until-.8,r.time)
        var side=axis.orthogonal()
        var at=crest(t,r.time)
        var off=g.player.p.dot(side)
        if r.time<t.hit+1.6:
            # The line of the crest and the water it will cross.
            feel.put(axis*at+side*off,axis,Vector2(4.6,34.),Color(6.,0.,0.,gone*(.35+.65*ready)),FOAM)
            if not t.seen.has(0):
                var good=facing(g,t)
                feel.put(g.player.p,Vector2.from_angle(g.player.dir),Vector2.ONE*(5.4+.25*sin(g.clock*8.)),Color(3.,0.,0.,minf(1.,ready*5.)),feel.MINT if good else feel.RED)
                # Where to point the bow
                for k in 3:feel.put(g.player.p-axis*(3.3+1.35*k),-axis,Vector2.ONE*(1.75-.22*k),Color(10.,0.,0.,minf(1.,ready*5.)*(1.-.22*k)*(.7+.3*sin(g.clock*9.-k))),feel.MINT)
        # Streaks show which way the water runs: back first, then over.
        var way=-1. if r.time<t.hit-.2 else 1.
        for i in 11:
            var dice=fposmod(i*.618+.13,1.)
            var run=fposmod(dice*7.+g.clock*(.5 if way<0. else 1.35),1.)
            var p=g.player.p+axis*way*(run*18.-9.)+side*(i-5)*2.7
            feel.put(p,axis*way,Vector2(4.6,1.1),Color(11.,0.,dice,sin(PI*run)*gone*.8*minf(1.,ready*3.)),FOAM)
    if r.has("beam"):
        var b=r.beam
        var hot=smoothstep(b.go-.25,b.go,r.time)*smoothstep(b.until,b.until-.25,r.time)
        var t=clampf(inverse_lerp(b.born,b.go,r.time),0.,1.)
        feel.put(b.p,Vector2.RIGHT,Vector2.ONE*b.radius*2.15,Color(0.,t,0.,minf(1.,t*5.)*smoothstep(b.until,b.until-.25,r.time)),feel.RED)
        feel.put(b.p,Vector2.RIGHT,Vector2.ONE*b.radius*2.,Color(8.,0.,3.,hot),Color("ffb23c"))

# ---- Con Tàu Mô Hình

# One side speaks, every ball in its own lane, all the same distance apart. The second time the rows have moved over by half.
func rows(g,e,_dir):
    var k=g.kings
    var t=1.45*k.pace(g,e)
    var many=5
    var step=4.1
    var angle=toward(g,e,.5)
    salvo_rows(g,e,angle,t,many,step,g.rng.randf_range(-.25,.25))
    if e.king.act<2:
        k.later(e,g.r.time+t+.25,func():k.open(g,e,1.9))
        return t+.6
    k.later(e,g.r.time+t+.35,func():
        e.cast47=g.r.time
        salvo_rows(g,e,toward(g,e,.5),t*.92,many,step,.5))
    k.later(e,g.r.time+t*1.92+.6,func():k.open(g,e,2.))
    return t*1.92+1.

func salvo_rows(g,e,angle,t,many,step,shift):
    var axis=Vector2.from_angle(angle)
    var at=g.kings.ahead(g,.35)
    for i in many:
        var off=(i-(many-1)*.5+shift)*step
        g.kings.lane(g,at-axis*minf(12.,at.distance_to(e.p))+axis.orthogonal()*off,angle,23.,.92,t,22,{"row":true})
    g.kings.later(e,g.r.time+t-.28,func():
        for i in many:
            g.effect(e.p+Vector2.from_angle(e.dir)*(i-(many-1)*.5)*.9*e.size+axis*e.size,"gun")
            g.effects[-1].merge({"axis":axis,"enemy":true,"pitch":1.15}))

# Thread shot across the water, pulled tight at the end. The meshes of the net are free.
func threads(g,e,_dir):
    var k=g.kings
    var t=1.65*k.pace(g,e)
    var base=g.player.dir+.4
    var at=k.ahead(g,.5)
    var many=3 if e.king.act<3 else 4
    for n in 2:
        var angle=base+n*PI*.5
        var axis=Vector2.from_angle(angle)
        for i in many:k.lane(g,at-axis*10.5+axis.orthogonal()*(i-(many-1)*.5)*5.,angle,21.,.58,t+.34*n+.07*i,22,{"thread":true,"after":"thread"})
    k.hold_still(g,e,t)
    k.later(e,g.r.time+t+.8,func():k.open(g,e,2.1))
    return t+1.2

# It turns on the stand nobody sees, and the water leaves it in rings.
func pirouette(g,e,_dir):
    var k=g.kings
    var t=1.35*k.pace(g,e)
    var base=toward(g,e,1.)+g.rng.randf_range(.35,.6)*(1. if g.rng.randf()<.5 else -1.)
    k.ring(g,e.p,base,.60,4.5,t,24,WARM)
    if e.king.act>2:k.ring(g,e.p,base+.5,.60,4.5,t+1.55,24,WARM)
    var span=t+(.4 if e.king.act<3 else 1.9)
    k.hold_still(g,e,span)
    e.spin={"from":g.r.time,"until":g.r.time+span}
    k.later(e,g.r.time+span+.2,func():k.open(g,e,2.1))
    return span+.6

# Its copies cross in perfect order. There is always room for one ship between two of them.
func squadron(g,e,dir):
    var k=g.kings
    var t=1.5*k.pace(g,e)
    for n in 2:
        k.later(e,g.r.time+1.55*n,func():
            e.cast47=g.r.time
            var angle=dir.angle()+[.45,-.85][n]
            var axis=Vector2.from_angle(angle)
            var at=k.ahead(g,.55)
            for i in 4:k.lane(g,at-axis*11.+axis.orthogonal()*(i-1.5)*4.4,angle,22.,1.,t+.10*i,22,{"toy":true}))
    k.hold_still(g,e,3.)
    return t+2.5

# ---- Nhà Sưu Tầm

func strike_of(g,z,kind,up=0.):
    if not g.r.has("errands"):g.r.errands=[]
    g.r.errands.append({"kind":kind,"z":z,"end":z.end,"born":g.r.time,"up":up})

func send_hand(g,e,side,seconds):
    e.away=e.get("away",[0.,0.])
    e.away[side]=maxf(e.away[side],g.r.time+seconds)

# The tweezers hang over the ship, then close. Keep moving.
func pinch(g,e,_dir):
    var k=g.kings
    var many=[2,3,4,3][e.king.act-1]
    var t=1.75*k.pace(g,e)
    for i in many:
        k.later(e,g.r.time+1.15*i,func():
            g.danger(k.ahead(g,.3),2.,t,22)
            var z=g.r.zones[-1]
            z.merge({"lock":g.r.time+t-.85,"hunt":true})
            strike_of(g,z,"jar_pinch"))
    send_hand(g,e,1,1.15*many+t)
    k.later(e,g.r.time+1.15*(many-1)+t+.2,func():k.open(g,e,2.2))
    return 1.15*(many-1)+t+.6

# A palm comes down flat. Leave its shadow, then find the gap in the ring it throws up.
func press(g,e,_dir):
    var k=g.kings
    var t=1.8*k.pace(g,e)
    var at=k.ahead(g,.45)
    g.danger(at,3.9,t,34)
    var z=g.r.zones[-1]
    z.big=true
    strike_of(g,z,"jar_palm")
    k.ring(g,at,g.player.dir+g.rng.randf_range(-.5,.5),.62,4.9,t+.08,22,FOAM)
    send_hand(g,e,0,t+.5)
    k.hold_still(g,e,t)
    k.later(e,g.r.time+t+.6,func():k.open(g,e,2.3))
    return t+1.2

# The magnifying glass: a spot of candle light that burns and follows, slower than a ship with wind in her sails.
func scorch(g,e,_dir):
    var k=g.kings
    var go=1.35*k.pace(g,e)
    var span=[4.6,5.4,6.2,6.][e.king.act-1]
    g.r.beam={"p":k.ahead(g,.9)+Vector2.from_angle(g.player.dir+PI)*3.2,"radius":1.75,"born":g.r.time,"go":g.r.time+go,"until":g.r.time+go+span,"pace":3.3+.25*e.king.act,"next":0.,"mark":g.r.time+go}
    send_hand(g,e,1,go+span+.4)
    k.later(e,g.r.time+go+span+.2,func():k.open(g,e,2.4))
    return go+span+.6

func burning(g,dt):
    var r=g.r
    if not r.has("beam"):return
    var b=r.beam
    if r.time>b.until or r.has("fall"):
        r.erase("beam")
        return
    b.p=b.p.move_toward(g.player.p,(b.pace if r.time>b.go else 1.6)*dt)
    if r.time<b.go:return
    if r.time>=b.mark:
        b.mark=r.time+.55
        g.kings.field(g,b.p,1.05,"fire",1.7,8.)
        g.effect(b.p,"hit")
    if b.p.distance_to(g.player.p)<b.radius and r.time>=b.next:
        b.next=r.time+.7
        g.damage(13.)
        g.effect(g.player.p,"burst")

const THINGS=["jar_coin","jar_button","jar_die","jar_coin","jar_cork","jar_button"]
# Out of a pocket: whatever he has too much of.
func clutter(g,e,_dir):
    var k=g.kings
    var t=1.55*k.pace(g,e)
    var course=Vector2.from_angle(g.player.v.angle() if g.player.v.length()>1. else g.player.dir)
    var many=[5,6,8,8][e.king.act-1]
    for i in many:
        k.later(e,g.r.time+.26*i,func():
            var aim=k.ahead(g,.75) if i%2==0 else k.ahead(g,.7)+course*[0.,3.,0.,-1.5,0.,5.,0.,2.][i]+course.orthogonal()*[0.,4.,0.,-4.,0.,-2.5,0.,5.5][i]
            g.danger(aim,1.8,t,23)
            g.r.zones[-1].merge({"thing":THINGS[i%THINGS.size()],"fly":1.05})
            keep_thing(g,g.r.zones[-1]))
    send_hand(g,e,0,1.)
    return .26*many+t+.5

func keep_thing(g,z):
    if not g.r.has("dropped"):g.r.dropped=[]
    g.r.dropped.append({"z":z,"end":z.end,"fly":z.fly,"what":z.thing,"turn":g.rng.randf()*TAU})

# Pins stand round the ship like round a beetle. One is missing.
func pins(g,e,_dir):
    var k=g.kings
    var at=k.ahead(g,.45)
    var from=g.r.zones.size()
    k.circle(g,at,4.5,9,1.5,1.75*k.pace(g,e),.07,24,{"pin":true})
    for i in range(from,g.r.zones.size()):
        g.r.zones[i].thing="jar_pin"
        g.r.zones[i].fly=.5
        keep_thing(g,g.r.zones[i])
    g.danger(at,2.6,3.,27)
    strike_of(g,g.r.zones[-1],"jar_pinch")
    send_hand(g,e,1,3.2)
    k.hold_still(g,e,2.)
    k.later(e,g.r.time+3.3,func():k.open(g,e,2.1))
    return 3.6

# He shakes the bottle: one wave after another, each from another side.
func shake(g,e,_dir):
    var k=g.kings
    var side=1. if g.rng.randf()<.5 else -1.
    var many=3
    for i in many:
        k.later(e,g.r.time+3.05*i,func():
            e.cast47=g.r.time
            surge(g,(0. if side*(1. if i%2==0 else -1.)>0. else PI)+[.3,-.35,.15][i],1.9,false))
    e.act={"breath":1.}
    e.act_until=g.r.time+3.05*many-.6
    k.hold_still(g,e,3.05*many)
    return 3.05*many+.3

# Both palms push a wall of water. The way out lies between them.
func sweep(g,e,dir):
    var k=g.kings
    var w=k.tide_from(g,e.p,dir.angle(),1.85*k.pace(g,e))
    w.palms=true
    send_hand(g,e,0,4.6)
    send_hand(g,e,1,4.6)
    k.later(e,g.r.time+4.4,func():k.open(g,e,2.1))
    return 4.8

# Two hands close on the ship from left and right. Sail out towards the top or the bottom.
func clap(g,e,_dir):
    var k=g.kings
    var many=2 if e.king.act>3 else 1
    var t=1.75*k.pace(g,e)
    for i in many:
        k.later(e,g.r.time+2.15*i,func():
            e.cast47=g.r.time
            var at=k.ahead(g,.40)
            k.lane(g,at-Vector2(11.,0.),0.,22.,2.7,t,30,{"clap":true,"after":"clap"}))
    send_hand(g,e,0,2.15*many+.2)
    send_hand(g,e,1,2.15*many+.2)
    k.later(e,g.r.time+2.15*(many-1)+t+.4,func():k.open(g,e,2.4))
    return 2.15*(many-1)+t+.9

# ---- the acts

func act(g,e,n):
    if int(e.zone)==12:
        g.say("Nước sơn nứt ra rồi" if n==2 else "Nó gọi cả hạm đội tí hon")
        return
    g.say("Ông lão cúi sát mặt kính" if n==2 else "Ông lão cầm chai lên lắc")

# He has no strength left and is not done. Once.
func spared(g,e):
    if not e.boss or int(e.get("zone",-1))!=13 or e.get("last",false) or not e.has("king"):return false
    var r=g.r
    var k=e.king
    e.last=true
    e.hp=ceili(e.max*LAST_HULL)
    e.rush=0.
    for key in ["shock_at","aim_at"]:e.erase(key)
    k.todo.clear()
    for key in ["move","charge_at"]:k.erase(key)
    k.act=4
    k.step=0
    k.next=r.time+5.2
    e.phase_at=r.time
    e.open_until=0.
    g.grant("boss_guard"+str(e.id),4.2)
    r.zones.clear()
    for key in g.kings.water(g):r.sea[key].clear()
    for key in ["way_out","tilt","beam","errands","dropped"]:r.erase(key)
    r.corked=r.time
    e.away=[r.time+3.4,r.time+3.4]
    e.still_until=r.time+4.4
    g.signal_wave(e.p,13.,"ffe9b0")
    g.battery.wave(g,e.p,4.)
    g.powder.emit(g,"horn",e.p,-3.,.42,.6)
    g.feel.shake=maxf(g.feel.shake,.9)
    g.say("Ông lão đóng nút chai lại")
    g.kings.later(e,r.time+2.7,func():
        g.say("Kính nứt rồi  ·  Bắn tiếp")
        g.powder.at(g,"snap",g.player.p,4.,.5)
        g.feel.shake=maxf(g.feel.shake,.5))
    return true

func ruler(g,zone):
    for e in g.enemies:
        if e.boss and e.hp>0 and int(e.get("zone",-1))==zone:return e
    return null

func cracked(g):
    var r=g.r
    if r.has("fall") and r.fall.zone==13:return 1.+smoothstep(.0,1.5,r.time-r.fall.born)
    if not r.has("corked"):return 0.
    var e=ruler(g,13)
    return smoothstep(2.6,3.,r.time-r.corked)*(.20+.80*(1.-float(e.hp)/(e.max*LAST_HULL) if e else 1.))

# The evening in the study; darker while the cork is in, bright when the glass is gone.
func dusk(g,night):
    var r=g.r
    if r.has("corked"):night=lerpf(night,.80,smoothstep(.3,1.8,r.time-r.corked))
    if r.has("fall") and r.fall.zone==13:night*=1.-smoothstep(1.4,2.6,r.time-r.fall.born)
    return night

func tick(g,dt):
    if not here(g):return
    slosh(g,dt)
    burning(g,dt)
    var r=g.r
    for z in r.zones:
        if z.has("hunt") and r.time<z.lock:z.p=z.p.move_toward(g.player.p+g.player.v*.28,dt*7.5)
        if (z.has("thing") or z.has("hunt")) and z.end-r.time<.06 and not z.has("lit"):
            z.lit=true
            g.signal_wave(z.p,z.radius*1.6,"e9fff6")
            g.feel.shake=maxf(g.feel.shake,.2)
            g.powder.at(g,"splash_big",z.p,-5.)
    if r.get("crack_step",0)<int(cracked(g)*8.) and not r.has("fall"):
        r.crack_step=int(cracked(g)*8.)
        g.powder.at(g,"snap",g.player.p,2.,.55+.08*r.crack_step)

# Before ordinary steering: he faces the reader whatever he does, and a ship on her stand turns.
func posture(g,e,dt):
    match int(e.get("zone",-1)):
        13:e.dir=PI*.5
        12:
            if e.has("spin"):
                if g.r.time<e.spin.until:e.dir=wrapf(e.dir+dt*5.2,-PI,PI)
                else:e.erase("spin")

# ---- pictures

var coats={}
var lens=preload("res://fury/lens.gd").new()
func skin_of(g):
    if not coats.has("hand"):
        # The hands pass before the glass, so they are drawn after it.
        var code=preload("res://rigged.gdshader").code.replace("cull_disabled;","cull_disabled,depth_draw_always;").replace("    ALBEDO=col;","    ALBEDO=col;\n    ALPHA=1.;")
        var shader=Shader.new()
        shader.code=code.replace("shader_type spatial;","shader_type spatial;\n#define COLLECTOR")
        coats.shader=shader
        coats.hand=ShaderMaterial.new()
        coats.hand.shader=shader
        coats.hand.render_priority=30
        coats.hand.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
        coats.hand.set_shader_parameter("seam",Vector3(1.,.8,.5))
        coats.hand.set_shader_parameter("aura",Vector3(.62,.80,.74))
    coats.hand.set_shader_parameter("clock",g.clock)
    coats.hand.set_shader_parameter("night",g.tides.night*.8)
    return coats.hand

# The body of the Collector is drawn over the glass as well.
func dress(g,body):
    if body.get("over",false):return
    body.over=true
    skin_of(g)
    for mat in body.coats:
        mat.shader=coats.shader
        mat.render_priority=30

func hand(g,key,kind,p,high,s=1.,angle=PI*.5):
    var node=g.kings.stand(g,key,kind,p,s,high,angle)
    node.material_override=skin_of(g)
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return node

# Height of an errand hand: in from above, a wait over the mark, down, and up again.
func reach_in(t,wait,low):
    if t<-.17:return lerpf(20.,wait,smoothstep(-1.5,-.75,t))+.12*sin(t*9.)
    if t<0.:return lerpf(wait,low,pow((t+.17)/.17,1.7))
    if t<.30:return low
    return lerpf(low,22.,pow(smoothstep(.30,1.05,t),1.5))

func draw(g):
    var r=g.r
    if not here(g) or g.mode=="result":return
    var now=r.time
    if r.has("tilt"):
        # The crest itself: one long breaker in the water of the bottle, see swell.gd.
        var t=r.tilt
        var axis=Vector2.from_angle(t.dir)
        var rise=smoothstep(-1.5,-.5,now-t.hit)*smoothstep(1.7,.9,now-t.hit)
        if rise>0.:
            var middle=axis*crest(t,now)+axis.orthogonal()*g.player.p.dot(axis.orthogonal())
            g.kings.swell.wave(g,"crest",middle,t.dir,{"high":2.0,"wide":1.1,"curl":.8,"half":19.,"rise":rise})
    for h in r.get("errands",[]).duplicate():
        var t=now-h.end
        if t>1.05:
            r.errands.erase(h)
            continue
        if t<-1.5:continue
        hand(g,"errand%d"%int(h.born*50.),h.kind,h.z.p,reach_in(t,3.4,-.15),1.12)
    for d in r.get("dropped",[]).duplicate():
        var t=now-d.end
        var stay=2.4 if d.what=="jar_pin" else 1.3
        if t>stay:
            r.dropped.erase(d)
            continue
        if t<-d.fly:continue
        var key="thing%d"%int(d.turn*9999.)
        if d.what=="jar_pin":
            var node=g.kings.stand(g,key,d.what,d.z.p,1.,14.*maxf(0.,-t/d.fly)-.9-4.*smoothstep(stay-.5,stay,t),d.turn)
            node.rotation.z=.10*sin(d.turn*7.)+.16*sin(t*30.)*exp(-maxf(0.,t)*5.)*float(t>0.)
        else:
            var high=16.*pow(maxf(0.,-t/d.fly),1.4)+(.15*sin(t*5.)-2.6*smoothstep(.7,stay,t) if t>0. else 0.)
            var node=g.kings.stand(g,key,d.what,d.z.p,1.25 if d.what!="jar_cork" else .8,high,d.turn+t*.5)
            node.rotation.x=(-t*5.) if t<0. else .18*sin(t*4.)
    if r.has("beam"):
        var b=r.beam
        var in_=smoothstep(b.born,b.born+.7,now)*smoothstep(b.until+.1,b.until-.35,now)
        var holder=hand(g,"burning_glass","jar_lens",b.p+Vector2(.3*sin(now*1.7),.2*sin(now*2.3)),lerpf(20.,6.2,in_),1.05)
        var hot=smoothstep(b.go-.3,b.go,now)*in_
        lens.draw(g,holder,b,hot,in_)
    if not r.has("sea"):return
    var n=0
    for s in r.sea.lanes:
        n+=1
        var axis=Vector2.from_angle(s.dir)
        var t=now-s.end
        if s.has("row") and t>-.26 and t<.10:
            # The ball itself, so the row is seen to be shot
            g.kings.stand(g,"row%d"%n,"foe_shell",s.p+axis*s.span*clampf((t+.26)/.36,0.,1.),.85,.8,s.dir)
        elif s.has("thread"):
            var drawn=clampf(inverse_lerp(s.born,s.born+.6,now),0.02,1.)
            var tight=smoothstep(-.25,0.,t)
            var node=g.kings.stand(g,"thread%d"%n,"jar_thread",s.p,1.,.35+.25*tight+.10*sin(now*24.+n)*(1.-tight)*drawn,s.dir)
            node.scale=Vector3(s.span*drawn,.10+.16*tight*(1.-smoothstep(.1,.4,t)),.10+.16*tight*(1.-smoothstep(.1,.4,t)))
            node=g.kings.stand(g,"needle%d"%n,"jar_pin",s.p+axis*s.span*drawn,.34,-.25,s.dir)
            node.rotation.z=-.5
        elif s.has("toy") and t>-.60:
            var at=s.p+axis*s.span*clampf((t+.60)/1.0,0.,1.)
            var node=g.kings.stand(g,"toy%d"%n,"jar_toy",at,1.18,-.05,s.dir)
            node.rotation.x=.10*sin(now*11.+n)
            if now>=s.get("foam",0.):
                s.foam=now+.05
                g.surface.stamp(at-axis,axis,2.,1.3,2.,.9)
        elif s.has("clap") and t>-1.3:
            # They come in from both edges and meet in the middle.
            var mid=s.p+axis*s.span*.5
            for side in [-1.,1.]:
                var gap=lerpf(15.,.55,pow(clampf((t+1.3)/1.3,0.,1.),3.2)) if t<0. else .55+9.*smoothstep(.18,.45,t)
                var node=hand(g,"clap%d_%d"%[n,int(side)],"jar_palm",mid+axis*side*(gap+.4),1.5+3.*(1.-smoothstep(-1.3,-.5,t)),1.15)
                # Palms turned to each other, thumbs up
                node.rotation=Vector3(0.,-PI*.5,0.)
                node.rotate_object_local(Vector3.RIGHT,side*1.25)
    n=0
    for s in r.sea.walls:
        if not s.has("palms"):continue
        n+=1
        var at=g.kings.wall_at(s,now)
        var axis=Vector2.from_angle(s.dir)
        var up=smoothstep(s.born,s.go,now)*smoothstep(s.until,s.until-.6,now)
        for side in [-1.,1.]:
            var node=hand(g,"push%d_%d"%[n,int(side)],"jar_palm",at-axis*1.6-axis.orthogonal()*(s.gap+side*(s.open+2.5)),lerpf(18.,.9,up),1.2)
            node.rotation.y=-PI*.5
    var e=ruler(g,13)
    if r.has("corked") and e:
        # The cork goes back in: its shadow first, then the light is gone. It can be seen over the hands for a moment.
        var t=now-r.corked
        if t<2.6:
            var node=g.kings.stand(g,"stopper","jar_cork",e.p+Vector2(0.,-7.),2.4,lerpf(26.,7.,smoothstep(.2,1.5,t))+18.*smoothstep(2.,2.6,t),t*1.5)
            node.rotation.z=.25

# The glass breaks, the cork flies, the sea runs out. The old hands let go and go home.
func draw_fall(g,f,t):
    if g.mode in ["result","victory"] or f.zone!=13:return
    if not coats.has("splinter"):
        coats.splinter=ShaderMaterial.new()
        coats.splinter.shader=load("res://splinter.gdshader")
        coats.splinter.render_priority=32
    for i in 34:
        var u=t-1.45-.009*i
        if u<0. or u>2.6:continue
        var a=i*2.4
        var out=Vector2.from_angle(a)*(3.+2.1*(i%5)+(5.+i%4)*u)
        var node=g.kings.stand(g,"splinter%d"%i,["jar_glass","jar_glass1","jar_glass2"][i%3],g.player.p.lerp(f.p,.4)+out,[.55,1.5,.8,1.1,.45][i%5],9.+(3.+i%5)*u-8.5*u*u,a)
        node.rotation=Vector3(u*(3.+i%4),a,u*(2.+i%3))
        node.material_override=coats.splinter
    if t>1.3 and t<4.6:
        var u=t-1.3
        var node=g.kings.stand(g,"stopper","jar_cork",f.p+Vector2(3.4*u,2.2*u-4.),2.1,maxf(-.9,5.+17.*u-9.5*u*u)+.15*sin(t*4.),t*2.)
        node.rotation.z=u*2.6 if u<2.05 else 1.35+.12*sin(t*3.)

# ---- the glass: one picture before the sea and behind the hands. See bottle_glass.gdshader.

var pane=null
var eye={"on":0.,"x":0.,"lid":0.,"next":24.,"until":0.}
func glass(g,dt):
    if not here(g) or g.mode not in ["play","pause","result"]:
        if is_instance_valid(pane):pane.hide()
        eye.on=0.
        eye.next=24.
        return
    if not is_instance_valid(pane):
        pane=MeshInstance3D.new()
        pane.mesh=sheet(false)
        pane.material_override=ShaderMaterial.new()
        pane.material_override.shader=load(GLASS)
        pane.material_override.render_priority=20
        pane.material_override.set_shader_parameter("study",load("res://art/bottle_study.jpg"))
        for part in ["skin.jpg","ball.jpg","iris.png","lash.png"]:pane.material_override.set_shader_parameter("eye_"+part.get_basename(),load("res://art/eye_"+part))
        pane.extra_cull_margin=16000.
        pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        pane.sorting_offset=100.
        g.add_child(pane)
    var r=g.r
    var mat=pane.material_override
    var broken=cracked(g)
    var full=broken>0.
    if pane.get_meta("full",false)!=full:
        pane.set_meta("full",full)
        pane.mesh=sheet(full)
    var boss=ruler(g,13)
    # Now and then somebody looks in. For his own fight he stays.
    var stop=int(r.get("stop",0))%10
    if boss or r.has("fall") and r.fall.zone==13:eye.until=r.time+1.
    elif r.time>=eye.next and stop>=2 and not r.boss:
        eye.until=r.time+4.6
        eye.next=r.time+[99.,99.,52.,44.,40.,36.,32.,28.,18.,40.][stop]
    var there=r.time<eye.until and g.mode!="result"
    eye.on=move_toward(eye.on,1. if there else 0.,dt*(1.1 if there else .8))
    var blink=fposmod(g.clock*.31,1.)
    eye.lid=lerpf(eye.lid,1. if blink<.035 or r.has("fall") and r.time-r.fall.born>3. else (.16 if r.has("corked") else 0.),1.-exp(-dt*18.))
    var look=Vector2.ZERO
    if g.mode in ["play","pause"]:
        var focus=boss.p if boss else g.player.p
        look=((g.player.p-focus)*.05+g.player.v*.03).limit_length(.8)
    eye.look=eye.get("look",Vector2.ZERO).lerp(look,1.-exp(-dt*5.))
    var gone=smoothstep(1.45,1.75,r.time-r.fall.born) if r.has("fall") and r.fall.zone==13 else (1. if g.mode=="result" and r.get("won",false) and r.has("corked") else 0.)
    pane.visible=gone<1.
    for pair in [["clock",g.clock],["roll",lean*1.7],["aspect",g.ui.bounds.x/maxf(1.,g.ui.bounds.y)],["night",g.tides.night],["eye",smoothstep(0.,1.,eye.on)],["lid",eye.lid],["look",eye.look],["crack",broken],["gone",gone],
        ["drift",Vector2(g.player.p.x,g.player.p.y)*.0035],["flash",smoothstep(1.75,1.45,r.time-r.fall.born)*smoothstep(1.3,1.45,r.time-r.fall.born) if r.has("fall") and r.fall.zone==13 else 0.],["big",1. if boss or r.has("fall") and r.fall.zone==13 else 0.]]:mat.set_shader_parameter(pair[0],pair[1])
    pane.position=g.to3(g.player.p)

# Only the parts of the screen that show glass are drawn: a band at the top and a strip down each side.
func sheet(full):
    var boxes=[Rect2(-1,-1,2,2)] if full else [Rect2(-1,.18,2,.82),Rect2(-1,-1,.14,1.18),Rect2(.86,-1,.14,1.18)]
    var points=PackedVector3Array()
    for b in boxes:
        for q in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:points.append(Vector3(b.position.x+b.size.x*q.x,b.position.y+b.size.y*q.y,0.))
    var arrays=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=points
    var mesh=ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    return mesh
