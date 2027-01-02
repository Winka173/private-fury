extends RefCounted
# What each ship does by itself (its passive) and what its one button does (its skill). Numbers of the ships are their places in
# loadout.gd HULLS; the words are NAMES, SKILLS, SALVO_NAMES and SALVOS there, the pictures fury/deeds.gd.
# A passive never asks for anything: it is always on, or runs on a clock, a sinking, a ram or a hit taken.
# On no ship do the two do the same job, and no two ships share a skill. tools/kit_test.gd weighs all twenty-five.
const AIMED=[2,3,4,5,6,8,9,10,12,13,15,16,17,18,19,20,21,22,23,24]  # skills that wait for an enemy within REACH
const REACH=19.
const NAP=1.75             # seconds after a press in which nothing charges
# Passives that run on a clock: seconds between two goes, and how near an enemy must be.
const CLOCKS={3:[6.,18.],11:[8.,13.],13:[8.,13.],18:[9.,14.]}
const WINGS=2.6            # Song Kinh: seconds between two answers of the escorts
const VOLLEYS=4.           # Phao Dai: every fourth volley speaks on both sides
const BOUNCE=3             # Quy Thuyen: one side hit in so many bounces
const MIRROR=4.            # Guong Tien Ca: seconds between two shells turned back
const RAGE=.8              # Da Xoa: share the guns gain as the hull goes to nothing
const FAR=1.25             # Hai Ung: reach of the guns
const HIDE=.02             # Te Giac: hull mended by a ram
const PEARL=.02            # Long Vuong: hull mended by a sinking
const ANSWER=2.            # Thiet Giap: the volley after a hit
const DREAD=[9.,.4]        # Hai Tac: how near, and the share of reloading the fear takes
const SPARK=[6,2.]        # Loi Dieu: every sixth shell, and how long the ship lies dead
const POUNCE=3.            # Bach Ho: the first shell into every ship
const SPIN=1.5             # Loc Xoay: how much faster it comes about
const PULL=[9.,6.]         # Thuyen Go: how near a crate must be, and how fast it comes
const PLATE=.25            # Thiet Giap, skill: what still comes through
const LUCK=2.              # Ky Lan, skill
const HONEY=[7.5,7.,1.5]   # Ong Chua, skill: radius, seconds, how much harder everything hits in it
const SMOKE=[5.5,7.]       # Quy Thuyen, skill: radius, seconds
const FLAME=[11.5,.6,4.]   # Hoa Long, skill: reach, half angle, seconds
const SAWS=[9.,1.9]        # Ca Dao, skill: how far out, seconds there and back
const BIND=[6,7.,.5]       # Nom Rom, skill: ships bound, seconds, share each of the others feels
const HIRE=[3,8.]          # Cho Noi, skill: ships bought, seconds

# One plain blow at the ship's own level. The numbers below count in these.
func might(g):return g.strength()/.13
func big(e):return e.boss or e.has("fort") or e.has("flagship")

# --- the button -----------------------------------------------------------------------
func press(g,point=null):
    if not g.can_salvo():return false
    var r=g.r
    var p=g.player.p
    if point==null:
        var target=g.near(p,REACH)
        if not target:target=g.bastions.target(g,p,REACH)
        if target:point=target.p+target.v*(g.SALVO_FLIGHT+.39)
        elif g.pilot in AIMED:
            g.say("Chưa có mục tiêu trong tầm")
            return false
        else:point=p+Vector2.from_angle(g.player.dir)*8.
    r.salvos+=1
    r.charge=0.
    r.salvo_lock=r.time+NAP
    if g.sfx.size()>6:g.sfx[6].play()
    g.say(g.Dock.SALVO_NAMES[g.pilot])
    g.hold_title()
    act(g,point)
    g.deeds.skill(g,g.pilot)
    return true

