extends SceneTree
# The two ships bought with gold: the sale, the free volley, the held hour, the wares astern, the gold of a voyage.
var g
var failed=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

func sail(h,stage=12):
    g.dock.hull=h
    g.home()
    g.sail(false,stage)
    g.r.start=true
    g.r.intro=false
    g.r.next_wave=9999.
    g.r.sea_at=9999.
    g.enemies.clear()
    g.shots.clear()

func step(n,dt=.05):
    for i in n:
        g.fight(dt)
        g.clock+=dt
        g.visuals(dt)

func dummy(at,hp=100000.):
    var e=g.spawn(0,at)
    e.p=at
    e.max=hp
    e.hp=hp
    e.erase("ambush_until")
    return e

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
    shop(port.get_script())
    port.coral.cleared=80
    port.shop.ships=(1<<23)|(1<<24)
    for h in [23,24]:port.tiers[h]=3
    clock(port)
    market(port)
    for h in [23,24]:looks(h)
    print("CRAFT failed=",failed)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))

func shop(Kit):
    check(Kit.GOLDEN.keys()==[23,24] and Kit.HULLS.size()==25,"two ships for gold")
    for key in ["MODEL","ARCHERS","LIFE","SPEED","PAIRS","SLOTS","DECK","LENGTH","OPEN","NAMES","SKILLS","TRAITS","SALVO_NAMES","SALVOS","COLORS"]:
        check(Kit.get_script_constant_map()[key].size()==25,key+" has a row for each ship")
    for i in Kit.GOLDEN:
        var port=Kit.new()
        port.campaign()
        port.path=""
        var fee=Kit.GOLDEN[i]
        port.gold=fee*3
        port.coral.diamonds=9999
        port.coral.cleared=Kit.OPEN[i]-1
        check(not port.on_sale(i) and not port.buy_ship(i) and port.gold==fee*3 and port.coral.diamonds==9999,"not for sale before its stage %d"%i)
        port.coral.cleared=Kit.OPEN[i]
        check(port.on_sale(i) and not port.owned(i),"its stage opens the sale and no more %d"%i)
        port.gold=fee-1
        check(not port.buy_ship(i) and port.gold==fee-1,"too poor changes nothing %d"%i)
        port.gold=fee+5
        check(port.buy_ship(i) and port.owned(i) and port.gold==5 and port.coral.diamonds==9999,"bought for gold alone %d"%i)
        check(not port.buy_ship(i) and port.gold==5,"bought once %d"%i)
        check(Kit.OPEN.count(Kit.OPEN[i])==1,"no other ship comes at that stage %d"%i)
        # A save keeps it, and a save from before it loads.
        port.path="user://craft_test-%d.cfg"%OS.get_process_id()
        port.save()
        var back=Kit.new()
        back.campaign()
        back.path=port.path
        back.restore()
        check(back.owned(i) and back.gold==5,"the save keeps it %d"%i)
        var f=ConfigFile.new()
        f.load(port.path)
        for key in ["tiers","levels","xp","kits","extra"]:f.set_value("fleet",key,f.get_value("fleet",key).slice(0,23))
        f.set_value("dock","shop",{"ships":0})
        f.save(port.path)
        back=Kit.new()
        back.campaign()
        back.path=port.path
        back.restore()
        check(back.tiers.size()==25 and back.levels[i]==1 and back.tiers[i]==1 and not back.owned(i),"a save of twenty-three ships loads %d"%i)
        DirAccess.remove_absolute(ProjectSettings.globalize_path(port.path))

func clock(port):
    sail(23)
    var e=dummy(g.player.p+Vector2.from_angle(g.player.dir+PI*.5)*6.)
    var r=g.r
    check(absf(g.craft.hour_left(g)-12.)<.1,"the hand starts at the top of its round")
    # Nothing is paid for it: the guns' own reloading is the same before and after.
    r.time=r.get("chime",12.)+.01
    r.chime=r.time-.01
    e.p=g.player.p+Vector2.from_angle(g.player.dir+PI*.5)*6.
    r.cool.fill(50.)
    g.craft.tick(g)
    check(r.has("peal"),"twelve strikes")
    var before=g.shots.size()
    for i in r.units.size():
        r.time+=.1
        g.craft.tick(g)
    check(g.shots.size()>=before+r.units.size()/2 and r.cool.all(func(c):return c==50.),"one side fires for nothing: %d"%(g.shots.size()-before))
    check(not r.has("peal") and absf(g.craft.hour_left(g)-12.)<.2,"and the hand starts again")
    check(port.goals.tally.get("chimes",0)>=1,"counted")
    g.enemies.clear()
    r.chime=r.time-.1
    g.craft.tick(g)
    check(not r.has("peal"),"it waits at twelve for something to shoot at")
    # The held hour: the sea lives three tenths of each step, the ship all of it.
    for held in [false,true]:
        sail(23)
        r=g.r
        g.player.dir=0.
        e=dummy(g.player.p+Vector2(0.,9.))
        g.steer=Vector2.RIGHT
        step(20)
        r.chime=9999.
        if held:
            r.halt=3.
            r.halted=g.clock
        g.shots.clear()
        g.fire(g.player.p+Vector2(0,-9),Vector2.LEFT,false,1.)
        g.fire(g.player.p+Vector2(0,-9),Vector2.LEFT,true,1.)
        var mine=g.shots[1]
        var his=g.shots[0]
        var was=[g.player.p,mine.p,his.p,r.time]
        step(10)
        var gone=[g.player.p.distance_to(was[0]),mine.p.distance_to(was[1]),his.p.distance_to(was[2]),r.time-was[3]]
        print("  held=",held," ship %.2f own shot %.2f enemy shot %.2f time %.2f"%gone)
        if not held:set_meta("free",gone)
        else:
            var free=get_meta("free")
            check(gone[0]>free[0]*.9 and absf(gone[1]-free[1])<.5,"ship and shells keep their speed")
            check(gone[2]<free[2]*.4 and gone[3]<free[3]*.4,"everything else is slow")
            step(60)
            check(not g.craft.swift(r),"three seconds and no more")
    g.steer=Vector2.ZERO

func market(port):
    sail(24)
    var r=g.r
    g.player.dir=0.
    g.steer=Vector2.RIGHT
    step(200)
    var wares=r.get("wares",[])
    check(r.get("ware_count",0)>0 and wares.size()<=g.craft.MOST,"wares drift astern: %d"%r.get("ware_count",0))
    r.wares=[]
    g.enemies.clear()
    # None of her own goes over the side meanwhile.
    r.sale=r.time+60.
    g.craft.drop(g,g.player.p,g.player.p+Vector2(-6.,0.),.2)
    var w=r.wares[0]
    step(6)
    var e=dummy(w.p,1000.)
    g.craft.adrift(g)
    check(r.wares.is_empty() and e.hp<1000. and e.get("snare",0.)>r.time,"the chaser runs into them and stops")
    check(port.goals.tally.get("wares",0)>=1,"counted")
    check(g.craft.gold(g,200)==230,"fifteen in the hundred more gold")
    g.pilot=0
    check(g.craft.gold(g,200)==200,"for this ship only")
    g.steer=Vector2.ZERO

func looks(h):
    for tier in range(1,6):
        g.dock.tiers[h]=tier
        sail(h)
        step(2)
        var node=g.views[g.player.id].node
        check(node.has_node("Key")==(h==23),"moving parts %d tier %d"%[h,tier])
        check(node.mesh==g.models.make_mesh(g.studio.hull_name(h,tier)),"own hull %d tier %d"%[h,tier])
    g.home()
