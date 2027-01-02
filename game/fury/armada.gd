extends RefCounted
# The great sea battle: two fleets, ship against ship (who fights whom, and how, is in fury/sides.gd).
# Each side has a few ships in the line and a reserve that fills every gap. When the enemy's reserve is spent his flagship comes in;
# sink it and the day is won. It is lost when the captain goes down, or when his last ally does with nobody left to follow.
# The line itself moves: north as the enemy bleeds, south as we do.
# What the captain does that nobody else can: break a knot of enemies, rescue a burning friend by coming close, cut through the
# enemy line, ram ships under to free one of his own reserve, and call every friendly gun at once with the salvo.
const NAMES=["Trận Vịnh San Hô","Trận Mắt Bão","Trận Sao Rơi"]
const STORY=["Hải tặc chặn cửa vịnh, hai hạm đội dàn hàng","Bốn mươi cánh buồm lao ra từ tâm bão","Trận lớn nhất mà biển từng thấy"]
const CHIEFS=["Hắc Kỳ","Phong Ba","Thiên Uy"]
const GATES=[20,50,80]      # stages won before each one opens
const LEVELS=[24,52,82]
const SEAS=[0,2,8]
const LINE=[[6,9],[7,12],[8,14]]        # allies and enemies in the line
const RESERVE=[[14,20],[18,28],[22,36]] # and behind it
const GEMS=[10,15,25]       # the first win
const SHARDS=[1,2,3]
const SPOILS=[120,160,220]  # gold for the first win of a day
const AGAIN=40              # and for any other
const PLANS=[6,7,8]
const ENTER=4.6
const END=7.2               # from the flagship's last spark to the victory screen
const FLAG=["iron_5","thunder_5","emperor_5"]
const FLAG_HULL=[18.,20.,21.]
# The third battle was 1.65 while a hard turn let blows pass through the ship.
const FIERCE=[2.6,1.75,1.4]  # how hard every blow at the captain lands here
# Who comes, in turn. Numbers are roles of combat.gd, words are kinds of fury/foes.gd: each battle has its own.
# The bay: mines and harpoons. The eye of the storm: lightning, mortars and icebreakers. The starfall: beams out of the dark, and all the rest.
const ORDER=[[0,1,"miner",0,4,1,0,"whaler",1,0],[0,"volt",1,4,0,"mortar",1,"breaker",0,8,2],["lantern",0,4,"volt",1,2,"mortar",0,8,"whaler",1,4,"lantern",0,"miner",2]]
const ODD=[1,2,2]           # most of those kinds about at once: all of them go for the captain
# Hired ships fill the line of a captain with few of his own.
const GUARD=[8,11,14]       # the last of the reserve stays with the flagship and comes in with it
const HIRED=[[0,1,5],[1,5,7,0],[7,5,9,1]]
const BLUE=Color("6fb7ff")
const ROUND=[6,8,9]         # enemies that fight on round their flagship
const DEPTH=4.4             # the two lines stand this far from the middle
var id=0
var pool=[]                 # own ships still in port, best first

static func is_kind(kind):return str(kind).begins_with("armada")
static func open(story,n):return story!=null and story.cleared>=GATES[n]
static func fresh(story,n):return story.fleet_day[n]!=story.today()
func war(g):return g.r.get("armada",{})

# The captain's other ships, strongest first. They are only lent: a ship that goes down here is back in port afterwards.
static func muster_roll(port):
    var list=[]
    for i in port.tiers.size():
        if i!=port.hull and port.owned(i):list.append(i)
    list.sort_custom(func(a,b):return port.levels[a]*10+port.tiers[a]>port.levels[b]*10+port.tiers[b])
    return list

# Open water: the fight needs all of it. Two islands stand far off to the sides.
func shores(g):
    id=clampi(str(g.run_type).to_int(),0,2)
    g.islands.clear()
    for q in [[-31.,-6.,g.REACH.village,"village"],[30.,-24.,g.REACH.palm,"palm"],[33.,14.,g.REACH.arch,"arch"],[-30.,-40.,g.REACH.lagoon,"lagoon"]]:g.islands.append(q)

