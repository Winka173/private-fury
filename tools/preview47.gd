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
        root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/look47-%d-%d.png"%[g.r.n,j]))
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
func opening():pass
func outro():pass
func boss_event(_j,_b):pass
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
    g.d.music=64
    if DisplayServer.get_name()=="headless":
        g.d.sound=false
        g.d.music=0
    g.d.hull=5
    seed(362)
    g.d.clear=80
    await opening()
    prepare(29)
    g.r.time=g.r.limit+2.
    g.r.boss=true
    g.wildlife.rain=.68
    g.storm=.89
    g.next_storm=g.r.time+6.8
    g.player.p=Vector2(-3.1,-1.)
    g.player.dir=-1.36
    g.zoom=1.22
    g.player.hp=3600
    g.player.max=3600
    var boss=g.spawn(8,g.player.p+Vector2(8.95,-1.5),true)
    boss.stage=3
    boss.reload=1.74
    boss.max=2050
    boss.hp=boss.max
    var before=g.r.time
    g.arrive(boss)
    for j in 22*FPS:
        boss_event(j,boss)
        if j==219:g.steer=Vector2.from_angle(1.39)*.35
        if j==340:g.steer=Vector2.from_angle(.57)*.35
        if j==425:g.steer=Vector2.ZERO
        if j==563:g.unleash(boss.p)
        if j==664:g.steer=Vector2.from_angle(2.65)*.47
        if j==727:g.steer=Vector2.ZERO
        if j==837:g.zoom=1.18
        if j==978 and boss.hp>0:
            boss.budget=9999.
            boss.budget_time=g.r.time+2.
            g.hit(boss,boss.hp+50)
        await step(j,[45,72,95,115,140,163,185,232,298,355,398,436,498,549,630,744,937,990,1040,1100,1170,1245,1302])
        if j%90==0:print(j," mode ",g.mode," boss ",boss.hp," attacks ",g.abyss.strikes.size()," dead ",g.abyss.lost.size()," sim ",g.r.time-before)
    await outro()
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    g.queue_free()
    await process_frame
    quit()
