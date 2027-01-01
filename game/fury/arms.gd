extends RefCounted
# The guns, the unique weapons and the bows of 2027. Their shots fly here, not in combat.gd: nothing below runs, and no
# random number is drawn, in a voyage that carries none of them.
# Guns: 4 skips over the water, 5 is a live swordfish, 6 lifts small ships in a bubble, 7 bursts into fragments.
# Uniques: 15 turns the fight back three seconds once, 16 calls a whale, 17 calls down a star.
enum {SKIP=4,FISH=5,BUBBLE=6,BURST=7,COMPASS=15,CONCH=16,STAR=17}

# --- balance: tools/arms_test.gd holds these to the band of the first four guns --------------------------------------
const CARRY=.70          # what a skipping stone keeps from one ship to the next
const HOP=[3.1,2.5,2.0,1.7]
const SHIPS=[2,2,3,3]    # how many ships one stone can strike, by quality
const SWIM=8.6
const CHASE=5.2          # seconds a swordfish hunts
const HOLD=2.1           # seconds in the air
const AGAIN=6.5          # before the same ship can be lifted again
const SLOW=1.1           # what a big ship feels instead
const CORE=3.             # the shell itself
const THROW=4.1          # how far its fragments go
const SPREAD=2.5         # and the blast of each
const ECHO=.40           # share of the blow a fragment carries. No ship is struck twice by one shell.
const BACK=3.            # seconds the compass turns back
const PLAY=1.05          # and how long that takes to see
const WHALE=[12.,40.,3.4]    # every, damage, width
const FALL=[8.,52.,2.5]

static func hit_small(e):
    return e.size<=.66 and not e.boss and e.role!=8 and not (e.has("fort") or e.has("flagship") or e.has("parts")) and not e.model.begins_with("beast")

func box(g):
    if not g.r.has("arms"):g.r.arms={"fly":[],"rings":[],"past":[],"snap":0.,"whales":[],"stars":[],"n":0,"tally":{}}
    return g.r.arms

func count(g,key,n=1):
    var t=box(g).tally
    t[key]=t.get(key,0)+n

func ring(g,p,size,life=.55):
    var list=box(g).rings
    if list.size()>=26:list.pop_front()
    list.append([p,g.r.time,size,life])

# --- the guns speak ------------------------------------------------------------------------------------------------
func loose(g,gun,power,muzzle,target,axis,length,grade):
    var a=box(g)
    a.n+=1
    g.r.fired=g.r.get("fired",0)+1
    g.player.fired_at=g.r.time
    g.effect(muzzle,"gun")
    g.effects[-1].merge({"axis":axis,"element":-1,"gun":gun,"weight":[.8,.55,.42,1.6][gun-4],"h":.94*g.player.size},true)
    var s={"kind":gun,"p":muzzle,"from":muzzle,"axis":axis,"power":power,"born":g.r.time,"id":a.n,"foe":target.id,"grade":grade}
    match gun:
        SKIP:s.merge({"hop":0,"gone":0.,"span":clampf(length*.55,2.2,4.6),"rise":.9*g.player.size,"left":SHIPS[grade],"struck":[],"far":22.,"run":0.})
        FISH:s.merge({"dir":axis.angle(),"phase":0,"high":.9})
        BUBBLE:s.merge({"far":length+5.,"run":0.,"wob":g.battery.random_unit(g)*6.})
        BURST:
            length=maxf(4.,length)
            s.merge({"to":muzzle+axis*length,"time":maxf(1.35,length/8.2)})
            g.feel.shake=maxf(g.feel.shake,.20)
            # The whole ship leans away from it.
            g.player.v-=axis*.9
            g.surface.stamp(muzzle+axis*1.2,axis,3.4,2.6,5.,.8)
    a.fly.append(s)