func begin(g):
    var r=g.r
    var s=g.sides
    s.begin()
    s.hunters=3
    r.fierce=FIERCE[id]
    r.armada={"ours":RESERVE[id][0],"theirs":RESERVE[id][1],"all":[RESERVE[id][0]+LINE[id][0],RESERVE[id][1]+LINE[id][1]+1],"front":0.,"next":0,
        "call":[0.,0.],"lost":0,"saved":0,"cut":0,"taken":0,"own":0,"flag":0,"act":0,"ready":false,"cut_at":0.,"rammed":0}
    r.limit=INF
    for key in ["prize_at","next_wave","sea_at"]:r[key]=INF
    r.level_foe=LEVELS[id]
    pool=muster_roll(g.dock)
    g.enemies.clear()
    g.player.p=Vector2(0.,9.)
    g.player.dir=-PI*.5
    # The hull of an ordinary gun ship here; every shell between ships is a share of it.
    var probe=g.spawn(0,Vector2(0.,-60.))
    s.unit=float(probe.max)
    s.bite=.17
    s.sting=.10
    g.enemies.clear()
    s.truce=ENTER-.3
    # Never a colour close to the captain's.
    var skin=g.ui.worn(0)
    var mine=Color(g.Dock.Trim.ITEMS[0][skin][1]) if skin else Color(g.Dock.COLORS[g.pilot])
    s.choose_sail(mine)
    # Merchants keep away from a day like this.
    for t in g.sea_detail.cargo:t.node.hide()
    g.sea_detail.cargo.clear()
    for i in LINE[id][0]:send_ally(g,true)
    for i in LINE[id][1]:send_enemy(g,true)
    r.armada.flag_at=Vector2(0.,-24.)
    g.dock.goals.see("sea_armada")

func lane(i,many):return lerpf(-10.8,10.8,i/float(maxi(1,many-1)))
func free_lane(g,mine):
    var many=LINE[id][0 if mine else 1]
    var best=0
    var room=-1.
    for i in many:
        var x=lane(i,many)
        var near=99.
        for s in (g.r.boats if mine else g.enemies):
            if s.hp>0 and s.has("berth") and (s.has("ally") or not mine):near=minf(near,absf(s.berth-x))
        if near>room:
            room=near
            best=i
    return lane(best,many)

func send_ally(g,first=false):
    var w=g.r.armada
    var x=free_lane(g,true)
    var from=Vector2(x,w.front+(13.+2.4*(w.own%2) if first else 24.))
    var own=-1 if pool.is_empty() else pool.pop_front()
    var hull=own if own>=0 else HIRED[id][w.own%HIRED[id].size()]
    w.own+=1
    var tier=g.dock.tiers[own] if own>=0 else [2,3,4][id]
    # A ship that was cared for fights better; none of them fights like the captain's.
    var level=g.dock.levels[own] if own>=0 else LEVELS[id]-10
    var worth=clampf(pow(1.018,level-LEVELS[id]),.72,1.3)
    var a=g.sides.enlist(g,from,g.studio.hull_name(hull,tier),hull,g.Dock.hull_scale(hull,tier)*.80,roundi(g.sides.unit*(2.0+.14*g.Dock.LIFE[hull])*worth),1+g.Dock.pairs(hull,tier))
    a.punch=worth
    a.berth=x
    a.own=own
    a.level=level
    a.joining=not first
    a.sail=BLUE
    return a

func send_enemy(g,first=false):
    var w=g.r.armada
    var x=free_lane(g,false)
    var from=Vector2(x,w.front-(17.+2.8*(w.next%3) if first else 23.))
    var what=ORDER[id][w.next%ORDER[id].size()]
    w.next+=1
    # Whatever goes for the captain and nobody else comes a few at a time, and of the rams only one.
    if what is String and g.enemies.filter(func(e):return e.hp>0 and e.has("foe")).size()>=ODD[id] or what is int and what==2 and g.enemies.any(func(e):return e.hp>0 and e.role==2):what=int(w.next)%2
    var e=g.spawn(0 if what is String else what,from)
    if what is String:
        var spec=g.foes.KIND[what]
        e.merge({"foe":what,"pace":spec.pace,"helm":spec.helm,"next":g.r.time+6.,"grudge":true},true)
        e.size=spec.size
        e.max=roundi(e.max*spec.hp)
        # The first of a kind is called out, as at sea.
        if not g.r.has("foes_met"):g.r.foes_met=[]
        if what not in g.r.foes_met and g.r.time>ENTER:
            g.r.foes_met.append(what)
            g.say(g.foes.NAME[what])
    elif what==2:e.grudge=true
    # A line of battle is broken by many blows, not by one.
    e.max=roundi(e.max*2.1)
    e.hp=e.max
    e.v=Vector2(0.,3.)
    e.dir=PI*.5
    e.merge({"quarry":0,"tack":1. if e.id%2 else -1.,"post":from,"punch":1.25 if e.role in [4,8] else 1.,"berth":x,"joining":not first})
    return e

