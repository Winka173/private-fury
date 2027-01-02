extends RefCounted
# The Living Chart (stages 111 to 120): what the unseen pen draws ahead of the bow, and the two rulers of the sheet.
# kings.gd runs the fight and owns the shapes on the water (k); here are the questions these two ask and everything seen of
# them besides their bodies. The look of the paper itself: sheet() in water.gdshader.
#   Hazards      a row of reefs, drawn stone by stone; a strip that is rubbed out; a wind drawn with arrows
#   Margin Beast a drawing that is flat until it loses a third of its hull: sketches of itself, ink from two pipes, loops, a fold
#   Chartmaker   ruler, quill, dividers, rubber, seal. Redraws its own shells. The first time it has no strength left it
#                puts a candle to the chart: one more act inside a ring of fire.
const INK=Color("1c2a62")
const PAPER=Color("fff3d2")
const WARM=Color("ffb45a")
const LAST_HULL=.26
const FALL=6.8
const BEAST=14
const MAKER=15
# --- what the pen does
const STONE=1.12          # radius of a stone
const STAND=9.            # seconds it stays
const WIPE=17.            # pace of the rubber
const WIDE=2.15           # half a strip
const BLOW=3.5            # how fast a drawn wind carries
const TOLD={"reef":"Nét bút hóa thành đá ngầm  ·  Tránh vạch mực","rub":"Dải nét đứt sắp bị tẩy  ·  Rời khỏi đó","wind":"Gió vẽ cuốn theo chiều mũi tên"}

func here(g):return int(g.r.get("zone",0))==11 and g.r.has("fury") and g.mode!="home"
func toward(g,e,ahead):return e.p.direction_to(g.kings.ahead(g,ahead)).angle()
func course(g):return g.player.v.angle() if g.player.v.length()>1. else g.player.dir
func desk(g):
    if not g.r.has("sheet"):g.r.sheet={"reefs":[],"winds":[],"rubs":[],"rings":[],"pens":[],"shots":[],"tools":[]}
    return g.r.sheet
func tell(g,what):
    var told=g.r.get("pen_told",[])
    if what in told:return
    g.r.pen_told=told+[what]
    g.say(TOLD[what])

# ---- the hazards. battle.gd asks for the next stroke every thirteen seconds.

func stroke(g):
    var r=g.r
    var n=int(r.get("strokes",0))
    r.strokes=n+1
    var stop=maxi(0,int(r.get("stop",0)))%10
    var list=["wind","reef"] if stop<2 else (["reef","rub","wind"] if stop<6 else ["rub","reef","wind","rub","reef"])
    var what=list[(n+stop)%list.size()]
    tell(g,what)
    match what:
        "reef":reef_row(g)
        "rub":
            var side=1. if g.rng.randf()<.5 else -1.
            rub(g,g.kings.ahead(g,1.5),course(g)+side*g.rng.randf_range(.95,1.35),2.2,24.)
        "wind":wind(g)

# A row of stones across the bow. It is longer on one side: the short way round is shown.
func reef_row(g):
    var way=course(g)
    var axis=Vector2.from_angle(way)
    var side=axis.orthogonal()*(1. if g.rng.randf()<.5 else -1.)
    var at=g.player.p+axis*(4.2+maxf(3.,g.player.v.length())*1.75)
    var points=[]
    for i in 5:points.append(at+side*(i*2.55-1.9)+axis*(.42*absf(i-1.5)+g.rng.randf_range(-.3,.3)))
    stones(g,points,1.55,.16,STAND,18.)
    g.kings.e_gap(g,at-side*1.5,(-side+axis*.55).angle(),2.4)

func stones(g,points,first,step,life,power):
    var now=g.r.time
    for i in points.size():
        var wait=first+step*i
        g.danger(points[i],STONE+.22,wait,power)
        g.r.zones[-1].stone=true
        desk(g).reefs.append({"p":points[i],"real":now+wait,"until":now+wait+life+.1*i,"turn":g.rng.randf()*TAU,"size":g.rng.randf_range(.92,1.16)})
    pen(g,points,now+.05,now+first+step*(points.size()-1))

# The quill itself, as large as the sea needs it. It is not held by anybody we can see.
func pen(g,points,from,to):
    desk(g).pens.append({"at":points,"from":from,"to":to,"seed":g.rng.randf()})
    g.powder.at(g,"scrape",points[0],-7.,1.7)

func rub(g,at,angle,warn,power):
    var axis=Vector2.from_angle(angle)
    var span=27.
    var now=g.r.time
    desk(g).rubs.append({"p":at-axis*span*.5,"dir":angle,"span":span,"born":now,"go":now+warn,"end":now+warn+span/WIPE,"hit":power,"seen":{}})
    g.powder.at(g,"rope",at,-4.,.8)

func wind(g):
    var angle=course(g)+g.rng.randf_range(.35,1.0)*(1. if g.rng.randf()<.5 else -1.)
    var axis=Vector2.from_angle(angle)
    var now=g.r.time
    desk(g).winds.append({"p":g.kings.ahead(g,1.3)-axis*9.,"dir":angle,"span":25.,"half":2.9,"born":now,"go":now+1.3,"end":now+7.5,"push":BLOW})
    pen(g,[g.kings.ahead(g,1.3)-axis*9.,g.kings.ahead(g,1.3)+axis*14.],now,now+1.1)