func tick(g,dt):
    var r=g.r
    if COMPASS in r.uniques:remember(g)
    for id in [CONCH,STAR]:
        if id in r.uniques and r.time>=r.ready.get(id,4.):call_down(g,id)
    if not r.has("arms"):return
    var a=r.arms
    for s in a.fly.duplicate():
        var alive=true
        match s.kind:
            SKIP:alive=skip(g,s,dt)
            FISH:alive=hunt(g,s,dt)
            BUBBLE:alive=drift(g,s,dt)
            BURST:alive=lob(g,s)
            8:alive=fragment(g,s)
        if not alive:a.fly.erase(s)
    for w in a.whales.duplicate():
        if not breach(g,w):a.whales.erase(w)
    for s in a.stars.duplicate():
        if not falling(g,s):a.stars.erase(s)
    a.rings=a.rings.filter(func(x):return r.time-x[1]<x[3])
    for e in g.enemies:
        if e.has("bubble"):held(g,e,dt)
        elif e.get("mired",0.)>r.time:e.v*=exp(-2.2*dt)

# First ship on the way of one step: [share of the step, ship], or nothing.
func first(g,p,step,skip_ids=[]):
    var best=[2.,null]
    for e in g.enemies:
        if e.hp<=0 or e.has("yielded") or e.id in skip_ids:continue
        var t=g.collision_time(e,p,step)
        if t<best[0]:best=[t,e]
    return best if best[0]<=1. else []

func ashore(g,p):return g.constrain(p,.05).distance_to(p)>.02

func by_id(g,id):
    for e in g.enemies:
        if e.id==id and e.hp>0 and not e.has("yielded"):return e
    return null

func struck(g):g.r.connected=g.r.get("connected",0)+1

# A flat stone: down to the water, up again, each hop shorter. It goes through to the next ship.
func skip(g,s,dt):
    var go=12.5*dt
    var step=s.axis*go
    var met=first(g,s.p,step,s.struck)
    if met:
        var e=met[1]
        var at=s.p+step*met[0]
        if s.struck.is_empty():struck(g)
        else:count(g,"skips")
        s.struck.append(e.id)
        g.hit(e,s.power,-1,at,s.axis,.5)
        s.left-=1
        s.p=at
        if s.left<=0:return false
        s.power*=CARRY
        # On to whoever lies nearest ahead.
        var next=null
        var gap=9.5
        for other in g.enemies:
            if other.hp<=0 or other.has("yielded") or other.id in s.struck:continue
            var away=other.p-at
            if away.length()<gap and absf(angle_difference(s.axis.angle(),away.angle()))<1.75:
                gap=away.length()
                next=other
        if next:
            s.axis=g.lead(at,next,12.5)
            s.far=s.run+gap+3.
        else:s.far=s.run+4.2
        s.merge({"gone":0.,"span":HOP[mini(3,s.hop)],"rise":.35},true)
        ring(g,at,1.9)
        return true
    s.p+=step
    s.gone+=go
    s.run+=go
    if ashore(g,s.p):
        g.effect(s.p,"hit")
        g.effects[-1].merge({"h":.5,"surface":3,"contact":true,"axis":s.axis})
        return false
    if s.gone>=s.span:
        # Touch.
        s.gone=0.
        s.rise=0.
        s.span=HOP[mini(3,s.hop)]
        s.hop+=1
        ring(g,s.p,2.3-.3*mini(3,s.hop))
        g.effect(s.p,"skim")
        g.surface.stamp(s.p,s.axis,1.5,.8,2.,.7)
        g.powder.at(g,"skip",s.p,0.,1.+.07*s.hop)
        if s.run>=s.far or s.hop>6:
            g.effect(s.p,"spout")
            g.effects[-1].merge({"axis":s.axis,"steep":.5,"caliber":.6})
            return false
    return true

static func skip_height(s):
    var u=clampf(s.gone/s.span,0.,1.)
    return s.rise*(1.-u)+4.*(.62 if s.hop==0 and s.rise>.5 else .86*pow(.84,s.hop))*u*(1.-u)

