extends "res://../tools/ui_tour.gd"
# What the interface costs to draw: canvas draw calls and time for a few screens.
# SIZE=1440x2560 godot --path game -s ../tools/ui_cost.gd
var mark=0
var spent=0
func run():
    var part=OS.get_environment("SIZE").split("x")
    if part.size()==2:
        root.borderless=true
        root.size=Vector2i(int(part[0]),int(part[1]))
        await process_frame
    DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
    Engine.max_fps=0
    seed(902)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    ui=g.ui
    g.switch_port()
    port=g.dock
    port.path=""
    story=port.coral
    var id=root.get_viewport_rid()
    RenderingServer.viewport_set_measure_render_time(id,true)
    ui.draw.connect(func():mark=Time.get_ticks_usec())
    RenderingServer.frame_pre_draw.connect(func():
        if mark:spent+=Time.get_ticks_usec()-mark
        mark=0)
    for row in scenes():
        if row[0] not in ["hud-6","hud-boss","port-mid","outfit","win"]:continue
        hold_pause=false
        row[1].call()
        await roll(row[2])
        spent=0
        var gpu=0.
        var calls=0
        for i in 200:
            ui.queue_redraw()
            ui.buttons.clear()
            await process_frame
            await RenderingServer.frame_post_draw
            gpu+=RenderingServer.viewport_get_measured_render_time_gpu(id)
            calls=RenderingServer.viewport_get_render_info(id,RenderingServer.VIEWPORT_RENDER_INFO_TYPE_CANVAS,RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
        print("COST %-9s canvas calls=%d script=%.2f ms gpu=%.2f ms  whole frame calls=%d tris=%d"%[row[0],calls,spent/200000.,gpu/200.,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    g.queue_free()
    await process_frame
    quit()