func lane_at(s,p):return (p-s.p).rotated(-s.dir)

func tick(g,dt):
    if not g.r.has("sheet"):return
    var r=g.r
    var s=r.sheet
    var me=g.player
    var free=g.buff("aloft")
    for f in s.reefs.duplicate():
        if r.time>f.until:
            s.reefs.erase(f)
            continue
        if r.time<f.real:continue
        if not f.has("up"):
            f.up=true
            g.signal_wave(f.p,2.4,"5f7ede")
            for k in 3:g.surface.stamp(f.p+Vector2.from_angle(k*2.1+f.turn)*.9,Vector2.from_angle(k*2.1+f.turn),1.5,1.3,2.,.8)
            g.powder.at(g,"splash_big",f.p,-9.,1.3)
        if not free:stub(g,me,f)
        for e in g.enemies:
            if e.hp>0 and not e.boss and not e.has("fort") and not e.model.begins_with("beast"):stub(g,e,f)
    for w in s.winds.duplicate():
        if r.time>w.end:
            s.winds.erase(w)
            continue
        var force=w.push*smoothstep(w.go-.1,w.go+.5,r.time)*smoothstep(w.end,w.end-.9,r.time)
        if force<=0.:continue
        var axis=Vector2.from_angle(w.dir)
        for b in [me]+g.enemies:
            if b.hp<=0 or b.get("boss",false) or b.has("fort") or b.get("foe","")=="kite" or b.id==me.id and free:continue
            var q=lane_at(w,b.p)
            if q.x>0. and q.x<w.span and absf(q.y)<w.half:b.p=g.navigate(b,b.p+axis*force*dt)
        for box in r.loot:
            var q=lane_at(w,box.p)
            if q.x>0. and q.x<w.span and absf(q.y)<w.half:box.p+=axis*force*.8*dt
    for w in s.rubs.duplicate():
        if r.time>w.end+4.2:
            s.rubs.erase(w)
            continue
        if r.time<w.go or r.time>w.end+.05:continue
        var x=(r.time-w.go)*WIPE
        for b in [me]+g.enemies:
            if b.hp<=0 or w.seen.has(b.id) or b.get("boss",false) or b.has("fort"):continue
            var q=lane_at(w,b.p)
            if absf(q.y)>WIDE+.25 or absf(q.x-x)>1.5+WIPE*dt*.5:continue
            w.seen[b.id]=true
            g.effect(b.p,"splash")
            if b.id==me.id:
                if free:continue
                g.damage(w.hit,b.p-Vector2.from_angle(w.dir),Vector2.from_angle(w.dir))
                g.feel.lean(g,b,Vector2.from_angle(w.dir).orthogonal(),1.)
                g.feel.shake=maxf(g.feel.shake,.35)
            else:g.hit(b,maxf(1.,b.max*.34))
        # What was drawn there is gone as well.
        for f in s.reefs:
            var q=lane_at(w,f.p)
            if absf(q.y)<WIDE+.5 and absf(q.x-x)<1.4:f.until=minf(f.until,r.time+.12)
    for c in s.rings.duplicate():
        if r.time>c.end+.4:
            s.rings.erase(c)
            continue
        if r.time<c.go or r.time>c.end or free:continue
        var q=me.p-c.p
        if absf(q.length()-c.radius)>c.half or absf(angle_difference(sweep(c,r.time),q.angle()))>.30 or r.time<c.get("rest",0.):continue
        c.rest=r.time+.9
        g.damage(c.hit)
        g.effect(me.p,"splash")
    for t in s.tools.duplicate():
        if r.time>t.end+1.1:s.tools.erase(t)
    for p in s.pens.duplicate():
        if r.time>p.to+4.5:s.pens.erase(p)
    for z in r.zones:
        if z.has("hunt12") and r.time<z.lock:z.p=z.p.move_toward(me.p+me.v*.28,dt*7.3)
        if z.end-r.time<.06 and not z.has("lit") and (z.has("blot") or z.has("hunt12") or z.has("seal") or z.has("wax")):
            z.lit=true
            g.signal_wave(z.p,z.radius*1.5,"5f7ede" if not (z.has("seal") or z.has("wax")) else "ff8a5a")
            g.feel.shake=maxf(g.feel.shake,.7 if z.has("seal") else .16)
            g.powder.at(g,"splash_big" if not z.has("seal") else "thump",z.p,-5. if not z.has("seal") else 3.,1. if not z.has("seal") else .7)
            if z.has("blot") or z.has("hunt12"):g.kings.field(g,z.p,z.radius*1.05,"ink",4.6)
            if z.has("seal"):g.kings.field(g,z.p,2.7,"fire",3.,9.)
    fire(g,dt)

# A hull against a drawn stone: pushed off, and the first touch costs paint.
func stub(g,b,f):
    if b.p.distance_squared_to(f.p)>30.:return
    var axis=Vector2.from_angle(b.dir)*b.size
    for i in [0.,-2.2,2.2]:
        var tip=b.p+axis*i
        var room=STONE*f.size+(1.05 if i==0. else .72)*b.size
        var gap=tip-f.p
        if gap.length()>=room:continue
        var n=gap.normalized() if gap.length()>.02 else -axis.normalized()
        b.p+=n*(room-gap.length())
        var closing=-b.v.dot(n)
        if closing>0.:b.v+=n*closing*.85
        if closing>1.6 and g.r.time>b.get("stub_at",0.):
            b.stub_at=g.r.time+1.1
            g.effect(tip-n*.4,"splash")
            g.powder.at(g,"wood_big",tip,-2.,1.1)
            if b.id==g.player.id:
                g.damage(8.,tip,n)
                g.feel.shake=maxf(g.feel.shake,.28)
                g.feel.lean(g,b,n,.8)

