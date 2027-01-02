extends RefCounted
# Every weapon, salvo and ruler's blow with a look of its own, built from the bodies of pyre.gd.
# fx.look names one of these for a single effect; "shows" are the ones that go on for a while.
# Only pictures: no damage, no timing of the fight is read from here.
const ICE=[Color("bfeeff"),Color("8fd4f5"),Color("e9fbff")]
const FROST=Color("dcf6ff")
const GOLD=Color("ffcf4a")
const OIL=Color("2a2024")
const VENOM=[Color("9be04a"),Color("6fbf3a"),Color("c6f06a")]
const INK=Color("3a2060")
var pyre
var list=[]
var seats=[]

func clear():
    list.clear()
    seats.clear()

func show(kind,p,life,more={},delay=0.):
    if list.size()>40:list.pop_front()
    var s={"kind":kind,"p":p,"born":pyre.clock+delay,"until":pyre.clock+delay+life,"at":0.,"n":0}
    s.merge(more)
    list.append(s)
    return s

func tick(g):
    for s in list.duplicate():
        if pyre.clock<s.born:continue
        if pyre.clock>s.until:
            list.erase(s)
            continue
        call("do_"+s.kind,g,s,pyre.clock-s.born,clampf((pyre.clock-s.born)/maxf(.01,s.until-s.born),0.,1.))

# True at most once every gap seconds.
func due(s,gap):
    if pyre.clock<s.at:return false
    s.at=pyre.clock+gap*(1. if pyre.tier>0 else 1.8)
    s.n+=1
    return true

# ---- fire that stays on the water for a while

func seat(p,size,life,delay=0.):
    if seats.size()>=34:seats.pop_front()
    seats.append([p,size,pyre.clock+delay,pyre.clock+delay+life,pyre.dice.randf()*30.])

func burn(g,fire):
    for s in seats.duplicate():
        if pyre.clock>s[3]:
            seats.erase(s)
            continue
        if pyre.clock<s[2] or s[0].distance_squared_to(g.player.p)>600.:continue
        flame(g,fire,s[0],s[1],s[4],smoothstep(0.,.25,pyre.clock-s[2])*smoothstep(0.,.7,s[3]-pyre.clock))
    for f in g.r.get("blaze",[]):patch(g,fire,f[0],1.7,f[3],smoothstep(0.,.3,g.r.time-f[1])*smoothstep(0.,.9,f[2]-g.r.time))
    if g.r.has("sea"):
        for f in g.r.sea.fields:
            if f.kind=="fire":patch(g,fire,f.p,f.radius,f.seed,smoothstep(0.,.3,g.r.time-f.born)*smoothstep(0.,.6,f.until-g.r.time))

func flame(g,fire,p,size,seed_,much):
    if much<.05:return
    fire.feed(9000+int(seed_*90.),g.to3(p,.06),size,much,0.)

# Burning water: three or four low fires on a dark skin of oil.
func patch(g,fire,p,radius,seed_,much):
    if much<.05 or p.distance_squared_to(g.player.p)>600.:return
    for i in (3 if pyre.tier==0 else 5):
        var a=seed_*3.+i*2.4
        var out=radius*(.0 if i==0 else .42+.22*fposmod(a*3.7,1.))
        flame(g,fire,p+Vector2.from_angle(a)*out,radius*(.62 if i==0 else .42),seed_+i*1.7,much)

# A dark film that spreads, and the shine on it.
func slick(p,radius,life,tone=OIL,gain=.8):
    for i in pyre.few(6):
        var a=i*TAU/pyre.few(6)+pyre.r(-.3,.3)
        var out=Vector3(cos(a),0.,sin(a))*(radius*.50 if i else 0.)
        pyre.puff(Vector3(p.x,.06,p.y)+out*.3,out*1.7,radius*.14,radius*pyre.r(.44,.58),life,tone,gain,0.,2.4,pyre.r(0.,.12),pyre.FLAT,0.)

# ---- ice: spines that break out of the water, stand and burst

func ice(g,fx,p):
    var size=fx.get("much",1.)
    spines(Vector3(fx.p.x,0.,fx.p.y),size,fx.get("stand",1.15),pyre.few(9))
    g.powder.emit(g,"snap",fx.p,-9.,1.5,.1)
    g.surface.stamp(fx.p,Vector2.RIGHT,2.6*size,2.2*size,6.,.8)

func spines(at,size,stand,many,lean=.55):
    pyre.light(at+Vector3.UP*.5*size,2.6*size,.20,Color("9fe6ff"),.8)
    for i in many:
        var a=i*TAU/many+pyre.r(-.25,.25)
        var out=0. if i==0 else pyre.r(.28,.62)*size
        var way=Vector3(cos(a)*lean*(out/size+.1)*1.5,1.,sin(a)*lean*(out/size+.1)*1.5).normalized()
        pyre.dart(at+Vector3(cos(a)*out,-.12,sin(a)*out),way,size*pyre.r(.26,.42)*(1.25 if i==0 else 1.),size*(2.3 if i==0 else pyre.r(1.,1.75)),stand*pyre.r(.9,1.05),pyre.SPINE,ICE[i%3],1.,0.,1.,pyre.r(0.,.07) if i else 0.)
    # They burst: shards fly when the spines are gone.
    for i in pyre.few(8):
        pyre.dart(at+Vector3.UP*size*pyre.r(.3,1.3),pyre.way(pyre.r(1.,2.6),pyre.r(1.,3.4)),.09*size,.34*size,pyre.r(.5,.8),pyre.SOLID,ICE[i%3],1.,-8.,.6,stand*.86)
    for i in pyre.few(3):pyre.puff(at+pyre.way(.4*size,.1),pyre.way(1.*size,.2),.2*size,.6*size,stand*1.1,FROST,.42,0.,2.)

# The first points of a spike, while there is still time to leave.
func buds(at,radius,left):
    for k in pyre.few(7):
        var a=k*TAU/pyre.few(7)+pyre.r(-.2,.2)
        pyre.dart(at+Vector3(cos(a),-.05,sin(a))*radius*pyre.r(.25,.7),Vector3(cos(a)*.4,1.,sin(a)*.4).normalized(),.20,pyre.r(.4,.75),left+.05,pyre.SPINE,ICE[k%3],1.,0.,1.,k*.04)
    pyre.puff(at+Vector3.UP*.06,Vector3.ZERO,radius*.3,radius*.8,left+.9,Color("cfeeff"),.5,0.,1.,0.,pyre.FLAT,0.)

# ---- the eighteen unique weapons. u<n>

# 0 burning oil: a black jet, a slick that spreads, fire that runs over it.
func u0(g,fx,_p):
    var from=g.to3(g.player.p,1.1)
    var to=g.to3(fx.p,.1)
    var fly=.34
    for i in pyre.few(13):
        var d=i*.018
        var v=(to-from)/fly+Vector3.UP*4.6*fly+pyre.way(.9)
        pyre.lump_at(from,v,.10,pyre.r(.15,.26),fly,pyre.SOLID,OIL,0.,-9.2,.01,d)
    show("oil",to,3.6,{"at2":fx.p},fly)

func do_oil(g,s,t,_u):
    if s.n==0:
        s.n=1
        slick(s.at2,3.,3.5,OIL,.58)
        for i in pyre.few(12):pyre.dart(s.p,pyre.way(pyre.r(1.,2.6),pyre.r(2.,4.)),.13,.3,.6,pyre.SOLID,OIL,0.,-9.)
    if s.n==1 and t>.22:
        s.n=2
        pyre.light(s.p+Vector3.UP*.3,4.2,.3,pyre.WARM,.8)
        for i in 11:
            var ring=0 if i==0 else (1 if i<5 else 2)
            var a=i*TAU/(4. if ring==1 else 6.)+.4*ring
            seat(s.at2+Vector2.from_angle(a)*[0.,1.15,2.2][ring],[1.15,.86,.62][ring],2.9-.35*ring,[0.,.10,.26][ring])
    if t>.5 and due(s,.3):pyre.puff(s.p+pyre.way(1.4,.9),Vector3.UP*.9,.3,.75,1.5,pyre.DARK,.5,.4,1.6)

# 1 the bottle of frost: small, hard crystals. 10 the dragon's cannon: a whole bank of cold.
func u1(g,fx,_p):
    bottle(g,fx,1.)
func bottle(g,fx,size):
    var at=g.to3(fx.p,0.)
    spines(at,1.75*size,1.5,pyre.few(9))
    for k in pyre.few(6):
        var a=k*TAU/pyre.few(6)
        spines(at+Vector3(cos(a),0.,sin(a))*2.5*size,.95,1.25,4)
    for k in pyre.few(10):pyre.light(at+pyre.way(pyre.r(.3,2.5)*size,pyre.r(.5,1.9)),pyre.r(.3,.5),pyre.r(.5,1.2),Color("c8f4ff"),.9,pyre.STAR,pyre.r(.05,.7))
    g.powder.at(g,"snap",fx.p,-4.,1.5)
func u10(g,fx,_p):
    var from=g.to3(g.player.p,1.2)
    var to=g.to3(fx.p,.5)
    var way=(to-from).normalized()
    var far=from.distance_to(to)
    pyre.light(from+way,3.,.25,Color("a8ecff"),.9)
    for i in pyre.few(20):
        var v=(way+pyre.way(.16,pyre.r(-.03,.08)))*far*pyre.r(1.9,2.8)
        pyre.puff(from+way*.6,v,.16,pyre.r(.5,.95),pyre.r(.7,1.3),[FROST,Color("a9dcf5"),Color("f6feff")][i%3],.5,.1,2.5,i*.014,pyre.PUFF,.3)
        if i%2==0:pyre.dart(from+way*.6,v*1.1,.07,.42,.5,pyre.SOLID,ICE[i%3],1.,-1.,2.,i*.014)
    show("rime",g.to3(fx.p,0.),.9,{"reach":5.6},.26)
    g.powder.at(g,"snap",fx.p,-2.,1.1)

