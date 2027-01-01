extends SceneTree
# Runs the player bow-first into each of the ten bosses and into an ordinary escort, from four sides,
# and reports how long the ship is held still against the hull. HULL=n picks the ship, "log" prints each run.
const STAGES=[9,19,29,39,49,59,69,79,84,89]
const SLOW=1.2
var g
func _initialize():call_deferred("run")
func run():
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=77
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    port.coral.cleared=90
    var dt=1/60.
    var worst=0.
    var bitten=0.
    var hulls=[0,4,7,17] if OS.get_environment("HULL")=="" else [int(OS.get_environment("HULL"))]
    var table=[]
    for stage in STAGES+[3]:
        var longest=0.
        var total=0.
        var runs=0
        var met=0
        var name_of=""
        for hull in hulls:
            for side in 4:
                for chase in 2:
                    seed(157+side)
                    port.hull=hull
                    port.tiers[hull]=3
                    port.levels[hull]=mini(port.level_cap(hull),stage+1)
                    g.home()
                    g.sail(false,stage)
                    g.r.start=true
                    if stage!=3:
                        g.r.time=239.9
                        g.r.prize_at=INF
                    var foe=null
                    for k in 900:
                        g.grant("shield",9.)
                        g.player.hp=g.player.max
                        g.steer=Vector2.ZERO
                        g.clock+=dt
                        g.fight(dt)
                        for e in g.enemies:
                            if e.boss or stage==3:foe=e
                        if foe and g.hulls.solid(g,foe):break
                    if not foe:continue
                    name_of=foe.model if foe.model.begins_with("beast") else g.hull_of(foe)
                    # Nothing but the two of them, eight lengths apart, the player's bow on him.
                    g.enemies.assign([foe])
                    var from=Vector2.from_angle(foe.dir+side*PI*.5+.05)
                    var reach=g.hulls.body(g,foe,1).reach+g.player.size*3.4
                    g.player.p=g.constrain(foe.p+from*(reach+4.),1.5)
                    g.player.dir=g.player.p.direction_to(foe.p).angle()
                    g.player.yaw=0.
                    g.player.v=Vector2.from_angle(g.player.dir)*5.7
                    var way=g.player.p.direction_to(foe.p)
                    var still=0.
                    var top=0.
                    var touched=-1.
                    for f in int(7./dt):
                        g.grant("shield",9.)
                        g.player.hp=g.player.max
                        foe.hp=foe.max
                        if g.enemies.size()>1:g.enemies.assign([foe])
                        if chase:way=g.player.p.direction_to(foe.p)
                        g.steer=Vector2(way.x,way.y*sin(deg_to_rad(g.PITCH))).normalized()
                        var was=g.player.p
                        g.clock+=dt
                        g.fight(dt)
                        if g.mode!="play" or foe.hp<=0:break
                        var near=g.hulls.close_to(g,g.player,foe,.25)
                        if near and touched<0.:touched=f*dt
                        var ashore=g.islands.any(func(q):return Vector2(q[0],q[1]).distance_to(g.player.p)<q[2]+4.)
                        # Held: hardly moving, with the other hull at the rail.
                        still=still+dt if near and not ashore and was.distance_to(g.player.p)/dt<SLOW else 0.
                        top=maxf(top,still)
                        if g.hulls.solid(g,foe):
                            g.hulls.gather(g)
                            if g.hulls.bodies.size()>1 and g.hulls.touch(g.hulls.bodies[0],g.hulls.bodies[1]):bitten=maxf(bitten,g.hulls.depth)
                    met+=int(touched>=0.)
                    runs+=1
                    total+=top
                    longest=maxf(longest,top)
                    if "log" in OS.get_cmdline_user_args():print("RUN s%d %s h%d side%d %s held %.2f first %.2f"%[stage+1,name_of,hull,side,"chase" if chase else "straight",top,touched])
        if stage!=3:worst=maxf(worst,longest)
        print("RAM stage %d %s · %d runs, %d met · longest held %.2f s · mean %.2f s"%[stage+1,name_of,runs,met,longest,total/maxf(1.,runs)])
    print("RAM bosses longest held %.2f s · deepest overlap %.3f · failed %d"%[worst,bitten,int(worst>1. or bitten>.06)])
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(worst>1. or bitten>.06))