# ---- Quái Vật Lề Giấy

# Small sketches of itself, each down a line of its own. They fill out as they swim.
func sketches(g,e,dir):
    var k=g.kings
    var t=1.5*k.pace(g,e)
    var waves=1 if e.king.act<2 else 2
    for n in waves:
        k.later(e,g.r.time+1.6*n,func():
            e.cast47=g.r.time
            var angle=dir.angle()+[.5,-.8][n]
            var axis=Vector2.from_angle(angle)
            var at=k.ahead(g,.55)
            for i in 4:k.lane(g,at-axis*11.+axis.orthogonal()*(i-1.5)*4.5,angle,22.,1.02,t+.12*i,21,{"sketch":i}))
    k.hold_still(g,e,t+1.6*(waves-1)*.6)
    return t+1.6*(waves-1)+.9

# Two pipes of ink. Where a blot lands the sea is slow for a while.
func spouts(g,e,_dir):
    var k=g.kings
    # Longer than it was: turning hard no longer lets a blot pass through the ship.
    var t=1.7*k.pace(g,e)
    var many=[5,7,8][mini(2,e.king.act-1)]
    var way=Vector2.from_angle(course(g))
    for i in many:
        k.later(e,g.r.time+.24*i,func():
            var aim=k.ahead(g,.75) if i%2==0 else k.ahead(g,.65)+way*[0.,3.2,0.,-1.8,0.,5.,0.,1.5][i]+way.orthogonal()*[0.,4.,0.,-4.,0.,-2.4,0.,5.4][i]
            g.danger(aim,1.8,t,20)
            g.r.zones[-1].merge({"blot":true,"from":e.p+Vector2.from_angle(e.dir)*1.6*e.size,"fly":1.,"side":1. if i%2 else -1.}))
    k.later(e,g.r.time+.24*many+t*.6,func():k.open(g,e,2.))
    return .24*many+t+.4

# Loops of its body come up round the ship. One is missing.
func loops(g,e,_dir):
    var k=g.kings
    k.circle(g,k.ahead(g,.45),4.5,8,1.68,1.75*k.pace(g,e),.06,24,{"loop":true})
    if e.king.act>2:g.danger(k.ahead(g,.45),2.5,3.1,26)
    k.hold_still(g,e,1.9)
    k.later(e,g.r.time+2.9,func():k.open(g,e,2.1))
    return 3.2

# The sheet is folded along a line: both sides of it stand up and clap together.
func fold(g,e,_dir):
    var k=g.kings
    var many=1 if e.king.act<3 else 2
    var t=1.75*k.pace(g,e)
    var side=1. if g.rng.randf()<.5 else -1.
    for n in many:
        k.later(e,g.r.time+2.3*n,func():
            e.cast47=g.r.time
            var angle=course(g)+side*(1.1 if n==0 else -.95)
            k.lane(g,k.ahead(g,.45)-Vector2.from_angle(angle)*12.,angle,24.,2.7,t,30,{"fold":true,"after":"fold"})
            g.powder.at(g,"sail",k.ahead(g,.45),0.,.7))
    k.hold_still(g,e,t)
    k.later(e,g.r.time+2.3*(many-1)+t+.5,func():k.open(g,e,2.4))
    return 2.3*(many-1)+t+.9

# ---- Người Vẽ Hải Đồ

func tool(g,z,kind,key="end"):desk(g).tools.append({"kind":kind,"z":z,"end":z[key],"born":g.r.time,"turn":g.rng.randf_range(-.5,.5)})

# The ruler comes down flat along one line after another.
# The Chartmaker's ruler, quill and redrawn shells give longer notice than they did, for the same reason as spouts().
func measure(g,e,_dir):
    var k=g.kings
    var many=[2,3,3,3][e.king.act-1]
    var t=1.7*k.pace(g,e)
    var base=course(g)
    for i in many:
        k.later(e,g.r.time+1.2*i,func():
            if i:e.cast47=g.r.time
            var angle=base+[1.25,-.55,.45][i]
            k.lane(g,k.ahead(g,.55)-Vector2.from_angle(angle)*11.5,angle,23.,1.12,t,26,{"ruler":true,"after":"ruler"}))
    k.hold_still(g,e,t)
    k.later(e,g.r.time+1.2*(many-1)+t+.35,func():k.open(g,e,2.1))
    return 1.2*(many-1)+t+.7

# The nib hangs over the ship, then comes down. Keep moving.
func stab(g,e,_dir):
    var k=g.kings
    var many=[2,3,4,4][e.king.act-1]
    var t=1.9*k.pace(g,e)
    for i in many:
        k.later(e,g.r.time+1.1*i,func():
            g.danger(k.ahead(g,.3),1.85,t,23)
            var z=g.r.zones[-1]
            z.merge({"lock":g.r.time+t-.85,"hunt12":true})
            tool(g,z,"chart_quill"))
    k.later(e,g.r.time+1.1*(many-1)+t+.2,func():k.open(g,e,2.2))
    return 1.1*(many-1)+t+.6

