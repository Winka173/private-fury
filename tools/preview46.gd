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
        root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/view46-%d-%d.png"%[g.r.n,j]))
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
    g.r.sites.clear()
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
    root.content_scale_size=Vector2i(1280,720)
    g=load("res://sea.tscn").instantiate()
    g.test=true
    g.map_seed=362
    root.add_child(g)
    g.set_process(false)
    g.d.clear=5
    g.d.intro=true
    g.d.rank=[2,3,2,2,2,5,3,4,1]
    g.d.hull=5
    g.d.build.fill(3)
    g.d.gold=8735
    g.d.quality=3
    g.d.music=80
    g.apply_settings()
    g.d.music=40
    if DisplayServer.get_name()=="headless":
        g.d.sound=false
        g.d.music=0
    g.d.hull=5
    seed(362)
    g.d.clear=30
    g.home()
    for j in 10*FPS:
        if j==126:g.port_action("tab",1)
        if j>144 and j<329:g.dock_yaw+=.008
        if j==209:g.test_broadside()
        if j==346:g.port_action("tab",0)
        if j==472:
            g.start(5)
            g.r.start=true
            g.r.level=7
            g.draw_cards()
        g._process(1./FPS)
        g.ui.queue_redraw()
        await process_frame
    g.d.clear=5
    seed(362)
    # First a manual barrage with clear water, then an evasive target under fire.
    prepare(4)
    g.player.p=Vector2(-3.5,1.)
    g.player.dir=-1.17
    g.zoom=1.58
    g.r.bow_cd=20.
    g.r.reload[0]=15.
    for j in 5*FPS:
        g.steer=Vector2.ZERO
        if j==39:g.unleash(g.player.p+Vector2(6.4,-1.7))
        await step(j,[45,78,99,109,122,144,163,182,213,251])
    prepare(3)
    g.player.p=Vector2(-6.1,-.4)
    g.player.dir=-1.49
    g.zoom=1.11
    var runner=g.spawn(0,g.player.p+Vector2(14.7,3.6))
    runner.model="scarlet"
    runner.dir=-1.5
    runner.max=1710
    runner.hp=1710
    runner.size=.81
    runner.reload=1.85
    g.r.reload[0]=.31
    for j in 6*FPS:
        g.steer=Vector2.ZERO if j<141 else Vector2.from_angle(-1.42+.0072*(j-141))*.64
        if j<105:
            runner.p=Vector2(8.6,3.2-maxf(0.,(j-44)*.071))
            runner.v=Vector2.ZERO if j<=44 else Vector2(0.,-4.26)
        await step(j,[34,65,87,102,116,130,145,214,310,401])
    for scene in 2:
        prepare([5,2,9][scene])
        g.player.p=Vector2(-3.5,-1.)
        g.player.dir=-.94 if scene==0 else .49
        g.zoom=1.57 if scene==0 else 1.27
        g.r.lv[0]=4
        g.r.reload[0]=.65
        g.r.branch[0]=-1
        var ship=g.spawn(0,g.player.p+(Vector2(7.,4.) if scene==0 else Vector2(3.5,-4.15)),false)
        ship.model="scarlet" if scene==0 else "admiral"
        ship.dir=-.98 if scene==0 else .52
        ship.size=.94
        ship.max=[414,286][scene]
        ship.hp=ship.max
        ship.reload=1.67
        ship.fate=[6,0][scene]
        ship.instant_break=scene==0
        g.r.bow_cd=.23
        if scene==1:
            g.wildlife.rain=.95
            g.storm=1.
            g.next_storm=g.r.time+2.37
        var span=13
        var start=g.r.time
        var last=0
        var samples=[0,6,18,40,64,92,121,164,219,267,330,410,510,590,690,775]
        for j in span*FPS:
            g.steer=Vector2.ZERO
            if scene==1:
                g.storm=.99
                g.wildlife.rain=.78
            var wrecks=g.tides.debris
            var capture=false
            if wrecks.size()>0:
                var w=wrecks[0]
                if last==0:print("Style ",w.style," time ",g.r.time-start," span ",w.span," delay ",w.break_at)
                last+=1
                var k=roundi((w.age-w.break_at)*FPS)
                capture=k in samples
                if k in [64,219]:print("Wreck offset ",w.pos-g.player.p)
            await step(j,[j] if capture else [46,54,70,88,108])
            if j%60==0:print(scene," ",j/60," hp ",ship.hp," wrecks ",g.tides.debris.size()," mode ",g.mode," time ",g.r.time-start)
        assert(absf(g.r.time-start-span)<.025)
        print("Wall seconds ",span," game ",g.r.time-start)
    g.d.clear=80
    prepare(29)
    g.r.time=g.r.limit+2.
    g.r.boss=true
    g.wildlife.rain=.84
    g.storm=.99
    g.next_storm=g.r.time+2.1
    g.player.p=Vector2(-4.8,1.7)
    g.player.dir=-1.37
    var boss=g.spawn(8,g.player.p+Vector2(8.,-2.),true)
    boss.stage=3
    g.arrive(boss)
    for j in 9*FPS:
        if j>172:
            g.steer=Vector2.from_angle(-1.42+.011*(j-173))*.45
            if j==254:
                g.funnel=4.
                g.r.funnel_age=.0
                g.vortex=g.player.p+Vector2(4.,1.68)
            if j==338:g.unleash(boss.p)
        await step(j,[40,95,159,192,238,299,347,432,488])
    for a in g.sfx+g.score.tracks+g.powder.voices:a.stop()
    g.artillery.gust.stop()
    g.queue_free()
    if DisplayServer.get_name()=="headless":OS.delay_msec(320)
    await process_frame
    quit()