# --- once a step -------------------------------------------------------------------------
func tick(g,dt):
    var r=g.r
    var w=r.armada
    if w.has("over"):
        g.sides.tick(g,dt)
        aftermath(g)
        return
    var mine=0
    var others=0
    var chief=null
    for b in r.boats:
        if b.has("ally") and b.hp>0:mine+=1
    for i in range(r.boats.size()-1,-1,-1):
        var b=r.boats[i]
        if b.has("ally") and b.hp<=0:
            w.lost+=1
            if b.own>=0 and not w.has("told"):
                w.told=true
                g.say("Tàu của bạn về cảng sửa, không mất")
            r.boats.remove_at(i)
    for e in g.enemies:
        if e.hp<=0:continue
        if e.has("flagship"):chief=e
        elif not e.has("yielded"):others+=1
    w.mine=mine
    w.others=others
    # The line follows the count.
    var bled=1.-float(w.theirs+others)/w.all[1]
    var ours=1.-float(w.ours+mine)/w.all[0]
    w.front=move_toward(w.front,clampf((ours-bled)*15.,-13.,8.),dt*.5)
    posts(g)
    enter(g)
    if r.time>ENTER:
        if mine<LINE[id][0] and w.ours>0 and r.time>=w.call[0]:
            w.ours-=1
            w.call[0]=r.time+.8
            send_ally(g)
        if others<(LINE[id][1] if w.flag==0 else ROUND[id]) and w.theirs>held(w) and r.time>=w.call[1]:
            w.theirs-=1
            w.call[1]=r.time+.8
            send_enemy(g)
    deeds(g)
    g.sides.tick(g,dt)
    if w.flag==0 and w.theirs<=GUARD[id] and others<=int(LINE[id][1]*.75):call_flagship(g)
    if chief!=null:command(g,chief)
    # Nobody sails off the field.
    var p=g.player.p
    var opening=r.time<ENTER
    if opening:
        for i in r.cool.size():r.cool[i]=maxf(r.cool[i],.25+.1*i)
    var safe=Vector2(clampf(p.x,-14.,14.),clampf(p.y,w.front+(6.5 if opening else -11.5),w.front+17.))
    if p!=safe:
        g.player.p=safe
        if r.time>w.get("turn_told",6.) and p.y>safe.y and g.near(p,11.)==null:
            w.turn_told=r.time+12.
            g.say("Quay lại  ·  Trận đánh ở phía bắc")
    if w.ours<=0 and mine<=0 and not w.has("broken"):
        w.broken=r.time+1.8
        g.say("Hạm đội ta đã tan vỡ")

# What the flagship still keeps back: half at first, a quarter once it is hurt, nothing in its last stand.
func held(w):return GUARD[id] if w.flag==0 else int(GUARD[id]*[.5,.25,0.][clampi(w.get("stage",1)-1,0,2)])

# How each enemy draws up: a straight line, a crescent that closes round us, two columns.
func rank_of(e):
    if id==1:return -DEPTH-1.6+3.6*pow(absf(e.berth)/10.8,2.)
    if id==2:return -DEPTH+(1.1 if e.id%2 else -2.3)
    return -DEPTH

func posts(g):
    var w=g.r.armada
    var chief=g.sides.ships.get(w.chief) if w.flag==1 else null
    if chief!=null and chief.hp>0:
        # The last act: both sides fight round the flagship, and the water next to it is left to the captain.
        var mine=[]
        var others=[]
        for b in g.r.boats:
            if b.has("ally") and b.hp>0:mine.append(b)
        for e in g.enemies:
            if e.hp>0 and e.has("berth") and not e.has("flagship") and not e.has("consort"):others.append(e)
        var mid=Vector2(clampf(chief.p.x,-7.,7.),chief.p.y)
        for side in 2:
            var list=others if side else mine
            list.sort_custom(func(a,b):return a.berth<b.berth)
            for i in list.size():
                var turn=PI*(.02+.96*(i+.5)/list.size())
                list[i].post=mid+Vector2(-cos(turn),(-1. if side else 1.)*sin(turn))*(8.6+1.2*(i%2))
                list[i].drill=.16
        for e in g.enemies:
            if e.has("consort"):
                e.post=chief.p+Vector2(e.consort*5.2,1.6)
                e.drill=.34
        return
    # Two straight lines at first. As reserves run low the lines dissolve into a melee.
    var calm=clampf(float(w.theirs)/RESERVE[id][1]*1.4-.3,0.,1.)
    for b in g.r.boats:
        if b.has("ally"):
            b.post=Vector2(b.berth,w.front+DEPTH)
            b.drill=lerpf(.05,.16,calm)
    for e in g.enemies:
        if e.has("berth"):
            e.post=Vector2(e.berth,w.front+rank_of(e))
            e.drill=lerpf(.05,.16,calm)