static func sweep(c,now):return wrapf(c.from+c.way*TAU*1.15*clampf((now-c.go)/(c.end-c.go),0.,1.),-PI,PI)
# Dividers: one point goes in, the other runs round it. Close to the point, or well outside.
func compass(g,e,_dir):
    var k=g.kings
    var t=1.6*k.pace(g,e)
    var many=1 if e.king.act<3 else 2
    for n in many:
        k.later(e,g.r.time+3.1*n,func():
            e.cast47=g.r.time
            var at=k.ahead(g,.45)
            g.danger(at,1.45,t*.72,22)
            desk(g).rings.append({"p":at,"radius":4.7,"half":1.15,"born":g.r.time,"go":g.r.time+t,"end":g.r.time+t+1.9,"from":g.rng.randf()*TAU,"way":1. if g.rng.randf()<.5 else -1.,"hit":25})
            g.powder.at(g,"scrape",at,-3.,1.2))
    k.hold_still(g,e,t+3.1*(many-1)*.5)
    k.later(e,g.r.time+3.1*(many-1)+t+2.,func():k.open(g,e,2.2))
    return 3.1*(many-1)+t+2.3

# Its shells stop in the air; each is given a new course with a stroke of the pen.
func redraw(g,e,_dir):
    var k=g.kings
    var many=[6,6,8,8][e.king.act-1]
    var base=e.p.direction_to(g.player.p).angle()
    var out=.75
    g.effect(e.p,"gun")
    g.effects[-1].merge({"axis":Vector2.from_angle(base),"enemy":true,"pitch":.8})
    for i in many:
        var hold=e.p+Vector2.from_angle(base+(i-(many-1)*.5)*.42)*(5.4+1.6*(i%2))
        var shot={"from":e.p,"hold":hold,"born":g.r.time,"out":out,"end":INF,"go":hold}
        desk(g).shots.append(shot)
        k.later(e,g.r.time+out+.13*i,func():
            var t=1.4*k.pace(g,e)
            if i==0:e.cast47=g.r.time
            var aim=k.ahead(g,.65)+Vector2.from_angle(i*2.4)*(2.1 if i%3 else .3)
            var angle=hold.direction_to(aim).angle()
            var lane=k.lane(g,hold,angle,19.,.62,t,19,{"shell12":true})
            shot.end=lane.end
            shot.go=hold+Vector2.from_angle(angle)*19.
            shot.dir=angle
            g.powder.at(g,"scrape",hold,-9.,2.1))
    k.later(e,g.r.time+out+.13*many+1.45,func():k.open(g,e,2.2))
    return out+.13*many+1.75

# Islands drawn round the ship. They are hard. One place is left open, and the middle will not stay quiet.
func hem(g,e,_dir):
    var k=g.kings
    var t=1.75*k.pace(g,e)
    var at=k.ahead(g,.5)
    var count=11
    var first=course(g)+g.rng.randf_range(-.8,.8)
    var points=[]
    for i in range(1,count-1):points.append(at+Vector2.from_angle(first+(i+.5)*TAU/count)*5.4)
    stones(g,points,t,.05,5.2,20.)
    k.e_gap(g,at,first,5.6)
    g.r.way_out.until=g.r.time+t+1.9
    g.danger(at,3.7,t+2.,28)
    var z=g.r.zones[-1]
    z.merge({"big":true,"blot":true,"from":e.p,"fly":.9,"side":0.,"great":true})
    k.hold_still(g,e,t)
    k.later(e,g.r.time+t+2.2,func():k.open(g,e,2.3))
    return t+2.6

func rubout(g,e,_dir):
    var k=g.kings
    var many=[2,2,3,3][e.king.act-1]
    var t=1.75*k.pace(g,e)
    var base=course(g)
    for i in many:
        k.later(e,g.r.time+1.45*i,func():
            e.cast47=g.r.time
            rub(g,k.ahead(g,.7),base+[1.15,-.9,1.7][i],t,25.))
    k.hold_still(g,e,1.)
    k.later(e,g.r.time+1.45*(many-1)+t+1.3,func():k.open(g,e,2.2))
    return 1.45*(many-1)+t+1.5

# Hot wax and the seal on it. What splashes comes down a moment later.
func stamp(g,e,_dir):
    var k=g.kings
    var t=1.95*k.pace(g,e)
    var at=k.ahead(g,.45)
    g.danger(at,4.0,t,35)
    var z=g.r.zones[-1]
    z.merge({"big":true,"seal":true})
    tool(g,z,"chart_seal")
    var first=g.rng.randf()*TAU
    for i in 7:
        g.danger(at+Vector2.from_angle(first+i*TAU/7.)*6.6,1.45,t+.55+.05*i,18)
        g.r.zones[-1].merge({"wax":true,"from":at,"fly":.5})
    k.hold_still(g,e,t)
    k.later(e,g.r.time+t+.9,func():k.open(g,e,2.4))
    return t+1.4

# ---- the acts

