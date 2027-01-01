extends SceneTree
# Worst battle: twelve ships, gunfire, smoke. PX=1440x2560 TIER=0..2 ZONE=0. Prints calls, triangles and GPU/CPU ms.
var g
func _initialize():call_deferred("run")
func med(a):
    a.sort()
    return snappedf(a[a.size()/2],.01)
func run():
    seed(7)
    var px=OS.get_environment("PX") if OS.get_environment("PX") else "1440x2560"
    root.borderless=true
    root.size=Vector2i(int(px.get_slice("x",0)),int(px.get_slice("x",1)))
    DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    if not OS.get_environment("DESKTOP"):g.ui.desktop=false
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=g.Coral.STAGES
    g.dock.hull=16
    g.dock.tiers[16]=5
    g.home()
    if OS.get_environment("TIER") and g.has_method("set_tier"):g.set_tier(int(OS.get_environment("TIER")))
    RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
    g.ui.select_item("chart")
    g.ui.select_item("stop"+str(int(OS.get_environment("ZONE"))*10+3))
    g.ui.select_item("route")
    g.ui.select_item("short")
    for i in 6:g.fight(.05)
    g.r.next_wave=9999.
    g.enemies.clear()
    for k in 12:
        var e=g.spawn([0,1,4,8,2,8][k%6],g.player.p+Vector2.from_angle(k*TAU/12)*(4.2+2.4*(k%3)))
        e.dir=k*1.3
        e.max=99999.
        e.hp=99999.
    g.r.start=true
    g.steer=Vector2(.3,-1.).normalized()
    Engine.max_fps=0
    var calls=[]
    var tris=[]
    var gpu=[]
    var cpu=[]
    var script=[]
    for i in 150:
        if g.mode=="pause":g.phase("play")
        g.player.hp=g.player.max
        var t=Time.get_ticks_usec()
        g.fight(.033)
        g.clock+=.033
        g.age_effects(.033)
        g.visuals(.033)
        script.append((Time.get_ticks_usec()-t)*.001)
        g.ui.queue_redraw()
        await process_frame
        if i<50:continue
        calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
        tris.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
        gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))
        cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()))
    print("PERF ",px," tier=",OS.get_environment("TIER")," scale=",snappedf(root.scaling_3d_scale,.01)," msaa=",root.msaa_3d," calls=",med(calls)," tris=",med(tris)," gpu_ms=",med(gpu)," cpu_ms=",med(cpu)," script_ms=",med(script),
        " vram=",int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.),"MB")
    quit()