func enter(g):
    var r=g.r
    var w=r.armada
    if not w.has("shown") and r.time>.5:
        w.shown=true
        g.boss_age=0.
        g.powder.emit(g,"horn",g.player.p,-9.,.8,.8)
    if w.act==0 and r.time>ENTER+.4:
        w.act=1
        g.say("Hai hạm đội giáp trận!")
    if w.act==1 and w.theirs<=RESERVE[id][1]/2:
        w.act=2
        g.say("Hàng ngũ rối tung  ·  Hỗn chiến!")

# --- what only the captain can do ----------------------------------------------------------
func deeds(g):
    var r=g.r
    var w=r.armada
    var me=g.player
    # A friend in flames. Come close: the guns that hunt it turn on you, and its crew puts the fire out.
    w.cry=null
    for b in r.boats:
        if not b.has("ally") or b.hp<=0 or b.get("joining",false):continue
        if b.get("mend_until",0.)>r.time:
            b.hp=minf(b.max,b.hp+b.max*.16*g.step_now)
            continue
        if b.hp>=b.max*.38 or b.get("saved_at",-99.)>r.time-25.:continue
        if w.cry==null or b.hp/float(b.max)<w.cry.hp/float(w.cry.max):w.cry=b
        if b.p.distance_to(me.p)>4.6:continue
        b.saved_at=r.time
        b.mend_until=r.time+3.4
        b.leaving=r.time+2.2
        w.saved+=1
        for e in g.enemies:
            if e.get("quarry",0)==b.id:e.provoked=r.time+6.
        g.sides.orders_at=0.
        g.gain_charge(14.,"deed")
        g.signal_wave(b.p,4.,"9dffb0")
        g.effect(b.p,"heal","Đã cứu!")
    # Through their line: they lose their order, and for a moment their guns.
    if me.p.y>w.front+1.5:w.ready=true
    elif w.ready and me.p.y<w.front-6. and r.time>w.cut_at:
        w.ready=false
        w.cut_at=r.time+14.
        w.cut+=1
        for e in g.enemies:
            if e.hp<=0 or e.p.distance_to(me.p)>9. or e.has("flagship"):continue
            e.dazed=r.time+3.5
            e.reload+=2.5
            e.erase("aim_at")
        g.gain_charge(18.,"deed")
        g.signal_wave(me.p,8.,"ffe08a")
        g.feel.shake=maxf(g.feel.shake,.3)
        g.say("Cắt đôi hàng tàu địch!")
    # Every ship the captain rams under frees one of ours from the fight behind: it joins the line.
    var won=r.get("rammed",0)
    if won>w.rammed:
        w.ours+=won-w.rammed
        w.taken+=won-w.rammed
        w.rammed=won
        g.effect(me.p,"heal","+1 tàu cho ta")

# The salvo is the signal: every friendly gun speaks.
func signal_guns(g):
    var n=0
    for b in g.r.boats:
        if not b.has("ally") or b.hp<=0:continue
        var foe=g.sides.ships.get(b.quarry)
        if foe==null or foe.hp<=0:continue
        var gap=foe.p-b.p
        if gap.length()>g.sides.RANGE+2.:continue
        g.sides.volley(g,b,foe,gap.normalized(),gap.length(),1.8)
        n+=1
    if n:g.feel.shake=maxf(g.feel.shake,.36)

func flag_sail(g):return g.sides.hostile_sail