func act(g,e,n):
    if int(e.zone)==BEAST:
        g.say("Nó trèo ra khỏi tờ giấy" if n==2 else "Nó lúc phẳng lúc nổi  ·  Coi chừng nếp gấp")
        g.battery.wave(g,e.p,4.)
        for i in 6:g.effect(e.p+Vector2.from_angle(i*TAU/6.)*3.,"splash")
        return
    g.say("Người vẽ sửa lại đường đạn" if n==2 else "Người vẽ cầm con dấu lên")

func ruler_of(g,zone):
    for e in g.enemies:
        if e.boss and e.hp>0 and int(e.get("zone",-1))==zone:return e
    return null

# It has no strength left and is not done. Once.
func spared(g,e):
    if not e.boss or int(e.get("zone",-1))!=MAKER or e.get("last",false) or not e.has("king"):return false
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
    k.next=r.time+4.8
    e.phase_at=r.time
    e.open_until=0.
    g.grant("boss_guard"+str(e.id),3.6)
    r.zones.clear()
    for key in g.kings.water(g):r.sea[key].clear()
    r.erase("way_out")
    r.erase("sheet")
    desk(g).fire={"p":g.player.p.lerp(e.p,.35),"radius":20.,"born":r.time,"next":0.}
    e.still_until=r.time+3.8
    e.act={"breath":1.}
    e.act_until=r.time+2.6
    g.signal_wave(e.p,13.,"ffb45a")
    g.battery.wave(g,e.p,4.)
    g.powder.emit(g,"horn",e.p,-3.,.5,.6)
    g.powder.at(g,"sail",g.player.p,3.,.6)
    g.feel.shake=maxf(g.feel.shake,.8)
    g.say("Người vẽ cầm nến lên")
    g.kings.later(e,r.time+2.5,func():g.say("Hải đồ bốc cháy  ·  Ở trong vòng lửa"))
    return true

# The ring of fire follows the ship, slower than she sails, and never gets smaller than a fight needs.
func fire(g,dt):
    var s=g.r.sheet
    if not s.has("fire"):return
    var f=s.fire
    var now=g.r.time
    f.radius=lerpf(20.,9.2,smoothstep(1.,11.,now-f.born))+.5*sin(now*.9)
    f.p=f.p.move_toward(g.player.p,2.3*dt)
    var e=ruler_of(g,MAKER)
    if e and e.p.distance_to(f.p)>f.radius-2.6:e.p=f.p+(e.p-f.p).limit_length(f.radius-2.6)
    if now>=f.next and g.player.p.distance_to(f.p)>f.radius-.2 and now-f.born>2.5 and not g.buff("aloft"):
        f.next=now+.8
        g.damage(9.)
        g.effect(g.player.p,"burst")
    if now>=f.get("spark",0.):
        f.spark=now+.22
        var at=f.p+Vector2.from_angle(randf()*TAU)*f.radius
        g.effect(at,"hit")
        g.effects[-1].merge({"contact":true,"surface":g.battery.OAK,"axis":Vector2.from_angle(randf()*TAU),"h":.5})

# Before ordinary steering: the Chartmaker stands upright and looks at the reader; a drawing keeps its own course.
func posture(g,e,dt):
    match int(e.get("zone",-1)):
        MAKER:e.dir=PI*.5+clampf((g.player.p.x-e.p.x)*-.05,-.45,.45)
        BEAST:
            var k=e.king
            var goal=1. if k.act<2 or k.act>2 and (e.rush>0. or e.has("shock_at")) else 0.
            e.flat=move_toward(e.get("flat",1.),goal,dt*(1.5 if k.act<3 else 3.2))

# ---- marks on the water, called by feel.gd

func marks(g,feel):
    if not g.r.has("sheet"):return
    var r=g.r
    var s=r.sheet
    var now=r.time
    for p in s.pens:
        var gone=smoothstep(p.to+4.5,p.to+3.,now)
        var many=p.at.size()-1
        for i in many:
            var t=clampf(inverse_lerp(p.from,p.to,now)*many-i,0.,1.)
            if t<=0.:break
            var a=p.at[i]
            var b=p.at[i+1]
            feel.put((a+b)*.5,a.direction_to(b),Vector2(a.distance_to(b)*1.06,.62),Color(13.,t,p.seed+i*.37,gone),INK)
    for w in s.winds:
        var axis=Vector2.from_angle(w.dir)
        var drawn=smoothstep(w.born,w.go-.2,now)
        var fade=smoothstep(w.end,w.end-.8,now)
        # Three arrows, each drawn with its feathers; later they run.
        for i in 4:
            var u=fposmod((i+.3)/4.+maxf(0.,now-w.go)*.17,1.)
            if u>drawn:continue
            feel.put(w.p+axis*w.span*u,axis,Vector2(3.6,3.9),Color(10.,0.,0.,fade*.80*smoothstep(0.,.12,u)*smoothstep(1.,.88,u)),Color("a8d4ff"))
        for side in [-1.,1.]:feel.put(w.p+axis*w.span*.5+axis.orthogonal()*side*w.half,axis,Vector2(w.span,.5),Color(13.,drawn,w.born+side,fade*.8),INK)
        if now>w.go-.2:
            for i in 7:
                var dice=fposmod(i*.618+.2,1.)
                var run=fposmod(dice*5.+g.clock*.62,1.)
                feel.put(w.p+axis*w.span*run+axis.orthogonal()*(dice-.5)*w.half*1.7,axis,Vector2(4.4,1.),Color(11.,0.,dice,sin(PI*run)*fade),PAPER)
    for w in s.rubs:
        var axis=Vector2.from_angle(w.dir)
        var mid=w.p+axis*w.span*.5
        if now<w.end:feel.put(mid,axis,Vector2(w.span,WIDE*2.15),Color(15.,clampf(inverse_lerp(w.born,w.go,now),0.,1.),w.span*.55,minf(1.,(now-w.born)*5.)*smoothstep(w.end,w.end-.2,now)),feel.RED)
        if now>w.go:feel.put(mid,axis,Vector2(w.span,WIDE*2.3),Color(14.,clampf((now-w.go)*WIPE/w.span,0.,1.),w.span*.3,smoothstep(w.end+4.2,w.end+2.4,now)),PAPER)
    for c in s.rings:
        var t=clampf(inverse_lerp(c.born,c.go-.25,now),0.,1.)
        var out=c.radius+c.half
        # The circle grows from where the leg will start, the way it will go.
        feel.put(c.p,Vector2.from_angle(c.from),Vector2(2.,2.*c.way)*out,Color(16.,t,c.half/out,smoothstep(c.end+.4,c.end,now)),feel.RED)
    for q in s.shots:
        if q.end==INF:continue
        feel.put(q.hold,Vector2.RIGHT,Vector2.ONE*1.9,Color(3.,0.,0.,.8*smoothstep(q.end,q.end-.3,now)),feel.RED)
    if s.has("fire"):
        # Where it is safe, when the ship is not.
        var f=s.fire
        if g.player.p.distance_to(f.p)>f.radius-1.4:
            var way=g.player.p.direction_to(f.p)
            for k in 3:feel.put(g.player.p+way*(3.+1.3*k),way,Vector2.ONE*(1.9-.2*k),Color(10.,0.,0.,.9-.2*k),feel.MINT)

