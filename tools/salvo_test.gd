extends SceneTree
# The one button on each of the twenty-five ships: it does the ship's own skill and nothing else. Then what each ship does by itself,
# without anybody steering anything odd, and how the button fills.
const VOLLEY={5:12,15:18}
var g
var failed=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

func set_out(h,stage=0):
    g.home()
    g.dock.hull=h
    g.sail(false,stage)
    g.r.start=true
    g.r.time=1.
    g.r.next_wave=INF
    g.r.prize_at=INF
    g.enemies.clear()
    return g.Dock.HULLS[h]

func foe(off,size=.51):
    var e=g.spawn(0,g.player.p+off)
    e.size=size
    return e

func skills():
    for h in g.dock.HULLS.size():
        var name_of=set_out(h)
        var r=g.r
        var p=g.player.p
        var foes=[]
        for i in 3:foes.append(foe(Vector2(5.+i,2.*i-2.)))
        for e in foes:
            e.max=4000
            e.hp=4000
        foes[0].hp=5 if h==8 else 900
        g.player.hp=g.player.max*.3
        g.fire(p+Vector2(3,0),Vector2.LEFT,false,1.)
        var hostile=g.shots.back()
        var boats=r.boats.size()
        var shots=g.shots.filter(func(s):return s.good).size()
        var hull=g.player.hp
        var weak=foes[1].hp
        r.charge=100.
        check(g.unleash(),name_of+" answers the button")
        check(r.barrage.size()==VOLLEY.get(h,0),name_of+" sends %d shells"%r.barrage.size())
        check(r.charge<30.,name_of+" spends the charge: %.0f"%r.charge)
        check(not g.unleash(),name_of+" cannot press twice")
        var own=false
        # A few seconds of the skill and nothing else: no guns, nobody shoots back.
        var run=func(seconds):
            for i in int(seconds/.05):
                r.time+=.05
                g.skills.tick(g,.05)
                g.arms.tick(g,.05)
                g.bombard(.05)
        match h:
            0:own=g.player.hp>=hull+g.player.max*.34
            1:
                own=g.buff("aloft") and g.buff("dodge") and not g.buff("rapid")
                run.call(4.2)
                own=own and not g.buff("aloft") and foes[1].hp<weak
            2:own=g.buff("stampede") and g.buff("dodge")
            3:
                for e in foes:e.p=r.honey[0]+Vector2(1,0)
                run.call(.1)
                own=foes.all(func(e):return e.still_until>r.time)
                g.hit(foes[1],100.)
                own=own and foes[1].hp<=weak-150
            4:
                own=r.arms.whales.size()==2
                run.call(2.)
                own=own and foes[1].hp<weak
            5:
                run.call(4.)
                own=foes[1].hp<weak and foes[2].hp<4000
            6:own=foes[1].v.length()>10. and foes[1].hp<weak and foes[1].ice<=0.
            7:
                own=g.buff("plated")
                var had=g.player.hp
                g.damage(40.)
                var plated=had-g.player.hp
                r.timer.clear()
                had=g.player.hp
                g.damage(40.)
                own=own and plated>0 and plated<(had-g.player.hp)*.35
            8:own=foes[1].hp<weak and foes[0].hp<=0 and r.loot.any(func(x):return x.p.distance_to(p)<.1)
            9:own=foes[1].hp<weak and r.links.size()>2
            10:
                foes[1].p=p+Vector2.from_angle(g.player.dir)*6.
                foes[2].p=p-Vector2.from_angle(g.player.dir)*7.
                foes[0].hp=0
                run.call(1.)
                own=foes[1].hp<weak and foes[2].hp==4000
            11:own=r.boats.size()==boats+4 and not g.buff("phantom")
            12:own=g.player.hp>hull and foes[1].hp<weak
            13:
                for i in 20:
                    r.time+=.1
                    g.dock.coral.current(g,.1)
                own=r.extra_vortex!=null and foes[1].hp<weak
            14:
                g.skills.tick(g,.05)
                own=hostile.get("lost",false) and absf(hostile.v.angle_to(Vector2.LEFT))>.8
                foes[1].p=p+Vector2(4,0)
                run.call(1.)
                own=own and foes[1].hp<weak
            15:own=true
            16:own=g.buff("freeze")
            17:
                foes[1].p=p+Vector2(0,5.).rotated(g.player.dir)
                foes[2].p=p+Vector2(0,-5.).rotated(g.player.dir)
                run.call(2.)
                own=foes[1].hp<weak and foes[2].hp<4000 and not r.has("saws")
            18:
                g.hit(foes[1],300.)
                own=foes[2].hp<=3850 and foes[2].hp>3600
            19:
                run.call(1.2)
                own=g.shots.filter(func(s):return s.good).size()>=shots+72 and not r.has("gale")
            20:
                own=foes.all(func(e):return e.hp<=0 or e.fear>r.time+3.) and r.has("surge") and foes[1].ice<=0.
                own=own and g.captain(foes[1],Vector2.RIGHT,5.,1.,Vector2.ZERO)==Vector2.LEFT and not g.cleared_to_fire(foes[1],Vector2.RIGHT,5.)
            21:own=g.skills.charge_of(g,0)==2. and r.barrage.is_empty()
            22:
                for k in 30:
                    r.time+=.1
                    g.rules.wing_fire(g)
                var side=r.blaze.map(func(f):return (f[0]-g.player.p).rotated(-g.player.dir).y)
                foes[1].p=r.blaze.back()[0]
                weak=foes[1].hp
                r.time+=.6
                g.rules.wing_fire(g)
                own=side.min()<-1. and side.max()>1. and foes[1].hp<weak and foes[1].burn>0.
            23:own=g.craft.swift(r) and is_equal_approx(g.craft.pace(g,.1),.03)
            24:
                # Three are bought; a fourth that comes up is what they shoot at, and when the purse is empty they turn back.
                own=foes.all(func(e):return e.has("hired") and e.has("yielded"))
                var mark=foe(Vector2(7.,6.))
                mark.max=4000
                mark.hp=4000
                for i in 60:
                    r.time+=.05
                    for e in foes:g.hostile(e,.05)
                    g.projectiles(.05)
                own=own and mark.hp<4000 and foes[1].hp==weak
                r.time+=6.
                g.hostile(foes[1],.05)
                own=own and not foes[1].has("yielded")
        check(own,name_of+" does its own skill")
        # With nobody near, a skill that helps the ship still works and one that strikes waits.
        set_out(h)
        g.r.charge=100.
        check(g.unleash()==(not h in g.skills.AIMED),name_of+" alone on the sea")