# --- the flagship ----------------------------------------------------------------------------
# It comes down the middle with two consorts at its sides and the last of the reserve behind. Three stages by its hull:
# whole, hurt (its own great attack, and the consorts join in), and the last stand.
const CONSORT=[4,4,8]
const CALL=["Kỳ hạm gọi quân giữ trận!","Kỳ hạm tử chiến!"]
const SCRIPT=[["rolling","shells","long"],["great","rolling","long","shells"],["great","rolling","great","shells","long"]]
func call_flagship(g):
    var r=g.r
    var w=r.armada
    w.flag=1
    w.act=3
    w.stage=1
    var e=g.spawn(8,w.flag_at)
    e.size=1.26
    e.max=roundi(g.sides.unit*FLAG_HULL[id])
    e.hp=e.max
    e.dir=PI*.5
    e.v=Vector2(0.,4.2)
    e.merge({"flagship":true,"hull":FLAG[id],"grudge":true,"quarry":0,"tack":1.,"post":w.flag_at,"punch":1.4,"berth":0.,"armament":Vector2i(5,0),
        "sail":flag_sail(g),"next_act":r.time+4.4,"turn":0,"salute":r.time+1.1},true)
    w.chief=e.id
    w.flag_from=r.time
    # From here on the flagship's own blows are what the captain has to answer. Fewer of the rest turn on him.
    g.sides.hunters=2
    for side in [-1,1]:
        var from=w.flag_at+Vector2(side*5.2,1.6)
        var c=g.spawn(CONSORT[id],from)
        if id==1:c.hull="thunder_4"
        c.size=.86
        c.max=roundi(g.sides.unit*3.4)
        c.hp=c.max
        c.dir=PI*.5
        c.v=Vector2(0.,4.2)
        c.merge({"consort":side,"quarry":0,"tack":float(side),"post":from,"punch":1.25,"berth":side*5.,"joining":false})
    g.sides.orders_at=0.
    g.met_boss=-1
    g.boss_age=0.
    g.strike=maxf(g.strike,.3)
    if not g.test and not g.ui.calm():g.chain_slow=1.2
    g.powder.emit(g,"horn",e.p.lerp(g.player.p,.5),-6.,.62,.9)
    g.powder.at(g,"thunder",g.player.p,1.,.8)

# It stands in the middle of its line and lays down fire that nobody may ignore. Every blow shows on the water first.
func command(g,e):
    var r=g.r
    var w=r.armada
    w.flag_hp=e.hp/float(e.max)
    var stage=1 if w.flag_hp>.66 else (2 if w.flag_hp>.33 else 3)
    if stage>w.stage:
        w.stage=stage
        g.say(CALL[stage-2])
        e.turn=0
        e.next_act=r.time+1.5
        g.powder.emit(g,"horn",e.p.lerp(g.player.p,.5),-5.,.62 if stage==2 else .5,.9)
        g.signal_wave(e.p,10.,"ffb04a")
        g.feel.shake=maxf(g.feel.shake,.5)
        g.strike=maxf(g.strike,.25)
        for i in 3:g.effect(e.p+Vector2.from_angle(e.dir)*(i-1)*1.7*e.size,"blast" if i==1 else "burst")
        # A consort that still floats is free to go for the captain.
        for c in g.enemies:
            if c.has("consort"):c.provoked=r.time+9.
    # It does not wait to be found: out of range it comes on under full sail.
    e.pace=5.4 if e.p.distance_to(g.player.p)>9.5 else 2.6
    if r.time<e.next_act or e.ice>0. or g.buff("freeze"):return
    var script=SCRIPT[w.stage-1]
    var what=script[e.turn%script.size()]
    e.turn+=1
    e.next_act=r.time+call(what,g,e)*(1. if w.stage<3 else .84)

func ahead(g,t):return g.player.p+g.player.v*t
func flash_at(w,t,from,angle,who=0):w.fire=w.get("fire",[])+[[t,from,angle,who]]

# A rolling broadside: wedges that walk past the ship, clear water behind them.
func rolling(g,e):
    var w=g.r.armada
    var t=1.5
    var aim=e.p.direction_to(ahead(g,.9)).angle()
    var way=1. if g.rng.randf()<.5 else -1.
    for i in 4+int(id>0)+int(w.stage==3):
        var angle=aim+way*(i-2)*.25
        g.kings.fan(g,e.p,angle,15.,.125,t+.28*i,24)
        flash_at(w,g.r.time+t+.28*i,e.p,angle)
    e.still_until=g.r.time+t+1.3
    return 5.8

# Shells along the course, high in the air for a while.
func shells(g,e):
    var me=g.player
    var course=Vector2.from_angle(me.v.angle() if me.v.length()>1. else me.dir)
    for i in 4+id+int(g.r.armada.stage>1):
        g.danger(ahead(g,.7)+course*[0.,3.9,-1.6,6.6,2.4,-4.,8.2][i]+course.orthogonal()*[0.,1.2,3.5,-2.2,-4.2,-1.6,1.6][i],1.9,1.7+.24*i,24)
        g.r.zones[-1].merge({"shell":"flag%d_%d"%[e.turn,i],"from":e.p})
    g.effect(e.p,"gun")
    g.effects[-1].merge({"axis":Vector2.UP,"enemy":true,"pitch":.7,"weight":1.4})
    g.powder.at(g,"thump",e.p.lerp(me.p,.4),2.,.75)
    return 4.6