# ---- pictures

var coats={}
# The sketches are drawn with the skin of the beast, pressed to paper.
func skin_of(g,key,ink):
    if not coats.has(key):
        coats[key]=ShaderMaterial.new()
        coats[key].shader=preload("res://rigged.gdshader")
        coats[key].set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
        coats[key].set_shader_parameter("seam",Vector3(1.,.7,.4))
        coats[key].set_shader_parameter("aura",Vector3(.62,.66,.80))
    coats[key].set_shader_parameter("ink",ink)
    coats[key].set_shader_parameter("clock",g.clock)
    coats[key].set_shader_parameter("night",g.tides.night*.8)
    return coats[key]

func prop(g,key,kind,p,high,s=1.,angle=0.):
    var node=g.kings.stand(g,key,kind,p,s,high,angle)
    node.material_override=skin_of(g,"tool",0.)
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return node

# In from above, a wait over the mark, down, and up again.
func reach_in(t,wait,low):
    if t<-.17:return lerpf(22.,wait,smoothstep(-1.4,-.7,t))+.10*sin(t*9.)
    if t<0.:return lerpf(wait,low,pow((t+.17)/.17,1.7))
    if t<.34:return low
    return lerpf(low,24.,pow(smoothstep(.34,1.05,t),1.5))

func along(points,u):
    var at=clampf(u,0.,1.)*(points.size()-1)
    var i=mini(int(at),points.size()-2)
    return points[i].lerp(points[i+1],at-i)

