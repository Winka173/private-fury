extends SceneTree
# Set pieces using a temporary profile. Time, equipment, position and HP are staged.
var g
func _initialize():call_deferred("run")
func step():
    if g.mode=="cards":g.choose(0)
    if g.mode in ["branch","pact"]:g.phase("play")
    g._process(1./30.)
    g.ui.queue_redraw()
    await process_frame
func prepare(n):
    g.start(n)
    g.r.layout=""
    g.r.turn=0.
    g.r.scale=1.
    g.chart()
    g.render_map()
    g.r.ambush=5000.
    g.r.spawn=5000.
    g.r.next=5000.
    g.r.mini=true
    g.r.start=true
    g.r.lv[0]=4
    g.r.level=25
    g.r.charge=100.
    g.grant("shield",45.)
    g.enemies.clear()
    g.r.loot.clear()
    g.r.time=19.
    g.clock=18.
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
    g.home()
    for j in 90:await step()
    g.ui.dispatch(["tab",1])
    for j in 84:await step()
    prepare(69)
    for j in 132:
        g.steer=Vector2.from_angle(-.52+j*.002)*.56
        await step()
    prepare(9)
    g.player.hp=roundi(g.player.max*.19)
    for k in 4:
        var target=g.spawn(2,Vector2(1.+k*1.43,2.+k*2.4))
        target.hp=roundi(target.max*.28)
        if k==1:target.magazine=9.+g.r.time
    for j in 166:
        g.steer=Vector2.from_angle(-.76+.022*j)*.52
        if j==26:g.unleash(Vector2(2.,5.))
        await step()
    prepare(59)
    g.r.time=g.r.limit+2.
    g.r.boss=true
    g.wildlife.rain=.77
    g.storm=.91
    g.next_storm=g.r.time+2.6
    var boss=g.spawn(8,g.player.p+Vector2(8.,-2.),true)
    boss.stage=3
    boss.hp=roundi(boss.max*.19)
    g.arrive(boss)
    for j in 336:
        if g.mode=="play" and not g.reveal:
            g.steer=Vector2.from_angle(-.84+.031*(j-86))*.37
            if j==127:g.unleash(boss.p)
            if j>=194 and boss.hp>0:
                boss.budget=5000.
                boss.hp=1
                g.hit(boss,4000,0)
        await step()
    for a in g.sfx+g.score.tracks:a.stop()
    g.queue_free()
    await create_timer(.25).timeout
    quit()

