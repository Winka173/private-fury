extends SceneTree
# When does the picture strike, and when does the sea? Plays every attack of a king at 60 frames a second and prints
# the moment the blow of the beast is nine tenths through, next to the moment the script lands its first hit.
# ZONE=1 godot --headless --path game --script ../tools/rig_timing.gd
var g
func _initialize():call_deferred("run")
func run():
    seed(3)
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=g.Coral.STAGES
    var z=int(OS.get_environment("ZONE"))
    g.sail(true,g.Coral.lair(z))
    g.r.start=true
    g.r.time=238.
    for key in ["prize_at","next_wave","stream_at"]:g.r[key]=INF
    g.r.call_index=99
    for i in 6:g.fight(.05)
    g.enemies.clear()
    g.r.boss=true
    var b=g.spawn(8,g.player.p+Vector2(3,-8.5),true)
    g.met_boss=b.id
    var done={}
    for act in g.kings.SCRIPT_OF[z].size():
        for a in g.kings.SCRIPT_OF[z][act]:
            if done.has(a[0]):continue
            done[a[0]]=true
            g.kings.enter(g,b)
            b.king.act=act+1
            b.p=g.player.p+Vector2(2.5,-7.)
            b.sunk=0.
            g.r.zones.clear()
            g.r.erase("sea")
            var start=g.r.time+.9
            b.king.next=start
            b.king.step=g.kings.script_for(g,b).find(a)
            b.cast47=-9.
            var land=INF
            var hit=INF
            var begun=false
            for i in 260:
                if g.mode=="pause":g.phase("play")
                g.player.hp=g.player.max
                g.grant("shield",.3)
                g.clock+=1/60.
                g.fight(1/60.)
                if not begun and b.cast47>0.:
                    begun=true
                    start=b.cast47
                    b.king.next=INF
                    if b.king.has("charge_at"):land=b.king.charge_at
                    for s in g.r.zones:land=minf(land,s.end)
                    if g.r.has("sea"):
                        for list in ["lanes","rings","walls"]:
                            for s in g.r.sea[list]:land=minf(land,s.get("end",s.get("go",INF)))
                g.visuals(1/60.)
                if begun and hit==INF and g.views[b.id].deep.now.attack>.9:hit=g.r.time
            print("TIMING zone %d %s: warning %.2f, sea strikes %.2f, beast strikes %.2f (%+.2f)"%[z,a[0],0.,land-start,hit-start,hit-land])
    quit()
