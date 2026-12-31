extends SceneTree
var g
var errors=0
func _initialize():call_deferred("run")

func check(valid,label):
    if valid:return
    errors+=1
    push_error(label)

func frame(label):
    g.visuals(.017)
    g.ui.queue_redraw()
    for i in 3:await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/"+label+"34.png"))

func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    g.d.clear=80
    g.d.hull=1
    g.d.intro=true
    g.map_seed=644
    g.d.quality=3
    g.apply_settings()
    g.start(0,false,0,true)
    check(g.r.sites.is_empty(),"safe tutorial")
    g.start(9)
    g.r.layout=""
    g.r.turn=0.
    g.r.scale=1.
    g.chart()
    g.render_map()
    g.enemies.clear()
    g.r.loot.clear()
    g.r.start=true
    g.r.time=12.
    g.player.dir=-.6
    g.clock=27.
    g.zoom=1.54
    var wall=g.r.sites[0]
    for s in g.r.sites:
        g.player.p=s.p+Vector2(-5.,4.)
        await frame(s.kind)
        if s.kind=="yard" or s.kind=="shrine":
            var v=g.player.hp
            g.player.hp-=150
            g.player.p=s.p+Vector2(-4.,0.)
            g.bastions.update(g,.1)
            check(s.used and ((g.player.hp>v-150) if s.kind=="yard" else g.buff("shield")),s.kind)
        if s.kind=="lava":
            g.player.p=s.p+Vector2(-6.,0.)
            var e=g.spawn(3,g.player.p+Vector2(1.,2.))
            g.bastions.update(g,.1)
            g.r.time+=1.22
            g.bastions.update(g,.1)
            check(e.hp<e.max,"lava round")
            g.enemies.clear()
    # Isolate this encounter from earlier visits to adjacent islands.
    g.r.timer.clear()
    g.effects.clear()
    g.remaining=0.
    g.r.zones.clear()
    wall.next=0.
    wall.fired=-10.
    wall.warning=-1.
    g.player.p=wall.p+Vector2(-6.,5.)
    g.bastions.update(g,.02)
    check(wall.warning>g.r.time,"telegraph")
    await frame("warn")
    g.r.time+=1.25
    g.bastions.update(g,.02)
    check(g.r.zones.size()==1,"incoming shell")
    var hp=g.player.hp
    g.player.p+=Vector2(-3.,0.)
    g.r.time+=1.31
    g.projectiles(.1)
    check(g.player.hp==hp,"dodge shell")
    g.weapons(.1)
    g.projectiles(1.26)
    check(wall.hp<wall.max,"main gun vs tower")
    var gold=g.r.gold
    g.r.charge=100.
    check(g.unleash(wall.p),"manual salvo")
    g.r.time+=2.5
    g.bombard(.1)
    check(wall.hp==0 and g.r.gold-gold==32,"reward once")
    g.r.time+=2.7
    g.age_effects(2.7)
    await frame("ruin")
    check(g.bastions.nodes[wall.index].ruins.visible,"rubble")
    var total=g.r.sites.size()
    g.persist()
    g.book.pending=bytes_to_var(var_to_bytes(g.r))
    g.resume_run()
    check(g.r.sites[0].hp==0 and g.r.sites.size()==total and total>4,"save broken fort")
    g.start(0)
    g.r.layout=""
    g.r.turn=0.
    g.r.scale=1.
    g.chart()
    g.render_map()
    g.r.start=true
    g.enemies.clear()
    g.r.loot.clear()
    g.r.boats.clear()
    g.zoom=1.46
    for speed in [1.,8.]:
        g.player.p=Vector2(-4.,2.)
        g.player.dir=-.16
        g.player.v=Vector2.from_angle(g.player.dir)*speed
        for j in 27:
            g.player.p+=g.player.v/30.
            g.clock+=.033
            g.visuals(.033)
        await frame("fast" if speed>2. else "slow")
    g.home()
    g.visuals(.02)
    check(g.bastions.nodes.is_empty(),"release fort views")
    g.queue_free()
    await create_timer(.25).timeout
    print("Coast QA failures ",errors)
    quit(errors)

