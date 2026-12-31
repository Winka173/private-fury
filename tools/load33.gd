extends SceneTree
var g
func _initialize():call_deferred("run")
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    g.map_seed=686
    root.add_child(g)
    g.set_process(false)
    g.d.clear=80
    g.d.intro=true
    g.d.hull=2
    g.d.sound=false
    DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
    for quality in [0,3]:
        g.d.quality=quality
        g.apply_settings()
        Engine.max_fps=0
        g.start(29)
        g.r.time=129.
        g.r.start=true
        g.zoom=.86
        g.funnel=3.
        g.vortex=Vector2(7.,4.)
        g.r.extra_vortex=[Vector2(-6.,1.),g.r.time+7.,true,g.r.time-.44]
        g.storm=.96
        g.wildlife.rain=.84
        g.enemies.clear()
        for j in 40:
            var p=Vector2.from_angle(j*2.4)*(5.+(j%7)*1.98)
            var e=g.spawn(j%6,p,j%15==0)
            if j%5==3:e.hp=e.max*.2
        for j in 112:
            var angle=Vector2.from_angle(j*2.4)
            g.shots.append({"p":angle*(3.+j%13),"v":angle*12.,"good":j%3==0,"type":-1})
        var costs=[]
        var before=0
        var ts=0
        for j in 215:
            var now=Time.get_ticks_usec()
            if j>=36:costs.append((now-ts)*.001)
            ts=now
            g.r.funnel_age=.3+j*.01667
            g.clock+=.01667
            g.r.time+=.01667
            for e in g.enemies:e.dir+=.006
            for fx in g.effects.duplicate():
                fx.t+=.01667
                if fx.t>1.1:g.effects.erase(fx)
            if j%3==0:
                var enemy=g.enemies[j%40]
                g.effect(enemy.p,"hit","17")
                g.impact(enemy,enemy.p,Vector2.from_angle(j),j%3)
            if j%6==0:g.effect(Vector2.from_angle(j*.58)*6.,"blast")
            g.visuals(.01667)
            g.ui.queue_redraw()
            if j==34:before=OS.get_static_memory_usage()
            await process_frame
        costs.sort()
        print("QUALITY ",quality," size ",root.size," Enemies ",g.enemies.size()," shots ",g.shots.size()," p50 ms ",costs[89]," p95 ms ",costs[170]," static delta KiB ",(OS.get_static_memory_usage()-before)/1024," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/stress33-"+str(quality)+".png"))
    for i in 55:
        g.home()
        g.start(i)
        g.visuals(.017)
        await process_frame
        if i in [9,29,54]:print("Cycle ",i+1," nodes ",get_node_count()," static MB ",OS.get_static_memory_usage()/1048576.)
    for a in g.sfx+g.score.tracks:a.stop()
    g.queue_free()
    await create_timer(.3).timeout
    quit()



