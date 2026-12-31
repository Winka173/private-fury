extends SceneTree
var g
func _initialize():call_deferred("run")

func measure(enabled,light):
    if g.mode=="pause":g.phase("play")
    g.d.flashes=enabled
    g.strike=.42 if light else 0.
    g.hit_screen=.4 if light else 0.
    g.player.flash=.21 if light else 0.
    g.visuals(.0)
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    var frame=root.get_texture().get_image()
    frame.resize(160,90,Image.INTERPOLATE_BILINEAR)
    var sum=0.
    for x in 160:
        for y in 90:sum+=frame.get_pixel(x,y).get_luminance()
    return sum/14400.

func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    g.d.clear=30
    g.d.intro=true
    g.map_seed=686
    g.start(29)
    g.r.start=true
    g.r.time=125.
    g.ui.fade=0.
    g.storm=.95
    g.wildlife.rain=.94
    g.clock=38.5
    for i in 7:
        g.visuals(.017)
        await process_frame
    var base=await measure(false,false)
    var muted=await measure(false,true)
    var normal=await measure(true,true)
    print("Mean RGB luma (sample only): ",base," / reduced ",muted," / normal ",normal)
    var errors=int(absf(base-muted)>.015 or normal-muted<.05)
    for a in g.sfx+g.score.tracks:a.stop()
    g.queue_free()
    await create_timer(.25).timeout
    print("Light QA failures ",errors)
    quit(errors)
