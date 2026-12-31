extends SceneTree
var g
var errors=0
var tag=""
var surface
func _initialize():call_deferred("run")
func check(condition,label):
    if not condition:
        push_error(label)
        errors+=1
func pad(b):
    var e=InputEventJoypadButton.new()
    e.pressed=true
    e.button_index=b
    g.ui._input(e)
func axis(a,v):
    var e=InputEventJoypadMotion.new()
    e.axis=a
    e.axis_value=v
    g.ui._input(e)
func key(code):
    var e=InputEventKey.new()
    e.pressed=true
    e.keycode=code
    g.ui._input(e)
func shot(title):
    g.ui.fade=0.
    g.visuals(.016)
    g.ui.queue_redraw()
    for i in 3:await process_frame
    await RenderingServer.frame_post_draw
    var img=surface.get_texture().get_image()
    check(img.get_size()==surface.size,"render target")
    print(title," ",img.get_size()," ",g.ui.bounds)
    for item in g.ui.buttons:
        check(Rect2(Vector2.ZERO,g.ui.bounds).grow(1.).encloses(item[0]),str(title," overflow ",item))
    img.save_png(ProjectSettings.globalize_path("res://../build/"+title+tag+".png"))
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    g.map_seed=351
    surface=SubViewport.new()
    var params=OS.get_cmdline_user_args()
    var size=Vector2i(1280,720) if not params else Vector2i(int(params[0]),int(params[1]))
    surface.size=size
    surface.size_2d_override=Vector2i(roundi(size.x*720./size.y),720)
    surface.size_2d_override_stretch=true
    surface.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    root.add_child(surface)
    surface.add_child(g)
    g.set_process(false)
    g.d.clear=80
    g.d.hull=5
    g.d.rank[5]=5
    g.d.build.fill(3)
    g.d.quality=3
    g.apply_settings()
    tag=str(surface.size.x)
    check(g.ui.bounds==Vector2(surface.size_2d_override),"viewport layout")
    g.home()
    g._process(.1)
    check(g.score.current==0 and g.score.tracks[0].playing,"port score")
    g.ui.cover=true
    pad(JOY_BUTTON_DPAD_DOWN)
    pad(JOY_BUTTON_A)
    check(g.ui.leaf==1,"pad menu")
    await shot("prefs32")
    g.ui.dispatch("bindings")
    g.ui.dispatch(["bind",0])
    key(KEY_D)
    check(g.d.keys[0]==KEY_D and g.d.keys[3]==KEY_W,"key swap")
    g.ui.dispatch(["bind",4])
    key(KEY_Q)
    await shot("keys32")
    pad(JOY_BUTTON_B)
    check(not g.controls.bindings and g.ui.leaf==1,"close keys")
    pad(JOY_BUTTON_B)
    g.ui.dispatch("continue")
    await shot("port32")
    g.port_action("tab",1)
    await shot("yard32")
    g.port_action("tab",2)
    g.port_action("place",0)
    axis(JOY_AXIS_RIGHT_X,.8)
    g._process(.08)
    axis(JOY_AXIS_RIGHT_X,0.)
    pad(JOY_BUTTON_X)
    check(not g.placement and g.d.plots.get(0,Vector2.ZERO).x>.1,"pad move building")
    g.start(19)
    g.r.layout=""
    g.r.turn=0.
    g.r.scale=1.
    g.chart()
    g.render_map()
    g.r.charge=100.
    g.r.start=true
    g.r.spawn=1000.
    g.r.next=1000.
    g.r.ambush=1000.
    g._process(.05)
    check(g.score.current==1,"sail score")
    axis(JOY_AXIS_LEFT_X,.71)
    check(g.manual_steer().x>.4,"pad steer")
    pad(JOY_BUTTON_Y)
    check(g.radar,"pad chart")
    pad(JOY_BUTTON_Y)
    pad(JOY_BUTTON_START)
    check(g.mode=="pause","pad pause")
    pad(JOY_BUTTON_START)
    check(g.mode=="play","pad resume")
    var e=g.spawn(1,g.player.p+Vector2(6.,1.))
    key(KEY_SPACE)
    check(not g.r.barrage,"old binding")
    key(KEY_Q)
    check(g.r.barrage.size()==9,"new binding")
    g.r.barrage=[]
    g.r.charge=100.
    g.r.salvo_lock=0.
    axis(JOY_AXIS_RIGHT_X,.65)
    check(g.ui.aiming,"pad aim")
    pad(JOY_BUTTON_A)
    check(g.r.barrage.size()==9 and not g.ui.aiming,"pad salute")
    g.r.barrage.clear()
    g.zoom=1.36
    g.player.p=Vector2(-8.,7.4)
    g.player.dir=-.63
    e.p=g.player.p+Vector2(4.,-3.)
    e.hp=e.max*.13
    g.player.hp=g.player.max*.22
    g.clock=19.21
    g.wildlife.shock(e.p,false)
    await shot("fire32")
    g.enemies.clear()
    g.player.hp=g.player.max
    g.player.p=Vector2(-11.1,11.6)
    g.r.zone=6
    g.r.time=64.
    await shot("gate32")
    g.r.boss=true
    var boss=g.spawn(8,g.player.p+Vector2(4.,-1.),true)
    g.visuals(.05)
    g.score.update(g,.1)
    check(g.score.current==2,"boss score")
    boss.stage=3
    boss.hp=1
    g.hit(boss,10000)
    g.enemies.erase(boss)
    g.finish(true)
    for j in 11:g._process(.082)
    check(g.finale>0. and g.cam.size<24./g.zoom,"final camera")
    await shot("ending32")
    pad(JOY_BUTTON_A)
    check(g.finale==0.,"skip ending")
    await shot("win32")
    for a in g.sfx+g.score.tracks:a.stop()
    surface.queue_free()
    await create_timer(.26).timeout
    print("Display QA errors ",errors)
    quit(errors)

