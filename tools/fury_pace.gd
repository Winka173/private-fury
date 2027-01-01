extends SceneTree
# Pace of real voyages with the hunting helmsman: quiet spells, incoming fire, rewards.
var g
func _initialize():call_deferred("run")
func helm():
    var p=g.player.p
    var foe=null
    var best=1e9
    for e in g.enemies:
        var score=e.p.distance_to(p)*(.35 if e.boss else 1.)
        if g.can_board(e):score*=.4
        if e.hp>0 and score<best:
            best=score
            foe=e
    var way=Vector2.from_angle(g.player.dir)
    if foe:
        var gap=foe.p-p
        if g.can_board(foe):way=gap.normalized()
        else:
            var side=gap.normalized().rotated(PI*.5)
            if side.dot(way)<0:side=-side
            way=side+gap.normalized()*clampf((gap.length()-5.5)*.30,-.8,1.4)
    for x in g.r.loot:
        var d=x.p-p
        if d.length()<6.5:way+=d.normalized()*.8
    for z in g.r.zones:
        var d=p-z.p
        if d.length()<z.radius+1.2:way+=d.normalized()*1.4
    for e in g.enemies:
        if e.get("aim_at",0.)>g.r.time or e.has("shock_at"):
            var axis=Vector2.from_angle(e.get("aim_dir",0.) if not e.has("shock_at") else e.strike_dir)
            var off=(p-e.p).cross(axis)
            if absf(off)<2.6 and (p-e.p).dot(axis)>0.:way+=axis.orthogonal()*(1. if off>=0. else -1.)*1.1
    for a in g.islands:
        var d=p-Vector2(a[0],a[1])
        var reach=float(a[2])+3.2
        if d.length()<reach+2.:way+=d.normalized()*3.2*clampf((reach+2.-d.length())/3.,0.,1.)
    way.y*=sin(deg_to_rad(g.PITCH))
    return way.normalized()
func run():
    seed(5)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=5
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    port.coral.cleared=80
    var longest=0.
    var total=0.
    for i in [0,1,2,4,7,9,14,19,24,33,46,55,63,74]:
        port.hull=[0,1,1,1,1,2,3,5,5,7,7,9,8,13][[0,1,2,4,7,9,14,19,24,33,46,55,63,74].find(i)]
        port.tiers[port.hull]=1+int(i/18)
        port.levels[port.hull]=mini(port.level_cap(port.hull),i+1)
        for k in 4:port.grade[k]=mini(3,int(i/8))
        g.home()
        g.sail(false,i)
        var quiet=0.
        var spell=0.
        var stick=Vector2.UP
        var low=1.
        while g.mode=="play" and g.r.time<420.:
            stick=stick.lerp(helm(),.3)
            g.steer=stick.limit_length(1.)
            if g.can_salvo():g.unleash()
            g.clock+=.05
            g.fight(.05)
            low=minf(low,g.player.hp/float(g.player.max))
            if g.enemies.any(func(e):return e.p.distance_to(g.player.p)<12.) or g.r.has("stream"):quiet=0.
            else:
                quiet+=.05
                spell=maxf(spell,quiet)
                total+=.05
        longest=maxf(longest,spell)
        var r=g.r
        print("PACE %02d hull %d %s t %3.0f hp %3d%% low %3d%% kills %d boarded %d rams %d grazes %d loops %d boxes %d gold %d quiet max %.1f"%[i+1,port.hull,"win " if r.won else "LOSS",r.time,100*g.player.hp/g.player.max,100*low,r.kills,r.get("boarded",0),r.rams,r.grazes,r.loops,r.boxes,r.gold,spell])
        g.home()
    print("PACE longest quiet spell %.1f s, %.0f s in all"%[longest,total])
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit(int(longest>8.))
