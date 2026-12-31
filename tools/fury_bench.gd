extends Node
# Run in a separate copy via fury_bench.ps1. No profile and no changes to the shipping scene.
var g
var draw_times=[]
var game_times=[]
var calls=[]
var faces=[]
var last=0

func median(a):
    var sorted=a.duplicate()
    sorted.sort()
    return sorted[sorted.size()/2]

func summary(label):
    var ordered=draw_times.duplicate()
    ordered.sort()
    print("FURYTEST ",label," frames=",ordered.size()," ms=",snappedf(draw_times.reduce(func(a,b):return a+b,0.),.1),
        " median=",median(draw_times)," p95=",ordered[ceili(.95*ordered.size())-1]," max=",ordered.back(),
        " over100=",ordered.filter(func(t):return t>100).size()," script=",median(game_times),
        " calls=",median(calls)," primitives=",median(faces)," kills=",g.r.get("kills",0))
    draw_times.clear()
    game_times.clear()
    calls.clear()
    faces.clear()

func _ready():
    seed(351)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=351
    g.ui.desktop=false
    add_child(g)
    g.set_process(false)
    g.ui.set_process_input(false)
    g.dock.hull=1
    g.home()
    await get_tree().process_frame
    last=Time.get_ticks_usec()
    for i in 12:await step(i,false)
    summary("dock")
    for tour in 2:
        g.sail(false)
        if g.has_method("prime_mobile"):
            await g.prime_mobile()
        for i in 10:await step(i,false)
        summary("entry%d"%tour)
        for i in 160:
            await step(i,true)
            if i==39:summary("opening%d"%tour)
        summary("steady%d"%tour)
        g.home()
    print("FURYTEST done")
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await get_tree().create_timer(.35).timeout
    get_tree().quit()

func step(i,combat):
    var t=Time.get_ticks_usec()
    if combat:g.steer=Vector2.from_angle(.69*g.r.time)
    g._process(.05)
    game_times.append(snappedf((Time.get_ticks_usec()-t)*.001,.01))
    await get_tree().process_frame
    var now=Time.get_ticks_usec()
    var dt=snappedf((now-last)*.001,.01)
    last=now
    draw_times.append(dt)
    calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
    faces.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
    if dt>250:print("FURYTEST stall ",i," ",dt," cpu=",game_times.back()," draws=",calls.back()," combat=",combat)

