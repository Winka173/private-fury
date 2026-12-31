extends SceneTree
var g
var errors=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        errors+=1
        push_error(label)
func shot(label):
    g.visuals(.016)
    g.ui.queue_redraw()
    for i in 3:await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/"+label+"33.png"))
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    g.map_seed=80
    g.d.clear=80
    g.d.intro=true
    g.d.rank.fill(4)
    g.d.hull=5
    g.d.quality=3
    g.apply_settings()
    for fps in [10,30,60,120]:
        g.start(10)
        g.islands.clear()
        g.player.dir=0.
        g.steer=Vector2.LEFT
        var ticks=0
        while ticks<fps*3:
            g.helm(1./fps)
            ticks+=1
            if abs(angle_difference(g.player.dir,PI))<.035:break
        var seconds=float(ticks)/fps
        print("180 turn at ",fps," hz ",seconds)
        check(seconds>=1.3 and seconds<1.92,"turn time")
    g.start(9)
    g.r.layout=""
    g.r.turn=0.
    g.r.scale=1.
    g.chart()
    g.render_map()
    g.r.start=true
    g.r.ambush=1000.
    g.r.next=1000.
    g.r.spawn=1000.
    g.r.time=15.
    g.r.loot.clear()
    g.enemies.clear()
    g.player.p=Vector2(-4.,4.)
    g.player.dir=-.57
    g.clock=7.
    g.zoom=1.27
    var target=g.spawn(3,Vector2(3.,0.))
    target.model="scarlet"
    target.size=.93
    target.dir=1.14
    target.max=500
    target.hp=500
    var axis=g.player.p.direction_to(target.p)
    var second=g.spawn(3,target.p+axis*4.)
    second.hp=500
    second.max=500
    second.dir=1.1
    g.enemies.reverse()
    g.visuals(.02)
    g.fire(g.player.p,axis,true,76,0,32.)
    g.projectiles(.08)
    await shot("muzzle")
    g.projectiles(.34)
    check(target.hp<500 and second.hp==500,"swept first contact")
    check(target.get("strike_point",Vector2.ZERO).length()>.92,"hit at hull")
    check(g.shots.is_empty(),"consumed")
    for fx in g.effects:fx.t=.123 if fx.kind=="hit" else .42
    g.r.time+=.123
    await shot("hit")
    g.effects.clear()
    g.fire(g.player.p,axis,true,41,2,32.)
    g.projectiles(.44)
    check(second.hp<500 and g.shots[0].pierced.size()==2,"piercing")
    g.shots.clear()
    g.hit(target,9999,0)
    g.enemies.erase(target)
    for fx in g.effects:fx.t=.236
    g.visuals(.18)
    await shot("boom")
    g.effects.clear()
    for j in 4:
        g.effect(Vector2(-13.+5.5*j,5.),["blast","wreck","burst","splash"][j])
        g.effects[-1].t=.23
    await shot("solo")
    g.effects.clear()
    g.tides.settle(g,8.2)
    g.funnel=3.1
    g.vortex=Vector2(2.,1.)
    g.r.funnel_age=.8
    g.r.lv[5]=3
    g.spawn(2,Vector2(.4,2.))
    g.spawn(3,Vector2(3.,2.))
    await shot("storm")
    g.tempest.storms[0][1].material_override.set_shader_parameter("turbulence",g.tempest.MAP)
    g.clock+=.36
    g.r.funnel_age+=.36
    await shot("twist")
    g.r.trail=[]
    for k in 25:g.r.trail.append([g.player.p+Vector2(sin(.13*k)*-3.,(24-k)*.34),g.r.time+k*.1])
    g.grant("shield",1.)
    g.r.links.append([g.player.p,second.p,g.r.time+.22])
    g.signal_wave(g.player.p,8.,"5ac3fb")
    g.r.time+=.11
    await shot("wash")
    check(g.tempest.storms[0][0].visible,"primary storm")
    g.r.extra_vortex=[Vector2(-9.,1.),g.r.time+4.,true,g.r.time-.6]
    g.r.time=167.
    g.r.extra_vortex[1]=g.r.time+3.
    g.zoom=1.
    g.clock+=.9
    await shot("twin")
    check(g.tempest.storms[1][1].visible,"second storm")
    g.phase("pause")
    var paused=g.clock
    g._process(.1)
    check(g.clock==paused and not g.artillery.gust.playing,"pause")
    g.home()
    g.visuals(.01)
    check(not g.tempest.storms[1][1].visible and g.artillery.impacts.visible_instance_count==0,"port cleanup")
    for a in g.sfx+g.score.tracks:a.stop()
    g.queue_free()
    await create_timer(.3).timeout
    print("Sea QA errors ",errors)
    quit(errors)