# A swordfish: out of the gun in one leap, under, and then after the nearest enemy.
func hunt(g,s,dt):
    var age=g.r.time-s.born
    if s.phase==0:
        var u=age/.56
        s.p=s.from+s.axis*4.3*minf(1.,u)
        s.high=.9*(1.-u)+5.2*u*(1.-u)-.35*u
        if u<1.:return true
        s.phase=1
        ring(g,s.p,2.4)
        g.effect(s.p,"splash")
    if age>CHASE or ashore(g,s.p) and age>1.5:
        ring(g,s.p,1.6)
        g.effect(s.p,"skim")
        return false
    var e=by_id(g,s.foe)
    if e==null:
        e=g.near(s.p,15.)
        if e:s.foe=e.id
    var gap=9.
    if e:
        gap=s.p.distance_to(e.p)
        var want=s.p.direction_to(e.p+e.v*minf(.7,gap/SWIM)).angle()
        s.dir+=clampf(angle_difference(s.dir,want),-4.2*dt,4.2*dt)
        s.turn=lerpf(s.get("turn",0.),clampf(angle_difference(s.dir,want),-1.,1.),1.-exp(-8.*dt))
    var step=Vector2.from_angle(s.dir)*SWIM*dt
    var met=first(g,s.p,step)
    if met:
        struck(g)
        var at=s.p+step*met[0]
        g.hit(met[1],s.power,-1,at,Vector2.from_angle(s.dir),.45)
        if met[1].hp<=0:count(g,"fished")
        g.effect(at,"splash")
        ring(g,at,2.6)
        return false
    # It rises for the last yards.
    s.high=lerpf(s.high,.62 if gap<3.4 else .16+.06*sin(age*9.),1.-exp(-9.*dt))
    s.p=g.constrain(s.p+step,.1)
    if g.r.time>=s.get("foam",0.):
        s.foam=g.r.time+.07
        g.surface.stamp(s.p-Vector2.from_angle(s.dir)*.5,Vector2.from_angle(s.dir),1.9,1.0,2.,1.)
    return true

func drift(g,s,dt):
    var age=g.r.time-s.born
    var pace=9.6*(.55+.45*exp(-age*1.3))+1.2
    var e=by_id(g,s.foe)
    # Light as it is, it leans a little toward its prize.
    if e:s.axis=Vector2.from_angle(s.axis.angle()+clampf(angle_difference(s.axis.angle(),s.p.direction_to(e.p).angle()),-.9*dt,.9*dt))
    var step=s.axis*pace*dt
    var met=first(g,s.p,step)
    if met:
        struck(g)
        enfold(g,met[1],s.power,s.p+step*met[0],s.axis)
        return false
    s.p+=step
    s.run+=pace*dt
    if s.run>s.far or ashore(g,s.p):
        pop(g,s.p,1.)
        return false
    return true

func pop(g,p,size):
    ring(g,p,1.7*size,.4)
    g.effect(p,"skim")
    g.powder.at(g,"pop",p)

func enfold(g,e,power,at,axis):
    var r=g.r
    if not hit_small(e) or r.time<e.get("lift_next",0.) or e.has("bubble"):
        g.hit(e,power)
        if not e.has("fort"):e.mired=r.time+SLOW
        pop(g,at,1.3)
        return
    g.hit(e,power*.3)
    if e.hp<=0:
        pop(g,at,1.3)
        return
    count(g,"lifted")
    e.bubble=r.time+HOLD
    e.bubble_born=r.time
    e.bubble_pay=power*.7
    e.lift_next=r.time+HOLD+AGAIN
    # Hands off the helm and off the guns.
    e.snare=maxf(e.get("snare",0.),r.time+HOLD)
    e.erase("aim_at")
    e.uncork=0
    e.rush=0.
    e.reload=maxf(e.reload,1.1)
    e.v*=.15
    ring(g,e.p,3.1)
    g.surface.stamp(e.p,Vector2.RIGHT,4.,4.,3.,.8)
    g.powder.at(g,"bubble",e.p)

func lift_of(e,now):
    var age=now-e.bubble_born
    return 1.75*smoothstep(0.,.5,age)*(1.-pow(clampf((now-e.bubble+.17)/.17,0.,1.),2.))

func held(g,e,dt):
    e.v*=exp(-3.*dt)
    e.p=g.constrain(e.p+e.v*dt,1.)
    if g.r.time<e.bubble:return
    var pay=e.bubble_pay
    for key in ["bubble","bubble_born","bubble_pay"]:e.erase(key)
    g.effect(e.p,"splash")
    ring(g,e.p,4.2,.7)
    g.surface.stamp(e.p,Vector2.RIGHT,5.,5.,3.,.9)
    g.powder.at(g,"pop",e.p,2.)
    g.powder.at(g,"splash_big",e.p)
    g.hit(e,pay)

