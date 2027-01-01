extends SceneTree
# Every state of a boss from the battle camera, one row per sea. ZONES=1,2,3,4,7 NIGHT=1 OUT=name  -> tmp/look
var g
const STATES=["rest","windup","attack","breath","coil","broken","death"]
func _initialize():call_deferred("run")
func run():
    root.borderless=true
    root.size=Vector2i(1440,2560)
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=g.Coral.STAGES
    var zones=(OS.get_environment("ZONES") if OS.get_environment("ZONES") else "1,2,3,4,7").split(",")
    var cell=560
    var sheet=Image.create(cell*STATES.size(),cell*zones.size(),false,Image.FORMAT_RGB8)
    for row in zones.size():
        var z=int(zones[row])
        g.ui.select_item("chart")
        g.ui.select_item("stop"+str(g.Coral.lair(z)))
        g.ui.select_item("route")
        g.ui.select_item("short")
        for i in 6:g.fight(.05)
        if OS.get_environment("NIGHT"):g.r.time=g.r.limit*.93
        g.enemies.clear()
        var b=g.spawn(8,g.player.p+Vector2(0,-7.5),true)
        b.dir=1.3
        b.v=Vector2.ZERO
        b.reload=5.
        g.r.boss=true
        for k in STATES.size():
            b.act={"windup":float(k==1),"attack":float(k==2),"breath":float(k==3),"coil":float(k==4)}
            if k==5:b.parts=[0.,0.,0.]
            if k==6:
                g.abyss.sink(g,b)
                g.enemies.clear()
            for i in (60 if k==0 else (26 if k<6 else 30)):
                if g.mode=="pause":g.phase("play")
                g.clock+=.05
                b.cast47=g.r.time-9.
                g.visuals(.05)
                g.ui.visible=false
                if i%8==0:await process_frame
            await process_frame
            await RenderingServer.frame_post_draw
            var shot=root.get_texture().get_image()
            shot.convert(Image.FORMAT_RGB8)
            var at=g.project(b.p,1.6)*Vector2(root.size)/g.ui.bounds
            shot=shot.get_region(Rect2i(clampi(int(at.x)-560,0,320),maxi(0,int(at.y)-620),1120,1120))
            if k in [0,2]:shot.save_png(ProjectSettings.globalize_path("res://../tmp/look/beast%d_%s.png"%[z,STATES[k]]))
            shot.resize(cell,cell,Image.INTERPOLATE_LANCZOS)
            sheet.blit_rect(shot,Rect2i(0,0,cell,cell),Vector2i(k*cell,row*cell))
        g.abyss.clear()
        g.home()
    var name=OS.get_environment("OUT") if OS.get_environment("OUT") else "beasts"
    sheet.save_png(ProjectSettings.globalize_path("res://../tmp/look/%s.png"%name))
    print("BEASTS done")
    quit()