func act(g,aim):
    var r=g.r
    var p=g.player.p
    var m=might(g)
    match g.pilot:
        0:g.heal(roundi(g.player.max*.35))
        1:
            fly(g,4.,["dash"])
            r.land_at=r.time+4.
        2:for key in ["stampede","dodge","dash"]:g.grant(key,3.)
        3:r.honey=[crowd(g,10.,p).lerp(p,.35),r.time,r.time+HONEY[1]]
        4:
            var prey=near_by(g,REACH)
            prey.sort_custom(func(a,b):return a.hp>b.hp)
            g.arms.whales(g,prey.slice(0,2),98.*m)
        5:
            var prey=near_by(g,17.)
            for i in 12 if prey else 0:
                var wait=.16*i
                var e=prey[i%prey.size()]
                var land=e.p+(Vector2.ZERO if e.ice>0. else e.v*(wait+g.SALVO_FLIGHT))+Vector2.from_angle(i*2.4)*(.2 if i<prey.size() else .9)
                r.barrage.append([p,land,r.time+wait])
            if not prey:g.volley_at(aim)
        6:
            # The sea itself answers: two rings of foam run out from the hull and throw what they meet.
            r.surge=[p,r.time]
            g.feel.shake=maxf(g.feel.shake,.34)
            # No two gaps alike, or the columns of water read as a grid.
            for i in 12:g.effect(p+Vector2.from_angle(g.player.dir+i*2.4)*(3.4+4.*fposmod(i*.618,1.)),"spout")
            for e in near_by(g,10.):
                g.hit(e,120.*m)
                throw(g,e,p,15.)
        7:g.grant("plated",8.)
        8:
            # Every hook bites. What goes down by it hands its crate over the rail.
            for e in near_by(g,14.).slice(0,6):
                e.robbed=true
                g.hit(e,60.*m)
                e.erase("robbed")
        9:for e in near_by(g,REACH).slice(0,8):strike(g,p,e,90.*m)
        10:r.flame=[r.time,r.time+FLAME[2],g.player.dir]
        11:for i in 4:g.rules.launch(g,"ghost",p+Vector2.from_angle(g.player.dir+i*TAU/4.+.8)*2.6,9.)
        12:
            # Life runs from their hulls into this one.
            var got=0.
            r.drain=[[],r.time]
            for e in near_by(g,12.).slice(0,5):
                got+=.15 if big(e) else .06
                r.drain[0].append(e.p)
                g.hit(e,50.*m)
            g.heal(roundi(g.player.max*minf(.3,got)))
        13:r.extra_vortex=[crowd(g,REACH,aim),r.time+7.,false,r.time,16.*m]
        14:r.smoke=[r.time,r.time+SMOKE[1]]
        15:
            g.volley_at(aim)
            var first=r.barrage.size()
            g.volley_at(aim)
            for i in range(first,r.barrage.size()):r.barrage[i][2]+=1.7
        16:g.grant("freeze",3.)
        17:r.saws=[r.time,{},0]
        18:r.bound=[near_by(g,REACH).slice(0,BIND[0]).map(func(e):return e.id),r.time,r.time+BIND[1]]
        19:r.gale=[3,r.time,24,13.*m]
        20:
            # A roar runs out over the water. Whoever hears it puts the helm about and runs.
            r.surge=[p,r.time,"ffc27a"]
            g.feel.shake=maxf(g.feel.shake,.34)
            g.powder.emit(g,"horn",p,-9.,.62,.9)
            for e in near_by(g,12.):
                g.hit(e,45.*m)
                if e.hp>0 and not big(e):
                    e.fear=r.time+4.
                    for key in ["shock_at","aim_at"]:e.erase(key)
                    e.uncork=0
                elif e.boss:e.reload+=2.5
        21:g.grant("lucky",7.)
        22:
            r.fan_from=r.time
            r.fan_until=r.time+4.
        23:
            r.cool.fill(0.)
            g.craft.salvo(g)
        24:
            # Gold changes hands: three ships turn their guns. A ruler is not for sale, but his crew fights over the purse.
            r.paid_out=[[],r.time]
            var left=HIRE[0]
            for e in near_by(g,REACH):
                if left<=0:break
                left-=1
                r.paid_out[0].append(e.p)
                if big(e):g.hit(e,110.*m)
                else:hire(g,e)

# --- passives and what a skill leaves running -------------------------------------------
func tick(g,dt):
    var r=g.r
    var p=g.player.p
    var m=might(g)
    aftermath(g,dt,m)
    mate(g)
    for job in r.get("pyres",[]).duplicate():
        if r.time<job[1]:continue
        r.pyres.erase(job)
        g.area(job[0],3.8,16.*m,0)
    match g.pilot:
        0:
            # Crates find their own way to the Wooden Boat.
            for box in r.loot:
                var gap=p-box.p
                if gap.length()<PULL[0] and not box.has("rescue"):box.p+=gap.normalized()*minf(gap.length(),PULL[1]*dt)
        8:
            for e in near_by(g,DREAD[0]):
                e.reload+=dt*DREAD[1]
                if e.has("foe") and e.has("next"):e.next+=dt*DREAD[1]
    if not CLOCKS.has(g.pilot):return
    var clock=CLOCKS[g.pilot]
    if r.time<r.get("clock_at",clock[0]*.5) or g.near(p,clock[1])==null:return
    r.clock_at=r.time+clock[0]
    match g.pilot:
        3:g.rules.launch(g,"bee",p,6.)
        11:for key in ["dodge","phantom"]:g.grant(key,2.)
        13:
            # A wave gets up beside the ship and breaks over the nearest enemy.
            var e=g.near(p,clock[1])
            r.breaker={"from":p,"foe":e.id,"to":e.p,"born":r.time,"end":r.time+clampf(p.distance_to(e.p)/11.,.35,1.2)}
        18:g.rules.launch(g,"bait",p,4.)

