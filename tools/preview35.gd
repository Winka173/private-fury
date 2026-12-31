extends SceneTree
# Set pieces using a temporary profile. Time, equipment, position and HP are staged.
var g
const FPS=60
var probes=false
func _initialize():
    probes="probe" in OS.get_cmdline_user_args()
    call_deferred("run")
func step(j,frames):
    if g.mode=="pause":
        var course=g.steer
        g.phase("play")
        g.steer=course
    if g.mode=="cards":g.choose(0)
    if g.mode in ["branch","pact"]:g.phase("play")
    g._process(1./FPS)
    g.ui.queue_redraw()
    await process_frame
    if probes and j in frames:
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/view35-%d-%d.png"%[g.r.n,j]))
func prepare(n):
    g.start(n)
    g.r.layout=""
    g.r.turn=0.
    g.r.scale=1.
    g.chart()
    g.render_map()
    g.r.zones_next=5000.
    g.r.ambush=5000.
    g.r.spawn=5000.
    g.r.next=5000.
    g.r.mini=true
    g.r.start=true
    g.r.lv[0]=4
    g.r.level=25
    g.r.charge=100.
    g.enemies.clear()
    g.r.loot.clear()
    g.r.time=19.
    g.clock=0.
    g.r.timer.clear()
    g.r.boats.clear()
    g.player.p=Vector2(-8.,7.4)
    g.player.dir=-.6
    g.zoom=1.32
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    g.map_seed=351
    root.add_child(g)
    g.set_process(false)
    g.d.clear=80
    g.d.intro=true
    g.d.rank=[2,3,2,2,2,5,3,4,1]
    g.d.hull=5
    g.d.build.fill(3)
    g.d.gold=8735
    g.d.quality=3
    g.d.music=80
    g.apply_settings()
    g.d.music=40
    prepare(0)
    g.player.p=Vector2(-5.,4.)
    g.player.dir=-.61
    g.zoom=1.32
    var start=g.r.time
    for j in 12*FPS:
        var t=j/float(FPS)
        var course=-.55+3.79*smoothstep(2.12,5.23,t)-2.64*smoothstep(6.47,9.22,t)
        g.steer=Vector2.from_angle(course)*(.77 if t<9.6 else .12)
        await step(j,[92,157,195,243,300,435,560,690])
    print("Sailing seconds ",g.r.time-start)
    assert(abs(g.r.time-start-12.)<.025)
    prepare(5)
    g.player.p=Vector2(-4.,1.)
    g.player.dir=.24
    g.r.reload[0]=.56
    g.r.lv[0]=1
    var ship=g.spawn(3,g.player.p+Vector2(9.,-3.1).rotated(.65))
    ship.size=1.
    ship.max=410
    ship.hp=410
    ship.dir=1.87
    ship.reload=1.67
    g.zoom=1.31
    start=g.r.time
    for j in 14*FPS:
        g.steer=Vector2.ZERO
        await step(j,[96,181,239,288,319,367,413,478,520,551,580,610,650,733,805])
        if j%60==0:print("t ",j/FPS," hp ",ship.hp," debris ",g.tides.debris.size()," smoke ",g.artillery.fire.used)
    print("Battle seconds ",g.r.time-start)
    assert(abs(g.r.time-start-14.)<.025)
    for a in g.sfx+g.score.tracks:a.stop()
    g.artillery.gust.stop()
    g.queue_free()
    await process_frame
    quit()

