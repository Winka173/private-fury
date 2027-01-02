extends SceneTree
# Rhythm and pressure of ordinary voyages, sailed by a hand that goes for the offers.
# Quiet: nobody within 14 units, no offer or current to follow. Breath: 3 s without a gun near.
const STEP=.1
var g
var failed=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failed+=1
        push_error("FAIL "+str(label))
func pick(offered):
    var goal=null
    for c in g.r.get("calls",[]):
        offered[c.id]=true
        if goal==null or c.has("taken") or (not goal.has("taken") and c.p.distance_to(g.player.p)<goal.p.distance_to(g.player.p)):goal=c
    return goal

func course(goal):
    if goal==null:return Vector2.from_angle(.69*g.r.time)
    var aim=goal.p
    var gap=aim.distance_to(g.player.p)
    if goal.id in ["pod","wisp","narwhal"] and gap<3.:aim=g.player.p+Vector2.from_angle(goal.dir)*3.
    if goal.id=="pearl" and g.tidings.shut(g,goal) and gap<4.:aim=g.player.p*2.-aim
    if goal.id=="fireship" and goal.has("empty"):aim=g.player.p*2.-aim
    if goal.id=="vent" and gap<8.:
        # Coins fall round the mouth. Stay off the mouth itself.
        aim=goal.p+(g.player.p-goal.p).normalized().rotated(.7)*4.6
    if goal.id=="save" and gap<3.2:return Vector2.ZERO
    var way=g.player.p.direction_to(aim)
    return Vector2(way.x,way.y*sin(deg_to_rad(g.PITCH))).normalized()

# Each offer alone, from where it appears to the reward.
func prove():
    g.dock.coral.cleared=g.Coral.STAGES
    for zone in g.Coral.STAGES/10:
        for id in g.tidings.OFFERS[zone]:
            var won=0
            for trial in 3:
                g.home()
                g.sail(false,zone*10+4+trial)
                g.r.start=true
                g.r.call_index=99
                g.r.prize_at=INF
                g.steer=Vector2.UP
                for k in 20:g.fight(STEP)
                var gold=g.r.gold
                g.tidings.launch(g,id,g.tidings.spot(g,.9,18.,4.))
                for k in 420:
                    g.grant("shield",1.)
                    g.steer=course(pick({}))
                    g.fight(STEP)
                    if g.r.calls.is_empty() or g.mode!="play":break
                won+=int(g.r.get("calls_done",0)>0)
                if g.mode=="play":g.finish(false)
            check(won>=2,"offer %s finished %d of 3"%[id,won])
            print("OFFER %-9s sea %d finished %d of 3"%[id,zone+1,won])

func run():
    seed(902)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    var world=port.coral
    var stops=range(g.Coral.STAGES) if "all" in OS.get_cmdline_user_args() else [0,1,2,3,4,5,6,7,8,9,14,24,34,44,54,64,74,86,90,93,100,103,110,113]
    if not "all" in OS.get_cmdline_user_args():prove()
    world.cleared=0
    var offered={}
    var quiet_worst=0.
    for i in stops:
        world.cleared=maxi(world.cleared,i)
        world.selected=i
        port.prints.fill(60+i*9)
        port.gold=300+i*420
        for gun in 4:
            while port.upgrade(gun):pass
        for h in port.HULLS.size():
            if port.OPEN[h]>=0 and port.OPEN[h]<=i and h in [0,1,2,4,8,13,15]:port.hull=h
        # The hand keeps its ship where the voyage stands: tier by the seas cleared, level by the stage.
        port.tiers[port.hull]=port.tier_cap()
        port.levels[port.hull]=mini(port.level_cap(port.hull),i+1)
        g.home()
        g.sail(false)
        var low=1.
        var quiet=0.
        var longest=0.
        var when=0.
        var calm=0.
        var breaths=0
        var counted=false
        for f in 4200:
            var goal=pick(offered)
            g.steer=course(goal)
            if g.can_salvo():g.unleash()
            g.fight(STEP)
            g.clock+=STEP
            g.age_effects(STEP)
            low=minf(low,g.player.hp/float(g.player.max))
            var gap=1e9
            for e in g.enemies:
                if e.hp>0:gap=minf(gap,e.p.distance_to(g.player.p))
            var something=gap<14. or g.r.has("stream") or not g.r.get("calls",[]).is_empty() or g.r.has("fall") or not g.r.fork.is_empty()
            quiet=0. if something else quiet+STEP
            if g.r.time>4. and quiet>longest:
                longest=quiet
                when=g.r.time
            calm=calm+STEP if gap>9.5 else 0.
            if calm>=3. and not counted:
                breaths+=1
                counted=true
            if calm==0.:counted=false
            if g.mode!="play":break
        if g.r.won:quiet_worst=maxf(quiet_worst,longest)
        print("PACE stage %2d %s hull %2d%% lowest %2d%% · sunk %d · offers taken %d · longest quiet %.1f s at %d · breaths %d · gold %d"%[i+1,"won " if g.r.won else "LOST",roundi(100.*g.player.hp/g.player.max),roundi(low*100),g.r.kills,g.r.get("calls_done",0),longest,when,breaths,g.r.gold])
        if g.mode=="play":g.finish(false)
        g.home()
    check(quiet_worst<=7.,"dead water for %.1f s"%quiet_worst)
    print("PACE offers met %d · failed %d"%[offered.size(),failed])
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(failed>0))