# Frost runs outward over the water and stands up as it goes.
func do_rime(_g,s,_t,u):
    var want=int(u*6.)
    while s.n<=want:
        var ring=s.reach*(.12+.88*s.n/6.)
        var many=pyre.few(3+2*s.n)
        for k in many:
            var a=(k+.5*(s.n%2))*TAU/many+pyre.r(-.12,.12)
            var at=s.p+Vector3(cos(a),0.,sin(a))*ring
            var size=pyre.r(.75,1.15)*(1.15-.07*s.n)
            for j in 2:pyre.dart(at+Vector3(j*.2,-.1,0.),Vector3(cos(a)*.5+j*.3,1.,sin(a)*.5).normalized(),size*.34,size*(1.9-.7*j),pyre.r(.9,1.3),pyre.SPINE,ICE[(k+j)%3],1.)
            if k%2==0:pyre.puff(at,Vector3(cos(a),.1,sin(a))*1.4,.2,.62,.9,FROST,.4,0.,2.)
        s.n+=1

# 6 the electric pole and 13 the trident: what they strike stands in sparks. The bolts themselves are ribbons.
func u6(g,fx,_p):
    zap(g.to3(fx.p,.6),.9)
func u13(g,fx,_p):
    # Three prongs out of the sky, a beat apart.
    var at=g.to3(fx.p,0.)
    for k in 3:show("prong",at+Vector3((k-1)*1.25,.1,(1 if k==1 else 0)*.5),.34,{"key":pyre.dice.randf()},.07*k)
    show("arcs",at,.9,{"wide":2.6})
    g.powder.at(g,"thunder",fx.p,-5.,1.2)
func zap(p,size):
    pyre.light(p,2.9*size,.16,Color("7fd4ff"),1.,pyre.STAR)
    pyre.light(Vector3(p.x,.06,p.z),4.*size,.32,Color("4fb8ff"),.8,pyre.POOL)
    for k in pyre.few(11):pyre.dart(p,pyre.way(pyre.r(1.5,4.5),pyre.r(1.,5.)),.05,.44*size,pyre.r(.25,.5),pyre.SPARK,Color("7fd8ff"),1.,-9.)
    for k in pyre.few(3):pyre.puff(p,pyre.way(.6,.8),.14,.4*size,.8,Color("cfe4ee"),.5)
func do_prong(g,s,t,_u):
    pyre.bolt(s.p+Vector3(-2.2,12.,-1.5),s.p,s.until-pyre.clock,.34,s.key,1.5)
    if s.n==0 and t>=0.:
        s.n=1
        zap(s.p+Vector3.UP*.3,1.1)
        g.feel.shake=maxf(g.feel.shake,.12)
# Small arcs that crawl over the place after the strike.
func do_arcs(_g,s,_t,u):
    if due(s,.09):s.keys=[pyre.dice.randf()*9.,pyre.r(0.,TAU),pyre.clock+.16]
    if not s.has("keys"):return
    for k in 2:
        var a=s.keys[1]+k*2.2
        var from=s.p+Vector3(cos(a),.25,sin(a))*s.wide*.3
        pyre.bolt(from,s.p+Vector3(cos(a+.6)*s.wide,.15,sin(a+.6)*s.wide),s.keys[2]-pyre.clock+.1,.3,s.keys[0]+k,.55*(1.-u*.6))

# 7 the barrel of poison: it bursts with a green slosh, then a heavy cloud lies there and bubbles.
func u7(g,fx,p):
    for i in pyre.few(5):pyre.dart(p,pyre.way(pyre.r(1.5,3.),pyre.r(3.,5.)),.12,.66,.8,pyre.SOLID,pyre.WOOD[i%3],0.,-9.)
    for i in pyre.few(12):pyre.lump_at(p,pyre.way(pyre.r(1.,3.4),pyre.r(1.5,4.)),.10,pyre.r(.12,.24),.65,pyre.SOLID,VENOM[i%3],1.,-9.)
    slick(fx.p,3.1,4.6,Color("3f7a24"),.55)
    show("venom",g.to3(fx.p,0.),4.6,{"wide":3.})
    g.powder.at(g,"wood",fx.p,-2.,.8)
func do_venom(_g,s,_t,u):
    if u<.84 and due(s,.085):
        var a=pyre.dice.randf()*TAU
        var far=sqrt(pyre.dice.randf())*s.wide
        var at=s.p+Vector3(cos(a)*far,.25,sin(a)*far)
        pyre.puff(at,Vector3(-sin(a)*.5,.35,cos(a)*.5),.30,pyre.r(.62,1.05),pyre.r(1.1,1.7),VENOM[s.n%3].lightened(pyre.r(.0,.25)),.56,.12,1.2,0.,pyre.PUFF,.35)
        if s.n%3==0:pyre.lump_at(at,Vector3.UP*.9,.05,pyre.r(.10,.20),pyre.r(.5,.8),pyre.SOLID,Color("dcff8a"),1.,.4,1.)

# 9 the Kraken's own ink: it gushes up black, arms close round the prey.
func u9(g,fx,p):
    ink_burst(Vector3(p.x,0.,p.z),1.2)
    slick(fx.p,3.6,3.4,INK,.6)
    for k in 3:show("arm",g.to3(fx.p,0.),1.9,{"turn":k*TAU/3.+.5,"key":"grip%d_%d"%[int(fx.seed*900.),k]},.06*k)
    g.powder.at(g,"splash_big",fx.p,-3.,.7)
func ink_burst(at,size):
    for i in pyre.few(14):pyre.lump_at(at,pyre.way(pyre.r(.6,2.6),pyre.r(3.,6.4))*sqrt(size),.14*size,pyre.r(.2,.42)*size,pyre.r(.7,1.),pyre.SOLID,[INK,Color("5c3390"),Color("2c1850")][i%3],1.,-9.,.5)
    for i in pyre.few(7):pyre.puff(at+Vector3.UP*.3,pyre.way(pyre.r(1.,2.4),pyre.r(.3,1.3))*size,.3*size,pyre.r(.6,1.)*size,pyre.r(.9,1.5),Color("4a2a6c"),.58,-.1,2.4)
func do_arm(g,s,_t,u):
    var way=Vector2.from_angle(s.turn)
    var at=Vector2(s.p.x,s.p.z)-way*2.9
    if not g.extras.has(s.key):
        g.extras[s.key]=g.abyss.Rigged.tentacle(1)
        g.add_child(g.extras[s.key])
    var arm=g.extras[s.key]
    g.visual_extra(s.key,"",at,1.,-.5,s.turn)
    arm.scale=Vector3.ONE*.92
    g.abyss.Rigged.lash(arm,g.abyss.whip(smoothstep(0.,.25,u),smoothstep(.28,.45,u)*.8,smoothstep(.72,1.,u),u*3.),1.,0.)
    g.abyss.wet(g,arm)
    if s.n==0:
        s.n=1
        pyre.chips(g.to3(at),Vector3.ZERO,pyre.few(6),.8,[Color("dff8ff"),Color("b9e6f2")],.7)

# 11 the Phoenix's flame thrower: a stream from the bow that fans out and sets alight whatever it licks.
func u11(g,fx,_p):
    show("stream",g.to3(g.player.p,1.1),.75,{"turn":(fx.p-g.player.p).angle()-g.player.dir,"far":minf(10.5,g.player.p.distance_to(fx.p)+2.5)})
    g.powder.at(g,"burst",g.player.p,-7.,1.5)
func do_stream(g,s,t,u):
    var aim=g.player.dir+s.turn*(1. if absf(s.turn)<1.15 else 1.15/absf(s.turn))
    var from=g.to3(g.player.p+Vector2.from_angle(aim)*g.player.size*2.2,1.)
    var want=int(t*(95. if pyre.tier>0 else 45.))
    while s.n<want:
        s.n+=1
        var a=aim+sin(t*19.)*.16+pyre.r(-.15,.15)
        var v=g.to3(Vector2.from_angle(a))*s.far*pyre.r(1.5,1.95)
        pyre.lump_at(from,v+Vector3.UP*pyre.r(-.2,.7),.14,pyre.r(.5,.9),pyre.r(.45,.66),pyre.FIRE,Color.WHITE,1.10,1.1,1.3)
        if s.n%4==0:pyre.puff(from+v*.28,v*.24+Vector3.UP,.2,.6,1.1,pyre.DARK,.42,.6,1.8,.25,pyre.SOOT)
        if s.n%5==0:pyre.dart(from,v*1.3+Vector3.UP*2.,.05,.5,.5,pyre.SPARK,pyre.WARM,1.,-5.,.8)
    if u<.5:pyre.light(from,2.2,.08,pyre.WARM,.6)
func lick(g,fx,_p):
    # What the stream has touched: three small fires along the hull, no blast.
    for k in 3:show("hullfire",fx.p,2.2,{"who":fx.get("who",-1),"along":(k-1)*1.3,"side":pyre.r(-.4,.4)},.12*k+.12)
func do_hullfire(g,s,_t,u):
    if not g.views.has(s.who) or not due(s,.10):return
    var node=g.views[s.who].node
    var at=node.to_global(Vector3(s.along,1.05,s.side))
    pyre.lump_at(at,g.to3(g.views[s.who].get("v",Vector2.ZERO))+Vector3(pyre.r(-.2,.2),pyre.r(.9,1.6),0.),.12,pyre.r(.24,.40)*(1.-.6*u),.42,pyre.FIRE,Color.WHITE,1.16,.8,1.)
    if s.n%4==0:pyre.puff(at,Vector3.UP,.12,.36,.9,pyre.DARK,.45,.5,1.6,.1,pyre.SOOT)

