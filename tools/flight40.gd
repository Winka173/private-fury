extends SceneTree
var g
var failures=0
func _initialize():call_deferred("run")

func check(condition,label):
    if not condition:
        failures+=1
        push_error(label)

func run():
    g=preload("res://sea.tscn").instantiate()
    g.test=true
    g.map_seed=362
    seed(362)
    root.add_child(g)
    g.set_process(false)
    g.d.sound=false
    g.d.intro=true
    g.d.hull=2
    g.d.rank[2]=4
    g.start(5)
    g.r.start=true
    g.r.sites.clear()
    g.islands=[] # This checks the residual trail of a hit. Terrain has its own test.
    g.player.p=Vector2.ZERO
    g.player.dir=0.
    g.enemies.clear()
    g.d.quality=2
    g.apply_settings()
    check(g.zoom>1.1 and g.clarity.visible,"camera and sharpening")
    check(root.msaa_3d==Viewport.MSAA_4X and is_equal_approx(root.scaling_3d_scale,1.),"native high")
    for setting in [1,2,3,0]:
        g.ui.dispatch("samples")
        g.ui.dispatch("density")
        await process_frame
        check(root.msaa_3d==[2,1,2,3][setting],"msaa selection")
        check(is_equal_approx(root.scaling_3d_scale,[1.,1.,1.25,1.5][setting]),"sampling factor")
    g.ui.dispatch("cover")
    g.ui.dispatch("settings")
    g.ui.fade=0.
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    if "probe" in OS.get_cmdline_user_args():root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/view40-settings.png"))
    g.ui.dispatch("continue")
    g.phase("play")
    g.shots.clear()
    var b=g.spawn(0,Vector2(0,14))
    b.model="scarlet"
    b.size=.94
    b.max=10000
    b.hp=b.max
    b.dir=0.
    g.visuals(.0)
    g.battery.plan(g,b,50.,-1)
    var timer=g.r.time
    for order in g.r.battery:
        check(order.at>timer and order.at-timer<=.131,"stagger")
        timer=order.at
    g.r.battery.clear()
    var shot=g.shots[0]
    print("Trail fixture ",shot.start," -> ",shot.end_at," high ",shot.high_arc)
    var flight=g.artillery.flight
    var high=false
    var low=false
    for i in 95:
        g.clock+=1./60.
        g.r.time+=1./60.
        g.projectiles(1./60.)
        g.visuals(1./60.)
        if not g.shots:break
        var slope=g.artillery.trails.get_instance_transform(0).basis.x.normalized().y
        if slope>.07:high=true
        if slope<-.07:low=true
    check(high and low,"tangent follows curved shot")
    check(b.hp<b.max and flight.used>12 and not g.shots,"impact with residual smoke")
    var amount=flight.used
    g.visuals(0.)
    check(flight.used==amount,"held time")
    var samples=[Vector3(2.,.6,.8),Vector3(0.,2.,.78),Vector3(-1.83,.64,.94),Vector3(-2.7,1.32,.56),Vector3(.2,.23,1.),Vector3(-.143,2.7,.02),Vector3(.42,1.,.32),Vector3(.3,.6,.8)]
    for i in samples.size():
        var p=samples[i]
        if i==7:b.magazine=1.
        g.hit(b,1.,-1,b.p+Vector2(p.x,p.z)*b.size,Vector2.DOWN,p.y*b.size)
        check(g.effects.back().surface==[0,5,6,7,8,9,10,11][i],"response "+str(i))
    g.age_effects(.56)
    g.visuals(.016)
    check(g.artillery.smoking>0 and b.glass_broken and b.torn,"secondary effects")
    await process_frame
    g.home()
    check(flight.used==0 and not flight.points,"clear history")
    g.queue_free()
    await create_timer(.25).timeout
    print("Flight QA failures ",failures)
    quit(failures)

