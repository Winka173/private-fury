extends SceneTree
# What a captain sees at the start and after 20 s in each sea, plus a chart of the layout.
var g
func _initialize():call_deferred("run")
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
    g.dock.tiers[5]=3
    var w=270
    var sheet=Image.create(w*8,480*2,false,Image.FORMAT_RGB8)
    var empty=[]
    for z in 8:
        g.ui.select_item("chart")
        g.ui.select_item("stop"+str(z*10+4))
        g.ui.select_item("route")
        g.ui.select_item("short")
        for k in 2:
            if k==1:
                g.steer=Vector2(.35,-1.).normalized().rotated(.35*z)
                for i in 400:
                    g.player.hp=g.player.max
                    g.fight(.05)
                    g.clock+=.05
                    var near=0
                    for a in g.islands:
                        if absf(a[0]-g.player.p.x)<12.4+a[2] and absf(a[1]-g.player.p.y+1.4)<24.+a[2]:near+=1
                    empty.append(near)
            for i in 6:
                if g.mode=="pause":g.phase("play")
                g.clock+=.05
                g.visuals(.05)
                g.ui.queue_redraw()
                await process_frame
            await RenderingServer.frame_post_draw
            var shot=root.get_texture().get_image()
            shot.convert(Image.FORMAT_RGB8)
            shot.resize(w,480)
            sheet.blit_rect(shot,Rect2i(0,0,w,480),Vector2i(z*w,k*480))
        g.home()
    print("OPEN travelled=",int(g.player.p.length()))
    sheet.save_png(ProjectSettings.globalize_path("res://../../open.png"))
    print("OPEN islands on screen avg=",empty.reduce(func(a,b):return a+b)/float(empty.size())," none=",empty.count(0)*100/empty.size(),"%")
    quit()