# The heavy shell.
func lob(g,s):
    var u=(g.r.time-s.born)/s.time
    s.p=s.from.lerp(s.to,minf(1.,u))
    if u<1.:return true
    var was=g.r.kills
    var done=[]
    for e in g.enemies:
        if e.p.distance_to(s.to)<CORE:done.append(e.id)
    if done:struck(g)
    g.area(s.to,CORE,s.power,0)
    g.effect(s.to,"spout")
    g.effects[-1].merge({"axis":s.axis,"steep":1.5,"caliber":1.6})
    g.signal_wave(s.to,CORE+THROW*.8,"ffb060")
    g.surface.stamp(s.to,Vector2.RIGHT,9.,9.,3.,1.)
    g.feel.shake=maxf(g.feel.shake,.26*(1.-smoothstep(8.,22.,s.to.distance_to(g.player.p))))
    g.powder.at(g,"burst",s.to,1.)
    var turn=g.battery.random_unit(g)*TAU
    # All fragments of a shell share one list of who was struck.
    var tally={"done":done,"was":was}
    for i in 7:
        var far=THROW*(1. if i%2 else .82)
        g.r.arms.fly.append({"kind":8,"p":s.to,"from":s.to,"to":s.to+Vector2.from_angle(turn+i*TAU/7.)*far,"born":g.r.time,"time":.44+.05*(i%3),"power":s.power*ECHO,"id":s.id*10+i,"n":i,"share":tally})
    return false

func fragment(g,s):
    var u=(g.r.time-s.born)/s.time
    s.p=s.from.lerp(s.to,minf(1.,u))
    if u<1.:return true
    for e in g.enemies.duplicate():
        if e.hp<=0 or e.id in s.share.done or e.p.distance_to(s.to)>=SPREAD:continue
        s.share.done.append(e.id)
        g.hit(e,s.power,0)
    # Low graphics draw three fireballs of the seven. The blow is the same.
    if s.n%3==0 or g.d.quality>0:
        g.effect(s.to,"burst")
        g.effects[-1].element=0
    ring(g,s.to,SPREAD*1.5,.5)
    if s.n==6 and g.r.kills-s.share.was>=3:count(g,"burst3")
    return false

# --- uniques ---------------------------------------------------------------------------------------------------------
func mightiest(g,reach,walls=true):
    var best=null
    for e in g.enemies:
        if e.hp<=0 or e.has("yielded") or e.p.distance_to(g.player.p)>reach or absf(e.get("sunk",0.))>.4 or e.get("fade",0.)>.5:continue
        if e.has("fort") and not walls:continue
        if best==null or e.hp>best.hp:best=e
    return best

func call_down(g,id):
    var r=g.r
    var e=mightiest(g,15.,id==STAR)
    if e==null:return
    var a=box(g)
    if id==CONCH:
        r.ready[id]=r.time+WHALE[0]
        a.whales.append({"p":e.p,"foe":e.id,"born":r.time,"go":r.time+1.15,"dir":g.player.p.direction_to(e.p).angle()+(.9 if int(a.n)%2 else -.9),"hit":false})
        a.n+=1
        g.powder.at(g,"conch",g.player.p,2.)
        g.signal_wave(g.player.p,4.,"ffd9b0")
    else:
        r.ready[id]=r.time+FALL[0]
        a.stars.append({"p":e.p,"foe":e.id,"born":r.time,"end":r.time+1.05})
        g.powder.at(g,"starfall",e.p,0.)

const UP=1.75
func breach(g,w):
    var r=g.r
    var e=by_id(g,w.foe)
    if r.time<w.go-.25 and e:w.p=e.p
    if r.time>=w.go and not w.hit:
        w.hit=true
        g.effect(w.p,"splash")
        g.effect(w.p,"spout")
        g.effects[-1].merge({"axis":Vector2.from_angle(w.dir),"steep":1.6,"caliber":1.7})
        ring(g,w.p,WHALE[2]*2.2,.8)
        g.surface.stamp(w.p,Vector2.RIGHT,8.,8.,3.,1.)
        g.feel.shake=maxf(g.feel.shake,.22)
        g.powder.at(g,"splash_big",w.p,3.,.8)
        for x in g.enemies.duplicate():
            if x.hp<=0 or x.has("fort"):continue
            var away=x.p-w.p
            if x.id==w.foe and away.length()<WHALE[2]+x.size*2.:g.hit(x,WHALE[1],-1)
            elif away.length()<WHALE[2]:g.hit(x,WHALE[1]*.4,-1)
            else:continue
            if x.hp>0 and hit_small(x) and not x.has("bubble"):
                var out=away.normalized() if away.length()>.2 else Vector2.from_angle(w.dir+PI*.5)
                x.v=out*13.
                x.swell=out*1.5
    if r.time>=w.go+UP-.45 and not w.has("down"):
        w.down=true
        var at=w.p+Vector2.from_angle(w.dir)*4.3
        g.effect(at,"splash")
        ring(g,at,5.4,.8)
        g.surface.stamp(at,Vector2.RIGHT,7.,7.,3.,1.)
        g.powder.at(g,"splash_big",at,1.,.9)
    return r.time<w.go+UP