func aftermath(g,dt,m):
    var r=g.r
    var p=g.player.p
    if r.has("gale") and r.time>=r.gale[1]:
        var n=r.gale[2]
        for i in n:g.fire(p,Vector2.from_angle((i+.5*(r.gale[0]%2))*TAU/n),true,r.gale[3])
        r.gale[0]-=1
        r.gale[1]=r.time+.45
        if r.gale[0]<=0:r.erase("gale")
    if r.has("land_at") and r.time>=r.land_at:
        # The Sea Eagle comes down flat, and the sea jumps.
        r.erase("land_at")
        r.surge=[p,r.time]
        g.feel.shake=maxf(g.feel.shake,.4)
        for i in 10:g.effect(p+Vector2.from_angle(i*TAU/10.)*(2.4 if i%2 else 4.4),"spout")
        g.effect(p,"splash")
        for e in near_by(g,9.):
            g.hit(e,130.*m)
            throw(g,e,p,8.)
    if r.has("honey"):
        if r.time>=r.honey[2]:r.erase("honey")
        else:for e in g.enemies:if sticky(r,e) and not big(e):e.still_until=r.time+.25
    if r.has("smoke"):
        if r.time>=r.smoke[1]:r.erase("smoke")
        else:
            # Nobody can lay a gun on what he cannot see: shells swerve off into the murk.
            for shot in g.shots:
                if shot.good or shot.has("duel") or shot.has("lost") or shot.p.distance_to(p)>SMOKE[0]:continue
                shot.lost=true
                shot.v=shot.v.rotated((1. if (shot.p-p).cross(shot.v)>0. else -1.)*.95)
                shot.erase("end_at")
                shot.life=minf(shot.life,1.1)
            if r.time>=r.get("choke_at",0.):
                r.choke_at=r.time+.5
                for e in near_by(g,SMOKE[0]+1.5):g.hit(e,7.*m)
    if r.has("flame"):
        if r.time>=r.flame[1]:r.erase("flame")
        else:
            # The dragon turns its head after the nearest ship.
            var prey=g.near(p,FLAME[0]+3.)
            if prey:r.flame[2]=rotate_toward(r.flame[2],p.direction_to(prey.p).angle(),dt*4.)
        if r.has("flame") and r.time>=r.get("flame_at",0.):
            r.flame_at=r.time+.25
            for e in near_by(g,FLAME[0]+1.):
                if absf(angle_difference(r.flame[2],p.direction_to(e.p).angle()))<FLAME[1]+atan2(e.size*1.5,p.distance_to(e.p)):g.hit(e,17.*m,0)
    if r.has("saws"):
        var u=(r.time-r.saws[0])/SAWS[1]
        if u>=1.:r.erase("saws")
        else:
            for i in 4:
                var at=saw_at(g,i,u)
                for e in near_by(g,SAWS[0]+4.):
                    var key=[i,e.id,u>.5]
                    if r.saws[1].has(key) or e.p.distance_to(at)>1.1+e.size*1.6:continue
                    r.saws[1][key]=true
                    g.hit(e,24.*m,-1,at,at.direction_to(e.p))
    if r.has("bound") and r.time>=r.bound[2]:r.erase("bound")
    if r.has("breaker") and r.time>=r.breaker.end:
        var w=r.breaker
        r.erase("breaker")
        g.effect(w.to,"splash")
        g.signal_wave(w.to,3.4,"8ff8ff")
        for e in near_by(g,20.):
            if e.p.distance_to(w.to)>3.+e.size:continue
            g.hit(e,(34. if e.id==w.foe else 17.)*m)
            throw(g,e,w.from,12.)
    elif r.has("breaker"):
        var e=g.arms.by_id(g,r.breaker.foe)
        if e:r.breaker.to=e.p