# What the ship does on its own while the clock runs. Nobody steers.
func passives():
    for h in g.skills.CLOCKS:
        var name_of=set_out(h)
        var boats=g.r.boats.size()
        var e=foe(Vector2(8,0))
        e.max=9999999
        e.hp=9999999
        for i in int(g.skills.CLOCKS[h][0]/.1)+2:
            g.r.time+=.1
            g.skills.tick(g,.1)
            if g.r.has("clock_at"):break
        var did={3:g.r.boats.size()>boats,11:g.buff("phantom") and g.buff("dodge") and g.r.boats.size()==boats,13:g.r.has("breaker"),
            18:g.r.boats.size()>boats and g.r.boats.back().behavior=="bait"}[h]
        if h==13:
            for i in 20:
                g.r.time+=.1
                g.skills.tick(g,.1)
            did=did and e.hp<9999999
        check(did,name_of+" acts by the clock")
    # Crates come to the Wooden Boat and to nobody else.
    for h in [7,0]:
        set_out(h)
        g.r.loot=[{"id":7,"p":g.player.p+Vector2(6,0),"count":1,"dropped":0.,"gun":0,"plans":2}]
        for i in 10:g.skills.tick(g,.05)
        check((g.r.loot[0].p.distance_to(g.player.p)<4.)==(h==0),"a crate drifts to the Wooden Boat alone %d"%h)
    # The Eagle's guns open fire where others hold theirs.
    var fired=[]
    for h in [7,1]:
        set_out(h)
        g.r.units=[0]
        g.r.cool=[0.]
        g.r.period=[0.]
        var e=foe(Vector2(0.,-20.).rotated(g.player.dir))
        g.guns(.05)
        fired.append(g.shots.size())
    check(fired==[0,1],"the Eagle reaches further: %s"%[fired])
    # A ram mends the Rhino, and only him.
    for h in [7,2]:
        set_out(h)
        g.player.hp=int(g.player.max*.5)
        var was=g.player.hp
        var e=foe(Vector2(2.4,0.).rotated(g.player.dir))
        e.max=9999
        e.hp=9999
        g.meet(e,Vector2.from_angle(g.player.dir),g.player.p+Vector2.from_angle(g.player.dir)*3.,5.,0.)
        check((g.player.hp>was)==(h==2),"a ram mends the Rhino alone %d"%h)
    # The escorts answer the guns, the Fortress fires both sides with the fourth volley.
    set_out(4)
    g.skills.fired(g,0)
    check(g.buff("wing_burst"),"the escorts fire with a gun")
    set_out(5)
    for i in g.r.units.size()*2:g.skills.fired(g,0)
    check(g.shots.filter(func(s):return s.good).size()==6,"the fourth volley goes to both sides")
    set_out(6)
    check(g.skills.archers(g)==2.,"the Flying Fish's archers shoot twice as fast")
    # A hit arms the Ironclad's next volley, once for each gun.
    set_out(7)
    check(g.skills.charge_of(g,0)==1.,"no answer before a hit")
    g.damage(30.)
    check(g.skills.charge_of(g,0)==2. and g.skills.charge_of(g,0)==1.,"one answer for a hit")
    # Under the black flag enemies reload slower, out of its sight they do not.
    set_out(8)
    var near=foe(Vector2(5,0))
    var far=foe(Vector2(14,0))
    near.reload=1.
    far.reload=1.
    g.skills.tick(g,.5)
    check(near.reload>1.1 and far.reload==1.,"fear slows the guns nearby")
    # Every sixth shell holds its ship.
    set_out(9)
    far=foe(Vector2(6,0))
    far.max=99999
    far.hp=99999
    for i in 5:g.hit(far,1.,-1,far.p,Vector2.RIGHT)
    var before=far.get("snare",0.)
    g.hit(far,1.,-1,far.p,Vector2.RIGHT)
    check(before==0. and far.snare>g.r.time+1.,"the sixth shell paralyses")
    set_out(10)
    far=foe(Vector2(5.5,0))
    far.hp=9999
    g.hit(foe(Vector2(4,0)),99999.)
    g.r.time+=.3
    g.skills.tick(g,.05)
    check(far.hp<9999,"a sunk ship burns its neighbour")
    set_out(12)
    var calm=g.skills.haste(g)
    g.player.hp=int(g.player.max*.25)
    check(calm==1. and g.skills.haste(g)>1.5,"the lower the hull the faster the guns")
    # Shells that come back: one side hit in three, and one every four seconds with the mirror.
    set_out(14)
    var out=0
    for i in 9:
        var side=Vector2(0,1.2).rotated(g.player.dir)
        out+=int(g.turned({"p":g.player.p+side,"v":-side*5.,"damage":10.},g.player.p+side))
    check(out==3,"one side hit in three bounces: %d"%out)
    set_out(7)
    g.r.uniques=[4]
    out=0
    for i in 90:
        g.r.time+=.1
        out+=int(g.turned({"p":g.player.p+Vector2(1,0),"v":Vector2(-5,0),"damage":10.},g.player.p))
    check(out==3,"the mirror turns one shell every four seconds: %d"%out)
    # A sinking mends the Dragon King; the Whirlwind answers the helm faster; the Tiger's first shell bites.
    set_out(16)
    g.player.hp=int(g.player.max*.5)
    out=g.player.hp
    g.hit(foe(Vector2(4,0)),99999.)
    check(g.player.hp>=out+g.player.max*.019,"a sinking mends the Dragon King")
    set_out(19)
    var spin=g.player.turn_rate
    check(spin>(1.42+.045*g.Dock.SPEED[19])*1.4,"the Whirlwind turns faster: %.2f"%spin)
    set_out(20)
    far=foe(Vector2(6,0))
    var bites=[g.skills.worth(g,far,10.,true),g.skills.worth(g,far,10.,true)]
    check(bites==[30.,10.],"the first shell strikes three times as hard: %s"%[bites])