# The quiet ones: 4 mirror, 5 skull flag, 8 shark jaw, 12 lantern, 14 scale. Each leaves one small sign on the ship when it works.
func mirror(g,fx,p):
    var n=g.to3(fx.get("axis",Vector2.RIGHT))
    pyre.light(p,2.4,.24,Color("bdf6ff"),1.,pyre.STAR)
    for k in 8:
        var a=k*TAU/8.
        var side=Vector3(-n.z,0.,n.x)*cos(a)+Vector3.UP*sin(a)
        pyre.dart(p,(side+n*.3).normalized(),.10,.8,.3,pyre.SPINE,Color("c9fbff"),1.)
    for k in pyre.few(6):pyre.dart(p,n*pyre.r(2.,5.)+pyre.way(1.2,pyre.r(0.,2.)),.05,.3,.4,pyre.SPARK,Color("a8f2ff"))
func dread(_g,_fx,p):
    # The flag frightens: a skull of bone-coloured smoke rises over the one that strikes its colours.
    var up=Vector3(0.,1.25,0.)
    var at=p+Vector3.UP*.9
    var front=Vector3(0.,.743,.669)
    for k in pyre.few(6):pyre.puff(at-front*.5+pyre.way(.6),up*.8+pyre.way(.5),.3,.75,1.3,Color("2f2838"),.62,.1,1.2)
    for q in [[0.,.30,.66],[-.20,.18,.50],[.20,.18,.50],[0.,-.26,.38],[-.16,-.36,.24],[.16,-.36,.24]]:
        pyre.lump_at(at+pyre_right*q[0]+pyre_up*q[1],up,.12,q[2],1.25,pyre.SOLID,Color("efe6cf"),1.,0.,.3)
    for k in [-1.,1.]:
        pyre.lump_at(at+front*.52+pyre_right*.24*k+pyre_up*.18,up,.05,.19,1.25,pyre.SOLID,Color("1a1420"),0.,0.,.3)
        pyre.light(at+front*.8+pyre_right*.24*k+pyre_up*.18,.42,1.1,Color("ff4a3a"),1.,pyre.ROUND,.15,up,0.,0.)
    pyre.lump_at(at+front*.5-pyre_up*.06,up,.02,.08,1.25,pyre.SOLID,Color("1a1420"),0.,0.,.3)
func bite(_g,_fx,p):
    # Two curved rows of teeth fly together and clash.
    var at=p+Vector3.UP*.7
    for k in 9:
        var a=PI*(k+.5)/9.
        var big=.26+.14*sin(a)
        for side in [-1.,1.]:
            var from=at+pyre_right*cos(a)*1.25+pyre_up*side*(.55+.75*sin(a))
            pyre.dart(from,-pyre_up*side*(.5+.75*sin(a))/.20,big,big*2.3,.34,pyre.SOLID,Color("fff6e0") if k%2 else Color("e9dcc0"),1.,0.,.9)
    pyre.light(at,2.6,.16,Color("fff6e0"),1.,pyre.STAR,.19)
    for k in pyre.few(12):pyre.dart(at,pyre.way(2.6,pyre.r(2.,4.6)),.09,.40,.6,pyre.SOLID,Color("dff8ff"),.9,-9.,.6,.19)
func wisp(g,fx,p):
    for k in pyre.few(8):pyre.puff(p+pyre.way(.5),pyre.way(.5,1.5),.14,.36,1.3,Color("a8ffd8"),.55,.3,1.4,k*.05)
    pyre.light(p+Vector3.UP*.8,2.6,.8,Color("7dffc4"),.9)
func scale(g,fx,p):
    for k in 7:
        var a=k*TAU/7.
        pyre.dart(p+Vector3(cos(a)*1.1,.2,sin(a)*1.1),Vector3(0.,2.6,0.),.34,.62,.9,pyre.SOLID,Color("4fd8b8"),1.,-.8,.8,k*.04)
    pyre.light(p+Vector3.UP,2.6,.3,Color("7ff0d0"),.9,pyre.STAR)

# ---- the salvos. The nine shells are the same for all; this is the gesture of the hull that throws them.

func salvo(g,id):
    var p=g.to3(g.player.p,1.)
    var size=g.player.size
    match id:
        0:show("mend",p,1.3)
        5:show("bastion",p,1.0)
        8:hooks(g)
        10:show("dragon",p,1.15,{"turn":g.player.dir})
        11:show("wraith",p,2.5)
        12:
            pyre.light(p,7.,.35,Color("ff3324"),1.,pyre.STAR)
            for k in 14:
                var a=k*TAU/14.
                pyre.dart(Vector3(p.x,.1,p.z)+Vector3(cos(a),0.,sin(a))*size*2.,Vector3(cos(a),.55,sin(a)).normalized(),.62,3.9 if k%2 else 2.6,.6,pyre.SPINE,Color("d8202c") if k%2 else Color("7a1230"),.6,0.,1.,.012*k)
            show("rage",p,6.)
        15:show("flares",p,1.9)
        16:
            show("rime",Vector3(p.x,0.,p.z),.75,{"reach":9.})
            pyre.light(p,6.,.3,Color("a8ecff"),1.,pyre.STAR)
            for k in pyre.few(12):
                var a=k*TAU/pyre.few(12)
                pyre.puff(p+Vector3(cos(a),0.,sin(a))*size*2.,Vector3(cos(a)*7.,.3,sin(a)*7.),.35,1.,1.1,FROST,.5,0.,1.8)
        21:show("gold",p,2.1)

func side_spot(g,along,side,high=1.):
    return g.to3(g.player.p+Vector2(along*2.1,side*.95).rotated(g.player.dir)*g.player.size,high)

# Wooden Boat: planks and patches fly in from the sea and nail themselves on, a green glint for each.
func do_mend(g,s,_t,u):
    if u>.62 or not due(s,.045):return
    var fly=.42
    var side=1. if s.n%2 else -1.
    var to=side_spot(g,pyre.r(-1.,1.),side*.7,pyre.r(.5,1.1))+g.to3(g.player.v)*fly
    var from=to+g.to3(Vector2(pyre.r(-1.5,1.5),side*pyre.r(2.4,3.8)).rotated(g.player.dir))
    from.y=.1
    var v=(to-from)/fly+Vector3.UP*4.5*fly
    if s.n%4==0:pyre.lump_at(from,v,.48,.48,fly,pyre.SOLID,Color("efe4c8"),0.,-9.,.01)
    else:pyre.lump_at(from,v,.95,.95,fly,pyre.PLANK,pyre.WOOD[s.n%3],0.,-9.,.01)
    pyre.light(to,2.2,.36,Color("9dff8c"),1.,pyre.STAR,fly)
    for k in 2:pyre.dart(to,pyre.way(1.6,2.4),.04,.24,.3,pyre.SPARK,Color("ffd27a"),1.,-8.,.6,fly)
    pyre.light(to,1.,.9,Color("7dff9a"),.9,pyre.ROUND,fly+.1,g.to3(g.player.v)+Vector3.UP*1.3)

# Fortress: every port on both sides, bow to stern, until a bank of smoke stands on each hand.
func do_bastion(g,s,t,_u):
    while s.n<14 and t>s.n*.055:
        var side=1. if s.n%2 else -1.
        var at=side_spot(g,1.-int(s.n/2)*.333,side,.9)
        var axis=g.to3(Vector2(0.,side).rotated(g.player.dir))
        pyre.light(at+axis*.6,2.8,.16,pyre.WARM,1.)
        pyre.dart(at,axis,.60,3.9,.24,pyre.FLARE,pyre.WARM)
        for k in [-1.,1.]:pyre.dart(at,(axis+Vector3.UP*.3*k+g.to3(Vector2(k*.3,0.).rotated(g.player.dir))).normalized(),.2,1.5,.17,pyre.FLARE,pyre.WARM)
        for k in 2:pyre.lump_at(at+axis*(.4+.5*k),axis*(4.-k),.22,.5,.32,pyre.FIRE,Color.WHITE,1.28,.5,3.)
        for k in pyre.few(3):pyre.puff(at+axis*(.5+.5*k),axis*(5.2-1.1*k),.28,pyre.r(.62,.9),pyre.r(1.3,1.9),pyre.SMOKE.lightened(.16),.6,.25,2.3,.03+.03*k,pyre.SOOT)
        s.n+=1

# Corsair: hooks on ropes bite the nearest ships, and what was in their holds comes flying back.
func hooks(g):
    var prey=g.enemies.filter(func(e):return e.p.distance_to(g.player.p)<14.)
    prey.sort_custom(func(a,b):return a.p.distance_squared_to(g.player.p)<b.p.distance_squared_to(g.player.p))
    for e in prey.slice(0,5):show("hook",g.to3(e.p,.9*e.size),1.25,{"who":e.id,"long":e.size})
    var p=g.to3(g.player.p,1.6)
    for k in pyre.few(8):pyre.puff(p+pyre.way(1.2),pyre.way(1.,1.2),.3,.6,1.,Color("2c2630"),.6,.3,2.)
