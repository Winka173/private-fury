extends SceneTree
var failures=0
var g
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        failures+=1
        push_error(label)
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    g.map_seed=363
    root.add_child(g)
    g.set_process(false)
    g.d.clear=80
    g.d.intro=true
    g.d.sound=false
    g.apply_settings()
    for rank in [1,3]:
        var unique=[]
        for hull in 9:
            g.d.hull=hull
            g.d.rank[hull]=rank
            g.start(3)
            g.r.start=true
            g.player.p=Vector2.ZERO
            g.player.dir=0.
            g.enemies.clear()
            g.r.sites.clear()
            g.r.lv[7]=0
            var e=g.spawn(0,Vector2(0,10))
            e.max=9999
            e.hp=e.max
            var arms=g.Book.arms(hull,rank)
            check(not unique.has(arms),"duplicate loadout")
            unique.append(arms)
            g.visuals(.016)
            var deck=g.views[g.player.id].node
            check(deck.get_children().filter(func(n):return n.name.begins_with("port_")).size()==arms.x*2,"barrels")
            check(deck.get_children().filter(func(n):return n.name.begins_with("Archer")).size()==arms.y,"archers")
            g.r.reload[0]=0.
            g.r.bow_cd=3.
            g.weapons(.016)
            check(g.r.reload[0]>3.38 and g.r.reload[0]<3.4,"slower reload")
            if g.r.battery:
                g.persist()
                g.book.pending=bytes_to_var(var_to_bytes(g.r))
                g.resume_run()
                g.phase("play")
                e=g.enemies[0]
            for frame in 52:
                g.r.time+=1./60.
                g.battery.advance(g)
            var volley=g.shots.size()
            check(volley==arms.x,"guns per broadside "+str(hull))
            check(g.shots.all(func(s):return absf(s.v.length()-15.5)<.001),"gun velocity")
            var power=g.shots[0].damage
            g.r.bow_cd=0.
            g.r.time+=.32
            for j in 24:
                g.archery.volley(g,g.player,e,1./60.)
                g.r.time+=1./60.
            var arrows=g.shots.filter(func(s):return s.has("arrow"))
            check(arrows.size()==arms.y,"arrow count "+str(hull))
            check(arrows[0].damage<power,"light arrows")
            check(arrows.all(func(s):return absf(s.v.length()-17.5)<.001),"archer velocity")
            g.projectiles(.033)
            g.archery.draw(g,true)
            check(g.archery.slipstream.visible_instance_count==arms.y,"one air trail per flying arrow")
            print("hull ",hull," rank ",rank," guns ",volley," arrows ",arrows.size())
            g.projectiles(1.04)
            check(e.hp<e.max and not e.has("arrows") and e.has("scars") and g.effects.any(func(f):return f.kind=="stick"),"arrows land without sticking and iron cuts the hull")
            g.archery.draw(g,true)
            check(g.archery.slipstream.visible_instance_count==0,"no air trail after contact")
            g.shots.clear()
            g.player.dir=PI*.5
            g.battery.plan(g,e,70.,-1)
            check(g.shots.size()==1 and not g.r.battery,"bow battery")
            var c=g.spawn(0,Vector2(0,8.))
            e.hp=9
            check(g.battery.lock(g,18.).id==e.id,"keep wounded target")
            g.enemies.erase(c)
            g.visuals(.016)
            await process_frame
    for i in 7:
        var e=g.spawn(0,Vector2(4.,3.))
        e.fate=i
        e.hp=14
        g.visuals(.02)
        g.hit(e,999)
        g.enemies.erase(e)
        var w=g.tides.debris[-1]
        check(w.style==i and not w.fore,"wreck style")
        g.tides.settle(g,2.4)
        check(w.hull!=null,"wreck retained")
        g.tides.settle(g,2.5)
        check(w.fore and w.middle and w.rigs.size()==3,"separate geometry")
        g.tides.settle(g,10.2)
        check(g.tides.debris.is_empty(),"release wreck")
    g.home()
    g.tab=g.TABS[1]
    g.index=2
    g.build_port()
    g.visuals(.016)
    g.ui.queue_redraw()
    await process_frame
    if "probe" in OS.get_cmdline_user_args():
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/view36-yard.png"))
    g.queue_free()
    # Allow the headless audio mixer to retire the last WAV playback.
    await create_timer(.18).timeout
    print("Battery QA failures ",failures)
    quit(failures)

