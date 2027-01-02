extends SceneTree
# Worst battle: twelve ships, gunfire, smoke. PX=1440x2560 TIER=0..2 ZONE=0. Prints calls, triangles and GPU/CPU ms.
# SCENE=isle: the same sea with one village island ahead and nobody else; SCENE=port: the home port at rest.
# EVENT=wave keeps a tipped sea running, tide a boss wall, freeze holds all twelve in ice, floes lays ten of them, marks fills it with signs of danger.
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
    var scene=OS.get_environment("SCENE")
    if scene=="port":
        g.home()
        for i in 4:await process_frame
    elif scene=="isle":
        var c=g.player.p
        g.islands.assign([[c.x+.4,c.y-8.,g.REACH.village,"village"],[c.x+600.,c.y,1.,"arch"],[c.x+700.,c.y,1.,"arch"]])
        g.render_map()
        g.player.v=Vector2.ZERO
    for k in (0 if scene else 12):
        var e=g.spawn([0,1,4,8,2,8][k%6],g.player.p+Vector2.from_angle(k*TAU/12)*(4.2+2.4*(k%3)))
        e.dir=k*1.3
        e.max=99999.
        e.hp=99999.
    g.r.start=true
    g.steer=Vector2.ZERO if scene else Vector2(.3,-1.).normalized()
    Engine.max_fps=0
    var calls=[]
    var tris=[]
    var gpu=[]
    var cpu=[]
    var script=[]
    for i in 150:
        if g.mode=="pause":g.phase("play")
        g.player.hp=g.player.max
        match OS.get_environment("EVENT"):
            "wave":
                if i%70==0:g.kings.jar.surge(g,PI-.3,1.2,false)
                g.kings.jar.slosh(g,.033)
                # The jar draws only in its own sea.
            "tide":
                if i%70==0:g.kings.tide_from(g,g.player.p+Vector2(4,-9),1.9,.6)
            "freeze":g.grant("freeze",1.)
            "marks":
                # A busy moment of warnings: shells, lanes, fans, the phoenix' ring, the jellyfish, the drifting dark.
                if i%45==0:
                    var p=g.player.p
                    g.r.zones.clear()
                    for key in g.kings.water(g):g.r.sea[key].clear()
                    for k in 6:g.danger(p+Vector2.from_angle(k*1.05)*6.,2.2,1.5,0)
                    for k in 3:g.kings.lane(g,p+Vector2(-9.,-5.+4.*k),.1*k,18.,1.2,1.5,0.)
                    for k in 6:g.kings.lane(g,p+Vector2(0.,-6.),k*TAU/6.,12.,.8,1.5,0.,{"sting":true,"after":"body"})
                    g.kings.fan(g,p+Vector2(4.,-8.),2.,9.,.4,1.5,0.)
                    g.kings.ring(g,p+Vector2(0.,-4.),.4,.55,4.4,.5,0.).fire=true
                    g.r.shades=[{"p":p+Vector2(-4.,3.),"v":Vector2(.9,.3),"born":g.r.time-2.,"until":g.r.time+20.,"in":0.,"seed":1.3}]
            "floes":
                if not g.r.has("floes"):g.r.floes=[]
                for k in range(g.r.floes.size(),10):g.r.floes.append({"p":g.player.p+Vector2.from_angle(k*.63)*(5.+k%3),"born":g.r.time-1.,"key":"floe%d"%k})
                for f in g.r.floes:f.born=g.r.time-2.
        var t=Time.get_ticks_usec()
        if scene!="port":g.fight(.033)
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
    print("PERF ",px," zone=",OS.get_environment("ZONE")," ",scene,OS.get_environment("EVENT")," tier=",OS.get_environment("TIER")," scale=",snappedf(root.scaling_3d_scale,.01)," msaa=",root.msaa_3d," calls=",med(calls)," tris=",med(tris)," gpu_ms=",med(gpu)," cpu_ms=",med(cpu)," script_ms=",med(script),
        " vram=",int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.),"MB")
    quit()