func do_hook(g,s,t,u):
    if g.views.has(s.who) and t<.9:s.p=g.to3(g.views[s.who].p,.9*s.long)
    var from=g.to3(g.player.p,1.3)
    var out=smoothstep(0.,.24,t)*(1.-smoothstep(.82,1.,u))
    var tip=from.lerp(s.p,out)
    var pts=[]
    for k in 25:
        var x=k/24.
        pts.append(from.lerp(tip,x)+Vector3.UP*(sin(PI*x)*(1.6*(1.-smoothstep(.2,.4,t))-.25)))
    pyre.cord(pts,.07,Color("d8b27a"))
    for k in [-1.,0.,1.]:pyre.cord([tip,tip+(tip-from).normalized().rotated(Vector3.UP,k*.7)*.7+Vector3.UP*.1],.11,Color("3a3f4a"))
    if s.n==0 and t>.24:
        s.n=1
        pyre.chips(s.p,Vector3.ZERO,pyre.few(6),.8)
        pyre.light(s.p,1.6,.12,Color("ffe9a8"),1.,pyre.STAR)
    if t>.3 and t<.95 and due(s,.07):
        var fly=.5
        var to=from+g.to3(g.player.v)*fly
        var v=(to-s.p)/fly+Vector3.UP*4.5*fly
        coin(s.p+pyre.way(.5),v,fly,-9.,.01)
func coin(at,v,life,pull=-9.,drag=.4,delay=0.):
    pyre.lump_at(at,v,.25,.25,life,pyre.COIN,GOLD if pyre.dice.randf()<.7 else Color("ffe69a"),1.,pull,drag,delay)
    if pyre.dice.randf()<.35:pyre.light(at,.55,life,Color("ffe28a"),.9,pyre.STAR,delay,v,0.,pull)

# Fire Dragon: a ring of fire leaves the hull, runs out over the water and stays burning where it ends.
func do_dragon(g,s,_t,u):
    var want=int(u*9.)
    while s.n<want:
        s.n+=1
        var reach=g.player.size*1.4+s.n*.72
        var many=pyre.few(8+2*s.n)
        for k in many:
            var a=(k+.5*(s.n%2))*TAU/many
            var out=Vector3(cos(a),0.,sin(a))
            pyre.lump_at(s.p*Vector3(1,0,1)+out*reach+Vector3.UP*.3,out*3.5+Vector3.UP*pyre.r(1.,2.),.3,pyre.r(.5,.8),pyre.r(.36,.5),pyre.FIRE,Color.WHITE,1.12,1.,2.2)
            pyre.dart(s.p*Vector3(1,0,1)+out*(reach+.2)+Vector3.UP*.3,out*2.2+Vector3.UP*pyre.r(3.4,5.)+pyre.way(.6),pyre.r(.5,.8),pyre.r(1.5,2.3),pyre.r(.38,.52),pyre.FIRE,Color.WHITE,1.08,.5,1.6)
            if k%3==0:pyre.dart(s.p*Vector3(1,0,1)+out*reach,out*6.+Vector3.UP*4.,.06,.5,.5,pyre.SPARK,pyre.WARM,1.,-9.)
            if k%4==0:pyre.puff(s.p*Vector3(1,0,1)+out*reach+Vector3.UP*.8,out*2.+Vector3.UP,.3,.8,1.2,pyre.DARK,.45,.5,2.,.2,pyre.SOOT)
        if s.n==8:
            for k in 12:seat(Vector2(s.p.x,s.p.z)+Vector2.from_angle(k*TAU/12.)*(reach+.3*(k%2)),pyre.r(.42,.6),pyre.r(1.5,2.3))
    if s.n==1:pyre.light(s.p,9.,.5,pyre.WARM,.9,pyre.POOL)

# Ghost: pale mist clings to a hull that is no longer quite there. The hull itself fades in paint.gdshader.
func do_wraith(g,s,_t,u):
    if u>.9 or not due(s,.07):return
    var side=1. if s.n%2 else -1.
    var at=side_spot(g,pyre.r(-1.3,1.2),side*pyre.r(.5,1.1),pyre.r(.15,.7))
    pyre.puff(at,g.to3(g.player.v)*.55+Vector3(0.,pyre.r(.3,.9),0.),.24,pyre.r(.5,.8),pyre.r(.9,1.4),[Color("cfeee6"),Color("a4d8d2"),Color("e8fbf6")][s.n%3],.36,.15,.9)
    if s.n%4==0:pyre.light(at+Vector3.UP,.5,.9,Color("8dffdc"),.9,pyre.ROUND,0.,g.to3(g.player.v)*.6+Vector3(pyre.r(-.5,.5),1.2,0.))

# Demon: as long as it reloads in a fury, red flame licks up its sides.
func do_rage(g,s,_t,u):
    if not due(s,.06):return
    var side=1. if s.n%2 else -1.
    var at=side_spot(g,pyre.r(-1.2,1.3),side,pyre.r(.3,.8))
    var push=g.to3(g.player.v)
    pyre.lump_at(at,push+Vector3.UP*pyre.r(1.4,2.4),.16,pyre.r(.42,.68)*(1.-.4*u),.5,pyre.FIRE,Color("ff3040"),1.1,.8,.8)
    if s.n%3==0:pyre.dart(at,push+Vector3.UP*3.+pyre.way(.6),.04,.4,.5,pyre.SPARK,Color("ff4a50"),1.,0.,.6)
    if s.n%6==0:pyre.light(g.to3(g.player.p,.06),g.player.size*6.5,.45,Color("ff2a2a"),.55,pyre.POOL,0.,push)

# Admiral: three signal rockets climb and break into stars, and the second salvo answers them.
func do_flares(g,s,t,_u):
    while s.n<3 and t>s.n*.16:
        var k=s.n
        s.n+=1
        var from=g.to3(g.player.p,2.)
        var tone=[Color("6fc8ff"),Color("fff2c4"),Color("ffc23a")][k]
        var v=Vector3((k-1)*4.3,5.6,-.4)+g.to3(g.player.v)
        pyre.light(from,.95,.72,tone,1.,pyre.STREAK,0.,v,3.2,-3.)
        for j in pyre.few(9):
            var x=j*.065
            pyre.puff(from+v*x+Vector3.UP*-1.5*x*x,pyre.way(.15),.14,.42,1.,pyre.PALE,.6,.1,1.5,x)
        var top=from+v*.72/(1.+.4*.72)+Vector3.UP*-1.5*.52
        star_shell(top,tone,.70,1.5)
func star_shell(top,tone,delay,size):
    pyre.light(top,4.6*size,.22,tone,1.,pyre.STAR,delay)
    for j in pyre.few(20):
        var a=j*TAU/pyre.few(20)
        var v=(pyre_right*cos(a)+pyre_up*sin(a))*pyre.r(3.6,6.)*size
        pyre.light(top,.34*size,pyre.r(.7,1.),tone if j%3 else Color("fffbe0"),1.,pyre.STREAK,delay,v,1.1*size,-2.6)
var pyre_right=Vector3.RIGHT
var pyre_up=Vector3(0.,.743,-.669)

# Golden rain: a fountain of coins from the deck, then they come down all round.
func do_gold(g,s,t,u):
    if s.n==0:pyre.light(g.to3(g.player.p,1.4),5.,.4,Color("ffd25a"),1.,pyre.STAR)
    if u>.72 or not due(s,.03):return
    if t<.4:
        var p=g.to3(g.player.p,1.4)
        coin(p,pyre.way(pyre.r(1.5,3.6),pyre.r(7.,10.))+g.to3(g.player.v),1.3)
    var a=pyre.dice.randf()*TAU
    var at=g.to3(g.player.p+g.player.v*.5+Vector2.from_angle(a)*sqrt(pyre.dice.randf())*7.,8.)
    coin(at,Vector3(0.,-5.,0.),.92,-8.)
    pyre.light(at-Vector3.UP*7.8,.7,.3,Color("ffe28a"),.9,pyre.STAR,.9)

# ---- the whirlwind: planks and foam that ride round it. Its body is squall.gdshader.

var gale=[0.,0.]
func whirl(center,power,hostile,j):
    if power<.2 or pyre.clock<gale[j] and gale[j]-pyre.clock<1.:return
    gale[j]=pyre.clock+(.09 if pyre.tier>0 else .2)
    var at=Vector3(center.x,0.,center.y)
    var tone=[Color("e9fbff"),Color("bfe6ee")] if not hostile else [Color("ffd0ee"),Color("c79cf0")]
    var life=pyre.r(1.3,1.9)
    if pyre.dice.randf()<.34:pyre.cast(1,at,Vector3(pyre.r(.7,1.2),pyre.r(3.6,5.4),pyre.r(4.,6.)),.18,.18,life,pyre.ORBIT,pyre.WOOD[pyre.dice.randi()%3],0.,0.,1.,pyre.r(.6,1.15))
    else:pyre.cast(0,at,Vector3(pyre.r(.7,1.4),pyre.r(2.6,5.6),pyre.r(4.5,7.)),.10,.20,life,pyre.ORBIT,tone[pyre.dice.randi()%2],1.)

# ---- what the rulers and beasts throw

# From a mouth, for half a second: frost, fire or ink. It leaves its trace on the water under it.
func breath(g,s,kind,from):
    show("breath",from,.62,{"kind2":kind,"root":s.p,"turn":s.dir,"far":s.span,"wide":s.wide})
func mouth(g,at,high=2.4):
    for e in g.enemies:
        if e.boss and g.views.has(e.id) and g.views[e.id].has("deep") and g.views[e.id].deep.has("mouth"):return g.views[e.id].deep.mouth
    return g.to3(at,high)
