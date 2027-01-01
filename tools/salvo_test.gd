extends SceneTree
# The salvo button on each of the twenty-five hulls: nine shells fly and the hull adds its own answer.
var g
var failed=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

func run():
    seed(77)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=77
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    port.coral.cleared=80
    for h in port.HULLS.size():
        port.hull=h
        g.sail(false,0)
        var r=g.r
        r.start=true
        r.intro=false
        var p=g.player.p
        var foes=[]
        for i in 3:foes.append(g.spawn(0,p+Vector2(5.+i,2.*i-2.)))
        foes[0].hp=foes[0].max*.3
        g.player.hp=g.player.max*.5
        g.fire(p+Vector2(3,0),Vector2.LEFT,false,1.)
        var hostile=g.shots.back()
        var boats=r.boats.size()
        var shots=g.shots.filter(func(s):return s.good).size()
        var hull=g.player.hp
        var weak=foes[1].hp
        r.charge=100.
        var name_of=g.Dock.HULLS[h]
        check(g.unleash(),name_of+" fires")
        check(r.barrage.size()==(18 if h==15 else 9) and r.charge==0.,name_of+" sends the shells")
        var own=false
        match h:
            0:own=g.player.hp>hull
            1:own=g.buff("aloft") and g.buff("dash")
            2,17:own=g.buff("stampede") and g.buff("dodge")
            3:own=r.boats.size()==boats+6
            4:own=g.buff("wing_burst")
            5,12:own=g.buff("rapid")
            6:own=foes[1].ice>0. and foes[1].hp<weak
            7,14:own=g.buff("shield") and (h==7 or hostile.life<=0.)
            8:own=foes[0].hp<=0
            9:own=foes[1].hp<weak and r.links.size()>0
            10:
                while r.barrage:
                    r.time+=.1
                    g.bombard(.1)
                own=g.effects.any(func(fx):return fx.kind=="blast" and fx.get("element",-1)==0)
            11:own=g.buff("phantom") and r.boats.size()==boats+3
            13:own=r.extra_vortex!=null
            15:own=true
            16:own=g.buff("freeze")
            18:own=r.boats.size()==boats+3
            19:own=g.shots.filter(func(s):return s.good).size()>=shots+24
            20:own=foes.all(func(e):return e.ice>1.5) and r.has("surge")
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
        check(own,name_of+" adds its own answer")
        g.finish(false)
        g.home()
    print("SALVO hulls=%d failed=%d"%[port.HULLS.size(),failed])
    quit(1 if failed else 0)