# One at the helm, one talent each. Gold, experience and speed are checked where they are paid out (content_test).
func captains():
    var sail=func(m):
        g.dock.captains=4095
        g.dock.captain=m
        set_out(15)
    sail.call(0)
    g.player.hp=int(g.player.max*.5)
    var was=g.player.hp
    g.r.hurt_at=g.r.time
    for i in 40:
        g.r.time+=.1
        g.skills.tick(g,.1)
    check(g.player.hp==was,"no mending right after a hit")
    for i in 40:
        g.r.time+=.1
        g.skills.tick(g,.1)
    check(g.player.hp>was,"unhurt, she mends")
    sail.call(3)
    var hard=0.
    for i in 8:hard+=g.skills.charge_of(g,0)
    check(hard==9.,"one shell in eight counts double")
    sail.call(5)
    check(g.skills.archers(g)==1.5,"faster archers")
    var blows=[]
    for m in [1,6]:
        sail.call(m)
        var e=foe(Vector2(2.4,0.).rotated(g.player.dir))
        e.max=99999
        e.hp=99999
        g.rng.seed=5
        g.meet(e,Vector2.from_angle(g.player.dir),g.player.p+Vector2.from_angle(g.player.dir)*3.,5.,0.)
        blows.append(e.max-e.hp)
    check(blows[1]>blows[0]*1.3,"a harder ram: %s"%[blows])
    blows.clear()
    for m in [1,7]:
        sail.call(m)
        was=g.player.hp
        g.damage(60.)
        blows.append(was-g.player.hp)
    check(blows[1]<blows[0]*.75,"the sea hurts less: %s"%[blows])
    sail.call(8)
    check(g.r.charge>=100.,"the first skill is ready")
    sail.call(9)
    var king=foe(Vector2(6,0))
    king.boss=true
    check(is_equal_approx(g.skills.worth(g,king,100.,false),112.),"rulers feel it")
    blows.clear()
    for m in [1,10]:
        sail.call(m)
        g.player.hp=int(g.player.max*.3)
        was=g.player.hp
        g.r.loot=[{"id":7,"p":g.player.p,"count":1,"dropped":0.,"gun":0,"plans":2}]
        g.salvage(.05)
        blows.append((g.player.hp-was)/float(g.player.max))
    check(blows[1]>blows[0]+.02,"a crate mends more: %s"%[blows])
    sail.call(11)
    g.player.hp=int(g.player.max*.2)
    g.skills.tick(g,.05)
    was=g.player.hp
    g.player.hp=int(g.player.max*.2)
    g.skills.tick(g,.05)
    check(was>g.player.max*.4 and g.player.hp<g.player.max*.25,"saved once and only once")
    g.dock.captain=-1