func falling(g,s):
    var e=by_id(g,s.foe)
    if e and g.r.time<s.end-.3:s.p=e.p+e.v*.28
    if g.r.time<s.end:return true
    g.area(s.p,FALL[2],FALL[1],-1)
    g.signal_wave(s.p,4.4,"fff0a8")
    ring(g,s.p,5.2,.7)
    g.surface.stamp(s.p,Vector2.RIGHT,6.5,6.5,3.,1.)
    g.feel.shake=maxf(g.feel.shake,.2)
    return false

# The compass remembers where everyone was, ten times a second.
func remember(g):
    var r=g.r
    if r.get("rewound",false):return
    var a=box(g)
    if r.time<a.snap:return
    a.snap=r.time+.1
    var fleet={}
    for e in g.enemies:
        if e.hp>0 and not (e.boss or e.has("fort") or e.has("flagship") or e.has("dive_to")):fleet[e.id]=[e.p,e.dir]
    a.past.append([r.time,g.player.p,g.player.dir,g.player.hp,fleet])
    while a.past.size()>1 and a.past[0][0]<r.time-BACK:a.past.pop_front()

# The ship would sink: the fight runs back instead. True when it does.
func rewind(g):
    var r=g.r
    if not COMPASS in r.uniques or r.get("rewound",false) or not r.has("arms") or r.arms.past.is_empty():return false
    r.rewound=true
    var then=r.arms.past[0]
    g.player.hp=clampi(maxi(then[3],ceili(g.player.max*.25)),1,g.player.max)
    r.rewind={"t":0.,"from":g.player.p,"dir":g.player.dir}
    r.arms.fly.clear()
    g.say("La Bàn Ngược  ·  Quay lại 3 giây")
    g.powder.at(g,"rewind",g.player.p,3.)
    g.feel.shake=0.
    count(g,"rewinds")
    return true

# While it plays, nothing else moves. Shells fly back the way they came.
func rewinding(g,dt):
    var r=g.r
    if not r.has("rewind"):return false
    var w=r.rewind
    w.t+=dt
    var u=clampf(w.t/PLAY,0.,1.)
    var s=1.-smoothstep(0.,1.,u)
    var past=r.arms.past
    var at=s*(past.size()-1)
    var i=int(at)
    var a=past[i]
    var b=past[mini(i+1,past.size()-1)]
    var k=at-i
    g.player.p=a[1].lerp(b[1],k)
    g.player.dir=lerp_angle(a[2],b[2],k)
    g.player.v=Vector2.ZERO
    for e in g.enemies:
        if a[4].has(e.id) and b[4].has(e.id):
            e.p=a[4][e.id][0].lerp(b[4][e.id][0],k)
            e.dir=lerp_angle(a[4][e.id][1],b[4][e.id][1],k)
    for shot in g.shots:
        if not shot.has("mortar") and not shot.has("arrow"):shot.p-=shot.v*dt*1.4
    if u<1.:return true
    # Back. What was about to strike is gone.
    var p=g.player.p
    g.player.v=Vector2.from_angle(g.player.dir)*2.5
    for shot in g.shots.duplicate():
        if not shot.good:g.shots.erase(shot)
    for z in r.zones.duplicate():
        if z.hit>0 and z.p.distance_to(p)<z.radius+3.:r.zones.erase(z)
    for e in g.enemies:
        if e.p.distance_to(p)<5. and not e.boss and not e.has("fort"):e.v=p.direction_to(e.p)*7.
    g.grant("shield",1.8)
    r.erase("rewind")
    r.arms.flash=[p,r.time]
    r.arms.past.clear()
    g.signal_wave(p,6.5,"8ffcff")
    ring(g,p,9.,.8)
    return false

