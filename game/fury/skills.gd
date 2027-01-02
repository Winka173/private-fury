extends RefCounted
# What each ship does by itself (its passive) and what its one button does (its skill). Numbers of the ships are their places in
# loadout.gd HULLS; the words are NAMES, SKILLS, SALVO_NAMES and SALVOS there, the pictures pageant.gd salvo().
# A passive never asks for anything: it runs on a clock, on a sinking, on a ram, on a hit taken, or on sailing straight.
const AIMED=[3,4,5,6,8,9,10,12,13,15,16,18,19,20,21,22,23,24]  # skills that wait for an enemy within REACH
const REACH=19.
const NAP=1.75             # seconds after a press in which nothing charges
# Passives that run on a clock: seconds between two goes, and how near an enemy must be.
const CLOCKS={1:[14.,13.],3:[6.,18.],11:[12.,13.],13:[14.,15.],18:[9.,14.],19:[9.,12.]}
const WINGS=2.6            # Song Kinh: seconds between two answers of the escorts
const VOLLEYS=4.           # Phao Dai: every fourth volley speaks on both sides
const BOUNCE=3             # Quy Thuyen: one side hit in so many bounces
const MIRROR=4.            # Guong Tien Ca: seconds between two shells turned back
const RAGE=.8              # Da Xoa: share the guns gain as the hull goes to nothing

# One plain blow at the ship's own level. The numbers below count in these.
func might(g):return g.strength()/.13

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
    g.artillery.pyre.shows.salvo(g,g.pilot)
    act(g,point)
    return true

func act(g,aim):
    var r=g.r
    var p=g.player.p
    var m=might(g)
    match g.pilot:
        0:g.heal(roundi(g.player.max*.35))
        1:fly(g,4.,["dash","rapid"])
        2,17:for key in ["stampede","dodge","dash"]:g.grant(key,3. if g.pilot==2 else 3.5)
        3:for i in 8:g.rules.launch(g,"bee",p+Vector2.from_angle(g.player.dir+i*TAU/8.)*3.2,6.)
        4:g.grant("wing_burst",6.)
        5:
            r.cool.fill(0.)
            g.grant("rapid",5.)
            both_sides(g,7,16.*m)
        6:
            # The sea itself answers: two rings of foam run out from the hull and throw what they meet.
            r.surge=[p,r.time]
            g.feel.shake=maxf(g.feel.shake,.34)
            for i in 12:g.effect(p+Vector2.from_angle(i*TAU/12.)*(3.1 if i%2 else 5.6),"spout")
            for e in near_by(g,10.):
                g.hit(e,70.*m)
                if e.boss or e.has("fort") or e.has("flagship"):continue
                e.v=p.direction_to(e.p)*15.
                e.swell=p.direction_to(e.p)*1.6
                g.chill(e,2.5)
        7:g.grant("shield",6.)
        8:
            # Every hook bites. What is nearly done for is emptied and goes down, and its crate comes over the rail.
            for e in near_by(g,14.).slice(0,6):
                e.robbed=true
                g.hit(e,45.*m)
                if e.hp>0 and e.hp<e.max/3. and not (e.boss or e.has("fort") or e.has("flagship")):g.hit(e,e.hp*3.)
                e.erase("robbed")
        9:for e in near_by(g,REACH).slice(0,8):strike(g,p,e,90.*m)
        10,15,21:
            g.volley_at(aim)
            if g.pilot==15:
                var first=r.barrage.size()
                g.volley_at(aim)
                for i in range(first,r.barrage.size()):r.barrage[i][2]+=1.7
        11:
            for key in ["dodge","phantom"]:g.grant(key,3.5)
            for i in 3:g.rules.launch(g,"ghost",p+Vector2.from_angle(g.player.dir+i*TAU/3.)*2.4,8.)
        12:
            r.cool.fill(0.)
            g.grant("rapid",8.)
        13:r.extra_vortex=[crowd(g,REACH,aim),r.time+7.,false,r.time,16.*m]
        14:
            for key in ["shield","carapace"]:g.grant(key,4.)
            for shot in g.shots.duplicate():
                if shot.good or shot.life<=0 or shot.has("arrow") or shot.has("duel") or shot.p.distance_to(p)>14.:continue
                back(g,shot,2.)
                shot.life=0.
        16:g.grant("freeze",4.)
        18:for i in 3:g.rules.launch(g,"bait",p+Vector2.from_angle(g.player.dir+i*TAU/3.)*4.,4.).blast=60.*m
        19:r.gale=[3,r.time,24,13.*m]
        20:
            # A roar runs out over the water. Whatever it meets stands still.
            r.surge=[p,r.time,"ffc27a"]
            g.feel.shake=maxf(g.feel.shake,.34)
            g.powder.emit(g,"horn",p,-9.,.62,.9)
            for e in near_by(g,11.):
                g.hit(e,30.*m)
                if e.hp>0:g.chill(e,2.5)
        22:
            r.fan_from=r.time
            r.fan_until=r.time+4.
        23:
            r.cool.fill(0.)
            g.craft.salvo(g)
        24:g.craft.salvo(g)

