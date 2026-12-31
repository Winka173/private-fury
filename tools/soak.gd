extends SceneTree
func _initialize():
    var g=load("res://combat.gd").new()
    g.book.path=""
    g.d=g.book.d
    g.d.clear=80
    g.d.intro=true
    g.map_seed=1843
    seed(1843)
    g.begin(79)
    g.r.time=g.r.limit+1.
    g.r.start=true
    g.r.boss=true
    g.phase("victory")
    g.endless()
    g.grant("shield",11500.)
    var peak=0
    var max_shots=0
    print("seconds,mb,objects,ships_peak,shots_peak,track,block,mode")
    for j in 108010:
        if g.mode=="cards":g.choose(0)
        if g.mode=="branch":
            g.r.branch[g.r.branch_id]=0
            g.phase("play")
        if g.mode=="shop":g.trade(1)
        if g.mode=="pact":g.phase("play")
        if g.mode!="play":break
        g.steer=Vector2.from_angle(j*.039)
        if g.can_salvo():g.unleash()
        g.fight(.1)
        peak=max(peak,g.enemies.size())
        max_shots=max(max_shots,g.shots.size())
        if j%6000==0:
            print("%d,%.3f,%d,%d,%d,%d,%d,%s"%[j/10,OS.get_static_memory_usage()/1048576.,Performance.get_monitor(Performance.OBJECT_COUNT),peak,max_shots,g.r.track.points.size(),g.r.block,g.mode])
    var ok=g.r.extra>=10800. and g.r.track.points.size()<=480
    print("3h OK ",ok)
    g.free()
    quit(0 if ok else 1)