# --- pictures ----------------------------------------------------------------------------------------------------------
var film=null
var dial=null
var glow=null
var ribbon=null

func skins():
    if film:return
    film=ShaderMaterial.new()
    film.shader=preload("res://bubble.gdshader")
    glow=StandardMaterial3D.new()
    glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    glow.vertex_color_use_as_albedo=true
    glow.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    glow.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
    glow.cull_mode=BaseMaterial3D.CULL_DISABLED
    glow.no_depth_test=true

# A star brings its own light: night does not darken it.
var shine=null
func gold():
    if shine==null:
        shine=StandardMaterial3D.new()
        shine.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
        shine.vertex_color_use_as_albedo=true
        shine.vertex_color_is_srgb=true
        shine.cull_mode=BaseMaterial3D.CULL_DISABLED
    return shine

var globe=null
func bubble(g,key,p,size,h):
    skins()
    film.set_shader_parameter("clock",g.clock)
    var node=g.kings.stand(g,key,"arms_stone",p,size,h)
    if globe==null:
        globe=SphereMesh.new()
        globe.radial_segments=20
        globe.rings=11
        globe.radius=1.
        globe.height=2.
    if node.mesh!=globe:
        node.mesh=globe
        node.material_override=film
        node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return node

func bar(st,a,b,w,c):
    var n=(b-a).orthogonal().normalized()*w
    for v in [a-n,b-n,b+n,a-n,b+n,a+n]:
        st.set_color(c)
        st.add_vertex(Vector3(v.x,0.,v.y))

# Three flat pieces: the face with its twelve marks, the long hand and the short one.
func faces():
    if dial:return
    dial=[]
    for k in 3:
        var st=SurfaceTool.new()
        st.begin(Mesh.PRIMITIVE_TRIANGLES)
        var c=Color(.45,1.,1.,.85)
        if k==0:
            for i in 48:
                for w in [[1.,.022,.85],[.80,.008,.5]]:bar(st,Vector2.from_angle(i*TAU/48.)*w[0],Vector2.from_angle((i+1)*TAU/48.)*w[0],w[1],Color(c,w[2]))
            for i in 12:bar(st,Vector2.from_angle(i*TAU/12.)*(.84 if i%3 else .74),Vector2.from_angle(i*TAU/12.)*.96,.012 if i%3 else .026,c)
        else:
            var long=.74 if k==1 else .48
            bar(st,Vector2(-.12,0.),Vector2(long,0.),.020 if k==1 else .034,Color(1.,.96,.75,1.))
            for v in [Vector2(long+.12,0.),Vector2(long-.02,.07),Vector2(long-.02,-.07)]:
                st.set_color(Color(1.,.96,.75,1.))
                st.add_vertex(Vector3(v.x,0.,v.y))
        dial.append(st.commit())

