extends SceneTree
# Islands as met in a fight, real framing. Z=0,3 picks the seas, NIGHT=1 the hour, STRIP=1 saves the fright frame by frame.
var g
func _initialize():call_deferred("run")
func save(id):
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://").path_join("../tmp/look/"+id+".png"))
func step(n,dt=.05,live=false):
    for i in n:
        if g.mode=="pause":g.phase("play")
        g.player.hp=g.player.max
        if live:
            g.fight(dt)
            g.age_effects(dt)
        g.clock+=dt
        g.visuals(dt)
        g.ui.queue_redraw()
        await process_frame
func run():
    root.borderless=true
    root.size=Vector2i(1440,2560)
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    g.ui.desktop=false
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=80
    g.set_tier(2)
    var night=OS.get_environment("NIGHT")!=""
    var tag="night" if night else "day"
    for word in OS.get_environment("Z").split(","):
        var z=int(word)
        g.ui.select_item("chart")
        g.ui.select_item("stop"+str(z*10+3))
        g.ui.select_item("route")
        g.ui.select_item("short")
        for i in 3:g.fight(.05)
        for page in 2:
            g.enemies.clear()
            g.r.next_wave=9999.
            g.r.start=true
            var c=g.player.p
            var far=[c.x+400.,c.y,1.,"arch"]
            if page==0:g.islands.assign([[c.x-3.2,c.y-9.5,5.,"village"],[c.x+5.,c.y+7.5,5.,"arch"],far])
            else:g.islands.assign([[c.x+3.2,c.y-10.,5.,"lagoon"],far.duplicate(),[c.x+30,c.y+7.5,5.,"palm"],[c.x-4.4,c.y+7.,5.,"port"]])
            g.render_map()
            for k in 2:
                var e=g.spawn([1,4][k],c+[Vector2(4.6,-1.5),Vector2(-5.2,1.)][k])
                e.dir=1.2+k
                e.max=9999.
                e.hp=9999.
            if night:g.r.time=g.r.limit*.97
            await step(30)
            await save("life_%s_%d%d"%[tag,z,page])
            if OS.get_environment("STRIP") and page==0:
                await step(30,.04)
                g.wildlife.disturb(g,Vector2(g.islands[0][0]+3.,g.islands[0][1]+4.5),9.)
                g.effect(Vector2(g.islands[0][0]+3.,g.islands[0][1]+4.5),"splash")
                for f in 6:
                    await step(8,.04,false)
                    g.age_effects(.3)
                    await save("fright_%d_%d"%[z,f])
        g.home()
    print("LIFE done")
    quit()