# Long balls, one after the other. From the second stage on each consort adds one of its own.
func long(g,e):
    var w=g.r.armada
    # Longer than it was: turning hard no longer lets a ball pass through the ship. The great attacks likewise.
    var t=1.75
    for i in 2:
        var aim=e.p.direction_to(ahead(g,t*.55+.5*i)).angle()
        g.kings.lane(g,e.p,aim,18.,1.,t+.55*i,26)
        flash_at(w,g.r.time+t+.55*i,e.p,aim)
    e.still_until=g.r.time+t+.6
    if w.stage>1:
        for c in g.enemies:
            if not c.has("consort") or c.hp<=0 or c.p.distance_to(g.player.p)>15.:continue
            var aim=c.p.direction_to(ahead(g,t*.7)).angle()
            g.kings.lane(g,c.p,aim,16.,.8,t+1.1,20)
            flash_at(w,g.r.time+t+1.1,c.p,aim,c.id)
            c.still_until=g.r.time+t+1.1
    return 5.

# Its own great attack, another one in every battle. Each leaves a way out, and the way out is shown.
func great(g,e):
    var w=g.r.armada
    w.greats=w.get("greats",0)+1
    match id:
        0:
            # The Black Flag: every gun on one ring of water round the captain.
            if w.greats==1:g.say("Thoát qua khe hở")
            var before=g.r.zones.size()
            g.kings.circle(g,ahead(g,.5),4.6,8,1.8,2.1,.05,25,{"from":e.p})
            for i in range(before,g.r.zones.size()):g.r.zones[i].shell="great%d_%d"%[w.greats,i-before]
            g.danger(ahead(g,.5),2.2,3.05,25)
            g.r.zones[-1].merge({"shell":"greatm%d"%w.greats,"from":e.p})
            e.still_until=g.r.time+1.2
            return 5.
        1:
            # The Storm: a wall of water with one gap, then another from the side.
            if w.greats==1:g.say("Sóng lớn  ·  Lái vào khe hở")
            var way=e.p.direction_to(g.player.p).angle()
            g.kings.tide_from(g,e.p,way,2.2)
            e.still_until=g.r.time+2.3
            return 5.6
        _:
            # Heaven's Wrath: pressure runs outward from the flagship in rings with two gaps.
            if w.greats==1:g.say("Lọt qua khe hở")
            var base=e.p.direction_to(ahead(g,1.2)).angle()+g.rng.randf_range(.3,.6)*(1. if g.rng.randf()<.5 else -1.)
            for i in 1+int(w.stage==3):
                var ring=g.kings.ring(g,e.p,base+i*.8,.56,5.2,1.9+1.5*i,24,Color("ff6a3a"))
                ring.until=ring.go+22./ring.speed
            e.still_until=g.r.time+3.2
            return 6.2

# Muzzle flashes for the wedges and lanes, at the moment they hurt; and the flagship's other side speaks to our line.
func chief_guns(g):
    var r=g.r
    var w=r.armada
    var e=g.sides.ships.get(w.get("chief",-1))
    if e==null or e.hp<=0:
        # Its fire dies with it.
        if w.has("fire") and r.has("sea"):r.sea.lanes.clear()
        w.erase("fire")
        return
    var list=w.get("fire",[])
    for i in range(list.size()-1,-1,-1):
        if r.time<list[i][0]-.04:continue
        var axis=Vector2.from_angle(list[i][2])
        var gone=list[i][3] and not (g.sides.ships.has(list[i][3]) and g.sides.ships[list[i][3]].hp>0)
        for k in (0 if gone else 2):
            g.effect(list[i][1]+axis*1.3+axis.orthogonal()*(k*2-1)*1.1,"gun")
            g.effects[-1].merge({"axis":axis,"enemy":true,"pitch":.72,"weight":1.5})
        g.powder.at(g,"broadside",e.p.lerp(g.player.p,.5),0.,.85)
        list.remove_at(i)
    if r.time>=e.salute:
        e.salute=r.time+2.7
        var best=null
        var least=12.
        for b in r.boats:
            if b.has("ally") and b.hp>0 and b.p.distance_to(e.p)<least:
                least=b.p.distance_to(e.p)
                best=b
        if best!=null:g.sides.volley(g,e,best,e.p.direction_to(best.p),least)

# --- the end -----------------------------------------------------------------------------------
# Called in the fight after all blows have fallen. True when the voyage is over.
func verdict(g):
    var r=g.r
    var w=r.armada
    if w.has("over"):
        if r.time>=w.over+END:g.finish(true)
        return
    if w.flag==1 and not g.enemies.any(func(e):return e.has("flagship") and e.hp>0):
        triumph(g)
        return
    if w.has("broken") and r.time>=w.broken:
        r.late=true
        r.end_title="Hạm đội tan vỡ"
        g.finish(false)

