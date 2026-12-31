extends SceneTree
var failures=0
func check(ok,label):
    if not ok:
        push_error(label)
        failures+=1

func _initialize():call_deferred("run")

func run():
    var g=load("res://sea.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    g.d.clear=80
    g.d.intro=true
    g.d.hull=2
    g.d.sound=false
    g.apply_settings()
    for motion in [true,false]:
        g.d.shake=motion
        g.start(5)
        g.r.start=true
        g.r.time=1.
        g.r.timer.clear()
        g.enemies.clear()
        g.r.sites.clear()
        g.player.p=Vector2.ZERO
        g.player.dir=0.
        var e=g.spawn(0,Vector2(0,8.))
        e.max=800
        e.hp=800
        g.visuals(0.)
        var eye=g.cam.transform
        var hull=g.views[g.player.id].node
        var other=g.views[e.id].node
        var before=hull.transform
        var target=other.transform
        var hp=g.player.hp
        g.r.reload[0]=0.
        g.weapons(1./60.)
        check(g.shots.size()==1 and absf(g.r.reload[0]-3.6/1.0625)<.001,"new cannon interval")
        g.damage(15.,Vector2(0.,1.),Vector2.UP)
        g.hit(e,30.,0,e.p+Vector2.RIGHT*.41,Vector2.LEFT)
        check(g.player.hp<hp and e.hp<800,"real damage")
        g.r.charge=100.
        check(g.unleash(e.p),"salvo")
        g.bombard(.01)
        # Advance combat timers while holding the swell clock fixed.
        for j in 27:
            g.r.time+=1./60.
            g.battery.advance(g)
            g.powder.update(g,.016)
            g.visuals(0.)
            check(eye.is_equal_approx(g.cam.transform),"stationary camera")
            check(before.is_equal_approx(hull.transform),"stationary own hull")
            check(target.is_equal_approx(other.transform),"stationary opposing hull")
        check(g.artillery.fire.active==0,"no instant blaze")
        for i in 17:g.visuals(.05)
        check(g.artillery.fire.active>0 and g.artillery.fire.tongues.mesh is BoxMesh,"volume proxy")
        check(g.artillery.balls.get_instance_transform(0).basis.x.length()<.14,"iron diameter")
        var length=g.artillery.trails.get_instance_transform(0).basis.x.length()
        check(length>=.159 and length<=.331,"short tracer")
        var t=g.r.time
        g._process(.05)
        check(absf(g.r.time-t-.05)<.0001,"no hit stop")
        await process_frame
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    g.queue_free()
    await create_timer(.35).timeout
    print("Steady camera QA failures ",failures)
    quit(failures)

