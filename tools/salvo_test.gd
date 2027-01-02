extends SceneTree
# The one button on each of the twenty-five ships: it does the ship's own skill and nothing else. Then what each ship does by itself,
# without anybody steering anything odd, and how the button fills.
const VOLLEY={10:9,15:18,21:9}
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
        foes[0].hp=900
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
        match h:
            0:own=g.player.hp>=hull+g.player.max*.34
            1:own=g.buff("aloft") and g.buff("dodge") and g.buff("rapid")
            2,17:own=g.buff("stampede") and g.buff("dodge")
            3:own=r.boats.size()==boats+8
            4:own=g.buff("wing_burst")
            5:own=g.buff("rapid") and g.shots.filter(func(s):return s.good).size()>=shots+14
            12:own=g.buff("rapid")
            6:own=foes[1].ice>0. and foes[1].hp<weak
            7:own=g.buff("shield")
            14:own=g.buff("shield") and g.buff("carapace") and hostile.life<=0.
            8:own=foes[0].hp<=0 and foes[1].hp<weak and r.loot.any(func(x):return x.p.distance_to(p)<.1)
            9:own=foes[1].hp<weak and r.links.size()>2
            10:
                while r.barrage:
                    r.time+=.1
                    g.bombard(.1)
                own=g.effects.any(func(fx):return fx.kind=="blast" and fx.get("element",-1)==0)
            11:own=g.buff("phantom") and r.boats.size()==boats+3
            13:
                for i in 20:
                    r.time+=.1
                    g.dock.coral.current(g,.1)
                own=r.extra_vortex!=null and foes[1].hp<weak
            15:own=true
            16:own=g.buff("freeze")
            18:own=r.boats.size()==boats+3 and r.boats.back().blast>30.
            19:
                for i in 12:
                    r.time+=.1
                    g.skills.tick(g)
                own=g.shots.filter(func(s):return s.good).size()>=shots+72 and not r.has("gale")
            20:own=foes.all(func(e):return e.hp<=0 or e.ice>2.) and r.has("surge") and foes[1].hp<weak
            21:
                # A weak ship under the shells: it goes down and leaves coins.
                foes[1].hp=1
                var at=r.barrage[0][1]
                foes[1].p=at
                while r.barrage:
                    r.time+=.1
                    foes[1].p=at
                    g.bombard(.1)
                own=foes[1].hp<=0 and r.loot.filter(func(x):return x.has("coin")).size()>=4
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
            24:own=r.wares.size()==g.craft.SPILL and r.wares.all(func(w):return w.p.distance_to(p)>2.)
        check(own,name_of+" does its own skill")
        # With nobody near, a skill that helps the ship still works and one that strikes waits.
        set_out(h)
        g.r.charge=100.
        check(g.unleash()==(not h in g.skills.AIMED),name_of+" alone on the sea")

# What the ship does on its own while the clock runs. Nobody steers.
func passives():
    for h in [1,3,11,13,18,19]:
        var name_of=set_out(h)
        var boats=g.r.boats.size()
        foe(Vector2(8,0)).max=9999999
        g.enemies[0].hp=9999999
        for i in int(g.skills.CLOCKS[h][0]/.1)+2:
            g.r.time+=.1
            g.skills.tick(g)
            if g.r.has("clock_at"):break
        var did={1:g.buff("aloft") and g.buff("dodge"),3:g.r.boats.size()>boats,11:g.buff("phantom") and g.r.boats.size()>boats,13:g.r.extra_vortex!=null and g.r.extra_vortex.size()==5,
            18:g.r.boats.size()>boats and g.r.boats.back().behavior=="bait",19:g.r.has("gale") or g.shots.size()>=16}[h]
        check(did,name_of+" acts by the clock")
    # Crates: the Wooden Boat mends more with each.
    var got=[]
    for h in [7,0]:
        set_out(h)
        g.player.hp=int(g.player.max*.3)
        var was=g.player.hp
        g.r.loot=[{"id":7,"p":g.player.p,"count":1,"dropped":0.,"gun":0,"plans":2}]
        g.salvage(.05)
        got.append((g.player.hp-was)/float(g.player.max))
    check(got[1]>got[0]+.03,"a crate mends more on the Wooden Boat: %s"%[got])
    # The escorts answer the guns, the Fortress fires both sides with the fourth volley.
    set_out(4)
    g.skills.fired(g,0)
    check(g.buff("wing_burst"),"the escorts fire with a gun")
    set_out(5)
    for i in g.r.units.size()*2:
        g.skills.fired(g,0)
    check(g.shots.filter(func(s):return s.good).size()==6,"the fourth volley goes to both sides")
    # The bow wave.
    set_out(6)
    g.r.straight=3.
    var e=foe(Vector2(2.4,0.).rotated(g.player.dir))
    e.hp=9999
    g.skills.tick(g)
    check(e.ice>0. and e.hp<9999,"a small ship tips over in the bow wave")
    # A rammed ship drops a second crate; lightning with every third, powder with each.
    set_out(8)
    e=foe(Vector2(4,0))
    g.blow(e,99999.,e.p,Vector2.RIGHT)
    check(g.r.loot.size()==2 and g.r.rammed==1,"a rammed ship leaves two crates")
    set_out(9)
    var far=foe(Vector2(9,0))
    far.hp=9999
    for i in 3:g.hit(foe(Vector2(4,i)),99999.)
    g.skills.tick(g)
    check(far.hp<9999 and g.r.links.size()>0,"lightning with the third ship")
    set_out(10)
    far=foe(Vector2(5.5,0))
    far.hp=9999
    g.hit(foe(Vector2(4,0)),99999.)
    g.r.time+=.3
    g.skills.tick(g)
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
    charging()
    print("SALVO hulls=%d failed=%d"%[g.dock.HULLS.size(),failed])
    quit(1 if failed else 0)
