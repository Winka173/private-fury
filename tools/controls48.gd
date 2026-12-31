extends SceneTree
var g
var errors=0
func _initialize():call_deferred("run")
func check(ok,why):
    if not ok:
        errors+=1
        push_error(why)
func axis(id,a,v):
    var e=InputEventJoypadMotion.new()
    e.device=id
    e.axis=a
    e.axis_value=v
    g.ui._input(e)
func button(id,b):
    var e=InputEventJoypadButton.new()
    e.device=id
    e.button_index=b
    e.pressed=true
    g.ui._input(e)
func key(k):
    var e=InputEventKey.new()
    e.keycode=k
    e.pressed=true
    g.ui._input(e)
func repair():
    var file="user://test48-"+str(Time.get_ticks_usec())
    var b=g.Book.new()
    b.path=file
    b.d.clear=5
    b.save()
    b.d.clear=7
    b.save({"gold":22})
    var dir=DirAccess.open("user://")
    check(dir.rename(file,file+".tmp")==OK,"interrupt")
    b.d.clear=0
    b.restore()
    check(b.d.clear==7 and b.pending.gold==22 and dir.file_exists(file),"promote temp")
    for suffix in ["",".tmp"]:
        var out=FileAccess.open(file+suffix,FileAccess.WRITE)
        out.store_32(120)
        out.store_32(1)
        out.close()
    b.restore()
    check(b.d.clear==5 and not b.pending,"backup after truncated writes")
    b.d.clear=8
    b.save()
    check(b.snapshot(file+".bak").data.clear==5 and b.snapshot(file).data.clear==8,"retain good backup")
    for suffix in ["",".tmp",".bak"]:
        if dir.file_exists(file+suffix):dir.remove(file+suffix)
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    g.ui.cover=false
    await process_frame
    repair()
    g.d.intro=true
    g.d.clear=30
    g.d.rank[0]=3
    g.d.hull=0
    g.start(29)
    g.r.start=true
    g.r.charge=100.
    g.visuals(.016)
    g.controls.listening=0
    key(KEY_F10)
    key(KEY_F9)
    check(g.controls.listening==0,"reserved")
    key(KEY_ESCAPE)
    key(KEY_F9)
    check(g.meter.enabled,"meter")
    axis(17,JOY_AXIS_RIGHT_X,.71)
    var delta=g.ui.aim_world()-g.player.p
    g.player.p+=Vector2(5.,-3.)
    g.zoom=1.7
    axis(24,JOY_AXIS_LEFT_X,.16)
    check(g.controls.device==17 and g.ui.aiming and (g.ui.aim_world()-g.player.p).is_equal_approx(delta),"aim follows, ignore drift")
    button(17,JOY_BUTTON_B)
    check(not g.ui.aiming and g.mode=="play","cancel aim")
    axis(17,JOY_AXIS_RIGHT_X,.88)
    button(17,JOY_BUTTON_A)
    check(g.r.barrage.size()==9,"manual salvo")
    for i in 95:
        if i%10==0:axis(17,JOY_AXIS_LEFT_X,.42)
        g.meter.sample(g)
        g.ui.queue_redraw()
        await process_frame
    check(g.meter.label.contains("P95") and g.meter.input_ms>=0.,"timings")
    print(g.meter.label)
    await RenderingServer.frame_post_draw
    if "probe" in OS.get_cmdline_user_args():check(root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/look48-pad.png"))==OK,"pad capture")
    g._pad_connection(17,false)
    check(g.mode=="pause" and not g.controls.gamepad and g.controls.device==-1,"pause disconnect")
    button(2,JOY_BUTTON_START)
    check(g.mode=="play","resume")
    g.home()
    g.port_action("tab",1)
    var old=g.dock_yaw
    axis(2,JOY_AXIS_RIGHT_X,.8)
    g._process(.05)
    button(2,JOY_BUTTON_RIGHT_SHOULDER)
    button(2,JOY_BUTTON_X)
    check(g.dock_yaw!=old and g.dock_zoom>1. and g.dock_test==g.clock,"dock controls")
    g.meter.reset(.85)
    for j in 2:g.meter.tune(25.,38.,16.67)
    check(g.meter.scale==.85,"short spike")
    for j in 18:g.meter.tune(25.,38.,16.67)
    check(is_equal_approx(g.meter.scale,.68),"lower bound")
    g.meter.sample(g)
    check(is_equal_approx(g.get_viewport().scaling_3d_scale,.85),"sharp port")
    g.meter.scale=.68
    for j in 75:g.meter.tune(16.66,17.,16.67)
    check(g.meter.scale==.85,"recover")
    g.port_action("tab",4)
    g.index=0
    g.d.crew.clear()
    g.d.rank.fill(5)
    g.d.build.fill(5)
    g.d.gold=3000
    g.d.gem=50
    g.d.bag.clear()
    g.book.forge(2).lvl=20
    for i in 24:g.d.crew[i]=5
    g.book.calendar()
    g.d.free=false
    for id in ["buy","build","upgrade","rank","pull","captain"]:g.port_action(id,0)
    check(g.d.gold==3000 and g.d.gem==50 and not g.d.team,"capped purchases")
    g.d.crew[19]=4
    g.port_action("pull",0)
    check(g.d.crew[19]==5 and g.d.gem==35,"only eligible recruit")
    for sound in g.sfx+g.score.tracks:sound.stop()
    g.queue_free()
    await create_timer(.3).timeout
    print("Controls/repair/store QA errors ",errors)
    quit(errors)
