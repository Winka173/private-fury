extends SceneTree
# Real loop, one hull that goes looking for contact. For recording collisions.
var g
var dt=1./30.
func _initialize():call_deferred("run")
func helm():
    var p=g.player.p
    var foe=null
    var best=1e9
    for e in g.enemies:
        var score=e.p.distance_to(p)*(.4 if g.can_board(e) else (.6 if e.boss else 1.))
        if e.hp>0 and score<best:
            best=score
            foe=e
    var way=Vector2.from_angle(g.player.dir)
    # Alternate a broadside pass with a run straight at the target.
    if foe:
        var gap=foe.p-p
        if g.can_board(foe) or fmod(g.r.time,9.)>4.5:way=gap.normalized()
        else:
            var side=gap.normalized().orthogonal()
            if side.dot(way)<0:side=-side
            way=side+gap.normalized()*clampf((gap.length()-5.)*.3,-.8,1.4)
    for a in g.islands:
        var d=p-Vector2(a[0],a[1])
        var reach=float(a[2])+3.2
        if d.length()<reach+2.:way+=d.normalized()*3.2*clampf((reach+2.-d.length())/3.,0.,1.)
    way.y*=sin(deg_to_rad(g.PITCH))
    return way.normalized()
func run():
    seed(41)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=41
    g.ui.desktop=false
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    port.coral.cleared=80
    port.grade=[1,1,1,1,0,0,0,0]
    for part in [[2,11,14.,18.],[9,13,40.,12.],[5,9,239.,16.]]:
        port.hull=part[0]
        port.tiers[part[0]]=3
        port.levels[part[0]]=part[1]+1
        port.coral.selected=part[1]
        g.home()
        g.sail(false,part[1])
        g.ui.enter=1.
        while g.r.time<part[2]:
            g.steer=helm()
            g.fight(.05)
            g.clock+=.05
            g.player.hp=g.player.max
            if g.mode!="play":g.phase("play")
        if g.mode=="pause":g.phase("play")
        g.effects.clear()
        var stick=g.steer
        for i in int(part[3]/dt):
            if g.mode=="result":break
            stick=stick.lerp(helm(),.16)
            g.steer=stick.limit_length(1.)
            g.player.hp=maxf(g.player.hp,g.player.max*.4)
            if g.mode=="pause":g.phase("play")
            g._process(dt)
            await process_frame
        print("CLASH ",part[0]," rams ",g.r.rams," boarded ",g.r.get("boarded",0)," coins gold ",g.r.gold)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]+g.ui.voices.values():a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit()
