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
        root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/view38-%d-%d.png"%[g.r.n,j]))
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
    seed(362)
    for scene in 3:
        prepare([5,2,9][scene])
        g.player.p=Vector2(-3.5,-1.) if scene!=2 else Vector2(1.4,1.2)
        g.player.dir=-.94
        g.zoom=1.52 if scene==0 else 1.32
        g.r.lv[0]=[4,6,5][scene]
        g.r.reload[0]=1.52 if scene==0 else .62
        g.r.branch[0]=[-1,2,0][scene]
        var ship=g.spawn(0,g.player.p+Vector2(7.,4.),scene==2)
        ship.model="admiral" if scene==2 else "scarlet"
        ship.dir=-.98
        ship.size=1.04 if scene==2 else .94
        ship.max=[540,782,730][scene]
        ship.hp=ship.max
        ship.reload=1.67
        ship.fate=[0,1,5][scene]
        g.r.bow_cd=.23
        if scene==1:
            g.zoom=1.0
            g.r.charge=100.
            for j in 3:
                var m=g.spawn(0,g.player.p+Vector2(10.+j,-6.+j*4.8))
                m.size=.67
                m.hp=438
                m.max=m.hp
                m.reload=1.92+j
                m.dir=1.76
        if scene==2:
            ship.stage=3
            g.r.boss=true
            g.r.arrival_seen=true
            g.r.charge=100.
        var span=[12,9,17][scene]
        var start=g.r.time
        for j in span*FPS:
            g.steer=Vector2.ZERO
            if (scene==1 and j==123) or (scene==2 and j==174):g.unleash()
            if scene==1 and j==226:g.r.branch[0]=1
            await step(j,[29,92,94,97,100,103,106,109,112,115,118,121,124,129,135,146,160,184,231,255,275,298,322,379,410,472,548,611,647,702,810,930])
            if j%60==0:print(scene," ",j/60," hp ",ship.hp," wrecks ",g.tides.debris.size()," mode ",g.mode," time ",g.r.time-start)
        if scene<2:assert(absf(g.r.time-start-span)<.025)
        print("Wall seconds ",span," game ",g.r.time-start)
    for a in g.sfx+g.score.tracks+g.powder.voices:a.stop()
    g.artillery.gust.stop()
    g.queue_free()
    await process_frame
    quit()
