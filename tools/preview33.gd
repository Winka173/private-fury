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
    g.r.zones_next=5000.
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
    g.d.music=40
    prepare(9)
    g.r.timer.clear()
    g.player.p=Vector2(-5.,2.)
    g.player.dir=-.62
    g.zoom=1.29
    for j in 150:
        g.steer=Vector2.from_angle(-.62 if j<36 else 2.51)*.69
        if j>124:g.steer=Vector2.ZERO
        await step()
    prepare(9)
    g.r.timer.clear()
    g.player.p=Vector2(-4.,4.)
    g.player.dir=-.57
    g.r.reload[0]=.45
    var ship=g.spawn(3,Vector2(4.,0.))
    ship.model="scarlet"
    ship.size=.98
    ship.max=630
    ship.hp=535
    ship.dir=1.08
    ship.reload=2.
    g.zoom=1.57
    for j in 169:
        g.steer=Vector2.from_angle(-.83)*.14
        await step()
    prepare(19)
    g.r.timer.clear()
    g.clock=7.
    g.zoom=1.06
    g.player.p=Vector2(-4.,1.)
    g.player.dir=-.35
    g.r.lv[0]=2
    g.r.lv[5]=4
    g.r.branch[5]=1
    g.r.reload[5]=.62
    for i in 6:
        var target=g.spawn(i%3,Vector2(4.+1.6*(i%2),-1.+1.31*i))
        target.max=580
        target.hp=490
        target.dir=2.88
        target.reload=5.
    for j in 206:
        g.steer=Vector2.from_angle(1.25-.013*j)*.17
        if j==136:g.unleash(g.vortex)
        await step()
    prepare(29)
    g.r.timer.clear()
    g.r.time=523.
    g.storm=.9
    g.wildlife.rain=.74
    g.next_storm=g.r.time+1.6
    g.r.extra_vortex=[Vector2(-1.,5.),g.r.time+5.2,true,g.r.time]
    g.r.lv[1]=1
    g.r.reload[1]=1.32
    for k in 5:
        var target=g.spawn(0,Vector2(1.+k*.46,1.1+k*1.95))
        target.max=350
        target.hp=310
        target.dir=-2.6
        if k==1:target.magazine=9.+g.r.time
    for j in 173:
        g.steer=Vector2.from_angle(-1.58+.018*j)*.45
        if j==67:g.unleash(Vector2(-.36,3.6))
        await step()
    for a in g.sfx+g.score.tracks:a.stop()
    g.set_process(false)
    g.artillery.gust.stop()
    await create_timer(.25).timeout
    g.queue_free()
    await process_frame
    quit()