func triumph(g):
    var r=g.r
    var w=r.armada
    w.over=r.time
    w.flag=2
    w.theirs=0
    r.zones.clear()
    r.barrage.clear()
    if r.has("sea"):
        for key in r.sea:r.sea[key].clear()
    w.erase("fire")
    for i in range(g.shots.size()-1,-1,-1):
        if not g.shots[i].good:g.shots.remove_at(i)
    # The rest strike their colours and turn away.
    for e in g.enemies:
        if e.hp<=0:continue
        e.erase("aim_at")
        e.erase("shock_at")
        e.rush=0.
        e.yielded=r.time+30.
        e.v=(Vector2(signf(e.p.x)*.5,-1.)).normalized()*3.6
    g.grant("shield",END+1.)
    g.remaining=0.
    g.feel.shake=maxf(g.feel.shake,.8)
    if not g.test and not g.ui.calm():g.chain_slow=1.3

func aftermath(g):
    var r=g.r
    var w=r.armada
    var t=r.time-w.over
    w.mine=0
    w.others=0
    for b in r.boats:
        if not b.has("ally"):continue
        w.mine+=1
        b.quarry=0
        b.post=g.player.p+Vector2(b.berth*.62,3.6+absf(b.berth)*.28)
        if t>.9 and g.views.has(b.id):g.views[b.id].cheer_at=w.over+1.
    for e in g.enemies:
        if e.has("yielded"):e.dir=rotate_toward(e.dir,e.v.angle(),g.step_now*.9)
    # Fire runs along the flagship, then its magazine goes and the sea jumps. The rest haul down their colours, and every friendly
    # ship fires into the air.
    var at=w.get("grave",g.player.p)
    var n=int(t/.22)
    while n>w.get("sparks",-1):
        var k=w.get("sparks",-1)+1
        w.sparks=k
        if k<11:
            g.effect(at+Vector2.from_angle(k*2.4)*(.4+.16*k),"blast" if k%3==0 else "burst")
            g.effects[-1].merge({"element":0,"h":.5+.2*(k%4)},true)
            g.feel.shake=maxf(g.feel.shake,.25)
            if k%2==0:g.powder.at(g,"boom",at.lerp(g.player.p,.5),-2.,.8+.05*(k%4))
        elif k==12:
            for i in 9:
                g.effect(at+(Vector2.from_angle(i*TAU/8.)*(1.6+.8*(i%2)) if i else Vector2.ZERO),"wreck" if i%3==0 else "blast")
                g.effects[-1].merge({"element":0,"h":.6+.5*(i%3)},true)
            for i in 10:g.effect(at+Vector2.from_angle(i*TAU/10.)*(3.4+.9*(i%2)),"spout")
            g.battery.wave(g,at,7.)
            g.signal_wave(at,17.,"ffce7a")
            g.feel.shake=maxf(g.feel.shake,1.1)
            g.strike=maxf(g.strike,.4)
            g.powder.at(g,"thunder",g.player.p,3.,.7)
            g.ui.buzz(120)
            if not g.test and not g.ui.calm():g.chain_slow=maxf(g.chain_slow,.7)
        elif k==15:
            g.sides.surrender(g)
            g.powder.at(g,"cheer",g.player.p,3.)
        elif k>15 and k<29:
            var b=r.boats[k%maxi(1,r.boats.size())] if r.boats else g.player
            g.effect(b.p,"gun")
            g.effects[-1].merge({"axis":Vector2.UP,"h":1.4,"escort":true,"weight":.9},true)

func settle_up(g,story,won):
    var r=g.r
    var w=r.armada
    var spent=maxi(1,int(r.time-(END if won else 0.)))
    r.rank_score=(10000+maxi(0,3600-spent)) if won else 0
    if not won:
        r.gifts.append("Thân kỳ hạm địch: %d%%"%ceili(100.*w.get("flag_hp",1.)) if w.flag>0 else "Tàu địch còn lại: %d"%(w.theirs+w.get("others",0)+1))
        return
    var first=story.fleet_best[id]==0
    if first:
        if not story.owns(16):r.gifts.append(g.Dock.UNIQUE[16])
        story.diamonds+=GEMS[id]
        g.dock.cycle.shards+=SHARDS[id]
        r.gifts.append("+%d kim cương"%GEMS[id])
        r.gifts.append("%d mảnh thức tỉnh"%SHARDS[id])
    if fresh(story,id):
        story.fleet_day[id]=story.today()
        r.gold+=SPOILS[id]
        for i in r.blue.size():
            if g.dock.available(0,i):r.blue[i]+=int(PLANS[id]/2.)
        r.gifts.append("Thưởng ngày +%d vàng"%SPOILS[id])
    else:r.gold+=AGAIN
    if first or spent<story.fleet_best[id]:
        story.fleet_best[id]=spent
        r.gifts.append("Kỷ lục mới")

