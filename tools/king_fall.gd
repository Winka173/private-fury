extends SceneTree
# The real loop from the king's last blow to the result screen, for every sea. Eight pictures a king.
var g
func _initialize():call_deferred("run")
func run():
    root.borderless=true
    root.size=Vector2i(720,1280)
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.story_port.path=""
    g.dock.coral.cleared=100
    g.d.sound=false
    var out=Image.create(8*244,10*434,false,Image.FORMAT_RGB8)
    for z in 12:
        g.dock.hull=[0,1,2,3,4,10,7,15,17,16,18,15][z]
        g.dock.tiers[g.dock.hull]=4
        g.home()
        g.sail(true,g.Coral.lair(z))
        g.r.start=true
        g.r.time=239.9
        g.r.prize_at=INF
        g.r.next_wave=INF
        g.r.call_index=99
        g.enemies.clear()
        g.test=false
        g.primer.active=false
        for i in 70:
            g.steer=Vector2(.3,-.2)
            g._process(.05)
            if i%4==0:await process_frame
        for e in g.enemies:
            if e.boss:
                e.egg=true
                e.reborn=true
                e.ice=0.
                e.hp=1
                e.budget_time=INF
                e.budget=1e9
                g.r.timer.erase("boss_guard"+str(e.id))
                g.hit(e,1e6)
        var shot=0
        for i in 260:
            g._process(.033)
            if i%2==0:await process_frame
            if i in [6,26,46,66,90,125,170,255]:
                await RenderingServer.frame_post_draw
                var im=root.get_texture().get_image()
                im.convert(Image.FORMAT_RGB8)
                im.resize(240,427)
                out.blit_rect(im,Rect2i(0,0,240,427),Vector2i(shot*244,z*434))
                shot+=1
        print("FALL king %d mode %s won %s"%[z,g.mode,g.r.get("won",false)])
        g.test=true
    out.save_jpg(ProjectSettings.globalize_path("res://../tmp/look/falls.jpg"),.88)
    quit()
