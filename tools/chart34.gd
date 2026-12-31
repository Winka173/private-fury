extends SceneTree
var errors=0
var g
func _initialize():call_deferred("run")
func check(ok,label):
    if ok:return
    push_error(label)
    errors+=1
func shot(label):
    g.visuals(.016)
    g.ui.queue_redraw()
    for j in 3:await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/"+label+"34.png"))
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    g.d.clear=80
    g.d.intro=true
    g.d.quality=3
    g.d.hull=2
    g.apply_settings()
    g.map_seed=4895
    var least=100
    var most=0
    var closest=999.
    for n in 80:
        g.begin(n)
        least=mini(least,g.islands.size())
        most=maxi(most,g.islands.size())
        for j in range(g.outer_start,g.islands.size()):
            var a=g.islands[j]
            for k in j:
                var b=g.islands[k]
                closest=minf(closest,Vector2(a[0],a[1]).distance_to(Vector2(b[0],b[1]))-a[2]-b[2])
        var before=g.islands.duplicate(true)
        g.chart()
        check(g.islands==before,"reproducible islands")
        for side in [1.,-1.]:
            g.player.p=g.constrain(Vector2(side*54.,-53.),1.)
            var start=g.offshore()
            check(absf(start.x)<=54. and absf(start.y)<=54.,"spawn in water bounds")
    print("Range ",least," to ",most," islands. Min added clearance ",closest)
    check(closest>5.5 and least>=21,"navigable outer channels")
    g.start(9)
    g.r.start=true
    g.r.time=14.
    var gun=g.r.sites.filter(func(s):return s.index>=g.outer_start and s.kind=="wall")[0]
    g.player.p=gun.p-gun.p.normalized()*9.
    g.player.dir=gun.p.angle()
    g.r.boats=[]
    g.flotilla.outfit(g)
    g.enemies.clear()
    for i in 3:g.spawn(i,g.offshore(8.))
    g.event_at(2,g.offshore(9.))
    g.bastions.update(g,.1)
    g.ui.desktop=false
    await shot("edge")
    var entry=g.ui.buttons.filter(func(b):return b[1]=="map").back()
    g.cooldown_ui=0.
    g.ui.touch(1,entry[0].get_center(),true)
    check(g.radar,"tap minimap")
    g.ui.desktop=true
    await shot("chart")
    g.cooldown_ui=0.
    g.ui.touch(100,entry[0].get_center(),true)
    check(not g.radar,"click to close")
    var pos=g.player.p
    g.persist()
    g.book.pending=bytes_to_var(var_to_bytes(g.r))
    g.resume_run()
    check(g.player.p==pos and g.r.sites.has(gun),"outer save")
    g.phase("play")
    g.render_map()
    g.player.p=g.constrain(Vector2(53.,52.),1.)
    g.zoom=.7
    await shot("corner")
    g.queue_free()
    await create_timer(.2).timeout
    print("Chart QA failures ",errors)
    quit(errors)