# Where one of the four saws is: out from both sides, a little ahead or astern, and home again to the moving ship.
func saw_at(g,i,u):
    var side=-1. if i%2 else 1.
    var way=g.player.dir+side*(PI*.5+(.42 if i<2 else -.42)*(1.-1.2*u))
    return g.player.p+Vector2.from_angle(way)*(.8+SAWS[0]*sin(PI*u))

func sticky(r,e):return r.has("honey") and e.p.distance_to(r.honey[0])<HONEY[0]

func throw(g,e,from,power):
    if e.hp<=0 or big(e):return
    e.v=from.direction_to(e.p)*power
    e.swell=from.direction_to(e.p)*1.6
    e.rush=0.
    e.erase("shock_at")
    e.reload=maxf(e.reload,1.5)

# A gun of the ship has spoken.
func fired(g,gun):
    var r=g.r
    if g.pilot==4 and r.time>=r.get("wings_at",0.):
        r.wings_at=r.time+WINGS
        g.grant("wing_burst",.24)
    if g.pilot==5:
        # Quick guns count for less, so a volley is a volley with any fitting.
        r.rounds=r.get("rounds",0.)+g.Dock.RELOAD[gun]/3.4/maxf(1.,r.units.size()*.5)
        if r.rounds>=VOLLEYS:
            r.rounds=0.
            both_sides(g,3,10.*might(g))

# How much harder gun number i hits this time.
func charge_of(g,i):
    var r=g.r
    var k=1.
    if g.buff("lucky"):k*=LUCK
    if r.has("answer") and i<r.answer.size() and r.answer[i]:
        r.answer[i]=false
        k*=ANSWER
    if r.get("mate",-1)==3:
        r.eighth=r.get("eighth",0)+1
        if r.eighth%8==0:k*=2.
    return k

func reach(g):return FAR if g.pilot==1 else 1.
func haste(g):return 1.+RAGE*(1.-clampf(float(g.player.hp)/g.player.max,0.,1.)) if g.pilot==12 else 1.
# The archers: the Flying Fish's, and anybody's under the crossbowman.
func archers(g):return (2. if g.pilot==6 else 1.)*(1.5 if g.r.get("mate",-1)==5 else 1.)

# A blow of ours is about to land: what the ship and its skill add to it. "shell" says that it came from a gun.
func worth(g,e,amount,shell):
    var r=g.r
    if r.get("mate",-1)==9 and e.boss:amount*=1.12
    if sticky(r,e):amount*=HONEY[2]
    if not shell:return amount
    if g.pilot==20 and not e.get("pounced",false):
        e.pounced=true
        e.clawed=r.time
        amount*=POUNCE
    if g.pilot==9:
        r.jolts=r.get("jolts",0)+1
        if r.jolts%SPARK[0]==0:
            e.jolted=r.time
            if big(e):e.reload+=SPARK[1]*.5
            else:e.snare=maxf(e.get("snare",0.),r.time+SPARK[1])
    return amount

# What was done to one of the bound ships is felt by the others.
var sharing=false
func shared(g,e,took):
    var r=g.r
    if sharing or took<=0. or not r.has("bound") or not e.id in r.bound[0]:return
    sharing=true
    for o in g.enemies.duplicate():
        if o.id!=e.id and o.hp>0 and o.id in r.bound[0]:g.hit(o,took*BIND[2])
    # One ship alone has nobody to share with: the needle goes into her twice.
    if r.bound[0].size()==1 and e.hp>0:g.hit(e,took*BIND[2])
    sharing=false

# The ship took a blow.
func hurt(g):
    g.r.hurt_at=g.r.time
    if g.pilot==7:g.r.answer=g.r.units.map(func(_x):return true)

# Bow first into somebody.
func rammed(g):
    if g.pilot!=2 or g.r.time<g.r.get("hide_at",0.):return
    g.r.hide_at=g.r.time+2.5
    g.heal(roundi(g.player.max*HIDE))

# A ship went down: powder waits for the next step, so one sinking never runs inside another.
func sunk(g,foe):
    var r=g.r
    if g.pilot==16:g.heal(roundi(g.player.max*PEARL))
    if g.pilot==10 and not foe.boss:
        if not r.has("pyres"):r.pyres=[]
        r.pyres.append([foe.p,r.time+.18])

# --- ships for hire, ships in fear -------------------------------------------------------
func hire(g,e):
    e.hired=g.r.time+HIRE[1]
    e.yielded=INF
    e.next_shot=g.r.time+.5
    for key in ["shock_at","aim_at","ambush_until","approaching"]:e.erase(key)
    e.rush=0.
    e.uncork=0