func do_breath(g,s,t,u):
    var want=int(t*(120. if pyre.tier>0 else 55.))
    var root=Vector2(s.p.x,s.p.z)
    var goal_far=s.far-root.distance_to(s.root)
    while s.n<want:
        s.n+=1
        var a=s.turn+s.wide*(sin(s.n*2.4)*.55+pyre.r(-.42,.42))
        var goal=g.to3(root+Vector2.from_angle(a)*goal_far*pyre.r(.55,1.),.2)
        var fly=pyre.r(.42,.60)
        var v=(goal-s.p)/fly*1.35
        match s.kind2:
            "ice":
                pyre.puff(s.p,v,.22,pyre.r(.9,1.5),fly+.35,[FROST,Color("a9dcf5"),Color("f8feff")][s.n%3],.56,.1,1.3,0.,pyre.PUFF,.3)
                if s.n%2==0:pyre.dart(s.p,v*1.05,.11,.7,fly,pyre.SOLID,ICE[s.n%3],1.,0.,1.3)
            "fire":
                pyre.lump_at(s.p,v,.2,pyre.r(.6,1.1),fly+.1,pyre.FIRE,Color.WHITE,1.14,.8,1.3)
            "ink":
                pyre.lump_at(s.p,v*.8+Vector3.UP*3.,.16,pyre.r(.28,.5),fly+.1,pyre.SOLID,[INK,Color("5c3390"),Color("2c1850")][s.n%3],1.,-7.,.5)
                if s.n%4==0:pyre.puff(s.p,v*.9,.2,.9,fly+.3,Color("3d2460"),.6,0.,1.2)
        if s.n%7==0 and s.kind2=="ice":
            # Rime where the cone has passed.
            var at=Vector3(goal.x,0.,goal.z).lerp(Vector3(s.p.x,0.,s.p.z),pyre.r(0.,.55))
            pyre.puff(at+Vector3.UP*.06,Vector3.ZERO,.3,pyre.r(.9,1.5),2.3,Color("d4f1ff"),.66,0.,1.,.35,pyre.FLAT,0.)
            for j in 2:pyre.dart(at+Vector3(j*.3,-.1,.1),Vector3(pyre.r(-.4,.4),1.,pyre.r(-.4,.4)).normalized(),pyre.r(.28,.44),pyre.r(.8,1.5),pyre.r(1.2,1.7),pyre.SPINE,ICE[j],1.,0.,1.,.35)
    if u<.7:pyre.light(s.p,2.6,.08,{"ice":Color("a8ecff"),"fire":pyre.WARM,"ink":Color("7a4ab8")}[s.kind2],.6)

# Ink that lies on the water: dark lobes with a thicker rim, creeping outward as long as it lasts.
func inkpool(f):
    var at=Vector3(f.p.x,.06,f.p.y)
    var life=f.until-f.born
    for i in 9:
        var a=i*TAU/8.+f.seed
        var out=Vector3(cos(a),0.,sin(a))*(0. if i==8 else f.radius*.62)
        pyre.puff(at+out*.25,out*.55,f.radius*.16,f.radius*(.72 if i==8 else .44),life,Color("54309a") if i<8 else Color("6a40b4"),.78,0.,.8,i*.03,pyre.FLAT,0.)
    for i in pyre.few(7):
        var a=i*TAU/7.+f.seed+.3
        pyre.puff(at+Vector3(cos(a),.03,sin(a))*f.radius*.6,Vector3(cos(a),0.,sin(a))*.35,.12,f.radius*.16,life*.9,Color("2b1554"),.92,0.,.9,.35+i*.04,pyre.FLAT,0.)
    ink_burst(Vector3(f.p.x,0.,f.p.y),.8)

# A lane that burns: the flame runs down it, and low fires stay behind.
func sweep(g,fx,p):
    var at=Vector3(p.x,.1,p.z)
    var d=fx.get("wait",0.)
    for i in pyre.few(5):pyre.lump_at(at+pyre.way(.8),pyre.way(.9,pyre.r(2.6,5.)),.2,pyre.r(.35,.65),pyre.r(.4,.62),pyre.FIRE,Color.WHITE,1.18,.8,1.8,d+pyre.r(0.,.08))
    for i in pyre.few(6):pyre.dart(at+pyre.way(.9),pyre.way(.9,pyre.r(3.5,6.5)),pyre.r(.4,.7),pyre.r(1.3,2.3),pyre.r(.36,.58),pyre.FIRE,Color.WHITE,1.12,.8,1.8,d+pyre.r(0.,.08))
    for i in pyre.few(3):pyre.puff(at+Vector3.UP*1.2,pyre.way(.5,1.6),.3,.85,1.3,pyre.SMOKE,.5,.5,1.8,d+.25,pyre.SOOT)
    for i in pyre.few(4):pyre.dart(at,pyre.way(1.8,pyre.r(4.,7.)),.06,.5,.6,pyre.SPARK,pyre.WARM,1.,-9.,.6,d)
    pyre.light(at,3.6,.4,pyre.WARM,.6,pyre.POOL,d)
# A burning feather comes down ahead of the fire.
func feather(at):
    var v=Vector3(pyre.r(-1.2,1.2),-5.2,pyre.r(-.6,1.))
    var tone=[Color("ff7a1e"),Color("ffc23a"),Color("e0361c")][pyre.dice.randi()%3]
    pyre.dart(at,v,.30,1.25,1.05,pyre.SOLID,tone,1.,1.6,.3)
    pyre.light(at,.8,1.05,pyre.WARM,.8,pyre.ROUND,0.,v,0.,1.6)
    for k in 3:pyre.lump_at(at-v*.05*k,v*.7,.10,.17,.4,pyre.FIRE,Color.WHITE,1.05,.6,1.,.12*k)
    pyre.dart(at+v*.9,pyre.way(1.,1.5),.04,.25,.3,pyre.SPARK,pyre.WARM,1.,-6.,.6,.95)

# A stone that came down burning.
func crash(g,fx,_p):
    var at=g.to3(fx.p,.1)
    pyre.light(at+Vector3.UP*.3,3.,.16,pyre.WARM,.9)
    for i in pyre.few(5):pyre.lump_at(at,pyre.way(pyre.r(.6,1.6),pyre.r(1.5,3.)),.2,pyre.r(.3,.6),pyre.r(.35,.5),pyre.FIRE,Color.WHITE,1.16,.8,2.4)
    for i in pyre.few(8):pyre.lump_at(at,pyre.way(pyre.r(1.,2.8),pyre.r(3.,6.)),.22,.16,pyre.r(.7,1.),pyre.EMBER,Color("3a2c30"),1.,-9.,.5)
    for i in pyre.few(6):pyre.puff(at,pyre.way(pyre.r(.5,1.4),pyre.r(.8,2.2)),.25,pyre.r(.6,1.),pyre.r(1.,1.6),[Color("f1ece4"),pyre.SMOKE][i%2],.6,.5,2.,.08)
    for i in pyre.few(8):pyre.dart(at,pyre.way(pyre.r(.8,2.2),pyre.r(3.,5.5)),.10,.5,.6,pyre.SOLID,Color("dff6ff"),.9,-9.)
# A tail for something that burns as it falls.
func ember_tail(at,v,size):
    pyre.lump_at(at,v*.25,.16*size,.34*size,.34,pyre.FIRE,Color.WHITE,1.06,.6,1.)
    pyre.puff(at,v*.1+Vector3.UP*.4,.16*size,.42*size,.95,pyre.DARK,.55,.3,1.4,.08,pyre.SOOT)

# A falling star: white heart, a tail that thins to nothing, sparks that stay behind.
func star(g,at:Vector3,slant:Vector3,size,tone,key=0):
    var tail=[]
    var wide=[]
    for k in 8:
        var x=k/7.
        tail.append(at+slant*(x*6.8*size)+Vector3(sin(g.clock*17.+k*1.4+key),0.,0.)*.10*x*size)
        wide.append(size*(.52*pow(1.-x,1.25)+.015)*(.35 if k==0 else 1.))
    pyre.ribbon(tail,wide,Color(tone,.95),.34)
    pyre.beam(at,at+slant*3.2*size,.20*size,Color("fff8e0"),.6,.01)
    pyre.light(at,2.6*size,.06,tone,.9)
    pyre.light(at,1.9*size,.06,Color("fff6d8"),1.,pyre.STAR)
    if pyre.clock>=sparkle:
        sparkle=pyre.clock+.03
        pyre.light(at+slant*pyre.r(.3,2.4)*size,.34*size,pyre.r(.4,.8),tone.lightened(.3),1.,pyre.STAR,0.,slant*2.+pyre.way(1.2),0.,-3.)
    elif sparkle-pyre.clock>.1:sparkle=0.
var sparkle=0.
func starfall(g,fx,_p):
    var at=g.to3(fx.p,.2)
    var tone=fx.get("tone",Color("ffe08a"))
    pyre.light(at+Vector3.UP*.3,5.,.24,tone,1.,pyre.STAR)
    pyre.light(at,5.6,.6,tone,.8,pyre.POOL)
    for i in pyre.few(16):
        var v=pyre.way(pyre.r(2.,5.),pyre.r(2.,6.5))
        pyre.light(at,.16,pyre.r(.5,.9),tone.lightened(.25 if i%2 else 0.),1.,pyre.STREAK,0.,v,.8,-9.)
    for i in pyre.few(6):pyre.dart(at,pyre.way(pyre.r(1.,2.4),pyre.r(3.,5.)),.13,.4,.8,pyre.SOLID,tone,1.,-9.)
    for i in pyre.few(6):pyre.puff(at,pyre.way(pyre.r(1.4,2.6),pyre.r(.3,1.2)),.25,pyre.r(.5,.8),pyre.r(.7,1.1),Color("f2f6ff"),.55,0.,2.2)
func steam(at,many=4):
    for i in pyre.few(many):pyre.puff(at+pyre.way(.5),pyre.way(.7,pyre.r(1.,2.2)),.2,pyre.r(.55,.95),pyre.r(.7,1.2),Color("f4f2ea"),.5,.4,1.6)

# ---- the crate or the pearl that is left behind