func draw(g):
    var r=g.r
    if not here(g) or g.mode=="result":return
    press(g)
    var now=r.time
    if r.has("sheet"):
        var s=r.sheet
        var n=0
        for p in s.pens:
            n+=1
            if now>p.to+.9:continue
            var u=inverse_lerp(p.from,p.to,now)
            var at=along(p.at,u)
            var lift=.05+.25*absf(sin(now*17.))*float(u<1.)+22.*pow(smoothstep(0.,.9,now-p.to),1.4)+16.*smoothstep(.12,-.05,now-p.from)
            var node=prop(g,"pen%d"%n,"chart_quill",at,lift,.78,.5)
            node.rotation=Vector3(-.16+.06*sin(now*15.),-.5,-.38+.05*sin(now*21.))
        n=0
        for f in s.reefs:
            n+=1
            if f.p.distance_squared_to(g.player.p)>560.:continue
            var up=smoothstep(f.real-.30,f.real+.04,now)
            if up<=0.:continue
            var gone=smoothstep(f.until-.5,f.until,now)
            var node=g.kings.stand(g,"stone%d"%int(f.turn*9999.),"chart_fang",f.p,Vector3(1.,(up+.25*sin(PI*up))*(1.-gone)+.02,1.)*f.size*.95,-.05-.3*gone,f.turn)
            node.material_override=g.models.paint
        n=0
        for w in s.rubs:
            n+=1
            var x=(now-w.go)*WIPE
            var at=w.p+Vector2.from_angle(w.dir)*clampf(x,-3.,w.span+2.)
            var high=lerpf(18.,0.,smoothstep(w.go-.9,w.go-.1,now))+20.*pow(smoothstep(w.end,w.end+.7,now),1.5)
            if high>17.5:continue
            var wag=sin(now*34.)*float(now>w.go and now<w.end)
            var node=prop(g,"rubber%d"%n,"chart_rubber",at+Vector2.from_angle(w.dir).orthogonal()*wag*.5,high+.02,1.12,w.dir)
            node.rotation.z=-.16+.05*wag
            if now>w.go and now<w.end and now>=w.get("crumb",0.):
                w.crumb=now+.06
                g.surface.stamp(at-Vector2.from_angle(w.dir)*1.6+Vector2(randf()-.5,randf()-.5)*3.,Vector2.from_angle(randf()*TAU),1.2,.8,2.,.8)
        n=0
        for c in s.rings:
            n+=1
            # First it draws the circle, quickly; then it goes round again, and this time the point is down.
            var t=clampf(inverse_lerp(c.born,c.go-.25,now),0.,1.)
            var a=c.from+c.way*TAU*t if now<c.go-.2 else sweep(c,now)
            var high=18.*(1.-smoothstep(0.,.45,now-c.born))+20.*pow(smoothstep(c.end,c.end+.5,now),1.4)
            var node=prop(g,"divider%d"%n,"chart_divider",c.p,high,1.,a)
            node.rotation.x=.0
            if now>c.go and now<c.end and now>=c.get("foam",0.):
                c.foam=now+.045
                var tip=c.p+Vector2.from_angle(a)*c.radius
                var way=Vector2.from_angle(a+c.way*PI*.5)
                g.surface.stamp(tip-way*.5,way,2.6,1.8,2.,.95)
                g.surface.stamp(tip,Vector2.from_angle(a),2.2,1.4,2.,.8)
        n=0
        for t in s.tools:
            n+=1
            var u=now-t.end
            if u<-1.45:continue
            var node=prop(g,"tool%d"%int(t.born*40.),t.kind,t.z.p,reach_in(u,3.2 if t.kind=="chart_quill" else 6.,-.1 if t.kind=="chart_quill" else .15),1. if t.kind=="chart_quill" else 1.32,t.turn)
            if t.kind=="chart_quill":node.rotation=Vector3(-.10,t.turn,-.22)
        n=0
        for q in s.shots.duplicate():
            n+=1
            if now>q.end+.15:
                s.shots.erase(q)
                continue
            var out=clampf((now-q.born)/q.out,0.,1.)
            var at=q.from.lerp(q.hold,1.-pow(1.-out,2.))
            var high=1.1+2.2*sin(PI*out*.8)
            if q.end<INF and now>q.end-.34:
                at=q.hold.lerp(q.go,clampf((now-q.end+.34)/.46,0.,1.))
                high=.9
            var node=prop(g,"redrawn%d"%n,"chart_drop",at,high+.12*sin(now*9.+n),1.05,q.get("dir",(q.hold-q.from).angle()))
            node.material_override=g.models.paint
        blaze(g,s)
    n_lanes(g,now)
    n_zones(g,now)

func n_lanes(g,now):
    if not g.r.has("sea"):return
    var n=0
    for s in g.r.sea.lanes:
        n+=1
        var axis=Vector2.from_angle(s.dir)
        var t=now-s.end
        if s.has("sketch") and t>-.95:
            var u=clampf((t+.95)/1.30,0.,1.)
            var at=s.p+axis*s.span*u
            # Flat at the start of its line, round when it bites.
            var full=smoothstep(.15,.62,u)*smoothstep(1.,.86,u)
            var node=g.kings.stand(g,"sketch%d"%n,"titan11",at,Vector3(.40,.40*lerpf(.05,1.,full),.40),.02,s.dir)
            node.material_override=skin_of(g,"sketch%d"%int(s.sketch),1.-full)
            node.rotation.y+=.20*sin(now*13.+n)
            if now>=s.get("foam",0.):
                s.foam=now+.05
                g.surface.stamp(at-axis*1.2,axis,2.2,1.5,2.,.9)
        elif s.has("fold") and t>-1.4:
            # Both halves rise from the crease, slam together, and lie down again.
            var up=.34*smoothstep(-1.4,-.35,t)+1.20*smoothstep(-.24,0.,t)-1.54*smoothstep(.16,.45,t)
            for side in [-1.,1.]:
                var node=g.kings.stand(g,"fold%d_%d"%[n,int(side)],"chart_page",s.p,Vector3(s.span,1.,s.half*1.25*side),.05,s.dir)
                node.rotate_object_local(Vector3.RIGHT,-side*up)
                node.material_override=g.models.paint
                node.visible=up>.01
        elif s.has("ruler") and t>-1.3:
            var fall=pow(clampf((t+.26)/.26,0.,1.),2.)
            var node=prop(g,"ruler%d"%n,"chart_ruler",s.p,lerpf(20.,7.,smoothstep(-1.3,-.6,t))*(1.-fall)+.16+.22*absf(sin(t*26.))*exp(-maxf(0.,t)*9.)*float(t>0.),1.,s.dir)
            node.rotation.z=.42*(1.-fall)

