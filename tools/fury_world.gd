extends SceneTree
var g
var failed=0
var shots=false
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))

func snap(label,frames=2):
    if not shots:return
    for i in frames:
        g.clock+=.05
        g.visuals(.05)
        g.ui.queue_redraw()
        await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../tmp/fury/"+label+".png"))

func run():
    shots="shots" in OS.get_cmdline_user_args()
    seed(902)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    var world=port.coral
    var ui=g.ui
    var balance="balance" in OS.get_cmdline_user_args()
    var lost=[]
    for i in g.Coral.STAGES:
        check(world.selected==i and world.cleared==i,"unlocked "+str(i))
        if i%10==0:
            g.home()
            g.sail(false,i+1)
            check(g.mode=="home","gate "+str(i))
        for gun in 4:
            while port.upgrade(gun):pass
        if i in [12,23,24,27,34,45,48,55,60,70,75]:
            for h in 20:
                if port.OPEN[h]==i:port.hull=h
        while port.tier_up(port.hull):pass
        g.home()
        if i>=11:port.kits[port.hull][1]=2
        if i>=21:port.kits[port.hull][0]=3
        if i>=10:port.kits[port.hull][2]=world.BOSS_GIFT[mini(7,int(i/10)-1)]
        g.sail(false)
        check(g.r.zone==int(i/10) and g.boss_trip==g.Coral.is_boss(i),"region "+str(i))
        if not balance:g.grant("shield",750.)
        var events=0
        var saw=false
        var low=1.
        for frame in 4000:
            low=minf(low,g.player.hp/float(g.player.max))
            g.steer=Vector2.from_angle(.69*g.r.time)
            g.clock+=.1
            g.age_effects(.1)
            if g.can_salvo():g.unleash()
            g.fight(.1)
            if g.mode!="play":break
            if g.r.prize_at==INF:events=maxi(events,g.r.stage)
            if g.r.boss:
                for e in g.enemies:
                    if e.boss:
                        if not saw and g.r.time>248.:
                            saw=true
                            await snap("guardian"+str(g.r.zone))
                            if g.mode=="pause":g.phase("play")
                        if not balance and g.r.time>320.:g.hit(e,120.)
        if balance and i<20:print("STAGE %d hull %d%% lowest %d%% in %d s"%[i+1,roundi(100.*g.player.hp/g.player.max),roundi(100*low),int(g.r.time)])
        if balance and (g.mode!="result" or not g.r.won):
            lost.append(i+1)
            print("DID NOT CLEAR ",i+1," t=",int(g.r.time)," hull=",port.hull," hp=",g.player.hp)
            if g.mode=="play":g.finish(false)
            # Continue sampling subsequent regions without granting any rewards for a loss.
            world.cleared=i+1
            world.selected=mini(g.Coral.STAGES-1,i+1)
            g.home()
            continue
        check(g.mode=="result" and g.r.won and world.cleared==i+1,"completed "+str(i))
        check(events==2+int(g.Coral.is_boss(i)),"encounters "+str(i))
        if g.Coral.is_boss(i):print("REGION ",g.r.zone," boss ",saw," time ",g.r.time," hp ",g.player.hp," gold ",port.gold)
        g.home()
    check(world.cleared==g.Coral.STAGES and port.tier_cap()==5,"every level")
    for i in 15:check(world.owns(i),"unique "+str(i))
    port.records.fill(1)
    for h in port.HULLS.size():
        if port.PREMIUM.has(h):
            check(not port.owned(h),"ninety stages and every feat do not give hull "+str(h))
            port.coral.diamonds=port.gem_price(h)
            check(port.buy_ship(h),"buy hull "+str(h))
        if port.GOLDEN.has(h):
            check(not port.owned(h) and port.on_sale(h),"stages only put hull "+str(h)+" up for sale")
            port.gold=maxi(port.gold,port.GOLDEN[h])
            check(port.buy_ship(h),"buy hull "+str(h))
        check(port.owned(h),"hull "+str(h))
        port.hull=h
        g.home()
        g.sail(false,10)
        check(g.r.units.size()==2*port.pairs(h,port.tiers[h]) and g.player.armament.y==port.ARCHERS[h],"loadout "+str(h))
        g.gain_charge(9.,"graze")
        g.rules.hard_turn(g)
        g.closed_loop(PackedVector2Array([Vector2(-16,-16),Vector2(16,-16),Vector2(16,16),Vector2(-16,16)]))
        for j in 110:
            g.steer=Vector2.UP
            g.fight(.1)
            g.age_effects(.1)
        g.visuals(.03)
        g.home()
    g.sail(false,-1,"day")
    var daily=[g.pilot,g.r.kit,g.r.stop,g.player.max,g.r.grades,g.r.layout]
    g.finish(true)
    var wins=world.daily_wins
    g.home()
    port.hull=2
    g.sail(false,-1,"day")
    check(daily==[g.pilot,g.r.kit,g.r.stop,g.player.max,g.r.grades,g.r.layout],"daily normalized")
    g.finish(true)
    check(world.daily_wins==wins,"daily once")
    g.home()
    g.sail(false,-1,"deep")
    for i in 6:
        g.r.time=45.*i
        g.schedule()
    check(g.r.floor==6 and g.r.curses==1,"endless")
    g.finish(false)
    g.home()
    port.preset=[port.kits[2].duplicate(),port.extra[2].duplicate(),port.tuning[2].duplicate()]
    port.path="user://world-test-%s.cfg"%OS.get_process_id()
    port.save()
    var saved=g.Dock.new()
    saved.campaign()
    saved.path=port.path
    saved.restore()
    check(saved.coral.cleared==g.Coral.STAGES and saved.coral.depth==5 and saved.tiers==port.tiers and saved.coral.medals==world.medals and saved.kits==port.kits and saved.preset==port.preset,"persist")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(port.path))
    port.path=""
    print("WORLD %d routes · %d hulls · failed "%[g.Coral.STAGES,port.HULLS.size()],failed)
    if balance:print("Pilot wins ",g.Coral.STAGES-lost.size()," of ",g.Coral.STAGES," · lost ",lost)
    else:print("Progression run with shield and extra boss damage after 320s")
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.35).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))