# Blows, sinkings and time fill the button. Nothing else does.
func charging():
    set_out(0,20)
    g.r.charge=0.
    g.bombard(1.)
    check(is_equal_approx(g.r.charge,g.TRICKLE),"time fills it slowly")
    var e=foe(Vector2(5,0))
    g.r.charge=0.
    g.hit(e,e.max*.3)
    var part=g.r.charge
    check(part>.5 and part<6.,"a blow fills a little: %.1f"%part)
    g.hit(e,99999.)
    check(g.r.charge>part+4.,"a sinking fills more: %.1f"%g.r.charge)
    g.r.charge=0.
    g.fire(g.player.p+Vector2(1.5,-6.),Vector2.DOWN,false,1.)
    for i in 40:g.projectiles(.05)
    check(g.r.charge==0. and g.player.hp==g.player.max,"a shell that passes close is just a shell")
    var slow=[]
    for h in [0,15]:
        set_out(h)
        g.r.charge=0.
        g.bombard(2.)
        slow.append(g.r.charge)
    check(is_equal_approx(slow[1],slow[0]*1.5),"the Admiral fills half as fast again")

func run():
    seed(77)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=77
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=80
    skills()
    passives()
    captains()
    charging()
    print("SALVO hulls=%d failed=%d"%[g.dock.HULLS.size(),failed])
    quit(1 if failed else 0)
