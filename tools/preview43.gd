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
        root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/view43-%d-%d.png"%[g.r.n,j]))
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
    for scene in 2:
        prepare([5,2,9][scene])
        g.player.p=Vector2(-3.5,-1.)
        g.player.dir=-.94 if scene==0 else .49
        g.zoom=1.63 if scene==0 else 1.46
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
        var span=15
        var start=g.r.time
        var last=0
        var samples=[0,6,18,40,64,92,121,164,219,267,330,410,510,590,690,775]
        for j in span*FPS:
            g.steer=Vector2.ZERO
            var wrecks=g.tides.debris
            var capture=false
            if wrecks.size()>0:
                var w=wrecks[0]
                if last==0:print("Style ",w.style," time ",g.r.time-start," span ",w.span," delay ",w.break_at)
                last+=1
                var k=roundi((w.age-w.break_at)*FPS)
                capture=k in samples
                if k in [64,219]:print("Wreck offset ",w.pos-g.player.p)
            await step(j,[j] if capture else [])
            if j%60==0:print(scene," ",j/60," hp ",ship.hp," wrecks ",g.tides.debris.size()," mode ",g.mode," time ",g.r.time-start)
        assert(absf(g.r.time-start-span)<.025)
        print("Wall seconds ",span," game ",g.r.time-start)
    for a in g.sfx+g.score.tracks+g.powder.voices:a.stop()
    g.artillery.gust.stop()
    g.queue_free()
    if DisplayServer.get_name()=="headless":OS.delay_msec(320)
    await process_frame
    quit()
