extends SceneTree
var g
var failures=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        push_error(label)
        failures+=1
func advance(t):
    g.r.time+=t
    g.clock+=t
    g.age_effects(t)
    g.visuals(t)
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    g.d.intro=true
    g.d.clear=5
    g.start(3)
    g.enemies.clear()
    g.r.start=true
    g.player.p=Vector2.ZERO
    g.player.dir=0.
    g.player.v=Vector2.RIGHT*6.
    advance(.01)
    for i in 12:
        g.player.p+=Vector2(.36,0.)
        advance(.06)
    check(g.surface.written>=18,"running wake")
    var stamp=g.surface.bed.get_instance_transform(3)
    for j in 20:
        g.player.dir+=.081
        g.player.v=Vector2.from_angle(g.player.dir)*5.
        g.player.p+=g.player.v*.045
        advance(.045)
    check(stamp==g.surface.bed.get_instance_transform(3),"old crest stays in world frame")
    var count=g.surface.written
    g.visuals(0.)
    check(count==g.surface.written,"no duplicate crest")
    var e=g.spawn(3,g.player.p+Vector2(5.,0.))
    e.hp=1
    e.max=100
    for i in 46:advance(.05)
    var fire=g.artillery.fire
    check(fire.used>=3 and fire.active>0,"fire and independent smoke")
    var puff=fire.ash.get_instance_transform(1)
    e.p+=Vector2(.6,0.)
    advance(.05)
    check(puff==fire.ash.get_instance_transform(1),"smoke not towed by ship")
    g.hit(e,9999)
    g.enemies.erase(e)
    var wreck=g.tides.debris[0]
    for j in 80:advance(.05)
    check(wreck.hull!=null,"visible while flooding")
    check(g.wildlife.actors.any(func(o):return o.kind==3 and o.node.visible),"birds in flight")
    for j in ceili((wreck.span-4.+.1)/.05):advance(.05)
    check(wreck.hull==null and fire.active==0,"submerged fire stops")
    check(g.effects.is_empty(),"no simulated impacts after sink")
    for j in 102:advance(.05)
    check(g.tides.debris.is_empty(),"flotsam released")
    g.home()
    g.visuals(.016)
    check(fire.used==0 and g.surface.memory.is_empty(),"reset after returning to port")
    g.queue_free()
    await create_timer(.15).timeout
    print("Water and fire QA failures ",failures)
    quit(failures)