func clock_face(g,p,size,turn,light):
    skins()
    faces()
    for k in 3:
        var node=g.kings.stand(g,"dial%d"%k,"arms_stone",p,size*light,.22+.01*k,[0.,turn*12.,turn][k]-PI*.5)
        if node.mesh!=dial[k]:
            node.mesh=dial[k]
            node.material_override=glow
            node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func draw(g):
    var r=g.r
    if g.mode not in ["play","pause"] or not r.has("arms"):return
    var k=g.kings
    var a=r.arms
    for s in a.fly:
        if s.p.distance_squared_to(g.player.p)>900.:continue
        var age=r.time-s.born
        match s.kind:
            SKIP:
                var node=k.stand(g,"stone%d"%(s.id%12),"arms_stone",s.p,1.45,maxf(.06,skip_height(s)))
                node.rotation=Vector3(.28,g.clock*17.,.14)
                # Two fainter stones behind it stand in for speed.
                for i in 2:
                    var back=minf(s.gone,.5*(i+1))
                    var ghost={"gone":s.gone-back,"span":s.span,"rise":s.rise,"hop":s.hop}
                    var n=k.stand(g,"stone%d_%d"%[s.id%12,i],"arms_stone",s.p-s.axis*back,.72-.26*i,maxf(.05,skip_height(ghost)))
                    n.rotation=node.rotation
            FISH:
                var node=k.stand(g,"fish%d"%(s.id%8),"arms_fish2",s.p,1.75,s.high,s.dir)
                var wag=sin(age*19.)*1.3-s.get("turn",0.)*1.2
                node.mesh=g.models.make_mesh("arms_fish%d"%clampi(roundi(2.+wag),0,4))
                if s.phase==0:node.rotation.z=.75-1.75*age/.56
                else:node.rotation.x=.12*sin(age*9.)
            BUBBLE:
                var grow=minf(1.,.35+age*2.6)
                bubble(g,"bub%d"%(s.id%10),s.p,.66*grow,.95+.16*sin(age*6.+s.wob))
            BURST:
                var u=clampf(age/s.time,0.,1.)
                var h=.95*(1.-u)+17.*u*(1.-u)
                var node=k.stand(g,"shell%d"%(s.id%6),"arms_shell",s.p,1.35,h)
                node.rotation=Vector3(age*3.1,age*2.,age*4.2)
                if g.clock>=s.get("spark",0.):
                    s.spark=g.clock+(.09 if g.d.quality else .30)
                    g.effect(s.p,"hit")
                    g.effects[-1].merge({"contact":true,"surface":g.battery.OAK,"axis":-s.axis,"h":h})
            8:
                var u=clampf(age/s.time,0.,1.)
                var node=k.stand(g,"shard%d"%(s.id%42),"arms_shard",s.p,1.5,.4+8.*u*(1.-u),s.from.direction_to(s.to).angle())
                node.rotation.z=.9-1.8*u
                node.rotation.x=g.clock*13.+s.n
    # Ships in the air.
    for e in g.enemies:
        if not e.has("bubble") or not g.views.has(e.id):continue
        var up=lift_of(e,r.time)
        var node=g.views[e.id].node
        node.position.y+=up
        node.rotation.x+=.20*sin(g.clock*3.1+e.id)
        node.rotation.z+=.13*sin(g.clock*2.3+e.id)
        if g.views[e.id].has("wake") and is_instance_valid(g.views[e.id].wake):g.views[e.id].wake.hide()
        bubble(g,"hold%d"%(e.id%12),e.p,e.size*3.35*minf(1.,.4+(r.time-e.bubble_born)*3.),up+e.size*1.15)
    for w in a.whales:whale(g,w)
    for s in a.stars:
        var u=clampf((s.end-r.time)/.62,0.,1.)
        if u<1.:
            var slant=Vector3(-.5,1.,-.34).normalized()
            var node=k.stand(g,"fallstar","arms_star",s.p,1.9,0.)
            node.material_override=gold()
            node.position+=slant*26.*u
            node.basis=Basis(Vector3.UP,.3)*Basis(Vector3.FORWARD,g.clock*9.)*Basis.from_scale(Vector3.ONE*1.9)
            if g.clock>=s.get("spark",0.):
                s.spark=g.clock+.05
                g.effect(s.p+Vector2(slant.x,slant.z)*26.*u,"hit")
                g.effects[-1].merge({"contact":true,"surface":g.battery.OAK,"axis":Vector2(-.8,-.6),"h":slant.y*26.*u})
    if r.has("rewind"):time_trail(g)
    elif a.has("flash") and r.time-a.flash[1]<.5:clock_face(g,a.flash[0],5.4*(1.+(r.time-a.flash[1])*1.6),0.,1.-(r.time-a.flash[1])*2.)
    elif ribbon:ribbon.hide()

func whale(g,w):
    var t=g.r.time-w.go
    if t<0.:return
    var u=t/UP
    var pose=clampi(int(u*5.6),0,4)
    var node=g.kings.stand(g,"whale","arms_whale%d"%pose,w.p+Vector2.from_angle(w.dir)*(5.2*u-.5),1.3,-2.5+21.*u*(1.-u)*(1.-.25*u)-2.2*smoothstep(.72,1.,u),w.dir)
    node.mesh=g.models.make_mesh("arms_whale%d"%pose)
    node.basis=Basis(Vector3.UP,-w.dir)*Basis(Vector3.BACK,1.25-2.5*u)*Basis(Vector3.RIGHT,.55*sin(u*2.6))*Basis.from_scale(Vector3.ONE*1.3)
    if g.clock>=w.get("drip",0.) and u<.8:
        w.drip=g.clock+.11
        g.effect(w.p+Vector2.from_angle(w.dir)*(4.*u-1.2),"skim")