var prize_skin=null
func prize(g,c,id):
    var beast=c.get("sea",false)
    var rock=sin(g.clock*1.9+c.p.x)
    var lift=.09*sin(g.clock*2.+c.p.y)
    if beast:
        var t=g.tidings
        t.put(g,"clam%d"%id,"shell",c.p,.78,.10+lift,PI*.5)
        var lid=t.put(g,"clamlid%d"%id,"lid",c.p-Vector2(0.,.60),.78,.16+lift,PI*.5)
        lid.rotation.z=.95+.12*rock
        t.put(g,"clamgem%d"%id,"gem",c.p,.78,.14+lift)
    else:
        g.visual_extra(id,"cargo",c.p,1.,.05+lift,.36+.05*rock)
        var node=g.extras[id]
        node.rotation.x=.11*rock
        node.rotation.z=.09*sin(g.clock*1.5+c.p.y)
        if prize_skin==null or not is_instance_valid(prize_skin):
            prize_skin=g.models.paint.duplicate()
            g.models.daylight["prize"]=prize_skin
        prize_skin.set_shader_parameter("afloat",1.)
        prize_skin.set_shader_parameter("night",g.tides.night)
        node.material_override=prize_skin
    if pyre.clock>=c.get("glint",0.) or c.get("glint",0.)-pyre.clock>4.:
        c.glint=pyre.clock+pyre.r(1.3,1.9)
        pyre.light(g.to3(c.p,.95+lift)+Vector3(pyre.r(-.4,.4),0.,.2),1.25,.42,Color("ffeeb0") if not beast else Color("ffe3f6"),1.,pyre.STAR)
        g.surface.stamp(c.p,Vector2.RIGHT,1.7,1.5,2.,.34)

# ---- a crack in the sea bed: glowing mouths, smoke, water that boils round them

var vent_mesh=null
var rock_skin=null
func rock():
    if rock_skin==null:
        rock_skin=ShaderMaterial.new()
        rock_skin.shader=preload("res://pyre_rock.gdshader")
    rock_skin.set_shader_parameter("clock",pyre.clock)
    return rock_skin
const MOUTHS=[[0.,0.,1.45,1.05],[1.5,.5,.95,.78],[-1.35,.75,.80,.72],[-.55,-1.25,.62,.58],[1.05,-1.05,.45,.5]]
func vents():
    if vent_mesh:return vent_mesh
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var d=RandomNumberGenerator.new()
    d.seed=11
    for m in MOUTHS:
        var c=Vector3(m[0],0.,m[1])
        var n=8
        var rings=[]
        for h in [[-.5,1.25],[.28,.95],[.62,.66],[1.,.44]]:
            var ring=[]
            for i in n:
                var a=(i+.5*(rings.size()%2))*TAU/n
                ring.append(c+Vector3(cos(a),0.,sin(a))*m[3]*h[1]*d.randf_range(.80,1.18)+Vector3.UP*m[2]*(h[0]+d.randf_range(-.06,.06)))
            rings.append(ring)
        var face=func(a,b,e,hot):
            var q=(e-a).cross(b-a).normalized()
            if q.dot((a+b+e)/3.-c-Vector3.UP*m[2]*.2)<0. and not hot:
                q=-q
                var s=b
                b=e
                e=s
            for v in [a,b,e]:
                st.set_color(Color(1.,0.,0.) if hot else Color(0.,clampf(v.y/m[2],0.,1.),0.))
                st.set_normal(q)
                st.add_vertex(v)
        for k in 3:
            for i in n:
                var j=(i+1)%n
                face.call(rings[k][i],rings[k][j],rings[k+1][i],false)
                face.call(rings[k][j],rings[k+1][j],rings[k+1][i],false)
        # The mouth: a glowing bowl just under the rim.
        var deep=c+Vector3.UP*m[2]*.82
        for i in n:
            var a=rings[3][i].lerp(deep,.12)
            var b=rings[3][(i+1)%n].lerp(deep,.12)
            face.call(a,deep,b,true)
    vent_mesh=st.commit()
    return vent_mesh
func vent(g,c,key):
    var node=g.kings.stand(g,key,"craft_reef4",c.p,1.1,-.05,.4)
    if node.mesh!=vents():node.mesh=vents()
    node.material_override=rock()
    if pyre.clock<c.get("fume",0.) and c.get("fume",0.)-pyre.clock<1.:return
    c.fume=pyre.clock+(.10 if pyre.tier>0 else .22)
    c.turn=c.get("turn",0)+1
    var m=MOUTHS[c.turn%MOUTHS.size()]
    var at=g.to3(c.p+Vector2(m[0],m[1]).rotated(.4)*1.1,m[2]*1.1)
    pyre.puff(at,Vector3(pyre.r(-.2,.2),pyre.r(1.2,1.9),0.),.14*m[3]+.06,.62*m[3]+.1,pyre.r(1.4,2.),pyre.DARK.lightened(pyre.r(0.,.2)),.62,.25,.8,0.,pyre.SOOT)
    if c.turn%2==0:pyre.dart(at,pyre.way(.9,pyre.r(2.,3.6)),.05,.24,.7,pyre.SPARK,Color("ff8a2a"),1.,-5.)
    if c.turn%9==0:pyre.light(g.to3(c.p,.07),6.,1.3,Color("ff6a1e"),.45,pyre.POOL,0.,Vector3.ZERO,0.,0.,1.1)
    var a=pyre.dice.randf()*TAU
    var w=g.to3(c.p+Vector2.from_angle(a)*pyre.r(1.5,2.5),.02)
    pyre.lump_at(w,Vector3.UP*.35,.05,pyre.r(.10,.2),pyre.r(.4,.7),pyre.SOLID,Color("e8f4f2"),.9,0.,1.)

# ---- deaths (see farewell.gd): what happens round the body

func breathe(at,wide,size=1.):
    # Air that comes up: clear round bubbles that swell and pop at the surface.
    var a=pyre.dice.randf()*TAU
    var p=Vector3(at.x,.02,at.z)+Vector3(cos(a),0.,sin(a))*sqrt(pyre.dice.randf())*wide
    pyre.lump_at(p,Vector3.UP*pyre.r(.3,1.1),.06*size,pyre.r(.12,.30)*size,pyre.r(.4,.8),pyre.SOLID,[Color("dff7ff"),Color("bfeaf5"),Color("ffffff")][pyre.dice.randi()%3],1.,.3,1.)
func ruffle(at,reach,many,tone=Color("eefaff"),life=1.1,delay=0.):
    # A collar of foam that rolls outward and thins.
    var n=pyre.few(roundi(many*1.7))
    for k in n:
        var a=k*TAU/n+pyre.r(-.16,.16)
        var out=Vector3(cos(a),0.,sin(a))*pyre.r(.72,1.08)
        # Flat patches that overlap into one torn collar; now and then one that still stands up.
        var low=k%4!=0
        pyre.puff(Vector3(at.x,.10 if low else .16,at.z)+out*reach*.3,out*reach*1.7,.20,pyre.r(.46,.92) if low else pyre.r(.14,.26),life*pyre.r(.6,1.15),tone,.46 if low else .6,0.,2.2,delay+pyre.r(0.,.06),pyre.FLAT if low else pyre.PUFF,0.)
func spray(at,out,many,tone=Color("e4f8ff"),force=1.):
    for k in pyre.few(many):pyre.dart(at,(out*pyre.r(.6,2.2)+Vector3.UP*pyre.r(3.,6.4)+pyre.way(1.))*force,pyre.r(.10,.17),pyre.r(.5,.9),pyre.r(.6,1.),pyre.SOLID,tone.darkened(pyre.r(0.,.14)),.9,-9.5,.4)

func do_bye_sink(g,s,t,u):
    if s.n==0:
        ruffle(s.p,2.*s.size,10)
        if s.who=="ray":
            zap(s.p+Vector3.UP*.4,1.)
            for k in 3:show("arcs",s.p,.8,{"wide":2.2},.1*k)
        elif s.who=="siren":
            for k in pyre.few(12):pyre.light(s.p+pyre.way(pyre.r(.2,1.4),1.),.6,pyre.r(.9,1.6),[Color("ffb3dd"),Color("fff0c0"),Color("a8f0ff")][k%3],1.,pyre.STAR,k*.05,Vector3(pyre.r(-.5,.5),pyre.r(1.2,2.2),0.))
        elif s.who=="angler":
            # Its lamp comes loose, rises, and goes out.
            pyre.light(s.p+Vector3.UP,2.2,1.9,Color("57ffd8"),1.,pyre.ROUND,0.,Vector3(.3,1.1,0.),0.,0.,.4)
        elif s.who=="arm":
            # An arm of the Kraken: dark blood, and it slides under.
            slick(Vector2(s.p.x,s.p.z),2.4,2.,INK,.66)
            for k in pyre.few(8):pyre.lump_at(s.p,pyre.way(pyre.r(.5,1.6),pyre.r(2.,4.)),.12,pyre.r(.14,.28),.7,pyre.SOLID,[INK,Color("46246a")][k%2],.5,-9.)
        s.n=1
    if u<.85 and due(s,.05):breathe(s.p,1.5*s.size,1.15)
    if t>1. and not s.has("shut"):
        s.shut=true
        ruffle(s.p,1.4*s.size,8,Color("eefaff"),.9)