func n_zones(g,now):
    for z in g.r.zones:
        if z.p.distance_squared_to(g.player.p)>560.:continue
        if z.has("loop"):
            var t=now-z.end
            if t<-.7:continue
            var up=smoothstep(-.7,-.04,t)
            var node=g.kings.stand(g,"loop%d"%int(z.p.x*977.+z.p.y*131.),"chart_hump",z.p,.86,-2.6+2.55*up,z.get("angle12",(z.p-g.player.p).angle()+PI*.5))
            if not z.has("angle12"):z.angle12=(z.p-g.player.p).angle()+PI*.5
            node.material_override=g.models.paint
        elif z.has("blot") or z.has("wax"):
            var u=clampf(1.-(z.end-now)/z.fly,0.,1.)
            if u<=0.:continue
            var big=2.3 if z.has("great") else (.62 if z.has("wax") else 1.)
            var at=z.from.lerp(z.p,u)
            var node=g.kings.stand(g,"blot%d"%int(z.p.x*977.+z.p.y*131.),"chart_drop",at,big,(5.2 if z.has("blot") else .5)*(1.-u)+(13. if z.has("blot") else 7.)*u*(1.-u),z.from.angle_to_point(z.p))
            node.rotation.z=lerpf(.9,-1.1,u)
            if z.has("wax"):node.material_override=wax(g)
            else:node.material_override=g.models.paint

func wax(g):
    if not coats.has("wax"):
        coats.wax=g.models.paint.duplicate()
        coats.wax.set_shader_parameter("dye",Vector3(5.,.75,.28))
    return coats.wax

# The wax cake stays where the seal stood; the fire there is the field.
func cakes(g,now):
    for f in g.r.sea.fields:
        if f.kind=="fire" and f.radius>2.6:prop(g,"cake%d"%int(f.seed*999.),"chart_wax",f.p,-.5*smoothstep(f.until-.6,f.until,now),1.12,f.seed)

var ash
func blaze(g,s):
    if g.r.has("sea"):cakes(g,g.r.time)
    var on=s.has("fire")
    if not on:return
    if not is_instance_valid(ash):
        ash=MeshInstance3D.new()
        ash.mesh=PlaneMesh.new()
        ash.mesh.size=Vector2.ONE*84.
        ash.material_override=ShaderMaterial.new()
        ash.material_override.shader=load("res://chart_fire.gdshader")
        ash.material_override.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
        ash.material_override.render_priority=0
        ash.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        g.add_child(ash)
    ash.show()
    ash.position=g.to3(g.player.p.snappedf(2.),.085)
    for pair in [["middle",s.fire.p],["radius",s.fire.radius],["clock",g.clock],["show",smoothstep(.2,1.8,g.r.time-s.fire.born)]]:ash.material_override.set_shader_parameter(pair[0],pair[1])

# The beast as a drawing: pressed flat, its colours turned to pen strokes.
func press(g):
    for e in g.enemies:
        if not e.boss or int(e.get("zone",-1))!=BEAST or not g.views.has(e.id):continue
        var node=g.views[e.id].node
        var flat=smoothstep(0.,1.,e.get("flat",1.))
        # It bulges before it comes loose.
        var full=lerpf(1.,.045,flat)
        node.scale=Vector3(1.,full,1.)*e.size
        node.position.y=lerpf(node.position.y,.06,flat)
        if g.views[e.id].has("deep"):
            for mat in g.views[e.id].deep.coats:mat.set_shader_parameter("ink",flat)

# ---- the end

# The pen is given away: from where it stood the paper turns to water. The Margin Beast lies down in its margin again.
func draw_fall(g,f,t):
    if f.zone!=MAKER or g.mode in ["result","victory"]:return
    for i in 9:
        # Sheets of spoiled paper fly up and away.
        var u=t-.5-.16*i
        if u<0. or u>3.4:continue
        var a=i*2.4
        var node=g.kings.stand(g,"leaf%d"%i,"chart_scrap",f.p+Vector2.from_angle(a)*(1.5+2.1*u),1.5,2.+6.*u-1.3*u*u,a+u*2.)
        node.rotation.x=u*(2.+i%3)
        node.rotation.z=.6*sin(u*4.+i)
    var u=smoothstep(.8,3.2,t)
    # The quill comes down by itself beside the ship, and stays.
    var at=f.p.lerp(g.player.p+Vector2(2.6,-.6),u)
    var node=prop(g,"gift","chart_quill",at,1.4+5.*sin(PI*u)+.2*sin(t*2.4),.62,.4)
    node.rotation=Vector3(.1*sin(t*1.9),-.4,-.3+.1*sin(t*1.4)+TAU*u)

# ---- the sheet as a whole. Called every frame, at home too.
var was=null
func page(g,_dt):
    var on=here(g)
    if is_instance_valid(ash) and not (on and g.r.has("sheet") and g.r.sheet.has("fire") and g.mode in ["play","pause"]):ash.hide()
    if on!=was:
        was=on
        if on:g.models.ocean.set_shader_parameter("doodle",load("res://art/chart_doodle.png"))
        g.surface.material.set_shader_parameter("paper",float(on))
    if g.feel.material:g.feel.material.set_shader_parameter("paper",float(on))
    var reader=Vector3(g.player.p.x,g.player.p.y,1.) if on and g.mode in ["play","pause"] else Vector3.ZERO
    for mat in g.models.daylight.values():mat.set_shader_parameter("reader",reader)
    var wet=Vector3.ZERO
    if on and g.r.has("fall") and g.r.fall.zone==MAKER:
        var t=g.r.time-g.r.fall.born
        wet=Vector3(g.r.fall.p.x,g.r.fall.p.y,70.*pow(smoothstep(1.2,7.5,t),1.6)) if g.mode!="result" else Vector3(g.player.p.x,g.player.p.y,400.)
    g.models.ocean.set_shader_parameter("thaw",wet)
