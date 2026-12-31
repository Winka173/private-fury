extends SceneTree
var g
var failures=0
func _initialize():call_deferred("run")
func check(condition,tag):
    if not condition:
        failures+=1
        push_error(tag)
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    g.map_seed=460
    root.add_child(g)
    g.set_process(false)
    g.d.intro=true
    g.d.clear=40
    g.d.rank.fill(2)
    g.d.hull=1
    g.home()
    g.visuals(0.)
    await process_frame
    g.ui.dispatch(["tab",1])
    g.ui.queue_redraw()
    g.visuals(0.)
    await process_frame
    await process_frame
    var old=g.dock_yaw
    g.ui.touch(7,Vector2(140,300),true)
    g.ui.drag(7,Vector2(240,300))
    g.ui.touch(7,Vector2(240,300),false)
    check(is_equal_approx(g.dock_yaw-old,.8),"dock rotation")
    for i in 8:g.ui.dispatch("near_view")
    check(is_equal_approx(g.dock_zoom,1.48),"dock zoom")
    for i in 8:
        g.port_action("index",i)
        g.ui.dispatch("polish")
        g.visuals(0.)
        print(i," ",g.tab," ",g.enemies.size()," ",g.preview_ship())
        check(g.preview_ship()==i and g.enemies.size()==3,"fleet")
        check(g.showcase_rank and g.d.rank[i]==2 and g.d.hull==1,"read-only rank preview")
        g.ui.dispatch("trial")
        g.ui.dispatch("trial")
        check(g.effects.size()==g.Book.arms(i,3).x,"trial cannon count %d"%i)
        await process_frame
    g.port_action("tab",7)
    var size_before=g.d.hud_size
    for i in 3:g.ui.dispatch("hud_size")
    check(g.d.hud_size==size_before,"HUD settings cycle")
    g.start(4)
    g.r.start=true
    g.visuals(0.)
    var ev=InputEventKey.new()
    ev.keycode=KEY_F10
    ev.pressed=true
    g.ui._input(ev)
    check(g.ui.hud_hidden,"F10")
    g.draw_cards()
    check(not g.ui.hud_hidden and g.mode=="cards","upgrade visibility")
    g.choose(0)
    var hull=g.spawn(0,Vector2(6.,0.))
    var hp=hull.hp
    g.hit(hull,999999)
    check(g.r.get("dealt",0)==hp,"damage capped at target health")
    g.r.streak=4
    g.score.update(g,.016)
    check(g.score.pressure>6.,"battle music")
    g.home()
    g.score.update(g,.016)
    check(g.score.pressure==0.,"port music")
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.34).timeout
    g.queue_free()
    await process_frame
    print("Harbor QA failures ",failures)
    quit(failures)
