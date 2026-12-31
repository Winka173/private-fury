extends SceneTree
# Boss entrance, low health, victory and defeat.
var g
func _initialize():call_deferred("run")
func shot(label):
    if g.mode=="pause":g.phase("play")
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../tmp/n/"+label+".png"))
func roll(n):
    for i in n:
        if g.mode=="pause":g.phase("play")
        g.clock+=.05
        g.age_effects(.05)
        g.visuals(.05)
        g.ui.queue_redraw()
        await process_frame
func run():
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=80
    g.dock.hull=5
    g.dock.tiers[5]=4
    var stops=[29,9]
    for k in 2:
        g.ui.select_item("chart")
        g.ui.select_item("stop"+str(stops[k]))
        g.ui.select_item("route")
        g.ui.select_item("short")
        g.steer=Vector2.RIGHT
        for i in 40:g.fight(.05)
        await roll(6)
        var foe=g.spawn(8 if false else 0,g.player.p+Vector2(9,-5),true)
        g.enemies.append(foe) if not g.enemies.has(foe) else null
        g.r.boss=true
        await roll(20)
        await shot("d_boss%d"%k)
        await roll(40)
        g.player.hp=g.player.max*.18
        await roll(4)
        await shot("d_low%d"%k)
        g.r.gold=640
        g.r.blue[0]=9
        g.finish(k==0)
        g.test=false
        await roll(70)
        await shot("d_end%d"%k)
        g.test=true
        g.home()
    print("DRAMA done")
    quit()
