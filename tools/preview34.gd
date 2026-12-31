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
    # Leave the inner bay under full sail. Open and collapse the live chart.
    prepare(0)
    g.r.timer.clear()
    g.player.p=Vector2(-4.,4.)
    g.player.dir=-.195
    g.zoom=1.13
    g.r.boats.clear()
    g.radar=true
    for j in 192:
        g.steer=Vector2.from_angle(-.19 if j<136 else -.86)*(.21 if j<63 else 1.)
        if j==69:g.radar=false
        await step()
    # Patrol, independent engagements and recovery of flotsam.
    prepare(9)
    g.r.timer.clear()
    g.r.lv[7]=3
    g.r.branch[7]=0
    g.player.p=Vector2(-2.,1.7)
    g.r.boats.clear()
    g.player.dir=-.88
    g.zoom=1.18
    g.r.reload[0]=1.5
    g.drop(Vector2(-5.,-5.),7)
    g.drop(Vector2(6.,7.),7)
    for i in 3:
        var e=g.spawn([3,0,1][i],[Vector2(8.,4.),Vector2(-5.,-8.),Vector2(9.,-4.)][i])
        e.hp=740
        e.max=740
        e.size=.68
        e.reload=4.
    for j in 300:
        g.steer=Vector2.from_angle(-.82 if j<70 else 1.63 if j<157 else 3.45)*(.38 if j<228 else .02)
        await step()
        if j%60==0:
            for b in g.r.boats:print("t ",j/30," boat ",b.id," xy ",b.p," target ",b.target)
    # Isolated main gun. No cinematic time scale or added hit effects.
    prepare(5)
    g.r.timer.clear()
    g.player.p=Vector2(-4.,3.)
    g.player.dir=-.41
    g.r.boats.clear()
    g.r.reload[0]=.56
    g.r.lv[0]=1
    var ship=g.spawn(3,Vector2(5.,-.1))
    ship.size=1.
    ship.max=269
    ship.hp=269
    ship.dir=1.22
    ship.reload=1.67
    g.zoom=1.59
    for j in 345:
        g.steer=Vector2.ZERO
        await step()
        if j%15==0:print(j/30.," hp ",ship.hp," pos ",ship.p," wrecks ",g.tides.debris.size())
    prepare(9)
    g.r.timer.clear()
    g.r.time=91.
    g.player.p=Vector2(-4.,3.)
    g.player.dir=-.51
    g.r.boats.clear()
    g.zoom=1.28
    g.r.reload[0]=.52
    for k in 4:
        var ship2=g.spawn(0,Vector2(4.1+k*.22,-3.+k*2.5))
        ship2.max=283
        ship2.hp=283
        ship2.dir=3.54
        ship2.size=.65
        ship2.reload=4.5
        if k==1:ship2.magazine=g.r.time+14.
    for j in 257:
        g.steer=Vector2.from_angle(-.41+.008*j)*(.16 if j<153 else .29)
        if j==47:g.unleash(Vector2(3.3,-.6))
        await step()
    # A coastal battery locks the aim, fires and collapses under return fire.
    prepare(9)
    g.r.timer.clear()
    var gun=g.r.sites[0]
    g.player.p=gun.p+Vector2(-7.8,4.9)
    g.player.dir=-.37
    g.r.boats.clear()
    g.r.lv[0]=1
    g.r.reload[0]=1.54
    g.zoom=1.39
    for j in 236:
        g.steer=Vector2.from_angle(-.17)*(.48 if j>29 and j<72 else 0.)
        await step()
    print("Fort HP ",gun.hp)
    for a in g.sfx+g.score.tracks:a.stop()
    g.set_process(false)
    g.artillery.gust.stop()
    await create_timer(.25).timeout
    g.queue_free()
    await process_frame
    quit()