# --- pictures -----------------------------------------------------------------------------------
# The reserves are seen: sails behind both lines, fewer as they are called in. The flagship waits among them.
const RANK=[0.,-7.,7.,-12.5,12.5,-3.5,3.5,-10.,10.]
func draw(g):
    var w=war(g)
    if w.is_empty() or g.mode not in ["play","pause"]:return
    var sway=g.clock*1.1
    for side in 2:
        var count=mini(w.theirs if side==0 else w.ours,7 if side==0 else 4)
        for i in count:
            var slot=i+1 if side==0 else i+1
            var at=Vector2(RANK[slot]+.4*sin(sway*.4+i),w.front+((-20.5-2.6*(i%2)) if side==0 else (22.+2.*(i%2))))
            if absf(at.y-g.player.p.y)>27.:continue
            var look=("lod_tier_"+g.FACTION[g.r.zone][[0,1,0,2][i%4]]) if side==0 else "tier_"+g.Kin.NAME[HIRED[id][i%HIRED[id].size()]]+"_2"
            var key="rank%d_%d"%[side,i]
            var fresh_one=not g.extras.has(key)
            g.visual_extra(key,look,at,.58,.03+.05*sin(sway+i*1.7),(PI*.5+.35*sin(i*2.3)) if side==0 else (-PI*.5+.2*sin(i*1.9)))
            if fresh_one:
                g.extras[key].mesh=g.sides.light(g.models,look.trim_prefix("lod_"))
                g.extras[key].material_override=cloth_of(g,side)
            g.extras[key].rotation.x=.05*sin(sway*.9+i)
    if w.flag==0:
        w.flag_at=Vector2(1.5*sin(sway*.15),w.front-24.5)
        if absf(w.flag_at.y-g.player.p.y)<30.:
            var fresh_one=not g.extras.has("rankflag")
            g.visual_extra("rankflag","tier_"+FLAG[id],w.flag_at,1.12,.04+.05*sin(sway),PI*.5)
            if fresh_one:
                g.extras.rankflag.mesh=g.sides.light(g.models,"tier_"+FLAG[id])
                g.extras.rankflag.material_override=cloth_of(g,2)

# Listed with the other daylight materials, so night, weather and lightning reach it.
func cloth_of(g,side):
    var key="rank%d"%side
    if not g.models.daylight.has(key):
        var mat=g.models.paint.duplicate()
        var tone=[g.sides.hostile_sail,BLUE,flag_sail(g)][side]
        mat.set_shader_parameter("vessel",true)
        mat.set_shader_parameter("livery",Vector4(tone.r,tone.g,tone.b,1.))
        g.models.daylight[key]=mat
    return g.models.daylight[key]
func clear_out(g):
    for side in 3:g.models.daylight.erase("rank%d"%side)

# The eye stands a little higher than usual and looks north, where the enemy is.
func lens(g):
    var w=war(g)
    if w.is_empty() or g.mode=="result":return
    var r=g.r
    var north=3.4
    g.cam.size*=1.14
    var focus=g.player.p-Vector2(0.,1.4+north)
    g.cam.position+=g.to3(Vector2(0.,-north))
    if g.ui.calm() and not w.has("over"):return
    if r.start and r.time<ENTER:
        # First the enemy's sails from one end to the other, then home.
        var look=smoothstep(0.,.8,r.time)*(1.-smoothstep(3.,ENTER-.1,r.time))
        g.cam.position+=g.to3((Vector2(lerpf(-2.2,2.2,r.time/ENTER),w.front-13.)-focus)*look)
        g.cam.size*=1.-.05*look
    elif w.has("flag_from") and r.time<w.flag_from+2.6:
        var look=smoothstep(0.,.5,r.time-w.flag_from)*(1.-smoothstep(1.8,2.6,r.time-w.flag_from))
        var e=g.sides.ships.get(w.chief)
        if e!=null:g.cam.position+=g.to3((e.p-focus).limit_length(15.)*.8*look)
        g.cam.size*=1.-.14*look
    elif w.has("over"):
        var t=r.time-w.over
        var look=smoothstep(0.,.5,t)*(1.-smoothstep(3.,3.9,t))
        g.cam.position+=g.to3((w.get("grave",focus)-focus)*look)
        g.cam.size*=1.-.24*look