func do_bye_roll(g,s,t,_u):
    var side=g.to3(Vector2.from_angle(s.dir).orthogonal())
    var along=g.to3(Vector2.from_angle(s.dir))
    if s.n==0:
        # The body slaps over: a sheet of water to each hand.
        for k in [-1.,1.]:
            for j in 4:spray(s.p+side*k*.6+along*(j-1.5)*.7*s.size,side*k*1.6,4)
        ruffle(s.p,2.2*s.size,10)
        if s.who in ["shark","croc"]:slick(Vector2(s.p.x,s.p.z),2.1*s.size,1.9,Color("8e2f34"),.5)
        if s.who=="spitter":
            # Fire goes out in the sea: black stones and a white column of steam.
            for k in pyre.few(12):pyre.lump_at(s.p+Vector3.UP*.5,pyre.way(pyre.r(1.,3.),pyre.r(3.,6.5)),.28,.2,pyre.r(.8,1.2),pyre.EMBER,Color("3a2c30"),1.,-9.,.4)
            for k in pyre.few(14):pyre.puff(s.p+pyre.way(.7,.2),pyre.way(.7,pyre.r(2.,4.4)),.3,pyre.r(.7,1.2),pyre.r(1.3,2.1),Color("f6f3ec").darkened(pyre.r(0.,.15)),.62,.5,1.5,pyre.r(0.,.5))
            pyre.light(s.p+Vector3.UP*.5,3.4,.2,pyre.WARM,.9)
        s.n=1
    if t>1.05 and not s.has("shut"):
        s.shut=true
        spray(s.p,Vector3.ZERO,7)
        ruffle(s.p,1.6*s.size,8)
    if t>.9 and due(s,.07):breathe(s.p,1.1*s.size)
func do_bye_burst(g,s,t,_u):
    if s.n>0 or t<.16:return
    s.n=1
    var at=s.p+Vector3.UP*1.1
    match s.who:
        "flyer":
            # The shoal scatters: silver bodies in every direction, each into its own hole in the water.
            for k in pyre.few(18):
                var v=pyre.way(pyre.r(1.6,4.6),pyre.r(3.,6.))
                pyre.dart(at,v,.16,.62,pyre.r(.8,1.1),pyre.SOLID,[Color("7fc6ee"),Color("e8f6ff"),Color("3f86c8")][k%3],1.,-9.5,.3)
                if k%3==0:pyre.light(at,.5,.5,Color("e8faff"),1.,pyre.STAR,pyre.r(.1,.5),v,0.,-9.)
            for k in 5:ruffle(s.p+pyre.way(2.2),.7,5,Color("eefaff"),.8,.55+.06*k)
        "comet":
            star_shell(at+Vector3.UP*.6,Color("ffe27a"),0.,1.1)
            star_shell(at+Vector3.UP*.6,Color("ff9fd0"),.10,.7)
            for k in pyre.few(8):pyre.light(at,.7,pyre.r(.9,1.5),[Color("ffe27a"),Color("ff9fd0"),Color("9fe8ff")][k%3],1.,pyre.STAR,.1,pyre.way(pyre.r(.6,1.8),pyre.r(.5,2.4)),0.,-1.6)
        _:
            # Feathers, slow and turning, and a breath of violet.
            pyre.light(at,3.6,.3,Color("c4b6ff"),.9)
            for k in pyre.few(20):pyre.dart(at+pyre.way(.5,pyre.r(-.3,.6)),pyre.way(pyre.r(1.4,3.6),pyre.r(.6,3.4)),.20,.66,pyre.r(1.2,2.),pyre.SOLID,[Color("8f83c8"),Color("d8d0ff"),Color("5d528f")][k%3],.8,-2.6,1.9)
            for k in pyre.few(7):pyre.puff(at,pyre.way(1.2,.6),.3,.8,1.3,Color("b9addf"),.5,.1,2.)

# The closing whirl that every living ruler shares in form, never in colour: one light that fades, one collar of foam.
func close_over(s,tone,reach=3.2):
    pyre.light(s.p+Vector3.UP*.1,reach*4.4,1.5,tone,.75,pyre.POOL)
    ruffle(s.p,reach*1.25,18,Color("f2fbff"),1.5)
    ruffle(s.p,reach*.7,10,tone.lightened(.65),1.2,.15)
func passed(s,t,at,name_of):
    if t<at or s.has(name_of):return false
    s[name_of]=true
    return true

# Shark: thrashes, rolls belly up in red foam, slides down by the head.
func do_fall1(g,s,t,_u):
    var side=g.to3(Vector2.from_angle(s.dir).orthogonal())
    for k in 3:
        if passed(s,t,.05+.34*k,"slap%d"%k):
            spray(s.p+side*(1. if k%2 else -1.)*1.2*s.size,side*(2.4 if k%2 else -2.4),11,Color("ffd9d2") if k else Color("e4f8ff"),1.15)
            ruffle(s.p,2.3*s.size,10,Color("ffe9e4"))
    if passed(s,t,.5,"blood"):slick(Vector2(s.p.x,s.p.z),3.*s.size,3.2,Color("9a2b33"),.52)
    if t>.6 and t<3. and due(s,.06):pyre.puff(s.p+pyre.way(1.9*s.size,.12),pyre.way(.6),.2,.5,.9,[Color("ffc9c2"),Color("fff4f0")][s.n%2],.6,0.,1.5)
    if passed(s,t,2.5,"shut"):close_over(s,Color("ff8f86"),2.6)
    if t>2.5 and due(s,.05):breathe(s.p,1.4*s.size,1.3)
# Kraken: three gushes of ink, a black pool, arms that let go.
func do_fall2(g,s,t,_u):
    for k in 3:
        if passed(s,t,.1+.42*k,"gush%d"%k):
            var at=s.p+Vector3(cos(k*2.1+s.dir),0.,sin(k*2.1+s.dir))*1.4*s.size
            ink_burst(at,1.7)
            slick(Vector2(at.x,at.z),2.9*s.size,3.5-.3*k,INK,.7)
    if t>1. and due(s,.055):breathe(s.p,2.3*s.size,1.5)
    if passed(s,t,2.3,"shut"):
        close_over(s,Color("a07aff"),3.2)
        for k in 4:show("arm",s.p,1.5,{"turn":k*TAU/4.+.3,"key":"last%d"%k},.05*k)
# Ice dragon: frost climbs it, then it shatters into spines and a fall of splinters.
func do_fall3(g,s,t,_u):
    if t<1.6 and due(s,.06):
        pyre.puff(s.p+pyre.way(1.8*s.size,pyre.r(.3,3.)),Vector3.UP*.5,.2,.6,.9,FROST,.5,0.,1.)
        pyre.light(s.p+pyre.way(1.6*s.size,pyre.r(.5,3.5)),.7,.5,Color("c8f4ff"),1.,pyre.STAR)
    if passed(s,t,.35,"rim"):show("rime",s.p,.8,{"reach":3.6*s.size})
    if passed(s,t,1.72,"break"):
        g.powder.at(g,"snap",Vector2(s.p.x,s.p.z),5.,.6)
        pyre.light(s.p+Vector3.UP*2.,8.,.3,Color("c8f4ff"),1.,pyre.STAR)
        for k in pyre.few(46):pyre.dart(s.p+pyre.way(1.3*s.size*pyre.dice.randf(),pyre.r(.5,4.)),pyre.way(pyre.r(1.5,5.),pyre.r(1.,6.5)),pyre.r(.16,.42),pyre.r(.6,1.7),pyre.r(.9,1.5),pyre.SOLID,ICE[k%3],1.,-8.5,.4)
        for k in pyre.few(12):pyre.puff(s.p+pyre.way(1.,pyre.r(.3,2.)),pyre.way(pyre.r(2.,4.),pyre.r(.3,1.6)),.5,pyre.r(1.,1.7),pyre.r(1.2,1.9),FROST,.6,0.,2.)
        close_over(s,Color("8fdcff"),3.)
    if passed(s,t,1.9,"stand"):
        for k in 7:
            var a=k*TAU/7.+.4
            spines(s.p+Vector3(cos(a),0.,sin(a))*2.6,1.25,1.5,5)
# Phoenix: a pillar of her own fire, feathers, then ash with one ember that will not go out.
func do_fall4(g,s,t,_u):
    if t<1.9 and due(s,.03):
        var a=t*7.+s.n*2.4
        var at=s.p+Vector3(cos(a)*(1.9-.7*t),.3,sin(a)*(1.9-.7*t))*s.size
        at.y+=2.2*t*pyre.dice.randf()
        var v=Vector3(-sin(a)*3.,pyre.r(4.,7.),cos(a)*3.)
        for k in 2:pyre.dart(at+v*.1*k,v,pyre.r(.45,.85),pyre.r(1.5,2.5),pyre.r(.45,.7),pyre.FIRE,Color.WHITE,1.18-.16*k,.6,1.3)
        if s.n%2==0:pyre.lump_at(at,v*.8,.2,pyre.r(.3,.5),.5,pyre.FIRE,Color.WHITE,1.0,.6,1.3)
        if s.n%3==0:pyre.puff(at+Vector3.UP*2.,Vector3.UP*3.,.4,1.1,1.5,pyre.DARK,.5,.4,1.2,.2,pyre.SOOT)
    if passed(s,t,1.6,"out"):
        pyre.light(s.p+Vector3.UP*2.6,11.,.4,pyre.WARM,1.,pyre.STAR)
        for k in pyre.few(26):pyre.dart(s.p+Vector3.UP*3.,pyre.way(pyre.r(1.5,4.5),pyre.r(.5,4.5)),.30,1.15,pyre.r(1.5,2.3),pyre.SOLID,[Color("ff7a1e"),Color("ffc23a"),Color("e0361c")][k%3],1.,-3.,1.4)
        for k in 9:seat(Vector2(s.p.x,s.p.z)+Vector2.from_angle(k*2.4)*(.5+.33*k),pyre.r(.5,.9),pyre.r(1.5,2.3),.3)
        close_over(s,Color("ffb04a"),3.)
    if t>1.8 and due(s,.07):pyre.dart(s.p+pyre.way(2.6,pyre.r(3.,5.)),Vector3(pyre.r(-.5,.5),-1.,0.),.06,.16,1.6,pyre.SOLID,Color("57504f"),.3,-.3,1.)
    if passed(s,t,2.2,"ember"):pyre.light(s.p+Vector3.UP*.6,1.9,1.8,Color("ffcf6a"),1.,pyre.STAR,0.,Vector3.UP*1.6)