# Sails for the player till the purse is empty. False when she is an enemy again.
func serve(g,e,dt):
    var r=g.r
    if r.time>=e.hired:
        e.erase("hired")
        e.erase("yielded")
        e.reload=2.
        return false
    var goal=null
    var least=18.
    for o in g.enemies:
        if o.hp>0 and not o.has("yielded") and o.p.distance_to(e.p)<least:
            goal=o
            least=o.p.distance_to(e.p)
    var aim=goal.p if goal else g.player.p
    var way=e.p.direction_to(aim)
    if e.p.distance_to(aim)<5.5:way=way.orthogonal()
    for o in g.enemies+[g.player]:
        if o!=e and o.p.distance_to(e.p)<2.6:way+=o.p.direction_to(e.p)*1.5
    g.turn_ship(e,way.angle(),dt,1.9,6.)
    e.v=e.v.lerp(Vector2.from_angle(e.dir)*3.2,1.-exp(-5.*dt))
    e.p=g.constrain(e.p+e.v*dt,e.size*1.48)
    if goal and least<13. and r.time>=e.next_shot:
        e.next_shot=r.time+1.1
        for i in 2:
            g.fire(e.p,e.p.direction_to(goal.p+goal.v*.4).rotated((i-.5)*.07),true,9.*might(g),-1,17.,{"p":e.p,"dir":e.dir,"size":e.size,"target":goal.id})
        e.fired_at=r.time
    return true

# --- the captain -------------------------------------------------------------------------
# What the one at the helm does over time; the rest is asked for where it matters (r.mate).
func mate(g):
    var r=g.r
    match int(r.get("mate",-1)):
        0:
            if r.time-r.get("hurt_at",0.)<5. or g.player.hp>=g.player.max or r.time<r.get("patch_at",0.):return
            r.patch_at=r.time+1.
            g.heal(maxi(1,roundi(g.player.max*.01)))
        11:
            if g.player.hp<=0 or g.player.hp>g.player.max*.25 or r.has("saved"):return
            r.saved=r.time
            g.heal(roundi(g.player.max*.25))
            g.say("Chín Mạng cứu tàu!")

# A shell is about to strike the ship. True when it goes back where it came from instead.
func turned(g,shot,contact):
    var r=g.r
    if g.buff("shield") or g.buff("dodge"):return false
    if 4 in r.uniques and r.time>=r.get("mirror_at",0.):
        r.mirror_at=r.time+MIRROR
        g.worn("mirror",shot.p,1.,{"axis":-shot.v.normalized()})
        back(g,shot,1.)
        return true
    if g.pilot==14:
        var spot=(contact-g.player.p).rotated(-g.player.dir)
        if absf(spot.y)>absf(spot.x)*.35:
            r.sided=r.get("sided",0)+1
            if r.sided%BOUNCE==0:
                back(g,shot,1.)
                return true
    return false

# --- pieces -------------------------------------------------------------------------------
func back(g,shot,share):g.fire(shot.p,-shot.v.normalized(),true,shot.damage*share*maxf(1.,might(g)),-1,13.)

func fly(g,seconds,more=[]):
    g.r.aloft_for=seconds
    for key in ["aloft","dodge"]+more:g.grant(key,seconds)

func near_by(g,reach):
    var p=g.player.p
    var list=g.enemies.filter(func(e):return e.hp>0 and not e.has("yielded") and e.p.distance_to(p)<reach)
    list.sort_custom(func(a,b):return a.p.distance_squared_to(p)<b.p.distance_squared_to(p))
    return list

# The middle of the thickest knot of enemies.
func crowd(g,reach,otherwise):
    var best=otherwise
    var most=0
    for e in near_by(g,reach):
        var mates=g.enemies.filter(func(o):return o.hp>0 and o.p.distance_to(e.p)<5.)
        if mates.size()<=most:continue
        most=mates.size()
        best=mates.reduce(func(sum,o):return sum+o.p,Vector2.ZERO)/most
    return best

func strike(g,from,e,power):
    g.r.links.append([from,e.p,g.r.time+.42])
    g.hit(e,power,1)

func both_sides(g,guns,power):
    for side in [-1,1]:
        for i in guns:g.fire(g.player.p,Vector2.from_angle(g.player.dir+side*PI*.5+(i-(guns-1)*.5)*(.25 if guns<4 else .13)),true,power)
