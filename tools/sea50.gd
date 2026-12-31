extends SceneTree
var g
var errors=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        push_error(label)
        errors+=1
func photo(label):
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    if "probe" in OS.get_cmdline_user_args():
        root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/look50-"+label+".png"))
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    g.ui.cover=false
    g.d.clear=80
    g.d.intro=true
    g.d.hull=0
    g.d.rank[0]=3
    g.map_seed=686
    g.start(29)
    g.r.start=true
    g.r.time=78.
    g.enemies.clear()
    var p=g.player.p
    var leader=g.spawn(4,p+Vector2(7.,-3.))
    var e=g.spawn(0,p+Vector2(6.,2.))
    var ally=g.spawn(3,p+Vector2(10.,1.))
    var wing=g.spawn(1,p+Vector2(-8.,-2.))
    g.squadron.plan(g)
    check(e.has("station") and ally.has("station") and e.station!=ally.station and wing.has("station") and not leader.has("station"),"cover and flank")
    e.hp=7
    ally.hp=7
    g.r.time+=2.
    g.squadron.plan(g)
    check(e.get("fall_back",0.)>g.r.time and ally.has("rally"),"rally")
    for height in [2.26,.36]:
        var point=e.p+Vector2(.73,.63).rotated(e.dir)*e.size
        e.entry_h=height*e.size
        g.effect(point,"hit")
        g.impact(e,point,Vector2.RIGHT,0)
    for j in 35:
        g.r.time+=.035
        g.clock+=.035
        g.age_effects(.035)
        g.visuals(.035)
    var view=g.views[e.id]
    check(e.get("flood",0.)>.0 and view.listing.length()>.0,"trim")
    check(view.has("cord") and view.cord.mesh.get_surface_count()==1 and not e.has("cord"),"separate rigging")
    check(g.sea_detail.drift.size()>0 and g.sea_detail.cargo.size()>0,"sea traffic")
    await photo("fleet")
    for k in 8:
        g.r.zone=k
        var b=g.spawn(8,p+Vector2(4.,-2.),true)
        b.stage=2
        b.phase_at=g.r.time-.66
        g.visuals(.033)
        check(g.views[b.id].get("surf_phase",0)==2,"phase "+str(k))
        g.enemies.erase(b)
    g.d.quality=0
    for k in 18:
        var foe=g.spawn(0,p+Vector2.from_angle(k*2.4)*13.)
        foe.smolder=.93
        foe.weathering=.82
    g.funnel=2.
    g.r.funnel_age=1.
    g.visuals(.01)
    check(g.artillery.fire.crowded and g.tempest.storms[0][0].mesh==g.tempest.simple,"stress budget")
    g.r.done=1
    g.r.time=606.
    g.r.kills=182
    g.finish(true)
    g.skip_scene()
    g.ui.fade=0.
    g.ui.results_age=2.21
    await photo("win")
    for k in 12:
        g.map_seed=263*k+8
        g.start((k*7)%80)
        check(g.sea_detail.cargo.size()>0,"lanes "+str(k))
        for b in g.sea_detail.cargo:
            for land in g.islands:
                var off=Vector2(land[0],land[1])-b.origin
                check((off-b.axis*clampf(off.dot(b.axis),-b.span,b.span)).length()>=land[2]+3.6,"lane clearance")
        await process_frame
    g.home()
    check(g.sea_detail.drift.is_empty() and g.sea_detail.cargo.is_empty(),"cleanup")
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    g.queue_free()
    await create_timer(.28).timeout
    print("Sea QA failures ",errors)
    quit(errors)