# --- passives --------------------------------------------------------------------------
func tick(g):
    var r=g.r
    var p=g.player.p
    var m=might(g)
    for job in r.get("bolts",[]).duplicate():
        r.bolts.erase(job)
        # Lightning on the nearest knot of ships.
        var last=p
        for e in near_by(g,16.).slice(0,4):
            strike(g,last,e,26.*m)
            last=e.p
    for job in r.get("pyres",[]).duplicate():
        if r.time<job[1]:continue
        r.pyres.erase(job)
        g.area(job[0],3.8,16.*m,0)
    if r.has("gale") and r.time>=r.gale[1]:
        var n=r.gale[2]
        for i in n:g.fire(p,Vector2.from_angle((i+.5*(r.gale[0]%2))*TAU/n),true,r.gale[3])
        r.gale[0]-=1
        r.gale[1]=r.time+.45
        if r.gale[0]<=0:r.erase("gale")
    if g.pilot==6 and r.straight>2.:bow_wave(g,m)
    if not CLOCKS.has(g.pilot):return
    var clock=CLOCKS[g.pilot]
    if r.time<r.get("clock_at",clock[0]*.5) or g.near(p,clock[1])==null:return
    if g.pilot==13 and r.extra_vortex!=null:return
    r.clock_at=r.time+clock[0]
    match g.pilot:
        1:fly(g,2.)
        3:g.rules.launch(g,"bee",p,6.)
        11:
            for key in ["dodge","phantom"]:g.grant(key,1.5)
            g.rules.launch(g,"ghost",p,2.5)
        13:r.extra_vortex=[crowd(g,clock[1],p),r.time+4.,false,r.time,5.*m]
        18:g.rules.launch(g,"bait",p,4.)
        19:if not r.has("gale"):r.gale=[1,r.time,16,13.*m]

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

func haste(g):return 1.+RAGE*(1.-clampf(float(g.player.hp)/g.player.max,0.,1.)) if g.pilot==12 else 1.

# A ship went down: crates, lightning and powder wait for the next step, so one sinking never runs inside another.
func sunk(g,foe):
    var r=g.r
    if g.pilot==8 and r.get("hull_blow",false) and not foe.boss:
        var extra=r.loot.back().duplicate()
        extra.p=g.constrain(foe.p+Vector2.from_angle(foe.dir)*1.6,1.45)
        r.loot.append(extra)
    if g.pilot==9 and r.kills%3==0:
        if not r.has("bolts"):r.bolts=[]
        r.bolts.append(r.time)
    if g.pilot==10 and not foe.boss:
        if not r.has("pyres"):r.pyres=[]
        r.pyres.append([foe.p,r.time+.18])

# A shell is about to strike the ship. True when it goes back where it came from instead.
func turned(g,shot,contact):
    var r=g.r
    if g.buff("carapace"):
        back(g,shot,2.)
        return true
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

# Flying Fish: at full speed on a straight course its bow wave turns small ships over.
func bow_wave(g,m):
    var r=g.r
    var p=g.player.p
    for e in g.enemies:
        if e.hp<=0 or e.size>=.6 or e.boss or e.has("fort") or e.get("tipped",0.)>r.time:continue
        if e.p.distance_to(p)>7. or not g.hulls.close_to(g,g.player,e,1.1):continue
        e.tipped=r.time+3.
        g.grant("dodge",.4)
        g.signal_wave(e.p,3.4,"8ff8ff")
        g.effect(e.p,"splash")
        g.hit(e,27.*m)
        e.v=p.direction_to(e.p)*15.
        e.swell=p.direction_to(e.p)*1.4
        g.chill(e,1.6)