# Ghost ship: the souls go home, and there is nothing left to sink.
func do_fall5(g,s,t,_u):
    if t<2.7 and due(s,.045):
        var at=s.p+pyre.way(pyre.r(.2,2.2)*s.size,pyre.r(.2,2.))
        pyre.puff(at,Vector3(pyre.r(-.3,.3),pyre.r(1.4,2.8),0.),.2,pyre.r(.4,.9),pyre.r(1.2,1.9),[Color("bff5dc"),Color("8fdcc0"),Color("eafff6")][s.n%3],.46,.3,1.)
        if s.n%4==0:
            var v=Vector3(pyre.r(-.8,.8),pyre.r(2.4,3.8),0.)
            pyre.light(at,.9,1.5,Color("8dffce"),1.,pyre.ROUND,0.,v,0.,.5)
            pyre.light(at,.5,1.5,Color("d8fff0"),1.,pyre.STREAK,0.,v,2.,.5)
    if passed(s,t,1.75,"shut"):close_over(s,Color("7dffc4"),2.8)
# Sea god: columns of water close round him and fall back, a last bolt runs down the trident.
func do_fall6(g,s,t,_u):
    for k in 6:
        if passed(s,t,.1+.22*k,"col%d"%k):
            var a=k*TAU/6.
            var at=s.p+Vector3(cos(a),0.,sin(a))*2.5*s.size
            for j in pyre.few(9):pyre.puff(at+Vector3.UP*.2*j,Vector3(pyre.r(-.3,.3),pyre.r(3.5,8.),pyre.r(-.3,.3)),.35,pyre.r(.6,.95),pyre.r(.9,1.3),[Color("8fd9ea"),Color("d9f6fb"),Color("5cb9d6")][j%3],.66,-5.5,.6)
            spray(at,Vector3.ZERO,6)
    if passed(s,t,1.72,"bolt"):
        show("prong",s.p,.5,{"key":3.3})
        close_over(s,Color("6fe3ff"),3.4)
        for k in pyre.few(14):pyre.light(s.p+pyre.way(pyre.r(.3,2.6),.4),.6,pyre.r(.7,1.4),Color("ffdf8a"),1.,pyre.STAR,pyre.r(0.,.4),Vector3.UP*pyre.r(.5,1.8))
    if t>1.7 and due(s,.05):breathe(s.p,2.*s.size,1.4)
# Leviathan: a spiral of violet foam winds tighter and takes it down.
func do_fall7(g,s,t,_u):
    if t<2.9 and due(s,.026):
        for arm in 2:
            var a=t*4.2+arm*PI+pyre.r(-.15,.15)
            var out=lerpf(4.6,.6,t/2.9)*pyre.r(.85,1.1)*s.size
            var at=s.p+Vector3(cos(a)*out,.18,sin(a)*out)
            pyre.puff(at,Vector3(-sin(a)*3.4-cos(a)*1.3,.25,cos(a)*3.4-sin(a)*1.3),.24,pyre.r(.5,.85),1.,[Color("e6ccff"),Color("b88cf0"),Color("fdf6ff")][s.n%3],.6,0.,1.6,0.,pyre.PUFF,0.)
    if passed(s,t,.1,"glow"):pyre.light(s.p,15.,3.4,Color("a050ff"),.6,pyre.POOL,0.,Vector3.ZERO,0.,0.,.5)
    if passed(s,t,2.75,"shut"):
        close_over(s,Color("c78bff"),3.)
        spray(s.p,Vector3.ZERO,16,Color("ecdcff"),1.5)
# Turtle: the island lists; stones and leaves slide off it, and great slow bubbles follow.
func do_fall8(g,s,t,_u):
    for k in 4:
        if passed(s,t,.15+.4*k,"slide%d"%k):
            var side=g.to3(Vector2.from_angle(s.dir+PI*.5))
            for j in pyre.few(6):pyre.lump_at(s.p+Vector3.UP*2.*s.size+pyre.way(.8),side*pyre.r(1.5,3.6)+pyre.way(.9,pyre.r(.5,2.5)),.30,.30,1.1,pyre.SOLID,[Color("7c8288"),Color("5f656c"),Color("a39a86")][j%3],.3,-9.,.3)
            for j in pyre.few(6):pyre.dart(s.p+Vector3.UP*2.4*s.size,side*pyre.r(.8,2.6)+pyre.way(1.,pyre.r(.5,2.)),.20,.62,1.6,pyre.SOLID,[Color("4f9a3c"),Color("7cc255")][j%2],.6,-3.,1.2)
            spray(s.p+side*2.4*s.size,side*1.2,7)
            ruffle(s.p+side*2.*s.size,1.4,7)
    if t>1.4 and due(s,.07):breathe(s.p,2.6*s.size,2.1)
    if passed(s,t,2.7,"shut"):close_over(s,Color("8fe9d0"),3.4)
# Jellyfish queen: her light leaves her in a cloud of small ones that float away.
func do_fall9(g,s,t,_u):
    if t<2.6 and due(s,.08):
        var at=s.p+pyre.way(pyre.r(.2,2.)*s.size,pyre.r(1.2,2.6))
        var tone=[Color("ff9fc8"),Color("c9a0ff"),Color("9fe8ff")][s.n%3]
        var v=Vector3(pyre.r(-1.2,1.2),pyre.r(1.,2.),pyre.r(-.8,.3))
        pyre.lump_at(at,v,.12,.26,1.7,pyre.SOLID,tone,1.,.2,.7)
        for k in 2:pyre.dart(at+Vector3((k-.5)*.18,-.3,0.),v,.05,.5,1.6,pyre.SOLID,tone.lightened(.3),1.,.2,.7)
        pyre.light(at,1.3,1.7,tone,.8,pyre.ROUND,0.,v,0.,.2)
    if passed(s,t,1.75,"shut"):close_over(s,Color("ff9fd8"),3.)
# Scorpion: lines and stars of the constellation it was, drawn once more, then each star goes its way.
const SIGN=[[-2.6,.4],[-1.5,1.2],[-.4,1.],[.7,1.5],[1.5,2.5],[1.3,3.7],[.2,4.4],[-.9,4.1],[-3.3,1.6],[-3.5,-.5]]
const TIES=[[0,1],[1,2],[2,3],[3,4],[4,5],[5,6],[6,7],[0,8],[0,9]]
func do_fall10(g,s,t,_u):
    if t<1.5 and due(s,.07):pyre.light(s.p+pyre.way(1.9*s.size,pyre.r(.5,3.)),.9,.6,Color("ffe08a"),1.,pyre.STAR,0.,Vector3.UP)
    if passed(s,t,1.55,"out"):
        pyre.light(s.p+Vector3.UP*2.,9.,.35,Color("ffe9b0"),1.,pyre.STAR)
        close_over(s,Color("ffd25e"),3.)
        for k in pyre.few(18):pyre.light(s.p+Vector3.UP*2.,.24,pyre.r(.7,1.1),Color("ffe9a8"),1.,pyre.STREAK,0.,pyre.way(pyre.r(2.,5.),pyre.r(1.,5.)),1.2,-5.)
    if t<1.5:return
    var shown=smoothstep(1.5,1.9,t)*(1.-smoothstep(3.1,3.9,t))
    var away=pow(smoothstep(2.7,4.1,t),2.)
    var pts=SIGN.map(func(q):return s.p+pyre_right*q[0]*(1.1+away)+Vector3.UP*(1.+1.05*q[1]+4.*away))
    for k in TIES:pyre.beam(pts[k[0]],pts[k[1]],.10,Color(1.,.86,.5,shown*.8*(1.-away)),.3)
    if shown>.05:
        for q in pts:pyre.light(q,(.9+.25*sin(t*9.+q.x*3.))*(.4+.6*shown),.06,Color("ffe08a"),shown,pyre.STAR)

# ---- the Mother Star. No body at all: a heart of light, rays that thin to nothing, sparks, and stars that fall when it has gone.
func mother(g,at,size,rays,turn,ground):
    pyre.light(at,6.5*size,.06,Color("ffd88a"),.8)
    pyre.light(at,3.6*size,.06,Color("fff4d0"),1.)
    pyre.light(at,(6.6+.5*sin(turn*9.))*size,.06,Color("ffe9b0"),1.,pyre.STAR)
    for k in 14:
        var a=k*TAU/14.+turn
        var long=(4.6 if k%2 else 7.4)*size*(.86+.14*sin(turn*13.+k*2.1))*rays
        var out=pyre_right*cos(a)+pyre_up*sin(a)
        pyre.ribbon([at+out*.3*size,at+out*long*.4,at+out*long],[.05*size,.30*size*(1. if k%2==0 else .6),.0],Color(1.,.86,.55,.85*rays),.22)
    pyre.light(Vector3(ground.x,.08,ground.z),11.*size,.06,Color("ffdf9a"),.5*rays,pyre.POOL)
    if pyre.clock>=sparkle or sparkle-pyre.clock>.1:
        sparkle=pyre.clock+.03
        pyre.light(at,.22,pyre.r(.7,1.2),[Color("fff0c0"),Color("ffd25e"),Color("bfe4ff")][pyre.dice.randi()%3],1.,pyre.STREAK,0.,(pyre_right*pyre.r(-1.,1.)+pyre_up*pyre.r(-1.,1.)).normalized()*pyre.r(4.,8.),1.,-1.5)