# The way back, lit on the water and eaten by the ship as it returns.
func time_trail(g):
    var r=g.r
    var w=r.rewind
    var u=clampf(w.t/PLAY,0.,1.)
    skins()
    if ribbon==null or not is_instance_valid(ribbon):
        ribbon=MeshInstance3D.new()
        ribbon.mesh=ImmediateMesh.new()
        ribbon.material_override=glow
        ribbon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        ribbon.extra_cull_margin=60.
        g.add_child(ribbon)
    ribbon.show()
    var m=ribbon.mesh
    m.clear_surfaces()
    var past=r.arms.past
    if past.size()>2:
        m.surface_begin(Mesh.PRIMITIVE_TRIANGLES,glow)
        var here=(1.-smoothstep(0.,1.,u))*(past.size()-1)
        for i in past.size()-1:
            var a=past[i][1]
            var b=past[i+1][1]
            if a.distance_to(b)<.02:continue
            var side=(b-a).orthogonal().normalized()
            var lit=.75 if i<here else .22*(1.-u)
            # Arrow heads that point back to where it began.
            var wide=.55
            var tone=Color(.35,.95,1.,lit*(.55+.45*sin(i*.9+g.clock*16.)))
            var tip=a.lerp(b,.0)-(b-a).normalized()*.25
            for v in [tip,b+side*wide,a.lerp(b,.55),tip,a.lerp(b,.55),b-side*wide]:
                m.surface_set_color(tone)
                m.surface_add_vertex(Vector3(v.x,.18,v.y))
        m.surface_end()
    clock_face(g,g.player.p,5.4,-u*TAU*.5,minf(1.,u*5.))

func marks(g,feel):
    var r=g.r
    if not r.has("arms"):return
    for x in r.arms.rings:
        var t=clampf((r.time-x[1])/x[3],0.,1.)
        var reach=x[2]*(.25+.75*(1.-pow(1.-t,2.4)))
        feel.put(x[0],Vector2.RIGHT,Vector2.ONE*reach*2.,Color(5.,1.,-1.,(1.-t)*.95),Color(Color("f4ffff"),clampf(.42/reach,.05,.34)))
    for s in r.arms.fly:
        if s.kind==BURST:
            # Where the heavy shell will come down.
            var u=clampf((r.time-s.born)/s.time,0.,1.)
            feel.put(s.to,Vector2.RIGHT,Vector2.ONE*(CORE*2.1),Color(3.,0.,0.,.75*u),Color("ffb347"))
        elif s.kind==SKIP or s.kind==BUBBLE:feel.put(s.p,Vector2.RIGHT,Vector2.ONE*1.1,Color(9.,0.,0.,.55),Color("04222e"))
    for w in r.arms.whales:
        if r.time<w.go:
            # A shadow comes up, and bubbles round it.
            var u=clampf(inverse_lerp(w.born,w.go,r.time),0.,1.)
            feel.put(w.p,Vector2.from_angle(w.dir),Vector2(7.5,4.6)*(.35+.65*u),Color(9.,0.,w.born,.9*u),Color("03202e"))
            feel.put(w.p,Vector2.RIGHT,Vector2.ONE*WHALE[2]*2.*u,Color(5.,1.,-1.,.8),Color(Color("e9fffb"),.10))
    for s in r.arms.stars:
        var u=clampf(inverse_lerp(s.born,s.end,r.time),0.,1.)
        feel.put(s.p,Vector2.RIGHT,Vector2.ONE*FALL[2]*2.1,Color(3.,0.,0.,minf(1.,u*4.)),Color("ffe27a"))
        feel.put(s.p,Vector2.RIGHT,Vector2.ONE*FALL[2]*2.*(1.8-.8*u),Color(5.,1.,-1.,u),Color(Color("fff4c0"),.08))

func clear():
    if ribbon and is_instance_valid(ribbon):ribbon.hide()
