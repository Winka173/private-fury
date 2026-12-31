extends SceneTree
var g
var errors=0
func _initialize():call_deferred("run")
func check(ok,label):
    if not ok:
        errors+=1
        push_error(label)
func photo(name):
    if not "probe" in OS.get_cmdline_user_args():return
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/look49-"+name+".png"))
func key(k):
    var event=InputEventKey.new()
    event.pressed=true
    event.keycode=k
    g.ui._input(event)
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.d.intro=true
    g.d.gold=1281
    g.d.hull=0
    g.d.rank[0]=3
    g.home()
    g.port_action("tab",7)
    var book=g.book
    var original=hash(g.d)
    g.ui.fade=0.
    await process_frame
    await process_frame
    await photo("prefs")
    g.ui.dispatch("sea_trial")
    check(g.trial and g.book!=book and g.book.path=="","isolated")
    await process_frame
    key(KEY_ESCAPE)
    check(g.trial==null and g.book==book and hash(g.d)==original,"cancel")
    g.ui.dispatch("sea_trial")
    var t=g.trial
    var storm=false
    var sent=0
    var probe="probe" in OS.get_cmdline_user_args()
    var start=Time.get_ticks_msec()
    for j in 3000:
        if not g.trial or t.done or Time.get_ticks_msec()-start>32000:break
        if not probe and j in [8,25,34,60]:t.start_us-=int([2.3,7.1,2.4,10.][[8,25,34,60].find(j)]*1000000.)
        if t.elapsed>sent+2.1:
            key(KEY_SPACE)
            sent+=1
        if t.stage==1 and t.elapsed>11. and not storm:
            storm=true
            check(g.enemies.size()==40 and g.shots.size()==112 and g.squall>0. and g.artillery.fire.active>0,"load")
            await photo("storm")
        await process_frame
    check(t.done and storm and t.inputs.size()>0,"finished")
    if t.done:
        check(t.stats[0].frames>0 and t.stats[1].frames>0 and t.written,"result")
        await process_frame
        await photo("result")
        key(KEY_ENTER)
    check(g.trial==null and g.book==book and hash(g.d)==original and g.mode=="home" and g.tab==g.TABS[7],"profile")
    if not g.trial:
        g.d.clear=80
        g.start(49)
        var e=g.spawn(8,Vector2(6.,3.),true)
        for j in 21:
            g.chill(e,4.)
            g.hostile(e,.1)
            g.r.time+=.1
        check(e.ice<=0 and e.thaw_until>g.r.time,"break ice")
        e.egg=true
        e.ice=12.
        for j in 62:
            g.chill(e,.45)
            g.hostile(e,.1)
            g.r.time+=.1
            if j==40:check(not e.get("reborn",false),"no early hatch")
        check(e.get("reborn",false),"hatch")
    for sound in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:sound.stop()
    g.queue_free()
    await create_timer(.25).timeout
    print("Sea trial QA failures ",errors)
    quit(errors)
