extends SceneTree

# Staged demonstration with a time lapse and one jump to night.
var g
func _initialize():call_deferred("play")
func play():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    g.map_seed=351
    root.add_child(g)
    g.set_process(false)
    g.d.clear=30
    g.d.intro=true
    g.d.rank=[2,3,2,2,2,5,3,4,1]
    g.d.hull=5
    g.d.build.fill(3)
    g.d.build[0]=5
    g.d.quality=3
    g.apply_settings()
    g.home()
    for j in 165:
        g.tides.pier_time=22.+j*.33
        g._process(1./30.)
        g.ui.queue_redraw()
        await process_frame
    g.start(12)
    g.r.time=68.
    g.r.ambush=60.
    g.r.start=true
    g.r.spawn=1000.
    g.r.next=1000.
    g.r.charge=100.
    g.r.lv[0]=4
    g.r.level=20
    g.grant("shield",16.)
    g.schedule()
    g.r.ambush=1000.
    var target
    for e in g.enemies:
        if e.has("bullion"):target=e
    for j in 435:
        if j==240:
            g.r.time=g.r.limit*.97
            g.r.mini=true
            g.next_storm=1000.
        g.steer=Vector2.from_angle(.029*j)
        if j<240 and g.enemies.has(target):
            g.steer=g.player.p.direction_to(target.p)
            if j==39:g.unleash(target.p+g.steer*1.5)
        if g.mode=="cards":g.choose(0)
        if g.mode=="branch":
            g.r.branch[g.r.branch_id]=0
            g.phase("play")
        if g.mode=="pact":g.phase("play")
        g._process(1./30.)
        await process_frame
    g.finish(false)
    g.home()
    g.port_action("tab",6)
    g.port_action("sub",1)
    for j in 84:
        g.ui.queue_redraw()
        await process_frame
    for a in g.sfx:a.stop()
    g.queue_free()
    await process_frame
    quit()

